// mSLICE — isolation de la voix haute qualité : Mel-Band RoFormer (poids Kimberley Jensen, MIT ; code lucidrains/audio-separator, MIT), converti en Core ML.
// Modèle optionnel, téléchargé à la demande (`ModelCatalog.melband`, empreinte vérifiée). Le réseau tourne en Core ML ; la STFT, le regroupement par bandes
// et la iSTFT sont faits ici. Le fichier est traité par tronçons de 8 s (fondu enchaîné), en flux : la mémoire ne dépend pas de la durée.
// Partagé avec `mslice-mcp` (analyse des voix).
import Accelerate
import AVFoundation
import CoreML
import Foundation

enum MelBand {
    static let rate = 44100.0
    static let chunk = 352_800           // 8 s
    static let nfft = 2048, hop = 441
    static var bins: Int { nfft / 2 + 1 }
    static var frames: Int { chunk / hop + 1 }
    static let spec = ModelCatalog.melband

    static var available: Bool { ModelFiles.isInstalled(spec) }

    struct Bands: Decodable { let freqIndices: [Int]; let bandsPerFreq: [Float] }

    /// Charge le modèle après avoir recalculé son empreinte (un fichier remplacé ou corrompu n'est jamais chargé) ; `bands.json` est contrôlé aussi.
    private static func load() throws -> (MLModel, Bands) {
        guard ModelFiles.verified(spec) else { throw ModelRejected(errorDescription: "model") }
        let bands = try JSONDecoder().decode(Bands.self, from: Data(contentsOf: ModelFiles.folder(spec).appendingPathComponent("bands.json")))
        guard bands.bandsPerFreq.count == bins, bands.freqIndices.count == 3958, bands.freqIndices.allSatisfy({ $0 >= 0 && $0 < bins * 2 }) else { throw ModelRejected(errorDescription: "bands") }
        let config = MLModelConfiguration()
        config.computeUnits = .cpuAndGPU
        return (try MLModel(contentsOf: ModelFiles.compiled(spec), configuration: config), bands)
    }

    /// `input` : WAV quelconque ; `output` : WAV mono 48 kHz, même durée. Vrai si le fichier est en place. Annulable.
    static func run(input: URL, output: URL, work: URL, job: AnalysisJob, progress: @escaping @Sendable (Double) -> Void) async -> Bool {
        guard let ff = Tools.ffmpeg else { return false }
        let src = work.appendingPathComponent("mb-in.wav"), dst = work.appendingPathComponent("mb-out.wav")
        defer { try? FileManager.default.removeItem(at: src); try? FileManager.default.removeItem(at: dst) }
        let a = await Run.exec(ff, ["-v", "error", "-y", "-nostdin", "-i", input.path, "-vn", "-ar", "44100", "-ac", "2", "-c:a", "pcm_f32le", src.path])
        guard a.status == 0, !job.cancelled else { return false }
        let ok = await onThread { (try? separate(input: src, output: dst, job: job, progress: progress)) != nil }
        guard ok, !job.cancelled else { return false }
        let b = await Run.exec(ff, ["-v", "error", "-y", "-nostdin", "-i", dst.path, "-ar", "48000", "-ac", "1", "-c:a", "pcm_f32le", output.path])
        return b.status == 0
    }

    /// WAV stéréo 44,1 kHz -> WAV mono 44,1 kHz (voix isolée), par tronçons.
    private static func separate(input: URL, output: URL, job: AnalysisJob, progress: (Double) -> Void) throws {
        let (model, bands) = try load()
        let file = try AVAudioFile(forReading: input)
        let n = Int(file.length)
        guard n > 0, file.processingFormat.channelCount == 2 else { throw ModelRejected(errorDescription: "input") }
        let fmt = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: rate, channels: 1, interleaved: false)!
        let out = try AVAudioFile(forWriting: output, settings: fmt.settings, commonFormat: .pcmFormatFloat32, interleaved: false)
        let overlap = chunk / 4, step = chunk - overlap
        let stft = STFT()
        var acc = [Float](repeating: 0, count: chunk), wt = acc
        let buf = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(chunk))!
        func emit(_ count: Int) throws {
            guard count > 0, let w = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: AVAudioFrameCount(count)), let p = w.floatChannelData?[0] else { return }
            for i in 0..<count { p[i] = acc[i] / max(wt[i], 1e-8) }
            w.frameLength = AVAudioFrameCount(count)
            try out.write(from: w)
        }
        var start = 0
        while true {
            if job.cancelled { throw CancellationError() }
            let len = min(chunk, n - start)
            file.framePosition = AVAudioFramePosition(start)
            buf.frameLength = 0
            try file.read(into: buf, frameCount: AVAudioFrameCount(len))
            var piece = (0..<2).map { c -> [Float] in
                var p = [Float](repeating: 0, count: chunk)
                if let d = buf.floatChannelData?[c] { for i in 0..<min(Int(buf.frameLength), len) { p[i] = d[i] } }
                return p
            }
            let voice = try autoreleasepool { try runChunk(piece, model: model, bands: bands, stft: stft) }
            piece = []
            let last = start + chunk >= n
            for i in 0..<len {
                var w: Float = 1
                if start > 0 && i < overlap { w = Float(i + 1) / Float(overlap + 1) }
                if !last && i >= step { w = Float(chunk - i) / Float(overlap + 1) }
                wt[i] += w
                acc[i] += w * (voice[0][i] + voice[1][i]) * 0.5
            }
            progress(Double(start + len) / Double(n))
            if last { try emit(len); break }
            try emit(step)
            acc.replaceSubrange(0..<overlap, with: acc[step..<chunk]); acc.replaceSubrange(overlap..<chunk, with: [Float](repeating: 0, count: step))
            wt.replaceSubrange(0..<overlap, with: wt[step..<chunk]); wt.replaceSubrange(overlap..<chunk, with: [Float](repeating: 0, count: step))
            start += step
        }
    }

    private static func runChunk(_ x: [[Float]], model: MLModel, bands: Bands, stft: STFT) throws -> [[Float]] {
        let T = frames, F = bins, count = bands.freqIndices.count
        var spec = x.map { stft.forward($0, frames: T) }      // par canal : [t * F] réels et imaginaires

        // Fréquence et canal fusionnés (indice = f * 2 + canal), puis regroupement par bandes.
        let input = try MLMultiArray(shape: [1, T as NSNumber, (count * 2) as NSNumber], dataType: .float32)
        input.withUnsafeMutableBufferPointer(ofType: Float.self) { p, strides in
            let st = strides[1]
            for (i, idx) in bands.freqIndices.enumerated() {
                let f = idx / 2, c = idx % 2
                for t in 0..<T {
                    p[t * st + i * 2] = spec[c].re[t * F + f]
                    p[t * st + i * 2 + 1] = spec[c].im[t * F + f]
                }
            }
        }
        let result = try model.prediction(from: MLDictionaryFeatureProvider(dictionary: ["x": input]))
        guard let mask = result.featureValue(for: "mask")?.multiArrayValue else { throw ModelRejected(errorDescription: "isolation") }

        // Les bandes se recouvrent : on cumule les masques par fréquence puis on moyenne.
        var mr = [[Float]](repeating: [Float](repeating: 0, count: T * F), count: 2), mi = mr
        let m = MLShapedArray<Float>(converting: mask).scalars
        for (i, idx) in bands.freqIndices.enumerated() {
            let f = idx / 2, c = idx % 2
            for t in 0..<T {
                mr[c][t * F + f] += m[t * count * 2 + i * 2]
                mi[c][t * F + f] += m[t * count * 2 + i * 2 + 1]
            }
        }
        for c in 0..<2 {
            for f in 0..<F {
                let d = max(bands.bandsPerFreq[f], 1e-8)
                for t in 0..<T {
                    let k = t * F + f
                    let a = spec[c].re[k], b = spec[c].im[k], u = mr[c][k] / d, v = mi[c][k] / d
                    spec[c].re[k] = a * u - b * v
                    spec[c].im[k] = a * v + b * u
                }
            }
        }
        return spec.map { stft.inverse($0.re, $0.im, frames: T, length: chunk) }
    }

    /// STFT identique à celle de PyTorch : fenêtre de Hann périodique, bords en miroir, sans normalisation.
    final class STFT {
        private let half = nfft / 2, log2n = vDSP_Length(11)
        private let setup = vDSP_create_fftsetup(11, FFTRadix(kFFTRadix2))!
        private let window: [Float] = (0..<nfft).map { 0.5 - 0.5 * cos(2 * Float.pi * Float($0) / Float(nfft)) }
        deinit { vDSP_destroy_fftsetup(setup) }

        func forward(_ x: [Float], frames: Int) -> (re: [Float], im: [Float]) {
            let n = x.count, F = bins
            var padded = [Float](repeating: 0, count: n + nfft)
            for i in 0..<half { padded[i] = x[half - i]; padded[half + n + i] = x[n - 2 - i] }
            padded.replaceSubrange(half..<half + n, with: x)
            var re = [Float](repeating: 0, count: frames * F), im = re
            var r = [Float](repeating: 0, count: half), s = r
            var seg = [Float](repeating: 0, count: nfft)
            for t in 0..<frames {
                for i in 0..<nfft { seg[i] = padded[t * hop + i] * window[i] }
                r.withUnsafeMutableBufferPointer { rp in
                    s.withUnsafeMutableBufferPointer { sp in
                        var z = DSPSplitComplex(realp: rp.baseAddress!, imagp: sp.baseAddress!)
                        seg.withUnsafeBytes { vDSP_ctoz($0.bindMemory(to: DSPComplex.self).baseAddress!, 2, &z, 1, vDSP_Length(half)) }
                        vDSP_fft_zrip(setup, &z, 1, log2n, FFTDirection(FFT_FORWARD))
                    }
                }
                let o = t * F
                re[o] = r[0] * 0.5; re[o + half] = s[0] * 0.5
                for k in 1..<half { re[o + k] = r[k] * 0.5; im[o + k] = s[k] * 0.5 }
            }
            return (re, im)
        }

        func inverse(_ re: [Float], _ im: [Float], frames: Int, length: Int) -> [Float] {
            let F = bins
            var out = [Float](repeating: 0, count: length + nfft), norm = out
            var r = [Float](repeating: 0, count: half), s = r
            var seg = [Float](repeating: 0, count: nfft)
            let scale = 1 / Float(nfft)
            for t in 0..<frames {
                let o = t * F
                r[0] = re[o]; s[0] = re[o + half]
                for k in 1..<half { r[k] = re[o + k]; s[k] = im[o + k] }
                r.withUnsafeMutableBufferPointer { rp in
                    s.withUnsafeMutableBufferPointer { sp in
                        var z = DSPSplitComplex(realp: rp.baseAddress!, imagp: sp.baseAddress!)
                        vDSP_fft_zrip(setup, &z, 1, log2n, FFTDirection(FFT_INVERSE))
                        seg.withUnsafeMutableBytes { vDSP_ztoc(&z, 1, $0.bindMemory(to: DSPComplex.self).baseAddress!, 2, vDSP_Length(half)) }
                    }
                }
                for i in 0..<nfft {
                    out[t * hop + i] += seg[i] * scale * window[i]
                    norm[t * hop + i] += window[i] * window[i]
                }
            }
            return (0..<length).map { out[half + $0] / max(norm[half + $0], 1e-11) }
        }
    }
}

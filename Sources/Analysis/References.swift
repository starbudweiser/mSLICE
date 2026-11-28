// mSLICE — bibliothèque de références : ce que l'appli apprend de tes noms et de tes corrections, gardé d'une vidéo à l'autre.
//
// Une référence = un nom (« Arthur »), un genre (voix ou visage) et quelques empreintes moyennes (une par vidéo d'origine, au plus `maxProtos`), quantifiées sur 8 bits.
// À chaque nouvelle analyse, les voix et les visages sans nom sont comparés aux références : si l'un ressemble nettement à une seule référence, il en reçoit le nom.
// Voix : comparées dans le repère du fichier (empreintes centrées sur la moyenne du fichier, comme les profils de `VoiceProfiles`), seuil mesuré sur des voix déjà nommées dans plusieurs
// fichiers (même nom : 0,52 à 0,62 ; noms différents : 0,21 au plus). Visages : ressemblance brute (autres personnes : 0,35 au plus entre fichiers).
// Rien ne sort du Mac : un fichier JSON dans le dossier de l'appli.
import Accelerate
import Foundation

struct RefProto: Codable, Sendable {
    var v: [Int8]
    var scale: Float
    var source: String                     // clé du fichier d'où vient l'empreinte (une seule empreinte par fichier et par nom)
    var seconds: Double
    var date: Date
}

struct RefEntry: Codable, Sendable, Identifiable {
    enum Kind: String, Codable, Sendable { case voice, face }
    var id = UUID()
    var name: String
    var kind: Kind
    var protos: [RefProto] = []
}

struct RefMatch: Sendable, Equatable {
    var name: String
    var sim: Float
    var margin: Float
}

final class ReferenceLibrary: @unchecked Sendable {
    static let shared = ReferenceLibrary(url: Env.supportDir.appendingPathComponent("references.json"))
    static let maxProtos = 12
    static let voiceMinSim: Float = 0.35, voiceMinMargin: Float = 0.12
    static let faceMinSim: Float = 0.50, faceMinMargin: Float = 0.10

    private let url: URL
    private let lock = NSLock()
    private var entries: [RefEntry] = []

    init(url: URL) {
        self.url = url
        if let d = try? Data(contentsOf: url), let e = try? JSONDecoder().decode([RefEntry].self, from: d) { entries = e.filter { !$0.name.isEmpty && $0.protos.allSatisfy { $0.v.count == VoiceIndex.dim } } }
    }

    /// Reconnaissance automatique à l'ouverture (réglage « refs.auto », activé par défaut).
    static var autoEnabled: Bool { UserDefaults.standard.object(forKey: "refs.auto") == nil || UserDefaults.standard.bool(forKey: "refs.auto") }

    var all: [RefEntry] { lock.lock(); defer { lock.unlock() }; return entries.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending } }
    var isEmpty: Bool { lock.lock(); defer { lock.unlock() }; return entries.isEmpty }
    var referenceCount: Int { lock.lock(); defer { lock.unlock() }; return entries.reduce(0) { $0 + $1.protos.count } }

    private func save() {
        let enc = JSONEncoder()
        if let d = try? enc.encode(entries) { try? d.write(to: url, options: .atomic) }
    }

    private static func norm(_ s: String) -> String { s.trimmingCharacters(in: .whitespacesAndNewlines).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil) }

    /// Retient l'empreinte moyenne (norme 1) d'une voix ou d'un visage nommé par l'utilisateur ; une seule empreinte par fichier d'origine (la nouvelle remplace l'ancienne).
    func learn(kind: RefEntry.Kind, name raw: String, vector: [Float], source: String, seconds: Double) {
        let name = String(raw.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        guard !name.isEmpty, vector.count == VoiceIndex.dim, vector.allSatisfy({ $0.isFinite }) else { return }
        let q = FaceIndex.quantize(vector)
        let p = RefProto(v: q.q, scale: q.scale, source: source, seconds: seconds, date: Date())
        lock.lock(); defer { lock.unlock() }
        let i = entries.firstIndex { $0.kind == kind && Self.norm($0.name) == Self.norm(name) } ?? { entries.append(RefEntry(name: name, kind: kind)); return entries.count - 1 }()
        entries[i].name = name
        entries[i].protos.removeAll { $0.source == source }
        entries[i].protos.append(p)
        if entries[i].protos.count > Self.maxProtos { entries[i].protos.sort { $0.date > $1.date }; entries[i].protos = Array(entries[i].protos.prefix(Self.maxProtos)) }
        save()
    }

    func forget(name: String, kind: RefEntry.Kind? = nil) {
        lock.lock(); defer { lock.unlock() }
        entries.removeAll { Self.norm($0.name) == Self.norm(name) && (kind == nil || $0.kind == kind) }
        save()
    }

    func purge() { lock.lock(); defer { lock.unlock() }; entries = []; try? FileManager.default.removeItem(at: url) }

    private static func unit(_ v: [Float]) -> [Float] {
        var n: Float = 0; vDSP_svesq(v, 1, &n, vDSP_Length(v.count)); n = max(n.squareRoot(), 1e-9)
        return v.map { $0 / n }
    }
    private static func dot(_ a: [Float], _ b: [Float]) -> Float { var d: Float = 0; vDSP_dotpr(a, 1, b, 1, &d, vDSP_Length(a.count)); return d }

    /// Pour chaque requête (empreinte moyenne d'une voix ou d'un visage du fichier, norme 1), la référence qui lui ressemble nettement, ou nil. `mu` : moyenne du fichier pour les voix (comparaison
    /// dans le repère centré du fichier). Un nom n'est donné qu'à une seule requête : celle qui lui ressemble le plus.
    func match(kind: RefEntry.Kind, queries: [[Float]], mu: [Float]? = nil, minSim: Float? = nil, minMargin: Float? = nil) -> [RefMatch?] {
        let sim0 = minSim ?? (kind == .voice ? Self.voiceMinSim : Self.faceMinSim), margin0 = minMargin ?? (kind == .voice ? Self.voiceMinMargin : Self.faceMinMargin)
        lock.lock(); let list = entries.filter { $0.kind == kind }; lock.unlock()
        guard !list.isEmpty else { return queries.map { _ in nil } }
        func space(_ v: [Float]) -> [Float] {
            guard let mu else { return Self.unit(v) }
            var d = [Float](repeating: 0, count: v.count); vDSP_vsub(mu, 1, v, 1, &d, 1, vDSP_Length(v.count)); return Self.unit(d)
        }
        let refs: [[[Float]]] = list.map { e in e.protos.map { p in space(p.v.map { Float($0) * p.scale }) } }
        var res: [RefMatch?] = queries.map { q in
            let z = space(q)
            let scores = refs.map { ps in ps.map { Self.dot(z, $0) }.max() ?? -2 }
            guard let bi = scores.indices.max(by: { scores[$0] < scores[$1] }) else { return nil }
            let second = scores.indices.filter { $0 != bi }.map { scores[$0] }.max() ?? -2
            let margin = list.count > 1 ? scores[bi] - second : scores[bi]
            guard scores[bi] >= sim0, margin >= margin0 else { return nil }
            return RefMatch(name: list[bi].name, sim: scores[bi], margin: margin)
        }
        // un nom pour une seule requête : la plus ressemblante
        for (i, m) in res.enumerated() {
            guard let m else { continue }
            if res.enumerated().contains(where: { $0.offset != i && $0.element?.name == m.name && ($0.element?.sim ?? -2) > m.sim }) { res[i] = nil }
        }
        return res
    }
}

extension FaceIndex {
    /// L'empreinte moyenne (norme 1) des plus beaux visages d'un personnage (les 40 plus grands) : sa référence.
    func referenceVector(of g: Int32) -> (vector: [Float], seconds: Double)? {
        let idx = (0 ..< count).filter { group[$0] == g }.sorted { px[$0] > px[$1] }.prefix(40)
        guard idx.count >= 3 else { return nil }
        var sum = [Float](repeating: 0, count: FaceIndex.dim)
        for i in idx { vDSP_vadd(sum, 1, vector(i), 1, &sum, 1, vDSP_Length(FaceIndex.dim)) }
        var n: Float = 0; vDSP_svesq(sum, 1, &n, vDSP_Length(FaceIndex.dim)); n = max(n.squareRoot(), 1e-9)
        let seconds = Double((0 ..< count).filter { group[$0] == g }.count) * step
        return (sum.map { $0 / n }, seconds)
    }
}

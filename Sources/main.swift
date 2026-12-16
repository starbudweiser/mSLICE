import AppKit

// `mSLICE --check-l10n` : vérifie que chaque texte existe dans les quatre langues.
if CommandLine.arguments.contains("--check-l10n") {
    let problems = L.problems()
    if problems.isEmpty { print("OK : \(L.table.count) textes × 4 langues"); exit(0) }
    print("Textes incomplets : \(problems.joined(separator: ", "))"); exit(1)
}
// `mSLICE --selftest <fichier>` : essais du moteur d'export sans fenêtre.
if let i = CommandLine.arguments.firstIndex(of: "--selftest"), CommandLine.arguments.indices.contains(i + 1) {
    let path = CommandLine.arguments[i + 1]
    Task { @MainActor in exit(await SelfTest.run(path: path)) }
    dispatchMain()
}

// `mSLICE --selftest-editor <fichier>` : logique du bistouri I / O sans fenêtre.
if let i = CommandLine.arguments.firstIndex(of: "--selftest-editor"), CommandLine.arguments.indices.contains(i + 1) {
    let path = CommandLine.arguments[i + 1]
    exit(MainActor.assumeIsolated { EditorTest.run(path: path) })
}

// `mSLICE --selftest-batch <fichier>` : élagage en lot sur une copie temporaire.
if let i = CommandLine.arguments.firstIndex(of: "--selftest-batch"), CommandLine.arguments.indices.contains(i + 1) {
    let path = CommandLine.arguments[i + 1]
    Task { @MainActor in exit(await BatchTest.run(path: path)) }
    dispatchMain()
}

// `mSLICE --selftest-analysis <fichier>` : analyse native (plans, scènes, sons), requêtes, temps, mémoire, annulation, pause.
if let i = CommandLine.arguments.firstIndex(of: "--selftest-analysis"), CommandLine.arguments.indices.contains(i + 1) {
    let path = CommandLine.arguments[i + 1]
    Task { @MainActor in exit(await AnalysisTest.run(path: path)) }
    dispatchMain()
}

// `mSLICE --selftest-dialogues [<fichier>]` : sous-titres, découpage en répliques, corrections, fichier de répliques ; avec un fichier : transcription réelle.
if let i = CommandLine.arguments.firstIndex(of: "--selftest-dialogues") {
    let path = CommandLine.arguments.indices.contains(i + 1) ? CommandLine.arguments[i + 1] : nil
    Task { @MainActor in exit(await DialoguesTest.run(path: path)) }
    dispatchMain()
}

// `mSLICE --selftest-tour` : visite guidée (étapes, textes dans les 4 langues, navigation, onglet rétabli, clés « vue »).
if CommandLine.arguments.contains("--selftest-tour") {
    exit(MainActor.assumeIsolated { TourTest.run() })
}

// `mSLICE --install-model <zip>` : installe le modèle des personnages depuis un zip local (essais et captures, sans fenêtre ni réseau) ; l'empreinte du zip doit être celle du catalogue.
if let i = CommandLine.arguments.firstIndex(of: "--install-model"), CommandLine.arguments.indices.contains(i + 1) {
    let zip = URL(fileURLWithPath: CommandLine.arguments[i + 1])
    let which = CommandLine.arguments.indices.contains(i + 2) ? CommandLine.arguments[i + 2] : "characters"       // « voices » pour le modèle de voix
    Task { @MainActor in
        let spec = ModelCatalog.all.first { $0.id == which } ?? ModelCatalog.characters
        do { try await ModelStore.installFile(zip, spec: spec, sha256: spec.sha256 ?? ""); print(ModelFiles.verified(spec) ? "installé et vérifié : \(ModelFiles.folder(spec).path)" : "installé mais non conforme"); exit(ModelFiles.verified(spec) ? 0 : 1) }
        catch { print("échec : \(error.localizedDescription)"); exit(1) }
    }
    dispatchMain()
}

// `mSLICE --iso-run <entrée.wav> <sortie.wav>` : isolation de voix de macOS seule, sans fenêtre (banc d'essai de la qualité de la voix).
if let i = CommandLine.arguments.firstIndex(of: "--iso-run"), CommandLine.arguments.indices.contains(i + 2) {
    let inp = URL(fileURLWithPath: CommandLine.arguments[i + 1]), out = URL(fileURLWithPath: CommandLine.arguments[i + 2])
    Task { @MainActor in
        let ok = await VoiceIsolation.run(input: inp, output: out, job: AnalysisJob(), progress: { _ in })
        print(ok ? "OK" : "ÉCHEC"); exit(ok ? 0 : 1)
    }
    dispatchMain()
}

// `mSLICE --melband-run <entrée.wav> <sortie.wav>` : isolation haute qualité (Mel-Band RoFormer) sans fenêtre ; le modèle doit être installé (`--install-model <zip> melband`).
if let i = CommandLine.arguments.firstIndex(of: "--melband-run"), CommandLine.arguments.indices.contains(i + 2) {
    let a = URL(fileURLWithPath: CommandLine.arguments[i + 1]), b = URL(fileURLWithPath: CommandLine.arguments[i + 2])
    Task { @MainActor in
        let work = FileManager.default.temporaryDirectory.appendingPathComponent("mb-test-\(UUID().uuidString.prefix(6))")
        try? FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: work) }
        ModelLocate.locate(ModelCatalog.melband)
        let t0 = Date(); let ok = await MelBand.run(input: a, output: b, work: work, job: AnalysisJob(), progress: { p in FileHandle.standardError.write(Data(String(format: "\r%3d %%", Int(p * 100)).utf8)) })
        print(ok ? "\nOK : \(String(format: "%.1f", Date().timeIntervalSince(t0))) s" : "\nÉCHEC"); exit(ok ? 0 : 1)
    }
    dispatchMain()
}

// `mSLICE --dfn-run <entrée.wav (48 kHz mono)> <sortie.wav>` : débruitage DeepFilterNet3 sans fenêtre (essais de fidélité), sortie en flottants.
if let i = CommandLine.arguments.firstIndex(of: "--dfn-run"), CommandLine.arguments.indices.contains(i + 2) {
    let a = URL(fileURLWithPath: CommandLine.arguments[i + 1]), b = URL(fileURLWithPath: CommandLine.arguments[i + 2])
    guard let d = DeepFilterNet() else { print("modèle introuvable (MSLICE_DFN_MODEL)"); exit(1) }
    let t0 = Date(); let ok = d.run(input: a, output: b, job: AnalysisJob(), float32: true) { _ in }
    print(ok ? "OK : \(String(format: "%.2f", Date().timeIntervalSince(t0))) s" : "ÉCHEC"); exit(ok ? 0 : 1)
}

// `mSLICE --silence-info <fichier> [intensité 0…1]` : niveau sonore, seuil relatif, silences trouvés et durée gagnée en fusionnant le fichier entier.
if let i = CommandLine.arguments.firstIndex(of: "--silence-info"), CommandLine.arguments.indices.contains(i + 1) {
    let url = URL(fileURLWithPath: CommandLine.arguments[i + 1])
    let intensity = CommandLine.arguments.indices.contains(i + 2) ? Double(CommandLine.arguments[i + 2]) ?? 0.5 : 0.5
    Task { @MainActor in
        guard let info = Probe.read(url) else { print("sonde impossible"); exit(1) }
        let t0 = Date()
        guard let lp = await LoudnessProfile.measure(info) else { print("aucun son"); exit(1) }
        let mesure = Date().timeIntervalSince(t0)
        for step in [0.0, 0.25, 0.5, 0.75, 1.0] where CommandLine.arguments.count <= i + 2 || step == intensity {
            let r = lp.silences(intensity: step), keep = LoudnessProfile.params(step).keep
            let t = Silence.tighten([Segment(start: 0, end: info.duration)], silences: r, keep: keep, inside: true)
            print(String(format: "intensité %.2f : seuil %.1f dB (bruit de fond %.1f, crêtes %.1f), %d silences (%.2f s), %d prises, %.2f s gardées sur %.2f s", step, lp.threshold(step), lp.floorDB, lp.peakDB, r.count, r.reduce(0) { $0 + $1.end - $1.start }, t.count, t.reduce(0) { $0 + $1.duration }, info.duration))
        }
        if CommandLine.arguments.count > i + 3 { for z in lp.silences(intensity: intensity) { print(String(format: "  silence %.2f → %.2f (%.2f s)", z.start, z.end, z.end - z.start)) } }
        print(String(format: "mesure du niveau : %.2f s", mesure))
        exit(0)
    }
    dispatchMain()
}

// `mSLICE --clean-build <fichier> <sortie.flac>` : fabrique la piste « voix seules » d'un fichier sans fenêtre (mesures de synchronisation).
if let i = CommandLine.arguments.firstIndex(of: "--clean-build"), CommandLine.arguments.indices.contains(i + 2) {
    let url = URL(fileURLWithPath: CommandLine.arguments[i + 1]), out = URL(fileURLWithPath: CommandLine.arguments[i + 2])
    Task { @MainActor in
        guard let info = Probe.read(url) else { print("sonde impossible"); exit(1) }
        let t0 = Date()
        let ok = await CleanVoice.build(info, job: AnalysisJob(), slot: false) { _ in }
        guard ok, CleanVoice.exists(info) else { print("ÉCHEC"); exit(1) }
        try? FileManager.default.removeItem(at: out)
        try? FileManager.default.copyItem(at: CleanVoice.url(info), to: out)
        print(String(format: "OK : %.1f s", Date().timeIntervalSince(t0))); exit(0)
    }
    dispatchMain()
}

// `mSLICE --voice-dump <fichier> <sortie.json>` : empreintes de voix (une par fenêtre) et regroupement actuel, pour étudier le regroupement hors de l'appli (banc d'essai).
if let i = CommandLine.arguments.firstIndex(of: "--voice-dump"), CommandLine.arguments.indices.contains(i + 2) {
    let url = URL(fileURLWithPath: CommandLine.arguments[i + 1]), out = URL(fileURLWithPath: CommandLine.arguments[i + 2])
    Task { @MainActor in
        guard let info = Probe.read(url) else { print("sonde impossible"); exit(1) }
        guard let v = await VoiceAnalyzer.run(info, job: AnalysisJob(), slot: false, progress: { _ in }) else { print("ÉCHEC (modèle de voix installé ?)"); exit(1) }
        var rows: [[String: Any]] = []
        for k in 0 ..< v.count { rows.append(["t": Double(v.t[k]), "g": Int(v.group[k]), "v": v.vector(k).map { Double($0) }]) }
        let d = try? JSONSerialization.data(withJSONObject: ["duration": v.duration, "window": VoiceIndex.window, "hop": VoiceIndex.hop, "windows": rows])
        try? d?.write(to: out)
        print("OK : \(v.count) fenêtres, \(v.voices().count) voix, \(String(format: "%.1f", v.seconds)) s"); exit(0)
    }
    dispatchMain()
}

// `mSLICE --embed-ranges <audio> <plages.json> <sortie.json> [pas]` : empreintes de voix à l'intérieur de segments donnés ([[début, fin], …]) ; banc d'essai des voix.
if let i = CommandLine.arguments.firstIndex(of: "--embed-ranges"), CommandLine.arguments.indices.contains(i + 3) {
    let url = URL(fileURLWithPath: CommandLine.arguments[i + 1]), ranges = URL(fileURLWithPath: CommandLine.arguments[i + 2]), out = URL(fileURLWithPath: CommandLine.arguments[i + 3])
    let hop = CommandLine.arguments.indices.contains(i + 4) ? Double(CommandLine.arguments[i + 4]) ?? 0.5 : 0.5
    guard let embedder = VoiceEmbedder(), let x = AudioSamples.load(url: url), let d = try? Data(contentsOf: ranges), let r = try? JSONSerialization.jsonObject(with: d) as? [[Double]] else { print("ÉCHEC"); exit(1) }
    var res: [[[String: Any]]] = []
    for s in r where s.count == 2 { res.append(SegmentEmbedding.embed(x, start: s[0], end: s[1], hop: hop, embedder: embedder).map { ["t": $0.t, "v": $0.v.map { Double($0) }] }) }
    try? JSONSerialization.data(withJSONObject: res).write(to: out)
    print("OK : \(res.count) segments, \(res.reduce(0) { $0 + $1.count }) empreintes"); exit(0)
}

// `mSLICE --line-votes <index.msvoices> <audio> <plages.json> <sortie.json>` : vote de voix de chaque réplique (profils tirés de l'index donné) ; banc d'essai des voix.
if let i = CommandLine.arguments.firstIndex(of: "--line-votes"), CommandLine.arguments.indices.contains(i + 4) {
    let a = CommandLine.arguments
    guard let d = try? Data(contentsOf: URL(fileURLWithPath: a[i + 1])), let v = VoiceIndex(serialized: d), let profiles = VoiceProfiles.build(v), let embedder = VoiceEmbedder(),
          let rd = try? Data(contentsOf: URL(fileURLWithPath: a[i + 3])), let r = try? JSONSerialization.jsonObject(with: rd) as? [[Double]],
          let found = SegmentEmbedding.embedRanges(url: URL(fileURLWithPath: a[i + 2]), ranges: r.map { (start: $0[0], end: $0[1]) }, embedder: embedder) else { print("ÉCHEC"); exit(1) }
    let rows: [[String: Any]] = found.map { e in
        guard let c = profiles.classify(e.map(\.v)) else { return ["voice": -1] }
        return ["voice": Int(c.voice), "sim": Double(c.sim), "margin": Double(c.margin), "confident": c.confident]
    }
    try? JSONSerialization.data(withJSONObject: rows).write(to: URL(fileURLWithPath: a[i + 4]))
    print("OK : \(rows.count) répliques, \(profiles.ids.count) voix"); exit(0)
}

// `mSLICE --voice-moments <fichier> <sortie.json>` : voix reconnues et leurs moments (nouveau calcul précis, avec le niveau sonore) ; banc d'essai des voix.
if let i = CommandLine.arguments.firstIndex(of: "--voice-moments"), CommandLine.arguments.indices.contains(i + 2) {
    let url = URL(fileURLWithPath: CommandLine.arguments[i + 1]), out = URL(fileURLWithPath: CommandLine.arguments[i + 2])
    Task { @MainActor in
        guard let info = Probe.read(url) else { print("sonde impossible"); exit(1) }
        guard let v = await VoiceAnalyzer.run(info, job: AnalysisJob(), slot: false, progress: { _ in }) else { print("ÉCHEC (modèle de voix installé ?)"); exit(1) }
        let lp = await LoudnessProfile.measure(info)
        var res: [[String: Any]] = []
        for s in v.voices() {
            res.append(["id": Int(s.id), "seconds": s.seconds, "moments": v.moments(of: s.id, profile: lp).map { [$0.start, $0.end] }, "raw": v.intervals(of: s.id).map { [$0.start, $0.end] }])
        }
        let ambiguous = v.group.filter { $0 < 0 }.count
        try? JSONSerialization.data(withJSONObject: ["voices": res, "windows": v.count, "ambiguous": ambiguous]).write(to: out)
        print("OK : \(v.voices().count) voix, \(ambiguous) fenêtres ambiguës sur \(v.count)"); exit(0)
    }
    dispatchMain()
}

let app = NSApplication.shared
let delegate = MainActor.assumeIsolated { AppDelegate() }
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()

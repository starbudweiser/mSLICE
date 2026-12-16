// mSLICE — modèles externes OPTIONNELS : catalogue et fichiers installés. Partagé avec le processus d'analyse (`mslice-mcp`), qui doit retrouver
// et VÉRIFIER le modèle sans dépendre de l'interface. Le téléchargement et l'installation sont dans `ModelStore.swift` (appli seulement).
//
// Un modèle est soit un fichier unique (`model.bin`), soit une archive Core ML (zip d'un `.mlpackage`) décompressée puis compilée à l'installation :
// il reste alors `model.mlmodelc`, la licence et la notice. Le manifeste (`manifest.json`) note l'empreinte SHA-256 de l'archive téléchargée et, pour
// une archive Core ML, l'empreinte de l'arbre de fichiers compilé : avant de CHARGER un modèle, `verified` la recalcule.
import CryptoKit
import Foundation

struct ModelSpec: Identifiable, Sendable {
    enum Kind: Sendable { case file, coreMLArchive }
    let id: String
    let sizeMB: Int
    let url: URL?                 // nil : modèle pas encore retenu
    let sha256: String?           // hexadécimal minuscule
    let license: String
    var kind: Kind = .file
    var pins: ModelPins? = nil    // reconnaissance par contenu d'un exemplaire déjà présent, et installation dans le dossier partagé
    var available: Bool { url != nil && sha256 != nil }
}

enum ModelCatalog {
    /// Personnages (visages) : AuraFace-v1 de fal.ai (ArcFace ResNet-100, Apache 2.0), converti en Core ML 8 bits, hébergé dans une release du dépôt
    /// public `starbudweiser/mSLICE-models`. Le fichier ne change plus : toute nouvelle conversion = nouvelle release et nouvelle empreinte.
    static let characters = ModelSpec(
        id: "characters", sizeMB: 60,
        url: URL(string: "https://github.com/starbudweiser/mSLICE-models/releases/download/characters-auraface-1/AuraFace-CoreML-8bit.zip"),
        sha256: "2c1d331d88b4b7544a5835b810e6ca7203fcfc7d04b0be614787b4012331277b",
        license: "Apache 2.0 (AuraFace, fal.ai)", kind: .coreMLArchive,
        pins: ModelPins(folder: "AuraFace-1", weightSize: 65_350_656, weightSHA: "69262971e8b1daf59cdb747ab5820bbffba3be8cea6b2cbd7dd20ae273aaffca",
                        trees: ["817fdebf4a70d6b1c93efa715da6f9e93c73e76b6a3fdda28d66c6fe5a07b808"]))
    /// Voix : CAM++ (3D-Speaker, Alibaba, Apache 2.0, entraîné sur VoxCeleb), converti en Core ML 32 bits (aucun réentraînement), hébergé dans une release du
    /// dépôt public `starbudweiser/mSLICE-models`. L'adresse n'existe qu'une fois la release `voices-campplus-1` publiée (avec l'accord de Stéphan) ; en attendant, installation locale par `--install-model <zip> voices`.
    static let voices = ModelSpec(
        id: "voices", sizeMB: 27,
        url: URL(string: "https://github.com/starbudweiser/mSLICE-models/releases/download/voices-campplus-1/CAMPPlus-CoreML.zip"),
        sha256: "7876dfbfd9df44110e7b94fc1bbee209b92726ff1a91ffe2acf1cfe6dd99dff6",
        license: "Apache 2.0 (CAM++, 3D-Speaker)", kind: .coreMLArchive,
        pins: ModelPins(folder: "CAMPPlus-1", weightSize: 28_983_552, weightSHA: "8a5e6163e00ec68dbdb5fa8bd20048ecfc6da1e3d3597873e0d31ff2a15e3a12",
                        trees: ["4579ff1e55f2845c95313a99d53b5829d2b8b8332bbc4f914d7675b08a7bfd98"]))
    /// Isolation de la voix haute qualité : Mel-Band RoFormer (poids Kimberley Jensen, MIT ; code lucidrains/audio-separator, MIT), converti en Core ML 16 bits (normes en 32 bits),
    /// avec `bands.json` (regroupement des bandes de fréquence). Même fichier que celui de mSOUND, publié dans la release `modele-melband-3` du dépôt `starbudweiser/mSOUND`.
    static let melband = ModelSpec(
        id: "melband", sizeMB: 404,
        url: URL(string: "https://github.com/starbudweiser/mSOUND/releases/download/modele-melband-3/MelBandRoformer-3.zip"),
        sha256: "95150f137af72cec7077f201e074c286a1f17d423683e0ef5dd481aaa0d9a0b5",
        license: "MIT (Mel-Band RoFormer, Kimberley Jensen)", kind: .coreMLArchive,
        pins: ModelPins(folder: "MelBandRoformer-3", weightSize: 456_675_616, weightSHA: "218f95303e75d6ae3f69e83670f561acb70e2ca22dd57c9d11cbaa91149790ab",
                        trees: ["e8536c0c80dde3f64adbd90d035692febf80cb4cbf5f648d06a33c71d5395d90"],
                        package: ["Manifest.json": "02839277ab5bb2f853787debed0360829f7be5ce744863be6a195cb0b518489c",
                                  "Data/com.apple.CoreML/model.mlmodel": "8f87e12699e61662edb6ec5fa155548f028cf7d708be41f213f9d95a43ff2a46",
                                  "Data/com.apple.CoreML/weights/weight.bin": "218f95303e75d6ae3f69e83670f561acb70e2ca22dd57c9d11cbaa91149790ab"],
                        bandsSHA: "6f70eaeaf6813348c44232cd132c9012bcacf1d4d5a79038105058ce15b38f1c"))
    static let all = [characters, voices, melband]
}

struct ModelRejected: LocalizedError { let errorDescription: String? }

enum ModelFiles {
    /// `MSLICE_MODEL_DIR` redirige le dossier (essais).
    static var dir: URL {
        let d: URL
        if let t = ProcessInfo.processInfo.environment["MSLICE_MODEL_DIR"] { d = URL(fileURLWithPath: t, isDirectory: true) }
        else { d = Env.supportDir.appendingPathComponent("models", isDirectory: true) }
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }
    static func folder(_ spec: ModelSpec) -> URL { dir.appendingPathComponent(spec.id, isDirectory: true) }
    static func file(_ spec: ModelSpec) -> URL { folder(spec).appendingPathComponent("model.bin") }
    static func compiled(_ spec: ModelSpec) -> URL { folder(spec).appendingPathComponent("model.mlmodelc", isDirectory: true) }
    static func manifestURL(_ spec: ModelSpec) -> URL { folder(spec).appendingPathComponent("manifest.json") }

    static func manifest(_ spec: ModelSpec) -> [String: Any]? {
        guard let d = try? Data(contentsOf: manifestURL(spec)) else { return nil }
        return (try? JSONSerialization.jsonObject(with: d)) as? [String: Any]
    }

    /// Installation dans le dossier propre : manifeste conforme au catalogue (empreinte de l'archive) et taille notée.
    static func isOwn(_ spec: ModelSpec) -> Bool {
        guard let want = spec.sha256, let o = manifest(spec), o["sha256"] as? String == want else { return false }
        let fm = FileManager.default
        switch spec.kind {
        case .file:
            guard fm.fileExists(atPath: file(spec).path), let size = (try? fm.attributesOfItem(atPath: file(spec).path)[.size] as? Int64), (o["size"] as? NSNumber)?.int64Value == size else { return false }
            return true
        case .coreMLArchive:
            var isDir: ObjCBool = false
            return fm.fileExists(atPath: compiled(spec).path, isDirectory: &isDir) && isDir.boolValue && ((o["tree"] as? String)?.count == 64)
        }
    }

    /// Utilisable : installé dans le dossier propre, ou exemplaire reconnu ailleurs (`ModelLocate`). Contrôle rapide ; avant de CHARGER un modèle, `verified` recalcule l'empreinte.
    static func isInstalled(_ spec: ModelSpec) -> Bool { isOwn(spec) || ModelLocate.record(spec) != nil }

    /// Modèle compilé à charger, et `bands.json` qui l'accompagne.
    static func active(_ spec: ModelSpec) -> URL { !isOwn(spec) ? ModelLocate.record(spec).map { URL(fileURLWithPath: $0.compiled, isDirectory: true) } ?? compiled(spec) : compiled(spec) }
    static func bands(_ spec: ModelSpec) -> URL { !isOwn(spec) ? ModelLocate.record(spec)?.bands.map { URL(fileURLWithPath: $0) } ?? folder(spec).appendingPathComponent("bands.json") : folder(spec).appendingPathComponent("bands.json") }
    /// Dossier du modèle quand il n'appartient pas à l'appli (jamais supprimé par elle).
    static func external(_ spec: ModelSpec) -> URL? { isOwn(spec) ? nil : ModelLocate.record(spec).map { URL(fileURLWithPath: $0.folder, isDirectory: true) } }

    /// Recalcule l'empreinte du modèle : à faire avant de l'utiliser (un fichier remplacé ou corrompu n'est jamais chargé).
    static func verified(_ spec: ModelSpec) -> Bool {
        if isOwn(spec) {
            guard let want = spec.sha256, let o = manifest(spec) else { return false }
            switch spec.kind {
            case .file: return (try? hash(of: file(spec))) == want.lowercased()
            case .coreMLArchive: return (try? treeHash(of: compiled(spec))) == (o["tree"] as? String)
            }
        }
        guard let f = ModelLocate.record(spec) else { return false }
        // exemplaire modifié depuis sa reconnaissance : oublié, la prochaine recherche le recontrôlera
        guard (try? treeHash(of: URL(fileURLWithPath: f.compiled, isDirectory: true))) == f.tree else { ModelLocate.forget(spec); return false }
        if let want = spec.pins?.bandsSHA { return f.bands.flatMap { try? hash(of: URL(fileURLWithPath: $0)) } == want }
        return true
    }

    /// Adresse acceptée : HTTPS, ou HTTP vers cette machine (essais).
    static func allowed(_ u: URL) -> Bool {
        if u.scheme == "https" { return true }
        return u.scheme == "http" && ["127.0.0.1", "localhost", "::1"].contains(u.host ?? "")
    }

    static func hash(of url: URL) throws -> String {
        let h = try FileHandle(forReadingFrom: url); defer { try? h.close() }
        var hasher = SHA256()
        while let d = try h.read(upToCount: 1 << 20), !d.isEmpty { hasher.update(data: d) }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }

    /// Empreinte d'un dossier : chemins relatifs triés, tailles et contenus. Refuse tout ce qui n'est ni fichier ni dossier (liens symboliques compris).
    static func treeHash(of root: URL) throws -> String {
        let fm = FileManager.default
        var files: [String] = []
        func walk(_ rel: String) throws {
            let dir = rel.isEmpty ? root.path : root.path + "/" + rel
            for name in try fm.contentsOfDirectory(atPath: dir).sorted() {
                let r = rel.isEmpty ? name : rel + "/" + name
                switch try fm.attributesOfItem(atPath: root.path + "/" + r)[.type] as? FileAttributeType {
                case .typeDirectory: try walk(r)
                case .typeRegular: files.append(r)
                default: throw ModelRejected(errorDescription: "entry type")
                }
            }
        }
        try walk("")
        var hasher = SHA256()
        for r in files {
            let u = root.appendingPathComponent(r)
            let size = (try fm.attributesOfItem(atPath: u.path)[.size] as? UInt64) ?? 0
            hasher.update(data: Data(r.utf8)); hasher.update(data: Data([0]))
            withUnsafeBytes(of: size.littleEndian) { hasher.update(bufferPointer: $0) }
            let h = try FileHandle(forReadingFrom: u); defer { try? h.close() }
            while let d = try h.read(upToCount: 1 << 20), !d.isEmpty { hasher.update(data: d) }
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }
}

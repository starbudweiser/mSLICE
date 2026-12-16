// mSLICE — un seul exemplaire de chaque modèle sur le Mac : recherche d'un modèle déjà présent (dossier choisi dans les réglages, dossiers centraux comme
// « ~/Modèles IA », dossier de l'appli et de ses voisines, caches d'outils), identifié par son contenu (taille puis SHA-256), jamais par le nom du dossier.
// Hors du dossier propre de l'appli, on lit seulement : rien n'est supprimé ni écrasé. Partagé avec `mslice-mcp`.
import CoreML
import CryptoKit
import Foundation

/// Ce qui permet de reconnaître un modèle par son contenu.
struct ModelPins: Sendable {
    let folder: String                       // nom du dossier dans le dossier partagé
    let weightSize: Int64
    let weightSHA: String                    // même fichier dans le paquet (.mlpackage) et dans le modèle compilé (.mlmodelc)
    let trees: Set<String>                   // empreintes connues du modèle compilé
    var package: [String: String] = [:]      // fichiers du .mlpackage (chemin relatif → SHA-256) : permet de le compiler nous-mêmes
    var bandsSHA: String?                    // fichier `bands.json` à côté du modèle
}

/// Modèle utilisable, hors installation classique : noté dans le dossier propre (`found.json`).
struct FoundModel: Codable, Equatable {
    var folder: String                       // dossier où se trouve le modèle (montré dans les réglages)
    var compiled: String
    var bands: String?
    var tree: String                         // empreinte du modèle compilé, recalculée avant chaque chargement
    var size: Int64                          // taille et date du fichier de poids : contrôle rapide de présence
    var date: Double
}

enum ModelLocate {
    static let centralNames = ["Modèles IA", "AI Models", "Modelos IA", "Modelli IA", "Models", "AI-Models"]
    private static let skipped: Set<String> = ["node_modules", "site-packages", "venv", "__pycache__"]
    private static let maxDepth = 6
    static let folderKey = "models.folder"
    private static let lock = NSRecursiveLock()

    private static var env: [String: String] { ProcessInfo.processInfo.environment }
    /// Essais : `MSLICE_MODEL_DIR` isole l'appli (aucune recherche ailleurs), sauf dossier partagé d'essai `MSLICE_SHARED_DIR`.
    private static var isolated: Bool { env["MSLICE_MODEL_DIR"] != nil }
    private static var home: URL { URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true) }

    private static func isDirectory(_ u: URL) -> Bool { var d: ObjCBool = false; return FileManager.default.fileExists(atPath: u.path, isDirectory: &d) && d.boolValue }

    /// Dossier choisi dans les réglages.
    static var chosenDir: URL? {
        if isolated { return nil }
        guard let p = Env.pref(folderKey) as? String, !p.isEmpty else { return nil }
        let u = URL(fileURLWithPath: p, isDirectory: true)
        return isDirectory(u) ? u : nil
    }

    private static var centralDirs: [URL] { centralNames.map { home.appendingPathComponent($0, isDirectory: true) }.filter(isDirectory) }

    /// Dossier partagé : choix de l'utilisateur, sinon dossier central détecté ; `nil` : le dossier de l'appli.
    static var sharedDir: URL? {
        if let t = env["MSLICE_SHARED_DIR"] { return URL(fileURLWithPath: t, isDirectory: true) }
        if isolated { return nil }
        return chosenDir ?? centralDirs.first
    }

    /// Ordre de priorité : dossier partagé, dossier de l'appli et de ses voisines, caches d'outils.
    static var roots: [URL] {
        if isolated { return env["MSLICE_SHARED_DIR"].map { [URL(fileURLWithPath: $0, isDirectory: true)] } ?? [] }
        let support = home.appendingPathComponent("Library/Application Support", isDirectory: true)
        let hf = env["HF_HUB_CACHE"].map { URL(fileURLWithPath: $0) } ?? env["HF_HOME"].map { URL(fileURLWithPath: $0).appendingPathComponent("hub") } ?? home.appendingPathComponent(".cache/huggingface/hub")
        var r = (chosenDir.map { [$0] } ?? []) + centralDirs
        r += ["mSLICE/models", "mSLICE DEV/models", "mSOUND/Models"].map { support.appendingPathComponent($0, isDirectory: true) }
        r += [hf, home.appendingPathComponent("ComfyUI/models")]
        return r
    }

    // MARK: Modèles notés

    private static var recordURL: URL { ModelFiles.dir.appendingPathComponent("found.json") }
    private static func records() -> [String: FoundModel] {
        guard let d = try? Data(contentsOf: recordURL) else { return [:] }
        return (try? JSONDecoder().decode([String: FoundModel].self, from: d)) ?? [:]
    }
    private static func save(_ id: String, _ found: FoundModel?) {
        lock.lock(); defer { lock.unlock() }
        var all = records()
        guard all[id] != found else { return }
        all[id] = found
        try? JSONEncoder().encode(all).write(to: recordURL, options: .atomic)
    }

    private static func stamp(_ u: URL) -> (size: Int64, date: Double)? {
        guard let a = try? FileManager.default.attributesOfItem(atPath: u.path), a[.type] as? FileAttributeType == .typeRegular, let s = a[.size] as? Int64 else { return nil }
        return (s, (a[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0)
    }

    /// Modèle noté et toujours en place (contrôle rapide, sans lire les poids).
    static func record(_ spec: ModelSpec) -> FoundModel? {
        guard spec.pins != nil, let f = records()[spec.id], let s = stamp(URL(fileURLWithPath: f.compiled).appendingPathComponent("weights/weight.bin")),
              s.size == f.size, s.date == f.date, f.bands.map({ FileManager.default.fileExists(atPath: $0) }) ?? true else { return nil }
        return f
    }

    static func forget(_ spec: ModelSpec) { save(spec.id, nil) }

    /// Note un modèle compilé dont le contenu vient d'être contrôlé (ou que l'appli vient d'installer elle-même).
    static func remember(_ spec: ModelSpec, folder: URL, compiled: URL, bands: URL?, tree: String) {
        guard let s = stamp(compiled.appendingPathComponent("weights/weight.bin")) else { return }
        save(spec.id, FoundModel(folder: folder.path, compiled: compiled.path, bands: bands?.path, tree: tree, size: s.size, date: s.date))
    }

    // MARK: Recherche

    /// Fichiers ordinaires d'une taille donnée (les dossiers liés ne sont pas suivis).
    private static func collect(_ dir: URL, size: Int64, depth: Int, into out: inout [URL]) {
        guard let entries = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.isDirectoryKey, .isRegularFileKey, .fileSizeKey]) else { return }
        for e in entries.sorted(by: { $0.path < $1.path }) {
            let v = try? e.resourceValues(forKeys: [.isDirectoryKey, .isRegularFileKey, .fileSizeKey])
            if v?.isDirectory == true {
                let n = e.lastPathComponent
                if depth < maxDepth, !n.hasPrefix("."), !skipped.contains(n) { collect(e, size: size, depth: depth + 1, into: &out) }
            } else if v?.isRegularFile == true, Int64(v?.fileSize ?? -1) == size { out.append(e) }
        }
    }

    private static func up(_ u: URL, _ n: Int) -> URL { (0 ..< n).reduce(u) { x, _ in x.deletingLastPathComponent() } }

    /// Cherche un modèle déjà présent sur le Mac ; vrai s'il est utilisable (déjà installé compris). Lit des fichiers entiers : hors du fil principal.
    @discardableResult
    static func locate(_ spec: ModelSpec) -> Bool {
        lock.lock(); defer { lock.unlock() }
        if ModelFiles.isInstalled(spec) { return true }
        guard let pins = spec.pins else { return false }
        var packages: [(dir: URL, package: URL, bands: URL?)] = []
        for root in roots {
            var weights: [URL] = []
            collect(root, size: pins.weightSize, depth: 0, into: &weights)
            for w in weights where (try? ModelFiles.hash(of: w)) == pins.weightSHA {
                let isPackage = w.path.hasSuffix("/Data/com.apple.CoreML/weights/weight.bin")
                let model = up(w, isPackage ? 4 : 2), dir = model.deletingLastPathComponent()
                var bands: URL?
                if let want = pins.bandsSHA {
                    let b = dir.appendingPathComponent("bands.json")
                    guard stamp(b) != nil, (try? ModelFiles.hash(of: b)) == want else { continue }
                    bands = b
                }
                if isPackage { packages.append((dir, model, bands)); continue }
                guard let tree = try? ModelFiles.treeHash(of: model), pins.trees.contains(tree) else { continue }
                remember(spec, folder: dir, compiled: model, bands: bands, tree: tree)
                if ModelFiles.isInstalled(spec) { return true }
            }
        }
        // Pas de modèle compilé reconnu : on compile un paquet vérifié fichier par fichier, dans le dossier propre.
        for c in packages where !pins.package.isEmpty {
            guard pins.package.allSatisfy({ (try? ModelFiles.hash(of: c.package.appendingPathComponent($0.key))) == $0.value }) else { continue }
            let fm = FileManager.default, own = ModelFiles.folder(spec)
            let work = own.appendingPathComponent("model.mlmodelc", isDirectory: true)
            guard let tmp = try? MLModel.compileModel(at: c.package) else { continue }
            defer { try? fm.removeItem(at: tmp) }
            try? fm.createDirectory(at: own, withIntermediateDirectories: true)
            try? fm.removeItem(at: work)
            guard (try? fm.moveItem(at: tmp, to: work)) != nil, let tree = try? ModelFiles.treeHash(of: work) else { continue }
            remember(spec, folder: c.dir, compiled: work, bands: c.bands, tree: tree)
            if ModelFiles.isInstalled(spec) { return true }
        }
        return false
    }

    static func locateAll() { for spec in ModelCatalog.all { locate(spec) } }

    /// Dossier du dossier partagé où installer un modèle téléchargé ; `nil` : dossier de l'appli (aucun dossier partagé, ou emplacement déjà occupé).
    static func shareTarget(_ spec: ModelSpec) -> URL? {
        guard let pins = spec.pins, let shared = sharedDir, isDirectory(shared) else { return nil }
        let t = shared.appendingPathComponent(pins.folder, isDirectory: true)
        return FileManager.default.fileExists(atPath: t.path) ? nil : t
    }
}

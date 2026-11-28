// mSLICE — mémoire des fichiers : ceux qui étaient ouverts (rouverts au lancement) et l'historique des fichiers précédents (purgeable). Chemins seulement, dans les préférences.
import Foundation

enum FileMemory {
    private static let openKey = "files.open", currentKey = "files.current", historyKey = "files.history"
    static let maxHistory = 40
    private static var ud: UserDefaults { .standard }

    static var open: [String] { (ud.stringArray(forKey: openKey) ?? []).filter { exists($0) } }
    static var current: String? { ud.string(forKey: currentKey) }
    static var history: [String] { ud.stringArray(forKey: historyKey) ?? [] }

    static func exists(_ path: String) -> Bool { var d: ObjCBool = false; return FileManager.default.fileExists(atPath: path, isDirectory: &d) && !d.boolValue }

    static func saveOpen(_ paths: [String], current: String?) { ud.set(paths, forKey: openKey); ud.set(current, forKey: currentKey) }

    /// Le fichier passe en tête de l'historique (sans doublon, au plus `maxHistory`).
    static func remember(_ path: String) {
        var h = history.filter { $0 != path }
        h.insert(path, at: 0)
        ud.set(Array(h.prefix(maxHistory)), forKey: historyKey)
    }
    static func forget(_ path: String) { ud.set(history.filter { $0 != path }, forKey: historyKey) }
    /// Vide l'historique. Les fichiers eux-mêmes et leurs analyses ne sont pas touchés.
    static func purge() { ud.removeObject(forKey: historyKey) }
}

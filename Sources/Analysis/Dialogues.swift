// mSLICE — répliques d'un fichier (onglet « Dialogues ») : une réplique = un début, une fin, un texte, éventuellement le nom écrit dans les sous-titres
// (« STEVE : … »), un drapeau « écartée » et un drapeau « corrigée ». Gardées à côté de l'index d'analyse (même clé, extension .msdialog), versionnées.
// Sans interface : partagé avec `mslice-mcp`.
import Foundation

struct DialogueLine: Codable, Identifiable, Equatable, Sendable {
    var id = UUID()
    var start: Double
    var end: Double
    var text: String
    var who: String?                       // nom donné par les sous-titres (SDH, acteur ASS, balise <v> WebVTT)
    var discarded = false
    var corrected = false
    var speaker: String?                   // protagoniste attribué (« p3 » : personnage, « v2 » : voix seule), voir Speakers.swift
    var manual: Bool?                      // personnage choisi par l'utilisateur : l'attribution automatique n'y touche plus
    var duration: Double { max(end - start, 0) }
}

/// D'où vient le texte : sous-titres (intégrés ou fichier) ou transcription de macOS.
enum DialogueKind: String, Codable, Sendable { case subtitles, transcript }

struct DialogueSet: Codable, Equatable, Sendable {
    static let currentVersion = 1
    var version = DialogueSet.currentVersion
    var duration: Double
    var created = Date()
    var kind: DialogueKind
    var detail = ""                        // piste ou fichier choisi, ou langue de la transcription
    var language = ""
    var lines: [DialogueLine] = []
    var voted: Bool? = nil                 // attribution affinée par le vote de chaque réplique (`LineVoices`) déjà faite une fois
    var aligned: Bool? = nil               // débuts et fins recalés sur la parole réelle (niveau sonore) : la transcription place souvent le début de la réplique dans le silence qui précède
    var castTitle: String?                 // titre et épisode de l'envoi à mCASTING, gardés pour la prochaine fois
    var castEpisode: String?

    var active: [DialogueLine] { lines.filter { !$0.discarded } }

    // MARK: Corrections (logique pure, essayée par `--selftest-dialogues`)

    mutating func setText(_ id: UUID, _ raw: String) {
        guard let i = lines.firstIndex(where: { $0.id == id }) else { return }
        let t = DialogueText.sanitize(raw)
        guard !t.isEmpty, t != lines[i].text else { return }
        lines[i].text = t; lines[i].corrected = true
    }

    mutating func setDiscarded(_ id: UUID, _ value: Bool) {
        if let i = lines.firstIndex(where: { $0.id == id }) { lines[i].discarded = value }
    }

    /// Personnage choisi à la main : un protagoniste (`speaker`), un nom libre (`name`) ou aucun (les deux nil).
    mutating func setSpeaker(_ id: UUID, speaker: String?, name: String?) {
        guard let i = lines.firstIndex(where: { $0.id == id }) else { return }
        let n = name.map { DialogueText.sanitize($0) }.flatMap { String($0.prefix(40)) }.flatMap { $0.isEmpty ? nil : $0 }
        lines[i].speaker = n == nil ? speaker : nil
        lines[i].who = n
        lines[i].manual = true
    }

    /// Fusionne des répliques qui se suivent (au moins deux, parmi les répliques non écartées) en une seule : début de la première, fin de la dernière, textes mis bout à bout.
    /// Le personnage est celui de la première réplique attribuée à la main, sinon celui de la première. Rend l'identifiant de la réplique fusionnée (celui de la première) ; nil si la sélection ne se suit pas.
    @discardableResult mutating func merge(_ ids: Set<UUID>) -> UUID? {
        let active = lines.indices.filter { !lines[$0].discarded }
        let sel = active.filter { ids.contains(lines[$0].id) }
        guard sel.count >= 2, sel.count == ids.count else { return nil }
        let pos = sel.compactMap { active.firstIndex(of: $0) }
        guard pos.count == sel.count, pos.last! - pos.first! == pos.count - 1 else { return nil }
        let picked = sel.map { lines[$0] }
        var m = picked[0]
        let src = picked.first { $0.manual == true } ?? picked[0]
        m.speaker = src.speaker; m.who = src.who; m.manual = picked.contains { $0.manual == true } ? true : m.manual
        m.start = picked.map(\.start).min()!; m.end = picked.map(\.end).max()!
        m.text = DialogueText.sanitize(picked.map(\.text).joined(separator: " "))
        m.corrected = true
        for i in sel.reversed() { lines.remove(at: i) }
        lines.insert(m, at: sel[0])
        return m.id
    }

    /// Coupe une réplique en deux à la position `offset` (caractères) du texte ; le temps est réparti proportionnellement. Rend l'identifiant de la seconde moitié.
    @discardableResult mutating func split(_ id: UUID, atOffset offset: Int) -> UUID? {
        guard let i = lines.firstIndex(where: { $0.id == id }) else { return nil }
        let chars = Array(lines[i].text)
        guard offset > 0, offset < chars.count else { return nil }
        let a = String(chars[..<offset]).trimmingCharacters(in: .whitespacesAndNewlines)
        let b = String(chars[offset...]).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !a.isEmpty, !b.isEmpty else { return nil }
        let l = lines[i]
        let share = Double(a.count) / Double(a.count + b.count)
        let mid = l.start + (l.end - l.start) * share
        var first = l; first.text = a; first.end = mid; first.corrected = true
        var second = l; second.id = UUID(); second.text = b; second.start = mid; second.corrected = true
        lines[i] = first; lines.insert(second, at: i + 1)
        return second.id
    }
}

enum DialogueText {
    /// Texte d'une réplique : sans caractères de contrôle, espaces réduits, 1 500 caractères au plus.
    static func sanitize(_ s: String) -> String {
        let clean = String(String.UnicodeScalarView(s.unicodeScalars.map { $0.value < 32 || $0.value == 127 ? " " : $0 }))
        let squeezed = clean.split(whereSeparator: { $0 == " " }).joined(separator: " ")
        return String(squeezed.prefix(1500))
    }
}

enum DialogueStore {
    static func url(_ info: MediaInfo) -> URL { AnalysisStore.dir.appendingPathComponent(SessionStore.key(info) + ".msdialog") }

    /// nil si absent, illisible, d'une autre version ou d'un autre fichier (durée) ; les réplique incohérentes sont retirées.
    static func load(_ info: MediaInfo) -> DialogueSet? {
        guard let d = try? Data(contentsOf: url(info)), var s = try? PropertyListDecoder().decode(DialogueSet.self, from: d),
              s.version == DialogueSet.currentVersion, abs(s.duration - info.duration) < 1 else { return nil }
        s.lines = s.lines.filter { $0.start.isFinite && $0.end.isFinite && $0.start >= 0 && $0.end > $0.start && !$0.text.isEmpty }
        return s
    }

    @discardableResult static func save(_ set: DialogueSet, for info: MediaInfo) -> Bool {
        let enc = PropertyListEncoder(); enc.outputFormat = .binary
        guard let d = try? enc.encode(set) else { return false }
        do { try d.write(to: url(info), options: .atomic); return true } catch { return false }
    }

    static func remove(_ info: MediaInfo) { try? FileManager.default.removeItem(at: url(info)) }

    /// Résultat brut d'une transcription, écrit par le processus séparé (`mslice-mcp --dialogues`) puis relu et supprimé par l'appli.
    static func rawURL(_ info: MediaInfo) -> URL { AnalysisStore.dir.appendingPathComponent(SessionStore.key(info) + ".mstranscript") }
}

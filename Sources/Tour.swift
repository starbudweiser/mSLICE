// mSLICE — visite guidée (maquette maquettes/visite.html) : 10 étapes, une carte flottante et un halo sur la zone expliquée.
// Elle ne modifie rien : elle change seulement l'onglet de droite pour montrer l'endroit, et le rétablit à la fin.
// Zone absente (aucun fichier ouvert, pas de morceaux…) : la carte s'ouvre au centre avec une vignette de la zone.
import SwiftUI
import AppKit

// MARK: Étapes et ancres

/// Zones éclairées, déclarées dans l'interface par `.tourAnchor(…)` (aucune coordonnée en dur).
enum TourAnchor: Hashable { case files, cut, blanks, panel, export }

struct TourAnchorKey: PreferenceKey {
    static var defaultValue: [TourAnchor: Anchor<CGRect>] = [:]
    static func reduce(value: inout [TourAnchor: Anchor<CGRect>], nextValue: () -> [TourAnchor: Anchor<CGRect>]) { value.merge(nextValue()) { a, _ in a } }
}

extension View {
    func tourAnchor(_ a: TourAnchor) -> some View { anchorPreference(key: TourAnchorKey.self, value: .bounds) { [a: $0] } }
}

enum TourStep: Int, CaseIterable {
    case welcome, files, cut, blanks, people, dialogues, split, export, library, end

    /// Radical des clés de texte : `tour.<id>.t` (titre), `tour.<id>.b1…bN` (corps).
    var id: String { String(describing: self) }
    /// Nombre de paragraphes ou de puces du corps ; plusieurs = liste à puces.
    var bodyCount: Int {
        switch self { case .files, .cut, .people: 3; case .dialogues, .export: 2; default: 1 }
    }
    /// Onglet de droite à montrer (0 couper, 2 personnes, 3 dialogues) ; `nil` : on n'y touche pas.
    var tab: Int? {
        switch self { case .cut, .blanks, .export: 0; case .people: 2; case .dialogues, .split: 3; default: nil }
    }
    var anchor: TourAnchor? {
        switch self { case .files: .files; case .cut: .cut; case .blanks: .blanks; case .people, .dialogues, .split: .panel; case .export: .export; default: nil }
    }
    var wide: Bool { self == .welcome || self == .end }
    /// Où poser la carte par rapport à la zone, par ordre de préférence.
    var sides: [Edge] {
        switch self { case .files: [.trailing]; case .cut: [.top]; case .library: [.trailing, .bottom]; default: [.leading, .trailing, .top, .bottom] }
    }
    func titleKey() -> String { "tour.\(id).t" }
    func bodyKeys() -> [String] { (1...bodyCount).map { "tour.\(id).b\($0)" } }
}

// MARK: Modèle

@MainActor
final class TourModel: ObservableObject {
    static let shared = TourModel()
    static let seenKey = "tour.seen"
    @Published private(set) var active = false
    @Published private(set) var index = 0
    private var savedTab: Int?
    private var hadSavedTab = false

    var step: TourStep { TourStep.allCases[index] }
    var count: Int { TourStep.allCases.count }

    func start(at i: Int = 0) {
        let ud = UserDefaults.standard
        if !active { hadSavedTab = ud.object(forKey: "rightTab") != nil; savedTab = ud.object(forKey: "rightTab") as? Int }
        ud.set(true, forKey: Self.seenKey)
        index = min(max(i, 0), count - 1); active = true; applyTab()
    }
    func go(_ i: Int) { guard active else { return }; index = min(max(i, 0), count - 1); applyTab() }
    func next() { index == count - 1 ? finish() : go(index + 1) }
    func prev() { go(index - 1) }
    func finish() {
        guard active else { return }
        active = false
        let ud = UserDefaults.standard
        if hadSavedTab, let t = savedTab { ud.set(t, forKey: "rightTab") } else { ud.removeObject(forKey: "rightTab") }
    }
    private func applyTab() { if let t = step.tab { UserDefaults.standard.set(t, forKey: "rightTab") } }

    /// Touches pendant la visite : ← précédent, → ou Retour suivant, Échap quitte ; les autres touches sont avalées.
    func handleKey(keyCode: UInt16) -> Bool {
        guard active else { return false }
        switch keyCode { case 123: prev(); case 124, 36, 76: next(); case 53: finish(); default: break }
        return true
    }
}

// MARK: Calque

struct TourOverlay: View {
    @ObservedObject var tour: TourModel
    let anchors: [TourAnchor: Anchor<CGRect>]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let full = CGRect(origin: .zero, size: geo.size)
            let step = tour.step
            let mockSize = CGSize(width: 460, height: 292)
            let mockRect = CGRect(x: max(30, full.midX - mockSize.width / 2 - 90), y: full.midY - mockSize.height / 2, width: mockSize.width, height: mockSize.height)
            let found: CGRect? = step.anchor.flatMap { anchors[$0] }.map { geo[$0] }
            let target: CGRect? = step == .library ? mockRect : found
            let vignette = step.anchor != nil && found == nil
            let hole: CGRect? = found.map { Self.hole($0, in: full) }
            ZStack(alignment: .topLeading) {
                DimShape(hole: hole ?? CGRect(x: full.midX, y: full.midY, width: 0, height: 0), radius: Theme.rr + 4)
                    .fill(Color.black.opacity(0.62), style: FillStyle(eoFill: true))
                    .contentShape(Rectangle()).onTapGesture {}
                if let h = hole {
                    RoundedRectangle(cornerRadius: Theme.rr + 7, style: .continuous).strokeBorder(Theme.accent, lineWidth: 2)
                        .frame(width: h.width + 6, height: h.height + 6).offset(x: h.minX - 3, y: h.minY - 3).allowsHitTesting(false)
                }
                if step == .library { TourMockSettings().frame(width: mockSize.width, height: mockSize.height).offset(x: mockRect.minX, y: mockRect.minY).allowsHitTesting(false) }
                TourPlacement(target: target, sides: step.sides) { TourCard(tour: tour, step: step, vignette: vignette) }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.28), value: tour.index)
        }
        .transition(.opacity)
    }

    /// Le halo reste dans la fenêtre, avec 4 pt de marge autour de la zone.
    static func hole(_ r: CGRect, in full: CGRect) -> CGRect {
        let x0 = max(7, r.minX - 4), y0 = max(7, r.minY - 4), x1 = min(full.maxX - 7, r.maxX + 4), y1 = min(full.maxY - 7, r.maxY + 4)
        return CGRect(x: x0, y: y0, width: max(x1 - x0, 1), height: max(y1 - y0, 1))
    }
}

/// Voile sombre sur toute la fenêtre, percé d'un trou arrondi (remplissage pair-impair) ; le trou glisse d'une étape à l'autre.
struct DimShape: Shape {
    var hole: CGRect
    var radius: CGFloat
    var animatableData: CGRect.AnimatableData {
        get { hole.animatableData }
        set { hole.animatableData = newValue }
    }
    func path(in rect: CGRect) -> Path {
        var p = Path(rect)
        p.addRoundedRect(in: hole, cornerSize: CGSize(width: radius, height: radius), style: .continuous)
        return p
    }
}

/// Pose la carte : au centre sans zone, sinon sur le premier côté demandé où elle tient sans recouvrir la zone.
struct TourPlacement: Layout {
    var target: CGRect?
    var sides: [Edge]
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize { proposal.replacingUnspecifiedDimensions() }
    func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let v = subviews.first else { return }
        let s = v.sizeThatFits(.unspecified)
        let area = b.insetBy(dx: 14, dy: 14)
        func clampX(_ x: CGFloat) -> CGFloat { min(max(x, area.minX), max(area.minX, area.maxX - s.width)) }
        func clampY(_ y: CGFloat) -> CGFloat { min(max(y, area.minY), max(area.minY, area.maxY - s.height)) }
        var o = CGPoint(x: b.midX - s.width / 2, y: clampY(b.midY - s.height / 2))
        if let t = target {
            let gap: CGFloat = 18
            func origin(_ e: Edge) -> CGPoint {
                switch e {
                case .trailing: CGPoint(x: t.maxX + gap, y: clampY(t.midY - s.height / 2))
                case .leading: CGPoint(x: t.minX - gap - s.width, y: clampY(t.midY - s.height / 2))
                case .top: CGPoint(x: clampX(t.midX - s.width / 2), y: t.minY - gap - s.height)
                case .bottom: CGPoint(x: clampX(t.midX - s.width / 2), y: t.maxY + gap)
                }
            }
            func fits(_ p: CGPoint) -> Bool {
                let r = CGRect(origin: p, size: s)
                return area.contains(r) && !r.intersects(t.insetBy(dx: -4, dy: -4))
            }
            let all: [Edge] = sides + [.trailing, .leading, .top, .bottom]
            if let p = all.map(origin).first(where: fits) { o = p } else { o = CGPoint(x: clampX(origin(sides[0]).x), y: clampY(origin(sides[0]).y)) }
        }
        v.place(at: CGPoint(x: b.minX + o.x, y: b.minY + o.y), anchor: .topLeading, proposal: ProposedViewSize(s))
    }
}

// MARK: Carte

struct TourCard: View {
    @ObservedObject var tour: TourModel
    let step: TourStep
    let vignette: Bool

    static func md(_ key: String) -> Text {
        let s = L.t(key)
        if let a = try? AttributedString(markdown: s, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)) { return Text(a) }
        return Text(s)
    }

    var body: some View {
        let first = tour.index == 0, last = tour.index == tour.count - 1
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(L.t("tour.kicker", tour.index + 1, tour.count).uppercased()).font(.system(size: 11, weight: .semibold)).tracking(0.4).foregroundStyle(Theme.text2).lineLimit(1)
                Spacer(minLength: 8)
                if vignette { Tag(text: L.t("tour.example")) }
            }
            Text(L.t(step.titleKey())).font(.system(size: 16, weight: .bold)).fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(step.bodyKeys().enumerated()), id: \.offset) { _, key in
                    if step.bodyCount > 1 {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Circle().fill(Theme.accent).frame(width: 6, height: 6).offset(y: -1)
                            Self.md(key).fixedSize(horizontal: false, vertical: true)
                        }
                    } else { Self.md(key).fixedSize(horizontal: false, vertical: true) }
                }
            }
            .font(.system(size: 12.5)).foregroundStyle(Theme.text.opacity(0.88)).lineSpacing(2)
            if vignette {
                TourVignette(step: step).padding(10).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.bg, in: RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous).strokeBorder(Theme.line, lineWidth: 0.5)).allowsHitTesting(false)
            }
            HStack(spacing: 5) {
                ForEach(0..<tour.count, id: \.self) { i in
                    Button { tour.go(i) } label: {
                        Capsule().fill(i == tour.index ? Theme.accent : (i < tour.index ? Theme.accent.opacity(0.45) : Theme.ctl)).frame(width: i == tour.index ? 16 : 6, height: 6)
                            .frame(height: 14).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
            }.frame(maxWidth: .infinity)
            HStack(spacing: 8) {
                Button { tour.finish() } label: { Text(L.t("tour.skip")).font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.text2).padding(.vertical, 6) }
                    .buttonStyle(.plain).opacity(last ? 0 : 1).disabled(last)
                Spacer(minLength: 8)
                Button { tour.prev() } label: { Text(L.t("tour.prev")) }.buttonStyle(FlatButton(height: 32)).opacity(first ? 0 : 1).disabled(first)
                Button { tour.next() } label: { Text(L.t(first ? "tour.start" : (last ? "tour.finish" : "tour.next"))) }.buttonStyle(FlatButton(kind: .primary, height: 32))
            }
        }
        .padding(16).frame(width: step.wide ? 420 : 340, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.rr + 4, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.rr + 4, style: .continuous).strokeBorder(Theme.line, lineWidth: 0.5))
        .shadow(color: .black.opacity(0.45), radius: 24, y: 10)
        .id(step.rawValue)
    }
}

// MARK: Vignettes (zone absente : aucun fichier ouvert, pas de morceaux…)

struct TourVignette: View {
    let step: TourStep
    var body: some View {
        switch step {
        case .cut: cut
        case .blanks: blanks
        case .people: people
        case .dialogues: dialogues
        case .split: split
        case .export: export
        default: EmptyView()
        }
    }
    private func skeleton(_ w: CGFloat? = nil) -> some View { Capsule().fill(Theme.text2.opacity(0.28)).frame(width: w, height: 6).frame(maxWidth: w == nil ? .infinity : nil, alignment: .leading) }
    private func pill(_ text: String, key: String) -> some View {
        HStack(spacing: 8) { Text(text); Key(key) }.font(.system(size: 12.5, weight: .medium)).padding(.horizontal, 12).frame(height: 30)
            .background(Theme.ctl, in: RoundedRectangle(cornerRadius: Theme.rControl, style: .continuous))
    }
    private var cut: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) { Spacer(minLength: 0); pill(L.t("tr.in"), key: "I"); pill(L.t("tr.out"), key: "O") }
            HStack(spacing: 2) {
                ForEach(0..<24, id: \.self) { i in
                    let on = (3..<9).contains(i) || (14..<20).contains(i)
                    Capsule().fill(on ? Theme.seg : Theme.text2.opacity(0.35)).frame(height: CGFloat(10 + (i * 7) % 17))
                }
            }.frame(height: 30)
        }
    }
    private var blanks: some View {
        HStack(spacing: 8) {
            Chip(text: L.t("sil.trim"), on: true)
            Text("≈ 4 s").font(.system(size: 11.5).monospacedDigit()).foregroundStyle(Theme.text2)
            Spacer(minLength: 0)
        }
    }
    private func person(_ initial: String, _ name: String, checked: Bool) -> some View {
        HStack(spacing: 10) {
            Text(initial).font(.system(size: 13, weight: .bold)).frame(width: 30, height: 30).background(Theme.ctl, in: Circle())
            VStack(alignment: .leading, spacing: 4) { Text(name).font(.system(size: 12.5, weight: .semibold)); skeleton(90) }
            Spacer(minLength: 0)
            Image(systemName: checked ? "checkmark.square.fill" : "square").font(.system(size: 15)).foregroundStyle(checked ? Theme.accent : Theme.text2)
        }
    }
    private var people: some View { VStack(spacing: 8) { person("D", "Dustin", checked: true); person("S", "Steve", checked: true) } }
    private func line(_ name: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) { Circle().fill(color).frame(width: 12, height: 12); Text(name).font(.system(size: 11.5, weight: .bold)) }
            skeleton()
        }
    }
    private var dialogues: some View {
        VStack(alignment: .leading, spacing: 9) { line("Dustin", Theme.seg); line("Steve", Color(red: 0.35, green: 0.78, blue: 0.98)); line("Dustin", Theme.seg) }
    }
    private var split: some View {
        VStack(alignment: .leading, spacing: 8) {
            line("Dustin", Theme.seg)
            HStack(spacing: 6) { Image(systemName: "scissors").font(.system(size: 11, weight: .semibold)); Text(L.t("dlg.split")).font(.system(size: 12, weight: .semibold)); Spacer(minLength: 0) }
                .foregroundStyle(Theme.accent).padding(.horizontal, 8).frame(height: 28).background(Theme.accent.opacity(0.16), in: RoundedRectangle(cornerRadius: Theme.rControl, style: .continuous))
        }
    }
    private var export: some View {
        HStack(spacing: 8) {
            Text(L.n("exp.bar", 3)).font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.onSand).frame(maxWidth: .infinity).frame(height: 36)
                .background(Theme.sand, in: RoundedRectangle(cornerRadius: Theme.rControl, style: .continuous))
            SlidersGlyph().stroke(Theme.warn, style: StrokeStyle(lineWidth: 1.6, lineCap: .round)).frame(width: 15, height: 15).frame(width: 36, height: 36)
                .background(Theme.ctl, in: RoundedRectangle(cornerRadius: Theme.rControl, style: .continuous))
        }
    }
}

/// Étape 9 : maquette de la feuille Réglages, bibliothèque de références cerclée (la vraie fenêtre ne bouge pas).
struct TourMockSettings: View {
    @State private var on = true
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(L.t("settings.title")).font(.system(size: 16, weight: .bold))
            VStack(alignment: .leading, spacing: 10) {
                HStack { SectionTitle(L.t("refs.title")); Spacer(minLength: 8); Tag(text: L.t("refs.count", 2, 5)) }
                HStack(spacing: 10) {
                    Text(L.t("refs.auto")).font(.system(size: 12.5, weight: .semibold)).lineLimit(2)
                    Spacer(minLength: 8)
                    FlatSwitch(isOn: $on)
                }
                Text(L.t("refs.hint")).font(.system(size: 11.5)).foregroundStyle(Theme.text2).fixedSize(horizontal: false, vertical: true)
                Text(L.t("refs.purge")).font(.system(size: 12.5, weight: .medium)).padding(.horizontal, 12).frame(height: 26)
                    .background(Theme.ctl, in: RoundedRectangle(cornerRadius: Theme.rControl, style: .continuous))
            }
            .padding(12).background(Theme.bg, in: RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Theme.rCard + 3, style: .continuous).strokeBorder(Theme.accent, lineWidth: 2).padding(-3))
            Spacer(minLength: 0)
        }
        .padding(18).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.rSheet, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.rSheet, style: .continuous).strokeBorder(Theme.line, lineWidth: 0.5))
        .shadow(color: .black.opacity(0.4), radius: 24, y: 10)
    }
}

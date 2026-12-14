// mSLICE — fonctions de base de Socle : « Police très lisible » (Atkinson Hyperlegible Next, licence OFL), taille du texte et taille de toute l'interface.
import AppKit
import CoreText
import SwiftUI

enum Fonts {
    static let family = "Atkinson Hyperlegible Next"
    static let textSizes: [Double] = [1, 1.15, 1.3, 1.5]
    nonisolated(unsafe) static var legible = false
    nonisolated(unsafe) static var textScale: CGFloat = 1

    private static let registered: Bool = {
        guard let url = Bundle.main.url(forResource: "AtkinsonHyperlegibleNext", withExtension: "ttf", subdirectory: "fonts") else { return false }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        return NSFontManager.shared.availableMembers(ofFontFamily: family)?.isEmpty == false
    }()

    /// La police du système reste en place si l'autre ne peut pas être chargée.
    static func apply(legible on: Bool, textScale s: Double) { legible = on && registered; textScale = CGFloat(s) }

    /// Police AppKit (timeline, champ de réplique) suivant les mêmes réglages.
    static func ns(_ size: CGFloat, _ weight: NSFont.Weight = .regular) -> NSFont {
        let s = size * textScale
        if legible, let f = NSFontManager.shared.font(withFamily: family, traits: weight.rawValue >= NSFont.Weight.semibold.rawValue ? .boldFontMask : [], weight: 5, size: s) { return f }
        return .systemFont(ofSize: s, weight: weight)
    }
}

extension Font {
    /// Police de l'interface : celle du système, ou la police très lisible si l'option est cochée (le texte machine reste en chasse fixe), à la taille de texte choisie.
    static func ui(size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default) -> Font {
        let s = size * Fonts.textScale
        guard Fonts.legible, design == .default else { return .system(size: s, weight: weight, design: design) }
        return .custom(Fonts.family, fixedSize: s).weight(weight)
    }
}

/// Réglages d'apparence partagés : police, taille du texte et taille de l'interface (taille choisie, taille utilisée si elle tient à l'écran).
@MainActor
final class Look: ObservableObject {
    static let shared = Look()
    @Published var legible = UserDefaults.standard.bool(forKey: "legibleFont") {
        didSet { UserDefaults.standard.set(legible, forKey: "legibleFont"); Fonts.apply(legible: legible, textScale: textSize) }
    }
    @Published var textSize = UserDefaults.standard.object(forKey: "look.textSize") as? Double ?? 1 {
        didSet { UserDefaults.standard.set(textSize, forKey: "look.textSize"); Fonts.apply(legible: legible, textScale: textSize) }
    }
    @Published private(set) var shown = 1.0
    /// Change quand la police ou la taille du texte change : les vues sont reconstruites.
    var revision: String { "\(legible)-\(textSize)" }

    var wanted: Double {
        get { ProcessInfo.processInfo.environment["MSLICE_ZOOM"].flatMap(Double.init) ?? UserDefaults.standard.object(forKey: "zoom") as? Double ?? 1 }
        set { UserDefaults.standard.set(newValue, forKey: "zoom") }
    }

    static var screenArea: NSSize { (AppDelegate.shared?.window?.screen ?? NSScreen.main)?.visibleFrame.size ?? WindowMemory.defaultSize }
    var allowed: [Double] { InterfaceZoom.available(in: Self.screenArea, base: WindowMemory.minSize) }

    func start() {
        // essais : MSLICE_ZOOM, MSLICE_LEGIBLE et MSLICE_TEXT valent pour ce lancement, sans toucher aux réglages
        let env = ProcessInfo.processInfo.environment
        Fonts.apply(legible: legible || env["MSLICE_LEGIBLE"] != nil, textScale: env["MSLICE_TEXT"].flatMap(Double.init) ?? textSize)
        // essais : MSLICE_ZOOM s'applique tel quel, même sur un écran trop petit (captures hors écran)
        shown = env["MSLICE_ZOOM"].flatMap(Double.init) ?? InterfaceZoom.fitting(wanted, in: Self.screenArea, base: WindowMemory.minSize)
    }

    func set(_ level: Double) {
        wanted = level
        shown = InterfaceZoom.fitting(level, in: Self.screenArea, base: WindowMemory.minSize)
        AppDelegate.shared?.applyZoom()
    }
    func step(_ s: Int) { set(InterfaceZoom.next(from: shown, step: s, in: allowed)) }
}

/// Ce que `InterfaceZoom` attend du haut de fenêtre : l'échelle courante et la remise en place des boutons de fenêtre.
@MainActor
enum WindowChrome {
    static var scale: CGFloat = 1
    static func placeButtons(_ window: NSWindow) { AppDelegate.shared?.layoutTrafficLights() }
}

/// Contenu de la fenêtre principale à la taille choisie.
struct ZoomedRoot: View {
    @ObservedObject var look = Look.shared
    var body: some View {
        ZoomedContent(zoom: CGFloat(look.shown)) { MainView(model: AppModel.shared).id(look.revision) }
    }
}

/// Petite fenêtre à la taille de l'interface : sa taille naturelle × la taille choisie.
struct Scaled<Content: View>: View {
    @ObservedObject var look = Look.shared
    let size: CGSize
    @ViewBuilder let content: () -> Content
    var body: some View {
        let z = CGFloat(look.shown)
        content().id(look.revision).frame(width: size.width, height: size.height).scaleEffect(z, anchor: .topLeading)
            .frame(width: size.width * z, height: size.height * z, alignment: .topLeading)
    }
}

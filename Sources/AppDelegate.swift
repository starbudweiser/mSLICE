// mSLICE — cycle de vie, fenêtre principale, menus, ouverture depuis le Finder (fichiers et mslice://), essais sans fenêtre (`--capture`).
import AppKit
import SwiftUI

/// Taille de la fenêtre principale mémorisée à la fermeture ; la position, elle, n'est pas mémorisée : la fenêtre s'ouvre toujours centrée.
enum WindowMemory {
    static let key = "window.size"
    static let defaultSize = NSSize(width: 1200, height: 800)
    static let minSize = NSSize(width: 1180, height: 720)
    static func load() -> NSSize? {
        guard let s = UserDefaults.standard.string(forKey: key) else { return nil }
        let p = s.split(separator: "x").compactMap { Double($0) }
        return p.count == 2 ? NSSize(width: p[0], height: p[1]) : nil
    }
    static func save(_ size: NSSize) { UserDefaults.standard.set("\(Int(size.width.rounded()))x\(Int(size.height.rounded()))", forKey: key) }
    /// Taille à l'ouverture : celle mémorisée (ou celle par défaut), jamais sous le minimum ni plus grande que l'écran.
    static func fitted(_ saved: NSSize?, in visible: NSRect) -> NSSize {
        let s = saved ?? defaultSize
        return NSSize(width: min(max(s.width, minSize.width), max(visible.width, minSize.width)),
                      height: min(max(s.height, minSize.height), max(visible.height, minSize.height)))
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    static var shared: AppDelegate?
    var restoreAfterCapture: (() -> Void)?
    var window: NSWindow?
    var settingsWindow: NSWindow?
    var aboutWindow: NSWindow?
    var batchWindow: NSWindow?
    let args = CommandLine.arguments
    var launched = false
    var queued: [URL] = []
    func arg(_ name: String) -> String? { args.firstIndex(of: name).flatMap { args.indices.contains($0 + 1) ? args[$0 + 1] : nil } }
    var silent: Bool { args.contains("--silent") || arg("--capture") != nil || arg("--selftest-ui") != nil || arg("--capture-about") != nil || arg("--capture-settings") != nil }

    func applicationWillFinishLaunching(_ n: Notification) {
        if let v = arg("--trim-demo").flatMap(Double.init) { Doc.demoProgress = v }          // capture : recherche des blancs figée à v (barre de progression)
        AppDelegate.shared = self
        Look.shared.start()
        (Appearance(rawValue: UserDefaults.standard.string(forKey: "appearance") ?? "") ?? .dark).apply()
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        launched = true
        let model = AppModel.shared
        if let t = arg("--theme"), let a = Appearance(rawValue: t) { a.apply() }
        buildMenu()
        ModelStore.shared.rescan()                      // modèles déjà présents sur le Mac
        AgentServer.shared.start()                      // prise locale pour les agents (inactive tant que « Autoriser un agent » n'est pas coché)
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { e in MainActor.assumeIsolated {
            if let s = InterfaceZoom.shortcut(e) { Look.shared.step(s); return nil }
            return model.handleKey(e) ? nil : e
        } }
        UpdateEngine.shared.configure(repo: "mSLICE", lang: { L.lang == .fr ? "fr" : L.lang == .es ? "es" : L.lang == .it ? "it" : "en" }, brandName: "mSLICE")
        UpdateEngine.shared.autoInstall = { UserDefaults.standard.object(forKey: "autoUpdate") == nil || UserDefaults.standard.bool(forKey: "autoUpdate") }
        if !AppModel.isDev, !silent { UpdateEngine.shared.start() }
        if !silent, !AppModel.isDev { DispatchQueue.global(qos: .utility).async { if !FinderExtension.isEnabled() { FinderExtension.enable() } } }

        if let out = arg("--capture-about") {          // fenêtre « À propos » seule, hors écran : capture et audit des marges
            let w = About.makeWindow()
            let problems = About.audit(w)
            if args.contains("--verbose"), let c = w.contentView { func dump(_ v: NSView) { for x in v.subviews { if let t = x as? NSTextField { let f = x.convert(x.bounds, to: c); print("  \(Int(f.minX))→\(Int(f.maxX)) (\(Int(f.width)) px, \(Int(f.height)) haut) \(t.stringValue.prefix(30))") }; dump(x) } }; dump(c) }
            print("À PROPOS \(L.lang) : \(Int(w.contentView?.bounds.width ?? 0))×\(Int(w.contentView?.bounds.height ?? 0)) ; " + (problems.isEmpty ? "marges OK" : problems.joined(separator: " | ")))
            if let v = w.contentView, let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) { v.cacheDisplay(in: v.bounds, to: rep); try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: out)) }
            exit(problems.isEmpty ? 0 : 1)
        }
        if let f = arg("--selftest-ui") {
            model.testMode = true; openMainWindow(show: false)
            Task { @MainActor in exit(await UITest.run(path: f, delegate: self)) }
            return
        }
        if let out = arg("--capture-settings") {          // fenêtre des réglages seule (--agent-page : page Agent)
            let ud = UserDefaults.standard, had = ud.object(forKey: "agent.enabled")
            if args.contains("--agent-page") { ud.set(true, forKey: "agent.enabled") }
            let host = NSHostingView(rootView: SettingsView(model: model))
            host.frame = NSRect(origin: .zero, size: SettingsView.size)
            let win = NSWindow(contentRect: host.frame, styleMask: [.titled], backing: .buffered, defer: false); win.contentView = host
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                host.layoutSubtreeIfNeeded()
                if let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) { host.cacheDisplay(in: host.bounds, to: rep); try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: out)); print("OK : \(out)") }
                if let h = had { ud.set(h, forKey: "agent.enabled") } else { ud.removeObject(forKey: "agent.enabled") }
                exit(0)
            }
            return
        }
        if let out = arg("--capture") {
            openMainWindow(show: false)
            let files = args.enumerated().filter { $0.element == "--open" && args.indices.contains($0.offset + 1) }.map { URL(fileURLWithPath: args[$0.offset + 1]) }
            model.open(files)
            capture(to: out); return
        }
        openMainWindow(show: true)
        if !silent { model.restoreSession(); DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in self?.tourIfNeeded() } }
        if !queued.isEmpty { handle(queued); queued = [] }
    }

    /// Au premier lancement : la visite guidée s'ouvre seule, une fois (elle reprend l'explication de la bibliothèque de références, étape 9).
    func tourIfNeeded() {
        let ud = UserDefaults.standard
        guard !AppModel.isDev, !AppModel.isSelfTest, !ud.bool(forKey: TourModel.seenKey), window != nil else { return }
        ud.set(true, forKey: "welcome.refs.seen")
        TourModel.shared.start()
    }
    @objc func startTour() { openMainWindow(show: true); TourModel.shared.start() }

    /// Mémorise la taille (pas en plein écran ni en zoom, qui n'ont pas de taille « choisie »).
    func saveWindowSize() {
        guard let w = window, !w.styleMask.contains(.fullScreen), !w.isZoomed else { return }
        WindowMemory.save(w.frame.size)
    }
    func applicationWillTerminate(_ n: Notification) { saveWindowSize(); AppModel.shared.persistOpen(); AgentServer.shared.stop() }

    func applicationShouldTerminateAfterLastWindowClosed(_ app: NSApplication) -> Bool { false }
    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows flag: Bool) -> Bool { if !flag { openMainWindow(show: true) }; return true }

    // MARK: Ouverture (Finder : « Ouvrir avec », glisser sur l'icône, mslice://)

    func application(_ application: NSApplication, open urls: [URL]) {
        if launched { handle(urls) } else { queued += urls }
    }

    /// `mslice://open?f=<chemin>&f=…` ouvre l'éditeur ; `mslice://trim?f=…` ouvre l'élagage en lot ; un fichier seul s'ouvre dans l'éditeur.
    func handle(_ urls: [URL]) {
        var files: [URL] = [], trim: [URL] = []
        for u in urls {
            if u.isFileURL { files.append(u); continue }
            guard u.scheme == "mslice" || u.scheme == "mslice-dev", let c = URLComponents(url: u, resolvingAgainstBaseURL: false) else { continue }
            // un lien extérieur ne peut désigner que des fichiers réguliers existants, par chemin absolu (au plus 500)
            let paths = (c.queryItems ?? []).filter { $0.name == "f" }.compactMap { $0.value }.prefix(500)
                .filter { var d: ObjCBool = false; return $0.hasPrefix("/") && FileManager.default.fileExists(atPath: $0, isDirectory: &d) && !d.boolValue }
                .map { URL(fileURLWithPath: $0) }
            if c.host == "trim" { trim += paths } else { files += paths }
        }
        if !files.isEmpty { openMainWindow(show: true); AppModel.shared.open(files) }
        if !trim.isEmpty { openBatch(trim) }
    }

    // MARK: Fenêtres

    func openMainWindow(show: Bool) {
        if window == nil {
            let size = WindowMemory.fitted(WindowMemory.load(), in: NSScreen.main?.visibleFrame ?? NSRect(origin: .zero, size: WindowMemory.defaultSize))
            let w = ZoomableWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
            WindowChrome.scale = CGFloat(Look.shared.shown)
            w.titlebarAppearsTransparent = true; w.titleVisibility = .hidden
            w.minSize = NSSize(width: WindowMemory.minSize.width * WindowChrome.scale, height: WindowMemory.minSize.height * WindowChrome.scale)
            w.backgroundColor = Theme.bgNS
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: ZoomedRoot().ignoresSafeArea())
            w.setFrame(NSRect(origin: .zero, size: size), display: false)      // taille mémorisée…
            centerHigh(w)                                                      // …position toujours centrée
            window = w; AppModel.shared.mainWindow = w
            for n in [NSWindow.didEndLiveResizeNotification, NSWindow.willCloseNotification] {
                NotificationCenter.default.addObserver(forName: n, object: w, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.saveWindowSize() } }
            }
            for n in [NSWindow.didResizeNotification, NSWindow.didEndLiveResizeNotification, NSWindow.didExitFullScreenNotification, NSWindow.didEnterFullScreenNotification] {
                NotificationCenter.default.addObserver(forName: n, object: w, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.layoutTrafficLights() } }
            }
        }
        guard show else { return }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
        layoutTrafficLights(); DispatchQueue.main.async { self.layoutTrafficLights() }
    }

    /// Boutons de fenêtre centrés dans notre barre de 48 pt (même axe que le nom et les boutons de la barre).
    func layoutTrafficLights() {
        guard let w = window, let close = w.standardWindowButton(.closeButton), let mini = w.standardWindowButton(.miniaturizeButton), let zoom = w.standardWindowButton(.zoomButton),
              let container = close.superview?.superview, !w.styleMask.contains(.fullScreen) else { return }
        let h = Theme.barHeight * WindowChrome.scale
        var f = container.frame; f.size.height = h; f.origin.y = w.frame.height - h; container.frame = f
        for (i, b) in [close, mini, zoom].enumerated() { var bf = b.frame; bf.origin.x = 16 * WindowChrome.scale + CGFloat(i) * 20; bf.origin.y = (h - bf.height) / 2; b.frame = bf }
    }

    func centerHigh(_ w: NSWindow) {
        guard let s = NSScreen.main?.visibleFrame else { w.center(); return }
        w.setFrameOrigin(NSPoint(x: s.midX - w.frame.width / 2, y: s.midY - w.frame.height / 2 + s.height * 0.03))
    }

    func panel(_ size: NSSize, title: String = "", _ view: NSView, store: inout NSWindow?) {
        store?.close()
        let w = NSWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
        w.titlebarAppearsTransparent = true; w.titleVisibility = .hidden; w.backgroundColor = Theme.bgNS; w.isReleasedWhenClosed = false
        w.contentView = view; w.setContentSize(view.fittingSize.width > 10 ? view.fittingSize : size)
        if let host = window, host.isVisible { let f = host.frame; w.setFrameOrigin(NSPoint(x: f.midX - w.frame.width / 2, y: f.midY - w.frame.height / 2)) } else { w.center() }
        store = w; NSApp.activate(ignoringOtherApps: true); w.makeKeyAndOrderFront(nil)
    }

    @objc func openSettings() {
        let z = CGFloat(Look.shared.shown)
        panel(NSSize(width: SettingsView.size.width * z, height: SettingsView.size.height * z), NSHostingView(rootView: Scaled(size: SettingsView.size) { SettingsView(model: AppModel.shared) }.ignoresSafeArea()), store: &settingsWindow)
    }

    /// La taille de l'interface a changé : la fenêtre principale suit, les réglages ouverts sont refaits à la bonne taille.
    func applyZoom() {
        let z = CGFloat(Look.shared.shown)
        if let w = window { InterfaceZoom.resize(w, to: z, base: WindowMemory.minSize) }
        WindowChrome.scale = z
        if settingsWindow?.isVisible == true { let origin = settingsWindow?.frame.origin; openSettings(); if let origin { settingsWindow?.setFrameOrigin(origin) } }
    }
    @objc func zoomInCmd() { Look.shared.step(1) }
    @objc func zoomOutCmd() { Look.shared.step(-1) }
    @objc func zoomResetCmd() { Look.shared.step(0) }

    func openBatch(_ urls: [URL]) {
        let m = BatchModel(urls: urls)
        var w: NSWindow? = batchWindow
        panel(NSSize(width: 460, height: 380), NSHostingView(rootView: BatchView(model: m) { [weak self] in self?.batchWindow?.close() }), store: &w)
        batchWindow = w
    }

    @objc func showAbout() { About.show() }

    // MARK: Menus

    @objc func openFiles() { AppModel.shared.chooseFiles() }
    @objc func exportCmd() { AppModel.shared.exportNow() }
    @objc func closeFile() { if let d = AppModel.shared.current { AppModel.shared.close(d) } }
    @objc func undoCmd() { AppModel.shared.current?.undo() }
    @objc func shortcutsCmd() { AppModel.shared.showShortcuts.toggle() }

    func buildMenu() {
        let main = NSMenu()
        func item(_ title: String, _ sel: Selector?, _ key: String = "", mods: NSEvent.ModifierFlags = .command) -> NSMenuItem {
            let i = NSMenuItem(title: title, action: sel, keyEquivalent: key); i.keyEquivalentModifierMask = mods; i.target = self; return i
        }
        let app = NSMenu()
        app.addItem(item(L.t("menu.about"), #selector(showAbout)))
        UpdateEngine.shared.installAppMenuItem()
        app.addItem(.separator())
        app.addItem(item(L.t("menu.settings"), #selector(openSettings), ","))
        app.addItem(.separator())
        let hide = NSMenuItem(title: L.t("menu.hide"), action: #selector(NSApplication.hide(_:)), keyEquivalent: "h"); hide.target = NSApp; app.addItem(hide)
        app.addItem(.separator())
        let q = NSMenuItem(title: L.t("menu.quit"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"); q.target = NSApp; app.addItem(q)
        let appItem = NSMenuItem(); appItem.submenu = app; main.addItem(appItem)

        let file = NSMenu(title: L.t("menu.file"))
        file.addItem(item(L.t("menu.open"), #selector(openFiles), "o"))
        file.addItem(item(L.t("menu.export"), #selector(exportCmd), "\r"))
        file.addItem(.separator())
        file.addItem(item(L.t("menu.closeFile"), #selector(closeFile), "w"))
        let fileItem = NSMenuItem(); fileItem.submenu = file; main.addItem(fileItem)

        let edit = NSMenu(title: L.t("menu.edit"))
        edit.addItem(item(L.t("menu.undo"), #selector(undoCmd), "z"))
        edit.addItem(.separator())
        edit.addItem(item(L.t("menu.shortcuts"), #selector(shortcutsCmd), "/"))
        let editItem = NSMenuItem(); editItem.submenu = edit; main.addItem(editItem)

        let view = NSMenu(title: L.t("menu.view"))
        InterfaceZoom.addMenuItems(to: view, titles: (L.t("menu.zoomIn"), L.t("menu.zoomOut"), L.t("menu.zoomReset")), target: self, actions: (#selector(zoomInCmd), #selector(zoomOutCmd), #selector(zoomResetCmd)))
        let viewItem = NSMenuItem(); viewItem.submenu = view; main.addItem(viewItem)

        let win = NSMenu(title: L.t("menu.window"))
        win.addItem(NSMenuItem(title: L.t("menu.minimize"), action: #selector(NSWindow.miniaturize(_:)), keyEquivalent: "m"))
        let winItem = NSMenuItem(); winItem.submenu = win; main.addItem(winItem)
        let help = NSMenu(title: L.t("menu.help"))
        help.addItem(item(L.t("menu.tour"), #selector(startTour)))
        help.addItem(item(L.t("menu.shortcuts"), #selector(shortcutsCmd), ""))
        let helpItem = NSMenuItem(); helpItem.submenu = help; main.addItem(helpItem)
        NSApp.mainMenu = main; NSApp.windowsMenu = win; NSApp.helpMenu = help
    }

    // MARK: Essais sans fenêtre

    /// `mSLICE --capture out.png --open fichier [--time 125.3] [--segments 15-60,120-150] [--voiceonly] [--state export|done|shortcuts] [--theme dark|light] [--wait 4]`
    func snapshot(to path: String) {
        guard let w = window, let v = w.contentView else { return }
        v.frame = NSRect(origin: .zero, size: w.frame.size); v.layoutSubtreeIfNeeded()
        guard let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) else { return }
        v.cacheDisplay(in: v.bounds, to: rep)
        if let png = rep.representation(using: .png, properties: [:]) { try? png.write(to: URL(fileURLWithPath: path)) }
    }

    func capture(to path: String) {
        guard let w = window, let v = w.contentView else { exit(2) }
        let model = AppModel.shared
        let wait = Double(arg("--wait") ?? "") ?? 4
        if let sz = arg("--size")?.split(separator: "x").compactMap({ Double($0) }), sz.count == 2 { w.setFrame(NSRect(x: 0, y: 0, width: sz[0], height: sz[1]), display: true) }
        DispatchQueue.main.asyncAfter(deadline: .now() + wait * 0.6) {
            if let d = model.current {
                if let s = self.arg("--segments") {
                    d.segments = s.split(separator: ",").compactMap { p in let ab = p.split(separator: "-").compactMap { Double($0) }; return ab.count == 2 ? Segment(start: ab[0], end: ab[1]) : nil }
                    d.selected = d.segments.dropFirst().first?.id ?? d.segments.first?.id
                }
                if let n = self.arg("--names") { for (i, nm) in n.split(separator: ",", omittingEmptySubsequences: false).enumerated() where d.segments.indices.contains(i) && !nm.isEmpty { d.segments[i].name = String(nm) } }
                if let b = self.arg("--base") { d.baseName = b }
                if self.arg("--voiceonly") != nil { model.opts.voiceOnly = true; d.buildClean { ok in if ok { model.setVoiceOnly(true, for: d) } } }       // « voix seules » : piste prête, bouton et case cochés
                if let t = self.arg("--time").flatMap(Double.init) { model.player.seek(t) }
            }
            if self.arg("--state") == "shortcuts" { model.showShortcuts = true }
            if let st = self.arg("--state"), st.hasPrefix("tour") { self.restoreAfterCapture = { TourModel.shared.finish() }; TourModel.shared.start(at: Int(st.dropFirst(5)).map { $0 - 1 } ?? 0) }      // visite guidée : tour:N (N de 1 à 10)
            if let st = self.arg("--state"), st.hasPrefix("find"), let d = model.current {         // onglet Trouver : find-before | find-running | find-results | find-choice | find-added
                let ud = UserDefaults.standard
                self.restoreAfterCapture = { ud.removeObject(forKey: "rightTab") }
                ud.set(2, forKey: "rightTab")
                switch st {
                case "find-before": break
                case "find-running": d.find.start()
                default:
                    Task { @MainActor in
                        _ = await d.find.analyzeAndWait(force: false)
                        if self.arg("--recognize") != nil { _ = await d.find.recognizeAndWait() }       // personnages : le modèle doit être installé
                        if self.arg("--voices") != nil { _ = await d.find.recognizeVoicesAndWait() }      // voix : le modèle doit être installé
                        if let ids = self.arg("--proto") {                                               // protagonistes choisis, ex. « p0,p1 » ; --mode visible|speaks|alone ; --out each|merged
                            for id in ids.split(separator: ",") { d.find.toggleProto(String(id)) }
                            if let m = self.arg("--mode").flatMap(ProtoMode.init(rawValue:)) { d.find.protoMode = m }
                            if self.arg("--out") == "merged" { d.find.protoOut = .merged }
                        }
                        if st == "find-choice" || st == "find-added" {
                            let spec = self.arg("--find") ?? "scene:clothing"       // ex. « scene:clothing,!sound:music » (! : SAUF)
                            for part in spec.split(separator: ",") { if let t = FindTerm.parse(String(part.drop { $0 == "!" }), exclude: part.hasPrefix("!")) { d.find.add(t) } }
                            if let w = self.arg("--whole") { d.find.wholeShots = w != "0" }
                        }
                        if st == "find-added" { d.find.addToPieces() }
                        if st == "find-export" {                                                         // feuille d'export des personnes choisies
                            let each = d.find.protoOut == .each
                            let n = each ? d.find.exportGroups(each: true).filter { !$0.segments.isEmpty }.count : (d.find.protoUnion.isEmpty ? 0 : 1)
                            model.requestExport(ExportRequest(kind: .people(d.find), count: n, run: {}))
                        }
                    }
                }
            }
            if self.arg("--state") == "dialogues", let d = model.current {                  // onglet Dialogues : personnages et voix reconnus (--recognize, --voices), puis transcription
                let ud = UserDefaults.standard
                self.restoreAfterCapture = { ud.removeObject(forKey: "rightTab") }
                ud.set(3, forKey: "rightTab")
                Task { @MainActor in
                    _ = await d.find.analyzeAndWait(force: false)
                    if self.arg("--recognize") != nil { _ = await d.find.recognizeAndWait() }
                    if self.arg("--voices") != nil { _ = await d.find.recognizeVoicesAndWait() }
                    d.dialogues.choice = .transcribe; d.dialogues.setLanguage(self.arg("--lang") ?? "fr-FR"); d.dialogues.start()
                }
            }
            if let st = self.arg("--state"), st.hasPrefix("agent") {          // panneau de discussion (réglages restaurés après la capture)
                let ud = UserDefaults.standard
                self.restoreAfterCapture = { ud.removeObject(forKey: "rightTab"); ud.removeObject(forKey: "agent.enabled") }
                ud.set(1, forKey: "rightTab"); ud.set(st != "agent-off", forKey: "agent.enabled")
                if st == "agent" {
                    let c = AgentChat.shared
                    c.messages = [ChatMessage(role: .user, text: "Retire les silences du début et de la fin, puis exporte."),
                                  ChatMessage(role: .tool, text: "trim_silences · Rush_interview.mov", tool: "trim_silences"),
                                  ChatMessage(role: .tool, text: "preview_export · Rush_interview.mov", tool: "preview_export"),
                                  ChatMessage(role: .tool, text: "export · Rush_interview.mov", tool: "export", done: false),
                                  ChatMessage(role: .assistant, text: "J'ai retiré **14,2 s** de silence au début et **9,8 s** à la fin : il reste un seul morceau, visible sur la timeline.\n\nExport en copie directe : `Rush_interview_01.mov` (début calé sur l'image clé à 0:13,9)."),
                                  ChatMessage(role: .note, text: "Dossier refusé : l'agent n'écrit que dans le dossier du fichier source.", failed: true)]
                }
            }
            if self.arg("--trim") != nil { model.opts.trimSilence = true; if let v = self.arg("--trim").flatMap(Double.init), v >= 0, v <= 1 { model.opts.trimIntensity = v } }       // « blancs retirés » actif d'office (--trim 0…1 : intensité)
            if self.arg("--state") == "options" { model.requestPiecesExport() }
            if self.arg("--state") == "export", let d = model.current { let r = ExportRun(); r.items = d.segments.map { ExportRun.Item(name: $0.id.uuidString.prefix(8) + ".mp4", duration: $0.duration, fraction: 0.5, state: .running) }; model.run = r; model.sheet = .export }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + wait) {
            v.frame = NSRect(origin: .zero, size: w.frame.size)
            v.layoutSubtreeIfNeeded()
            // `--scale 2` : capture en haute définition (pour les documents imprimés)
            let sc = max(1, min(Double(self.arg("--scale") ?? "") ?? 1, 3))
            guard sc > 1, let big = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(v.bounds.width * sc), pixelsHigh: Int(v.bounds.height * sc), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else {
                guard let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds) else { exit(3) }
                v.cacheDisplay(in: v.bounds, to: rep)
                if let png = rep.representation(using: .png, properties: [:]) { try? png.write(to: URL(fileURLWithPath: path)); print("OK : \(path) (\(Int(v.bounds.width))×\(Int(v.bounds.height)))") }
                self.restoreAfterCapture?()
                exit(0)
            }
            big.size = v.bounds.size
            v.cacheDisplay(in: v.bounds, to: big)
            let rep = big
            if let png = rep.representation(using: .png, properties: [:]) { try? png.write(to: URL(fileURLWithPath: path)); print("OK : \(path) (\(Int(v.bounds.width))×\(Int(v.bounds.height)))") }
            self.restoreAfterCapture?()
            exit(0)
        }
    }
}

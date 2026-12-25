// mSLICE — réglages : fenêtre à six rubriques (maquette maquettes/reglages.html).
import AppKit
import SwiftUI

enum FinderExtension {
    static let id = AppModel.isDev ? "fr.stephan.mslice.dev.finder" : "fr.stephan.mslice.finder"
    /// pluginkit : « + » devant l'identifiant = extension activée.
    static func isEnabled() -> Bool {
        let out = shell("/usr/bin/pluginkit", ["-m", "-i", id])
        return out.contains("+") && out.contains(id)
    }
    /// Demande l'activation (équivalent de la case dans Réglages Système ▸ Extensions).
    static func enable() { _ = shell("/usr/bin/pluginkit", ["-e", "use", "-i", id]) }
    /// Versions asynchrones pour les vues : `Process.waitUntilExit` fait tourner la boucle d'événements, ce qui relance le rendu
    /// SwiftUI en pleine mise à jour (plantage) quand on l'appelle depuis une vue ou un gestionnaire de bouton.
    static func status() async -> Bool { await Task.detached(priority: .userInitiated) { isEnabled() }.value }
    static func activate() async { await Task.detached(priority: .userInitiated) { enable() }.value }
    @discardableResult static func shell(_ exe: String, _ args: [String]) -> String {
        let p = Process(); p.executableURL = URL(fileURLWithPath: exe); p.arguments = args
        let o = Pipe(); p.standardOutput = o; p.standardError = FileHandle.nullDevice
        do { try p.run() } catch { return "" }
        let d = o.fileHandleForReading.readDataToEndOfFile(); p.waitUntilExit()
        return String(decoding: d, as: UTF8.self)
    }
}

enum SettingsPage: String, CaseIterable {
    case general, export, recognition, voice, assistant, updates
    var title: String {
        switch self {
        case .general: L.t("settings.general")
        case .export: L.t("settings.export")
        case .recognition: L.t("settings.page.reco")
        case .voice: L.t("clean.title")
        case .assistant: L.t("settings.page.assistant")
        case .updates: L.t("settings.update")
        }
    }
    var symbol: String {
        switch self {
        case .general: "gearshape"
        case .export: "square.and.arrow.up"
        case .recognition: "person.crop.rectangle"
        case .voice: "waveform"
        case .assistant: "bubble.left"
        case .updates: "arrow.clockwise"
        }
    }
    /// `--settings-page <nom>` (captures) ; `--agent-page` ouvre la rubrique Assistant.
    static var initial: SettingsPage {
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "--settings-page"), a.indices.contains(i + 1), let p = SettingsPage(rawValue: a[i + 1]) { return p }
        return a.contains("--agent-page") ? .assistant : .general
    }
}

struct SettingsView: View {
    static let size = CGSize(width: 780, height: 600)
    @ObservedObject var model: AppModel
    @ObservedObject private var look = Look.shared
    @ObservedObject private var store = ModelStore.shared
    @AppStorage("appearance") private var appearance = Appearance.dark.rawValue
    @AppStorage("revealAfter") private var revealAfter = true
    @AppStorage("trashAfter") private var trashAfter = false
    @AppStorage("autoUpdate") private var autoUpdate = true
    @AppStorage("refs.auto") private var refsAuto = true
    @State private var cleanMode = CleanVoice.chosen == .high ? 2 : CleanVoice.chosen == .strong ? 1 : 0
    @State private var refsTick = 0              // relance l'affichage de la bibliothèque après une purge
    @State private var finderOn: Bool? = nil          // inconnu tant que la vérification en tâche de fond n'est pas terminée
    @State private var page = SettingsPage.initial
    @AppStorage("agent.enabled") private var agentEnabled = false
    @AppStorage("agent.backend") private var backend = AgentBackend.claudeCode.rawValue
    @AppStorage("agent.cc.path") private var ccPath = ""
    @AppStorage("agent.cc.model") private var ccModel = ""
    @AppStorage("agent.anthropic.model") private var anModel = ""
    @AppStorage("agent.anthropic.base") private var anBase = ""
    @AppStorage("agent.openai.base") private var oaBase = "http://localhost:11434/v1"
    @AppStorage("agent.openai.model") private var oaModel = ""
    @State private var anKey = ""
    @State private var oaKey = ""
    @State private var keysLoaded = false
    @State private var testText: String?
    @State private var testOK = false
    @State private var copied: String?

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Theme.line.frame(width: 1)
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(page.title).font(.ui(size: 17, weight: .bold)).padding(.bottom, 14)
                    switch page {
                    case .general: generalPage
                    case .export: exportPage
                    case .recognition: recognitionPage
                    case .voice: voicePage
                    case .assistant: assistantPage
                    case .updates: updatesPage
                    }
                }
                .padding(.horizontal, 22).padding(.vertical, 18).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .foregroundStyle(Theme.text)
        .frame(width: Self.size.width, height: Self.size.height).background(Theme.bg).ignoresSafeArea()
        .task { finderOn = await FinderExtension.status() }
        .task {
            if !keysLoaded { anKey = AgentKeychain.get("anthropic") ?? ""; oaKey = AgentKeychain.get("openai") ?? ""; keysLoaded = true }
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 3) {
            ForEach(SettingsPage.allCases, id: \.self) { p in
                Button { page = p } label: {
                    HStack(spacing: 9) {
                        Image(systemName: p.symbol).font(.system(size: 13)).frame(width: 16)
                        Text(p.title).font(.ui(size: 13, weight: page == p ? .semibold : .regular)).lineLimit(1).minimumScaleFactor(0.8)
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(page == p ? Theme.text : Theme.text2)
                    .padding(.horizontal, 10).frame(minHeight: 32)
                    .background(page == p ? Theme.surfaceSelected : .clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .contentShape(Rectangle())
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            Button { NSWorkspace.shared.open(URL(string: "https://github.com/sponsors/starbudweiser")!) } label: {
                HStack(spacing: 5) { Image(systemName: "heart.fill").font(.system(size: 10)); Text(L.t("about.support")).font(.ui(size: 11.5)) }
                    .foregroundStyle(Theme.text2).padding(.horizontal, 10).padding(.vertical, 6)
            }.buttonStyle(.plain)
        }
        .padding(.horizontal, 10).padding(.top, 44).padding(.bottom, 12)
        .frame(width: 196).frame(maxHeight: .infinity).background(Theme.chrome)
    }

    // MARK: Briques

    private func section<C: View>(_ title: String?, @ViewBuilder _ content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if let title { SectionTitle(title) }
            VStack(spacing: 0) { content() }.padding(.horizontal, 14).padding(.vertical, 2)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }.padding(.bottom, 16)
    }
    /// `wide` : un contrôle large (sélecteur, rangée de boutons) passe sous son libellé quand le texte est agrandi, au lieu de l'écraser.
    private func row<C: View>(_ label: String, _ hint: String? = nil, last: Bool = false, wide: Bool = false, @ViewBuilder _ content: () -> C) -> some View {
        let title = VStack(alignment: .leading, spacing: 1) {
            Text(label).font(.ui(size: 13)).fixedSize(horizontal: false, vertical: true)
            if let hint { note(hint) }
        }
        let control = content().font(.ui(size: 12.5))
        return Group {
            if wide, Fonts.textScale >= 1.3 {
                VStack(alignment: .leading, spacing: 6) { title; HStack { Spacer(minLength: 0); control } }
            } else {
                HStack(spacing: 12) { title; Spacer(minLength: 8); control }
            }
        }
        .padding(.vertical, 6).frame(minHeight: 42)
        .overlay(alignment: .bottom) { if !last { Theme.line.frame(height: 1) } }
    }
    private func note(_ s: String) -> some View { Text(s).font(.ui(size: 11.5)).foregroundStyle(Theme.text2).fixedSize(horizontal: false, vertical: true) }
    private func state(_ s: String, ok: Bool = true) -> some View {
        HStack(spacing: 4) { Image(systemName: ok ? "checkmark" : "exclamationmark.triangle").font(.system(size: 10, weight: .bold)); Text(s).font(.ui(size: 11.5, weight: .semibold)) }
            .foregroundStyle(ok ? Theme.ok : Theme.warn)
    }
    private func button(_ title: String, primary: Bool = false, width: CGFloat = 94, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title).frame(minWidth: width) }.buttonStyle(FlatButton(kind: primary ? .primary : .normal, height: 28))
    }
    private func picker<T: Hashable>(_ options: [(T, String)], _ selection: Binding<T>, disabled: @escaping (T) -> Bool = { _ in false }) -> some View {
        HStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { i in
                let (v, label) = options[i], on = selection.wrappedValue == v
                Button { selection.wrappedValue = v } label: {
                    Text(label).font(.ui(size: 12.5, weight: .medium)).lineLimit(1).fixedSize()
                        .padding(.horizontal, 9).frame(minWidth: 52, minHeight: 24)
                        .foregroundStyle(on ? Theme.text : Theme.text2)
                        .background(on ? Theme.ctl : .clear, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .contentShape(Rectangle())
                }.buttonStyle(.plain).disabled(disabled(v)).opacity(disabled(v) ? 0.4 : 1)
            }
        }.padding(2).background(Theme.bg, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
    private func field(_ placeholder: String, _ text: Binding<String>, width: CGFloat = 250) -> some View {
        TextField(placeholder, text: text).textFieldStyle(.plain).multilineTextAlignment(.trailing).font(.ui(size: 12.5, weight: .semibold))
            .foregroundStyle(Theme.accent).padding(.horizontal, 9).padding(.vertical, 5).frame(width: width).background(Theme.bg)
    }
    private func secret(_ placeholder: String, _ text: Binding<String>, key: String) -> some View {
        SecureField(placeholder, text: text).textFieldStyle(.plain).multilineTextAlignment(.trailing).font(.ui(size: 12.5, weight: .semibold))
            .padding(.horizontal, 9).padding(.vertical, 5).frame(width: 250).background(Theme.bg)
            .onChange(of: text.wrappedValue) { _, v in AgentKeychain.set(key, v.trimmingCharacters(in: .whitespacesAndNewlines)) }
    }

    // MARK: Général

    @ViewBuilder private var generalPage: some View {
        section(L.t("settings.appearance")) {
            row(L.t("settings.theme"), wide: true) {
                picker(Appearance.allCases.map { ($0.rawValue, $0.title) }, Binding(get: { appearance }, set: { appearance = $0; (Appearance(rawValue: $0) ?? .auto).apply() }))
            }
            row(L.t("look.size"), "⌥ + / ⌥ − / ⌥ 0", wide: true) {
                picker(InterfaceZoom.levels.map { ($0, InterfaceZoom.label($0)) }, Binding(get: { look.shown }, set: { look.set($0) }), disabled: { !look.allowed.contains($0) })
                    .help(look.allowed.count < InterfaceZoom.levels.count ? L.t("look.sizeTooBig") : "")
            }
            row(L.t("look.legible"), Fonts.family) { FlatSwitch(isOn: $look.legible) }
            row(L.t("look.textSize"), wide: true) { picker(Fonts.textSizes.map { ($0, InterfaceZoom.label($0)) }, $look.textSize) }
            row(L.t("settings.language"), last: true) { Text(L.t("settings.language.mac")).foregroundStyle(Theme.text2) }
        }
    }

    // MARK: Export

    @ViewBuilder private var exportPage: some View {
        section(L.t("settings.names")) {
            row(L.t("settings.numbering")) { picker([(2, "01"), (3, "001"), (4, "0001")], $model.opts.digits) }
            row(L.t("settings.suffix.short"), last: true) { field("extrait", $model.opts.suffix, width: 150) }
        }
        section(L.t("settings.after")) {
            row(L.t("settings.reveal.short")) { FlatSwitch(isOn: $revealAfter) }
            row(L.t("settings.trash.short"), last: true) { FlatSwitch(isOn: $trashAfter) }
        }
        section(L.t("settings.finder.title")) {
            row(L.t("settings.finder.item"), last: true) {
                if let on = finderOn {
                    HStack(spacing: 10) {
                        state(L.t(on ? "settings.finder.on" : "settings.finder.off"), ok: on)
                        if !on {
                            button(L.t("settings.finder.open")) {
                                Task {
                                    await FinderExtension.activate()
                                    NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.ExtensionsPreferences")!)
                                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                                    finderOn = await FinderExtension.status()
                                }
                            }
                        }
                    }
                } else { Text("…").foregroundStyle(Theme.text2) }
            }
        }
    }

    // MARK: Reconnaissance

    @ViewBuilder private var recognitionPage: some View {
        SectionTitle(L.t("reco.models")).padding(.bottom, 6)
        ForEach(ModelCatalog.all.filter { $0.available && $0.id != "melband" }) { modelCard($0) }
        note(L.t("reco.local")).padding(.horizontal, 2).padding(.bottom, 16)
        modelsFolder
        let lib = ReferenceLibrary.shared, names = Array(Set(lib.all.map(\.name))).sorted()
        section(L.t("refs.title")) {
            row(L.t("refs.auto"), L.t("reco.names")) { FlatSwitch(isOn: $refsAuto) }
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(names.isEmpty ? L.t("refs.empty") : L.t("refs.count", names.count, lib.referenceCount)).font(.ui(size: 13))
                    Spacer(minLength: 8)
                    button(L.t("reco.purge")) { lib.purge(); refsTick += 1 }.disabled(names.isEmpty).opacity(names.isEmpty ? 0.4 : 1)
                }
                if !names.isEmpty {
                    FlowLayout(spacing: 6) {
                        ForEach(names, id: \.self) { n in Text(n).font(.ui(size: 11.5)).lineLimit(1).padding(.horizontal, 10).padding(.vertical, 3).background(Theme.ctl, in: Capsule()) }
                    }
                }
            }.padding(.vertical, 8)
        }.id(refsTick)
    }

    private func modelCard(_ spec: ModelSpec) -> some View {
        let st = store.state(spec)
        return HStack(spacing: 12) {
            Image(systemName: spec.id == "characters" ? "person" : spec.id == "voices" ? "waveform" : spec.id == "melband" ? "waveform.badge.mic" : "text.line.first.and.arrowtriangle.forward")
                .font(.system(size: 16)).frame(width: 36, height: 36).background(Theme.ctl, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(L.t("model.\(spec.id)")).font(.ui(size: 13, weight: .semibold))
                note(L.t("model.\(spec.id).desc"))
                Text("\(spec.sizeMB) \(L.t("unit.mb"))   \(spec.license)").font(.ui(size: 11)).foregroundStyle(Theme.text2)
                if let dir = ModelFiles.external(spec) { note(L.t("models.reused", (dir.path as NSString).abbreviatingWithTildeInPath)) }
                if case .failed(let e) = st { Text(L.t("find.chars.failed", e)).font(.ui(size: 11)).foregroundStyle(Theme.danger).fixedSize(horizontal: false, vertical: true) }
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 6) {
                switch st {
                case .installed:
                    state(L.t("find.chars.installed"))
                    if let dir = ModelFiles.external(spec) {
                        button(L.t("models.show")) { NSWorkspace.shared.activateFileViewerSelecting([dir]) }.help(dir.path)
                    } else {
                        button(L.t("find.chars.remove")) { store.remove(spec) }
                    }
                case .downloading(let p):
                    Text(L.t("find.chars.downloading", Int(p * 100))).font(.ui(size: 11.5).monospacedDigit()).foregroundStyle(Theme.text2)
                    button(L.t("common.cancel")) { store.cancel(spec) }
                case .notInstalled, .failed:
                    button(L.t("model.download"), primary: true) { store.install(spec) }
                }
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.bottom, 8)
    }

    // MARK: Voix seules

    @ViewBuilder private var voicePage: some View {
        section(L.t("settings.quality")) {
            row(L.t("settings.process"), L.t("settings.process.hint"), last: true, wide: true) {
                picker([(0, L.t("clean.natural")), (1, L.t("clean.strong")), (2, L.t("clean.high"))], Binding(get: { cleanMode }, set: { cleanMode = $0; CleanVoice.choose($0 == 2 ? .high : $0 == 1 ? .strong : .natural); model.cleanModeChanged() }))
            }
        }
        section(L.t("model.melband")) { modelCard(ModelCatalog.melband) }
        modelsFolder
    }

    // MARK: Dossier des modèles

    private var modelsFolder: some View {
        let shown = ModelLocate.sharedDir ?? ModelFiles.dir
        return section(L.t("models.folder")) {
            VStack(alignment: .leading, spacing: 6) {
                Text((shown.path as NSString).abbreviatingWithTildeInPath).font(.ui(size: 12.5, weight: .semibold)).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                note(L.t("models.folder.hint"))
                HStack(spacing: 8) {
                    Spacer(minLength: 0)
                    if ModelLocate.chosenDir != nil { button(L.t("models.folder.auto")) { store.setFolder(nil) } }
                    button(L.t("models.show")) { NSWorkspace.shared.activateFileViewerSelecting([shown]) }
                    button(L.t("models.folder.choose")) {
                        let p = NSOpenPanel(); p.canChooseDirectories = true; p.canChooseFiles = false; p.canCreateDirectories = true; p.directoryURL = shown
                        if p.runModal() == .OK, let u = p.url { store.setFolder(u) }
                    }
                }
            }.padding(.vertical, 8)
        }.onAppear { store.rescan() }
    }

    // MARK: Assistant

    private var mcpPath: String { AgentConfig.mcpExecutable.path }
    private func copy(_ id: String, _ text: String) {
        NSPasteboard.general.clearContents(); NSPasteboard.general.setString(text, forType: .string)
        copied = id
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { if copied == id { copied = nil } }
    }
    private func copyButton(_ id: String, _ title: String, _ text: String) -> some View {
        button(copied == id ? L.t("settings.agent.copied") : title, width: 78) { copy(id, text) }
    }

    @ViewBuilder private var assistantPage: some View {
        section(L.t("settings.access")) {
            row(L.t("settings.agent.allow"), L.t("settings.agent.allow.hint"), last: true) { FlatSwitch(isOn: $agentEnabled) }
        }
        section(L.t("settings.agent.chat")) {
            row(L.t("settings.agent.backend"), wide: true) {
                picker(AgentBackend.allCases.map { ($0.rawValue, $0.title) }, Binding(get: { backend }, set: { backend = $0; testText = nil }))
            }
            switch AgentBackend(rawValue: backend) ?? .claudeCode {
            case .claudeCode:
                row(L.t("settings.agent.cc.path"), L.t("settings.agent.cc.hint")) {
                    HStack(spacing: 10) {
                        let found = AgentConfig.claudePath() != nil
                        state(L.t(found ? "settings.agent.cc.found" : "settings.agent.cc.missing"), ok: found)
                        button(L.t("settings.agent.choose")) {
                            let p = NSOpenPanel(); p.canChooseDirectories = false; p.allowsMultipleSelection = false
                            if p.runModal() == .OK, let u = p.url { ccPath = u.path }
                        }
                    }
                }
                row(L.t("settings.agent.model")) { field(L.t("settings.agent.model.default"), $ccModel, width: 160) }
            case .anthropic:
                row(L.t("settings.agent.key"), L.t("settings.agent.keychain")) { secret("sk-ant-…", $anKey, key: "anthropic") }
                row(L.t("settings.agent.model")) { field("claude-sonnet-5-5", $anModel) }
                row(L.t("settings.agent.base")) { field("https://api.anthropic.com", $anBase) }
            case .openai:
                row(L.t("settings.agent.preset")) {
                    Menu {
                        Button("Ollama") { oaBase = "http://localhost:11434/v1" }
                        Button("LM Studio") { oaBase = "http://localhost:1234/v1" }
                        Button("OpenAI") { oaBase = "https://api.openai.com/v1" }
                        Button("OpenRouter") { oaBase = "https://openrouter.ai/api/v1" }
                    } label: { Text(oaBase.contains("11434") ? "Ollama" : oaBase.contains("1234") ? "LM Studio" : oaBase.contains("openai.com") ? "OpenAI" : oaBase.contains("openrouter") ? "OpenRouter" : "…") }.menuStyle(.borderlessButton).fixedSize()
                }
                row(L.t("settings.agent.base")) { field("http://localhost:11434/v1", $oaBase) }
                row(L.t("settings.agent.model")) { field("llama3.1, gpt-4o…", $oaModel, width: 200) }
                row(L.t("settings.agent.key.optional"), L.t("settings.agent.keychain")) { secret("sk-…", $oaKey, key: "openai") }
            }
            row(L.t("settings.connection"), last: true) {
                HStack(spacing: 10) {
                    if let t = testText { Text(t).font(.ui(size: 11)).foregroundStyle(testOK ? Theme.ok : Theme.text2).lineLimit(2).truncationMode(.middle).frame(maxWidth: 260, alignment: .trailing) }
                    button(L.t("settings.test")) {
                        testText = L.t("settings.agent.test.wait"); testOK = false
                        Task { let r = await AgentChat.shared.test(); testOK = r.ok; testText = r.ok ? L.t("settings.agent.test.ok") : r.text }
                    }
                }
            }
        }
        section(L.t("settings.agent.mcp")) {
            row(L.t("settings.agent.allow.copy"), wide: true) {
                HStack(spacing: 6) {
                    copyButton("claude", L.t("settings.agent.copy.claude"), "claude mcp add --scope user mslice -- \"\(mcpPath)\"")
                    copyButton("json", L.t("settings.agent.copy.json"), "{\n  \"mcpServers\": {\n    \"mslice\": { \"command\": \"\(mcpPath)\" }\n  }\n}")
                    copyButton("toml", L.t("settings.agent.copy.toml"), "[mcp_servers.mslice]\ncommand = \"\(mcpPath)\"")
                }
            }
            row(L.t("settings.agent.log"), last: true) {
                button(L.t("settings.agent.log.open")) {
                    if !FileManager.default.fileExists(atPath: AgentLog.url.path) { try? Data().write(to: AgentLog.url) }
                    NSWorkspace.shared.activateFileViewerSelecting([AgentLog.url])
                }
            }
        }
        note(L.t("settings.agent.mcp.hint")).padding(.horizontal, 2).padding(.top, -8)
    }

    // MARK: Mises à jour

    @ViewBuilder private var updatesPage: some View {
        section("mSLICE \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?")") {
            row(L.t("settings.autoUpdate")) { FlatSwitch(isOn: $autoUpdate) }
            row(L.t("settings.daily")) { button(L.t("settings.check")) { UpdateEngine.shared.checkNow() } }
            row(L.t("settings.aboutApp"), last: true) { button(L.t("settings.agent.log.open")) { AppDelegate.shared?.showAbout() } }
        }
    }
}

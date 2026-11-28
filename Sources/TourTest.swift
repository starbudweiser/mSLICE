// mSLICE — essai `--selftest-tour` : étapes complètes dans les quatre langues, navigation, onglet de droite rétabli.
import Foundation

@MainActor
enum TourTest {
    static func run() -> Int32 {
        var failures = 0
        func check(_ ok: Bool, _ msg: String) { print((ok ? "OK     " : "ÉCHEC  ") + msg); if !ok { failures += 1 } }
        let ud = UserDefaults.standard
        let tour = TourModel.shared

        // 1. textes : chaque étape a un titre et ses paragraphes, non vides, dans fr / en / es / it ; Markdown valide
        var missing: [String] = [], badMarkdown: [String] = []
        for s in TourStep.allCases {
            for key in [s.titleKey()] + s.bodyKeys() {
                guard let row = L.table[key], row.count == 4, !row.contains(where: { $0.trimmingCharacters(in: .whitespaces).isEmpty }) else { missing.append(key); continue }
                for (i, txt) in row.enumerated() where (try? AttributedString(markdown: txt, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) == nil { badMarkdown.append("\(key)[\(i)]") }
            }
        }
        check(missing.isEmpty, "10 étapes : titres et corps présents dans les 4 langues\(missing.isEmpty ? "" : " — manque : \(missing)")")
        check(badMarkdown.isEmpty, "Markdown en ligne valide dans tous les textes\(badMarkdown.isEmpty ? "" : " — \(badMarkdown)")")
        check(TourStep.allCases.count == 10, "10 étapes")
        for k in ["tour.kicker", "tour.example", "tour.skip", "tour.prev", "tour.next", "tour.start", "tour.finish", "menu.help", "menu.tour"] {
            check(L.table[k]?.count == 4, "texte « \(k) » dans les 4 langues")
        }
        // le moteur d'apprentissage est cité aux étapes demandées (bienvenue, personnes, dialogues, bibliothèque), dans chaque langue
        let words = ["moteur d'apprentissage", "learning engine", "motor de aprendizaje", "motore di apprendimento"]
        for s in [TourStep.welcome, .people, .dialogues, .library] {
            let all = s.bodyKeys().compactMap { L.table[$0] }
            check((0..<4).allSatisfy { i in all.contains { $0[i].contains(words[i]) } }, "étape « \(s.id) » : le moteur d'apprentissage est cité (4 langues)")
        }

        // 2. ancres et onglets
        check(TourStep.welcome.anchor == nil && TourStep.end.anchor == nil && TourStep.library.anchor == nil, "bienvenue, fin et bibliothèque : pas d'ancre (carte au centre / feuille d'exemple)")
        check(TourStep.people.tab == 2 && TourStep.dialogues.tab == 3 && TourStep.split.tab == 3 && TourStep.export.tab == 0 && TourStep.cut.tab == 0, "onglets : couper 0, personnes 2, dialogues 3")

        // 3. navigation et onglet rétabli
        ud.set(1, forKey: "rightTab")
        tour.start()
        check(tour.active && tour.index == 0, "démarre à l'étape 1")
        check(ud.bool(forKey: TourModel.seenKey), "clé « vue » posée au démarrage")
        tour.prev(); check(tour.index == 0, "Précédent à l'étape 1 : reste à 1")
        for _ in 0..<4 { tour.next() }
        check(tour.step == .people && ud.integer(forKey: "rightTab") == 2, "étape 5 : onglet Personnes affiché")
        tour.next(); check(tour.step == .dialogues && ud.integer(forKey: "rightTab") == 3, "étape 6 : onglet Dialogues affiché")
        tour.go(99); check(tour.index == 9, "aller trop loin : borné à l'étape 10")
        check(TourModel.shared.handleKey(keyCode: 123) && tour.index == 8, "touche ← : étape précédente")
        check(TourModel.shared.handleKey(keyCode: 0) && tour.active, "autre touche : avalée, visite toujours ouverte")
        tour.go(9); tour.next()
        check(!tour.active, "Suivant à la dernière étape : termine")
        check(ud.integer(forKey: "rightTab") == 1, "onglet de départ rétabli (1)")
        check(!TourModel.shared.handleKey(keyCode: 123), "visite fermée : les touches ne sont plus avalées")
        ud.removeObject(forKey: "rightTab"); tour.start(at: 4); _ = tour.handleKey(keyCode: 53)
        check(!tour.active && ud.object(forKey: "rightTab") == nil, "Échap : ferme, et sans onglet de départ rien n'est laissé")
        ud.removeObject(forKey: TourModel.seenKey)

        print(failures == 0 ? "Tous les essais de la visite guidée passent." : "\(failures) échec(s).")
        return failures == 0 ? 0 : 1
    }
}

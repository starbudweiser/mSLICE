"""mSLICE — document « Interface » (FR | EN) : design Flat Mat et Flat Round, anatomie de la fenêtre, onglets Couper, Personnes, Dialogues, Agent, états, raccourcis."""
from socle_pdf import *

d = Doc("interface", ("Interface", "Interface"), "cover-interface.jpg")
d.cover(("L'interface écran par écran : design Flat Round, fenêtre, onglets Couper, Personnes et Dialogues, agent, états, raccourcis, langues.",
         "The interface screen by screen: Flat Round design, window, Cut, People and Dialogues tabs, agent, states, shortcuts, languages."))
d.toc()

# 1 --------------------------------------------------------------------------------------------------------------------------------------
d.opener("1", ("Le design Flat Round", "The Flat Round design"),
         ("Des surfaces mates et plates, sans ombre ni dégradé : la hiérarchie vient des aplats, de filets d'un pixel et d'une seule couleur d'accent. Sombre, clair (le sable de Socle) ou automatique. Depuis la 1.11, le style Flat Round arrondit tout avec un seul réglage.",
          "Matte, flat surfaces with no shadows or gradients: hierarchy comes from flat fills, one-pixel hairlines and a single accent colour. Dark, light (the Socle sand) or automatic. Since 1.11, the Flat Round style rounds everything with a single setting."),
         "spot-slice.jpg", ("Design", "Design"))


def sw(name, hexv, fg, role):
    return f'<div class="sw" style="background:{hexv};color:{fg}"><b>{name}</b>{hexv}<br>{role}</div>'


dark = [("Fond", "#131316", "#f5f5f7", "fenêtre"), ("Carte", "#1c1c1f", "#f5f5f7", "contenu"), ("Contrôle", "#2c2c31", "#f5f5f7", "champs, boutons"), ("Texte", "#f5f5f7", "#131316", "principal"),
        ("Accent", "#0a84ff", "#ffffff", "choix actifs"), ("Morceau", "#f08a52", "#2a1d0c", "timeline, « m »"), ("Réussi", "#30d158", "#0c2a14", "validé"), ("Danger", "#ff453a", "#ffffff", "tête de lecture")]
dark_en = ["Background", "Card", "Control", "Text", "Accent", "Piece", "Success", "Danger"]
role_en = ["window", "content", "fields, buttons", "primary", "active choices", "timeline, “m”", "valid", "playhead"]
light = [("Fond", "#ece3d0", "#2b2619", "fenêtre"), ("Carte", "#f7f1e3", "#2b2619", "contenu"), ("Contrôle", "#e1d6bd", "#2b2619", "champs, boutons"), ("Texte", "#2b2619", "#ece3d0", "principal"),
         ("Accent", "#0369a1", "#ffffff", "choix actifs"), ("Morceau", "#d9622b", "#ffffff", "timeline, « m »"), ("Réussi", "#276038", "#ffffff", "validé"), ("Alerte", "#764b06", "#ffffff", "à noter")]
light_en = ["Background", "Card", "Control", "Text", "Accent", "Piece", "Success", "Warning"]
role_en2 = ["window", "content", "fields, buttons", "primary", "active choices", "timeline, “m”", "valid", "heads-up"]
sw_fr = '<div class="grid4">' + "".join(sw(n, h, f, r) for n, h, f, r in dark) + "</div><div style='height:5px'></div><div class='grid4'>" + "".join(sw(n, h, f, r) for n, h, f, r in light) + "</div>"
sw_en = '<div class="grid4">' + "".join(sw(dark_en[i], h, f, role_en[i]) for i, (n, h, f, r) in enumerate(dark)) + "</div><div style='height:5px'></div><div class='grid4'>" + "".join(sw(light_en[i], h, f, role_en2[i]) for i, (n, h, f, r) in enumerate(light)) + "</div>"

comp = ('<div style="background:#131316;border-radius:10px;padding:10px 12px;display:flex;gap:7px;flex-wrap:wrap;align-items:center">'
        '<span style="background:#2c2c31;color:#f5f5f7;border-radius:7px;padding:5px 12px;font-weight:600;font-size:8.6pt">{a}</span>'
        '<span style="background:#0a84ff;color:#fff;border-radius:7px;padding:5px 12px;font-weight:700;font-size:8.6pt">{b}</span>'
        '<span style="background:#e8a257;color:#2a1d0c;border-radius:7px;padding:5px 12px;font-weight:700;font-size:8.6pt">{c}</span>'
        '<span style="background:#2c2c31;color:#f5f5f7;border-radius:99px;padding:3px 4px 3px 10px;font-weight:600;font-size:8.4pt">{p} <span style="color:#98989f">✕</span></span>'
        '<span style="background:rgba(48,209,88,.18);color:#30d158;border-radius:99px;padding:2px 9px;font-weight:600;font-size:8pt">{t}</span>'
        '<span style="display:inline-block;width:30px;height:17px;border-radius:99px;background:#f5f5f7;position:relative"><span style="position:absolute;right:2px;top:2px;width:13px;height:13px;border-radius:50%;background:#131316"></span></span></div>')

d.add(title(("Design", "Design"), ("Une palette, deux thèmes", "One palette, two themes")) +
      bi2(f'<figure>{sw_fr}<figcaption>Figure 1 : Sombre (haut) et clair sable (bas) : seuls le bleu d\'accent et l\'orange des morceaux et du « m » sortent des neutres.</figcaption></figure>',
          f'<figure>{sw_en}<figcaption>Figure 1: Dark (top) and light sand (bottom): only the accent blue and the orange of the pieces and the “m” leave the neutrals.</figcaption></figure>') +
      bullets([("<b>Mat et plat</b> : des aplats, un filet d'1 px, aucune ombre, aucun flou.", "<b>Matte and flat</b>: flat fills, a 1 px hairline, no shadow, no blur."),
               ("<b>Le « m » orange</b> : le « m » du nom mSLICE prend toujours l'orange du logo.", "<b>The orange “m”</b>: the “m” of the mSLICE name always takes the logo's orange."),
               ("<b>Coins arrondis</b> : un seul réglage d'arrondi mène la fenêtre, les cartes, les boutons et les pastilles.", "<b>Rounded corners</b>: a single rounding setting drives the window, the cards, the buttons and the pills.")]) +
      bi2("<h4>Composants</h4>" + comp.format(a="Bouton", b="Principal", c="Extraire", p="Musique", t="2 s · 19 plans"), "<h4>Components</h4>" + comp.format(a="Button", b="Primary", c="Extract", p="Music", t="2 s · 19 shots")),
      ("Design", "Design"))

# 2 --------------------------------------------------------------------------------------------------------------------------------------
marks = [(60, 3.2), (16.5, 11.5), (62, 24), (31, 66.1), (50, 80), (71.4, 10), (86, 45.5), (86, 87)]
legend_items = [("Barre du haut : fichier, agent, raccourcis, thème.", "Top bar: file, agent, shortcuts, theme."),
                ("Fichiers ouverts (rouverts au lancement) et précédents.", "Open files (reopened at launch) and previous ones."),
                ("Lecteur : image exacte, suit la souris.", "Player: exact frame, follows the mouse."),
                ("Commandes : lecture, entrée I, sortie O.", "Controls: play, in I, out O."),
                ("Timeline : vignettes, onde, morceaux orange.", "Timeline: thumbnails, waveform, orange pieces."),
                ("Panneau de droite : Couper, Personnes, Dialogues.", "Right panel: Cut, People, Dialogues."),
                ("Morceaux : liste, durée gardée, retirer les blancs.", "Pieces: list, kept duration, remove gaps."),
                ("Export : barre unique et feuille d'options.", "Export: single bar and options sheet.")]
d.chapter("2", ("La fenêtre", "The window"))
d.add(title(("Fenêtre", "Window"), ("Une fenêtre, huit zones", "One window, eight zones")) +
      shot_marked("ui-edit", marks, legend_items),
      ("Fenêtre", "Window"))

# 3 --------------------------------------------------------------------------------------------------------------------------------------
d.chapter("3", ("Couper : morceaux et export", "Cut: pieces and export"))
d.add(title(("Couper", "Cut"), ("Le bistouri et la timeline", "The scalpel and the timeline")) +
      fig((img("../img/timeline-fr.jpg"), img("../img/timeline-en.jpg")), ("Figure 3 : Trois morceaux sur la timeline ; le 2 est sélectionné.", "Figure 3: Three pieces on the timeline; piece 2 is selected."), shot=True) +
      text(["<kbd>I</kbd> pose l'entrée, <kbd>O</kbd> pose la sortie et crée le morceau. Vous pouvez en garder autant que vous voulez, et glisser chaque poignée pour ajuster.",
            "<b>Aimant : images clés</b> cale la coupure sur une image clé (utile en copie directe). Le menu <b>…</b> propose <b>Auto : silences début / fin</b> (retire d'un clic le silence du début et de la fin) et le rappel des touches. La forme d'onde prend la couleur de la personne pour les morceaux venus de l'onglet Personnes."],
           ["<kbd>I</kbd> sets the in point, <kbd>O</kbd> sets the out point and creates the piece. Keep as many as you like, and drag each handle to adjust.",
            "<b>Snap: keyframes</b> snaps the cut to a keyframe (useful for direct copy). The <b>…</b> menu offers <b>Auto: start/end silence</b> (removes the opening and closing silence in one click) and the key hints. The waveform takes the person's colour for pieces coming from the People tab."], tags=True) +
      note(("Sans recompression, une vidéo ne peut démarrer que sur une image clé : l'interface vous dit de combien l'entrée a reculé.", "Without re-encoding, a video can only start on a keyframe: the interface tells you how far the in point moved back.")),
      ("Couper", "Cut"))

def sp(name, fr, en):
    """Capture étroite du panneau (sombre, FR et EN) à gauche, texte à côté."""
    return shot_side("panel-" + name, fr, en, "52mm")


d.add(title(("Couper", "Cut"), ("Morceaux et barre d'export", "Pieces and export bar")) +
      sp("edit",
           "<h4>Morceaux</h4><p>Chaque morceau a un numéro et un nom de fichier. L'encadré ambre rappelle la copie directe : l'entrée recule jusqu'à l'image clé.</p><h4>Retirer les blancs</h4><p>L'interrupteur hachure sur la timeline ce qui serait coupé ; un curseur d'intensité (<b>Doux</b> … <b>Serré</b>) règle le seuil. « Appliquer aux morceaux » les resserre, <kbd>⌘Z</kbd> annule.</p><h4>Barre d'export</h4><p>« Exporter N morceaux » exporte tout de suite, avec les réglages du fichier d'origine et la taille estimée. Le bouton à côté (icône de réglages orange) ouvre la feuille d'options.</p>",
           "<h4>Pieces</h4><p>Each piece has a number and a file name. The amber box reminds you about direct copy: the in point moves back to the keyframe.</p><h4>Remove gaps</h4><p>The switch hatches on the timeline what would be cut; a strength slider (<b>Gentle</b> … <b>Tight</b>) sets the threshold. “Apply to pieces” tightens them, <kbd>⌘Z</kbd> undoes.</p><h4>Export bar</h4><p>“Export N pieces” exports at once, with the source file's settings and the estimated size. The button next to it (orange settings icon) opens the options sheet.</p>"),
      ("Couper", "Cut"))

d.add(title(("Couper", "Cut"), ("La feuille d'options", "The options sheet")) +
      shot("ui-options", ("Figure 4 : La feuille d'options : combien de fichiers, quel format, quel son, quels blancs, où enregistrer.", "Figure 4: The options sheet: how many files, which format, which sound, which gaps, where to save."), width="86%") +
      bullets([("<b>Combien de fichiers</b> : un par morceau (<code>demo_01</code>…) ou un seul fichier fusionné, M4A compris.", "<b>How many files</b>: one per piece (<code>demo_01</code>…) or a single merged file, M4A included."),
               ("<b>Quel format</b> : copie directe (instantanée, sans perte) ou recompression, MP4, MOV, MKV, WebM, MP3, M4A, WAV, FLAC, AIFF, Opus.", "<b>Which format</b>: direct copy (instant, lossless) or re-encode, MP4, MOV, MKV, WebM, MP3, M4A, WAV, FLAC, AIFF, Opus."),
               ("<b>Quel son</b> : d'origine, ou <b>Voix seules</b> (musique et bruits retirés) ; <b>Blancs</b> : garder ou retirer les silences.", "<b>Which sound</b>: original, or <b>Voice only</b> (music and noise removed); <b>Gaps</b>: keep or remove the silences."),
               ("Toutes les options restent visibles, noms des fichiers compris. La taille et la durée estimées sont fixées au-dessus des boutons.", "All the options stay visible, file names included. The estimated size and time are pinned above the buttons.")]),
      ("Couper", "Cut"))

d.add(title(("Couper", "Cut"), ("Pendant l'export", "During export")) +
      shot("ui-export", ("Figure 5 : La feuille d'export : un fichier par ligne, avec sa progression.", "Figure 5: The export sheet: one file per line, with its progress."), width="86%") +
      text("L'export ne bloque pas l'appli et s'annule à tout moment. Vos originaux ne sont jamais modifiés.", "Export never blocks the app and can be cancelled at any time. Your originals are never modified.", lead=True, tags=True) +
      note(("Un clic droit dans le Finder propose aussi « Extraire des morceaux avec mSLICE… » et « Élaguer début et fin avec mSLICE… » pour plusieurs fichiers à la fois.", "A right-click in the Finder also offers “Extract pieces with mSLICE…” and “Trim start and end with mSLICE…” for several files at once.")),
      ("Couper", "Cut"))

# 4 --------------------------------------------------------------------------------------------------------------------------------------
d.opener("4", ("Trouver : de l'analyse aux morceaux", "Find: from analysis to pieces"),
         ("Dans l'onglet Personnes : un bouton, quelques secondes, puis des critères à combiner (scènes, sons, personnes). Ce qui est trouvé devient des morceaux ordinaires.",
          "In the People tab: one button, a few seconds, then criteria to combine (scenes, sounds, people). What is found becomes ordinary pieces."),
         "spot-listen.jpg", ("Trouver", "Find"), right=True)

cardsimg = lambda l: f'<div style="display:flex;gap:5mm;align-items:flex-start"><img src="../img/pcard-before-{l}.jpg" style="width:60mm;border-radius:9px"><img src="../img/pcard-running-{l}.jpg" style="width:60mm;border-radius:9px"></div>'
d.add(title(("Trouver", "Find"), ("Avant et pendant l'analyse", "Before and during analysis")) +
      bi2(f"<figure>{cardsimg('fr')}<figcaption>Figure 6 : À gauche : avant. À droite : en cours.</figcaption></figure>", f"<figure>{cardsimg('en')}<figcaption>Figure 6: Left: before. Right: running.</figcaption></figure>") +
      text(["<b>Avant</b> : la carte donne la durée prévue (environ 1 s par minute de vidéo) et rappelle que tout reste sur le Mac.",
            "<b>En cours</b> : on peut continuer à travailler, ou cliquer sur « Annuler »."],
           ["<b>Before</b>: the card gives the expected time (about 1 s per minute of video) and says everything stays on the Mac.",
            "<b>Running</b>: you can keep working, or click “Cancel”."], tags=True) +
      note(("Pour un fichier audio, l'analyse ne cherche que des sons.", "For an audio file, the analysis only looks for sounds.")),
      ("Trouver", "Find"))

d.add(title(("Trouver", "Find"), ("Les résultats", "The results")) +
      sp("find-themes",
           "<h4>Scènes et sons</h4><p>La carte « Chercher par thème » liste les scènes et les sons repérés. Chaque ligne donne le nombre de passages et la durée. Un clic ajoute la ligne à la sélection.</p><h4>Piste de résultats</h4><p>Sous la forme d'onde : orange pour les passages gardés, gris pour les passages écartés. Un clic y amène la tête de lecture.</p><h4>Relancer</h4><p>La flèche en haut de chaque carte relance l'analyse ou la reconnaissance.</p>",
           "<h4>Scenes and sounds</h4><p>The “Search by theme” card lists the scenes and sounds spotted. Each row gives the number of passages and the duration. A click adds the row to the selection.</p><h4>Results lane</h4><p>Under the waveform: orange for kept passages, grey for dropped ones. A click moves the playhead there.</p><h4>Run again</h4><p>The arrow at the top of each card reruns the analysis or the recognition.</p>"),
      ("Trouver", "Find"))

d.add(title(("Trouver", "Find"), ("La sélection", "The selection")) +
      sp("find-choice",
           "<h4>Critères</h4><p>Chaque critère est une pastille. Cliquez sur ET ou SAUF pour changer. « + Critère » en ajoute un.</p><h4>Plans entiers</h4><p>Garde le plan complet autour de chaque passage. Éteint : marge de 0,3 s.</p><h4>Passages</h4><p>Cochez ou décochez. Les passages écartés restent visibles, grisés, avec la raison.</p><h4>Ajouter</h4><p>Le bouton annonce le nombre de morceaux et leur durée.</p>",
           "<h4>Criteria</h4><p>Each criterion is a pill. Click AND or EXCEPT to switch. “+ Criterion” adds one.</p><h4>Whole shots</h4><p>Keeps the full shot around each passage. Off: 0.3 s margin.</p><h4>Passages</h4><p>Tick or untick. Dropped passages stay visible, greyed, with the reason.</p><h4>Add</h4><p>The button announces the number of pieces and their duration.</p>"),
      ("Trouver", "Find"))

d.add(title(("Trouver", "Find"), ("Morceaux ajoutés", "Pieces added")) +
      sp("find-added",
           "<p class='lead'>« Alma, sauf quand il y a de la musique, en plans entiers » : un seul morceau de 12 secondes.</p><p>Les morceaux ajoutés apparaissent en orange sur la timeline et dans l'onglet Édition.</p><p><kbd>⌘Z</kbd> annule l'ajout d'un seul coup.</p>",
           "<p class='lead'>“Alma, except when there is music, whole shots”: a single 12-second piece.</p><p>Added pieces appear in orange on the timeline and in the Editing tab.</p><p><kbd>⌘Z</kbd> undoes the addition in one go.</p>"),
      ("Trouver", "Find"))

# 5 --------------------------------------------------------------------------------------------------------------------------------------
d.opener("5", ("Personnes", "People"),
         ("Une liste, une ligne par personne : visage, voix, couleur. On coche, on choisit « à l'écran », « parle » ou « seul », et l'on garde ces moments.",
          "One list, one row per person: face, voice, colour. Tick, choose “on screen”, “speaks” or “alone”, and keep those moments."),
         "spot-faces.jpg", ("Personnes", "People"))

d.add(title(("Personnes", "People"), ("Les modèles, en option", "The models, optional")) +
      sp("people-models",
           "<h4>Visages et voix</h4><p>Deux cartes proposent chacune un modèle externe : « Télécharger » (≈ 60 Mo pour les visages, ≈ 27 Mo pour les voix), seulement si vous le voulez. Ils se vérifient avant chaque usage et se suppriment d'un clic.</p><h4>Analyser</h4><p>« Reconnaître » : environ 1 s par minute de vidéo, en arrière-plan, résultat gardé avec le fichier.</p>",
           "<h4>Faces and voices</h4><p>Two cards each offer an external model: “Download” (≈ 60 MB for faces, ≈ 27 MB for voices), only if you want it. They are verified before every use and removed with a click.</p><h4>Analyse</h4><p>“Recognise”: about 1 s per minute of video, in the background, result kept with the file.</p>"),
      ("Personnes", "People"))

d.add(title(("Personnes", "People"), ("Qui est dans cette vidéo", "Who is in this video")) +
      sp("people-list",
           "<h4>La liste</h4><p>Avatar, nom, temps à l'écran, repère de voix, case à cocher. Une couleur par personne.</p><h4>Clic droit</h4><p>Renommer, réunir, séparer, écouter la voix, lier visage et voix, écarter.</p><h4>À vérifier</h4><p>Suggestions de réunion dans un encadré, avec un bouton « Oui » : rien n'est réuni sans accord.</p><h4>Bibliothèque</h4><p>Les noms et corrections sont retenus d'une vidéo à l'autre (Réglages ▸ Bibliothèque de références).</p>",
           "<h4>The list</h4><p>Avatar, name, time on screen, voice mark, checkbox. One colour per person.</p><h4>Right-click</h4><p>Rename, join, split, listen to the voice, link face and voice, discard.</p><h4>To check</h4><p>Join suggestions in a box with a “Yes” button: nothing is joined without your OK.</p><h4>Library</h4><p>Names and corrections are remembered from one video to the next (Settings ▸ Reference library).</p>"),
      ("Personnes", "People"))

d.add(title(("Personnes", "People"), ("Garder les moments", "Keep the moments")) +
      sp("people-moments",
           "<h4>Le sélecteur</h4><p><b>sont visibles</b>, <b>parlent</b> ou <b>sont seuls</b> : trois façons de garder les moments d'une personne.</p><h4>La piste</h4><p>Sous la forme d'onde, les moments déjà resserrés, dans la couleur de la personne ; les bords qui touchent un autre locuteur se calent dans la pause la plus proche.</p><h4>La barre du bas</h4><p>Résumé (nombre de moments, durée), interrupteur « Retirer les blancs », puis « Ajouter aux morceaux » et « Exporter… » (un fichier par personne, ou fusionné).</p>",
           "<h4>The selector</h4><p><b>are visible</b>, <b>speak</b> or <b>are alone</b>: three ways to keep a person's moments.</p><h4>The lane</h4><p>Under the waveform, the already tightened moments in the person's colour; edges touching another speaker snap to the nearest pause.</p><h4>The bottom bar</h4><p>Summary (number of moments, length), “Remove gaps” switch, then “Add to pieces” and “Export…” (one file per person, or merged).</p>"),
      ("Personnes", "People"))

# 6 --------------------------------------------------------------------------------------------------------------------------------------
d.opener("6", ("Dialogues", "Dialogues"),
         ("La liste des répliques d'un film ou d'un épisode : texte, personnage coloré, écoute, correction, et trois sorties.",
          "The list of a film's or an episode's lines: text, coloured character, listening, fixing, and three outputs."),
         "spot-dialogues.jpg", ("Dialogues", "Dialogues"), right=True)

d.add(title(("Dialogues", "Dialogues"), ("La liste des répliques", "The list of lines")) +
      shot("ui-dialogues", ("Figure 7 : L'onglet Dialogues : répliques, pastilles de filtre par personnage, piste verte sous la timeline.", "Figure 7: The Dialogues tab: lines, filter pills per character, lane under the timeline."), width="86%") +
      bullets([("<b>Clic</b> : tête de lecture ; <kbd>Espace</kbd> : écoute ; la réplique choisie suit la lecture.", "<b>Click</b>: playhead; <kbd>Space</kbd>: listen; the selected line follows playback."),
               ("<b>Pastilles</b> : « Tous », un personnage (vignette, nombre de répliques), « Sans personnage » ; elles passent à la ligne au lieu de déborder.", "<b>Pills</b>: “All”, a character (thumbnail, line count), “No character”; they wrap instead of overflowing.")]),
      ("Dialogues", "Dialogues"))

d.add(title(("Dialogues", "Dialogues"), ("Qui parle, corriger, envoyer", "Who speaks, fix, send")) +
      sp("dialogues-who",
           "<h4>Qui parle</h4><p>Par la parole de chaque réplique, puis le visage ; les noms des sous-titres d'abord. « Qui ? » quand on ne peut pas trancher.</p><h4>Corriger</h4><p>Double-clic : texte, personnage, écarter, <b>« Couper en deux ici »</b> (bouton sur sa propre ligne, à l'endroit du curseur dans le texte). Chaque correction de personnage enrichit la voix. Le nom d'un personnage se corrige sur sa pastille (double-clic ou clic droit).</p><h4>Fusionner</h4><p>⌘-clic ou ⇧-clic sur des répliques qui se suivent, puis « Fusionner les N répliques ».</p><h4>Sorties</h4><p>« Ajouter aux morceaux », « Exporter WAV + SRT » et le bouton vert d'envoi à mCASTING.</p>",
           "<h4>Who speaks</h4><p>By each line's own speech, then the face; subtitle names first. “Who?” when it cannot decide.</p><h4>Fix</h4><p>Double-click: text, character, discard, <b>“Split in two here”</b> (a button on its own line, at the cursor position in the text). Each character fix enriches the voice. A character's name is fixed on its pill (double-click or right-click).</p><h4>Merge</h4><p>⌘-click or ⇧-click lines that follow each other, then “Merge the N lines”.</p><h4>Outputs</h4><p>“Add to pieces”, “Export WAV + SRT” and the green send button to mCASTING.</p>"),
      ("Dialogues", "Dialogues"))

# 6 --------------------------------------------------------------------------------------------------------------------------------------
d.chapter("7", ("Agent", "Agent"))
d.add(title(("Agent", "Agent"), ("Discuter avec le fichier", "Talking to your file")) +
      sp("agent",
           "<p class='lead'>Décrivez ce que vous voulez : l'agent pose les morceaux et exporte, toujours vers de nouveaux fichiers.</p><p>Désactivé par défaut : Réglages ▸ « Autoriser un agent ». Claude Code, API Anthropic, ou serveur compatible OpenAI.</p><p>Chaque outil appelé s'affiche dans la conversation ; un refus apparaît en rouge.</p>",
           "<p class='lead'>Describe what you want: the agent places the pieces and exports, always to new files.</p><p>Off by default: Settings ▸ “Allow an agent”. Claude Code, Anthropic API, or an OpenAI-compatible server.</p><p>Each tool called shows in the conversation; a refusal appears in red.</p>"),
      ("Agent", "Agent"))

# 7 --------------------------------------------------------------------------------------------------------------------------------------
d.chapter("8", ("Raccourcis, réglages, langues", "Shortcuts, settings, languages"))
d.add(title(("Raccourcis", "Shortcuts"), ("Tout au clavier", "All on the keyboard")) +
      shot("ui-shortcuts", ("Figure 8 : La feuille « Raccourcis clavier » (⌘/).", "Figure 8: The “Keyboard shortcuts” sheet (⌘/)."), width="72%") +
      table((["Touche", "Action"], ["Key", "Action"]),
            [(["<kbd>I</kbd> <kbd>O</kbd>", "entrée · sortie (crée le morceau)"], ["<kbd>I</kbd> <kbd>O</kbd>", "in · out (creates the piece)"]),
             (["<kbd>Espace</kbd> <kbd>J</kbd> <kbd>K</kbd> <kbd>L</kbd>", "lecture, vitesses"], ["<kbd>Space</kbd> <kbd>J</kbd> <kbd>K</kbd> <kbd>L</kbd>", "play, speeds"]),
             (["<kbd>←</kbd> <kbd>→</kbd> · <kbd>↑</kbd> <kbd>↓</kbd>", "une image · une image clé"], ["<kbd>←</kbd> <kbd>→</kbd> · <kbd>↑</kbd> <kbd>↓</kbd>", "one frame · one keyframe"]),
             (["<kbd>⌫</kbd> <kbd>⌘Z</kbd> <kbd>⌘↩</kbd>", "supprimer · annuler · extraire"], ["<kbd>⌫</kbd> <kbd>⌘Z</kbd> <kbd>⌘↩</kbd>", "delete · undo · extract"])]),
      ("Raccourcis", "Shortcuts"))

setimg = lambda l: f'<div style="display:flex;gap:5mm;align-items:flex-start"><img src="../img/win-set-{l}.jpg" style="width:42mm;border-radius:9px;box-shadow:0 1mm 3mm rgba(38,35,30,.25)"><img src="../img/win-setag-{l}.jpg" style="width:42mm;border-radius:9px;box-shadow:0 1mm 3mm rgba(38,35,30,.25)"><img src="../img/win-about-{l}.jpg" style="width:28mm;border-radius:9px;box-shadow:0 1mm 3mm rgba(38,35,30,.25)"></div>'
d.add(title(("Réglages", "Settings"), ("Réglages et « À propos »", "Settings and “About”")) +
      bi2(f"<figure>{setimg('fr')}<figcaption>Figure 9 : Général, Agent, À propos.</figcaption></figure>", f"<figure>{setimg('en')}<figcaption>Figure 9: General, Agent, About.</figcaption></figure>") +
      bullets([("<b>Général</b> : langue (français, anglais, espagnol, italien), apparence (clair, sombre, automatique) ; export ; <b>voix seules</b> (qualité « Naturelle » ou « Renforcée ») ; Finder ; <b>bibliothèque de références</b> (reconnaissance automatique, voir ce qui est appris, purger) ; mises à jour.", "<b>General</b>: language (French, English, Spanish, Italian), appearance (light, dark, automatic); export; <b>voice only</b> (“Natural” or “Strong” quality); Finder; <b>reference library</b> (automatic recognition, see what has been learned, clear); updates."),
               ("<b>Agent</b> : autoriser, choisir le moteur, copier la configuration pour d'autres agents ; clés gardées dans le Trousseau.", "<b>Agent</b>: allow, choose the engine, copy the setup for other agents; keys kept in the Keychain."),
               ("<b>À propos</b> : version, licence MIT, crédits, lien « ♥ Soutenir le projet ».", "<b>About</b>: version, MIT licence, credits, “♥ Support the project” link.")]),
      ("Réglages", "Settings"))

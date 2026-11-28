"""mSLICE — document « Documentation » (FR | EN) : guide d'utilisation en langage simple, de l'installation à l'agent."""
from lib import *

def pl(name, theme="light"):
    def im(l): return f'<img src="../img/panel-{name}-{l}-{theme}.jpg" style="width:50mm;border-radius:9px;box-shadow:0 1mm 3mm rgba(38,35,30,.25)">'
    def go(fr, en):
        return bi2(f'<div style="display:flex;gap:6mm;align-items:flex-start">{im("fr")}<div style="flex:1">{fr}</div></div>', f'<div style="display:flex;gap:6mm;align-items:flex-start">{im("en")}<div style="flex:1">{en}</div></div>')
    return go



d = Doc("documentation", "Documentation", ("Documentation", "Documentation"), "../img/cover-doc.jpg", version="1.23", date=("28 novembre 2026", "November 28, 2026"))
d.cover(("Le guide d'utilisation : installer, couper, exporter, nettoyer la voix, trouver des scènes, des sons, des personnes et des répliques, piloter par un agent.",
         "The user guide: install, cut, export, clean the voice, find scenes, sounds, people and lines, drive it with an agent."))
d.toc([("1", ("Prise en main", "Getting started"), "3"), ("2", ("Couper et exporter", "Cutting and exporting"), "5"), ("3", ("Trouver", "Find"), "9"), ("4", ("Les personnes", "People"), "12"),
       ("5", ("Les dialogues", "Dialogues"), "17"), ("6", ("L'agent", "The agent"), "22"), ("7", ("Réglages et données", "Settings and data"), "24"), ("8", ("Dépannage", "Troubleshooting"), "25"), ("9", ("Licences et soutien", "Licences and support"), "26")])

# 1 ---------------------------------------------------------------------------------------------------------------------------------------------
d.opener("1", ("Prise en main", "Getting started"),
         ("mSLICE coupe des fichiers audio et vidéo : on marque les morceaux à garder, puis on les exporte tels quels ou on les fusionne.",
          "mSLICE cuts audio and video files: mark the pieces to keep, then export them as they are or merge them."),
         "../img/spot-slice.jpg", ("Démarrer", "Start"))

d.add(title(("Installation", "Installation"), ("Quatre gestes", "Four gestures")) +
      cards([("1 · Télécharger", "Prenez le fichier <code>.zip</code> de la dernière version sur GitHub (page « Releases »).", "1 · Download", "Take the latest <code>.zip</code> from GitHub (“Releases” page)."),
             ("2 · Installer", "Décompressez, puis glissez <b>mSLICE.app</b> dans Applications.", "2 · Install", "Unzip, then drag <b>mSLICE.app</b> into Applications."),
             ("3 · Ouvrir un fichier", "Glissez-le sur la fenêtre, ou faites un clic droit dessus dans le Finder.", "3 · Open a file", "Drop it on the window, or right-click it in the Finder."),
             ("4 · Marquer et extraire", "<kbd>I</kbd> pose l'entrée, <kbd>O</kbd> la sortie. <kbd>⌘↩</kbd> extrait.", "4 · Mark and extract", "<kbd>I</kbd> sets the in point, <kbd>O</kbd> the out point. <kbd>⌘↩</kbd> extracts.")]) +
      table((["Il vous faut", "Détail"], ["You need", "Detail"]),
            [(["Un Mac", "Apple Silicon, macOS 14 ou plus récent"], ["A Mac", "Apple Silicon, macOS 14 or later"]),
             (["Aucun compte", "Aucun accès réseau, sauf la mise à jour et, si vous l'acceptez, les modèles des visages et des voix"], ["No account", "No network access, except updates and, if you agree, the face and voice models"]),
             (["Mises à jour", "Vérifiées chaque jour ; installation automatique facultative"], ["Updates", "Checked every day; automatic installation is optional"]),
             (["Visite guidée", "Dix étapes au premier lancement ; à rejouer depuis Aide ▸ Visite guidée"], ["Guided tour", "Ten steps at first launch; replay it from Help ▸ Guided tour"])]),
      ("Démarrer", "Start"))

# 2 ---------------------------------------------------------------------------------------------------------------------------------------------
d.add(title(("Couper", "Cutting"), ("Marquer des morceaux", "Marking pieces")) +
      fig((img("../img/timeline-fr.jpg"), img("../img/timeline-en.jpg")), ("La timeline : vignettes, forme d'onde, morceaux en orange.", "The timeline: thumbnails, waveform, orange pieces."), shot=True) +
      text(["Placez la tête de lecture, puis <kbd>I</kbd> pour l'entrée et <kbd>O</kbd> pour la sortie : le morceau existe. Glissez les poignées pour ajuster. <kbd>⌫</kbd> supprime le morceau, <kbd>⌘Z</kbd> annule.",
            "La tête de lecture suit la souris image par image. <kbd>←</kbd> <kbd>→</kbd> avancent d'une image, <kbd>↑</kbd> <kbd>↓</kbd> d'une image clé."],
           ["Place the playhead, then <kbd>I</kbd> for the in point and <kbd>O</kbd> for the out point: the piece exists. Drag the handles to adjust. <kbd>⌫</kbd> deletes the piece, <kbd>⌘Z</kbd> undoes.",
            "The playhead follows the mouse frame by frame. <kbd>←</kbd> <kbd>→</kbd> step one frame, <kbd>↑</kbd> <kbd>↓</kbd> one keyframe."], tags=True) +
      note(("<b>Auto : silences début / fin</b> pose d'un clic un morceau sans le silence du début et de la fin.", "<b>Auto: start/end silence</b> places, in one click, a piece without the opening and closing silence.")),
      ("Couper", "Cutting"))

d.add(title(("Exporter", "Exporting"), ("Copie directe ou recompression", "Direct copy or re-encode")) +
      text(["<b>Un par morceau</b> crée <code>nom_01</code>, <code>nom_02</code>… sans jamais rien écraser. <b>Fusionner</b> met les morceaux bout à bout dans un seul fichier.",
            "<b>Sans recompression</b> : instantané et sans perte, mais une vidéo ne démarre que sur une image clé (l'interface vous le dit). <b>Recompresser</b> coupe à l'image près."],
           ["<b>One per piece</b> creates <code>name_01</code>, <code>name_02</code>… and never overwrites anything. <b>Merge</b> puts the pieces end to end in a single file.",
            "<b>Direct copy</b>: instant and lossless, but a video only starts on a keyframe (the interface tells you). <b>Re-encode</b> cuts frame-exact."], tags=True) +
      table((["Sortie", "Formats"], ["Output", "Formats"]),
            [(["Vidéo", "Identique à l'original, MP4, MOV, MKV, WebM"], ["Video", "Same as source, MP4, MOV, MKV, WebM"]),
             (["Audio", "MP3, M4A, WAV, FLAC, AIFF, Opus"], ["Audio", "MP3, M4A, WAV, FLAC, AIFF, Opus"])]) +
      note(("<b>Une seule barre d'export</b> : « Exporter N morceaux » exporte tout de suite avec les réglages du fichier d'origine ; le bouton orange à côté ouvre la feuille d'options (combien de fichiers, quel format, quel son ; le reste est sous « Plus d'options »). Fusionner en M4A, même depuis une vidéo à chapitres, fonctionne.", "<b>One export bar</b>: “Export N pieces” exports at once with the source file's settings; the orange button next to it opens the options sheet (how many files, which format, which sound; the rest is under “More options”). Merging into M4A, even from a video with chapters, works.")) +
      h3(("Plusieurs fichiers d'un coup", "Several files at once")) +
      text("Dans le Finder, clic droit ▸ « Élaguer début et fin avec mSLICE… » : retirez X secondes au début et Y à la fin de chaque fichier, ou laissez mSLICE retirer les silences. Les originaux ne sont jamais modifiés.",
           "In the Finder, right-click ▸ “Trim start and end with mSLICE…”: remove X seconds at the start and Y at the end of each file, or let mSLICE remove the silences. Originals are never modified."),
      ("Exporter", "Exporting"))

d.add(title(("Nettoyer", "Cleaning"), ("Retirer les blancs", "Remove the gaps")) +
      pl("cut-trim")("<h4 style='margin-top:0'>Retirer les blancs</h4><p>Dans l'onglet Couper, l'interrupteur <b>Retirer les blancs</b> hachure sur la timeline ce qui serait coupé : les silences, avec environ 0,2 s de respiration gardée.</p><h4>Intensité</h4><p>Le curseur va de <b>Doux</b> à <b>Serré</b>. Les silences sont mesurés par rapport au bruit de fond de la vidéo : une salle bruyante ne cache plus les pauses.</p><h4>Appliquer</h4><p>« Appliquer aux morceaux » les resserre ; <kbd>⌘Z</kbd> annule.</p>",
                           "<h4 style='margin-top:0'>Remove the gaps</h4><p>In the Cut tab, the <b>Remove gaps</b> switch hatches on the timeline what would be cut: silences, keeping about 0.2 s of breath.</p><h4>Strength</h4><p>The slider goes from <b>Gentle</b> to <b>Tight</b>. Silences are measured against the video's background noise: a noisy room no longer hides the pauses.</p><h4>Apply</h4><p>“Apply to pieces” tightens them; <kbd>⌘Z</kbd> undoes.</p>"),
      ("Nettoyer", "Cleaning"))

d.add(title(("Nettoyer", "Cleaning"), ("Voix seules", "Voice only")) +
      cards([("Écouter", "Le bouton haut-parleur du lecteur bascule entre le son d'origine et une piste où la musique et les bruits sont retirés. La position et la lecture continuent.", "Listen", "The speaker button in the player switches between the original sound and a track with music and noise removed. Position and playback carry on."),
             ("Comment", "L'isolation de voix de macOS retire la musique et les bruits, puis DeepFilterNet3 (intégré, rien à télécharger) retire le souffle restant. La piste est calculée une fois par fichier, en arrière-plan, puis gardée.", "How", "macOS voice isolation removes music and noise, then DeepFilterNet3 (built in, nothing to download) removes the remaining hiss. The track is computed once per file, in the background, then kept."),
             ("Exporter", "À l'export, cochez <b>Voix seules</b> : le son nettoyé remplace l'original dans vos fichiers (morceaux, fusion, un fichier par personne, ou fichier entier). L'image est copiée ou recompressée comme d'habitude.", "Export", "On export, tick <b>Voice only</b>: the cleaned sound replaces the original in your files (pieces, merge, one file per person, or the whole file). The picture is copied or re-encoded as usual.")], cols=1) +
      note(("Image et son restent synchronisés quand on déplace la tête de lecture. La reconnaissance des voix travaille sur la piste nettoyée : la musique ne compte plus comme de la parole.", "Picture and sound stay in sync when you move the playhead. Voice recognition works on the cleaned track: music no longer counts as speech.")),
      ("Nettoyer", "Cleaning"))

# 3 ---------------------------------------------------------------------------------------------------------------------------------------------
d.opener("3", ("Trouver", "Find"),
         ("Repérer les plans, les scènes et les sons d'un fichier avec les outils de macOS (carte « Chercher par thème » de l'onglet Personnes), puis transformer les passages trouvés en morceaux.",
          "Spot a file's shots, scenes and sounds with macOS tools (“Search by theme” card of the People tab), then turn the passages found into pieces."),
         "../img/spot-listen.jpg", ("Trouver", "Find"), right=True)

cardsimg = lambda l: f'<div style="display:flex;gap:5mm;align-items:flex-start"><img src="../img/pcard-before-{l}.jpg" style="width:52mm;border-radius:9px"><img src="../img/pcard-running-{l}.jpg" style="width:52mm;border-radius:9px"></div>'
d.add(title(("Analyser", "Analyze"), ("Un bouton, quelques secondes", "One button, a few seconds")) +
      bi2(f"<figure>{cardsimg('fr')}<figcaption>Avant l'analyse, puis pendant.</figcaption></figure>", f"<figure>{cardsimg('en')}<figcaption>Before analysis, then while it runs.</figcaption></figure>") +
      text(["Ouvrez l'onglet <b>Personnes</b> et cliquez sur <b>Analyser</b> dans la carte « Trouver dans la vidéo » : environ une seconde par minute de vidéo. Vous pouvez continuer à travailler. Le résultat est gardé pour la prochaine ouverture.",
            "mSLICE repère les <b>plans</b>, une quarantaine de <b>scènes</b> (feu, foule, nuit, véhicules…) et de <b>sons</b> (parole, musique, rires…). Rien ne sort du Mac."],
           ["Open the <b>People</b> tab and click <b>Analyze</b> in the “Find in the video” card: about one second per minute of video. You can keep working. The result is kept for the next time.",
            "mSLICE spots the <b>shots</b>, about forty <b>scenes</b> (fire, crowd, night, vehicles…) and <b>sounds</b> (speech, music, laughter…). Nothing leaves your Mac."], tags=True) +
      note(("« Explosion » n'existe pas comme scène : essayez le son « Explosions » ou la scène « Feu et flammes ».", "“Explosion” does not exist as a scene: try the “Explosions” sound or the “Fire and flames” scene.")),
      ("Trouver", "Find"))

def side_img(name):
    def im(l): return f'<img src="../img/panel-{name}-{l}-light.jpg" style="width:50mm;border-radius:9px;box-shadow:0 1mm 3mm rgba(38,35,30,.25)">'
    def go(fr, en):
        return bi2(f'<div style="display:flex;gap:6mm;align-items:flex-start">{im("fr")}<div style="flex:1">{fr}</div></div>', f'<div style="display:flex;gap:6mm;align-items:flex-start">{im("en")}<div style="flex:1">{en}</div></div>')
    return go


d.add(title(("Critères", "Criteria"), ("Combiner ET, SAUF, plans entiers", "Combine AND, EXCEPT, whole shots")) +
      pl("find-choice")("<h4 style='margin-top:0'>Tous les rires</h4><p>Cliquez sur « Rires » (sons), puis « Ajouter ».</p><h4>La nuit, sans musique</h4><p>« Nuit », puis « + Critère » ▸ « Sauf quand… » ▸ Musique.</p><h4>Le feu ET la foule</h4><p>« Feu et flammes », puis « + Critère » ▸ « Et aussi… » ▸ Foule.</p><h4>Plans entiers</h4><p>Garde le plan complet autour de chaque passage.</p>",
                              "<h4 style='margin-top:0'>Every laugh</h4><p>Click “Laughter” (sounds), then “Add”.</p><h4>Night, no music</h4><p>“Night”, then “+ Criterion” ▸ “Except when…” ▸ Music.</p><h4>Fire AND crowd</h4><p>“Fire and flames”, then “+ Criterion” ▸ “And also…” ▸ Crowd.</p><h4>Whole shots</h4><p>Keeps the full shot around each passage.</p>") +
      note(("Les passages écartés restent dans la liste, grisés : cochez-les pour les garder quand même. « Ajouter » se défait d'un seul <kbd>⌘Z</kbd>.", "Dropped passages stay in the list, greyed: tick them to keep them anyway. “Add” undoes with a single <kbd>⌘Z</kbd>.")),
      ("Trouver", "Find"))

# 4 ---------------------------------------------------------------------------------------------------------------------------------------------
d.opener("4", ("Les personnes", "People"),
         ("Qui est dans la vidéo, qui parle, quand : mSLICE reconnaît les visages et les voix, les réunit en une liste de personnes, et garde les moments de chacune.",
          "Who is in the video, who speaks, and when: mSLICE recognises faces and voices, joins them into a list of people, and keeps each one's moments."),
         "../img/spot-faces.jpg", ("Personnes", "People"))

d.add(title(("Personnes", "People"), ("Visages et voix, en option", "Faces and voices, optional")) +
      pl("people-models")("<h4 style='margin-top:0'>1 · Visages</h4><p>Onglet Personnes ▸ « Télécharger » (≈ 60 Mo, AuraFace), seulement si vous le voulez. Puis « Reconnaître les personnes » : environ 1 s par minute de vidéo.</p><h4>2 · Voix</h4><p>Un second modèle (CAM++, ≈ 27 Mo) sépare les voix. Chaque voix est liée au visage seul à l'écran pendant qu'elle parle. Les paroles qui se chevauchent ne sont attribuées à personne plutôt qu'à la mauvaise personne.</p><h4>3 · Fichier audio</h4><p>Un fichier audio seul reçoit le même traitement, avec les voix uniquement.</p>",
                          "<h4 style='margin-top:0'>1 · Faces</h4><p>People tab ▸ “Download” (≈ 60 MB, AuraFace), only if you want it. Then “Recognise the people”: about 1 s per minute of video.</p><h4>2 · Voices</h4><p>A second model (CAM++, ≈ 27 MB) tells voices apart. Each voice is linked to the face alone on screen while it speaks. Overlapping speech is given to nobody rather than to the wrong person.</p><h4>3 · Audio file</h4><p>An audio-only file gets the same treatment, with voices only.</p>") +
      note(("<b>Limites</b> : visages seulement (ni créatures ni costumes). Les visages de profil, petits ou flous peuvent être mal regroupés : « Réunir » et « Séparer » existent pour cela.", "<b>Limits</b>: faces only (no creatures or costumes). Profile, small or blurry faces may be grouped wrongly: that is why “Join” and “Split” exist.")),
      ("Personnes", "People"))

d.add(title(("Personnes", "People"), ("Une liste, une ligne par personne", "One list, one row per person")) +
      pl("people-list")("<h4 style='margin-top:0'>La liste</h4><p>Visage, nom, temps à l'écran, repère de voix, case à cocher. Chaque personne a sa couleur, reprise sur la forme d'onde, la timeline et les dialogues.</p><h4>Clic droit</h4><p>Renommer, réunir, séparer, écouter un extrait de la voix, lier un visage et une voix, écarter.</p><h4>« À vérifier »</h4><p>Quand une même personne a été coupée en deux, mSLICE le propose dans un encadré : un clic sur « Oui » réunit. Rien n'est réuni sans votre accord.</p>",
                          "<h4 style='margin-top:0'>The list</h4><p>Face, name, time on screen, voice mark, checkbox. Each person has a colour, reused on the waveform, the timeline and the dialogues.</p><h4>Right-click</h4><p>Rename, join, split, listen to a voice sample, link a face and a voice, discard.</p><h4>“To check”</h4><p>When one person was split in two, mSLICE suggests it in a box: a click on “Yes” joins them. Nothing is joined without your OK.</p>") +
      note(("Un nom que vous tapez pour une personne reconnue la renomme partout : liste, timeline, dialogues.", "A name you type for a recognised person renames it everywhere: list, timeline, dialogues.")),
      ("Personnes", "People"))

d.add(title(("Personnes", "People"), ("Garder les moments d'une personne", "Keep a person's moments")) +
      pl("people-moments")("<h4 style='margin-top:0'>Cochez, choisissez</h4><p>« Garder les moments où ils… » : <b>sont visibles</b>, <b>parlent</b> ou <b>sont seuls</b> dans le champ. Plans entiers ou non, comme dans Trouver.</p><h4>Voir le résultat</h4><p>La piste sous la forme d'onde montre en direct les moments déjà resserrés ; les bords qui touchent un autre locuteur se calent dans la pause la plus proche.</p><h4>Ajouter ou exporter</h4><p>« Ajouter aux morceaux » pose les moments sur la timeline, dans la couleur de la personne. « Exporter » : un fichier par personne, ou tout fusionné, chaque fichier avec son champ de nom.</p><h4>Retirer les blancs</h4><p>L'interrupteur du bas resserre les prises sur la parole, pour « Ajouter » comme pour « Exporter ».</p>",
                           "<h4 style='margin-top:0'>Tick, choose</h4><p>“Keep the moments when they…”: <b>are visible</b>, <b>speak</b> or <b>are alone</b> in frame. Whole shots or not, as in Find.</p><h4>See the result</h4><p>The lane under the waveform shows the tightened moments live; edges that touch another speaker snap to the nearest pause.</p><h4>Add or export</h4><p>“Add to pieces” puts the moments on the timeline, in the person's colour. “Export”: one file per person, or everything merged, each file with its own name field.</p><h4>Remove gaps</h4><p>The switch at the bottom tightens takes on speech, for “Add” as for “Export”.</p>"),
      ("Personnes", "People"))

d.add(title(("Personnes", "People"), ("Une bibliothèque qui apprend", "A library that learns")) +
      text(["mSLICE retient ce que vous <b>nommez ou corrigez</b>, voix et visages, dans une <b>bibliothèque de références</b> gardée sur ce Mac. Dans les vidéos suivantes, il reconnaît seul les personnes connues et leur donne leur nom. Chaque correction l'enrichit.",
            "Un message l'explique au premier lancement. Dans <b>Réglages ▸ Bibliothèque de références</b> : couper la reconnaissance automatique, voir qui est appris (nombre de personnes et de références), ou <b>purger</b> la bibliothèque. Rien ne quitte le Mac."],
           ["mSLICE remembers what you <b>name or correct</b>, voices and faces, in a <b>reference library</b> kept on this Mac. In your next videos it recognises known people by itself and gives them their name. Every correction enriches it.",
            "A message explains it at first launch. In <b>Settings ▸ Reference library</b>: switch automatic recognition off, see who has been learned (number of people and references), or <b>clear</b> the library. Nothing leaves the Mac."], lead=True, tags=True) +
      steps([("Vous nommez « Alma » dans une vidéo.", "You name “Alma” in one video."),
             ("mSLICE garde la voix et le visage d'Alma (quelques empreintes, pas de média).", "mSLICE keeps Alma's voice and face (a few fingerprints, no media)."),
             ("Dans la vidéo suivante, Alma est reconnue et nommée automatiquement ; une erreur se corrige d'un clic droit.", "In the next video, Alma is recognised and named automatically; a mistake is fixed with a right-click.")]) +
      note(("Une voix ou un visage n'est repris que s'il ressemble nettement à <b>une seule</b> référence : dans le doute, il reste sans nom.", "A voice or face is taken only if it clearly resembles <b>one</b> reference: when in doubt, it stays unnamed.")),
      ("Personnes", "People"))

# 5 ---------------------------------------------------------------------------------------------------------------------------------------------
d.opener("5", ("Les dialogues", "Dialogues"),
         ("Transformer les répliques d'un film ou d'un épisode en une liste où l'on cherche, on écoute et on corrige, puis les envoyer, les exporter ou les couper.",
          "Turn the lines of a film or an episode into a list you search, listen to and correct, then send them, export them or cut them."),
         "../img/spot-listen.jpg", ("Dialogues", "Dialogues"), right=True)

d.add(title(("Dialogues", "Dialogues"), ("Extraire les répliques", "Extract the lines")) +
      pl("dialogues-extract")("<h4 style='margin-top:0'>D'où vient le texte</h4><p>Des <b>sous-titres</b> intégrés au fichier (SRT, ASS, WebVTT, texte MP4), d'un <b>fichier de sous-titres</b> de même nom à côté, sinon de la <b>transcription</b> de macOS 26, sur l'appareil.</p><h4>Langue</h4><p>mSLICE la devine sur un court extrait au lieu de se fier à la balise du fichier.</p><h4>Calage</h4><p>Le début et la fin de chaque réplique sont recalés sur la parole réelle ; pendant la lecture, la réplique sélectionnée suit ce qu'on entend.</p><h4>Liste</h4><p>Heure, durée, texte. Un clic amène la tête de lecture, <kbd>Espace</kbd> écoute.</p>",
                            "<h4 style='margin-top:0'>Where the text comes from</h4><p>From <b>subtitles</b> inside the file (SRT, ASS, WebVTT, MP4 text), a <b>subtitle file</b> with the same name next to it, otherwise macOS 26 <b>transcription</b>, on the device.</p><h4>Language</h4><p>mSLICE guesses it from a short sample instead of trusting the file's tag.</p><h4>Alignment</h4><p>Each line's start and end are aligned to the real speech; during playback the selected line follows what you hear.</p><h4>List</h4><p>Time, length, text. A click moves the playhead, <kbd>Space</kbd> listens.</p>") +
      note(("Les ressources de langue d'Apple se téléchargent seulement après votre accord, dans l'appli. Avant macOS 26, l'option est grisée avec une explication.", "Apple's language resources download only after your OK, in the app. Before macOS 26, the option is greyed out with an explanation.")),
      ("Dialogues", "Dialogues"))

d.add(title(("Dialogues", "Dialogues"), ("Qui parle ?", "Who speaks?")) +
      pl("dialogues-who")("<h4 style='margin-top:0'>Par la parole de la réplique</h4><p>Chaque réplique est rattachée à une <b>voix d'après sa propre parole</b>, puis au visage. Les noms des sous-titres (« STEVE : ») passent en premier. Les répliques courtes et les échanges rapides sont bien mieux attribués.</p><h4>Couleurs et filtres</h4><p>Une couleur par personnage : sur la réplique, sur les pastilles de filtre (avec vignette et nombre de répliques) et sur la piste « Dialogues » sous la timeline.</p><h4>« Qui ? »</h4><p>Quand on ne peut pas trancher, la réplique reste sans personnage : à vous de choisir.</p>",
                         "<h4 style='margin-top:0'>By the line's own speech</h4><p>Each line is matched to a <b>voice from its own speech</b>, then to a face. Names in the subtitles (“STEVE:”) come first. Short lines and quick exchanges are attributed far better.</p><h4>Colours and filters</h4><p>One colour per character: on the line, on the filter pills (with thumbnail and line count) and on the “Dialogues” lane under the timeline.</p><h4>“Who?”</h4><p>When it cannot decide, the line stays without a character: your call.</p>") +
      note(("<b>L'appli apprend de vos corrections</b> : attribuer une réplique à un personnage qui a une voix ajoute cette parole au profil de la voix, et les autres répliques sont réattribuées en arrière-plan. Une correction par personnage suffit souvent.", "<b>The app learns from your corrections</b>: assigning a line to a character who has a voice adds that speech to the voice's profile, and the other lines are re-attributed in the background. One correction per character is often enough.")),
      ("Dialogues", "Dialogues"))

d.add(title(("Dialogues", "Dialogues"), ("Corriger une réplique", "Fix a line")) +
      fig((f'<img src="../img/ui-dialogues-fr-dark.jpg" alt="">', f'<img src="../img/ui-dialogues-en-dark.jpg" alt="">'), ("L'onglet Dialogues : répliques colorées par personnage, piste verte sous la timeline.", "The Dialogues tab: lines coloured by character, lane under the timeline."), shot=True, width="70%") +
      text(["<b>Double-clic</b> sur une réplique : texte, personnage (menu, ou nom tapé), écarter. <b>« Couper en deux ici »</b> : cliquez dans le texte à l'endroit de la coupe, puis sur le bouton (sur sa propre ligne) : la réplique devient deux, chacune avec son temps.",
            "<b>« Attribuer de nouveau »</b> refait l'attribution automatique sans toucher à vos choix. Un nom tapé pour un personnage reconnu le renomme partout. Les corrections sont gardées avec le fichier."],
           ["<b>Double-click</b> a line: text, character (menu, or a typed name), discard. <b>“Split in two here”</b>: click in the text where to cut, then the button (on its own line): the line becomes two, each with its own time.",
            "<b>“Attribute again”</b> redoes the automatic attribution without touching your choices. A name typed for a recognised character renames it everywhere. Corrections are kept with the file."], tags=True),
      ("Dialogues", "Dialogues"))

d.add(title(("Dialogues", "Dialogues"), ("Que faire des répliques", "What to do with the lines")) +
      cards([("Ajouter aux morceaux", "Les répliques choisies (filtre de personnage et recherche respectés) deviennent des morceaux avec une petite marge. <kbd>⌘Z</kbd> annule.", "Add to pieces", "The chosen lines (character filter and search respected) become pieces with a small margin. <kbd>⌘Z</kbd> undoes."),
             ("Exporter WAV + SRT", "Un dossier « nom – dialogues » à côté de la vidéo : un WAV par réplique (numéro et personnage ; voix seule en option) et un SRT « [Nom] texte ». Rien n'est écrasé.", "Export WAV + SRT", "A “name – dialogues” folder next to the video: one WAV per line (number and character; voice only optional) and an SRT “[Name] text”. Nothing is overwritten."),
             ("Envoyer à mCASTING", "Source (série, film, autre), titre, épisode, langue, nom de chaque personnage : chaque réplique part avec son texte, son extrait audio et ses étiquettes (ton, émotion).", "Send to mCASTING", "Source (series, film, other), title, episode, language, each character's name: every line goes with its text, its audio clip and its tags (tone, emotion).")], cols=1) +
      note(("Les répliques de films et de séries sont protégées par le droit d'auteur : réservez-les à des essais privés.", "Lines from films and series are protected by copyright: keep them for private tests.")),
      ("Dialogues", "Dialogues"))

# 6 ---------------------------------------------------------------------------------------------------------------------------------------------
d.add(title(("Agent", "Agent"), ("Piloter mSLICE avec un agent", "Drive mSLICE with an agent")) +
      text(["L'agent est <b>désactivé par défaut</b> : Réglages ▸ Agent ▸ « Autoriser un agent ». Il crée seulement de nouveaux fichiers : il ne supprime et n'écrase rien.",
            "<b>Panneau de discussion</b> (onglet Agent) : Claude Code, API Anthropic, ou serveur compatible OpenAI (Ollama, LM Studio…)."],
           ["The agent is <b>off by default</b>: Settings ▸ Agent ▸ “Allow an agent”. It only creates new files: it deletes and overwrites nothing.",
            "<b>Chat panel</b> (Agent tab): Claude Code, Anthropic API, or an OpenAI-compatible server (Ollama, LM Studio…)."], tags=True) +
      h3(("Raccorder un autre agent (MCP)", "Connect another agent (MCP)")) +
      text("Réglages ▸ Agent ▸ « Raccorder d'autres agents » : trois boutons copient la configuration. Pour Claude Code :", "Settings ▸ Agent ▸ “Connect other agents”: three buttons copy the setup. For Claude Code:") +
      bi2("<pre>claude mcp add --scope user mslice -- \"/Applications/mSLICE.app/Contents/MacOS/mslice-mcp\"</pre>", "<pre>claude mcp add --scope user mslice -- \"/Applications/mSLICE.app/Contents/MacOS/mslice-mcp\"</pre>") +
      bi2("<pre>{ \"mcpServers\": { \"mslice\": { \"command\": \".../mslice-mcp\" } } }</pre><p style='margin:0;font-size:10pt'>Claude Desktop, Cursor, Gemini CLI</p>", "<pre>[mcp_servers.mslice]\ncommand = \".../mslice-mcp\"</pre><p style='margin:0;font-size:10pt'>Codex</p>"),
      ("Agent", "Agent"))

tools = [("get_state · probe_media", "État de l'appli ; infos sur un fichier", "App state; file information"),
         ("find_silences · get_frame", "Silences ; image à un instant", "Silences; picture at a time"),
         ("analyze_media", "Plans, scènes, sons (et visages avec <code>characters=true</code>, voix avec <code>voices=true</code>)", "Shots, scenes, sounds (and faces with <code>characters=true</code>, voices with <code>voices=true</code>)"),
         ("find_scenes", "Passages : <code>scene:</code> <code>sound:</code> <code>person:</code> <code>voice:</code> <code>speaks:</code> <code>alone:</code>…", "Passages: <code>scene:</code> <code>sound:</code> <code>person:</code> <code>voice:</code> <code>speaks:</code> <code>alone:</code>…"),
         ("list_subjects · name_subject", "Liste et nomme les personnes (visages, voix, liens)", "Lists and names people (faces, voices, links)"),
         ("list_dialogue · send_dialogue", "Lit les répliques extraites ; les envoie à mCASTING", "Reads the extracted lines; sends them to mCASTING"),
         ("get / set / add / remove / clear_segments", "Lire et modifier les morceaux", "Read and edit the pieces"),
         ("trim_edges · trim_silences · split_on_silence", "Élaguer, retirer ou découper aux silences", "Trim, remove or split at silences"),
         ("preview_export · export · batch_trim", "Simuler, exporter, traiter plusieurs fichiers", "Dry-run, export, process several files"),
         ("open_in_app · seek", "Ouvrir un fichier ; placer la tête de lecture", "Open a file; move the playhead")]
d.add(title(("Agent", "Agent"), ("Les 23 outils, en bref", "The 23 tools, in brief")) +
      table((["Outil", "À quoi il sert"], ["Tool", "What it is for"]), [([f"<code>{n}</code>", fr], [f"<code>{n}</code>", en]) for n, fr, en in tools]) +
      note(("Exemple : « garde toutes les apparitions d'Alma, sauf quand il y a de la musique, et fusionne ».", "Example: “keep every appearance of Alma, except when there is music, and merge”.")),
      ("Agent", "Agent"))

# 6 ---------------------------------------------------------------------------------------------------------------------------------------------
d.add(title(("Réglages et données", "Settings and data"), ("Où tout se trouve", "Where everything lives")) +
      table((["Réglage", "Effet"], ["Setting", "Effect"]),
            [(["Langue", "Automatique (langue du Mac) ou français, anglais, espagnol, italien"], ["Language", "Automatic (the Mac's language) or French, English, Spanish, Italian"]),
             (["Apparence", "Clair, sombre ou automatique"], ["Appearance", "Light, dark or automatic"]),
             (["Export", "Numérotation, nom du fichier fusionné, révéler dans le Finder, original à la corbeille"], ["Export", "Numbering, merged file name, reveal in Finder, original to the Trash"]),
             (["Bibliothèque de références", "Reconnaissance automatique des personnes connues ; voir ce qui est appris ; Purger la bibliothèque"], ["Reference library", "Automatic recognition of known people; see what has been learned; Clear the library"]),
             (["Mises à jour", "Installer automatiquement ; Rechercher maintenant"], ["Updates", "Install automatically; Check now"])]) +
      h3(("Ce que mSLICE écrit sur le disque", "What mSLICE writes to disk")) +
      table((["Dossier", "Contenu"], ["Folder", "Content"]),
            [(["<code>Application Support/mSLICE/…</code>", "morceaux (<code>sessions</code>), analyses et dialogues (<code>index</code>), voix nettoyées (<code>clean</code>), modèles (<code>models</code>), bibliothèque de références, journal de l'agent"], ["<code>Application Support/mSLICE/…</code>", "pieces (<code>sessions</code>), analyses and dialogues (<code>index</code>), cleaned voices (<code>clean</code>), models (<code>models</code>), reference library, agent log"])]) +
      note(("<b>Fichiers ouverts</b> : au lancement, la liste des fichiers ouverts et le fichier courant reviennent comme vous les avez laissés. Les fichiers précédents (ceux qui existent encore) se rouvrent d'un clic depuis l'historique ; <b>Purger</b> l'efface. Supprimer ces dossiers ne touche jamais à vos médias.", "<b>Open files</b>: at launch, the list of open files and the current file come back as you left them. Previous files (those that still exist) reopen with a click from the history; <b>Clear</b> wipes it. Deleting these folders never touches your media.")),
      ("Réglages", "Settings"))

# 7 ---------------------------------------------------------------------------------------------------------------------------------------------
d.add(title(("Dépannage", "Troubleshooting"), ("Questions fréquentes", "Frequently asked questions")) +
      table((["Question", "Réponse"], ["Question", "Answer"]),
            [(["Mon morceau démarre trop tôt.", "En copie directe, la vidéo démarre sur l'image clé précédente. Choisissez « Recompresser » pour couper à l'image près."], ["My piece starts too early.", "With direct copy the video starts on the previous keyframe. Choose “Re-encode” to cut frame-exact."]),
             (["« L'analyse a échoué ».", "macOS n'a pas pu lire le fichier. Réessayez ou essayez un autre fichier."], ["“The analysis failed”.", "macOS could not read the file. Try again or try another file."]),
             (["Le feu ou la foule n'apparaissent pas.", "La carte Scènes dit ce qui n'a pas été repéré. Combinez les familles avec ET."], ["Fire or crowd do not show up.", "The Scenes card says what was not spotted. Combine families with AND."]),
             (["Deux personnes sont réunies.", "Clic droit sur la personne ▸ « Séparer en deux »."], ["Two people are merged.", "Right-click the person ▸ “Split in two”."]),
             (["La reconnaissance échoue.", "Supprimez le modèle depuis l'onglet Personnes, puis téléchargez-le de nouveau."], ["Recognition fails.", "Remove the model from the People tab, then download it again."]),
             (["Une réplique n'a pas de personnage (« Qui ? »).", "Choisissez-le dans le menu Personnage : l'appli apprend et réattribue les autres répliques."], ["A line has no character (“Who?”).", "Pick it in the Character menu: the app learns and re-attributes the other lines."]),
             (["Un mauvais nom revient tout seul.", "Corrigez-le d'un clic droit, ou videz la bibliothèque : Réglages ▸ Bibliothèque de références ▸ Purger."], ["A wrong name keeps coming back.", "Fix it with a right-click, or clear the library: Settings ▸ Reference library ▸ Clear."]),
             (["L'option de transcription est grisée.", "Elle demande macOS 26. Utilisez des sous-titres intégrés ou un fichier de sous-titres à côté de la vidéo."], ["The transcription option is greyed out.", "It needs macOS 26. Use embedded subtitles or a subtitle file next to the video."]),
             (["Le clic droit du Finder manque.", "Réglages Système ▸ Extensions ▸ Finder : cochez mSLICE."], ["The Finder right-click is missing.", "System Settings ▸ Extensions ▸ Finder: tick mSLICE."]),
             (["Un agent ne peut pas piloter mSLICE.", "Vérifiez « Autoriser un agent » et lisez le journal (Réglages ▸ Agent)."], ["An agent cannot drive mSLICE.", "Check “Allow an agent” and read the log (Settings ▸ Agent)."])]),
      ("Dépannage", "Troubleshooting"))

# 8 ---------------------------------------------------------------------------------------------------------------------------------------------
d.add(title(("Licences et soutien", "Licences and support"), ("Libre, et fait pour durer", "Free, and built to last")) +
      text(["mSLICE est publié sous <b>licence MIT</b> et fait partie du <b>DESKTOP MAC TOOLKIT</b>. Le code est sur <b>github.com/starbudweiser/mSLICE</b>.",
            "L'appli embarque <b>FFmpeg</b> (LGPL), <b>LAME</b>, <b>mpg123</b>, <b>Opus</b> et <b>libvpx</b>. DeepFilterNet3 (MIT) est intégré. Les modèles optionnels sont <b>AuraFace</b> de fal.ai (visages) et <b>CAM++</b> de 3D-Speaker (voix), tous deux Apache 2.0. Le détail est dans <code>THIRD_PARTY_LICENSES.md</code>."],
           ["mSLICE is published under the <b>MIT licence</b> and is part of the <b>DESKTOP MAC TOOLKIT</b>. The code is at <b>github.com/starbudweiser/mSLICE</b>.",
            "The app bundles <b>FFmpeg</b> (LGPL), <b>LAME</b>, <b>mpg123</b>, <b>Opus</b> and <b>libvpx</b>. DeepFilterNet3 (MIT) is built in. The optional models are fal.ai's <b>AuraFace</b> (faces) and 3D-Speaker's <b>CAM++</b> (voices), both Apache 2.0. Details are in <code>THIRD_PARTY_LICENSES.md</code>."], lead=True, tags=True) +
      note(("<b>♥ Soutenir le projet</b> : facultatif, aucune fonction bloquée. Lien en bas de la fenêtre « À propos » : github.com/sponsors/starbudweiser.", "<b>♥ Support the project</b>: optional, no feature locked. Link at the bottom of the “About” window: github.com/sponsors/starbudweiser.")) +
      stats([("23", ("outils d'agent", "agent tools")), ("4", ("langues", "languages")), ("0", ("octet envoyé hors du Mac par l'analyse", "bytes sent off the Mac by analysis")), ("1.23", ("version décrite ici", "version described here"))]),
      ("Licences", "Licences"))

if __name__ == "__main__":
    out = d.to_pdf(os.path.join(HERE, "..", "pdf"))
    print(out, d.marks)

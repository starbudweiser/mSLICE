"""mSLICE — document « Conception » (FR | EN), en langage simple : idées de départ, architecture, analyse, personnages, sécurité, agent, mesures, choix."""
import diagrams as D
from socle_pdf import *

d = Doc("conception", ("Conception", "Design"), "cover-conception.jpg")
d.cover(("Comment mSLICE est pensé, expliqué simplement : les idées de départ, la construction, l'analyse des scènes, des sons, des visages et des voix, les dialogues, le nettoyage de la voix, la bibliothèque de références, la sécurité, les mesures.",
         "How mSLICE is designed, explained simply: the starting ideas, how it is built, scene, sound, face and voice analysis, dialogues, voice cleaning, the reference library, security, measurements."))
d.toc()

# 1 ---------------------------------------------------------------------------------------------------------------------------------------------
d.opener("1", ("Une appli, un usage", "One app, one job"),
         ("mSLICE sert à couper : retirer un début inutile, une fin gardée « par sécurité », ou sortir quelques passages d'un long enregistrement.",
          "mSLICE is for cutting: drop a useless opening, an ending kept “just in case”, or pull a few passages out of a long recording."),
         "spot-slice.jpg", ("Les idées de départ", "The starting ideas"))

d.add(title(("Les idées de départ", "Starting ideas"), ("Trois promesses", "Three promises")) +
      cards([("Aller vite", "mSLICE copie la vidéo telle quelle au lieu de la recalculer. Un gros fichier est coupé en moins d'une seconde, sans perte de qualité.", "Be fast", "mSLICE copies the video as it is instead of recalculating it. A big file is cut in under a second, with no loss of quality."),
             ("Rester fidèle", "Vos fichiers d'origine ne sont jamais modifiés. Chaque export crée de nouveaux fichiers, sans rien écraser.", "Stay faithful", "Your original files are never modified. Every export creates new files and overwrites nothing."),
             ("Garder la main", "La détection de scènes, de sons et de personnages ne fait que proposer des morceaux. C'est vous qui décidez lesquels garder.", "Stay in control", "Detecting scenes, sounds and characters only suggests pieces. You decide which ones to keep.")], cols=1) +
      stats([("&lt; 1<small> s</small>", ("pour couper un gros fichier", "to cut a big file")), ("25<small> s</small>", ("pour analyser 28 min de vidéo", "to analyse 28 min of video")),
             ("22<small> s</small>", ("pour reconnaître les personnages de 28 min", "to recognise the characters in 28 min")), ("0<small> %</small>", ("de processeur quand l'appli ne fait rien", "CPU when the app is idle"))]),
      ("Les idées de départ", "Starting ideas"))

# 2 ---------------------------------------------------------------------------------------------------------------------------------------------
d.chapter("2", ("Comment c'est construit", "How it is built"))
d.add(title(("Comment c'est construit", "How it is built"), ("Des briques simples", "Simple building blocks")) +
      full_fig(D.architecture(), ("Figure 1 : Les parties de mSLICE.", "Figure 1: mSLICE's parts."), "74%") +
      enclair(("l'interface pilote des briques simples (lecteur, export, recherche). Le gros calcul de l'analyse tourne dans un petit programme à part, qui rend toute sa mémoire en se terminant.",
               "the interface drives simple blocks (player, export, search). The heavy analysis runs in a small separate program that gives back all its memory when it ends.")) +
      text("Le même moteur sert l'appli et les agents (serveur MCP) : ils font exactement la même chose, avec les mêmes garde-fous.", "The same engine serves the app and the agents (MCP server): they do exactly the same thing, with the same guardrails."),
      ("Construction", "Construction"))

# 3 ---------------------------------------------------------------------------------------------------------------------------------------------
d.opener("3", ("Trouver : voir et entendre", "Find: seeing and hearing"),
         ("Un bouton « Analyser » repère les plans, les scènes et les sons d'un fichier avec les outils déjà présents dans macOS. Rien n'est téléchargé, rien ne sort du Mac.",
          "One “Analyze” button spots a file's shots, scenes and sounds with the tools already built into macOS. Nothing is downloaded, nothing leaves your Mac."),
         "spot-listen.jpg", ("Trouver", "Find"), right=True)

d.add(title(("L'analyse", "Analysis"), ("L'analyse, en bref", "Analysis in brief")) +
      full_fig(D.analysis(), ("Figure 2 : Une seule lecture du fichier nourrit les trois détecteurs.", "Figure 2: One read of the file feeds the three detectors."), "86%") +
      text(["mSLICE lit le fichier <b>une seule fois</b>. Il note où le montage change de plan, ce qu'on voit (feu, foule, nuit…) et ce qu'on entend (musique, rires, paroles…).",
            "Le résultat est une petite fiche, d'environ 6 Ko par minute, gardée pour la prochaine ouverture."],
           ["mSLICE reads the file <b>only once</b>. It notes where the edit changes shot, what you see (fire, crowd, night…) and what you hear (music, laughter, speech…).",
            "The result is a small record, about 6 KB per minute, kept for the next time."], tags=True) +
      note(("Seules les coupures franches sont détectées, pas les fondus enchaînés.", "Only hard cuts are detected, not dissolves.")),
      ("Analyse", "Analysis"))

d.add(title(("Les critères", "Criteria"), ("Combiner les critères", "Combining criteria")) +
      full_fig(D.query(), ("Figure 3 : « Le personnage ET le feu, SAUF quand il y a de la musique, en plans entiers ».", "Figure 3: “The character AND the fire, EXCEPT when there is music, whole shots”."), "86%") +
      bullets([("<b>ET</b> : les deux à la fois (ici le personnage et le feu).", "<b>AND</b>: both at once (here the character and the fire)."),
               ("<b>SAUF</b> : on écarte les passages où l'on entend de la musique.", "<b>EXCEPT</b>: passages with music are dropped."),
               ("<b>Plans entiers</b> : on garde le plan complet, de son premier à son dernier instant.", "<b>Whole shots</b>: the full shot is kept, from its first to its last moment."),
               ("Les passages très proches sont réunis ; « Ajouter » se défait d'un seul ⌘Z.", "Passages very close together are joined; “Add” undoes with a single ⌘Z.")]),
      ("Critères", "Criteria"))

# 4 ---------------------------------------------------------------------------------------------------------------------------------------------
d.opener("4", ("Les personnes : visages et voix", "People: faces and voices"),
         ("macOS ne sait reconnaître ni les visages ni les voix. mSLICE propose donc, en option, deux petits modèles externes : téléchargés seulement si vous les acceptez, vérifiés, supprimables à tout moment.",
          "macOS can recognise neither faces nor voices. So mSLICE offers, as an option, two small external models: downloaded only if you agree, verified, removable at any time."),
         "spot-faces.jpg", ("Personnes", "People"))

d.add(title(("Le modèle", "The model"), ("Quel modèle choisir ?", "Which model?")) +
      full_fig(D.models(), ("Figure 4 : Quatre modèles essayés sur 745 visages d'une vraie vidéo.", "Figure 4: Four models tried on 745 faces from a real video."), "80%") +
      table((["Modèle", "Ce que ça donne", "Décision"], ["Model", "What you get", "Decision"]),
            [(["Empreinte d'Apple", "confond les personnes entre elles", "écartée"], ["Apple's built-in", "mixes people up", "dropped"]),
             (["DINOv2-S", "regarde le décor, pas la personne", "écarté"], ["DINOv2-S", "looks at the set, not the person", "dropped"]),
             (["SFace", "très bon, mais ses données d'entraînement sont inconnues", "repli possible"], ["SFace", "very good, but its training data is unknown", "possible fallback"]),
             (["<b>AuraFace</b>", "très bon, licence Apache 2.0 pensée pour un usage commercial", "<b>retenu</b>"], ["<b>AuraFace</b>", "very good, Apache 2.0 licence made for commercial use", "<b>chosen</b>"])]),
      ("Personnes", "People"))

d.add(title(("La chaîne", "The pipeline"), ("De l'image au personnage", "From frame to character")) +
      full_fig(D.faces(), ("Figure 5 : Reconnaître les personnages, étape par étape.", "Figure 5: Recognising characters, step by step."), "74%") +
      steps([("Une image par seconde : on repère les visages.", "One frame per second: faces are spotted."),
             ("Chaque visage est redressé puis transformé en 512 nombres : son « empreinte ».", "Each face is straightened, then turned into 512 numbers: its “fingerprint”."),
             ("Les visages qui se suivent dans un même plan sont réunis ; les empreintes qui se ressemblent forment un personnage.", "Faces that follow each other in one shot are joined; similar fingerprints form a character."),
             ("<b>Règle d'or</b> : deux visages d'une même image ne sont jamais le même personnage.", "<b>Golden rule</b>: two faces from the same frame are never the same character.")]) +
      stats([("1&nbsp;845", ("visages trouvés en 28 min", "faces found in 28 min")), ("50", ("personnages", "characters")), ("22<small> s</small>", ("pour toute la vidéo", "for the whole video")), ("278<small> Mo</small>", ("de mémoire au plus fort", "memory at the peak"))]),
      ("Personnes", "People"))

d.add(title(("Personnes", "People"), ("Les voix", "Voices")) +
      table((["Modèle", "Ce que ça donne", "Décision"], ["Model", "What you get", "Decision"]),
            [(["WeSpeaker", "bon, mais plus lourd pour un résultat voisin", "écarté"], ["WeSpeaker", "good, but heavier for a similar result", "dropped"]),
             (["TitaNet", "bon, licence moins simple", "écarté"], ["TitaNet", "good, trickier licence", "dropped"]),
             (["<b>CAM++</b>", "léger (≈ 27 Mo), licence Apache 2.0", "<b>retenu</b>"], ["<b>CAM++</b>", "light (≈ 27 MB), Apache 2.0 licence", "<b>chosen</b>"])]) +
      steps([("La piste son est lue en 16 kHz, seulement là où l'analyse a entendu de la parole.", "The sound track is read at 16 kHz, only where the analysis heard speech."),
             ("Des fenêtres de 1,5 s, tous les 0,25 s, deviennent chacune une « empreinte de voix ».", "1.5 s windows, every 0.25 s, each become a “voice fingerprint”."),
             ("Les empreintes proches forment une voix ; le seuil s'adapte à la distance entre les voix du fichier.", "Close fingerprints form a voice; the threshold adapts to how far apart the voices in the file are."),
             ("Une fenêtre qui n'appartient nettement à aucune voix (deux personnes à la fois) n'est donnée à personne.", "A window that clearly belongs to no voice (two people at once) is given to nobody."),
             ("Chaque voix est liée au visage seul à l'écran pendant qu'elle parle.", "Each voice is linked to the face alone on screen while it speaks.")]) +
      note(("Les moments d'une personne sont précis : un trou n'est comblé que si personne d'autre n'y parle, et les bords se calent dans la pause la plus proche.", "A person's moments are precise: a gap is filled only if nobody else speaks in it, and edges snap to the nearest pause.")),
      ("Personnes", "People"))

d.add(title(("Personnes", "People"), ("Une seule liste", "One single list")) +
      text(["Visages et voix ne sont plus deux listes : <b>une ligne par personne</b>. Le visage et la voix liés partagent un nom, une couleur et un temps. Rien ne force le lien : on peut le corriger, réunir deux groupes, écarter ce qui n'est pas une personne.",
            "Quand une même personne a été coupée en deux, mSLICE le suggère dans un encadré « À vérifier » ; <b>rien n'est réuni sans votre accord</b>. La même couleur sert partout : forme d'onde, timeline, dialogues."],
           ["Faces and voices are no longer two lists: <b>one row per person</b>. The linked face and voice share a name, a colour and a time. Nothing forces the link: you can fix it, join two groups, discard what is not a person.",
            "When one person has been split in two, mSLICE suggests it in a “To check” box; <b>nothing is joined without your OK</b>. The same colour is used everywhere: waveform, timeline, dialogues."], lead=True, tags=True) +
      cards([("Garder les moments", "« À l'écran », « parle » ou « seul dans le champ », en plans entiers ou non. Le résultat devient des morceaux ordinaires.", "Keep the moments", "“On screen”, “speaks” or “alone in frame”, whole shots or not. The result becomes ordinary pieces."),
             ("Exporter", "Un fichier par personne, ou tout fusionné, avec un nom par fichier ; blancs retirés et voix seules en option.", "Export", "One file per person, or everything merged, one name per file; gaps removed and voice only optional.")], cols=1),
      ("Personnes", "People"))

# 5 --------------------------------------------------------------------------------------------------------------------------------------------
d.opener("5", ("Les dialogues", "Dialogues"),
         ("Les répliques d'un film ou d'un épisode, avec leur texte, leur personnage et leur extrait audio : une liste où l'on cherche, on corrige, puis on exporte ou on envoie à mCASTING.",
          "The lines of a film or an episode, with their text, character and audio clip: a list you search, fix, then export or send to mCASTING."),
         "spot-dialogues.jpg", ("Dialogues", "Dialogues"), right=True)

d.add(title(("Dialogues", "Dialogues"), ("Du texte à la réplique", "From text to line")) +
      table((["Brique", "Ce qu'elle fait", "Mesuré"], ["Block", "What it does", "Measured"]),
            [(["Sous-titres", "SRT, ASS, WebVTT, pistes intégrées ; noms « STEVE : » repérés, didascalies écartées", "instantané"], ["Subtitles", "SRT, ASS, WebVTT, embedded tracks; “STEVE:” names spotted, stage directions dropped", "instant"]),
             (["Transcription macOS 26", "sur l'appareil, mots horodatés, découpés en répliques par la ponctuation, les pauses et une durée maximale", "0,66 s pour 1 min"], ["macOS 26 transcription", "on the device, timestamped words, cut into lines by punctuation, pauses and a maximum length", "0.66 s per minute"]),
             (["Calage sur la parole", "le début et la fin de chaque réplique sont recalés sur la parole réelle", "à l'ouverture"], ["Speech alignment", "each line's start and end are aligned to the real speech", "on opening"]),
             (["Voix seule", "isolation de voix de macOS, rendu hors ligne, pour l'export et mCASTING", "1,3 s pour 1 min"], ["Voice only", "macOS voice isolation, offline render, for export and mCASTING", "1.3 s per minute"])]) +
      note(("Mêmes erreurs de noms propres que Whisper large (« Anderson » pour « Henderson ») : c'est pour cela que le texte se corrige à la main.", "Same proper-name errors as Whisper large (“Anderson” for “Henderson”): that is why the text can be fixed by hand.")),
      ("Dialogues", "Dialogues"))

d.add(title(("Dialogues", "Dialogues"), ("Qui parle, et l'appli qui apprend", "Who speaks, and the app that learns")) +
      steps([("Le nom écrit dans les sous-titres passe toujours en premier.", "The name written in the subtitles always comes first."),
             ("Sinon, la parole <b>de la réplique elle-même</b> (et non des fenêtres fixes qui débordent sur le voisin) est comparée aux profils de chaque voix.", "Otherwise, the speech <b>of the line itself</b> (not fixed windows spilling onto the neighbour) is compared with each voice's profile."),
             ("Si aucune voix n'est sûre, le seul visage à l'écran peut trancher ; sinon la réplique reste « Qui ? ».", "If no voice is sure, the only face on screen can decide; otherwise the line stays “Who?”."),
             ("<b>Une correction</b> à la main ajoute la parole de cette réplique au profil de la voix ; les autres répliques sont réattribuées en arrière-plan.", "<b>One manual fix</b> adds that line's speech to the voice's profile; the other lines are re-attributed in the background.")]) +
      note(("Un choix fait à la main n'est jamais modifié par l'attribution automatique. Le nom d'un personnage se corrige à sa place (pastille de filtre ou carte de la réplique), et deux répliques qui se suivent se fusionnent en une seule.", "A choice made by hand is never changed by automatic attribution. A character's name is fixed in place (filter pill or the line's card), and two lines that follow each other can be merged into one.")) +
      stats([("16", ("répliques extraites de la vidéo d'essai en moins d'une seconde", "lines extracted from the test video in under a second")), ("0", ("modèle à télécharger pour le texte", "model to download for the text"))]),
      ("Dialogues", "Dialogues"))

# 6 --------------------------------------------------------------------------------------------------------------------------------------------
d.opener("6", ("Nettoyer : voix seules et blancs", "Cleaning: voice only and gaps"),
         ("Retirer la musique et les bruits pour ne garder que les voix, et resserrer les prises sur la parole.",
          "Remove music and noise to keep only the voices, and tighten takes on the speech."),
         "spot-clean.jpg", ("Nettoyer", "Cleaning"))

d.add(title(("Nettoyer", "Cleaning"), ("Voix seules", "Voice only")) +
      steps([("DeepFilterNet3, un petit réseau de 9 Mo intégré à l'appli, retire la musique et le souffle (≈ 70 fois le temps réel). C'est la qualité « Naturelle », choisie par défaut : la voix reste fidèle.", "DeepFilterNet3, a small 9 MB network built into the app, removes music and hiss (≈ 70× real time). This is the “Natural” quality, the default: the voice stays faithful."),
             ("La qualité « Renforcée » passe d'abord par l'isolation de voix de macOS (≈ 85 fois le temps réel), puis par DeepFilterNet3. Elle retire plus de musique forte, mais la voix peut sonner un peu robotique.", "The “Strong” quality first runs macOS voice isolation (≈ 85× real time), then DeepFilterNet3. It removes more loud music, but the voice can sound a little robotic."),
             ("La piste nettoyée est gardée sur le disque (ALAC) : calculée une fois par fichier, en arrière-plan. Changer de qualité la refait au prochain usage.", "The cleaned track is kept on disk (ALAC): computed once per file, in the background. Changing quality rebuilds it the next time it is used."),
             ("Le lecteur la mélange à l'image d'origine ; l'export la remplace dans les fichiers produits.", "The player pairs it with the original picture; export swaps it into the files produced.")]) +
      table((["Un piège évité", "Comment"], ["A trap avoided", "How"]),
            [(["Image et son qui dérivent", "L'ancien FLAC se trompait de −35 à +82 ms selon la position : la piste est en ALAC, où le lecteur se place exactement, et le retard de 60 ms de l'isolation macOS est rattrapé."], ["Picture and sound drifting", "The old FLAC was off by −35 to +82 ms depending on position: the track is ALAC, where the player seeks exactly, and the 60 ms delay of macOS isolation is made up."]),
             (["Mémoire qui grossit", "Une fuite du débruitage a été corrigée : 410 Mo → 81 Mo sur 28 minutes."], ["Growing memory", "A denoising leak was fixed: 410 MB → 81 MB over 28 minutes."])]),
      ("Nettoyer", "Cleaning"))

d.add(title(("Nettoyer", "Cleaning"), ("Retirer les blancs", "Remove the gaps")) +
      text(["Le silence est mesuré <b>par rapport au bruit de fond de la vidéo</b>, mesuré une fois : une salle bruyante ou des rires de public ne cachent plus les pauses. Les silences se recalculent à la volée quand on bouge le curseur.",
            "Le curseur d'intensité, de <b>Doux</b> à <b>Serré</b>, règle trois choses d'un coup : le niveau compté comme silence, le plus court silence coupé, et la respiration gardée (de 0,3 s à 0,1 s entre deux prises)."],
           ["Silence is measured <b>against the video's background noise</b>, measured once: a noisy room or audience laughter no longer hides the pauses. Silences are recomputed on the fly as you move the slider.",
            "The strength slider, from <b>Gentle</b> to <b>Tight</b>, sets three things at once: the level counted as silence, the shortest silence cut, and the breath kept (from 0.3 s to 0.1 s between takes)."], lead=True, tags=True) +
      note(("Couper au plus juste demande une recompression, et la feuille d'export le dit. Un aperçu hachuré sur la timeline montre ce qui serait coupé avant d'appliquer ; ⌘Z annule.", "Cutting tightly needs re-encoding, and the export sheet says so. A hatched preview on the timeline shows what would be cut before you apply; ⌘Z undoes.")),
      ("Nettoyer", "Cleaning"))

# 7 --------------------------------------------------------------------------------------------------------------------------------------------
d.chapter("7", ("La bibliothèque de références", "The reference library"))
d.add(title(("Bibliothèque", "Library"), ("Une mémoire des personnes", "A memory for people")) +
      text(["Quand vous nommez ou corrigez une voix ou un visage, mSLICE garde quelques <b>empreintes moyennes</b> (au plus douze par nom, une par vidéo, en 8 bits) dans un simple fichier de ce Mac : pas de média, pas de réseau.",
            "À l'analyse suivante, une voix ou un visage sans nom est comparé aux références : il ne prend un nom que s'il ressemble <b>nettement à une seule</b> référence."],
           ["When you name or correct a voice or a face, mSLICE keeps a few <b>average fingerprints</b> (at most twelve per name, one per video, 8-bit) in a plain file on this Mac: no media, no network.",
            "On the next analysis, an unnamed voice or face is compared with the references: it takes a name only if it <b>clearly resembles one single</b> reference."], lead=True, tags=True) +
      table((["Mesure", "Valeur"], ["Measure", "Value"]),
            [(["Même personne, vidéos différentes (voix)", "ressemblance de 0,52 à 0,62"], ["Same person, different videos (voice)", "similarity of 0.52 to 0.62"]),
             (["Personnes différentes (voix)", "0,21 au plus"], ["Different people (voice)", "0.21 at most"]),
             (["Personnes différentes (visages)", "0,35 au plus entre fichiers"], ["Different people (faces)", "0.35 at most between files"])]) +
      note(("Réglages ▸ Bibliothèque de références : couper la reconnaissance automatique, voir ce qui est appris, purger. Un message l'explique au premier lancement.", "Settings ▸ Reference library: switch automatic recognition off, see what has been learned, clear. A message explains it at first launch.")),
      ("Bibliothèque", "Library"))

# 8 ---------------------------------------------------------------------------------------------------------------------------------------------
d.chapter("8", ("Sécurité et vie privée", "Security and privacy"))
d.add(title(("Sécurité", "Security"), ("Sécurité et vie privée", "Security and privacy")) +
      text("Tout se passe sur votre Mac. La seule connexion est le téléchargement du modèle, que vous déclenchez vous-même.", "Everything happens on your Mac. The only connection is the model download, which you start yourself.", lead=True) +
      table((["Protection", "Ce qu'elle fait"], ["Protection", "What it does"]),
            [(["Téléchargement", "HTTPS seulement, taille limitée, signature (SHA-256) vérifiée avant l'installation."], ["Download", "HTTPS only, limited size, signature (SHA-256) checked before installing."]),
             (["Archive du modèle", "Son contenu est inspecté avant d'être ouvert ; seuls le modèle, sa licence et sa notice sont gardés."], ["Model archive", "Its content is inspected before opening; only the model, its licence and notice are kept."]),
             (["Avant chaque usage", "La signature du modèle installé est recalculée : un fichier remplacé ou abîmé n'est jamais chargé."], ["Before each use", "The installed model's signature is recomputed: a replaced or damaged file is never loaded."]),
             (["Fichiers d'analyse", "Refusés s'ils sont tronqués ou incohérents : ils ne peuvent pas faire planter l'appli."], ["Analysis files", "Refused if truncated or inconsistent: they cannot crash the app."]),
             (["Agent", "Crée seulement de nouveaux fichiers, ne supprime ni n'écrase rien, ne télécharge jamais le modèle."], ["Agent", "Only creates new files, deletes or overwrites nothing, never downloads the model."]),
             (["Données gardées", "Le dossier de l'appli (sessions, transcriptions, visages, voix, bibliothèque) n'est lisible que par vous ; un lien mslice:// n'ouvre que des fichiers existants donnés par chemin absolu."], ["Kept data", "The app's folder (sessions, transcripts, faces, voices, library) is readable only by you; an mslice:// link only opens existing files given by absolute path."]),
             (["Programme à part", "Un plantage d'un modèle d'Apple ne touche pas l'appli ; on peut tout annuler à tout moment, et l'annulation arrête ffmpeg aussitôt, forme d'onde et vignettes comprises."], ["Separate program", "A crash in an Apple model does not touch the app; everything can be cancelled at any time, and cancelling stops ffmpeg at once, waveform and thumbnails included."])]),
      ("Sécurité", "Security"))

# 6 ---------------------------------------------------------------------------------------------------------------------------------------------
d.chapter("9", ("L'agent, facultatif", "The agent, optional"))
d.add(title(("Agent", "Agent"), ("L'agent, facultatif", "The agent, optional")) +
      full_fig(D.agent(), ("Figure 6 : D'un agent comme Claude Code jusqu'à vos fichiers.", "Figure 6: From an agent such as Claude Code to your files."), "78%") +
      text(["L'agent est <b>désactivé par défaut</b> (Réglages ▸ Agent). Un panneau de discussion et un serveur MCP donnent accès aux mêmes <b>23 outils</b> : lire des informations (<code>probe_media</code>, <code>find_scenes</code>…), poser des morceaux (<code>set_segments</code>…), exporter (<code>export</code>…)."],
           ["The agent is <b>off by default</b> (Settings ▸ Agent). A chat panel and an MCP server give access to the same <b>23 tools</b>: read information (<code>probe_media</code>, <code>find_scenes</code>…), place pieces (<code>set_segments</code>…), export (<code>export</code>…)."], tags=True) +
      note(("Exemple : « garde toutes les apparitions d'Alma, sauf quand il y a de la musique, et fusionne ».", "Example: “keep every appearance of Alma, except when there is music, and merge”.")),
      ("Agent", "Agent"))

# 10 --------------------------------------------------------------------------------------------------------------------------------------------
d.chapter("10", ("Mesures, choix et limites", "Measurements, choices and limits"))
d.add(title(("Mesures", "Measurements"), ("Ce qui a été mesuré", "What was measured")) +
      full_fig(D.timing(), ("Figure 7 : Une vidéo de test de 28 min 05 s, en 1080p.", "Figure 7: A 28 min 05 s test video, in 1080p."), "60%") +
      table((["Ce qu'on a mesuré", "Résultat"], ["What we measured", "Result"]),
            [(["Analyser 28 min", "25 secondes (objectif : 90) ; 58 Mo de mémoire (objectif : 250)"], ["Analysing 28 min", "25 seconds (target: 90); 58 MB of memory (target: 250)"]),
             (["Reconnaître les personnages", "22 secondes ; 278 Mo avec le modèle chargé (objectif : 300) ; annulation en 0,1 s"], ["Recognising characters", "22 seconds; 278 MB with the model loaded (target: 300); cancel in 0.1 s"]),
             (["Reconnaître les voix", "quiz de 9 min : 310 fenêtres en ≈ 9 s, 58 Mo de mémoire ; 15 voix"], ["Recognising voices", "9 min quiz: 310 windows in ≈ 9 s, 58 MB of memory; 15 voices"]),
             (["Transcrire, isoler la voix", "1 min de film : transcription 0,66 s, isolation 1,3 s ; DeepFilterNet ≈ 70 fois le temps réel"], ["Transcribing, isolating the voice", "1 min of film: transcription 0.66 s, isolation 1.3 s; DeepFilterNet ≈ 70× real time"]),
             (["Quand l'appli ne fait rien", "0 % de processeur ; mémoire identique avant et après l'analyse"], ["When the app is idle", "0 % CPU; memory identical before and after analysis"]),
             (["Coupures de plans", "425 sur 428 exactes, à l'image près"], ["Shot cuts", "425 of 428 exact, frame for frame"])]) +
      text("Des essais automatiques, sans fenêtre, vérifient tout cela à chaque version : analyse, interface, agent, traductions.", "Automatic tests, with no window, check all of this on every version: analysis, interface, agent, translations."),
      ("Mesures", "Measurements"))

# 11 --------------------------------------------------------------------------------------------------------------------------------------------
d.add(title(("Choix et limites", "Choices and limits"), ("Ce qu'on a choisi, ce qu'on assume", "What we chose, what we accept")) +
      table((["Choix", "Pourquoi"], ["Choice", "Why"]),
            [(["Analyse dans un programme à part", "Les outils d'Apple gardent de la mémoire ; isolés, ils la rendent tout à la fin."], ["Analysis in a separate program", "Apple's tools hold on to memory; isolating them returns everything at the end."]),
             (["Deux modèles en option", "Visages (≈ 60 Mo) et voix (≈ 27 Mo) : un téléchargement par besoin, jamais pour tout le monde."], ["Two optional models", "Faces (≈ 60 MB) and voices (≈ 27 MB): one download per need, never for everyone."]),
             (["Voix seules « Naturelle » par défaut", "La qualité « Renforcée » retire plus de musique forte, mais la voix peut devenir robotique : elle se choisit dans les réglages, au cas par cas."], ["Voice only “Natural” by default", "The “Strong” quality removes more loud music, but the voice can turn robotic: it is picked in the settings, case by case."]),
             (["Voix : pas de vérité terrain", "Aucune étiquette fiable pour mesurer la justesse : les réglages viennent d'essais sur quelques vidéos, et la correction à la main reste essentielle."], ["Voices: no ground truth", "No reliable labels to measure accuracy: settings come from tests on a few videos, and manual correction remains essential."]),
             (["Visages seulement", "Aucun modèle libre n'est assez bon pour les créatures ou les costumes."], ["Faces only", "No free model is good enough for creatures or costumes."]),
             (["Réunir facile, séparer prudent", "Le regroupement reste prudent ; un clic droit réunit deux vignettes ou sépare un groupe mélangé."], ["Joining easy, splitting careful", "Grouping stays cautious; a right-click joins two thumbnails or splits a mixed group."])]) +
      cards([("Idées pour la suite", "Une recherche libre par texte (« explosion », « dragon ») avec un modèle téléchargé à la demande, et les sous-titres en image (PGS).", "Ideas for later", "A free text search (“explosion”, “dragon”) with a model downloaded on request, and picture-based subtitles (PGS)."),
             ("Limites connues", "Seules les coupures franches sont détectées. La parole qui se chevauche n'est attribuée à personne. La transcription demande macOS 26.", "Known limits", "Only hard cuts are detected. Overlapping speech is given to nobody. Transcription needs macOS 26.")], cols=2),
      ("Choix", "Choices"))

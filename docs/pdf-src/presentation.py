"""mSLICE, document « Présentation » (FR | EN)."""
from socle_pdf import *

APP["version"], APP["date"] = "1.27.1", ["26 décembre 2026", "December 26, 2026"]     # app.json suit les trois autres documents

d = Doc("presentation", ("Présentation", "Overview"), "cover-interface.jpg")
d.cover(("Couper des vidéos et des sons sur Mac, puis y retrouver les scènes, les personnes et les répliques, sans envoyer un seul fichier ailleurs.",
         "Cut video and audio on the Mac, then find scenes, people and lines in them, without sending a single file anywhere."))
d.toc()

# 1 -------------------------------------------------------------------------------------------------------------------------------
d.opener("1", ("Pourquoi mSLICE", "Why mSLICE"),
         ("mSLICE a commencé comme un outil pour élaguer mes propres rushes : retirer les secondes vides du début, la fin gardée par sécurité, et sortir les bons moments.",
          "mSLICE started as a tool for trimming my own rushes: drop the empty seconds at the start and the tail kept just in case, and pull out the good moments."),
         "spot-slice.jpg", ("Présentation", "Overview"))

d.add(title(("Présentation", "Overview"), ("Ce que fait mSLICE", "What mSLICE does")) +
      cards([("Couper", "<kbd>I</kbd> pose l'entrée, <kbd>O</kbd> la sortie. Sans recompression, un rush de plusieurs gigaoctets est taillé en une fraction de seconde, sans perte.",
              "Cut", "<kbd>I</kbd> sets the in point, <kbd>O</kbd> the out point. With no re-encoding, a multi-gigabyte rush is trimmed in a fraction of a second with no quality loss."),
             ("Trouver", "Les modèles intégrés à macOS repèrent les plans, les scènes et les sons. Les critères se combinent avec ET et SAUF.",
              "Find", "The models built into macOS spot shots, scenes and sounds. Criteria combine with AND and EXCEPT."),
             ("Reconnaître", "Avec deux modèles facultatifs, mSLICE liste les personnes par leur visage et leur voix et garde les moments de chacune.",
              "Recognise", "With two optional models, mSLICE lists people by face and voice and keeps each one's moments."),
             ("Extraire les répliques", "Sous-titres ou transcription sur l'appareil, réplique par réplique, avec le personnage qui parle.",
              "Extract lines", "Subtitles or on-device transcription, line by line, with the character who speaks.")]) +
      note(("Les originaux ne sont jamais modifiés.", "Originals are never modified.")),
      ("Présentation", "Overview"))

d.add(title(("Fenêtre", "Window"), ("Trois onglets sur une timeline", "Three tabs over one timeline")) +
      shot("pres-cut", ("L'onglet Couper : trois morceaux sur la timeline et le bouton d'export. Film de démonstration généré.",
                        "The Cut tab: three pieces on the timeline and the export button. Generated demo film."), width="94%"),
      ("Présentation", "Overview"))

# 2 -------------------------------------------------------------------------------------------------------------------------------
d.opener("2", ("Couper et exporter", "Cut and export"),
         ("On marque les morceaux à garder, puis on les exporte tels quels ou on les fusionne.",
          "Mark the pieces to keep, then export them as they are or merge them."),
         "spot-listen.jpg", ("Couper", "Cutting"), right=True)

d.add(title(("Exporter", "Exporting"), ("Une feuille, trois choix", "One sheet, three choices")) +
      shot("pres-options", ("La feuille d'options : combien de fichiers, quel format, quel son, avec la taille estimée.",
                            "The options sheet: how many files, which format, which sound, with the estimated size."), width="94%"),
      ("Couper", "Cutting"))

d.add(title(("Voix seules", "Voice only"), ("Retirer la musique et les bruits", "Remove music and noise")) +
      table((["Qualité", "Ce qu'elle fait"], ["Quality", "What it does"]),
            [(["Naturelle (défaut)", "DeepFilterNet3, intégré. La voix reste fidèle."], ["Natural (default)", "DeepFilterNet3, built in. The voice stays faithful."]),
             (["Renforcée", "Isolation de voix de macOS puis DeepFilterNet3. Retire plus de musique forte, la voix peut sonner robotique."], ["Strong", "macOS voice isolation, then DeepFilterNet3. Removes more loud music; the voice can sound robotic."]),
             (["Haute qualité", "Mel-Band RoFormer, à télécharger (≈ 404 Mo). Presque aucune trace du fond."], ["High quality", "Mel-Band RoFormer, to download (≈ 404 MB). Almost no trace of the background."])]) +
      text("La piste sert à écouter, à exporter et à reconnaître les voix. Elle est calculée une fois par fichier, puis gardée.",
           "The track is used for listening, exporting and recognising voices. It is computed once per file, then kept."),
      ("Voix seules", "Voice only"))

# 3 -------------------------------------------------------------------------------------------------------------------------------
d.opener("3", ("Trouver et reconnaître", "Find and recognise"),
         ("Des scènes, des sons, des visages, des voix : mSLICE transforme ce qu'il trouve en morceaux ordinaires.",
          "Scenes, sounds, faces, voices: mSLICE turns what it finds into ordinary pieces."),
         "spot-faces.jpg", ("Personnes", "People"))

d.add(title(("Personnes", "People"), ("Une ligne par personne", "One row per person")) +
      shot("pres-people", ("Les personnes reconnues, avec les moments où la première parle.",
                           "The people recognised, with the moments when the first one speaks."), width="94%"),
      ("Personnes", "People"))

d.add(title(("Trouver", "Find"), ("Des critères qui se combinent", "Criteria that combine")) +
      shot("pres-find", ("Une personne à l'écran, sauf quand il y a de la musique.",
                         "A person on screen, except when there is music."), width="94%"),
      ("Trouver", "Find"))

# 4 -------------------------------------------------------------------------------------------------------------------------------
d.opener("4", ("Les dialogues", "Dialogues"),
         ("Les répliques d'un film ou d'un épisode dans une liste où l'on cherche, on écoute et on corrige.",
          "The lines of a film or an episode in a list you search, listen to and correct."),
         "spot-dialogues.jpg", ("Dialogues", "Dialogues"), right=True)

d.add(title(("Dialogues", "Dialogues"), ("Qui dit quoi", "Who says what")) +
      shot("pres-dialogues", ("L'onglet Dialogues, sur une conversation de démonstration à voix de synthèse.",
                              "The Dialogues tab, on a demo conversation with synthetic voices."), width="94%"),
      ("Dialogues", "Dialogues"))

d.add(title(("Dialogues", "Dialogues"), ("Et ensuite", "What next")) +
      bullets([("Ajouter les répliques aux morceaux.", "Add the lines to the pieces."),
               ("Exporter un WAV par réplique et un SRT.", "Export one WAV per line and an SRT."),
               ("Les envoyer à mCASTING avec texte, personnage, langue et extrait audio.", "Send them to mCASTING with text, character, language and audio clip."),
               ("Corriger un personnage : mSLICE apprend de la correction et réattribue les autres répliques.", "Correct a character: mSLICE learns from it and re-attributes the other lines.")]) +
      note(("Les films, les séries, leurs répliques et les voix de leurs comédiens appartiennent à leurs ayants droit. Ce que vous en extrayez est réservé à un usage privé.",
            "Films, series, their lines and their actors' voices belong to their rights holders. What you extract from them is for private use.")),
      ("Dialogues", "Dialogues"))

# 5 -------------------------------------------------------------------------------------------------------------------------------
d.chapter("5", ("En bref", "At a glance"))
d.add(title(("En bref", "At a glance"), ("Fiche technique", "Facts and limits")) +
      table((["Sujet", "Détail"], ["Topic", "Detail"]),
            [(["Version", "1.27.1 · licence MIT"], ["Version", "1.27.1 · MIT licence"]),
             (["Système", "macOS 14 ou plus · Apple Silicon · transcription : macOS 26"], ["System", "macOS 14 or later · Apple Silicon · transcription: macOS 26"]),
             (["Langues", "français, anglais, espagnol, italien, selon la langue du Mac"], ["Languages", "French, English, Spanish, Italian, following the Mac's language"]),
             (["Réseau", "mises à jour et modèles que vous acceptez ; l'agent, s'il est activé, parle au service choisi"], ["Network", "updates and the models you accept; the agent, if enabled, talks to the service you choose"]),
             (["Agent", "facultatif, désactivé par défaut, 23 outils (panneau de discussion et serveur MCP)"], ["Agent", "optional, off by default, 23 tools (chat panel and MCP server)"])]) +
      h3(("Ce que mSLICE ne fait pas", "What mSLICE does not do")) +
      bullets([("Il ne télécharge aucune vidéo.", "It downloads no video."),
               ("Il ne reconnaît ni les créatures ni les costumes, seulement les visages.", "It recognises faces only, no creatures or costumes."),
               ("Il n'écrase aucun fichier.", "It overwrites no file.")]),
      ("En bref", "At a glance"))

d.chapter("6", ("Licence et soutien", "Licence and support"))
d.add(title(("Licence et soutien", "Licence and support"), ("Libre et gratuit", "Free and open source")) +
      identity("mSLICE fait partie du DESKTOP MAC TOOLKIT.", "mSLICE is part of the DESKTOP MAC TOOLKIT.") +
      text("mSLICE est publié sous <b>licence MIT</b>. Le code est sur <b>github.com/starbudweiser/mSLICE</b>.",
           "mSLICE is released under the <b>MIT licence</b>. The code is at <b>github.com/starbudweiser/mSLICE</b>.") +
      note(("<b>♥ Soutenir le projet</b> : facultatif, aucune fonction bloquée. github.com/sponsors/starbudweiser",
            "<b>♥ Support the project</b>: optional, no feature locked. github.com/sponsors/starbudweiser")) +
      stats([("3", ("onglets", "tabs")), ("23", ("outils d'agent", "agent tools")), ("4", ("langues", "languages")), ("1.27.1", ("version décrite ici", "version described here"))]),
      ("Licence", "License"))

# mSLICE

## About

![mSLICE in action: recognise people, keep their moments, extract dialogues, export](docs/demo.gif)

**mSLICE** is a small, fast macOS tool for cutting pieces out of audio and video files. Press **I** and **O** to mark an in and an out point, keep as many pieces as you like in one file, and export them as numbered files or as one merged file. With *No re-encoding* (direct stream copy), a multi-gigabyte rush is trimmed in a fraction of a second with no quality loss. Part of the **DESKTOP MAC TOOLKIT**.

Beyond cutting, mSLICE can find things in your files. Everything runs on your Mac: no account, and nothing is uploaded.

- Find spots scenes (fire, crowd, night, vehicles) and sounds (speech, music, laughter, gunfire) with the models built into macOS, then turns the passages into pieces. Criteria combine with AND and EXCEPT.
- People recognises faces with an optional downloadable model, and voices with a second optional model. It links each voice to a face and keeps the moments when someone is on screen, speaks, or is alone in frame. You can export one file per person or everything merged, and remove the silences between takes.
- Dialogues lists the lines of a film or an episode from subtitles inside the file, a subtitle file next to it, or macOS speech recognition. It matches each line to a voice using the line's own speech, learns from your corrections, and exports the lines as WAV plus SRT or sends them to mCASTING.
- Voice only removes music and background noise, for listening and for export. The default quality uses the built-in DeepFilterNet3; Strong adds macOS voice isolation first, and High quality uses an optional downloadable model (Mel-Band RoFormer).
- The reference library remembers the voices and faces you name or correct and recognises the same people in later videos. It stays on your Mac, you can switch it off, and you can clear it in Settings.
- Open files come back at launch, with a history of previous files and a Purge button. A guided tour (Help menu) walks through the main steps.
- An optional AI agent, in a chat panel or through an MCP server with 23 tools, can cut, merge, search and export on request. It only creates new files.

## Why mSLICE?

mSLICE started as a tool for trimming my own rushes. The People and Dialogues tabs came later. They help you find how an actor delivers a line in a film or a series, listen to it again with its text and keep it as a reference in mCASTING, the voice-casting app of the DESKTOP MAC TOOLKIT.

The app downloads no video and sends nothing off your Mac. It works on files you already have and never changes the originals. Face and voice recognition run on the Mac, and the reference library can be switched off and cleared in Settings. Films, series, their lines and their actors' voices belong to their authors and rights holders. What you extract from them is for private use: listening, studying or preparing a casting. mSLICE is not meant for republishing these clips, selling them or replacing an actor in a released production.

mSLICE is free and open source, and I make no money from it. Behind every line there are writers, actors, editors and sound engineers, and I don't want to take anything from them. If a scene reminds you how good a film was, buy it and watch it again.

## À propos

mSLICE sert à **élaguer** des fichiers audio et vidéo : retirer les 10 ou 20 premières secondes où il ne se passe rien, la fin enregistrée « par sécurité », ou extraire plusieurs morceaux d'une longue séquence. Il sait aussi retrouver des scènes, des sons, des personnes et des répliques, puis les transformer en morceaux.

L'interface a trois onglets (**Couper**, **Personnes**, **Dialogues**) et une icône **Agent** dans la barre du haut.

### Couper

- **Bistouri aux touches I / O** : `I` pose l'entrée, `O` la sortie et crée le morceau ; plusieurs morceaux par fichier ; poignées à glisser sur la timeline.
- **Timeline précise et réactive** : règle avec images clés, vignettes, forme d'onde (une couleur par personne quand les morceaux viennent de l'onglet Personnes), zoom (⌘ + molette, pincement), déplacement de la vue zoomée (molette, ou bouton de la molette enfoncé et glissé), lecture J K L, image par image (← →), image clé par image clé (↑ ↓).
- **Sans recompression** (copie directe des flux) : instantané, aucune perte. En copie directe, une vidéo ne peut démarrer que sur une image clé : l'entrée se cale sur l'image clé précédente et l'interface l'indique.
- **Export** : un fichier par morceau (`nom_01`, `nom_02`… la numérotation continue, rien n'est jamais écrasé) ou un seul fichier fusionné, y compris en M4A. Une barre d'export unique exporte tout de suite avec les réglages du fichier d'origine ; la feuille d'options pose trois questions (combien de fichiers, quel format, quel son) et replie le reste sous « Plus d'options ». Si l'original a disparu ou si le dossier de destination a été supprimé, l'appli le dit ou le recrée au lieu d'échouer.
- **Formats** : tout ce que ffprobe sait lire en entrée (MOV, MP4, MKV, AVI, WebM, MXF, MTS, WAV, AIFF, MP3, AAC, FLAC, OGG, Opus…). En sortie : MP4, MOV, MKV, WebM, MP3, M4A, WAV, FLAC, AIFF, Opus, ou le conteneur d'origine.
- **Recompression** (au choix) : H.264 / H.265 / ProRes en matériel (VideoToolbox), VP9 pour le WebM.
- **Retirer les blancs** : un interrupteur resserre les morceaux sur la parole (environ 0,2 s de respiration gardée). Un curseur d'intensité (Doux … Serré) règle le seuil, le plus court silence coupé et la respiration ; les silences sont mesurés par rapport au bruit de fond de la vidéo. Aperçu hachuré en direct sur la timeline, « Appliquer aux morceaux », ⌘Z annule.
- **Voix seules** : bouton haut-parleur du lecteur et case à l'export. Trois qualités (Réglages ▸ Voix seules) : « Naturelle » (défaut, DeepFilterNet3 intégré), « Renforcée » (isolation de voix de macOS puis DeepFilterNet3) et « Haute qualité » (Mel-Band RoFormer, modèle optionnel à télécharger, ≈ 404 Mo, licence MIT) ; la piste nettoyée est calculée une fois par fichier et gardée, image et son restent synchronisés.
- **Fichiers rouverts au lancement** : la liste des fichiers ouverts et le fichier courant reviennent à l'identique ; un historique des fichiers précédents (ceux qui existent encore) se rouvre d'un clic, avec un bouton **Purger**.
- **Clic droit dans le Finder** : « Extraire des morceaux avec mSLICE… » et « Élaguer début et fin avec mSLICE… » (lot : retire X s au début et Y s à la fin de plusieurs fichiers, ou les silences d'ouverture et de fin).
- **Défilement instantané** : la tête de lecture suit la souris image par image, même sur du H.264 long GOP (décodage matériel, réserve d'images libérée au repos).

### Trouver (scènes et sons)

Le bouton « Analyser » repère, avec les modèles intégrés à macOS (Vision, SoundAnalysis ; rien n'est téléchargé, rien ne sort du Mac), les plans, une quarantaine de familles de scènes (feu, foule, nuit, véhicules, animaux…) et de sons (parole, musique, rires, coups de feu, explosions…) : environ 1 s par minute de vidéo, dans un processus séparé (aucune mémoire gardée au repos), résultat gardé. On choisit des critères combinables **ET / SAUF** (« vêtements et costumes SAUF musique »), avec l'option « plans entiers » qui cale les passages sur les coupures ; une piste de résultats apparaît sous la forme d'onde ; « Ajouter N morceaux » les pose comme des morceaux ordinaires (⌘Z annule).

### Personnes (visages et voix)

- **Visages** : un modèle externe **optionnel** (AuraFace en Core ML, licence Apache 2.0, ≈ 60 Mo, téléchargé seulement si vous l'acceptez, empreinte SHA-256 vérifiée avant chaque usage, supprimable à tout moment) reconnaît les visages et les regroupe par personne, tout sur le Mac. Les visages seulement : créatures et costumes ne sont pas reconnus.
- **Voix** : un second modèle optionnel (CAM++, Apache 2.0, ≈ 27 Mo) sépare les voix, gère les paroles qui se chevauchent et lie chaque voix au visage seul à l'écran pendant qu'elle parle. Les fichiers audio seuls reçoivent le même traitement, avec les voix uniquement.
- **Une seule liste** : une ligne par personne (visage, voix, couleur). Clic droit : renommer, réunir, séparer, écouter, lier, écarter ; des suggestions « À vérifier » proposent de réunir deux groupes d'une même personne (rien n'est réuni sans votre accord).
- **Garder les moments** où la personne est à l'écran, parle ou est seule dans le champ, en plans entiers ou non ; « Ajouter aux morceaux » ou « Exporter » : un fichier par personne, ou tout fusionné, avec un champ de nom par fichier.
- **Bibliothèque de références** : l'appli retient les voix et les visages que vous nommez ou corrigez, les garde d'une vidéo à l'autre et reconnaît seule les personnes connues dans les vidéos suivantes. Un message l'explique au premier lancement ; les Réglages permettent de couper la reconnaissance automatique, de voir ce qui est appris et de purger la bibliothèque. Tout reste sur ce Mac.

### Dialogues (répliques)

- **Texte** : sous-titres intégrés (SRT, ASS, WebVTT, texte MP4), fichier de sous-titres de même nom à côté, sinon transcription par macOS 26 (sur l'appareil, langue devinée sur un extrait). Les débuts et fins sont recalés sur la parole réelle, et la réplique sélectionnée suit la lecture.
- **Qui parle** : chaque réplique est rattachée à une voix d'après **sa propre parole** (et non des fenêtres fixes), puis au visage, les noms des sous-titres passant en premier ; couleur par personnage sur la liste, les filtres et la piste sous la timeline.
- **L'appli apprend de vos corrections** : attribuer une réplique à un personnage qui a une voix ajoute cette parole à son profil, et les autres répliques sont réattribuées en arrière-plan ; une correction par personnage suffit souvent.
- **Corriger** : double-clic pour changer le texte ou le personnage, **« Couper en deux ici »** à l'endroit du curseur, ou écarter la réplique.
- **Sortie** : « Ajouter aux morceaux », « Exporter WAV + SRT » (un WAV par réplique, voix seule en option), ou envoi à **mCASTING** (texte, personnage, langue, étiquettes, extrait audio ; les répliques de films et de séries sont protégées par le droit d'auteur : réservez-les à des essais privés).

### Pilotage par un agent (désactivé par défaut)

Un panneau de discussion (Claude Code, API Anthropic, Ollama / LM Studio / OpenAI…) et un serveur MCP (`mslice-mcp`, pour Claude Code, Claude Desktop, Cursor, Codex, Gemini CLI) donnent accès à 23 outils : couper, fusionner, exporter, chercher des scènes, des sons, des personnes et des voix (`analyze_media`, `find_scenes`, `list_subjects`, `name_subject`), lister et envoyer des répliques (`list_dialogue`, `send_dialogue`). L'agent crée de nouveaux fichiers ; il ne supprime ni n'écrase jamais rien.

### Divers

- Les originaux ne sont jamais modifiés ; option « mettre l'original à la corbeille » après l'export.
- **Visite guidée** : dix étapes au premier lancement, à rejouer depuis Aide ▸ Visite guidée ; le menu Aide donne aussi les raccourcis clavier.
- Quatre langues (français, anglais, espagnol, italien), thèmes clair / sombre / auto, design Flat Round (surfaces mates, coins arrondis, accent ambre), mise à jour automatique.

## Pourquoi mSLICE ?

mSLICE a commencé comme un outil pour élaguer mes propres rushes. Les onglets Personnes et Dialogues sont venus ensuite. Ils servent à retrouver dans un film ou une série la façon dont un comédien dit une réplique, à la réécouter avec son texte et à la garder comme référence dans mCASTING, l'outil de casting vocal du DESKTOP MAC TOOLKIT.

L'appli ne télécharge aucune vidéo et n'envoie rien hors de votre Mac. Elle travaille sur des fichiers que vous avez déjà et ne modifie jamais les originaux. La reconnaissance des visages et des voix tourne sur le Mac, et la bibliothèque de références se coupe et se vide dans les Réglages. Les films, les séries, leurs répliques et les voix de leurs comédiens appartiennent à leurs auteurs et à leurs ayants droit. Ce que vous en extrayez est réservé à un usage privé, pour écouter, étudier ou préparer un casting. mSLICE n'est pas fait pour republier ces extraits, les revendre ou remplacer un comédien dans une production diffusée.

mSLICE est gratuit et open source, et je n'en tire aucun revenu. Derrière chaque réplique il y a des scénaristes, des comédiens, des monteurs et des ingénieurs du son, et je ne veux rien leur prendre. Si une scène vous rappelle à quel point un film était bon, achetez-le et revoyez-le.

## Raccourcis

| Touche | Action |
| --- | --- |
| `I` / `O` | entrée / sortie (crée le morceau) |
| `Espace`, `J` `K` `L` | lecture, vitesses |
| `←` `→`, `⇧←` `⇧→` | une image, une seconde |
| `↑` `↓` | image clé suivante / précédente |
| `[` `]` | morceau précédent / suivant |
| `⌫`, `⌘Z` | supprimer le morceau, annuler |
| `⌘↩` | extraire |

## Documentation (PDF, FR | EN)

Trois documents en double page bilingue (français à gauche, anglais à droite), avec captures de l'appli et schémas : [Conception](docs/pdf/mSLICE-conception-FR-EN.pdf) (principes, architecture, analyse, personnes et voix, dialogues, sécurité, mesures), [Interface](docs/pdf/mSLICE-interface-FR-EN.pdf) (design Flat Round, fenêtre, onglets, états) et [Documentation](docs/pdf/mSLICE-documentation-FR-EN.pdf) (guide d'utilisation). Une [Présentation](docs/pdf/mSLICE-presentation-FR-EN.pdf) et les guides [en français](docs/GUIDE_UTILISATEUR.md) et [in English](docs/USER_GUIDE_EN.md) complètent l'ensemble. Three bilingual spread documents (French left, English right) with app captures and diagrams: Design, Interface and the user guide.
Pour les régénérer : `/Volumes/SKYRIM/TOOLS/DESIGN/Socle/pdf/generer.py docs/pdf-src` (modèle commun de Socle, avec un Chromium sans fenêtre ; les captures de l'appli, toutes en mode sombre, viennent de `docs/pdf-src/shots.py` et d'un film de démonstration généré, jamais d'un extrait protégé ; `docs/demo-src/` n'est pas dans le dépôt).

## Installation

Téléchargez le `.zip` de la dernière [release](https://github.com/starbudweiser/mSLICE/releases/latest), décompressez-le et glissez **mSLICE.app** dans vos Applications. L'appli est signée et notarisée par Apple ; elle exige un Mac Apple Silicon sous macOS 14 ou plus récent, et se met à jour toute seule. Au premier lancement, elle active l'extension du clic droit (Réglages Système ▸ Extensions ▸ Finder si macOS le demande).

## Moteur

ffmpeg et ffprobe **LGPL** statiques sont embarqués (`Contents/Helpers`) : `ffmpeg/build_ffmpeg.sh` les compile depuis la source officielle, sans GPL (H.264 / HEVC / ProRes passent par VideoToolbox, MP3 par LAME, Opus par libopus, VP9 par libvpx). Aucun accès réseau.

## Construire

```bash
DEV=1 ./build_app.sh          # mSLICE DEV.app (dans le dossier du projet)
./build_app.sh                # mSLICE.app, installée dans ~/Applications/Applications Personnelles
```

Serveur MCP : `mSLICE.app/Contents/MacOS/mslice-mcp` (réglages ▸ Agent : boutons de copie pour Claude Code, Claude Desktop, Cursor, Codex, Gemini CLI). Essais : `scripts/mcp_e2e.py`.

Essais sans fenêtre : `mSLICE --selftest <fichier>` (export), `--selftest-editor <fichier>` (bistouri), `--selftest-ui <fichier>` (interface), `--selftest-batch <fichier>` (lot), `--check-l10n`.

## Licence

mSLICE est publié sous licence MIT (voir `LICENSE`). Il embarque FFmpeg (LGPL 2.1), LAME, mpg123, Opus et libvpx : voir `THIRD_PARTY_LICENSES.md` et le dossier `licenses/`.

## Support / Soutenir

mSLICE est gratuit. Si l'outil vous sert, vous pouvez soutenir le projet : https://github.com/sponsors/starbudweiser

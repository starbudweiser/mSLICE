# mSLICE : guide utilisateur

Version 1.27.1. macOS 14 ou plus récent, Apple Silicon. [English version](USER_GUIDE_EN.md)

mSLICE coupe des fichiers audio et vidéo. Il sait aussi y retrouver des scènes, des sons, des personnes et des répliques, et les transformer en morceaux. Les originaux ne sont jamais modifiés.

## Installer

1. Téléchargez le `.zip` de la [dernière version](https://github.com/starbudweiser/mSLICE/releases/latest).
2. Décompressez-le et glissez **mSLICE.app** dans Applications.
3. Ouvrez un fichier : glissez-le sur la fenêtre, ou faites un clic droit dessus dans le Finder.

Au premier lancement, une visite guidée de dix étapes s'ouvre. Vous pouvez la rejouer depuis Aide ▸ Visite guidée. Les mises à jour sont vérifiées chaque jour et peuvent s'installer toutes seules.

## Couper

Placez la tête de lecture, appuyez sur `I` pour l'entrée puis sur `O` pour la sortie : le morceau existe. Glissez les poignées pour l'ajuster, `⌫` le supprime, `⌘Z` annule. Vous pouvez poser autant de morceaux que vous voulez dans un même fichier.

| Touche | Action |
| --- | --- |
| `I` / `O` | entrée / sortie |
| `Espace`, `J` `K` `L` | lecture, vitesses |
| `←` `→`, `⇧←` `⇧→` | une image, une seconde |
| `↑` `↓` | image clé suivante / précédente |
| `[` `]` | morceau précédent / suivant |
| `⌘↩` | extraire |

La timeline montre les vignettes et la forme d'onde. `⌘` + molette ou pincement pour zoomer.

**Retirer les blancs** hachure sur la timeline les silences qui seraient coupés. Le curseur va de Doux à Serré, et « Appliquer aux morceaux » les resserre (`⌘Z` annule).

## Exporter

La barre du bas exporte tout de suite avec les réglages du fichier d'origine. Le bouton voisin ouvre la feuille d'options : combien de fichiers, quel format, quel son, quels blancs, où enregistrer et quel nom.

* **Un par morceau** crée `nom_01`, `nom_02`, etc. **Fusionner** met les morceaux bout à bout.
* **Sans recompression** est instantané et sans perte, mais une vidéo ne démarre que sur une image clé. L'interface vous le signale. **Recompresser** coupe à l'image près.
* Vidéo : format d'origine, MP4, MOV, MKV, WebM. Audio : MP3, M4A, WAV, FLAC, AIFF, Opus.
* Aucun fichier existant n'est écrasé.

Pour plusieurs fichiers, sélectionnez-les dans le Finder, clic droit ▸ « Élaguer début et fin avec mSLICE… » : retirez un nombre de secondes au début et à la fin, ou les silences.

## Voix seules

Le bouton haut-parleur du lecteur bascule entre le son d'origine et une piste sans musique ni bruits. À l'export, choisissez « Voix seules » comme son. La piste est calculée une fois par fichier, puis gardée. La qualité se choisit dans Réglages ▸ Voix seules.

| Qualité | Ce qu'elle fait |
| --- | --- |
| Naturelle (défaut) | DeepFilterNet3, intégré : la voix reste fidèle |
| Renforcée | isolation de voix de macOS puis DeepFilterNet3 : plus de musique retirée, voix parfois robotique |
| Haute qualité | Mel-Band RoFormer, à télécharger (environ 404 Mo) : presque aucune trace du fond |

Sans le modèle téléchargé, « Haute qualité » retombe sur « Naturelle ».

## Personnes

Dans l'onglet Personnes, deux modèles facultatifs sont proposés : visages (environ 60 Mo, AuraFace) et voix (environ 27 Mo, CAM++). Rien n'est téléchargé sans votre accord, et les modèles tournent sur le Mac.

* Une ligne par personne, avec sa couleur. Cochez-en une ou plusieurs.
* « Garder les moments où ils… » : sont visibles, parlent ou sont seuls. Puis ajoutez-les aux morceaux ou exportez, un fichier par personne ou tout fusionné.
* Clic droit : renommer, réunir, séparer, écouter, lier un visage et une voix, écarter.
* Les noms que vous donnez sont retenus dans une bibliothèque sur ce Mac et reconnus dans les vidéos suivantes. Vous pouvez la couper ou la purger dans Réglages ▸ Reconnaissance.

Les créatures et les costumes ne sont pas reconnus. Les visages de profil, petits ou flous peuvent être mal regroupés.

### Chercher par thème

La ligne « Chercher par thème » repère, avec les outils de macOS, des scènes (feu, foule, nuit, véhicules, etc.) et des sons (parole, musique, rires, etc.). Les critères se combinent avec ET et SAUF. « Plans entiers » cale les passages sur les coupures.

## Dialogues

L'onglet Dialogues liste les répliques à partir des sous-titres du fichier, d'un fichier de sous-titres de même nom placé à côté, ou de la transcription de macOS 26. Cliquez sur « Extraire les répliques ».

* Chaque réplique est rattachée à une voix, puis à un visage. Les noms écrits dans les sous-titres passent en premier.
* Double-clic pour corriger le texte ou le personnage. Vous pouvez couper une réplique en deux ou en réunir plusieurs.
* Quand vous corrigez un personnage, mSLICE apprend et réattribue les autres répliques.
* Sorties : « Ajouter aux morceaux », « Exporter WAV + SRT », ou envoi à mCASTING.

Les répliques de films et de séries sont protégées par le droit d'auteur : réservez-les à des essais privés.

## Agent

Désactivé par défaut. Réglages ▸ Assistant permet de l'autoriser et de choisir le moteur (Claude Code, API Anthropic ou serveur compatible OpenAI). Un serveur MCP (`mslice-mcp`, 23 outils) permet de piloter mSLICE depuis d'autres agents. L'agent crée de nouveaux fichiers : il ne supprime et n'écrase rien. Avec un moteur en ligne, ce que vous demandez à l'agent est envoyé à ce service.

## Réglages

| Rubrique | Contenu |
| --- | --- |
| Général | thème, taille de l'interface et du texte, police très lisible. La langue suit celle du Mac |
| Export | numérotation, suffixe, révéler dans le Finder, original à la corbeille, clic droit du Finder |
| Reconnaissance | modèles, dossier des modèles, bibliothèque de références |
| Voix seules | qualité de l'isolation, modèle haute qualité |
| Assistant | agent et raccordement MCP |
| Mises à jour | installation automatique, recherche |

Un modèle déjà présent sur le Mac (par exemple dans un dossier « Modèles IA ») est réutilisé.

## Dépannage

| Problème | Que faire |
| --- | --- |
| Le morceau démarre trop tôt | Sans recompression, la vidéo part de l'image clé précédente. Choisissez « Recompresser » |
| Deux personnes sont réunies | Clic droit ▸ « Séparer en deux » |
| Un mauvais nom revient | Corrigez-le, ou purgez la bibliothèque |
| La transcription est grisée | Elle demande macOS 26. Utilisez des sous-titres |
| Le clic droit du Finder manque | Réglages Système ▸ Extensions ▸ Finder, cochez mSLICE |

mSLICE est publié sous licence MIT. [Soutenir le projet](https://github.com/sponsors/starbudweiser) reste facultatif.

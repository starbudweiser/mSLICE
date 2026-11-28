// mSLICE — textes de la visite guidée (fr, en, es, it). Le **gras** est du Markdown en ligne.
import Foundation

extension L {
    // [fr, en, es, it]
    static let partTour: [String: [String]] = [
        "menu.help": ["Aide", "Help", "Ayuda", "Aiuto"],
        "menu.tour": ["Visite guidée de mSLICE…", "mSLICE guided tour…", "Visita guiada de mSLICE…", "Tour guidato di mSLICE…"],
        "tour.kicker": ["Étape %d sur %d", "Step %d of %d", "Paso %d de %d", "Passo %d di %d"],
        "tour.example": ["exemple", "example", "ejemplo", "esempio"],
        "tour.skip": ["Passer", "Skip", "Omitir", "Salta"],
        "tour.prev": ["Précédent", "Back", "Anterior", "Indietro"],
        "tour.next": ["Suivant", "Next", "Siguiente", "Avanti"],
        "tour.start": ["Commencer", "Start", "Empezar", "Inizia"],
        "tour.finish": ["Terminer", "Done", "Terminar", "Fine"],

        "tour.welcome.t": ["Bienvenue dans mSLICE", "Welcome to mSLICE", "Te damos la bienvenida a mSLICE", "Benvenuto in mSLICE"],
        "tour.welcome.b1": [
            "mSLICE sert à **élaguer** une vidéo ou un son : tu gardes les bons moments, tu retires le reste, et tu exportes. Il embarque un **moteur d'apprentissage** : il reconnaît les personnages, les voix et les dialogues, et s'améliore avec tes corrections. Cette visite dure une minute et ne touche à rien. Tu pourras la rejouer depuis **Aide ▸ Visite guidée**.",
            "mSLICE **trims** a video or a sound: you keep the good moments, drop the rest, and export. It has a built-in **learning engine**: it recognises characters, voices and dialogue, and gets better with your corrections. This tour takes a minute and changes nothing. You can replay it from **Help ▸ Guided tour**.",
            "mSLICE sirve para **recortar** un vídeo o un sonido: te quedas con los buenos momentos, quitas el resto y exportas. Incluye un **motor de aprendizaje**: reconoce personajes, voces y diálogos, y mejora con tus correcciones. Esta visita dura un minuto y no toca nada. Puedes repetirla desde **Ayuda ▸ Visita guiada**.",
            "mSLICE serve a **sfoltire** un video o un audio: tieni i momenti buoni, togli il resto ed esporti. Include un **motore di apprendimento**: riconosce personaggi, voci e dialoghi, e migliora con le tue correzioni. Questo tour dura un minuto e non cambia nulla. Puoi rivederlo da **Aiuto ▸ Tour guidato**."],

        "tour.files.t": ["Ouvrir ou déposer des fichiers", "Open or drop files", "Abrir o soltar archivos", "Aprire o trascinare file"],
        "tour.files.b1": ["Dépose des vidéos ou des sons dans la fenêtre, ou clique la zone en pointillés.", "Drop videos or sounds into the window, or click the dashed area.", "Suelta vídeos o sonidos en la ventana, o haz clic en la zona de puntos.", "Trascina video o audio nella finestra, oppure fai clic sull'area tratteggiata."],
        "tour.files.b2": ["Les fichiers ouverts sont **rouverts au prochain lancement**.", "Open files are **reopened at the next launch**.", "Los archivos abiertos se **reabren en el próximo inicio**.", "I file aperti vengono **riaperti al prossimo avvio**."],
        "tour.files.b3": ["Ceux d'une session passée restent dans **Fichiers précédents** : un clic les rouvre, **Purger** vide la liste (tes fichiers ne sont pas touchés).", "Files from a past session stay in **Previous files**: one click reopens them, **Clear** empties the list (your files are not touched).", "Los de una sesión anterior quedan en **Archivos anteriores**: un clic los reabre, **Purgar** vacía la lista (tus archivos no se tocan).", "Quelli di una sessione passata restano in **File precedenti**: un clic li riapre, **Svuota** svuota l'elenco (i tuoi file non vengono toccati)."],

        "tour.cut.t": ["Poser des entrées et des sorties", "Set in and out points", "Poner entradas y salidas", "Impostare ingressi e uscite"],
        "tour.cut.b1": ["**I** marque le début d'un morceau, **O** sa fin : il apparaît en orange sur la timeline.", "**I** marks the start of a piece, **O** its end: it shows in orange on the timeline.", "**I** marca el inicio de un fragmento y **O** su final: aparece en naranja en la línea de tiempo.", "**I** segna l'inizio di una parte e **O** la fine: appare in arancione sulla timeline."],
        "tour.cut.b2": ["Un morceau se déplace, se redimensionne, ou se supprime avec **⌫**.", "A piece can be moved, resized, or deleted with **⌫**.", "Un fragmento se mueve, se redimensiona o se borra con **⌫**.", "Una parte si sposta, si ridimensiona o si elimina con **⌫**."],
        "tour.cut.b3": ["« Aimant » colle les coupes aux images clés.", "“Snap” sticks the cuts to keyframes.", "«Imán» pega los cortes a los fotogramas clave.", "«Calamita» attacca i tagli ai fotogrammi chiave."],

        "tour.blanks.t": ["Retirer les blancs", "Remove silences", "Quitar los silencios", "Rimuovere i silenzi"],
        "tour.blanks.b1": ["Active **Retirer les blancs** : mSLICE cherche les silences et te dit le temps gagné ; **Appliquer** resserre chaque morceau en gardant un souffle entre les prises (**⌘Z** rétablit).", "Turn on **Remove silences**: mSLICE finds the silences and tells you the time saved; **Apply** tightens every piece while keeping a breath between takes (**⌘Z** undoes it).", "Activa **Quitar los silencios**: mSLICE busca los silencios y te dice el tiempo ganado; **Aplicar** ajusta cada fragmento dejando un respiro entre tomas (**⌘Z** lo deshace).", "Attiva **Rimuovi i silenzi**: mSLICE cerca i silenzi e ti dice il tempo guadagnato; **Applica** stringe ogni parte lasciando un respiro tra le riprese (**⌘Z** annulla)."],

        "tour.people.t": ["Retrouver une personne", "Find a person", "Encontrar a una persona", "Ritrovare una persona"],
        "tour.people.b1": ["L'onglet **Personnes** liste les visages et les voix de la vidéo : un visage et sa voix forment une seule ligne.", "The **People** tab lists the faces and voices in the video: a face and its voice make one line.", "La pestaña **Personas** lista los rostros y las voces del vídeo: un rostro y su voz forman una sola línea.", "La scheda **Persone** elenca i volti e le voci del video: un volto e la sua voce formano una sola riga."],
        "tour.people.b2": ["Le **moteur d'apprentissage** reconnaît les visages et les voix, et retient chaque nom que tu donnes ou corriges.", "The **learning engine** recognises faces and voices, and remembers every name you give or correct.", "El **motor de aprendizaje** reconoce rostros y voces, y recuerda cada nombre que das o corriges.", "Il **motore di apprendimento** riconosce volti e voci, e ricorda ogni nome che dai o correggi."],
        "tour.people.b3": ["Garde les moments où ils **sont visibles**, **parlent** ou **sont seuls**, puis « Ajouter aux morceaux ».", "Keep the moments where they are **visible**, **speak** or are **alone**, then “Add to pieces”.", "Quédate con los momentos en que **se ven**, **hablan** o **están solos**, y pulsa «Añadir a los fragmentos».", "Tieni i momenti in cui **sono visibili**, **parlano** o **sono soli**, poi «Aggiungi alle parti»."],

        "tour.dialogues.t": ["Qui parle ?", "Who speaks?", "¿Quién habla?", "Chi parla?"],
        "tour.dialogues.b1": ["L'onglet **Dialogues** écrit chaque réplique et l'attribue à celui qui la dit, d'après **sa voix** et ce qui s'entend.", "The **Dialogues** tab writes each line and attributes it to whoever says it, from **their voice** and what is heard.", "La pestaña **Diálogos** escribe cada frase y la atribuye a quien la dice, según **su voz** y lo que se oye.", "La scheda **Dialoghi** scrive ogni battuta e la attribuisce a chi la pronuncia, in base alla **sua voce** e a ciò che si sente."],
        "tour.dialogues.b2": ["Une erreur ? Change le personnage : le **moteur d'apprentissage** retient ta correction et reclasse les autres répliques.", "A mistake? Change the character: the **learning engine** remembers your correction and re-sorts the other lines.", "¿Un error? Cambia el personaje: el **motor de aprendizaje** recuerda tu corrección y reclasifica las demás frases.", "Un errore? Cambia il personaggio: il **motore di apprendimento** ricorda la tua correzione e riclassifica le altre battute."],

        "tour.split.t": ["Couper une réplique en deux", "Split a line in two", "Dividir una frase en dos", "Dividere una battuta in due"],
        "tour.split.b1": ["Deux phrases collées dans une seule réplique ? Place le curseur dans le texte, puis **Couper en deux ici** : la réplique devient deux répliques, chacune avec son personnage et son propre morceau.", "Two sentences stuck in one line? Put the cursor in the text, then **Split in two here**: the line becomes two lines, each with its own character and its own piece.", "¿Dos frases pegadas en una sola? Pon el cursor en el texto y pulsa **Dividir en dos aquí**: la frase pasa a ser dos, cada una con su personaje y su propio fragmento.", "Due frasi attaccate in una sola battuta? Metti il cursore nel testo, poi **Dividi in due qui**: la battuta diventa due battute, ognuna con il suo personaggio e la sua parte."],

        "tour.export.t": ["Exporter", "Export", "Exportar", "Esportare"],
        "tour.export.b1": ["**Exporter N morceaux** part tout de suite avec les réglages courants (même format, sans recompression).", "**Export N pieces** starts right away with the current settings (same format, no re-encoding).", "**Exportar N fragmentos** empieza al instante con los ajustes actuales (mismo formato, sin recomprimir).", "**Esporta N parti** parte subito con le impostazioni attuali (stesso formato, senza ricompressione)."],
        "tour.export.b2": ["Le bouton réglages, à droite, ouvre les choix : un fichier par morceau ou un seul, format, son (voix seules), dossier.", "The settings button, on the right, opens the choices: one file per piece or a single one, format, sound (voices only), folder.", "El botón de ajustes, a la derecha, abre las opciones: un archivo por fragmento o uno solo, formato, sonido (solo voces), carpeta.", "Il pulsante impostazioni, a destra, apre le scelte: un file per parte o uno solo, formato, audio (solo voci), cartella."],

        "tour.library.t": ["Une bibliothèque qui apprend", "A library that learns", "Una biblioteca que aprende", "Una libreria che impara"],
        "tour.library.b1": [
            "Le **moteur d'apprentissage** range ce que tu nommes et corriges (visages, voix, dialogues) dans la **bibliothèque de références**, sur ce Mac seulement. Il s'en sert pour **reconnaître automatiquement** les mêmes personnes et leurs répliques dans les vidéos suivantes, et progresse à chaque correction. Dans les **Réglages**, tu peux la consulter, la purger ou couper la reconnaissance.",
            "The **learning engine** stores what you name and correct (faces, voices, dialogue) in the **reference library**, on this Mac only. It uses it to **recognise automatically** the same people and their lines in the next videos, and improves with every correction. In **Settings**, you can review it, clear it or turn recognition off.",
            "El **motor de aprendizaje** guarda lo que nombras y corriges (rostros, voces, diálogos) en la **biblioteca de referencias**, solo en este Mac. La usa para **reconocer automáticamente** a las mismas personas y sus frases en los vídeos siguientes, y mejora con cada corrección. En **Ajustes** puedes consultarla, vaciarla o desactivar el reconocimiento.",
            "Il **motore di apprendimento** conserva ciò che nomini e correggi (volti, voci, dialoghi) nella **libreria di riferimenti**, solo su questo Mac. La usa per **riconoscere automaticamente** le stesse persone e le loro battute nei video successivi, e migliora a ogni correzione. Nelle **Impostazioni** puoi consultarla, svuotarla o disattivare il riconoscimento."],

        "tour.end.t": ["C'est tout !", "That's it!", "¡Eso es todo!", "Ecco fatto!"],
        "tour.end.b1": ["Ouvre un fichier pour essayer. Les raccourcis sont sous **⌘/**, et cette visite se rejoue depuis **Aide ▸ Visite guidée de mSLICE**.", "Open a file to try it. Shortcuts are under **⌘/**, and you can replay this tour from **Help ▸ mSLICE guided tour**.", "Abre un archivo para probar. Los atajos están en **⌘/** y esta visita se repite desde **Ayuda ▸ Visita guiada de mSLICE**.", "Apri un file per provare. Le scorciatoie sono sotto **⌘/` e questo tour si rivede da **Aiuto ▸ Tour guidato di mSLICE**."]
    ]
}

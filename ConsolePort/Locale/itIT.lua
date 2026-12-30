local L = select(2, ...).Locale;
---------------------------------------------------------------
-- itIT Italiano Italian
---------------------------------------------------------------
---------------------------------------------------------------
-- Short / curated keys
---------------------------------------------------------------
L.ACTIONBAR_FORM_ACTIVE_DESC  = 'Questa forma è attualmente attiva, e la tua barra delle azioni principale sta mostrando le abilità ad essa associate.'; -- en:b400a632
L.DESC_CAMERAZOOMIN           = 'Avvicina la telecamera. Tieni premuto per zoom continuo.'; -- en:55f9b91f
L.DESC_CAMERAZOOMOUT          = 'Allontana la telecamera. Tieni premuto per zoom continuo.'; -- en:a6b9d796
L.DESC_OPENALLBAGS            = 'Apre e chiude tutte le borse.'; -- en:4a74797f
L.DESC_RING_TARGET            = "Mostra il tuo pool unità in un menù radiale, permettendoti di bersagliare un'unità con lo stick radiale."; -- en:294b636e
L.DESC_TOGGLEWORLDMAP_CLASSIC = 'Alterna la mappa del mondo.'; -- en:00548e70
L.DESC_TOGGLEWORLDMAP_RETAIL  = 'Alterna la mappa del mondo e il diario delle missioni combinati.'; -- en:621a94e8
L.FORMAT_HOLD_BINDING         = '%s (tieni premuto)'; -- en:c3ecd1b3
L.FORMAT_RING_NUMERICAL       = 'Menù radiale |cFF00FFFF%s|r'; -- en:68d18518
L.NAME_EASY_MOTION            = 'Bersaglia riquadri unità (tieni premuto)'; -- en:e6f0c131
L.NAME_INSPECT                = 'Ispeziona'; -- en:18ca87af
L.NAME_INTERACT               = 'Interazione intelligente'; -- en:482c925f
L.NAME_PAGE_NEXT              = 'Pagina successiva'; -- en:5e92f5f1
L.NAME_PAGE_PREVIOUS          = 'Pagina precedente'; -- en:27e16676
L.NAME_QUICK_MENU             = 'Menù rapido'; -- en:ed9a0668
L.NAME_RAID_CURSOR_FOCUS      = 'Cursore incursione (focus)'; -- en:d350d370
L.NAME_RAID_CURSOR_TARGET     = 'Cursore incursione (bersaglio)'; -- en:8182d5d5
L.NAME_RAID_CURSOR_TOGGLE     = 'Alterna cursore incursione'; -- en:79fb9d46
L.NAME_RING_MENU              = 'Menù radiale'; -- en:8d7e5939
L.NAME_RING_PET               = 'Menù radiale compagno'; -- en:8dab5a0e
L.NAME_RING_TARGET            = 'Menù radiale bersaglio (tieni premuto)'; -- en:59e8a9cb
L.NAME_RING_UTILITY           = 'Menù radiale strumenti'; -- en:96bc880d
L.NAME_SHORTCUTS              = 'Scorciatoie (tieni premuto)'; -- en:6a063f5e
L.NAME_TARGET_ANY             = 'Bersaglio qualsiasi (tieni premuto)'; -- en:a8e90f6e
L.NAME_TARGET_FRIENDLY        = 'Bersaglio alleato (tieni premuto)'; -- en:02e85141
L.NAME_TARGET_HOSTILE         = 'Bersaglio ostile (tieni premuto)'; -- en:bc8d3927
L.NAME_TOOLBAR                = 'Mostra/nascondi barra degli strumenti'; -- en:06f55dd8
L.NAME_UI_CURSOR_TOGGLE       = 'Alterna cursore di interfaccia'; -- en:2d6091b5
L.PROMPT_MOUSE_BINDING_PLAIN  = "%s è assegnato a %s: fa clic nel mondo e agisce come %s sull'interfaccia mentre il cursore è attivo."; -- en:fd73841a
L.PROMPT_MOUSE_EMULATION      = "%s agisce come %s sull'interfaccia mentre il cursore è attivo, ed è ora assegnato anche a %s per fare clic nel mondo."; -- en:24ae4e58
L.RING_EMPTY_DESC             = 'Non hai ancora abilità in questo menù radiale.'; -- en:044cf09a
---------------------------------------------------------------
-- Long / curated block entries
---------------------------------------------------------------
L.ACTIONBAR_FORM_DESC = [[Attivare questa forma cambierà automaticamente la tua barra delle azioni principale per mostrare le abilità associate a questa forma.

La forma condivide le scorciatoie con la tua barra delle azioni principale, permettendoti di usare i tuoi combo abituali per accedere alle abilità in questa forma.

Quando esci da questa forma, la tua barra delle azioni principale tornerà allo stato precedente, mostrando le tue abilità abituali.]]; -- en:a751197a
L.ACTIONBAR_MAIN_DESC = [[La barra delle azioni principale è la tua posizione principale per le abilità di rotazione e altre azioni usate di frequente.

Questa barra è dinamica e può cambiare automaticamente pagina a seconda della situazione corrente.

Ad esempio, la barra delle azioni principale passerà a un set speciale di abilità quando entri in un veicolo, partecipi a una battaglia di compagni, ti trasformi in un'altra forma, entri in una posa di combattimento o prendi il controllo di un'altra unità.

Questo ti permette di accedere ad abilità specifiche del contesto senza dover cambiare manualmente la configurazione della barra delle azioni.

Quando torni al tuo stato normale, le tue abilità abituali riappariranno sulla barra.]]; -- en:8e47cecd
L.ACTIONBAR_PAGE_MISMATCH_DESC = [[Il numero di pagina effettivo di una barra delle azioni non corrisponde sempre al nome visualizzato, a causa di come il sistema delle barre delle azioni è stato originariamente progettato.

Questa discrepanza può essere ignorata se non stai usando una soluzione di pagina azione personalizzata. Entrambi sono mostrati come riferimento.]]; -- en:9fd917fd
L.CLEAR_RING_TEXT = [[|cFFFFFF00Svuota %s|r
Sei sicuro di voler svuotare il menù radiale?]]; -- en:ebc807d8
L.DEFAULTS_SETTINGS_APPLIED = [[
	Le impostazioni raccomandate per il tuo tipo di gamepad (%s) sono state applicate.
]]; -- en:16be45b5
L.DEFAULTS_SETTINGS_NOTWEAK = [[
	Il tuo tipo di gamepad (%s) non ha alcuna impostazione raccomandata da applicare.
]]; -- en:067a8a20
L.DESC_EASY_MOTION = [[
	Genera scorciatoie per le unità nei tuoi riquadri unità sullo schermo,
	permettendoti di passare rapidamente tra bersagli amici.

	Per usarlo, tieni premuta la scorciatoia, poi premi i
	tasti indicati sul bersaglio scelto, quindi rilascia
	la scorciatoia per cambiare bersaglio.

	Questa scorciatoia è altamente raccomandata per i guaritori in contenuti
	a 5 giocatori, in quanto fornisce un metodo estremamente rapido di
	selezione del bersaglio in gruppi piccoli.

	Nelle incursioni, la complessità dell'input necessario
	per individuare il bersaglio preferito può essere scoraggiante.
	Vedi «Alterna cursore incursione» per un'alternativa.
]]; -- en:0f9384b6
L.DESC_EXTRAACTIONBUTTON1 = [[
	Il pulsante azione aggiuntiva ospita un'abilità temporanea usata in
	diverse missioni, scenari e incontri con boss.

	Quando questa scorciatoia non è impostata, il pulsante azione aggiuntiva è sempre
	disponibile nel menù radiale degli strumenti.

	Questo pulsante appare sulla tua barra delle azioni del gamepad come un normale
	pulsante azione, ma non puoi cambiarne il contenuto.
]]; -- en:6dd42998
L.DESC_INSPECT = [[Apre il menu dell'unità del bersaglio, con i segnalini incursione finché è premuto un pulsante di bersaglio. Usa il pulsante Ispeziona del gioco.]]; -- en:0290b557
L.DESC_INTERACT = [[Interagisce con il bersaglio morbido, attacca il bersaglio nemico o saccheggia. Tieni premuto per attivare o disattivare il saccheggio automatico. Usa il pulsante Interagisci del gioco.]]; -- en:3b3e14ba
L.DESC_INTERACTTARGET = [[
	Ti permette di interagire con PNG e oggetti del mondo di gioco.

	Ha la stessa capacità del cursore centrale, ma non richiede di
	puntare il cursore o il mirino direttamente sul bersaglio.

	Gli oggetti interattivi vengono evidenziati quando sono nel raggio.
]]; -- en:b1478add
L.DESC_JUMP = [[
	Può anche essere usato per nuotare verso l'alto sott'acqua, salire con
	cavalcature volanti e decollare o battere le ali in volo a dorso di drago.

	Saltare è utile per colmare lacune nel movimento mentre esegui un'
	azione con la mano sinistra che richiede il pollice.

	In una configurazione normale, lo stick sinistro controlla il movimento.
	Se devi premere una combinazione del pad direzionale in movimento,
	saltare può servire a mantenere lo slancio in avanti, mentre
	togli brevemente il pollice dallo stick.
]]; -- en:4c032315
L.DESC_KEY_BUTTON1 = [[
	Usato per alternare il cursore libero, permettendoti di usare lo stick della telecamera come un puntatore del mouse.
	Un pulsante singolo assegnato qui esegue anche clic sinistri sull'interfaccia mentre il cursore è attivo.
]]; -- en:e0d6e796
L.DESC_KEY_BUTTON2 = [[
	Usato per alternare il cursore centrato, permettendoti di interagire con oggetti e personaggi
	del mondo di gioco, in una posizione fissa al centro del mouse.
	Un pulsante singolo assegnato qui esegue anche clic destri sull'interfaccia mentre il cursore è attivo.
]]; -- en:2c3e0f5e
L.DESC_QUICK_MENU = [[
	Un menù ad accesso rapido che raccoglie le azioni comuni eseguite
	durante il gioco, come tirare il dado per il bottino di gruppo, annullare
	benefici o usare un oggetto dalle borse.
]]; -- en:0365846b
L.DESC_RAID_CURSOR = [[
	Alterna un cursore che si aggancia ai tuoi
	riquadri unità sullo schermo, permettendoti di curare giocatori amici
	mentre mantieni un altro bersaglio.

	Il cursore incursione può anche essere impostato per puntare direttamente,
	dove muovere il cursore cambierà il tuo bersaglio attuale.

	Durante l'uso, il cursore incursione occupa un set di
	combinazioni del pad direzionale per controllare la posizione del cursore.

	In modalità reindirizzamento, il cursore non reindirizza macro o
	incantesimi ambigui, come la Penitenza di un sacerdote.

	Vedi «Bersaglia riquadri unità» per un'alternativa.
]]; -- en:cacdf9c0
L.DESC_RING_CUSTOM = [[
	Un menù radiale dove puoi aggiungere oggetti, incantesimi, macro e
	cavalcature per cui non vuoi sacrificare spazio sulla barra delle azioni.

	Per usarlo, tieni premuta la scorciatoia, inclina lo stick nella direzione
	dell'oggetto che vuoi selezionare, poi rilascia la scorciatoia.

	Per rimuovere oggetti, segui l'invito del tooltip quando hai
	l'oggetto in questione a fuoco.
]]; -- en:159abd06
L.DESC_RING_MENU = [[
	Un menù radiale che raccoglie pannelli comuni e azioni frequenti
	in un solo posto per un accesso rapido.

	Il menù è accessibile anche dal menù di gioco senza una
	scorciatoia separata, cambiando pagina.
]]; -- en:7ee244a1
L.DESC_RING_PET = [[
	Un menù radiale che ti permette di controllare il tuo compagno attuale.
]]; -- en:b1c4b5d3
L.DESC_RING_UTILITY = [[
	Un menù radiale dove puoi aggiungere oggetti, incantesimi, macro e
	cavalcature per cui non vuoi sacrificare spazio sulla barra delle azioni.

	Per usarlo, tieni premuta la scorciatoia, inclina lo stick nella direzione
	dell'oggetto che vuoi selezionare, poi rilascia la scorciatoia.

	Per aggiungere oggetti al menù, segui l'invito del cursore di interfaccia,
	oppure raccogli qualcosa con il cursore del mouse e premi la scorciatoia
	per rilasciarlo nel menù.

	Per rimuovere oggetti, segui l'invito del tooltip quando hai
	l'oggetto in questione a fuoco.

	Il menù radiale degli strumenti aggiunge automaticamente oggetti della missione e
	abilità temporanee non posizionate sulla tua barra delle azioni.
]]; -- en:de107e96
L.DESC_TARGETNEARESTENEMY = [[
	Alterna tra i bersagli nemici più vicini davanti a te.
	Senza un bersaglio corrente, verrà selezionato il nemico più centrale.
	Altrimenti scorrerà tra i bersagli più vicini.

	Tieni premuto per evidenziare bersagli prima di decidere
	di cambiare bersaglio.

	Raccomandato come scorciatoia secondaria di selezione del bersaglio,
	o come scorciatoia principale nel gioco casual o se
	la scansione del bersaglio richiede troppa precisione per essere comoda.

	Non raccomandato per spedizioni o altri scenari ad alta precisione.
]]; -- en:981bc29c
L.DESC_TARGETSCANENEMY = [[
	Scansiona nemici in un cono stretto davanti a te.
	Tieni premuto per evidenziare bersagli prima di decidere
	di cambiare bersaglio.

	Particolarmente utile per cambiare rapidamente bersagli
	in combattimento con alta precisione.

	La priorità del bersaglio è basata sulla mira, cioè il
	bersaglio più vicino al centro del cono verrà
	selezionato per primo. Questo può portare a dare priorità
	a un bersaglio distante rispetto a uno più vicino, se il bersaglio distante
	è più vicino al centro del cono.

	Raccomandata come scorciatoia principale di selezione del bersaglio per la maggior parte dei giocatori.
]]; -- en:2de05bb9
L.DESC_TARGET_ANY = [[Tieni premuto per mirare a qualsiasi unità con il reticolo, alleata o ostile. Rilasciando si prende di mira l'unità scelta dal reticolo.]]; -- en:80342d8d
L.DESC_SHORTCUTS = [[Finché è tenuto premuto, un gruppo di pulsanti porta altre assegnazioni, come pagina precedente e successiva della barra delle azioni, e una levetta regola lo zoom della telecamera. Il gruppo si sceglie nelle impostazioni.]]; -- en:96e70726
L.DESC_TARGETNEARESTFRIEND = [[Alterna tra i giocatori e i personaggi alleati vicino a te.]]; -- en:fe545284
L.DESC_TARGET_FRIENDLY = [[Tieni premuto per mirare alle unità alleate con il reticolo. Una pressione breve prende di mira l'alleato più vicino. Tenuto premuto insieme a Bersaglio ostile, apre le scorciatoie.]]; -- en:2a10707f
L.DESC_TARGET_HOSTILE = [[Tieni premuto per mirare alle unità ostili con il reticolo. Una pressione breve prende di mira il nemico più vicino. Tenuto premuto insieme a Bersaglio alleato, apre le scorciatoie.]]; -- en:a0bc0385
L.DESC_TOGGLEAUTORUN = [[
	La corsa automatica fa sì che il tuo personaggio continui a muoversi
	nella direzione in cui sta guardando senza alcun input da parte tua.

	La corsa automatica è utile per alleviare l'affaticamento del pollice durante
	lunghe fasi di movimento, o per liberare il pollice mentre ti muovi.
]]; -- en:9e97af4b
L.DESC_TOGGLEGAMEMENU = [[
	La scorciatoia menù gestisce tutte le funzionalità che si attivano premendo
	il tasto Esc su una tastiera. Gestisce azioni diverse in base allo
	stato attuale del gioco.

	Se ci sono azioni in corso relative a incantesimi o selezione del bersaglio,
	verranno annullate. Premere la scorciatoia con un bersaglio attivo
	lo cancellerà. Premere la scorciatoia durante il lancio di un incantesimo
	interromperà il lancio.

	La scorciatoia gestisce anche vari altri casi in base a ciò
	che è attualmente visualizzato sullo schermo. Ad esempio, se un pannello
	è aperto, come il libro degli incantesimi, la scorciatoia eseguirà
	l'azione necessaria per chiuderlo o nasconderlo.

	Se nessuno dei casi sopra si applica, il menù di gioco si aprirà o
	si chiuderà quando premuto.
]]; -- en:adfccfe4
L.DESC_TOOLBAR = [[
	Apre la barra degli strumenti della barra delle azioni, che contiene il micromenù,
	gli slot delle borse e le scorciatoie.
]]; -- en:6e06df6e
L.DEVICE_DESC_PLAYSTATION4 = [[
	Il controller PlayStation 4, noto anche come DualShock 4, è il gamepad della precedente generazione di Sony.

	È un gamepad ricco di funzionalità con touchpad, controlli di movimento e supporto per tutti i suoi pulsanti nel gioco.

	Per sfruttare tutte le funzionalità, potresti dover installare PlayStation Accessories (Windows).
]]; -- en:7bea4ad9
L.DEVICE_DESC_PLAYSTATION5 = [[
	Il controller PlayStation 5, noto anche come DualSense, è attualmente il miglior gamepad per World of Warcraft.

	È il gamepad più completo disponibile, con controlli di movimento, touchpad e, nel caso della variante Edge, palette posteriori native.
	Tutti i pulsanti del gamepad possono essere usati nel gioco.

	Per sfruttare tutte le funzionalità, potresti dover installare PlayStation Accessories (Windows).
]]; -- en:c5f15091
L.DEVICE_DESC_STEAMDECK = [[
	Le Steam Deck di solito eseguono World of Warcraft tramite Proton attraverso il client Steam.

	Quando giochi tramite Steam, il dispositivo dovrebbe usare un profilo di gioco che copra almeno un layout Xbox standard.

	Gamepad con touchpad mouse fornisce una buona base.

	Le Steam Deck non possono usare nativamente le loro palette in World of Warcraft.
	Le palette possono essere mappate tramite emulazione, o con tasti della tastiera nelle impostazioni di Steam Input.

	Il preset Steam Deck nel gioco può anche andare bene per altri computer portatili, grazie al layout di controllo simile.
]]; -- en:2a5e4173
L.DEVICE_DESC_SWITCHPRO = [[
	Il controller Nintendo Switch Pro ha un layout simile al controller Xbox, ma con etichette dei pulsanti invertite.

	Il controller Pro ha quattro pulsanti centrali, dandogli un leggero vantaggio rispetto a un controller Xbox standard.

	Il controller Nintendo Switch 2 Pro non può usare nativamente le sue palette o il pulsante C nel gioco.
	Con software esterno, come Steam o reWASD, possono essere mappati a tasti della tastiera, consentendone l'uso nel gioco.
]]; -- en:79260874
L.DEVICE_DESC_XBOX = [[
	Le varianti Xbox sono i gamepad più comuni e sono ben supportate da World of Warcraft.

	Il controller Xbox Elite non può usare nativamente le sue palette nel gioco, ma possono essere usate per simulare altri pulsanti del gamepad,
	tramite l'app Xbox Accessories (Windows).

	Con software esterno, come Steam o reWASD, le palette possono essere mappate a tasti della tastiera, consentendone l'uso nel gioco.

	Il pulsante centrale è riservato alla Xbox Guide e non può essere usato nel gioco.

	Consigliato anche per Steam Input, coerentemente con il controller Xbox 360 che emula.
]]; -- en:654501d3
L.EXPORT_DATA_TEXT = [[

|cFFFFFF00Esporta|r

Seleziona quali dati vuoi esportare. Una stringa verrà generata di seguito, che potrai incollare in un altro client o condividere con altri.

Usa %s per copiare la stringa.
]]; -- en:1741e6a6
L.IMPORT_DATA_TEXT = [[

|cFFFFFF00Importa|r

Incolla una stringa esportata di seguito, poi carica e seleziona i dati che vuoi importare. I dati importati sovrascriveranno i tuoi dati attuali quando applicabile.

Usa %s per copiare la stringa dalla fonte e %s per incollarla di seguito.
]]; -- en:145f78fb
L.IMPORT_FAILED_TEXT = [[

|cFFFFFF00Importa|r

Importazione fallita:
]]; -- en:a7555666
L.LINK_COPY = [[
	Collegamento a %s.

	Ctrl+A per selezionare e Ctrl+C per copiare.

	Incolla (Ctrl+V) il collegamento nel tuo browser web.
]]; -- en:3f396345
L.LINK_DISCORD_TEXT = [[
	La comunità dove puoi trovare supporto, discutere di gameplay, condividere idee e trovare giocatori affini.

	Clicca qui per unirti al server.
]]; -- en:e2f9740c
L.LINK_PATREON_TEXT = [[
	Lo sviluppo e la manutenzione di questo addon richiedono molto tempo e impegno,
	ma ConsolePort sarà sempre completamente gratuito.

	Diventa un sostenitore su Patreon per sbloccare il tuo badge Discord e, in cambio, sostenere il futuro del progetto.

	Clicca qui per diventare un patrono.
]]; -- en:3cc9532e
L.LINK_PAYPAL_TEXT = [[
	Le donazioni vengono reinvestite direttamente nello sviluppo e nella manutenzione dell'addon.

	Ogni contributo, grande o piccolo, è molto apprezzato.

	Clicca qui per donare tramite PayPal.
]]; -- en:28c6265a
L.PROMPT_MOUSE_BINDING_CHORD = [[
	%s è assegnato a %s: fa clic nel mondo. Agire come %s sull'interfaccia richiede un pulsante singolo, quindi è stato disattivato.

	Per scegliere un pulsante per l'interfaccia, vedi %s > %s > %s.
]]; -- en:6bd55d64
L.REMOVE_RING_TEXT = [[|cFFFFFF00Rimuovi %s|r
Sei sicuro di voler rimuovere il menù radiale?]]; -- en:1a461a1a
L.RING_MENU_DESC = [[Crea i tuoi menù radiali dove puoi aggiungere i tuoi oggetti, incantesimi, macro e cavalcature per cui non vuoi sacrificare spazio sulla barra delle azioni.

Per usarlo, tieni premuta la scorciatoia selezionata, inclina lo stick nella direzione dell'oggetto che vuoi selezionare e rilascia la scorciatoia.

Il menù radiale predefinito, il |CFF00FF00Menù radiale degli strumenti|r, ha proprietà speciali per facilitare le missioni e l'interazione con il mondo, e non è statico. Aggiungerà e rimuoverà automaticamente oggetti secondo necessità.

Se vuoi creare un menù radiale da usare nella tua rotazione e non solo per gli strumenti, è altamente consigliato usare un menù radiale personalizzato per questo scopo.]]; -- en:39d4577b
L.SLOT_NO_BINDING = [[
|cFFFFFF00Imposta scorciatoia|r

%s in %s non ha una scorciatoia assegnata.

Premi una combinazione di pulsanti per selezionare una nuova scorciatoia per questo slot.

]]; -- en:74326275
L.SLOT_SET_BINDING = [[
|cFFFFFF00Imposta scorciatoia|r

Premi una combinazione di pulsanti per selezionare una nuova scorciatoia per %s.

]]; -- en:d1933130
---------------------------------------------------------------
-- Literals
---------------------------------------------------------------
L['%d%%'] = '%d%%';
L['%s (%s)'] = '%s (%s)';
L['%s (+%d%%)'] = '%s (+%d%%)';
L['%s (account default)'] = "%s (predefinito dell'account)";
L['%s (chosen for this character)'] = '%s (scelto per questo personaggio)';
L['%s / %s'] = '%s / %s';
L['%s / %s (%d%%)'] = '%s / %s (%d%%)';
L['%s Button %d'] = '%s pulsante %d';
L['%s is off by default and has been switched off. Turn it on under Settings > Modules.'] = '%s è disattivato per impostazione predefinita ed è stato disattivato. Attivalo in Impostazioni > Moduli.';
L['%s remaining'] = '%s rimanente';
L['%s will be disabled the next time the interface is reloaded.'] = "%s verrà disattivato al prossimo ricaricamento dell'interfaccia.";
L['%s: %s'] = '%s: %s';
L['2D deadzone for camera that takes into account pitch and yaw movement together.'] = "Zona morta 2D per la telecamera che tiene conto sia del beccheggio che dell'imbardata insieme.";
L['2D deadzone for movement that takes into account X and Y movement together.'] = 'Zona morta 2D per il movimento che tiene conto del movimento X e Y insieme.';
L['A bar on the left carries your bindings. Each rule on it is a condition with a cable to a bar on the right.'] = 'Una barra a sinistra contiene le tue scorciatoie. Ogni regola su di essa è una condizione con un cavo verso una barra a destra.';
L['A button cluster for all modifiers of a single button.'] = 'Un cluster di pulsanti per tutti i modificatori di un singolo pulsante.';
L['A cluster bar with a toolbar below it, laid out horizontally.'] = 'Una barra cluster con una barra degli strumenti sotto, disposta orizzontalmente.';
L['A cluster bar with a toolbar below it.'] = 'Una barra cluster con una barra degli strumenti sotto.';
L['A condition is a macro conditional, and a custom condition takes any of them. Scan the code for the full list.'] = "Una condizione è un condizionale delle macro, e una condizione personalizzata accetta uno qualsiasi di essi. Scansiona il codice per l'elenco completo.";
L['A divider to separate elements.'] = 'Un divisore per separare elementi.';
L['A friendly soft target can be acquired while having an enemy hard target.'] = 'Un bersaglio flessibile amico può essere acquisito mentre si ha un bersaglio fisso nemico.';
L['A modifier combination with nothing bound does nothing, instead of falling back to the unmodified button.'] = 'Una combinazione di modificatore senza assegnazione non fa nulla, invece di ricadere sul pulsante non modificato.';
L['A regular action bar.'] = 'Una normale barra delle azioni.';
L['A ring of buttons for pet commands.'] = 'Un menù radiale di pulsanti per i comandi del compagno.';
L['A rule applies to the buttons ConsolePort shows on its action bars.'] = 'Una regola si applica ai pulsanti che ConsolePort mostra sulle sue barre delle azioni.';
L['A texture or atlas with conditional file, size, color and scale.'] = 'Una texture o un atlante con file, dimensione, colore e scala condizionali.';
L['About'] = 'Informazioni';
L['Acceleration of cursor per second as it continues to move.'] = 'Accelerazione del cursore al secondo mentre continua a muoversi.';
L['Accent Color'] = 'Colore di accento';
L['Accept Button'] = 'Pulsante Accetta';
L['Action'] = 'Azione';
L['Action Bar'] = 'Barra delle azioni';
L['Action Bar Configuration'] = 'Configurazione barra delle azioni';
L['Action bar is scaled separately.'] = 'La barra delle azioni viene ridimensionata separatamente.';
L['Action Bar Loadout'] = 'Loadout barra delle azioni';
L['Action Bar Loadout (Deprecated)'] = 'Loadout barra delle azioni (obsoleto)';
L['Action Bar Paging'] = 'Paginazione delle barre delle azioni';
L['Action Bar Presets'] = 'Preset barra delle azioni';
L['Action Bar Setup'] = 'Configurazione barra delle azioni';
L['Action Button'] = 'Pulsante azione';
L['Action Button Group'] = 'Gruppo pulsanti azione';
L['Action Page'] = 'Pagina azione';
L['Action Page Condition'] = 'Condizione pagina azione';
L['Action Page Response'] = 'Risposta pagina azione';
L['Activate targeting components only while their bindings are in use.'] = 'Attiva i componenti di selezione solo mentre le loro scorciatoie sono in uso.';
L['Active Color'] = 'Colore attivo';
L['Active Device'] = 'Dispositivo attivo';
L['Add a new element to your loadout.'] = 'Aggiungi un nuovo elemento al tuo loadout.';
L['Add condition'] = 'Aggiungi condizione';
L['Add Key'] = 'Aggiungi tasto';
L['Add Layer'] = 'Aggiungi livello';
L['Add Row'] = 'Aggiungi riga';
L['Add slot range'] = 'Aggiungi intervallo di slot';
L['Add the interact binding to the interact tooltip.'] = 'Aggiunge il tasto di interazione al tooltip di interazione.';
L['Add to %s'] = 'Aggiungi a %s';
L['Add, remove or reset a frame from cursor stack.'] = 'Aggiungi, rimuovi o ripristina un riquadro dalla pila del cursore.';
L['Affects both mouse and gamepad.'] = 'Influenza sia mouse che gamepad.';
L['Aim With Reticle'] = 'Mira con reticolo';
L['Alignment'] = 'Allineamento';
L['Alignment of the counter text on buttons.'] = 'Allineamento del testo del contatore sui pulsanti.';
L['Alignment of the hotkey text on buttons.'] = 'Allineamento del testo della scorciatoia sui pulsanti.';
L['Alignment of the macro text on buttons.'] = 'Allineamento del testo della macro sui pulsanti.';
L['All characters'] = 'Tutti i personaggi';
L['All combines all connected devices into one.'] = '«Tutti» combina tutti i dispositivi connessi in uno.';
L['Allow binding discrete radial stick inputs.'] = "Consenti l'assegnazione di input radiali discreti dello stick.";
L['Allow binding multiple combos to the same binding.'] = "Consenti l'assegnazione di più combo alla stessa scorciatoia.";
L['Allow Binding Overlap'] = 'Consenti sovrapposizione scorciatoie';
L['Allow casting on mouseover targets, when enabled in the game options.'] = 'Consente di lanciare incantesimi sul bersaglio sotto il cursore, se attivato nelle opzioni di gioco.';
L['Allow cursor to interact with and show preference for group loot frames.'] = 'Consenti al cursore di interagire e dare priorità ai riquadri del bottino di gruppo.';
L['Allow cursor to interact with and show preference for popups and static dialogs.'] = 'Consenti al cursore di interagire e dare priorità a popup e finestre di dialogo statiche.';
L['Allow cursor to interact with the entire interface, not only panels.'] = "Consenti al cursore di interagire con l'intera interfaccia, non solo con i pannelli.";
L['Allow Radial Bindings'] = 'Consenti scorciatoie radiali';
L['Allows the use of the touchpad to control cursor movement.'] = "Consente l'uso del touchpad per controllare il movimento del cursore.";
L['Alphabet to use for dictionary suggestions and word processing.'] = 'Alfabeto da usare per suggerimenti del dizionario ed elaborazione delle parole.';
L['Alt held'] = 'Alt premuto';
L['Always keep cursor centered and visible when controlling camera.'] = 'Mantieni sempre il cursore centrato e visibile quando controlli la telecamera.';
L['Always Show'] = 'Mostra sempre';
L['Always Show All Buttons'] = 'Mostra sempre tutti i pulsanti';
L['Always Show Cursor'] = 'Mostra sempre il cursore';
L['Always show nameplate for soft enemy target.'] = 'Mostra sempre la targhetta per il bersaglio flessibile nemico.';
L['Always show nameplate for soft friendly target.'] = 'Mostra sempre la targhetta per il bersaglio flessibile amico.';
L['An action button in a group.'] = 'Un pulsante azione in un gruppo.';
L['Analog Movement'] = 'Movimento analogico';
L['Anchor'] = 'Ancoraggio';
L['Anchor point of parent to pair with.'] = 'Punto di ancoraggio del genitore con cui accoppiarsi.';
L['Anchor point of the counter text on buttons.'] = 'Punto di ancoraggio del testo del contatore sui pulsanti.';
L['Anchor point of the hotkey icon on group buttons.'] = "Punto di ancoraggio dell'icona della scorciatoia sui pulsanti del gruppo.";
L['Anchor point of the hotkey text on buttons.'] = 'Punto di ancoraggio del testo della scorciatoia sui pulsanti.';
L['Anchor point of the macro text on buttons.'] = 'Punto di ancoraggio del testo della macro sui pulsanti.';
L['Anchor point to attach.'] = 'Punto di ancoraggio a cui agganciare.';
L['Appearance'] = 'Aspetto';
L['Apply default settings to the current category or all settings.'] = 'Applica le impostazioni predefinite alla categoria corrente o a tutte le impostazioni.';
L['Arc Allowance'] = 'Tolleranza arco';
L['Are you sure you want to delete %s from %s?'] = 'Sei sicuro di voler eliminare %s da %s?';
L['Are you sure you want to overwrite %s with %s?'] = 'Sei sicuro di voler sovrascrivere %s con %s?';
L['Are you sure you want to regenerate the keyboard dictionary? You will lose all custom phrases.'] = 'Sei sicuro di voler rigenerare il dizionario della tastiera? Perderai tutte le frasi personalizzate.';
L['Are you sure you want to reset all device profiles?'] = 'Sei sicuro di voler ripristinare tutti i profili dei dispositivi?';
L['Are you sure you want to reset the keyboard grid layout?'] = 'Vuoi davvero ripristinare la disposizione a griglia della tastiera?';
L['Are you sure you want to reset the keyboard layout?'] = 'Sei sicuro di voler ripristinare il layout della tastiera?';
L['Are you sure you want to reset your device profile?'] = 'Sei sicuro di voler ripristinare il tuo profilo del dispositivo?';
L['Are you sure you want to wipe the keyboard dictionary? It currently contains %d words.'] = 'Sei sicuro di voler cancellare il dizionario della tastiera? Attualmente contiene %d parole.';
L['Area where the interact key can find a suitable target.'] = 'Area in cui il tasto di interazione può trovare un bersaglio adatto.';
L['Art'] = 'Grafica';
L['Artifact Power'] = 'Potere dell\'artefatto';
L['Artwork flavor.'] = "Variante dell'artwork.";
L['Artwork for the interface.'] = "Artwork per l'interfaccia.";
L['Artwork style.'] = "Stile dell'artwork.";
L['Assign or clear bindings for this set.'] = 'Assegna o cancella scorciatoie per questo set.';
L['Assist Mode'] = 'Modalità assistenza';
L['Attach the enemy, friendly, aiming and reticle tooltips to the name plate of the unit, when it has one.'] = "Aggancia i tooltip di nemico, alleato, mira e reticolo alla targhetta dell'unità, se ne ha una.";
L['Attach the interact tooltip to the name plate of the unit, when it has one.'] = "Aggancia il tooltip di interazione alla targhetta dell'unità, se ne ha una.";
L['Auto-adjusts your camera, allowing you to control movement with a single stick.'] = 'Regola automaticamente la tua telecamera, permettendoti di controllare il movimento con un solo stick.';
L['Auto-Sell Gear Level Limit'] = 'Limite livello equipaggiamento per vendita automatica';
L['Auto-Sell Junk'] = 'Vendi automaticamente la spazzatura';
L['Auto-set target to match soft target.'] = 'Imposta automaticamente il bersaglio per corrispondere al bersaglio flessibile.';
L['Automatic Binding Backups'] = 'Backup automatici delle scorciatoie';
L['Automatic Cursor Timeout'] = 'Timeout automatico del cursore';
L['Automatically add tracked quest items and extra spells to main utility ring.'] = 'Aggiungi automaticamente oggetti di missione tracciati e incantesimi extra al menù radiale degli strumenti principale.';
L['Automatically backup your bindings when you change them, for import and export.'] = 'Esegui il backup automatico delle scorciatoie quando le modifichi, per importare ed esportare.';
L['Automatically Bind Extra Items'] = 'Associa automaticamente oggetti extra';
L['Automatically Control Cursor Pickups'] = 'Controlla automaticamente le prese del cursore';
L['Automatically control cursor when picking up items.'] = 'Controlla automaticamente il cursore quando raccogli oggetti.';
L['Automatically disabled if an inactive component is clicked from a macro.'] = 'Disabilitato automaticamente se un componente inattivo viene cliccato da una macro.';
L['Automatically sell junk when interacting with a merchant.'] = 'Vendi automaticamente la spazzatura quando interagisci con un mercante.';
L['Axis Interpretation'] = 'Interpretazione asse';
L['Azerite'] = 'Azerite';
L['Bag controls on the toolbar.'] = 'Controlli delle borse sulla barra degli strumenti.';
L['Bags'] = 'Borse';
L['Balance'] = 'Equilibrio';
L['Battery Level'] = 'Livello batteria';
L['Behavior'] = 'Comportamento';
L['Bind Cursor Items'] = 'Assegna oggetti del cursore';
L['Binding Catch Timeframe'] = 'Finestra di cattura scorciatoia';
L['Blend Mode'] = 'Modalità di fusione';
L['Blend mode of the artwork.'] = "Modalità di fusione dell'artwork.";
L['Blizzard Bars'] = 'Barre Blizzard';
L['Blizzard_Collections'] = 'Blizzard_Collections';
L['Blizzard_DelvesCompanionConfiguration'] = 'Blizzard_DelvesCompanionConfiguration';
L['Blizzard_EditMode'] = 'Blizzard_EditMode';
L['Blizzard_HelpPlate'] = 'Blizzard_HelpPlate';
L['Blizzard_HouseEditor'] = 'Blizzard_HouseEditor';
L['Blizzard_HousingTemplates'] = 'Blizzard_HousingTemplates';
L['Blizzard_MapCanvas'] = 'Blizzard_MapCanvas';
L['Blizzard_PlayerSpells'] = 'Blizzard_PlayerSpells';
L['Blizzard_PVPMatch'] = 'Blizzard_PVPMatch';
L['Blizzard_SharedMapDataProviders'] = 'Blizzard_SharedMapDataProviders';
L['Bluetooth'] = 'Bluetooth';
L['Border Vertex Color'] = 'Colore vertice del bordo';
L['Bottom Bar Text Format'] = 'Formato del testo della barra inferiore';
L['Bottom Bar Text Visibility'] = 'Visibilità del testo della barra inferiore';
L['Breadth'] = 'Larghezza';
L['Breadth of the divider.'] = 'Larghezza del divisore.';
L['Button %d'] = 'Pulsante %d';
L['Button Set'] = 'Set di pulsanti';
L['Button that emulates '] = 'Pulsante che emula ';
L['Button that emulates the '] = 'Pulsante che emula il ';
L['Button to cancel or exit the quick menu.'] = 'Pulsante per annullare o uscire dal menù rapido.';
L['Button to handle cancel actions, such as exiting menus.'] = 'Pulsante per gestire azioni di annullamento, come uscire dai menù.';
L['Button to handle contextual actions, such as adding items to the utility ring or passing on loot.'] = 'Pulsante per gestire azioni contestuali, come aggiungere oggetti al menù radiale degli strumenti o passare sul bottino.';
L['Button to handle contextual actions, such as adding items to the utility ring.'] = 'Pulsante per gestire azioni contestuali, come aggiungere oggetti al menù radiale degli strumenti.';
L['Button to insert suggested word.'] = 'Pulsante per inserire la parola suggerita.';
L['Button to move the cursor down.'] = 'Pulsante per muovere il cursore in basso.';
L['Button to move the cursor left.'] = 'Pulsante per muovere il cursore a sinistra.';
L['Button to move the cursor right.'] = 'Pulsante per muovere il cursore a destra.';
L['Button to move the cursor up.'] = 'Pulsante per muovere il cursore in alto.';
L['Button to replicate left click. This is the primary interface action.'] = "Pulsante per replicare il click sinistro. Questa è l'azione principale dell'interfaccia.";
L['Button to replicate right click. This is the secondary interface action.'] = "Pulsante per replicare il click destro. Questa è l'azione secondaria dell'interfaccia.";
L['Button to select next suggested word.'] = 'Pulsante per selezionare la parola suggerita successiva.';
L['Button to select previous suggested word.'] = 'Pulsante per selezionare la parola suggerita precedente.';
L['Button to switch to the next keyboard layer.'] = 'Pulsante per passare al livello successivo della tastiera.';
L['Button to type the selected key.'] = 'Pulsante per digitare il tasto selezionato.';
L['Button to use for combo hotkey 1.'] = 'Pulsante da usare per la combo scorciatoia 1.';
L['Button to use for combo hotkey 2.'] = 'Pulsante da usare per la combo scorciatoia 2.';
L['Button to use for combo hotkey 3.'] = 'Pulsante da usare per la combo scorciatoia 3.';
L['Button to use for combo hotkey 4.'] = 'Pulsante da usare per la combo scorciatoia 4.';
L['Button to use for combo hotkey 5.'] = 'Pulsante da usare per la combo scorciatoia 5.';
L['Button to use for combo hotkey 6.'] = 'Pulsante da usare per la combo scorciatoia 6.';
L['Button to use for combo hotkey 7.'] = 'Pulsante da usare per la combo scorciatoia 7.';
L['Button to use for combo hotkey 8.'] = 'Pulsante da usare per la combo scorciatoia 8.';
L['Button to use to erase characters.'] = 'Pulsante da usare per cancellare caratteri.';
L['Button to use to move the cursor leftwards.'] = 'Pulsante da usare per muovere il cursore verso sinistra.';
L['Button to use to move the cursor rightwards.'] = 'Pulsante da usare per muovere il cursore verso destra.';
L['Button to use to trigger the enter command.'] = 'Pulsante da usare per attivare il comando Invio.';
L['Button to use to trigger the escape command.'] = 'Pulsante da usare per attivare il comando Esc.';
L['Button to use to trigger the space command.'] = 'Pulsante da usare per attivare il comando Spazio.';
L['Button used to close a ring without using anything. The game menu key also closes the ring.'] = 'Pulsante che chiude un anello senza usare nulla. Anche il tasto del menu di gioco chiude l\'anello.';
L['Button used to confirm a selected item from a ring.'] = 'Pulsante usato per confermare un oggetto selezionato da un menù radiale.';
L['Button used to remove a selected item from an editable ring.'] = 'Pulsante usato per rimuovere un oggetto selezionato da un menù radiale modificabile.';
L['Button |cFF00FFFF%s|r'] = 'Pulsante |cFF00FFFF%s|r';
L['Buttons'] = 'Pulsanti';
L['Buttons emulating modifiers will instead trigger bindings when pressed and released within the time span.'] = 'I pulsanti che emulano modificatori attiveranno invece scorciatoie quando premuti e rilasciati entro il tempo previsto.';
L['Buttons in the cluster bar.'] = 'Pulsanti nella barra cluster.';
L['Buttons in the group.'] = 'Pulsanti nel gruppo.';
L['By default, shows modifiers on mouseover and on cooldown.'] = 'Per impostazione predefinita, mostra i modificatori al passaggio del mouse e durante il tempo di recupero.';
L['Cable in hand: %s. Drop it on a bar to plug it in.'] = 'Cavo in mano: %s. Rilascialo su una barra per collegarlo.';
L['Camera 2D Deadzone'] = 'Zona morta 2D telecamera';
L['Camera Look'] = 'Sguardo telecamera';
L['Camera Look is a temporary turn of the camera based on the current analog input.'] = "Lo sguardo telecamera è una rotazione temporanea della telecamera basata sull'input analogico corrente.";
L['Camera Pitch Axis'] = 'Asse beccheggio telecamera';
L['Camera Pitch Speed'] = 'Velocità beccheggio telecamera';
L['Camera Pitch-Only Deadzone'] = 'Zona morta solo-beccheggio telecamera';
L['Camera speed for pitch - moving up/down.'] = 'Velocità telecamera per il beccheggio — muovere su/giù.';
L['Camera speed for yaw - turning left/right.'] = "Velocità telecamera per l'imbardata — ruotare sinistra/destra.";
L['Camera Yaw Axis'] = 'Asse imbardata telecamera';
L['Camera Yaw Speed'] = 'Velocità imbardata telecamera';
L['Camera Yaw-Only Deadzone'] = 'Zona morta solo-imbardata telecamera';
L['Cancel Button'] = 'Pulsante Annulla';
L['Cannot open configuration menu in combat.'] = 'Impossibile aprire il menù di configurazione in combattimento.';
L['Cannot swap bags in combat.'] = 'Impossibile cambiare borse in combattimento.';
L['Casting Bar'] = 'Barra di lancio';
L['Casting this spell without an assistable target opens the ring to pick the target.'] = 'Lanciare questo incantesimo senza un bersaglio assistibile apre il menù radiale per scegliere il bersaglio.';
L['Center Gap'] = 'Spazio centrale';
L['Center gap, as fraction of overall crosshair size.'] = 'Spazio centrale, come frazione della dimensione totale del mirino.';
L['Change before touchpad moves the cursor.'] = 'Soglia prima che il touchpad muova il cursore.';
L['Change bluetooth state for active device.'] = 'Cambia lo stato Bluetooth per il dispositivo attivo.';
L['Change or print a value from the active device configuration.'] = 'Cambia o stampa un valore dalla configurazione del dispositivo attivo.';
L['Character Specific'] = 'Specifico per il personaggio';
L['Charging'] = 'In carica';
L['Choose'] = 'Scegli';
L['Choose a negative value to invert the axis.'] = "Scegli un valore negativo per invertire l'asse.";
L['Choose what the bottom or only watch bar text displays.'] = 'Scegli cosa mostra il testo della barra di monitoraggio inferiore o unica.';
L['Choose what the top watch bar text displays.'] = 'Scegli cosa mostra il testo della barra di monitoraggio superiore.';
L['Choose when to show text on the bottom or only watch bar.'] = 'Scegli quando mostrare il testo sulla barra di monitoraggio inferiore o unica.';
L['Choose when to show text on the top watch bar.'] = 'Scegli quando mostrare il testo sulla barra di monitoraggio superiore.';
L['Class Bar'] = 'Barra di classe';
L['Class Colored Health'] = 'Salute colorata per classe';
L['Clear all items from this set.'] = 'Svuota tutti gli oggetti da questo set.';
L['Clear Binding'] = 'Cancella scorciatoia';
L['Clear configured gamepad bindings and reload interface.'] = "Cancella le scorciatoie del gamepad configurate e ricarica l'interfaccia.";
L['Clear Focus Deadzone'] = 'Zona morta per cancellare il focus';
L['Clear Focus Mode'] = 'Modalità di cancellazione focus';
L['Clear Focus Time'] = 'Tempo di cancellazione focus';
L['Clear Slot'] = 'Svuota slot';
L['Clear slot or binding'] = 'Svuota slot o scorciatoia';
L['Click here to reset your device profile.'] = 'Clicca qui per ripristinare il tuo profilo del dispositivo.';
L['Click on Down'] = 'Click alla pressione';
L['Click Override Button'] = 'Pulsante sostituzione click';
L['Click Override Condition'] = 'Condizione sostituzione click';
L['Click to close.'] = 'Clicca per chiudere.';
L['Click to equip this bag in the slot.'] = 'Clicca per equipaggiare questa borsa nello slot.';
L['Click to open.'] = 'Clicca per aprire.';
L['Cluster Action Bar'] = 'Barra delle azioni cluster';
L['Cluster Handle'] = 'Maniglia cluster';
L['Cluster Modifier Toggle'] = 'Alterna modificatore cluster';
L['Clusters'] = 'Cluster';
L['Color'] = 'Colore';
L['Color accent of radial menu items.'] = 'Accento colore degli elementi del menù radiale.';
L['Color and opacity of the empty portion of the watch bars.'] = 'Colore e opacità della parte vuota delle barre di monitoraggio.';
L['Color of a partially selected slice.'] = 'Colore di una fetta parzialmente selezionata.';
L['Color of the active slice.'] = 'Colore della fetta attiva.';
L['Color of the cooldown swipe effect on buttons.'] = "Colore dell'effetto di scorrimento del tempo di recupero sui pulsanti.";
L['Color of the counter text on buttons.'] = 'Colore del testo del contatore sui pulsanti.';
L['Color of the divider.'] = 'Colore del divisore.';
L['Color of the hotkey text on buttons.'] = 'Colore del testo della scorciatoia sui pulsanti.';
L['Color of the macro text on buttons.'] = 'Colore del testo della macro sui pulsanti.';
L['Color of the main XP bar.'] = 'Colore della barra XP principale.';
L['Color of the mana indicator on buttons.'] = "Colore dell'indicatore di mana sui pulsanti.";
L['Color of the range indicator on buttons.'] = "Colore dell'indicatore di portata sui pulsanti.";
L['Color of the reticle and the aim indicator.'] = "Colore del reticolo e dell'indicatore di mira.";
L['Color of the sticky selection slice.'] = 'Colore della fetta di selezione fissa.';
L['Color of the vertices on the border of buttons.'] = 'Colore dei vertici sul bordo dei pulsanti.';
L['Color the health bars in the target ring by class.'] = 'Colora le barre della salute nel menù radiale bersaglio in base alla classe.';
L['Color tint for combo hotkey 1.'] = 'Tinta colore per la combo scorciatoia 1.';
L['Color tint for combo hotkey 2.'] = 'Tinta colore per la combo scorciatoia 2.';
L['Color tint for combo hotkey 3.'] = 'Tinta colore per la combo scorciatoia 3.';
L['Color tint for combo hotkey 4.'] = 'Tinta colore per la combo scorciatoia 4.';
L['Color tint for combo hotkey 5.'] = 'Tinta colore per la combo scorciatoia 5.';
L['Color tint for combo hotkey 6.'] = 'Tinta colore per la combo scorciatoia 6.';
L['Color tint for combo hotkey 7.'] = 'Tinta colore per la combo scorciatoia 7.';
L['Color tint for combo hotkey 8.'] = 'Tinta colore per la combo scorciatoia 8.';
L['Colors are written as AARRGGBB in hexadecimal.'] = 'I colori sono scritti in esadecimale come AARRGGBB.';
L['Combat bar'] = 'Barra di combattimento';
L['Combination to show, written with the same shorthand as a modifier driver.'] = 'Combinazione da mostrare, scritta con la stessa abbreviazione di un driver di modificatore.';
L['Combine with '] = 'Combina con ';
L['Combine with use on demand for full cursor control.'] = 'Combina con «usa su richiesta» per il pieno controllo del cursore.';
L['Combined Input Overlap Time'] = 'Tempo di sovrapposizione input combinato';
L['Combo Button 1'] = 'Pulsante combo 1';
L['Combo Button 2'] = 'Pulsante combo 2';
L['Combo Button 3'] = 'Pulsante combo 3';
L['Combo Button 4'] = 'Pulsante combo 4';
L['Combo Button 5'] = 'Pulsante combo 5';
L['Combo Button 6'] = 'Pulsante combo 6';
L['Combo Button 7'] = 'Pulsante combo 7';
L['Combo Button 8'] = 'Pulsante combo 8';
L['Combo Color 1'] = 'Colore combo 1';
L['Combo Color 2'] = 'Colore combo 2';
L['Combo Color 3'] = 'Colore combo 3';
L['Combo Color 4'] = 'Colore combo 4';
L['Combo Color 5'] = 'Colore combo 5';
L['Combo Color 6'] = 'Colore combo 6';
L['Combo Color 7'] = 'Colore combo 7';
L['Combo Color 8'] = 'Colore combo 8';
L['Comma-separated list of container frames to scan for unit frames and action buttons.'] = 'Elenco di frame contenitori, separati da virgole, da analizzare in cerca di frame unità e pulsanti azione.';
L['Command Modifier'] = 'Modificatore di comando';
L['Command the key runs instead of typing text.'] = 'Comando eseguito dal tasto invece di digitare testo.';
L['Common'] = 'Comuni';
L['Configure the casting bar.'] = 'Configura la barra di lancio.';
L['Configure the class related bar.'] = 'Configura la barra correlata alla classe.';
L['Connect your controller.'] = 'Connetti il tuo controller.';
L['Connected device(s):'] = 'Dispositivo/i connesso/i:';
L['ConsolePort'] = 'ConsolePort';
L['ConsolePort_Menu'] = 'ConsolePort_Menu';
L['Context Button'] = 'Pulsante contesto';
L['Controls the cutoff range where an interactable target or object can be found.'] = "Controlla l'intervallo di taglio in cui può essere trovato un bersaglio od oggetto interagibile.";
L['Controls when your character starts running. Expressed as a fraction of your total movement stick radius.'] = 'Controlla quando il tuo personaggio inizia a correre. Espresso come frazione del raggio totale dello stick di movimento.';
L['Copy'] = 'Copia';
L['Copy %s from %s:'] = 'Copia %s da %s:';
L['Copy this element to a new name.'] = 'Copia questo elemento con un nuovo nome.';
L['Correlation between stick position and pie selection.'] = 'Correlazione tra posizione dello stick e selezione nella ruota.';
L['Could not identify the macro in action slot %d; it will be left out of the export.'] = "Impossibile identificare la macro nello slot azione %d; verrà esclusa dall'esportazione.";
L['Create Binding Preset'] = 'Crea preset scorciatoie';
L['Critical'] = 'Critico';
L['Critical, Low, Medium, High, Wired/Charging, or Unknown/Disconnected.'] = 'Critico, Basso, Medio, Alto, Cablato/In carica, o Sconosciuto/Disconnesso.';
L['Crossbar: Minimal'] = 'Crossbar: Minimale';
L['Crossbar: Triggers'] = 'Crossbar: Grilletti';
L['Crossbar: Triple'] = 'Crossbar: Triplo';
L['Crosshair'] = 'Mirino';
L['Crosshair: four lines around a gap. Reticle: a small dot.'] = 'Mirino: quattro linee attorno a uno spazio. Reticolo: un piccolo punto.';
L['Ctrl held'] = 'Ctrl premuto';
L['Current/Max'] = 'Attuale/Max';
L['Cursor Acceleration'] = 'Accelerazione cursore';
L['Cursor acceleration for touchpad control.'] = 'Accelerazione cursore per controllo touchpad.';
L['Cursor appears on demand, instead of in response to a panel showing up.'] = 'Il cursore appare su richiesta, invece che in risposta alla comparsa di un pannello.';
L['Cursor hides when you start moving, if free of obstacles.'] = 'Il cursore si nasconde quando inizi a muoverti, se non ci sono ostacoli.';
L['Cursor Max Speed'] = 'Velocità massima cursore';
L['Cursor Move Threshold'] = 'Soglia movimento cursore';
L['Cursor Speed'] = 'Velocità cursore';
L['Cursor speed for touchpad control.'] = 'Velocità cursore per controllo touchpad.';
L['Cursor Start Speed'] = 'Velocità iniziale cursore';
L['Custom %d-%d'] = 'Personalizzato %d-%d';
L['Custom color to use for the touchpad LED.'] = 'Colore personalizzato da usare per il LED del touchpad.';
L['Custom condition'] = 'Condizione personalizzata';
L['Cyan'] = 'Ciano';
L['Deadzone for simple point-to-select rings.'] = 'Zona morta per menù radiali punta-e-seleziona semplici.';
L['Deadzone to clear focus after intercepting stick input.'] = "Zona morta per cancellare il focus dopo aver intercettato l'input dello stick.";
L['Decrease'] = 'Diminuisci';
L['Decrease lightness'] = 'Diminuisci luminosità';
L['Decrease opacity'] = 'Diminuisci opacità';
L['Default Action'] = 'Azione predefinita';
L['Default to '] = 'Predefinito su ';
L['Delay before reactivating interface cursor after leaving combat, in seconds.'] = 'Ritardo prima di riattivare il cursore di interfaccia dopo aver lasciato il combattimento, in secondi.';
L['Delay before starting to adjust angle when camera control is idle, in seconds.'] = "Ritardo prima di iniziare a regolare l'angolo quando il controllo della telecamera è inattivo, in secondi.";
L['Delay is doubled if you are dead.'] = 'Il ritardo viene raddoppiato se sei morto.';
L['Delay until a movement is repeated, when holding down a direction, in seconds.'] = 'Ritardo finché un movimento viene ripetuto, quando si tiene una direzione, in secondi.';
L['Delay until the first movement is repeated, when holding down a direction, in seconds.'] = 'Ritardo finché il primo movimento viene ripetuto, quando si tiene una direzione, in secondi.';
L['Delete Key'] = 'Elimina tasto';
L['Delete Layer'] = 'Elimina livello';
L['Delete layer %s?'] = 'Eliminare il livello %s?';
L['Delete Row'] = 'Elimina riga';
L['Delete the row holding the selected key?'] = 'Eliminare la riga che contiene il tasto selezionato?';
L['Delete the selected key?'] = 'Eliminare il tasto selezionato?';
L['Delete this element.'] = 'Elimina questo elemento.';
L['Depth'] = 'Profondità';
L['Depth of the divider.'] = 'Profondità del divisore.';
L['Designed for the directional pad followed by face buttons.'] = 'Pensato per la croce direzionale seguita dai pulsanti frontali.';
L['Designed for the directional pad without a modifier.'] = 'Pensato per la croce direzionale senza modificatore.';
L['Detected %d out of 8 possible sensors.'] = 'Rilevati %d sensori su 8 possibili.';
L['Detected %d valid button(s).'] = 'Rilevati %d pulsanti validi.';
L['Device Information'] = 'Informazioni dispositivo';
L['Device Mappings'] = 'Mappature dispositivo';
L['Device Profiles'] = 'Profili dispositivo';
L['Device Selection'] = 'Selezione dispositivo';
L['Device Settings'] = 'Impostazioni dispositivo';
L['Diamond Grid'] = 'Griglia a diamante';
L['Dictionary Match Alphabet'] = 'Alfabeto di corrispondenza dizionario';
L['Dictionary Match Pattern'] = 'Pattern di corrispondenza dizionario';
L['Direction'] = 'Direzione';
L['Direction for flyout buttons, such as portals, poisons, and pet utilities.'] = 'Direzione per pulsanti flyout, come portali, veleni e strumenti del compagno.';
L['Direction of the button cluster.'] = 'Direzione del cluster di pulsanti.';
L['Disable Drag and Drop'] = 'Disabilita trascina e rilascia';
L['Disable dragging and dropping abilities on action bars.'] = 'Disabilita trascina e rilascia delle abilità sulle barre delle azioni.';
L['Disable free-roaming mouse cursor when you jump.'] = 'Disabilita il cursore del mouse libero quando salti.';
L['Disable free-roaming mouse cursor when you use your sticks.'] = 'Disabilita il cursore del mouse libero quando usi gli stick.';
L['Disable Hotkey Rendering'] = 'Disabilita rendering scorciatoie';
L['Disable if your mouse cursor is invisible.'] = 'Disabilita se il cursore del mouse è invisibile.';
L['Disable repeated cursor movements - each click will only move the cursor once.'] = 'Disabilita movimenti ripetuti del cursore: ogni click muoverà il cursore solo una volta.';
L['Disable Repeated Movement'] = 'Disabilita movimento ripetuto';
L['Disable to use discrete legacy movement controls.'] = 'Disabilita per usare i controlli di movimento legacy discreti.';
L['Disable Wrapping'] = 'Disabilita avvolgimento';
L['Disables customization to hotkeys on regular action bars.'] = 'Disabilita la personalizzazione delle scorciatoie sulle barre delle azioni normali.';
L['Disabling this may cause worse performance with many panels open.'] = 'Disabilitare questo potrebbe causare prestazioni peggiori con molti pannelli aperti.';
L['Disconnected'] = 'Disconnesso';
L['Discord'] = 'Discord';
L['Disenchant'] = 'Disincanta';
L['Display icon next to the power level for the current active gamepad.'] = "Mostra l'icona accanto al livello di batteria per il gamepad attivo corrente.";
L['Display power level for the current active gamepad.'] = 'Mostra il livello di batteria per il gamepad attivo corrente.';
L['Display power level status text for the current active gamepad.'] = 'Mostra il testo dello stato del livello di batteria per il gamepad attivo corrente.';
L['Display the action bar grid when picking up a spell on the cursor.'] = 'Mostra la griglia della barra delle azioni quando raccogli un incantesimo sul cursore.';
L['Displays a briefing for newly acquired abilities.'] = 'Mostra un riepilogo per le abilità appena acquisite.';
L['Divider'] = 'Divisore';
L['Do you want to load settings for %s?'] = 'Vuoi caricare le impostazioni per %s?';
L['Does not affect actual ability to interact with the target, which may have a different range.'] = 'Non influisce sulla capacità effettiva di interagire con il bersaglio, che può avere una portata diversa.';
L['Donate via PayPal'] = 'Dona tramite PayPal';
L['Dot Size'] = 'Dimensione del punto';
L['Double Tap Modifier'] = 'Modificatore doppio tap';
L['Double Tap Timeframe'] = 'Finestra temporale doppio tap';
L['Doubled Bar'] = 'Barra doppia';
L['Drag the cable to another bar, or left click to pick it up.'] = "Trascina il cavo su un'altra barra, oppure fai clic sinistro per prenderlo.";
L['Drag the name to change the order. The first rule that applies wins.'] = "Trascina il nome per cambiare l'ordine. Vince la prima regola che si applica.";
L['Duration after using gamepad and mouse at the same time before switching to just one or the other, in milliseconds.'] = "Durata dopo aver usato gamepad e mouse contemporaneamente prima di passare a solo uno o l'altro, in millisecondi.";
L['Dynamic Pitch'] = 'Beccheggio dinamico';
L['Dynamic will use the button set that does not conflict with your '] = '«Dinamico» userà il set di pulsanti che non entra in conflitto con la tua ';
L['E.g. '] = 'Es. ';
L['Edit Binding'] = 'Modifica scorciatoia';
L['Edit Mode'] = 'Modalità modifica';
L['Edit Slot'] = 'Modifica slot';
L['Every layer needs at least one key.'] = 'Ogni livello ha bisogno di almeno un tasto.';
L['Export action bar paging'] = 'Esporta la paginazione delle barre delle azioni';
L['Filled by the game'] = 'Riempita dal gioco';
L['First slot of the new target. It covers %d slots from there.'] = 'Primo slot della nuova destinazione. Copre %d slot a partire da lì.';
L['Flying'] = 'In volo';
L['Friendly target'] = 'Bersaglio amichevole';
L['Gamepad Bar %d'] = 'Barra gamepad %d';
L['Gamepad Bars'] = 'Barre gamepad';
L['Gamepad Extra Bars'] = 'Barre gamepad extra';
L['Gap'] = 'Spazio';
L['Grid Position'] = 'Posizione della griglia';
L['Gyro Scale'] = 'Scala del giroscopio';
L['Has bindings'] = 'Ha scorciatoie';
L['Height of the key in rows.'] = 'Altezza del tasto in righe.';
L['Help'] = 'Aiuto';
L['Hostile target'] = 'Bersaglio ostile';
L['How far the gyro pointer travels for a given tilt.'] = 'Quanto si sposta il puntatore del giroscopio per una data inclinazione.';
L['In a group'] = 'In gruppo';
L['In combat'] = 'In combattimento';
L['Include the current action bar paging in the preset data.'] = "Includi l'attuale paginazione delle barre delle azioni nei dati del preset.";
L['Indoors'] = 'Al chiuso';
L['Key'] = 'Tasto';
L['Key %s failed: %s'] = 'Tasto %s non riuscito: %s';
L['Key %s has nothing to pick from right now.'] = 'Il tasto %s non ha nulla da scegliere al momento.';
L['Keyboard Bars'] = 'Barre tastiera';
L['Keyboard Grid Layout'] = 'Disposizione a griglia della tastiera';
L['Keyboard grid layout has been updated.'] = 'La disposizione a griglia della tastiera è stata aggiornata.';
L['Keyboard Labels'] = 'Etichette della tastiera';
L['Keyboard Layout'] = 'Disposizione della tastiera';
L['Keyboard Radial Layout'] = 'Disposizione radiale della tastiera';
L['Label'] = 'Etichetta';
L['Layer'] = 'Livello';
L['Layer: %s'] = 'Livello: %s';
L['Layers'] = 'Livelli';
L['Macro condition, without brackets. Example: combat,harm'] = 'Condizione macro, senza parentesi quadre. Esempio: combat,harm';
L['Modifier States'] = 'Stati dei modificatori';
L['Mounted'] = 'In sella';
L['Name of the layer, shown on keys that switch to it.'] = 'Nome del livello, mostrato sui tasti che passano ad esso.';
L['Next Layer'] = 'Livello successivo';
L['Out of combat'] = 'Fuori dal combattimento';
L['Outdoors'] = "All'aperto";
L['Override bar'] = 'Barra di sostituzione';
L['Page of %s'] = 'Pagina di %s';
L['Pick a condition on the empty jack of a bar, then click the bar to plug into. Drag a cable to move it, drag the name of a rule to change the order, and right click a jack to remove the rule.'] = "Scegli una condizione sulla presa vuota di una barra, poi fai clic sulla barra a cui collegarla. Trascina un cavo per spostarlo, trascina il nome di una regola per cambiare l'ordine e fai clic destro su una presa per rimuovere la regola.";
L['Pick when this bar shows another bar, then pick that bar.'] = "Scegli quando questa barra mostra un'altra barra, poi scegli quella barra.";
L['Pointer'] = 'Puntatore';
L['Possess bar'] = 'Barra di possessione';
L['Quick Bar %d'] = 'Barra rapida %d';
L['Quick Bars'] = 'Barre rapide';
L['Radial'] = 'Radiale';
L['Remove %s and every rule that pages to it?'] = 'Rimuovere %s e ogni regola che vi passa?';
L['Remove every paging rule of %s?'] = 'Rimuovere tutte le regole di paginazione di %s?';
L['Remove the rule %s from %s?'] = 'Rimuovere la regola %s da %s?';
L['Reset'] = 'Ripristina';
L['Reset action bar paging to the defaults? Every paging rule you made is removed.'] = 'Ripristinare la paginazione delle barre delle azioni ai valori predefiniti? Ogni regola di paginazione che hai creato viene rimossa.';
L['Reset the keyboard to the default layout. Nothing is written until you save.'] = 'Ripristina la tastiera alla disposizione predefinita. Nulla viene scritto finché non salvi.';
L['Reset the keyboard to the default layout?'] = 'Ripristinare la tastiera alla disposizione predefinita?';
L['Restore Default'] = 'Ripristina predefinito';
L['Right click to remove the rule.'] = 'Clic destro per rimuovere la regola.';
L['Save the layouts and close the editor.'] = "Salva le disposizioni e chiude l'editor.";
L['Screen position of the grid keyboard. Drag the keyboard frame by its border to move it.'] = 'Posizione sullo schermo della tastiera a griglia. Trascina la cornice della tastiera dal bordo per spostarla.';
L['Select a free bar to give it bindings and paging rules.'] = 'Seleziona una barra libera per darle scorciatoie e regole di paginazione.';
L['Several bars page to this bar. Bindings are set on those bars.'] = 'Più barre passano a questa barra. Le scorciatoie si impostano su quelle barre.';
L['Shift held'] = 'Maiusc premuto';
L['Slots %s'] = 'Slot %s';
L['Set %d'] = 'Set %d';
L['Slots %s, set %d'] = 'Slot %s, set %d';
L['Stance/Form %d'] = 'Postura/Forma %d';
L['Stances and Forms'] = 'Posture e forme';
L['Stealth bar'] = 'Barra di furtività';
L['Stealthed'] = 'In furtività';
L['Sticks'] = 'Levette';
L['Swimming'] = 'A nuoto';
L['Temporary shapeshift'] = 'Mutaforma temporaneo';
L['The game blocked that input here. Your text was kept.'] = "Il gioco ha bloccato quell'input qui. Il tuo testo è stato conservato.";
L['Type Key'] = 'Digita tasto';
L['What the binding does when no hotkey prompt is selected.'] = 'Cosa fa l\'assegnazione quando nessun tasto rapido è selezionato.';
L['empty'] = 'vuota';
L['Emulate '] = 'Emula ';
L['Emulate P1 '] = 'Emula P1 ';
L['Emulate P2 '] = 'Emula P2 ';
L['Emulate P3 '] = 'Emula P3 ';
L['Emulate P4 '] = 'Emula P4 ';
L['Enable'] = 'Abilita';
L['Enable all modifier states for the cluster, including unmapped modifiers.'] = 'Abilita tutti gli stati del modificatore per il cluster, inclusi i modificatori non mappati.';
L['Enable Animation'] = 'Abilita animazione';
L['Enable casting bar ownership.'] = 'Abilita proprietà della barra di lancio.';
L['Enable class bar ownership.'] = 'Abilita proprietà della barra di classe.';
L['Enable Cooldown Numbers'] = 'Abilita numeri tempo di recupero';
L['Enable Group Loot'] = 'Abilita bottino di gruppo';
L['Enable Interact Key'] = 'Abilita tasto interazione';
L['Enable interact key to interact with objects and creatures in the game world.'] = 'Abilita il tasto di interazione per interagire con oggetti e creature nel mondo di gioco.';
L['Enable Lazy Loading'] = 'Abilita caricamento differito';
L['Enable Mouse Handling'] = 'Abilita gestione mouse';
L['Enable Player Interact'] = 'Abilita interazione con giocatore';
L['Enable Popups'] = 'Abilita popup';
L['Enable separate strafe angle threshold for when your character is in the air.'] = 'Abilita una soglia separata di angolo passo laterale quando il tuo personaggio è in aria.';
L['Enable Sound'] = 'Abilita audio';
L['Enable Strafe Angle (Jump)'] = 'Abilita angolo passo laterale (salto)';
L['Enable Tint'] = 'Abilita tinta';
L['Enable touch tap to press touchpad buttons.'] = 'Abilita il tap tattile per premere i pulsanti del touchpad.';
L['Enable Touchpad Cursor'] = 'Abilita cursore touchpad';
L['Enable Vehicle'] = 'Abilita veicolo';
L['Enable Watch Bars'] = 'Abilita barre di monitoraggio';
L['Enemy Soft Targeting'] = 'Targeting flessibile nemici';
L['Enter'] = 'Invio';
L['Erase'] = 'Cancella';
L['Escape'] = 'Esc';
L['Every element type in one layout, for testing.'] = 'Ogni tipo di elemento in un solo layout, per i test.';
L['Exit the vehicle you are currently controlling.'] = 'Esci dal veicolo che stai attualmente controllando.';
L['Exit Vehicle'] = 'Esci dal veicolo';
L['Export'] = 'Esporta';
L['Export %s to a string:'] = 'Esporta %s in una stringa:';
L['Export action page logic'] = 'Esporta logica pagina azione';
L['Export All'] = 'Esporta tutto';
L['Export all your custom presets to a string that can be shared with others.'] = 'Esporta tutti i tuoi preset personalizzati in una stringa che può essere condivisa con altri.';
L['Export current options'] = 'Esporta opzioni correnti';
L['Export serialized settings for sharing or backup.'] = 'Esporta impostazioni serializzate per condivisione o backup.';
L['Export this preset to a string that can be shared with others.'] = 'Esporta questo preset in una stringa che può essere condivisa con altri.';
L['Expressed in milliseconds. Pressing any combination of modifier and button will cancel the effect.'] = "Espresso in millisecondi. Premere qualsiasi combinazione di modificatore e pulsante annullerà l'effetto.";
L['Fade Buttons'] = 'Sfuma pulsanti';
L['Fade out the pet ring when not moused over.'] = 'Sfuma il menù radiale del compagno quando non ci passa sopra il mouse.';
L['Fade out the watch bars when not mousing over the toolbar.'] = 'Sfuma le barre di monitoraggio quando il mouse non è sulla barra degli strumenti.';
L['Fade Watch Bars'] = 'Sfuma barre di monitoraggio';
L['Features'] = 'Funzionalità';
L['File'] = 'File';
L['Filter Condition'] = 'Condizione filtro';
L['Filter condition to find raid cursor frames, as a boolean expression in Lua.'] = 'Condizione filtro per trovare i riquadri del cursore incursione, come espressione booleana in Lua.';
L['Flavor'] = 'Variante';
L['Flyout Direction'] = 'Direzione flyout';
L['FOAS Adjust Delay'] = 'Ritardo regolazione FOAS';
L['FOAS Adjust Ease In'] = 'Avvio graduale FOAS';
L['Follow Layer'] = 'Segui livello';
L['Follow On A Stick (FOAS)'] = 'Follow On A Stick (FOAS)';
L['Font Flags'] = 'Flag font';
L['Font flags of the counter text on buttons.'] = 'Flag font del testo del contatore sui pulsanti.';
L['Font flags of the hotkey text on buttons.'] = 'Flag font del testo della scorciatoia sui pulsanti.';
L['Font flags of the macro text on buttons.'] = 'Flag font del testo della macro sui pulsanti.';
L['Font Size'] = 'Dimensione carattere';
L['Font size of the counter text on buttons.'] = 'Dimensione font del testo del contatore sui pulsanti.';
L['Font size of the hotkey text on buttons.'] = 'Dimensione font del testo della scorciatoia sui pulsanti.';
L['Font size of the macro text on buttons.'] = 'Dimensione font del testo della macro sui pulsanti.';
L['Font size of the ring slice buttons.'] = 'Dimensione font dei pulsanti delle fette del menù radiale.';
L['for this character only'] = 'solo per questo personaggio';
L['Force Hard Target'] = 'Forza bersaglio fisso';
L['Form %d'] = 'Forma %d';
L['Format'] = 'Formato';
L['Frame level of the element.'] = "Livello riquadro dell'elemento.";
L['Frame Level Offset'] = 'Offset livello riquadro';
L['Frame level offset of the hotkey prompt, relative to the unit frame.'] = 'Offset del livello del riquadro del prompt di scorciatoia, relativo al riquadro unità.';
L['Frame Scan Containers'] = 'Contenitori di scansione frame';
L['Frame strata of the element.'] = "Strato del riquadro dell'elemento.";
L['Free Cursor Timein'] = 'Apparizione cursore libero';
L['Frees your mouse cursor when used, if the cursor is currently center-fixed or hidden.'] = 'Libera il tuo cursore del mouse quando usato, se il cursore è attualmente fisso al centro o nascosto.';
L['Friend Soft Targeting'] = 'Targeting flessibile amici';
L['Friendly Players Only'] = 'Solo giocatori amichevoli';
L['Full State Modifier'] = 'Modificatore stato completo';
L['Gallery'] = 'Galleria';
L['Game Menu'] = 'Menu di gioco';
L['Gamepad bar that swaps to the stance or form bar, the way the main action bar does for a keyboard.'] = 'Barra gamepad che passa alla barra di posizione o forma, come fa la barra delle azioni principale con la tastiera.';
L['Global color of the tint effect on the toolbar and dividers.'] = "Colore globale dell'effetto tinta sulla barra degli strumenti e sui divisori.";
L['Global Scale'] = 'Scala globale';
L['Global Visibility'] = 'Visibilità globale';
L['Glyph'] = 'Glifo';
L['Green'] = 'Verde';
L['Grid'] = 'Griglia';
L['Ground Targeting Cursor'] = 'Cursore per targeting a terra';
L['Ground targeting means anything you place on the ground.'] = 'Il targeting a terra significa qualsiasi cosa tu posizioni sul terreno.';
L['Ground Tilt'] = 'Inclinazione del terreno';
L['Ground-targeted spells use the free cursor instead of the center-fixed reticle.'] = 'Gli incantesimi a terra usano il cursore libero invece del reticolo fisso al centro.';
L['Group buttons by modifier in a diamond layout.'] = 'Raggruppa i pulsanti per modificatore in un layout a diamante.';
L['Group buttons by modifier in a grid layout.'] = 'Raggruppa i pulsanti per modificatore in un layout a griglia.';
L['Group buttons for left and right triggers, with modifier swapping.'] = 'Raggruppa i pulsanti per i grilletti sinistro e destro, con scambio di modificatore.';
L['Group buttons in a single crossbar layout, with modifier swapping.'] = 'Raggruppa i pulsanti in un singolo layout crossbar, con scambio di modificatore.';
L['Group buttons in three layouts, with modifier swapping.'] = 'Raggruppa i pulsanti in tre layout, con scambio di modificatore.';
L['Groups'] = 'Gruppi';
L['Guide'] = 'Guida';
L['Height'] = 'Altezza';
L['Height of the artwork.'] = "Altezza dell'artwork.";
L['Height of the cluster bar.'] = 'Altezza della barra cluster.';
L['Height of the crosshair, in scaled pixel units.'] = 'Altezza del mirino, in unità pixel scalate.';
L['Height of the group.'] = 'Altezza del gruppo.';
L['Hidden'] = 'Nascosto';
L['Hide'] = 'Nascondi';
L['Hide Action Bar 2'] = 'Nascondi barra delle azioni 2';
L['Hide Action Bar 3'] = 'Nascondi barra delle azioni 3';
L['Hide Action Bar 4'] = 'Nascondi barra delle azioni 4';
L['Hide Action Bar 5'] = 'Nascondi barra delle azioni 5';
L['Hide Action Bar 6'] = 'Nascondi barra delle azioni 6';
L['Hide Action Bar 7'] = 'Nascondi barra delle azioni 7';
L['Hide Action Bar 8'] = 'Nascondi barra delle azioni 8';
L['Hide Blizzard\'s action bar 2 instead of leaving it on screen next to the gamepad bars.'] = 'Nasconde la barra delle azioni 2 di Blizzard invece di lasciarla sullo schermo accanto alle barre del gamepad.';
L['Hide Blizzard\'s action bar 3 instead of leaving it on screen next to the gamepad bars.'] = 'Nasconde la barra delle azioni 3 di Blizzard invece di lasciarla sullo schermo accanto alle barre del gamepad.';
L['Hide Blizzard\'s action bar 4 instead of leaving it on screen next to the gamepad bars.'] = 'Nasconde la barra delle azioni 4 di Blizzard invece di lasciarla sullo schermo accanto alle barre del gamepad.';
L['Hide Blizzard\'s action bar 5 instead of leaving it on screen next to the gamepad bars.'] = 'Nasconde la barra delle azioni 5 di Blizzard invece di lasciarla sullo schermo accanto alle barre del gamepad.';
L['Hide Blizzard\'s action bar 6 instead of leaving it on screen next to the gamepad bars.'] = 'Nasconde la barra delle azioni 6 di Blizzard invece di lasciarla sullo schermo accanto alle barre del gamepad.';
L['Hide Blizzard\'s action bar 7 instead of leaving it on screen next to the gamepad bars.'] = 'Nasconde la barra delle azioni 7 di Blizzard invece di lasciarla sullo schermo accanto alle barre del gamepad.';
L['Hide Blizzard\'s action bar 8 instead of leaving it on screen next to the gamepad bars.'] = 'Nasconde la barra delle azioni 8 di Blizzard invece di lasciarla sullo schermo accanto alle barre del gamepad.';
L['Hide Cursor on Jump'] = 'Nascondi cursore al salto';
L['Hide Cursor On Movement'] = 'Nascondi cursore durante il movimento';
L['Hide Cursor on Stick Input'] = 'Nascondi cursore con input stick';
L['Hide Flyout Buttons'] = 'Nascondi pulsanti flyout';
L['Hide Macro Text'] = 'Nascondi testo macro';
L['Hide the class bar.'] = 'Nascondi la barra di classe.';
L['Hide the macro text on buttons.'] = 'Nascondi il testo della macro sui pulsanti.';
L['High'] = 'Alto';
L['Higher is slower.'] = 'Più alto è più lento.';
L['Higher values appear on top of lower values. Valid range 0-10000.'] = 'Valori più alti appaiono sopra valori più bassi. Intervallo valido 0-10000.';
L['Highlight Color'] = 'Colore evidenziatura';
L['Hold a ring binding without moving the stick to open the ring editor.'] = "Tieni premuto il tasto di un menù radiale senza muovere la levetta per aprire l'editor dei menù radiali.";
L['Hold to Edit'] = 'Tieni premuto per modificare';
L['Honor'] = 'Onore';
L['Horizontal Offset'] = 'Offset orizzontale';
L['Horizontal offset from anchor point.'] = 'Offset orizzontale dal punto di ancoraggio.';
L['Horizontal offset of the counter text on buttons.'] = 'Offset orizzontale del testo del contatore sui pulsanti.';
L['Horizontal offset of the hotkey icon on group buttons.'] = "Offset orizzontale dell'icona della scorciatoia sui pulsanti del gruppo.";
L['Horizontal offset of the hotkey prompt position, in pixels.'] = 'Offset orizzontale della posizione del prompt di scorciatoia, in pixel.';
L['Horizontal offset of the hotkey text on buttons.'] = 'Offset orizzontale del testo della scorciatoia sui pulsanti.';
L['Horizontal offset of the macro text on buttons.'] = 'Offset orizzontale del testo della macro sui pulsanti.';
L['Horizontal Padding'] = 'Spaziatura orizzontale';
L['Hotkey Anchor'] = 'Ancoraggio scorciatoia';
L['Hotkey Offset X'] = 'Offset X scorciatoia';
L['Hotkey Offset Y'] = 'Offset Y scorciatoia';
L['Hotkey prompts appear on applicable name plates.'] = 'I prompt di scorciatoia appaiono sulle targhette applicabili.';
L['Hotkey prompts linger on unit frames after targeting.'] = 'I prompt di scorciatoia rimangono sui riquadri unità dopo la selezione del bersaglio.';
L['Hotkey Relative Anchor'] = 'Ancoraggio relativo scorciatoia';
L['Hotkey Size'] = 'Dimensione scorciatoia';
L['Hotkeys activate their target immediately.'] = 'Le scorciatoie attivano il loro bersaglio immediatamente.';
L['Hotkeys always target the same unit.'] = 'Le scorciatoie puntano sempre alla stessa unità.';
L['Hotkeys control your focus target instead of your current target.'] = 'Le scorciatoie controllano il tuo bersaglio focus invece del tuo bersaglio corrente.';
L['Hotkeys use '] = 'Le scorciatoie usano ';
L['Hover'] = 'Passaggio del mouse';
L['Hover - Default'] = 'Passaggio del mouse - Predefinito';
L['How long the cursor should take to transition from one node to another.'] = 'Quanto tempo deve impiegare il cursore per passare da un nodo a un altro.';
L['How to clear focus after intercepting stick input.'] = "Come cancellare il focus dopo aver intercettato l'input dello stick.";
L['Import'] = 'Importa';
L['Import serialized preset(s) from an external source.'] = 'Importa preset serializzati da una sorgente esterna.';
L['Import serialized preset(s):'] = 'Importa preset serializzati:';
L['Import serialized settings from an external source.'] = 'Importa impostazioni serializzate da una sorgente esterna.';
L['In Combat'] = 'In combattimento';
L['Inactive Opacity'] = 'Opacità inattiva';
L['Include the current action page logic in the preset data.'] = 'Includi la logica della pagina azione corrente nei dati del preset.';
L['Include the current options from the %s tab in the preset data.'] = 'Includi le opzioni correnti dalla scheda %s nei dati del preset.';
L['Increase'] = 'Aumenta';
L['Increase lightness'] = 'Aumenta luminosità';
L['Increase opacity'] = 'Aumenta opacità';
L['Insert'] = 'Inserisci';
L['Insert Suggestion'] = 'Inserisci suggerimento';
L['Intensity'] = 'Intensità';
L['Intensity of the gradient.'] = 'Intensità del gradiente.';
L['Interact Tooltip Binding Hint'] = 'Suggerimento tasto nel tooltip interazione';
L['Interact Tooltip on Name Plate'] = 'Tooltip interazione su targhetta';
L['Interact Tooltip Without Background'] = 'Tooltip interazione senza sfondo';
L['Interface Cursor'] = 'Cursore di interfaccia';
L['Interference'] = 'Interferenza';
L['Invert Pitch'] = 'Inverti beccheggio';
L['Invert the camera pitch axis - moving up/down.'] = "Inverte l'asse di beccheggio della telecamera - movimento su/giù.";
L['Invert the camera yaw axis - turning left/right.'] = "Inverte l'asse di imbardata della telecamera - rotazione sinistra/destra.";
L['Invert Yaw'] = 'Inverti imbardata';
L['Inverted'] = 'Invertito';
L['Item, spell and unit menus for the interface cursor, plus an optional game menu replacement.'] = 'Menù di oggetti, incantesimi e unità per il cursore di interfaccia, più una sostituzione opzionale del menù di gioco.';
L['Join Discord'] = 'Unisciti a Discord';
L['Keep a tooltip up for as long as its unit exists, with no fade.'] = 'Mantiene un tooltip visibile finché la sua unità esiste, senza dissolvenza.';
L['Keep Tooltip Shown'] = 'Mantieni tooltip visibile';
L['Keeps your character centered to reduce motion sickness.'] = 'Mantiene il tuo personaggio centrato per ridurre il mal di mossa.';
L['Key %d'] = 'Tasto %d';
L['Keyboard'] = 'Tastiera';
L['Keyboard button to emulate the back button.'] = 'Tasto della tastiera per emulare il pulsante indietro.';
L['Keyboard button to emulate the forward button.'] = 'Tasto della tastiera per emulare il pulsante avanti.';
L['Keyboard button to emulate the pad 5 button.'] = 'Tasto della tastiera per emulare il pulsante pad 5.';
L['Keyboard button to emulate the pad 6 button.'] = 'Tasto della tastiera per emulare il pulsante pad 6.';
L['Keyboard button to emulate the paddle 1 button.'] = 'Tasto della tastiera per emulare il pulsante paletta 1.';
L['Keyboard button to emulate the paddle 2 button.'] = 'Tasto della tastiera per emulare il pulsante paletta 2.';
L['Keyboard button to emulate the paddle 3 button.'] = 'Tasto della tastiera per emulare il pulsante paletta 3.';
L['Keyboard button to emulate the paddle 4 button.'] = 'Tasto della tastiera per emulare il pulsante paletta 4.';
L['Keyboard button to emulate the social button.'] = 'Tasto della tastiera per emulare il pulsante sociale.';
L['Keyboard button to emulate the system button.'] = 'Tasto della tastiera per emulare il pulsante di sistema.';
L['Keyboard Layout Editor'] = 'Editor layout tastiera';
L['Larger value for easier taps.'] = 'Valore più grande per tap più facili.';
L['Layout'] = 'Layout';
L['Lazy loading has been disabled to activate the raid cursor.'] = 'Il caricamento differito è stato disabilitato per attivare il cursore incursione.';
L['Lazy loading has been disabled to activate the target ring.'] = 'Il caricamento differito è stato disabilitato per attivare il menù radiale bersaglio.';
L['Lazy loading has been disabled to activate unit hotkeys.'] = 'Il caricamento differito è stato disabilitato per attivare le scorciatoie unità.';
L['LED Color Type'] = 'Tipo colore LED';
L['LED Custom Color'] = 'Colore personalizzato LED';
L['Left'] = 'Sinistra';
L['left click'] = 'clic sinistro';
L['Level'] = 'Livello';
L['Load'] = 'Carica';
L['Loaded binding preset %s.'] = 'Preset scorciatoie %s caricato.';
L['Loadout'] = 'Loadout';
L['Looks like a regular action bar, but shows the button combination rather than the action slot.'] = 'Sembra una normale barra delle azioni, ma mostra la combinazione di pulsanti invece dello slot azione.';
L['Low'] = 'Basso';
L['Lua pattern to match words for dictionary lookups.'] = 'Pattern Lua per corrispondere alle parole per le ricerche del dizionario.';
L['M1 is Shift, M2 is Ctrl, M3 is Alt. M2M1 is both held, M1M1 is the doubled bar.'] = 'M1 è Maiusc, M2 è Ctrl, M3 è Alt. M2M1 sono entrambi premuti, M1M1 è la barra doppia.';
L['Macro condition to automatically load a binding preset by name when the condition applies.'] = 'Condizione macro per caricare automaticamente un preset scorciatoie in base al nome quando la condizione si applica.';
L['Macro condition to evaluate action bar page.'] = 'Condizione macro per valutare la pagina della barra delle azioni.';
L['Macro condition to override the strafe angle threshold for combat.'] = "Condizione macro per sovrascrivere la soglia dell'angolo di passo laterale per il combattimento.";
L['Macro condition to override the strafe angle threshold for travel.'] = "Condizione macro per sovrascrivere la soglia dell'angolo di passo laterale per il viaggio.";
L['Macro Text'] = 'Testo macro';
L['Main Button Border Style'] = 'Stile bordo pulsante principale';
L['Maintain offset relative to scale.'] = 'Mantieni offset relativo alla scala.';
L['Make sure your choice does not conflict with your bindings.'] = 'Assicurati che la tua scelta non entri in conflitto con le tue scorciatoie.';
L['Make this preset the default layout for all new characters.'] = 'Rendi questo preset il layout predefinito per tutti i nuovi personaggi.';
L['Marks your hidden center cursor position at all times.'] = 'Segna in ogni momento la posizione del tuo cursore centrato nascosto.';
L['Match appropriate soft target to locked target.'] = 'Abbina il bersaglio flessibile appropriato al bersaglio fisso.';
L['Max Pitch'] = 'Beccheggio max';
L['Max time for a touch to register a tap/click, in milliseconds.'] = 'Tempo massimo perché un tocco registri un tap/click, in millisecondi.';
L['Max Yaw'] = 'Imbardata max';
L['Maximum Pitch adjust for the camera "look" feature.'] = 'Regolazione massima del beccheggio per la funzione «sguardo» della telecamera.';
L['Maximum Yaw adjust for the camera "look" feature.'] = "Regolazione massima dell'imbardata per la funzione «sguardo» della telecamera.";
L['Medium'] = 'Medio';
L['Menu'] = 'Menù';
L['Menu buttons to display on the toolbar.'] = 'Pulsanti del menù da mostrare sulla barra degli strumenti.';
L['Menus'] = 'Menù';
L['Micro Menu'] = 'Micromenù';
L['Milliseconds a tooltip stays up before it fades.'] = 'Millisecondi per cui un tooltip resta visibile prima di svanire.';
L['Modifications'] = 'Modifiche';
L['Modifier'] = 'Modificatore';
L['Modifier 1: Shift'] = 'Modificatore 1: Maiusc';
L['Modifier 2: Ctrl'] = 'Modificatore 2: Ctrl';
L['Modifier 3: Alt'] = 'Modificatore 3: Alt';
L['Modifier Order'] = 'Ordine modificatori';
L['Modifier Tap Window'] = 'Finestra tap modificatore';
L['Modifiers'] = 'Modificatori';
L['Modules'] = 'Moduli';
L['Mouseover Cast'] = 'Lancio su mouseover';
L['Move'] = 'Sposta';
L['Move Down'] = 'Sposta giù';
L['Move Left'] = 'Muovi a sinistra';
L['Move one of the sticks.'] = 'Muovi uno degli stick.';
L['Move Right'] = 'Muovi a destra';
L['Move the frame with the sticks or the mouse. Confirm to save, cancel to restore.'] = 'Sposta il riquadro con gli stick o il mouse. Conferma per salvare, annulla per ripristinare.';
L['Move Up'] = 'Sposta su';
L['Movement'] = 'Movimento';
L['Movement Deadzone'] = 'Zona morta movimento';
L['Movement is analog, translated from your movement stick angle.'] = "Il movimento è analogico, tradotto dall'angolo del tuo stick di movimento.";
L['Movement X Axis'] = 'Asse X movimento';
L['Movement Y Axis'] = 'Asse Y movimento';
L['Name Plate Tooltip Delay'] = 'Ritardo tooltip su targhetta';
L['Navigate the interface with the gamepad using a virtual cursor.'] = "Naviga nell'interfaccia con il gamepad tramite un cursore virtuale.";
L['Needs to be long enough to press and release the button.'] = 'Deve essere abbastanza lungo da premere e rilasciare il pulsante.';
L['Nested Rings'] = 'Menù radiali nidificati';
L['Next Word'] = 'Parola successiva';
L['No axis input detected yet.'] = "Nessun input dell'asse rilevato ancora.";
L['No binding preset named %s exists.'] = 'Non esiste alcun preset scorciatoie chiamato %s.';
L['No button input detected yet.'] = 'Nessun input dei pulsanti rilevato ancora.';
L['No buttons were detected during the test.'] = 'Non sono stati rilevati pulsanti durante il test.';
L['No sensors were detected.'] = 'Non sono stati rilevati sensori.';
L['No spare bags in inventory.'] = "Nessuna borsa di riserva nell'inventario.";
L['Normal background color of pie slices.'] = 'Colore di sfondo normale delle fette della torta.';
L['Normal Color'] = 'Colore normale';
L['Notch'] = 'Tacca';
L['Nudge Modifier'] = 'Modificatore spinta';
L['Number of buttons in the page.'] = 'Numero di pulsanti nella pagina.';
L['Number of buttons per row or column.'] = 'Numero di pulsanti per riga o colonna.';
L['Numbers + Pct'] = 'Numeri + Pct';
L['Offset'] = 'Offset';
L['Offset of pointer arrow, from the selected node center, in pixels.'] = 'Offset della freccia puntatore, dal centro del nodo selezionato, in pixel.';
L['Offset X'] = 'Offset X';
L['Offset Y'] = 'Offset Y';
L['Offsets the camera horizontally from your character, for a more cinematic view.'] = 'Sposta la telecamera orizzontalmente rispetto al tuo personaggio, per una vista più cinematografica.';
L['Only open the unit menu when interacting with friendly players.'] = 'Apri il menu unità solo quando interagisci con giocatori amichevoli.';
L['Only recommended for super users.'] = 'Consigliato solo per utenti esperti.';
L['Only use taps for cursor clicks, do not use tap presses.'] = 'Usa solo i tap per i click del cursore, non usare pressioni con tap.';
L['Opacity'] = 'Opacità';
L['Opacity of inactive hotkey prompts on unit frames after targeting.'] = 'Opacità dei prompt di scorciatoia inattivi sui riquadri unità dopo la selezione del bersaglio.';
L['Open'] = 'Apertura';
L['Open Designer'] = 'Apri Designer';
L['Open Main Config'] = 'Apri Configurazione principale';
L['Open the configuration menu for the action bar.'] = 'Apri il menù di configurazione per la barra delle azioni.';
L['Open the main configuration window.'] = 'Apri la finestra di configurazione principale.';
L['Open the main edit mode window.'] = 'Apri la finestra principale della modalità modifica.';
L['Open the unit menu for the target unit.'] = "Apri il menù dell'unità per l'unità bersaglio.";
L['Open unit menu when interacting with other players.'] = "Apri il menù dell'unità quando interagisci con altri giocatori.";
L['Optimize Algorithm'] = 'Ottimizza algoritmo';
L['or'] = 'o';
L['Orientation'] = 'Orientamento';
L['Orientation of the page.'] = 'Orientamento della pagina.';
L['Orthodox'] = 'Ortodosso';
L['Out of Combat'] = 'Fuori combattimento';
L['Out of Mana Color'] = 'Colore mana esaurito';
L['Out of Range Color'] = 'Colore fuori portata';
L['Outcome'] = 'Risultato';
L['Over Shoulder'] = 'Oltre la spalla';
L['Override'] = 'Sostituisci';
L['Override Class File'] = 'File classe sostitutivo';
L['Override class theme for interface styling.'] = "Sostituisci il tema classe per lo stile dell'interfaccia.";
L['Padding between buttons horizontally.'] = 'Spaziatura tra i pulsanti orizzontalmente.';
L['Padding between buttons vertically.'] = 'Spaziatura tra i pulsanti verticalmente.';
L['Page'] = 'Pagina';
L['Page Condition'] = 'Condizione pagina';
L['Page Hotkeys'] = 'Scorciatoie pagina';
L['Page Response'] = 'Risposta pagina';
L['Page |cFF00FFFF%s|r'] = 'Pagina |cFF00FFFF%s|r';
L['Patreon'] = 'Patreon';
L['PayPal'] = 'PayPal';
L['Percent'] = 'Percentuale';
L['Performs an action and closes the menu.'] = "Esegue un'azione e chiude il menù.";
L['Performs an action without closing the menu.'] = "Esegue un'azione senza chiudere il menù.";
L['Pet Ring'] = 'Menù radiale compagno';
L['Pet Ring Position'] = 'Posizione del menù radiale famiglio';
L['Pet Ring Stick'] = 'Stick del menù radiale famiglio';
L['Pick a replacement bag from your inventory.'] = 'Scegli una borsa sostitutiva dal tuo inventario.';
L['Pick up'] = 'Raccogli';
L['Pickup'] = 'Raccolta';
L['Pitch Axis'] = 'Asse beccheggio';
L['Pitch-only deadzone for camera, applied before the 2D deadzone.'] = 'Zona morta solo beccheggio per la telecamera, applicata prima della zona morta 2D.';
L['Pitches the camera upwards as you zoom out.'] = "Inclina la telecamera verso l'alto quando fai zoom out.";
L['Place in slot'] = 'Metti nello slot';
L['Place on action bar'] = 'Metti sulla barra delle azioni';
L['Play a sound when the pointer arrow reaches its destination.'] = 'Riproduci un suono quando la freccia puntatore raggiunge la sua destinazione.';
L['Please provide a unique name for a new %s in %s:'] = 'Per favore, fornisci un nome unico per un nuovo %s in %s:';
L['Plural Button'] = 'Pulsante plurale';
L['Pointer arrow rotates in the direction of travel.'] = 'La freccia puntatore ruota nella direzione di movimento.';
L['Pointer Offset'] = 'Offset puntatore';
L['Pointer Size'] = 'Dimensione puntatore';
L['Position'] = 'Posizione';
L['Position of the artwork.'] = "Posizione dell'artwork.";
L['Position of the button cluster.'] = 'Posizione del cluster di pulsanti.';
L['Position of the button.'] = 'Posizione del pulsante.';
L['Position of the class bar.'] = 'Posizione della barra di classe.';
L['Position of the cluster bar.'] = 'Posizione della barra cluster.';
L['Position of the divider.'] = 'Posizione del divisore.';
L['Position of the element.'] = "Posizione dell'elemento.";
L['Position of the glyph.'] = 'Posizione del glifo.';
L['Position of the group.'] = 'Posizione del gruppo.';
L['Position of the page.'] = 'Posizione della pagina.';
L['Position of the pet ring.'] = 'Posizione del menù radiale del compagno.';
L['Position of the texture.'] = 'Posizione della texture.';
L['Position of the toolbar.'] = 'Posizione della barra degli strumenti.';
L['Position of the watch bar.'] = 'Posizione della barra di monitoraggio.';
L['Power Level'] = 'Livello batteria';
L['Preferred size of radial menus, in pixels.'] = 'Dimensione preferita dei menù radiali, in pixel.';
L['Preset Load Condition'] = 'Condizione di caricamento preset';
L['Presets'] = 'Preset';
L['Press a ring binding to place a cursor item into the bound ring.'] = "Premi un'assegnazione di menù radiale per inserire un oggetto del cursore nel menù radiale assegnato.";
L['Press and Hold'] = 'Premi e tieni';
L['Press your gamepad buttons to test them.'] = 'Premi i pulsanti del tuo gamepad per testarli.';
L['Pressing Ctrl then Shift is a different layer from Shift then Ctrl.'] = 'Premere Ctrl e poi Maiusc è un livello diverso da Maiusc e poi Ctrl.';
L['Prevent the cursor from wrapping when navigating.'] = 'Impedisci al cursore di avvolgersi durante la navigazione.';
L['Previous Word'] = 'Parola precedente';
L['Primary accept button, to use or confirm a quick menu action.'] = "Pulsante di accettazione primario, per usare o confermare un'azione del menù rapido.";
L['Primary Button'] = 'Pulsante primario';
L['Primary Stick'] = 'Stick primario';
L['Purple'] = 'Viola';
L['Quick Menu'] = 'Menù rapido';
L['Radial Menus'] = 'Menù radiali';
L['Radial on-screen keyboard for typing with the gamepad.'] = 'Tastiera radiale su schermo per scrivere con il gamepad.';
L['Raid Cursor'] = 'Cursore incursione';
L['Re-apply config for the active device.'] = 'Riapplica configurazione per il dispositivo attivo.';
L['Reactivation Delay'] = 'Ritardo riattivazione';
L['Realm'] = 'Reame';
L['Recharge'] = 'Ricarica';
L['Recommended as first choice modifier.'] = 'Raccomandato come prima scelta di modificatore.';
L['Recommended as second choice modifier.'] = 'Raccomandato come seconda scelta di modificatore.';
L['Red'] = 'Rosso';
L['Reduces unexpected camera movement to reduce motion sickness.'] = 'Riduce il movimento inaspettato della telecamera per ridurre il mal di mossa.';
L['Regenerate Dictionary'] = 'Rigenera dizionario';
L['Regular'] = 'Normale';
L['Relative Anchor'] = 'Ancoraggio relativo';
L['Relative anchor point of the counter text on buttons.'] = 'Punto di ancoraggio relativo del testo del contatore sui pulsanti.';
L['Relative anchor point of the hotkey icon on group buttons.'] = "Punto di ancoraggio relativo dell'icona della scorciatoia sui pulsanti del gruppo.";
L['Relative anchor point of the hotkey text on buttons.'] = 'Punto di ancoraggio relativo del testo della scorciatoia sui pulsanti.';
L['Relative anchor point of the macro text on buttons.'] = 'Punto di ancoraggio relativo del testo della macro sui pulsanti.';
L['Relative Rescale'] = 'Riscalatura relativa';
L['Releasing Target Friendly (Hold) without picking a target selects the nearest friend.'] = "Rilasciare Bersaglio alleato (tieni premuto) senza una selezione prende di mira l'alleato più vicino.";
L['Releasing Target Hostile (Hold) without picking a target selects the nearest enemy.'] = 'Rilasciare Bersaglio ostile (tieni premuto) senza una selezione prende di mira il nemico più vicino.';
L['Releasing the button with the stick below this keeps the camera moving.'] = 'Rilasciare il pulsante con lo stick sotto questa soglia lascia muovere la telecamera.';
L['Reload'] = 'Ricarica';
L['Remaining'] = 'Rimanente';
L['Remove all saved settings and bindings, disable addon, and reload interface.'] = "Rimuovi tutte le impostazioni e scorciatoie salvate, disabilita addon e ricarica l'interfaccia.";
L['Remove all saved settings and reload interface.'] = "Rimuovi tutte le impostazioni salvate e ricarica l'interfaccia.";
L['Remove Button'] = 'Pulsante Rimuovi';
L['Remove from %s'] = 'Rimuovi da %s';
L['Remove the background of the interact tooltip while it sits on a name plate.'] = 'Rimuove lo sfondo del tooltip di interazione mentre si trova su una targhetta.';
L['Remove this set. This action cannot be undone.'] = 'Rimuovi questo set. Questa azione non può essere annullata.';
L['Rename'] = 'Rinomina';
L['Rename %s in %s:'] = 'Rinomina %s in %s:';
L['Rename this element.'] = 'Rinomina questo elemento.';
L['Repeated Movement Delay'] = 'Ritardo movimento ripetuto';
L['Repeated Movement First Delay'] = 'Primo ritardo movimento ripetuto';
L['Replaces the default action bars with a layout designed for gamepad play.'] = 'Sostituisce le barre delle azioni predefinite con un layout pensato per il gamepad.';
L['Replaces the game menu with a controller-friendly menu and a quick access ring.'] = 'Sostituisce il menu di gioco con un menu adatto al controller e un anello di accesso rapido.';
L['Request early landing from the taxi you are currently riding.'] = 'Richiedi atterraggio anticipato dal taxi che stai attualmente cavalcando.';
L['Requires '] = 'Richiede ';
L['Requires /reload to fully unhook when disabled.'] = 'Richiede /reload per scollegarsi completamente quando disabilitato.';
L['Requires a touchpad with LED support.'] = 'Richiede un touchpad con supporto LED.';
L['Requires reload.'] = 'Richiede ricarica.';
L['Requires Settings > Hide Cursor on Stick Input set to None.'] = 'Richiede Impostazioni > Nascondi cursore con input stick impostato su Nessuno.';
L['Requires the mouseover cast option in the game combat settings.'] = "Richiede l'opzione di lancio su mouseover nelle impostazioni di combattimento del gioco.";
L['Requires Toggle Interface Cursor binding to use the cursor.'] = 'Richiede la scorciatoia Alterna cursore di interfaccia per usare il cursore.';
L['Reset all mapping configurations and reload. (will not affect bindings)'] = 'Ripristina tutte le configurazioni di mappatura e ricarica. (non influirà sulle scorciatoie)';
L['Response to condition for custom processing.'] = 'Risposta alla condizione per elaborazione personalizzata.';
L['Reticle'] = 'Reticolo';
L['Reticle Position'] = 'Posizione del reticolo';
L['Return Button'] = 'Pulsante Indietro';
L['Returns to the previous menu.'] = 'Torna al menù precedente.';
L['Reverse Mouse Handling'] = 'Inverti gestione mouse';
L['Reverse Order'] = 'Inverti ordine';
L['Reverse the order of the buttons.'] = "Inverti l'ordine dei pulsanti.";
L['right click'] = 'clic destro';
L['Ring Manager'] = 'Gestore menù radiali';
L['Ring Scale'] = 'Scala menù radiale';
L['Ring Size'] = 'Dimensione menù radiale';
L['Rings'] = 'Menù radiali';
L['Rings (Account)'] = 'Menù radiali (account)';
L['Rings (Character)'] = 'Menù radiali (personaggio)';
L['Rotation'] = 'Rotazione';
L['Rotation of the divider.'] = 'Rotazione del divisore.';
L['Run / Walk Threshold'] = 'Soglia corsa / camminata';
L['Run Tests'] = 'Esegui test';
L['Save as default'] = 'Salva come predefinito';
L['Save preset from %s:'] = 'Salva preset da %s:';
L['Save your current loadout to the preset list.'] = 'Salva il tuo loadout corrente nella lista dei preset.';
L['Scale'] = 'Scala';
L['Scale of all radial menus, relative to UI scale.'] = "Scala di tutti i menù radiali, relativa alla scala dell'interfaccia.";
L['Scale of most ConsolePort frames, relative to UI scale.'] = "Scala della maggior parte dei riquadri ConsolePort, relativa alla scala dell'interfaccia.";
L['Scale of the cursor.'] = 'Scala del cursore.';
L['Scale of the game menu and radial companion.'] = 'Scala del menù di gioco e del compagno radiale.';
L['Scale of the keyboard.'] = 'Scala della tastiera.';
L['Scale of the pet ring.'] = 'Scala del menù radiale del compagno.';
L['Scale of the toolbar menu when opened by the notch.'] = 'Scala del menu della barra degli strumenti quando viene aperto dalla tacca.';
L['Screen position of the ring.'] = 'Posizione del menù radiale sullo schermo.';
L['Secondary accept button, to use or confirm a quick menu action.'] = "Pulsante di accettazione secondario, per usare o confermare un'azione del menù rapido.";
L['Seconds a unit must stay picked before its tooltip shows on the name plate.'] = "Secondi per cui un'unità deve restare selezionata prima che il suo tooltip appaia sulla targhetta.";
L['Select a device from the list to continue.'] = 'Seleziona un dispositivo dalla lista per continuare.';
L['Select a slot to bind %s and place this action.'] = 'Seleziona uno slot per assegnare %s e mettere questa azione.';
L['Select a slot to place this action.'] = 'Seleziona uno slot in cui mettere questa azione.';
L['Select the device you want to configure.'] = 'Seleziona il dispositivo che vuoi configurare.';
L['Select the device you want to use.'] = 'Seleziona il dispositivo che vuoi usare.';
L['Selecting an item on a ring will stick until another item is chosen.'] = 'Selezionare un oggetto su un menù radiale rimarrà fisso finché non viene scelto un altro oggetto.';
L['Sell'] = 'Vendi';
L['Sensors'] = 'Sensori';
L['Set %d |cFF757575(%s)|r'] = 'Set %d |cFF757575(%s)|r';
L['Set binding'] = 'Imposta scorciatoia';
L['Sets if range should be a hard cutoff, even for something you can interact with.'] = 'Imposta se la portata deve essere un taglio fisso, anche per qualcosa con cui puoi interagire.';
L['Share Across Characters'] = 'Condividi tra personaggi';
L['Share them'] = 'Condividili';
L['shared by all characters'] = 'condivisi da tutti i personaggi';
L['Shift-click to Edit Binding'] = 'Maiusc+click per modificare scorciatoia';
L['Shift-right-click to Clear Binding'] = 'Maiusc+click destro per cancellare scorciatoia';
L['Show a color tint on the toolbar.'] = 'Mostra una tinta colorata sulla barra degli strumenti.';
L['Show Ability Briefings'] = 'Mostra riepiloghi abilità';
L['Show Action Bar Grid on Spell Pickup'] = 'Mostra griglia barra azioni alla raccolta incantesimi';
L['Show active buffs in the quick menu.'] = 'Mostra benefici attivi nel menù rapido.';
L['Show active debuffs in the quick menu.'] = 'Mostra penalità attive nel menù rapido.';
L['Show Aim Indicator'] = 'Mostra indicatore di mira';
L['Show Aiming Tooltip'] = 'Mostra tooltip di mira';
L['Show All Action Bars'] = 'Mostra tutte le barre delle azioni';
L['Show all enabled combinations in the cluster at all times.'] = 'Mostra sempre tutte le combinazioni abilitate nel cluster.';
L['Show bonus bar configuration for characters without stances.'] = 'Mostra la configurazione della barra bonus per personaggi senza pose.';
L['Show connected devices.'] = 'Mostra dispositivi connessi.';
L['Show Default Button'] = 'Mostra pulsante predefinito';
L['Show Enemy Nameplate'] = 'Mostra targhetta nemico';
L['Show Enemy Target Icon'] = 'Mostra icona bersaglio nemico';
L['Show Enemy Tooltip'] = 'Mostra tooltip nemico';
L['Show Flyout Buttons'] = 'Mostra pulsanti flyout';
L['Show Flyouts'] = 'Mostra flyout';
L['Show Friendly Nameplate'] = 'Mostra targhetta amico';
L['Show Friendly Target Icon'] = 'Mostra icona bersaglio amico';
L['Show Friendly Tooltip'] = 'Mostra tooltip amico';
L['Show Gauge'] = 'Mostra indicatore';
L['Show Grid'] = 'Mostra griglia';
L['Show Hard Target Tooltip'] = 'Mostra tooltip del bersaglio fisso';
L['Show help for command(s).'] = 'Mostra aiuto per i comandi.';
L['Show Hotkeys'] = 'Mostra scorciatoie';
L['Show icon above the current enemy soft target.'] = 'Mostra icona sopra il bersaglio flessibile nemico corrente.';
L['Show icon above the current friendly soft target.'] = 'Mostra icona sopra il bersaglio flessibile amico corrente.';
L['Show icon above the current interactable object.'] = "Mostra icona sopra l'oggetto interagibile corrente.";
L['Show icon above the current interactable target.'] = 'Mostra icona sopra il bersaglio interagibile corrente.';
L['Show Interact Tooltip'] = 'Mostra tooltip interazione';
L['Show item type in the quick menu.'] = 'Mostra tipo oggetto nel menù rapido.';
L['Show Main Icons'] = 'Mostra icone principali';
L['Show Modifier Icons'] = 'Mostra icone modificatore';
L['Show numerical cooldown text on buttons.'] = 'Mostra testo numerico tempo di recupero sui pulsanti.';
L['Show Object Icon'] = 'Mostra icona oggetto';
L['Show on Name Plates'] = 'Mostra sulle targhette';
L['Show pet action bar in the quick menu.'] = 'Mostra barra delle azioni del compagno nel menù rapido.';
L['Show ping commands in the quick menu.'] = 'Mostra comandi ping nel menù rapido.';
L['Show Portrait'] = 'Mostra ritratto';
L['Show portrait for the current unit, with health percentage and applicable spell casts.'] = "Mostra ritratto per l'unità corrente, con percentuale di salute e lanci di incantesimo applicabili.";
L['Show Reticle'] = 'Mostra reticolo';
L['Show Reticle Tooltip'] = 'Mostra tooltip del reticolo';
L['Show Status Text'] = 'Mostra testo stato';
L['Show Swing Timer'] = 'Mostra timer dei colpi';
L['Show Target Icon'] = 'Mostra icona bersaglio';
L['Show the default mouse action button.'] = 'Mostra il pulsante azione del mouse predefinito.';
L['Show the empty buttons in the page.'] = 'Mostra i pulsanti vuoti nella pagina.';
L['Show the flyout of small buttons for the button cluster.'] = 'Mostra il flyout dei piccoli pulsanti per il cluster di pulsanti.';
L['Show the hotkeys on the buttons.'] = 'Mostra le scorciatoie sui pulsanti.';
L['Show the icons for main buttons.'] = 'Mostra le icone per i pulsanti principali.';
L['Show the icons for modifier buttons.'] = 'Mostra le icone per i pulsanti modificatori.';
L['Show the notch at all times instead of on mouse over.'] = 'Mostra sempre la tacca invece che solo al passaggio del mouse.';
L['Show the pet power and health status.'] = 'Mostra lo stato di potenza e salute del compagno.';
L['Show the pet ring when in a vehicle.'] = 'Mostra il menù radiale del compagno quando sei in un veicolo.';
L['Show the tooltip of each unit picked while holding a hold-to-target binding.'] = "Mostra il tooltip di ogni unità scelta mentre tieni premuta un'assegnazione di mira.";
L['Show the tooltip of the interactable you are facing.'] = "Mostra il tooltip dell'elemento interattivo che hai di fronte.";
L['Show the tooltip of the unit under the reticle while the cursor is hidden or centered.'] = "Mostra il tooltip dell'unità sotto il reticolo mentre il cursore è nascosto o centrato.";
L['Show the tooltip of your current target whenever no aiming, interact or reticle tooltip is showing.'] = 'Mostra il tooltip del tuo bersaglio attuale finché non è visibile alcun tooltip di mira, interazione o reticolo.';
L['Show the tooltip of your enemy soft target.'] = 'Mostra il tooltip del tuo bersaglio flessibile nemico.';
L['Show the tooltip of your friendly soft target.'] = 'Mostra il tooltip del tuo bersaglio flessibile alleato.';
L['Show the watch bars at the bottom of the toolbar.'] = 'Mostra le barre di monitoraggio in fondo alla barra degli strumenti.';
L['Show tooltips on buttons when moused over.'] = 'Mostra tooltip sui pulsanti al passaggio del mouse.';
L['Show Type Icon'] = 'Mostra icona tipo';
L['Show whichever layer is currently active, instead of a fixed combination.'] = 'Mostra il livello attualmente attivo, invece di una combinazione fissa.';
L['Showing it again requires a reload.'] = 'Per mostrarla di nuovo serve un ricaricamento.';
L['Shows the buttons that make up a modifier combination.'] = 'Mostra i pulsanti che compongono una combinazione di modificatori.';
L['Sit'] = 'Siediti';
L['Size'] = 'Dimensione';
L['Size of each button icon.'] = 'Dimensione di ogni icona pulsante.';
L['Size of pointer arrow, in pixels.'] = 'Dimensione della freccia puntatore, in pixel.';
L['Size of the button cluster.'] = 'Dimensione del cluster di pulsanti.';
L['Size of the hotkey icon on group buttons.'] = "Dimensione dell'icona della scorciatoia sui pulsanti del gruppo.";
L['Size of the reticle dot, in scaled pixel units.'] = 'Dimensione del punto del reticolo, in pixel scalati.';
L['Size of the texture.'] = 'Dimensione della texture.';
L['Size of unit hotkeys, in pixels.'] = 'Dimensione delle scorciatoie unità, in pixel.';
L['Slots'] = 'Slot';
L['Space'] = 'Spazio';
L['Space between icons.'] = 'Spazio tra le icone.';
L['Spacing'] = 'Spaziatura';
L['Speed of cursor when it starts moving.'] = 'Velocità del cursore quando inizia a muoversi.';
L['Split stack'] = 'Dividi pila';
L['Start moving the configuration window.'] = 'Inizia a muovere la finestra di configurazione.';
L['Starting point of the page.'] = 'Punto di partenza della pagina.';
L['Status Bar'] = 'Barra stato';
L['Stick to use for main radial actions.'] = 'Stick da usare per le azioni radiali principali.';
L['Stick to use for the pet ring. Default follows the radial menu primary stick.'] = 'Stick da usare per il menù radiale del famiglio. Predefinito: segue lo stick principale dei menù radiali.';
L['Stick to use for this ring. Default follows the radial menu primary stick.'] = 'Stick da usare per questo menù radiale. Predefinito: segue lo stick principale dei menù radiali.';
L['Sticky Color'] = 'Colore fisso';
L['Sticky Selection'] = 'Selezione fissa';
L['Stop sharing them'] = 'Smetti di condividerli';
L['Strafe Angle (Combat)'] = 'Angolo passo laterale (combattimento)';
L['Strafe Angle (Jump)'] = 'Angolo passo laterale (salto)';
L['Strafe Angle (Travel)'] = 'Angolo passo laterale (viaggio)';
L['Strafe Angle Macro Condition (Combat)'] = 'Condizione macro angolo passo laterale (combattimento)';
L['Strafe Angle Macro Condition (Travel)'] = 'Condizione macro angolo passo laterale (viaggio)';
L['Strata'] = 'Strato';
L['Strict Modifier Bindings'] = 'Assegnazioni dei modificatori rigorose';
L['Stride'] = 'Passo';
L['Style'] = 'Stile';
L['Style of the border around main buttons.'] = 'Stile del bordo attorno ai pulsanti principali.';
L['Support on Patreon'] = 'Supporta su Patreon';
L['Swap Bag'] = 'Cambia borsa';
L['Swap to a specified action bar layout.'] = 'Cambia a un layout di barra delle azioni specificato.';
L['Swipe Color'] = 'Colore scorrimento';
L['Switch Button'] = 'Pulsante cambio';
L['Switch the action bar layout to %s? Your current layout will be replaced.'] = 'Passare il layout della barra delle azioni a %s? Il layout attuale verrà sostituito.';
L['Switches between the main menu and the radial companion.'] = 'Cambia tra il menù principale e il compagno radiale.';
L['Synchronize Bindings'] = 'Sincronizza scorciatoie';
L['Synchronize Config'] = 'Sincronizza configurazione';
L['Tab Target Friendly on Release'] = 'Bersaglio tab alleato al rilascio';
L['Tab Target Hostile on Release'] = 'Bersaglio tab ostile al rilascio';
L['Take ownership of, and move the bag slots to the toolbar.'] = 'Prendi il controllo degli slot delle borse e spostali sulla barra degli strumenti.';
L['Take ownership of, and move the micro menu buttons to the toolbar.'] = 'Prendi possesso e sposta i pulsanti del micromenù sulla barra degli strumenti.';
L['Tank'] = 'Tank';
L['Tap to Latch'] = 'Tocca per bloccare';
L['Tap to Latch and Doubled Bar'] = 'Tocca per bloccare e barra doppia';
L['Tapping a modifier latches it until tapped again. Holding always overrides.'] = 'Toccare un modificatore lo blocca finché non viene toccato di nuovo. Tenerlo premuto ha sempre la precedenza.';
L['Taps for cursor clicks are right clicks instead of left.'] = 'I tap per i click del cursore sono click destri invece di sinistri.';
L['Target'] = 'Bersaglio';
L['Target Any Tab Targeting'] = 'Bersaglio tab con bersaglio qualsiasi';
L['Target enemies automatically by looking at them.'] = 'Bersaglia i nemici automaticamente guardandoli.';
L['Target friends automatically by looking at them.'] = 'Bersaglia gli amici automaticamente guardandoli.';
L['Target Match Lock'] = 'Blocco corrispondenza bersaglio';
L['Target Range'] = 'Portata bersaglio';
L['Target Range Hard Cutoff'] = 'Taglio fisso portata bersaglio';
L['Target Ring'] = 'Menù radiale bersaglio';
L['Targeting Button Deadzone'] = 'Pulsante di targeting: zona morta';
L['Targeting Button Pullback'] = 'Pulsante di targeting: ritorno';
L['Targeting Mode'] = 'Modalità targeting';
L['Targeting tools: raid cursor, unit hotkeys and the target ring.'] = 'Strumenti di puntamento: cursore per incursioni, tasti rapidi delle unità e anello dei bersagli.';
L['Test Device'] = 'Testa dispositivo';
L['Texture'] = 'Texture';
L['The analog input for forward/back movement.'] = "L'input analogico per il movimento avanti/indietro.";
L['The analog input for left/right Camera Yaw "look" feature.'] = "L'input analogico per la funzione «sguardo» di imbardata sinistra/destra della telecamera.";
L['The analog input for left/right Camera Yaw.'] = "L'input analogico per l'imbardata sinistra/destra della telecamera.";
L['The analog input for left/right movement.'] = "L'input analogico per il movimento sinistra/destra.";
L['The analog input for up/down Camera Pitch "look" feature.'] = "L'input analogico per la funzione «sguardo» di beccheggio su/giù della telecamera.";
L['The analog input for up/down Camera Pitch.'] = "L'input analogico per il beccheggio su/giù della telecamera.";
L['The configuration is accessible by the chat command %s or from the game menu.'] = 'La configurazione è accessibile tramite il comando di chat %s o dal menù di gioco.';
L['The game drops the modifier from a combination that has no binding and fires the unmodified button instead. This holds those combinations empty, so a held modifier always swaps the binding set.'] = 'Il gioco toglie il modificatore da una combinazione senza assegnazione e attiva invece il pulsante non modificato. Questa opzione mantiene vuote tali combinazioni, così un modificatore tenuto premuto cambia sempre il set di assegnazioni.';
L['The micro menu with shortcuts and bag slots, opened by a notch or by mouse over.'] = 'Il micro menu con scorciatoie e slot delle borse, aperto da una tacca o al passaggio del mouse.';
L['The modifier can be used to nudge the cursor position with the directional pad.'] = 'Il modificatore può essere usato per spostare la posizione del cursore con il pad direzionale.';
L['The modifier can be used to scroll together with the directional pad.'] = 'Il modificatore può essere usato per scorrere insieme al pad direzionale.';
L['The notch that opens the toolbar.'] = 'La tacca che apre la barra degli strumenti.';
L['The quick menu binding can be used to close the menu as well.'] = 'La scorciatoia del menù rapido può essere usata anche per chiudere il menù.';
L["The Reticle style shows the game's own swing timer instead."] = 'Lo stile Reticolo mostra invece il timer dei colpi del gioco.';
L['The time it takes to transition from idle camera control to auto-adjustment (FOAS).'] = 'Il tempo necessario per passare dal controllo telecamera inattivo alla regolazione automatica (FOAS).';
L['Thickness'] = 'Spessore';
L['Thickness in scaled pixel units.'] = 'Spessore in unità pixel scalate.';
L['Thickness of the divider.'] = 'Spessore del divisore.';
L['This button is necessary to use or sell an item directly from your bags.'] = 'Questo pulsante è necessario per usare o vendere un oggetto direttamente dalle tue borse.';
L['This character'] = 'Questo personaggio';
L['This feature is only available in Classic.'] = 'Questa funzione è disponibile solo in Classic.';
L['This only affects gamepad bindings.'] = 'Questo influisce solo sulle scorciatoie del gamepad.';
L['This will not affect your bindings, interface settings or system-wide settings.'] = "Questo non influirà sulle tue scorciatoie, impostazioni dell'interfaccia o impostazioni di sistema.";
L['This will not work with Xbox controllers connected via bluetooth. The Xbox Adapter is required.'] = "Questo non funzionerà con i controller Xbox connessi via Bluetooth. È richiesto l'adattatore Xbox.";
L['Time in milliseconds for the opacity to change from one state to another.'] = "Tempo in millisecondi per il cambio dell'opacità da uno stato all'altro.";
L['Time in seconds to automatically hide centered cursor.'] = 'Tempo in secondi per nascondere automaticamente il cursore centrato.';
L['Time in seconds to enable free cursor.'] = 'Tempo in secondi per abilitare il cursore libero.';
L['Time to clear focus after intercepting stick input, in seconds.'] = "Tempo per cancellare il focus dopo aver intercettato l'input dello stick, in secondi.";
L['Timeframe to catch a binding in the configuration, in seconds.'] = 'Finestra temporale per catturare una scorciatoia nella configurazione, in secondi.';
L['Timeframe to toggle the mouse cursor when double-tapping a selected modifier.'] = 'Finestra temporale per alternare il cursore del mouse quando si fa doppio tap su un modificatore selezionato.';
L['Tint Color'] = 'Colore tinta';
L['Toggle visibility of all modifier flyouts for cluster action bars.'] = 'Alterna la visibilità di tutti i flyout modificatore per le barre delle azioni cluster.';
L['Toggle visibility of all modifier flyouts.'] = 'Alterna la visibilità di tutti i flyout modificatore.';
L['Toolbar'] = 'Barra strumenti';
L['Tooltip'] = 'Tooltip';
L['Tooltip Duration'] = 'Durata del tooltip';
L['Tooltips'] = 'Tooltip';
L['Top Bar Text Format'] = 'Formato del testo della barra superiore';
L['Top Bar Text Visibility'] = 'Visibilità del testo della barra superiore';
L['Top speed of cursor movement.'] = 'Velocità massima del movimento del cursore.';
L['Touch Tap Buttons'] = 'Pulsanti tap tattile';
L['Touch Tap Exclusive Click'] = 'Click esclusivo tap tattile';
L['Touch Tap Max Time'] = 'Tempo massimo tap tattile';
L['Touch Tap Right Click'] = 'Click destro tap tattile';
L['Touchpad'] = 'Touchpad';
L['Transition'] = 'Transizione';
L['Transition time for opacity changes.'] = 'Tempo di transizione per i cambi di opacità.';
L['Travel Time'] = 'Tempo di viaggio';
L['Trigger button actions on press instead of release.'] = 'Attiva le azioni dei pulsanti alla pressione invece che al rilascio.';
L['Triggers'] = 'Grilletti';
L['Turn Character With Camera'] = 'Ruota personaggio con telecamera';
L['Turn your character facing when you turn your camera angle.'] = "Ruota la direzione in cui guarda il tuo personaggio quando ruoti l'angolo della telecamera.";
L['Type of LED color to use for the touchpad.'] = 'Tipo di colore LED da usare per il touchpad.';
L['Types are PlayStation, Xbox, or Generic.'] = 'I tipi sono PlayStation, Xbox o Generico.';
L['Unit Hotkeys'] = 'Scorciatoie unità';
L['Unit Pool'] = 'Pool unità';
L['Unit Targeting'] = 'Selezione unità';
L['Unit Tooltips on Name Plate'] = 'Tooltip unità su targhetta';
L['Units to watch, as lists of unit tokens selected by macro conditions. Use [] for the unconditional fallback.'] = 'Unità da osservare, come elenchi di token selezionati da condizioni macro. Usa [] come alternativa incondizionata.';
L['Unknown device selected.'] = 'Dispositivo sconosciuto selezionato.';
L['Unlimited Navigation'] = 'Navigazione illimitata';
L['Unmapped keyboard key(s) detected:'] = 'Tasto/i della tastiera non mappato/i rilevato/i:';
L['Use a targeting binding to turn a soft target into a hard target.'] = 'Usa una scorciatoia di selezione per trasformare un bersaglio flessibile in un bersaglio fisso.';
L['Use character specific addon settings for this character.'] = 'Usa impostazioni addon specifiche per questo personaggio.';
L['Use Custom Button Set'] = 'Usa set di pulsanti personalizzato';
L['Use Custom Loot Frame'] = 'Usa riquadro bottino personalizzato';
L['Use Default Hotkey Icons'] = 'Usa icone scorciatoia predefinite';
L['Use Focus Mode'] = 'Usa modalità focus';
L['Use Global Loot Tooltip'] = 'Usa tooltip bottino globale';
L['Use Hardware Mouse Cursor'] = 'Usa cursore del mouse hardware';
L['Use Instant Mode'] = 'Usa modalità istantanea';
L['Use On Demand'] = 'Usa su richiesta';
L['Use optimized pathfinding algorithm for cursor movement.'] = 'Usa un algoritmo di ricerca percorsi ottimizzato per il movimento del cursore.';
L['Use press and hold to navigate and use rings. Press, point, release.'] = 'Usa premi e tieni per navigare e usare i menù radiali. Premi, punta, rilascia.';
L['Use Static Mode'] = 'Usa modalità statica';
L['Use the hardware cursor provided by the operating system.'] = 'Usa il cursore hardware fornito dal sistema operativo.';
L['Use together with [@cursor] macros to place reticle spells in a single click.'] = 'Usa insieme alle macro [@cursor] per posizionare incantesimi con mirino in un singolo click.';
L['Used for interacting with the world, at a center-fixed position.'] = 'Usato per interagire con il mondo, in una posizione fissa centrale.';
L['Used when Press and Hold is disabled, and in nested rings.'] = 'Usato quando Tieni premuto è disattivato e negli anelli annidati.';
L['Uses global tint color when transparent.'] = 'Usa il colore tinta globale quando trasparente.';
L['Uses the default hotkey icons instead of the custom icons provided by ConsolePort.'] = 'Usa le icone scorciatoia predefinite invece delle icone personalizzate fornite da ConsolePort.';
L['Utility rings for spells, items and macros, selected with the radial stick.'] = 'Anelli di utilità per incantesimi, oggetti e macro, selezionati con la levetta radiale.';
L['Valid Action Deadzone'] = 'Zona morta azione valida';
L['Value below two may appear interlaced or not at all.'] = 'Un valore inferiore a due può apparire interlacciato o non apparire affatto.';
L['Vertical Offset'] = 'Offset verticale';
L['Vertical offset from anchor point.'] = 'Offset verticale dal punto di ancoraggio.';
L['Vertical offset of the counter text on buttons.'] = 'Offset verticale del testo del contatore sui pulsanti.';
L['Vertical offset of the hotkey icon on group buttons.'] = "Offset verticale dell'icona della scorciatoia sui pulsanti del gruppo.";
L['Vertical offset of the hotkey prompt position, in pixels.'] = 'Offset verticale della posizione del prompt di scorciatoia, in pixel.';
L['Vertical offset of the hotkey text on buttons.'] = 'Offset verticale del testo della scorciatoia sui pulsanti.';
L['Vertical offset of the macro text on buttons.'] = 'Offset verticale del testo della macro sui pulsanti.';
L['Vertical Padding'] = 'Spaziatura verticale';
L['Vertical position of the reticle, centered cursor and targeting, as fraction of screen height.'] = "Posizione verticale di reticolo, cursore centrato e targeting, come frazione dell'altezza dello schermo.";
L['Visibility'] = 'Visibilità';
L['Visibility Condition'] = 'Condizione visibilità';
L['Watch Bar'] = 'Barra di monitoraggio';
L['Watch Bar Backdrop Color'] = 'Colore di sfondo delle barre di monitoraggio';
L['When disabled, a button press will also act as a cursor click.'] = 'Quando disabilitato, una pressione del pulsante agirà anche come click del cursore.';
L['When disabled, rings can only be edited from the ConsolePort settings.'] = 'Quando disabilitato, i menù radiali possono essere modificati solo dalle impostazioni di ConsolePort.';
L['When disabled, you will need to press the accept button to confirm a selection.'] = 'Quando disabilitato, dovrai premere il pulsante di accettazione per confermare una selezione.';
L['When enabled, a tap will act as a button press.'] = 'Quando abilitato, un tap agirà come una pressione del pulsante.';
L['When set to both sticks, cursor only disables when both sticks are used together.'] = 'Quando impostato su entrambi gli stick, il cursore si disabilita solo quando entrambi gli stick vengono usati insieme.';
L['Whether client keybindings should be saved to the server.'] = 'Se le scorciatoie da tastiera del client devono essere salvate sul server.';
L['Whether the keyboard should always be shown or only when a gamepad is active.'] = 'Se la tastiera deve essere sempre mostrata o solo quando un gamepad è attivo.';
L['Whether to save character- and account-scoped variables to the server.'] = 'Se salvare le variabili di personaggio e account sul server.';
L['Which button set to use for unit hotkeys.'] = 'Quale set di pulsanti usare per le scorciatoie unità.';
L['Which modifier to use for modified commands.'] = 'Quale modificatore usare per i comandi modificati.';
L['Which modifier to use for nudging the cursor.'] = 'Quale modificatore usare per spostare il cursore.';
L['Which modifier to use to toggle the mouse cursor when double-tapped.'] = 'Quale modificatore usare per alternare il cursore del mouse al doppio tap.';
L['Which modifier to use with the movement buttons to move the cursor.'] = 'Quale modificatore usare con i pulsanti di movimento per muovere il cursore.';
L['While held down, can simulate dragging by clicking on the directional pad.'] = 'Mentre è tenuto premuto, può simulare il trascinamento cliccando sul pad direzionale.';
L['While the condition is true, the bar shows the slots of the bar its cable is plugged into, and your bindings use those slots. Rules are checked from the top, and the first true rule wins. With no rule true, the bar shows its own slots.'] = "Finché la condizione è vera, la barra mostra gli slot della barra a cui è collegato il suo cavo, e le tue scorciatoie usano quegli slot. Le regole vengono controllate dall'alto, e vince la prima regola vera. Se nessuna regola è vera, la barra mostra i propri slot.";
L['Width'] = 'Larghezza';
L['Width of the artwork.'] = "Larghezza dell'artwork.";
L['Width of the cluster bar.'] = 'Larghezza della barra cluster.';
L['Width of the crosshair, in scaled pixel units.'] = 'Larghezza del mirino, in unità pixel scalate.';
L['Width of the group.'] = 'Larghezza del gruppo.';
L['Width of the key in column units.'] = 'Larghezza del tasto in unità di colonna.';
L['Width of the watch bar.'] = 'Larghezza della barra di monitoraggio.';
L['Wipe Dictionary'] = 'Cancella dizionario';
L['Wired'] = 'Cablato';
L['Works like a regular action bar, which displays the action slots of a specified action page.'] = 'Funziona come una normale barra delle azioni, che mostra gli slot azione di una pagina azione specificata.';
L['World'] = 'Mondo';
L['World interaction helpers: quick menu, loot frame and temporary ability prompts.'] = "Aiuti per l'interazione con il mondo: menu rapido, finestra del bottino e avvisi per abilità temporanee.";
L['X Offset'] = 'Offset X';
L['XP'] = 'XP';
L['XP and reputation bars with a color tint, and the class specific bars.'] = 'Barre di PE e reputazione con una tinta di colore, e le barre specifiche della classe.';
L['XP Bar Color'] = 'Colore barra XP';
L['Y Offset'] = 'Offset Y';
L['Yaw Axis'] = 'Asse imbardata';
L['Yaw-only deadzone for camera, applied before the 2D deadzone.'] = 'Zona morta solo-imbardata per la telecamera, applicata prima della zona morta 2D.';
L['Your bar'] = 'La tua barra';
L['your current loadout'] = 'il tuo loadout attuale';
---------------------------------------------------------------
-- Literal block entries
---------------------------------------------------------------
L['%s is already bound to\n%s\n\nDo you want to change it to\n%s?'] = [[%s è già assegnato a
%s

Vuoi cambiarlo in
%s?]];
L['+ Normal\n- Inverted'] = [[+ Normale
- Invertito]];
L['A modifier gets its own bar, which combines with nothing. With Tap to Latch, double tap to swap to it until tapped again. Without, tap then hold to use it while held.'] = [[Un modificatore ottiene una barra propria, che non si combina con nulla. Con Tocca per bloccare: tocca due volte per passarci fino al tocco successivo. Senza: tocca e poi tieni premuto per usarla finché è premuto.]];
L['Basic redirect cannot route macros or ambiguous spells. Use target mode or focus mode with [@focus] macros to control behavior.'] = [[Il reindirizzamento di base non può instradare macro o incantesimi ambigui. Usa la modalità bersaglio o la modalità focus con macro [@focus] per controllare il comportamento.]];
L['Button or combination used to click when a given condition applies, but act as a normal binding otherwise.'] = [[Pulsante o combinazione usato per cliccare quando una determinata condizione si applica, ma agisce come una normale scorciatoia altrimenti.]];
L['Change how the raid cursor acquires a target. Redirect and focus modes will reroute appropriate spells without changing your target.'] = [[Cambia come il cursore incursione acquisisce un bersaglio. Le modalità di reindirizzamento e focus reinstraderanno gli incantesimi appropriati senza cambiare il tuo bersaglio.]];
L['Choose whether this character, or all characters, use their own loadout and bar settings or the shared ones. Bindings and action bar contents stay per character.'] = [[Scegli se questo personaggio, o tutti i personaggi, usano il proprio loadout e le proprie impostazioni delle barre oppure quelli condivisi. Le assegnazioni dei tasti e il contenuto delle barre delle azioni restano per personaggio.]];
L['Container names are resolved from the global environment. Invalid entries are ignored; if no entry resolves, UIParent is used.'] = [[I nomi dei contenitori vengono risolti dall'ambiente globale. Le voci non valide vengono ignorate; se nessuna voce viene risolta, si usa UIParent.]];
L['Controls when your character transitions from strafing to facing your movement stick direction while in combat. Expressed in degrees, from looking straight forward.'] = [[Controlla quando il tuo personaggio passa dal passo laterale al rivolgersi nella direzione dello stick di movimento durante il combattimento. Espresso in gradi, dal guardare dritto davanti.]];
L['Controls when your character transitions from strafing to facing your movement stick direction while in the air. Expressed in degrees, from looking straight forward.'] = [[Controlla quando il tuo personaggio passa dal passo laterale al rivolgersi nella direzione dello stick di movimento mentre è in aria. Espresso in gradi, dal guardare dritto davanti.]];
L['Controls when your character transitions from strafing to facing your movement stick direction. Expressed in degrees, from looking straight forward.'] = [[Controlla quando il tuo personaggio passa dal passo laterale al rivolgersi nella direzione dello stick di movimento. Espresso in gradi, dal guardare dritto davanti.]];
L['Descending order is canonical: M2M1 is the Ctrl and Shift modifiers held together. Other orders are distinct layers only while Modifier Order is enabled, and the same modifier twice, such as M1M1, is its doubled bar.'] = [[L'ordine decrescente è quello canonico: M2M1 sono i modificatori Ctrl e Maiusc tenuti premuti insieme. Gli altri ordini sono livelli distinti solo quando Ordine modificatori è attivo, e lo stesso modificatore due volte, come M1M1, è la sua barra doppia.]];
L['Drawn on the key in place of its text. Plain text, or a texture or atlas escape sequence. A lua key keeps its label under its name.'] = [[Mostrato sul tasto al posto del suo testo. Testo semplice, oppure una sequenza di escape di texture o atlas. Un tasto lua mantiene la sua etichetta sotto il suo nome.]];
L['Draws a ring around the reticle that fills over each auto attack swing. Dual wield splits it by hand. Dims while the target is out of swing range.'] = [[Disegna un anello attorno al reticolo che si riempie a ogni attacco automatico. Con due armi è diviso per mano. Si attenua mentre il bersaglio è fuori dalla portata del colpo.]];
L["Draws an arrow on the ground from your character at the camera stick's angle while a targeting button is held."] = [[Disegna una freccia a terra dal tuo personaggio nell'angolo dello stick della telecamera mentre un pulsante di bersaglio è tenuto premuto.]];
L['Enable custom mouse handling, automating cursor toggling and timeout while using left and right mouse button emulation.'] = [[Abilita la gestione personalizzata del mouse, automatizzando la commutazione del cursore e il timeout durante l'uso dell'emulazione dei pulsanti sinistro e destro del mouse.]];
L['Equippable items of poor quality will not be sold while your character is below this level.'] = [[Gli oggetti equipaggiabili di qualità scarsa non verranno venduti finché il tuo personaggio è al di sotto di questo livello.]];
L['Explicit only matches hard locked targets through using a targeting binding, while implicit matches targets you attack.'] = [[Esplicito corrisponde solo a bersagli fissi tramite l'uso di una scorciatoia di selezione, mentre implicito corrisponde a bersagli che attacchi.]];
L['Groups button combinations in circular clusters which switch between different actions when modifiers are used.'] = [[Raggruppa le combinazioni di pulsanti in cluster circolari che si alternano tra diverse azioni quando vengono usati i modificatori.]];
L['How far the camera stick must be pushed while a targeting button is held before it picks targets instead of moving the camera.'] = [[Quanto deve essere spinto lo stick della telecamera mentre un pulsante di targeting è premuto prima che scelga i bersagli invece di muovere la telecamera.]];
L['How far the camera stick must ease back from its furthest push before the pick is released, letting the next push select again.'] = [[Quanto deve tornare indietro lo stick della telecamera dalla spinta massima prima che la scelta venga rilasciata, permettendo alla spinta successiva di selezionare di nuovo.]];
L['How flat the ground is drawn under the aim indicator. Lower values match a camera closer to the ground.'] = [[Quanto piatto viene disegnato il terreno sotto l'indicatore di mira. Valori più bassi corrispondono a una telecamera più vicina al terreno.]];
L['Left mouse button emulation toggles center-fixed mode instead of free-roaming mode. Right mouse button emulation toggles free-roaming mode instead of center-fixed mode.'] = [[L'emulazione del pulsante sinistro del mouse alterna la modalità fissa al centro invece della modalità libera. L'emulazione del pulsante destro del mouse alterna la modalità libera invece della modalità fissa al centro.]];
L['Loadout and bar settings are currently %s.\n\n%s for this character, or for all characters? All characters sets the account default, which every character follows unless it has its own choice. The interface will reload. Nothing is deleted.'] = [[Il loadout e le impostazioni delle barre sono attualmente %s.

%s per questo personaggio o per tutti i personaggi? Tutti i personaggi imposta il predefinito dell'account, seguito da ogni personaggio che non abbia una propria scelta. L'interfaccia verrà ricaricata. Nulla viene eliminato.]];
L['Macro condition to enable the click override button. The default condition clicks right mouse button when there is no enemy target.'] = [[Condizione macro per abilitare il pulsante di sostituzione click. La condizione predefinita clicca il pulsante destro del mouse quando non c'è un bersaglio nemico.]];
L['Notch: click the notch or press the binding, and the menu stays open. Hover: the menu slides out while the mouse is over the toolbar and closes shortly after it leaves, at its native size.'] = [[Tacca: fai clic sulla tacca o premi la scorciatoia e il menu resta aperto. Passaggio del mouse: il menu scorre fuori mentre il mouse è sulla barra degli strumenti e si chiude poco dopo che se ne va, a dimensione originale.]];
L['Opacity is expressed in percentage, where 100 is fully visible and 0 is fully transparent. Values outside of the 0-100 range will be clamped.'] = [[L'opacità è espressa in percentuale, dove 100 è completamente visibile e 0 è completamente trasparente. I valori al di fuori dell'intervallo 0-100 saranno limitati.]];
L['Pointer arrow rotates in the direction of travel, and portraits scale up and down on movement.'] = [[La freccia puntatore ruota nella direzione di movimento, e i ritratti si ingrandiscono e rimpiccioliscono durante il movimento.]];
L['Pressing Target Any (Hold) first selects the nearest enemy or friend. The reticle then adjusts the pick while held.'] = [[Premendo Bersaglio qualsiasi (tieni premuto) viene prima selezionato il nemico o alleato più vicino. Il reticolo regola poi la selezione finché il tasto è premuto.]];
L['Radial types with the sticks and face buttons. Grid is a classic keyboard: the d-pad or left stick moves between keys, up from the top row reaches word suggestions, and the cursor, mouse or gyro can point and click.'] = [[Radiale digita con le levette e i pulsanti frontali. Griglia è una tastiera classica: la croce direzionale o la levetta sinistra si spostano tra i tasti, salire dalla riga superiore raggiunge i suggerimenti delle parole, e cursore, mouse o giroscopio possono puntare e cliccare.]];
L['Replaces the default loot frame with a custom version optimized for controller navigation.'] = [[Sostituisce il riquadro bottino predefinito con una versione personalizzata ottimizzata per la navigazione con controller.]];
L['Show group loot rolls in the quick menu, allowing you to roll on items using gamepad buttons while in combat.'] = [[Mostra i tiri di bottino di gruppo nel menù rapido, permettendoti di tirare per gli oggetti usando i pulsanti del gamepad in combattimento.]];
L['Sticks: each stick moves its own pointer over the grid and snaps to the nearest key on release. Gyro: tilt points at a key.'] = [[Levette: ogni levetta muove il proprio puntatore sulla griglia e si aggancia al tasto più vicino al rilascio. Giroscopio: l'inclinazione punta a un tasto.]];
L['Takes the format of...\n'] = [[Prende il formato di…
]];
L['Text the key types. Wrap a lua chunk as <Name: code> to pick from the list it returns. Label changes how the key looks, not what it types.'] = [[Testo digitato dal tasto. Racchiudi un blocco lua come <Name: code> per scegliere dalla lista che restituisce. L'etichetta cambia l'aspetto del tasto, non ciò che digita.]];
L['The bindings underlying the button combinations will be unavailable while the cursor is in use.\n\nModifier can also be configured on a per button basis.'] = [[Le scorciatoie sottostanti alle combinazioni di pulsanti non saranno disponibili mentre il cursore è in uso.

Il modificatore può anche essere configurato per ogni pulsante.]];
L['Timeout clears focus after a set time, deadzone clears focus when stick input is neutral.'] = [[Il timeout cancella il focus dopo un tempo impostato, la zona morta cancella il focus quando l'input dello stick è neutrale.]];
L['Use a custom set of buttons for the game menu, otherwise the button set will be dynamically determined.'] = [[Usa un set personalizzato di pulsanti per il menù di gioco, altrimenti il set di pulsanti sarà determinato dinamicamente.]];
L['Use a shoulder button combined with crosshair for smooth and precise interactions. The click is performed at crosshair or cursor location.'] = [[Usa un pulsante dorsale combinato con il mirino per interazioni fluide e precise. Il click viene eseguito nella posizione del mirino o del cursore.]];
L['Use global game tooltip for loot information, allowing other addons to add information to lootable items.'] = [[Usa il tooltip di gioco globale per le informazioni sul bottino, permettendo ad altri addon di aggiungere informazioni agli oggetti saccheggiabili.]];
L['Watch bars include XP, reputation, honor, artifact power, azerite, and house favor where available.'] = [[Le barre di monitoraggio includono XP, reputazione, onore, potere dell'artefatto, azerite e favore della casa dove disponibile.]];
L['When set to zero, always face your movement stick direction.\nWhen set to max, never face your movement stick direction.'] = [[Quando impostato a zero, guarda sempre la direzione del tuo stick di movimento.
Quando impostato al massimo, non guardare mai la direzione del tuo stick di movimento.]];
L['While disabled, cursor timeout, and toggling between free-roaming and center-fixed cursor are also disabled.'] = [[Mentre è disabilitato, sono disabilitati anche il timeout del cursore e l'alternanza tra cursore libero e fisso al centro.]];
L['Your %s device has separate handling for Bluetooth and wired connection.\nWhich one are you using?'] = [[Il tuo dispositivo %s ha gestione separata per le connessioni Bluetooth e cablate.
Quale stai usando?]];
---------------------------------------------------------------
-- Additional display strings
---------------------------------------------------------------
L['   Vendor: |cFF00FFFF%s|r, Product: |cFF00FFFF%s|r, Config: %s, Battery Level: %s'] = '   Produttore: |cFF00FFFF%s|r, Prodotto: |cFF00FFFF%s|r, Configurazione: %s, Livello batteria: %s';
L['%s was added to your utility ring. Use: %s'] = '%s è stato aggiunto al tuo menù radiale degli strumenti. Usa: %s';
L['%s was removed from your utility ring.'] = '%s è stato rimosso dal tuo menù radiale degli strumenti.';
L['<none>'] = '<nessuno>';
L['A doubled modifier is a bar of its own and cannot be combined with others.'] = 'Un modificatore doppio è una barra a sé e non può essere combinato con altri.';
L['Action Buttons'] = 'Pulsanti azione';
L['Action bar settings have been reset to default.'] = 'Le impostazioni della barra delle azioni sono state ripristinate ai valori predefiniti.';
L['All presets are valid.'] = 'Tutti i preset sono validi.';
L['An override bar is active, can use either vehicle UI or an unskinned override bar.'] = "Una barra di sostituzione è attiva; può usare l'interfaccia veicolo o una barra di sostituzione senza skin.";
L['An override bar is active, used when the specific scenario does not have a vehicle UI.'] = "Una barra di sostituzione è attiva, usata quando lo scenario specifico non ha un'interfaccia veicolo.";
L['Arguments'] = 'Argomenti';
L['Around'] = "Tutt'intorno";
L['Artifact'] = 'Artefatto';
L['Bar'] = 'Barra';
L['Beveled'] = 'Smussato';
L['Bindings are removed from the element.'] = "Le scorciatoie vengono rimosse dall'elemento.";
L['Bindings are set to the element when it is hidden.'] = "Le scorciatoie vengono assegnate all'elemento quando è nascosto.";
L['Bindings are set to the element when it is shown.'] = "Le scorciatoie vengono assegnate all'elemento quando è visibile.";
L['Bindings are set to the element.'] = "Le scorciatoie vengono assegnate all'elemento.";
L['Bluetooth set to %s for %s.'] = 'Bluetooth impostato su %s per %s.';
L['Button set to swap to, where n is the modifier number. Multiple modifiers can be combined.'] = 'Set di pulsanti a cui passare, dove n è il numero del modificatore. Più modificatori possono essere combinati.';
L['Button that emulates the |cff0070ddAlt|r key. Hold this button to swap all your binding sets.'] = 'Pulsante che emula il tasto |cff0070ddAlt|r. Tieni premuto questo pulsante per cambiare tutti i tuoi set di scorciatoie.';
L['Button that emulates the |cff0070ddCtrl|r key. Hold this button to swap your binding set.'] = 'Pulsante che emula il tasto |cff0070ddCtrl|r. Tieni premuto questo pulsante per cambiare il tuo set di scorciatoie.';
L['Button that emulates the |cff0070ddShift|r key. Hold this button to swap your binding set.'] = 'Pulsante che emula il tasto |cff0070ddMaiusc|r. Tieni premuto questo pulsante per cambiare il tuo set di scorciatoie.';
L['Button that emulates |cff0070ddLeft Click|r while controlling the mouse cursor.'] = 'Pulsante che emula il |cff0070ddclic sinistro|r mentre controlli il cursore del mouse.';
L['Button that emulates |cff0070ddRight Click|r while controlling the mouse cursor.'] = 'Pulsante che emula il |cff0070ddclic destro|r mentre controlli il cursore del mouse.';
L['Camera'] = 'Telecamera';
L['Center'] = 'Centro';
L['Changes the opacity of the element based on the condition.'] = "Cambia l'opacità dell'elemento in base alla condizione.";
L['Class'] = 'Classe';
L['Cone'] = 'Cono';
L['Config was applied for your %s device.'] = 'La configurazione è stata applicata al tuo dispositivo %s.';
L['Connected devices:'] = 'Dispositivi connessi:';
L['ConsolePort: upgrading action bar layout...'] = 'ConsolePort: aggiornamento del layout della barra delle azioni...';
L['CtrlShift'] = 'Ctrl+Maiusc';
L['Custom'] = 'Personalizzato';
L['Deadzone'] = 'Zona morta';
L['Device test concluded.'] = 'Test del dispositivo concluso.';
L['Disabled'] = 'Disattivato';
L['DividerLeft'] = 'Divisore sinistro';
L['DividerMid'] = 'Divisore centrale';
L['DividerRight'] = 'Divisore destro';
L['Double scale.'] = 'Scala doppia.';
L['Dragonriding'] = 'Volo Draconico';
L['Dynamic'] = 'Dinamico';
L['Dynamic page number, matching the global page number.'] = 'Numero di pagina dinamico, corrispondente al numero di pagina globale.';
L['Either'] = 'Uno dei due';
L['Empty condition, always true.'] = 'Condizione vuota, sempre vera.';
L['Enabled'] = 'Attivato';
L['Expired ring %s removed from %s.'] = 'Menù radiale scaduto %s rimosso da %s.';
L['Explicit'] = 'Esplicito';
L['Faction'] = 'Fazione';
L['Failed to add new ring with name %s, because it already exists.'] = 'Impossibile aggiungere un nuovo menù radiale con il nome %s, perché esiste già.';
L['Frame %s was added under %s.'] = 'Il riquadro %s è stato aggiunto sotto %s.';
L['Frame %s was registered to %s, but does not exist yet.'] = 'Il riquadro %s è stato registrato in %s, ma non esiste ancora.';
L['Frame %s was removed from %s.'] = 'Il riquadro %s è stato rimosso da %s.';
L['Frame %s was reset.'] = 'Il riquadro %s è stato ripristinato.';
L['Frame owner %s is not eligble. Reason: %s'] = 'Il proprietario del riquadro %s non è idoneo. Motivo: %s';
L['Friendly'] = 'Amichevole';
L['Front'] = 'Frontale';
L['Fully opaque.'] = 'Completamente opaco.';
L['Fully transparent.'] = 'Completamente trasparente.';
L['Global condition for the visibility of the action bar. This is shared across all action bars.'] = 'Condizione globale per la visibilità della barra delle azioni. È condivisa tra tutte le barre delle azioni.';
L['GlyphLayer'] = 'Glifo livello';
L['GlyphShift'] = 'Glifo Maiusc';
L['Group'] = 'Gruppo';
L['Gyro'] = 'Giroscopio';
L['Gyro X'] = 'Giroscopio X';
L['Gyro Y'] = 'Giroscopio Y';
L['Half scale.'] = 'Scala dimezzata.';
L['Half visible.'] = 'Visibile a metà.';
L['Height condition of the texture. Accepts pairs of a macro condition and a height, or a single height.'] = "Condizione di altezza della texture. Accetta coppie di una condizione macro e un'altezza, o una singola altezza.";
L['Hide the action bar(s).'] = 'Nascondi la/le barra/e delle azioni.';
L['Hide the element.'] = "Nascondi l'elemento.";
L['Hold Shift + Left Click to move.'] = 'Tieni premuto Maiusc + clic sinistro per spostare.';
L['Hostile'] = 'Ostile';
L['Implicit'] = 'Implicito';
L['Invalid item removed from %s in slot %d.'] = 'Oggetto non valido rimosso da %s nello slot %d.';
L['Invalid layout data, ignoring changes.'] = 'Dati del layout non validi, modifiche ignorate.';
L['Invalid spell removed from %s in slot %d.'] = 'Incantesimo non valido rimosso da %s nello slot %d.';
L['Keep Character Centered'] = 'Mantieni il personaggio centrato';
L['Keyboard command buttons were restored to your saved choices.'] = 'I pulsanti di comando della tastiera sono stati ripristinati alle tue scelte salvate.';
L['Keyboard dictionary has been reset to default.'] = 'Il dizionario della tastiera è stato ripristinato ai valori predefiniti.';
L['Keyboard dictionary has been wiped.'] = 'Il dizionario della tastiera è stato cancellato.';
L['Keyboard layout has been updated.'] = 'Il layout della tastiera è stato aggiornato.';
L['Large'] = 'Grande';
L['Layout "%s" does not exist.'] = 'Il layout "%s" non esiste.';
L['Left Stick X'] = 'Stick sinistro X';
L['Left Stick Y'] = 'Stick sinistro Y';
L['Left Trigger'] = 'Grilletto sinistro';
L['Modifier condition of the element. Accepts pairs of a macro condition and a modifier.'] = "Condizione di modificatore dell'elemento. Accetta coppie di una condizione macro e un modificatore.";
L['Module selection now lives in the AddOns list; your modules were restored there.'] = "La selezione dei moduli si trova ora nell'elenco degli AddOn; i tuoi moduli sono stati ripristinati lì.";
L['No active config found.'] = 'Nessuna configurazione attiva trovata.';
L['No connected devices found.'] = 'Nessun dispositivo connesso trovato.';
L['NoCombat'] = 'Fuori combattimento';
L['Nomod'] = 'Nessun modificatore';
L['Normal'] = 'Normale';
L['Normal scale.'] = 'Scala normale.';
L['Off'] = 'Spento';
L['Page number to forward to the response handler.'] = 'Numero di pagina da inoltrare al gestore di risposta.';
L['Petring'] = 'Menù radiale compagno';
L['Player'] = 'Giocatore';
L['Player action bar setup.'] = 'Configurazione della barra delle azioni del giocatore.';
L['Player is in a pet battle.'] = 'Il giocatore è in uno scontro tra mascotte.';
L['Possess bar is visible, such as Mind Control or Eyes of the Beast.'] = 'La barra di possessione è visibile, come con Controllo Mentale o Occhi della Bestia.';
L['Prefix for matching a modifier being held.'] = 'Prefisso per riconoscere un modificatore tenuto premuto.';
L['Preset %s cannot be modified.'] = 'Il preset %s non può essere modificato.';
L['Preset %s has been applied.'] = 'Il preset %s è stato applicato.';
L['Preset %s has been created.'] = 'Il preset %s è stato creato.';
L['Preset %s has been deleted.'] = 'Il preset %s è stato eliminato.';
L['Preset %s is not a valid layout.'] = 'Il preset %s non è un layout valido.';
L['Preset icon cannot be empty.'] = "L'icona del preset non può essere vuota.";
L['Preset key %s already exists.'] = 'La chiave del preset %s esiste già.';
L['Preset key cannot be empty.'] = 'La chiave del preset non può essere vuota.';
L['Preset key is unchanged.'] = 'La chiave del preset è invariata.';
L['Preset name cannot be empty.'] = 'Il nome del preset non può essere vuoto.';
L['Raid cursor scan failed due to combat lockdown. Waiting for combat to end...'] = 'Scansione del cursore incursione fallita a causa del blocco di combattimento. In attesa della fine del combattimento...';
L['Redirect'] = 'Reindirizzamento';
L['Reduce Camera Motion'] = 'Riduci movimento telecamera';
L['Removed bindings that cannot be used: %s'] = 'Rimosse le scorciatoie che non possono essere usate: %s';
L['Requires |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r to control each button individually.'] = 'Richiede |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r per controllare ogni pulsante singolarmente.';
L['Resolves to the current override or vehicle page.'] = 'Si risolve nella pagina di sostituzione o veicolo corrente.';
L['Right'] = 'Destra';
L['Right Stick X'] = 'Stick destro X';
L['Right Stick Y'] = 'Stick destro Y';
L['Right Trigger'] = 'Grilletto destro';
L['Rings settings have been reset to default.'] = 'Le impostazioni dei menù radiali sono state ripristinate ai valori predefiniti.';
L['Scales the element to the applicable scale.'] = "Ridimensiona l'elemento alla scala applicabile.";
L['Selected page 1 (default)'] = 'Pagina 1 selezionata (predefinita)';
L['Selected page 2'] = 'Pagina 2 selezionata';
L['Selected page 3'] = 'Pagina 3 selezionata';
L['Selected page 4'] = 'Pagina 4 selezionata';
L['Selected page 5'] = 'Pagina 5 selezionata';
L['Selected page 6'] = 'Pagina 6 selezionata';
L['Sends the resulting page to the response handler for post-processing.'] = 'Invia la pagina risultante al gestore di risposta per la post-elaborazione.';
L['Sets or unsets applicable bindings to the element.'] = "Assegna o rimuove le scorciatoie applicabili all'elemento.";
L['Sets the height of the texture to the applicable value.'] = "Imposta l'altezza della texture al valore applicabile.";
L['Sets the resulting page to the action headers, which in turn update the action buttons.'] = 'Imposta la pagina risultante sugli header di azione, che a loro volta aggiornano i pulsanti azione.';
L['Sets the visibility of all action bar components based on the result of the condition.'] = 'Imposta la visibilità di tutti i componenti della barra delle azioni in base al risultato della condizione.';
L['Sets the width of the texture to the applicable value.'] = 'Imposta la larghezza della texture al valore applicabile.';
L['Settings have been reset to default.'] = 'Le impostazioni sono state ripristinate ai valori predefiniti.';
L['Shift'] = 'Maiusc';
L['Shorthand for no modifiers.'] = 'Abbreviazione per nessun modificatore.';
L['Shorthand for the Alt modifier.'] = 'Abbreviazione per il modificatore Alt.';
L['Shorthand for the Ctrl modifier.'] = 'Abbreviazione per il modificatore Ctrl.';
L['Shorthand for the Shift modifier.'] = 'Abbreviazione per il modificatore Maiusc.';
L['Show Buffs'] = 'Mostra benefici';
L['Show Debuffs'] = 'Mostra penalità';
L['Show the action bar(s).'] = 'Mostra la/le barra/e delle azioni.';
L['Show the element.'] = "Mostra l'elemento.";
L['Shows or hides the element based on the condition.'] = "Mostra o nasconde l'elemento in base alla condizione.";
L['Skipped layout element %s: %s'] = 'Elemento del layout %s saltato: %s';
L['Snap'] = 'Aggancio';
L['Stance/Form 1'] = 'Posa/Forma 1';
L['Stance/Form 2'] = 'Posa/Forma 2';
L['Stance/Form 3'] = 'Posa/Forma 3';
L['Stance/Form 4'] = 'Posa/Forma 4';
L['States'] = 'Stati';
L['Static page number to swap to.'] = 'Numero di pagina statico a cui passare.';
L['Swaps the buttons to show the applicable modifier.'] = 'Cambia i pulsanti per mostrare il modificatore applicabile.';
L['Tapping the same modifier twice needs the Doubled Bar option enabled.'] = "Toccare due volte lo stesso modificatore richiede l'opzione Barra doppia attiva.";
L['Temporarily shapeshifted, but not forms or stances that have their own action bar.'] = 'Mutaforma temporanea, escluse le forme o le pose che hanno una propria barra delle azioni.';
L['TextureAtlas'] = 'Texture da atlante';
L['TextureID'] = 'Texture da ID';
L['TexturePath'] = 'Texture da percorso';
L['That button is reserved for %s.'] = 'Quel pulsante è riservato a %s.';
L['The import data contains some outdated content. It will not be imported.'] = 'I dati di importazione contengono contenuti obsoleti. Non verranno importati.';
L['The import data is invalid.'] = 'I dati di importazione non sono validi.';
L['The resulting page number to set on the action headers.'] = 'Il numero di pagina risultante da impostare sugli header di azione.';
L['The resulting value from the condition handler.'] = 'Il valore risultante dal gestore della condizione.';
L['The same modifier twice is its doubled bar, reached by double tapping it.'] = 'Lo stesso modificatore due volte è la sua barra doppia, raggiunta toccandolo due volte.';
L['This action will remove all your saved settings and reload your interface.'] = "Questa azione rimuoverà tutte le tue impostazioni salvate e ricaricherà l'interfaccia.";
L['Those modifiers do not form a layer that can be bound.'] = 'Quei modificatori non formano un livello a cui si possano assegnare scorciatoie.';
L['Tints the texture with the applicable color.'] = 'Tinge la texture con il colore applicabile.';
L['TouchPad X'] = 'Touchpad X';
L['TouchPad Y'] = 'Touchpad Y';
L['Unknown command |cFF00FFFF%s|r.'] = 'Comando sconosciuto |cFF00FFFF%s|r.';
L['Usage: |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r'] = 'Uso: |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r';
L['Validating preset %s...'] = 'Convalida del preset %s...';
L['Value %s set at %s.'] = 'Valore %s impostato in %s.';
L['Value found for %s:'] = 'Valore trovato per %s:';
L['Value not found for %s.'] = 'Valore non trovato per %s.';
L['Variable |cFFFFFFFF%s|r reset to default.'] = 'Variabile |cFFFFFFFF%s|r ripristinata al valore predefinito.';
L['Variable |cFFFFFFFF%s|r updated to:'] = 'Variabile |cFFFFFFFF%s|r aggiornata a:';
L['Vehicle'] = 'Veicolo';
L['Vehicle UI is active.'] = "L'interfaccia veicolo è attiva.";
L['VehicleL'] = 'Veicolo sinistra';
L['VehicleR'] = 'Veicolo destra';
L['Watchbar'] = 'Barra di monitoraggio';
L['Width condition of the texture. Accepts pairs of a macro condition and a width, or a single width.'] = 'Condizione di larghezza della texture. Accetta coppie di una condizione macro e una larghezza, o una singola larghezza.';
L['Your gamepad configuration has changed.'] = 'La configurazione del tuo gamepad è cambiata.';
---------------------------------------------------------------
-- Additional block entries (multi-line values)
---------------------------------------------------------------
L['A simple value (number, string, boolean) to forward to the response handler where the real action page number is calculated.'] = [[Un valore semplice (numero, stringa, booleano) da inoltrare al gestore di risposta, dove viene calcolato il numero effettivo della pagina azione.]];
L['Binding override condition of the element. Accept pairs of a macro condition and an override state, or a single override state.'] = [[Condizione di sostituzione delle scorciatoie dell'elemento. Accetta coppie di una condizione macro e uno stato di sostituzione, o un singolo stato di sostituzione.]];
L['Dynamic will use the button set that does not conflict with your |cff0070ddL[Target Unit Frames (Hold)]|r binding.'] = [[«Dinamico» userà il set di pulsanti che non entra in conflitto con la tua scorciatoia |cff0070ddL[Target Unit Frames (Hold)]|r.]];
L['E.g. |cff0070dd[group:party] party1-4, player [] player|r watches your party while grouped, otherwise only yourself.'] = [[Es. |cff0070dd[group:party] party1-4, player [] player|r osserva il tuo gruppo quando sei in gruppo, altrimenti solo te stesso.]];
L['Error while compiling:\n%s'] = [[Errore durante la compilazione:
%s]];
L['Failed to load %s. Reason: %s\nPlease check your installation.'] = [[Impossibile caricare %s. Motivo: %s
Controlla la tua installazione.]];
L['Failed to set binding %s to %s.\nPlease report this bug using in-game customer support.\nSteps to resolve for now:\n1. Backup bindings.\n2. Exit the game completely.\n3. Remove WTF/Account/%s/bindings-cache.wtf.\n4. Restart the game and restore bindings from backup.'] = [[Impossibile assegnare la scorciatoia %s a %s.
Segnala questo bug tramite l'assistenza clienti in gioco.
Passaggi per risolvere nel frattempo:
1. Esegui un backup delle scorciatoie.
2. Esci completamente dal gioco.
3. Rimuovi WTF/Account/%s/bindings-cache.wtf.
4. Riavvia il gioco e ripristina le scorciatoie dal backup.]];
L['File condition of the texture. Accepts pairs of a macro condition and an atlas name or texture path, or a single atlas name or texture path.'] = [[Condizione file della texture. Accetta coppie di una condizione macro e un nome di atlante o percorso di texture, o un singolo nome di atlante o percorso di texture.]];
L['Global condition of the action bar page. Accepts pairs of a macro condition and a page number, or a single page number.'] = [[Condizione globale della pagina della barra delle azioni. Accetta coppie di una condizione macro e un numero di pagina, o un singolo numero di pagina.]];
L['Global post-processing in Lua of the action bar page condition. This is shared across all action bars and systems. Restricted environment API only.'] = [[Post-elaborazione globale in Lua della condizione di pagina della barra delle azioni. È condivisa tra tutte le barre delle azioni e i sistemi. Solo API dell'ambiente ristretto.]];
L['Invalid item removed from %s:\nID: %s\nLink: %s'] = [[Oggetto non valido rimosso da %s:
ID: %s
Link: %s]];
L['Invalid raid cursor filter:\n%s\nThe default filter has been applied.'] = [[Filtro del cursore incursione non valido:
%s
È stato applicato il filtro predefinito.]];
L['Invalid spell removed from %s:\nID: %s\nLink: %s'] = [[Incantesimo non valido rimosso da %s:
ID: %s
Link: %s]];
L['Method execution failed in %s handler:\n%s'] = [[Esecuzione del metodo fallita nel gestore %s:
%s]];
L['Opacity condition of the element. Accepts pairs of a macro condition and an opacity in percentage, or a single opacity value.'] = [[Condizione di opacità dell'elemento. Accetta coppie di una condizione macro e un'opacità in percentuale, o un singolo valore di opacità.]];
L['Page condition of the element. Accepts pairs of a macro condition and a page identifier, or a single page number.'] = [[Condizione di pagina dell'elemento. Accetta coppie di una condizione macro e un identificatore di pagina, o un singolo numero di pagina.]];
L['Raid cursor filter failed a test:\n%s\nThe default filter has been applied.'] = [[Il filtro del cursore incursione non ha superato un test:
%s
È stato applicato il filtro predefinito.]];
L['Scale condition of the element. Accepts pairs of a macro condition and a scale in percentage, or a single scale value.'] = [[Condizione di scala dell'elemento. Accetta coppie di una condizione macro e una scala in percentuale, o un singolo valore di scala.]];
L['Script execution failed in %s handler:\n%s'] = [[Esecuzione dello script fallita nel gestore %s:
%s]];
L['Shows the applicable atlas or texture file. A value containing a slash is a texture path, anything else is an atlas name.'] = [[Mostra l'atlante o il file di texture applicabile. Un valore che contiene una barra è un percorso di texture, qualsiasi altra cosa è un nome di atlante.]];
L['Swaps the buttons to the applicable page, with the formula:\nslotID = (page - 1) * slots + offset + i'] = [[Cambia i pulsanti alla pagina applicabile, con la formula:
slotID = (page - 1) * slots + offset + i]];
L['Takes the format of...\n|cFF3FC7EB[condition] Preset Name; nil|r\n\nAuto-saved presets are named "Character (Specialization) Realm", using class instead of specialization on Classic.\n\nThe preset loads outside of combat when the condition applies. Character presets take precedence over device presets.'] = [[Prende il formato di...
|cFF3FC7EB[condizione] Nome preset; nil|r

I preset salvati automaticamente si chiamano "Personaggio (Specializzazione) Reame", usando la classe al posto della specializzazione su Classic.

Il preset viene caricato fuori dal combattimento quando la condizione si applica. I preset del personaggio hanno la precedenza sui preset del dispositivo.]];
L['Takes the format of...\n|cff0070dd[condition] angle; nil|r\n...where each condition/angle is separated by a semicolon, and "nil" clears the override.'] = [[Prende il formato di...
|cff0070dd[condizione] angolo; nil|r
...dove ogni condizione/angolo è separato da un punto e virgola, e "nil" annulla la sostituzione.]];
L['Takes the format of...\n|cff0070dd[condition] bindingID; nil|r\n...where each condition/binding is separated by a semicolon, and "nil" clears the override.'] = [[Prende il formato di...
|cff0070dd[condizione] bindingID; nil|r
...dove ogni condizione/scorciatoia è separata da un punto e virgola, e "nil" annulla la sostituzione.]];
L['Vertex color condition of the texture. Accepts pairs of a macro condition and a hexadecimal color, or a single color.'] = [[Condizione del colore dei vertici della texture. Accetta coppie di una condizione macro e un colore esadecimale, o un singolo colore.]];
L['Visibility condition of the element. Accepts pairs of a macro condition and a visibility state, or a single visibility state.'] = [[Condizione di visibilità dell'elemento. Accetta coppie di una condizione macro e uno stato di visibilità, o un singolo stato di visibilità.]];
L['|cff0070ddL[Aim With Reticle]|r targets the unit under the reticle on release, unless a hotkey was pressed.'] = '|cff0070ddL[Aim With Reticle]|r seleziona l\'unità sotto il reticolo al rilascio, a meno che non sia stato premuto un tasto rapido.';
L['|cff0070ddnode|r is the current frame under scrutinization.\n|cff0070ddunit|r is the current unit ID for the frame.'] = [[|cff0070ddnode|r è il riquadro attualmente in esame.
|cff0070ddunit|r è l'ID unità corrente del riquadro.]];
---------------------------------------------------------------
-- Option values
---------------------------------------------------------------
L['ADD'] = 'Additivo';
L['BACKGROUND'] = 'Sfondo';
L['BLEND'] = 'Fusione';
L['BOTTOM'] = 'In basso';
L['BOTTOMLEFT'] = 'In basso a sinistra';
L['BOTTOMRIGHT'] = 'In basso a destra';
L['CENTER'] = 'Centro';
L['DIALOG'] = 'Finestra di dialogo';
L['DOWN'] = 'Giù';
L['FULLSCREEN'] = 'Schermo intero';
L['FULLSCREEN_DIALOG'] = 'Dialogo a schermo intero';
L['HIGH'] = 'Alto';
L['HORIZONTAL'] = 'Orizzontale';
L['KBM'] = 'Tastiera e mouse';
L['LEFT'] = 'Sinistra';
L['LOW'] = 'Basso';
L['MEDIUM'] = 'Medio';
L['MONOCHROME'] = 'Monocromatico';
L['OUTLINE'] = 'Contorno';
L['RIGHT'] = 'Destra';
L['THICKOUTLINE'] = 'Contorno spesso';
L['TOOLTIP'] = 'Tooltip';
L['TOP'] = 'In alto';
L['TOPLEFT'] = 'In alto a sinistra';
L['TOPRIGHT'] = 'In alto a destra';
L['UP'] = 'Su';
L['VERTICAL'] = 'Verticale';
L['ALT'] = 'Alt';
L['CTRL'] = 'Ctrl';
L['SHIFT'] = 'Maiusc';
L['ALT-CTRL'] = 'Alt-Ctrl';
L['ALT-SHIFT'] = 'Alt-Maiusc';
L['CTRL-SHIFT'] = 'Ctrl-Maiusc';
---------------------------------------------------------------
-- Cluster designs
---------------------------------------------------------------
L['Beveled Silver'] = 'Argento smussato';
L['Round Silver'] = 'Argento rotondo';
L['Round Gold'] = 'Oro rotondo';
L['Hex Gold'] = 'Oro esagonale';
L['Squared Gold'] = 'Oro quadrato';
L['Cluster - %s'] = 'Cluster - %s';
L['Cluster - Orthodox'] = 'Cluster - Ortodosso';
L['Cluster Design'] = 'Stile del cluster';
L['Choose the shape and finish of the cluster buttons. Gold designs also style the pet ring.'] = 'Scegli la forma e la finitura dei pulsanti del cluster. Gli stili dorati si applicano anche al menù radiale compagno.';
L['Cooldown Swipe Color'] = 'Colore scorrimento recupero';
L['Color and opacity of regular cooldown and swing timer shading.'] = "Colore e opacità dell'ombreggiatura dei tempi di recupero normali e del timer dei colpi.";
L['Global Cooldown Swipe Color'] = 'Colore scorrimento recupero globale';
L['Color and opacity of the global cooldown shading on cluster buttons.'] = "Colore e opacità dell'ombreggiatura del tempo di recupero globale sui pulsanti del cluster.";

---------------------------------------------------------------
-- Setup guide, shortcuts and paging
---------------------------------------------------------------
L['%d buttons'] = '%d pulsanti';
L['%d degrees'] = '%d gradi';
L['%s held'] = '%s premuto';
L['%s in that order'] = "%s in quest'ordine";
L['A button is one line: its name, x and y, then optional anchors and settings.'] = 'Un pulsante occupa una riga: nome, x e y, poi ancoraggi e impostazioni facoltativi.';
L['A button prompt appears on each unit frame.'] = 'Su ogni riquadro unità appare un prompt con dei pulsanti.';
L['A classic keyboard. The d-pad moves between keys.'] = 'Una tastiera classica. La croce direzionale sposta la selezione tra i tasti.';
L['A cursor appears on your unit frames.'] = 'Un cursore appare sui tuoi riquadri unità.';
L['A good second targeting button, or the main one in relaxed play.'] = 'Un buon secondo pulsante di selezione bersaglio, o quello principale se giochi in modo rilassato.';
L['A loot window you step through with the d-pad.'] = 'Una finestra del bottino che scorri con la croce direzionale.';
L['A position is written as anchor, x and y. A second anchor before x is the anchor on the parent.'] = "Una posizione si scrive come ancoraggio, x e y. Un secondo ancoraggio prima di x è quello sull'elemento genitore.";
L['A short briefing when you learn an ability.'] = "Una breve spiegazione quando impari un'abilità.";
L['A short press of Target Friendly (Hold) or Target Hostile (Hold) selects the nearest friend or enemy. A longer hold only aims.'] = [[Una pressione breve di Bersaglio alleato (tieni premuto) o Bersaglio ostile (tieni premuto) seleziona l'alleato o il nemico più vicino. Una pressione più lunga serve solo a mirare.]];
L['A short press targets the nearest enemy.'] = 'Una pressione breve prende di mira il nemico più vicino.';
L['A short press targets the nearest friend.'] = "Una pressione breve prende di mira l'alleato più vicino.";
L['Action Bar Paging Ranges'] = 'Intervalli di paginazione barre azioni';
L['Action Bar Paging Sets'] = 'Set di paginazione barre azioni';
L['Action Page %d'] = 'Pagina azioni %d';
L['Add this modifier to the ones held, or take it away.'] = 'Aggiunge questo modificatore a quelli premuti, o lo rimuove.';
L['After %s is pressed, the bright buttons do something else until it is pressed again. The rest keep their binding.'] = [[Dopo aver premuto %s, i pulsanti illuminati fanno altro finché non viene premuto di nuovo. Gli altri mantengono la loro assegnazione.]];
L['Aim'] = 'Mira';
L['Aim at enemies with the reticle. Release to target the one it picked.'] = 'Mira ai nemici con il reticolo. Rilascia per prendere di mira quello scelto.';
L['Aim at friends with the reticle. Release to target the one it picked.'] = 'Mira agli alleati con il reticolo. Rilascia per prendere di mira quello scelto.';
L['An element starts with its type and name. Settings follow as name = value, and only those that differ from the default are listed.'] = [[Un elemento inizia con tipo e nome. Seguono le impostazioni nel formato nome = valore, e sono elencate solo quelle diverse dal predefinito.]];
L['and %d more'] = 'e altri %d';
L['Apply all'] = 'Applica tutto';
L['Backpedal Threshold'] = 'Soglia di retromarcia';
L['Bar page'] = 'Pagina barra';
L['Below this value, your character walks backwards and keeps facing ahead.\nWhen set to zero, always turn around.'] = [[Sotto questo valore, il tuo personaggio cammina all'indietro continuando a guardare avanti.
Se impostato a zero, si gira sempre.]];
L['Binding this button carries while the shortcuts binding is held.'] = 'Assegnazione che questo pulsante ha mentre il tasto delle scorciatoie è premuto.';
L['Bindings the buttons carry while the shortcuts binding is held.'] = 'Assegnazioni che i pulsanti hanno mentre il tasto delle scorciatoie è premuto.';
L['Blank'] = 'Vuoto';
L['Both hold buttons are on the left side. Your left hand swaps sets and your right hand presses.'] = 'Entrambi i pulsanti da tenere premuti sono a sinistra. La mano sinistra cambia set e la destra preme.';
L['Both Target Holds Open Shortcuts'] = 'I due bersagli insieme aprono le scorciatoie';
L['Bound to'] = 'Assegnato a';
L['Choose Binding'] = 'Scegli assegnazione';
L['Choose your features'] = 'Scegli le funzioni';
L['Clears all gamepad bindings, including the game defaults. The menu button and your mouse clicks stay, and keyboard bindings are left as they are.'] = [[Cancella tutte le assegnazioni del gamepad, comprese quelle predefinite del gioco. Il pulsante del menu e i clic del mouse restano, e le assegnazioni della tastiera non vengono toccate.]];
L['Click'] = 'Clic';
L['Click buttons'] = 'Pulsanti di clic';
L['Closes the menu or window.'] = 'Chiude il menu o la finestra.';
L['ConsolePort has %d settings. Only these differ from the defaults on your gamepad.'] = 'ConsolePort ha %d impostazioni. Solo queste sono diverse dai valori predefiniti sul tuo gamepad.';
L['ConsolePort has %d settings. Your gamepad uses the default for every one of them, so there is nothing to apply here.'] = [[ConsolePort ha %d impostazioni. Il tuo gamepad usa il valore predefinito per tutte, quindi qui non c'è nulla da applicare.]];
L['Context'] = 'Contesto';
L['Controls when pulling the movement stick back turns your character around. Expressed as a fraction of your total movement stick radius.'] = [[Controlla quando tirare indietro lo stick di movimento fa girare il personaggio. Espresso come frazione del raggio totale dello stick di movimento.]];
L['Custom slot ranges used as paging targets.'] = 'Intervalli di slot personalizzati usati come destinazioni della paginazione.';
L['Customizable bindings for your gamepad. Every bar pages as a set.'] = 'Assegnazioni personalizzabili per il tuo gamepad. Tutte le barre cambiano pagina insieme come un set.';
L['Customizable bindings for your gamepad. Only the main bar pages.'] = 'Assegnazioni personalizzabili per il tuo gamepad. Solo la barra principale cambia pagina.';
L['Detected'] = 'Rilevato';
L['Doubled bar of %s'] = 'Barra doppia di %s';
L['Enemies'] = 'Nemici';
L['Every cable can be moved later in Settings, under Action Bar Paging.'] = 'Ogni cavo può essere spostato in seguito nelle Impostazioni, in Paginazione delle barre delle azioni.';
L['Every element of the layout as text. Edit it, then save to rebuild the action bars from it.'] = 'Tutti gli elementi del layout in forma di testo. Modificalo, poi salva per ricreare le barre delle azioni.';
L['Face the enemy you want. The one nearest the middle of the cone is picked.'] = 'Rivolgiti verso il nemico che vuoi. Viene scelto quello più vicino al centro del cono.';
L['Fade out the action bars while the legend is shown.'] = 'Sfuma le barre delle azioni mentre è visibile la legenda.';
L['First hold button'] = 'Primo pulsante da tenere';
L['For your %s'] = 'Per il tuo %s';
L['Gamepad Backend'] = 'Backend gamepad';
L['Give every button the binding it carries by default.'] = 'Ridà a ogni pulsante la sua assegnazione predefinita.';
L['Held together with Target Friendly, it opens the shortcuts.'] = 'Tenuto premuto insieme a Bersaglio alleato, apre le scorciatoie.';
L['Held together with Target Hostile, it opens the shortcuts.'] = 'Tenuto premuto insieme a Bersaglio ostile, apre le scorciatoie.';
L['Hide Action Bars Behind Legend'] = 'Nascondi barre azioni dietro la legenda';
L['Highlights the pick. Release to change your target.'] = 'Evidenzia la scelta. Rilascia per cambiare bersaglio.';
L['Hold'] = 'Tieni premuto';
L['Hold %s and press %s or %s to change the bar page.'] = 'Tieni premuto %s e premi %s o %s per cambiare la pagina della barra.';
L['Hold %s and press up or down to scroll a list.'] = 'Tieni premuto %s e premi su o giù per scorrere un elenco.';
L['Hold %s and use the d-pad to shift the pointer slightly.'] = 'Tieni premuto %s e usa la croce direzionale per spostare leggermente il puntatore.';
L['Hold and click'] = 'Tenere e clic';
L['Hold buttons'] = 'Pulsanti da tenere';
L['Hold buttons are your modifiers: hold one and every button swaps to another set. Click buttons are your mouse clicks. Pick a preset, or set each button yourself on the right.'] = [[I pulsanti da tenere sono i tuoi modificatori: tienine premuto uno e tutti i pulsanti passano a un altro set. I pulsanti di clic sono i clic del mouse. Scegli un preset, o imposta ogni pulsante a destra.]];
L['Hold one and the bar shows the spells of that set.'] = 'Tienine premuto uno e la barra mostra gli incantesimi di quel set.';
L['Hold the button of a ring to show it.'] = 'Tieni premuto il pulsante di un menù radiale per mostrarlo.';
L['Hold to continue'] = 'Tieni premuto per continuare';
L['Hold to go back'] = 'Tieni premuto per tornare';
L['Holding %s'] = 'Tenendo %s';
L['Holding Target Friendly and Target Hostile at the same time counts as holding the shortcuts binding.'] = 'Tenere premuti Bersaglio alleato e Bersaglio ostile insieme equivale a tenere premuto il tasto delle scorciatoie.';
L['How fast the stick zooms the camera, in yards per second at full tilt.'] = 'Velocità con cui la levetta esegue lo zoom della telecamera, in iarde al secondo a inclinazione massima.';
L['How it works'] = 'Come funziona';
L['How you target'] = 'Come selezioni i bersagli';
L['How your bars change'] = 'Come cambiano le barre';
L['If a line cannot be read, nothing is applied and the line is selected.'] = 'Se una riga non può essere letta, non viene applicato nulla e la riga viene selezionata.';
L['In combat you always strafe and walk backwards, so you keep facing ahead. Out of combat you run where the stick points.'] = [[In combattimento ti muovi sempre con il passo laterale e all'indietro, continuando a guardare avanti. Fuori dal combattimento corri dove punta la levetta.]];
L['Keep the binding this button carries now.'] = "Mantieni l'assegnazione che questo pulsante ha ora.";
L['Keyboard keys'] = 'Tasti della tastiera';
L['Keys sent by paddles or remapping software show up here.'] = 'Qui compaiono i tasti inviati da palette o software di rimappatura.';
L['Layout Text'] = 'Testo del layout';
L['Left click'] = 'Clic sinistro';
L['Left stick'] = 'Levetta sinistra';
L['Left stick click is your left click. Right stick click is your right click.'] = 'Il clic della levetta sinistra è il clic sinistro. Il clic della levetta destra è il clic destro.';
L['Legend Delay'] = 'Ritardo legenda';
L['Line %d: %s'] = 'Riga %d: %s';
L['LT, RT and both together each hold a bar of eight buttons. The d-pad alone is a quick bar. LB and RB target friends and enemies, and held together they open the shortcuts.'] = [[LT, RT e i due insieme tengono ciascuno una barra di otto pulsanti. La croce direzionale da sola è una barra rapida. LB e RB selezionano alleati e nemici, e premuti insieme aprono le scorciatoie.]];
L['Most gamepads play well on the default settings. Some work better with a few of them changed. Continue without applying to keep your own.'] = [[La maggior parte dei gamepad funziona bene con le impostazioni predefinite. Alcuni vanno meglio cambiandone qualcuna. Continua senza applicare per tenere le tue.]];
L['Move both sticks and press each button. Everything the game receives lights up here.'] = 'Muovi entrambe le levette e premi ogni pulsante. Tutto ciò che il gioco riceve si illumina qui.';
L['Native'] = 'Nativo';
L['Never strafes or walks backwards. You always run where the stick points.'] = 'Niente passo laterale né retromarcia. Corri sempre dove punta la levetta.';
L['New abilities'] = 'Nuove abilità';
L['No button changes the bar page yet. Bind %s to change it.'] = 'Nessun pulsante cambia ancora la pagina della barra. Assegna %s per cambiarla.';
L['No buttons bound. Build your own from scratch.'] = 'Nessun pulsante assegnato. Crea la tua configurazione da zero.';
L['No free macro slot for %s.'] = 'Nessuno slot macro libero per %s.';
L['none'] = 'nessuno';
L['None of these has a button yet. Pick one to see how it works and to give it a button.'] = 'Nessuno di questi ha ancora un pulsante. Scegline uno per vedere come funziona e dargli un pulsante.';
L['Not bound'] = 'Non assegnato';
L['Not installed'] = 'Non installato';
L['Not moved yet'] = 'Non ancora mosso';
L['Nothing held'] = 'Nulla premuto';
L['Now'] = 'Ora';
L['Nudge'] = 'Spinta';
L['Number of action bar pages the previous and next page bindings step through, starting from the first.'] = 'Numero di pagine della barra delle azioni scorse dai comandi di pagina precedente e successiva, a partire dalla prima.';
L['Off after reload'] = 'Spento dopo ricarica';
L['On'] = 'Acceso';
L['One bar for each stance or form'] = 'Una barra per ogni posa o forma';
L['One hold button under each index finger. Your bumpers stay free for other bindings.'] = 'Un pulsante da tenere sotto ciascun indice. I dorsali restano liberi per altre assegnazioni.';
L['One set of bars. Only the main bar changes, for stances, vehicles and possession.'] = 'Un solo set di barre. Cambia solo la barra principale, per pose, veicoli e possessione.';
L['Open a menu'] = 'Apri un menu';
L['Opens the menu of an item or spell.'] = 'Apre il menu di un oggetto o incantesimo.';
L['Original'] = 'Originale';
L['Paddles %d to %d as keys'] = 'Palette da %d a %d come tasti';
L['Pages'] = 'Pagine';
L['Paging rules of action bars.'] = 'Regole di paginazione delle barre delle azioni.';
L['Pick a starting layout'] = 'Scegli un layout iniziale';
L['Pick a style or set the two angles yourself. Highlight a style and move the left stick to try it.'] = 'Scegli uno stile o imposta tu i due angoli. Evidenzia uno stile e muovi la levetta sinistra per provarlo.';
L['Pick your gamepad'] = 'Scegli il tuo gamepad';
L['Picks a friend near you, then the next one along.'] = 'Seleziona un alleato vicino a te, poi il successivo.';
L['Picks the enemy nearest the middle of your view, then the next one along.'] = 'Seleziona il nemico più vicino al centro della visuale, poi il successivo.';
L['Pings, your buffs, loot rolls and items, on one button.'] = 'Ping, i tuoi benefici, tiri e oggetti del bottino, su un solo pulsante.';
L['Place a spell'] = 'Posiziona un incantesimo';
L['Press'] = 'Premi';
L['Press %s or %s to change the bar page.'] = 'Premi %s o %s per cambiare la pagina della barra.';
L['Press it with the cursor on a spell or item, then choose Place on action bar.'] = 'Premilo con il cursore su un incantesimo o oggetto, poi scegli Posiziona sulla barra delle azioni.';
L['Press it with the cursor on an item or spell to put it on a ring.'] = 'Premilo con il cursore su un oggetto o incantesimo per metterlo in un menù radiale.';
L['Press it with the cursor on an item or spell to see what you can do with it.'] = 'Premilo con il cursore su un oggetto o incantesimo per vedere cosa puoi farci.';
L['Press the buttons shown on your target.'] = 'Premi i pulsanti mostrati sul bersaglio.';
L['Press the shortcuts binding once to turn shortcuts on and again to turn them off, in place of holding it.'] = 'Premi una volta il tasto delle scorciatoie per attivarle e di nuovo per disattivarle, invece di tenerlo premuto.';
L['Quick menu'] = 'Menù rapido';
L['Range'] = 'Portata';
L['Recommended as the main targeting button for most players.'] = 'Consigliato come pulsante di selezione principale per la maggior parte dei giocatori.';
L['Recommended settings'] = 'Impostazioni consigliate';
L['Replace your gamepad bindings and action bar paging with %s?'] = 'Sostituire le assegnazioni del gamepad e la paginazione delle barre delle azioni con %s?';
L['Right click'] = 'Clic destro';
L['Right stick'] = 'Levetta destra';
L['Right stick click is your left click. Left stick click is your right click.'] = 'Il clic della levetta destra è il clic sinistro. Il clic della levetta sinistra è il clic destro.';
L["Same buttons as the game's own gamepad mode. LT and RT hold your spell bars."] = 'Gli stessi pulsanti della modalità gamepad del gioco. LT e RT tengono le barre degli incantesimi.';
L['Scroll'] = 'Scorri';
L['Second hold button'] = 'Secondo pulsante da tenere';
L['Seconds the shortcuts are held before the legend appears. A quick press shows nothing.'] = 'Secondi di pressione delle scorciatoie prima che appaia la legenda. Una pressione rapida non mostra nulla.';
L['Set button'] = 'Imposta pulsante';
L['Sets every line on the right at once.'] = 'Imposta tutte le righe a destra in una volta sola.';
L['Settings of features that are off are set as well.'] = 'Vengono impostate anche le opzioni delle funzioni disattivate.';
L['Shortcut on %s'] = 'Scorciatoia su %s';
L['Shortcuts'] = 'Scorciatoie';
L['Show Legend'] = 'Mostra legenda';
L['Show what each button does while shortcuts are held.'] = 'Mostra cosa fa ogni pulsante mentre le scorciatoie sono premute.';
L['Show what the action buttons hold on this bar page. The bars stay on the page they are on.'] = 'Mostra cosa contengono i pulsanti azione in questa pagina della barra. Le barre restano sulla pagina in cui sono.';
L['Shows the units of your group in a ring.'] = 'Mostra le unità del tuo gruppo in un menù radiale.';
L['Spells and items go on the other buttons. Each hold button gives you another set.'] = 'Incantesimi e oggetti vanno sugli altri pulsanti. Ogni pulsante da tenere ti dà un altro set.';
L['Spells go to the unit under the cursor while your target stays.'] = "Gli incantesimi vanno all'unità sotto il cursore mentre il bersaglio resta invariato.";
L['Squared'] = 'Quadrato';
L['Stance bars'] = 'Barre di posa';
L['Stance or form'] = 'Posa o forma';
L['Stays as it is'] = "Resta com'è";
L['Step from the last page to the first, and from the first page to the last.'] = "Passa dall'ultima pagina alla prima e dalla prima all'ultima.";
L['Steps between the buttons of every open window. The cursor appears when a window opens.'] = 'Passa tra i pulsanti di tutte le finestre aperte. Il cursore appare quando si apre una finestra.';
L['Stick in green: you keep facing ahead and strafe.'] = 'Levetta nel verde: continui a guardare avanti e fai il passo laterale.';
L['Stick in red: you turn and run that way.'] = 'Levetta nel rosso: ti giri e corri in quella direzione.';
L['Stick pulled back a little, in blue: you back up.'] = "Levetta un po' indietro, nel blu: indietreggi.";
L['Stick that zooms the camera in and out while shortcuts are held.'] = 'Levetta che avvicina e allontana la telecamera mentre le scorciatoie sono premute.';
L['Strafes up to 115 degrees to each side, then turns to run where the stick points.'] = 'Passo laterale fino a 115 gradi per lato, poi si gira per correre dove punta la levetta.';
L['Suggestions'] = 'Suggerimenti';
L['Suited to healing in a party of five.'] = 'Adatto a curare in un gruppo di cinque.';
L['Suited to healing in a raid.'] = "Adatto a curare in un'incursione.";
L['Talks to, loots or uses what you are facing, without aiming at it.'] = 'Parla, saccheggia o usa ciò che hai di fronte, senza doverlo mirare.';
L['Tap'] = 'Tocco';
L['Tap Target Hold to Cycle'] = 'Tocco sui bersagli per scorrere';
L['Test your gamepad'] = 'Prova il tuo gamepad';
L['The %s stick zooms.'] = 'La levetta %s esegue lo zoom.';
L['The bar shows other buttons while this holds.'] = 'La barra mostra altri pulsanti finché dura.';
L['The bar shows the buttons of the vehicle.'] = 'La barra mostra i pulsanti del veicolo.';
L['The bar shows the spells of that stance or form.'] = 'La barra mostra gli incantesimi di quella posa o forma.';
L['The bar swaps to its buttons on that page.'] = 'La barra passa ai suoi pulsanti di quella pagina.';
L['The bar this modifier has to itself. It combines with nothing else.'] = "La barra riservata a questo modificatore. Non si combina con nient'altro.";
L['The d-pad moves it from frame to frame.'] = "La croce direzionale lo sposta da un riquadro all'altro.";
L["The game's own gamepad targeting: a reticle for enemies on one button."] = 'La selezione bersaglio per gamepad del gioco: un reticolo per i nemici su un pulsante.';
L["The game's own gamepad targeting: a reticle for friends on one button."] = 'La selezione bersaglio per gamepad del gioco: un reticolo per gli alleati su un pulsante.';
L['The layout cannot be rebuilt in combat.'] = 'Il layout non può essere ricreato in combattimento.';
L['The main action of what the cursor is on.'] = "L'azione principale di ciò che è sotto il cursore.";
L['The paging rules of the starting layout page every gamepad bar with the set.'] = 'Le regole di paginazione del layout iniziale cambiano pagina a tutte le barre gamepad insieme al set.';
L['The rest stay on their defaults. Every setting is in the Settings tab, where it can be changed at any time.'] = [[Le altre restano ai valori predefiniti. Tutte le impostazioni sono nella scheda Impostazioni, dove puoi cambiarle in qualsiasi momento.]];
L['The second action, such as using an item.'] = 'La seconda azione, come usare un oggetto.';
L['These arrive as keyboard keys. Bind them as keys, or map them to gamepad buttons outside the game.'] = 'Arrivano come tasti della tastiera. Assegnali come tasti, o associali a pulsanti del gamepad fuori dal gioco.';
L['This binds your buttons. Every button can be changed later.'] = 'Così vengono assegnati i tuoi pulsanti. Potrai cambiarli tutti in seguito.';
L['This button keeps its own binding while shortcuts are held.'] = 'Questo pulsante mantiene la sua assegnazione mentre le scorciatoie sono premute.';
L['This sets the button icons on screen. It does not change how your gamepad works.'] = 'Imposta le icone dei pulsanti sullo schermo. Non cambia il funzionamento del gamepad.';
L['Tilt the stick toward a slot, then release the button to use it.'] = 'Inclina la levetta verso uno slot, poi rilascia il pulsante per usarlo.';
L['Tilt the stick toward a unit, then release to target it.'] = "Inclina la levetta verso un'unità, poi rilascia per prenderla di mira.";
L['Timeout'] = 'Scadenza';
L['Toggle'] = 'Alterna';
L['Toggle Shortcuts'] = 'Alterna scorciatoie';
L['Try another backend if buttons on your device are missing or merged, such as the halves of a touchpad. Reconnect the device or restart the game if the change does not take effect.'] = [[Prova un altro backend se i pulsanti del tuo dispositivo mancano o sono uniti, come le due metà di un touchpad. Ricollega il dispositivo o riavvia il gioco se la modifica non ha effetto.]];
L['Turn off the features you do not want. Each one can be changed later in Settings.'] = 'Disattiva le funzioni che non vuoi. Potrai cambiarle una per una nelle Impostazioni.';
L['Turn on or off'] = 'Attiva o disattiva';
L['Type with the sticks and the face buttons.'] = 'Scrivi con le levette e i pulsanti frontali.';
L['Unit frames'] = 'Riquadri unità';
L['Use this gamepad'] = 'Usa questo gamepad';
L['Use this layout'] = 'Usa questo layout';
L['Use this look'] = 'Usa questo aspetto';
L['Use this preset'] = 'Usa questo preset';
L['Use this style'] = 'Usa questo stile';
L['Vehicle bar'] = 'Barra veicolo';
L['What each button does on its own.'] = 'Cosa fa ogni pulsante da solo.';
L['What each button does when the modifiers are pressed in this order.'] = "Cosa fa ogni pulsante quando i modificatori sono premuti in quest'ordine.";
L['What each button does while this is held.'] = 'Cosa fa ogni pulsante mentre questo è premuto.';
L['What you can interact with is highlighted when in range.'] = 'Ciò con cui puoi interagire viene evidenziato quando è a portata.';
L['Which input backend the game reads your gamepad through.'] = 'Il backend di input con cui il gioco legge il tuo gamepad.';
L['While %s is held, the bright buttons do something else. The rest keep their binding.'] = 'Mentre %s è premuto, i pulsanti illuminati fanno altro. Gli altri mantengono la loro assegnazione.';
L['With %s'] = 'Con %s';
L['Words appear as you type. Pick one to finish the word.'] = 'Le parole appaiono mentre scrivi. Scegline una per completare la parola.';
L['Wrap Around Pages'] = 'Pagine a ciclo continuo';
L['Your bars come in three sets. Changing the bar page swaps every button to the next set.'] = 'Le tue barre sono in tre set. Cambiando la pagina della barra, tutti i pulsanti passano al set successivo.';
L['Your bars on the left, what they change to on the right.'] = 'Le tue barre a sinistra, ciò in cui si trasformano a destra.';
L['Your buttons can show other spells without any rebinding. A cable runs from a bar to what it shows instead, and its label says when.'] = [[I tuoi pulsanti possono mostrare altri incantesimi senza riassegnazioni. Un cavo va da una barra a ciò che mostra al suo posto, e l'etichetta dice quando.]];
L['Your buttons will look like this'] = 'I tuoi pulsanti appariranno così';
L['Your layout put %d of these on a button. Pick one to see how it works and to give it a button.'] = 'Il tuo layout ha messo %d di questi su un pulsante. Scegline uno per vedere come funziona e dargli un pulsante.';
L['Your own angles. They match none of the three styles.'] = 'Angoli personalizzati. Non corrispondono a nessuno dei tre stili.';
L['Your own click buttons. They match neither preset.'] = 'Pulsanti di clic personalizzati. Non corrispondono a nessuno dei due preset.';
L['Your own hold buttons. They match neither preset.'] = 'Pulsanti da tenere personalizzati. Non corrispondono a nessuno dei due preset.';
L['Your target changes.'] = 'Il bersaglio cambia.';
L['Zoom Speed'] = 'Velocità zoom';
L['Zoom Stick'] = 'Levetta zoom';
L['%s to %s'] = '%s a %s';
L['Add'] = 'Aggiungi';
L['Apply'] = 'Applica';
L['Back'] = 'Indietro';
L['Both'] = 'Entrambi';
L['Cast'] = 'Lancia';
L['Combat'] = 'Combattimento';
L['Friends'] = 'Amici';
L['Look'] = 'Aspetto';
L['Loot'] = 'Bottino';
L['Overview'] = 'Panoramica';
L['Page %d'] = 'Pagina %d';
L['Release'] = 'Rilascia';
L['Select'] = 'Seleziona';
L['Settings'] = 'Impostazioni';
L['Travel'] = 'Viaggio';

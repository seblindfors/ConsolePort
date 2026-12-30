local L = select(2, ...).Locale;
---------------------------------------------------------------
-- deDE Deutsch German
---------------------------------------------------------------
---------------------------------------------------------------
-- Short / curated keys
---------------------------------------------------------------
L.ACTIONBAR_FORM_ACTIVE_DESC  = 'Diese Form ist derzeit aktiv und deine Hauptaktionsleiste zeigt die zugehörigen Fähigkeiten an.'; -- en:b400a632
L.DESC_CAMERAZOOMIN           = 'Zoomt die Kamera heran. Halten für stufenloses Zoomen.'; -- en:55f9b91f
L.DESC_CAMERAZOOMOUT          = 'Zoomt die Kamera heraus. Halten für stufenloses Zoomen.'; -- en:a6b9d796
L.DESC_OPENALLBAGS            = 'Öffnet und schließt alle Taschen.'; -- en:4a74797f
L.DESC_RING_TARGET            = 'Zeigt deinen Einheiten-Pool in einem Ring an, sodass du eine Einheit mit dem radialen Stick anvisieren kannst.'; -- en:294b636e
L.DESC_TOGGLEWORLDMAP_CLASSIC = 'Schaltet die Weltkarte an oder aus.'; -- en:00548e70
L.DESC_TOGGLEWORLDMAP_RETAIL  = 'Schaltet die kombinierte Weltkarte und das Questlog an oder aus.'; -- en:621a94e8
L.FORMAT_HOLD_BINDING         = '%s (Halten)'; -- en:c3ecd1b3
L.FORMAT_RING_NUMERICAL       = 'Ring |cFF00FFFF%s|r'; -- en:68d18518
L.NAME_EASY_MOTION            = 'Einheitenfenster anvisieren (Halten)'; -- en:e6f0c131
L.NAME_INSPECT                = 'Betrachten'; -- en:18ca87af
L.NAME_INTERACT               = 'Intelligentes Interagieren'; -- en:482c925f
L.NAME_PAGE_NEXT              = 'Nächste Seite'; -- en:5e92f5f1
L.NAME_PAGE_PREVIOUS          = 'Vorherige Seite'; -- en:27e16676
L.NAME_QUICK_MENU             = 'Schnellmenü'; -- en:ed9a0668
L.NAME_RAID_CURSOR_FOCUS      = 'Schlachtzugscursor (Fokus)'; -- en:d350d370
L.NAME_RAID_CURSOR_TARGET     = 'Schlachtzugscursor (Ziel)'; -- en:8182d5d5
L.NAME_RAID_CURSOR_TOGGLE     = 'Schlachtzugscursor umschalten'; -- en:79fb9d46
L.NAME_RING_MENU              = 'Menü-Ring'; -- en:8d7e5939
L.NAME_RING_PET               = 'Begleiter-Ring'; -- en:8dab5a0e
L.NAME_RING_TARGET            = 'Ziel-Ring (Halten)'; -- en:59e8a9cb
L.NAME_RING_UTILITY           = 'Werkzeug-Ring'; -- en:96bc880d
L.NAME_SHORTCUTS              = 'Kurzbefehle (Halten)'; -- en:6a063f5e
L.NAME_TARGET_ANY             = 'Beliebiges Ziel (Halten)'; -- en:a8e90f6e
L.NAME_TARGET_FRIENDLY        = 'Freundliches Ziel (Halten)'; -- en:02e85141
L.NAME_TARGET_HOSTILE         = 'Feindliches Ziel (Halten)'; -- en:bc8d3927
L.NAME_TOOLBAR                = 'Werkzeugleiste umschalten'; -- en:06f55dd8
L.NAME_UI_CURSOR_TOGGLE       = 'Interface-Cursor umschalten'; -- en:2d6091b5
L.PROMPT_MOUSE_BINDING_PLAIN  = '%s ist mit %s belegt: Es klickt in die Spielwelt und dient als %s in der Oberfläche, solange der Cursor aktiv ist.'; -- en:fd73841a
L.RING_EMPTY_DESC             = 'Du hast noch keine Fähigkeiten in diesem Ring.'; -- en:044cf09a
---------------------------------------------------------------
-- Long / curated block entries
---------------------------------------------------------------
L.ACTIONBAR_FORM_DESC = [[Das Aktivieren dieser Form schaltet deine Hauptaktionsleiste automatisch auf die zugehörigen Fähigkeiten um.

Die Form teilt sich Belegungen mit deiner Hauptaktionsleiste, sodass du mit deinen gewohnten Kombinationen auf die Fähigkeiten dieser Form zugreifen kannst.

Wenn du diese Form verlässt, kehrt deine Hauptaktionsleiste in ihren vorherigen Zustand zurück und zeigt deine üblichen Fähigkeiten an.]]; -- en:a751197a
L.ACTIONBAR_MAIN_DESC = [[Die Hauptaktionsleiste ist dein primärer Platz für Rotationsfähigkeiten und andere häufig genutzte Aktionen.

Diese Leiste ist dynamisch und kann je nach Situation automatisch zu verschiedenen Seiten wechseln.

Zum Beispiel wechselt die Hauptaktionsleiste zu einem speziellen Satz Fähigkeiten, wenn du in ein Fahrzeug einsteigst, an einem Haustierkampf teilnimmst, dich in eine andere Form verwandelst, eine Kampfhaltung einnimmst oder die Kontrolle über eine andere Einheit übernimmst.

So kannst du auf kontextspezifische Fähigkeiten zugreifen, ohne deine Aktionsleisten manuell ändern zu müssen.

Kehrst du in den Normalzustand zurück, erscheinen deine üblichen Fähigkeiten wieder auf der Leiste.]]; -- en:8e47cecd
L.ACTIONBAR_PAGE_MISMATCH_DESC = [[Die tatsächliche Seitenzahl einer Aktionsleiste stimmt nicht immer mit dem angezeigten Namen überein – ein Erbe des ursprünglichen Designs des Aktionsleistensystems.

Diese Abweichung kann ignoriert werden, wenn du keine eigene Aktionsseiten-Lösung verwendest. Beide werden zur Referenz angezeigt.]]; -- en:9fd917fd
L.CLEAR_RING_TEXT = [[|cFFFFFF00%s leeren|r
Bist du sicher, dass du den Ring leeren möchtest?]]; -- en:ebc807d8
L.DEFAULTS_SETTINGS_APPLIED = [[
	Empfohlene Einstellungen für deinen Gamepad-Typ (%s) wurden angewendet.
]]; -- en:16be45b5
L.DEFAULTS_SETTINGS_NOTWEAK = [[
	Für deinen Gamepad-Typ (%s) gibt es keine empfohlenen Einstellungen.
]]; -- en:067a8a20
L.DESC_EASY_MOTION = [[
	Erzeugt Einheiten-Hotkeys für deine sichtbaren Einheitenfenster,
	sodass du schnell zwischen freundlichen Zielen wechseln kannst.

	Halte zur Verwendung die Belegung gedrückt, tippe dann die
	angezeigten Tasten am gewünschten Ziel und lasse die Belegung
	los, um das Ziel zu wechseln.

	Diese Belegung ist besonders für Heiler in 5-Spieler-Inhalten
	empfehlenswert, da sie eine extrem schnelle Methode zum
	Zielen in kleineren Gruppen bietet.

	In Schlachtzügen kann die nötige Eingabekomplexität,
	um dein bevorzugtes Ziel auszuwählen, herausfordernd sein.
	Siehe „Schlachtzugscursor umschalten“ für eine Alternative.
]]; -- en:0f9384b6
L.DESC_EXTRAACTIONBUTTON1 = [[
	Die Zusatzaktionstaste enthält eine temporäre Fähigkeit, die in
	verschiedenen Quests, Szenarien und Bossbegegnungen verwendet wird.

	Ist diese Belegung nicht gesetzt, ist die Zusatzaktionstaste immer
	über den Werkzeugring verfügbar.

	Diese Taste erscheint auf deiner Gamepad-Aktionsleiste als normale
	Aktionstaste, doch ihr Inhalt lässt sich nicht ändern.
]]; -- en:6dd42998
L.DESC_INSPECT = [[Öffnet das Einheitenmenü des Ziels, mit Schlachtzugssymbolen, solange eine Zielerfassungstaste gehalten wird. Nutzt die Betrachten-Taste des Spiels.]]; -- en:0290b557
L.DESC_INTERACT = [[Interagiert mit dem weichen Ziel, greift das feindliche Ziel an oder plündert. Halten, um automatisches Plündern umzuschalten. Nutzt die Interagieren-Taste des Spiels.]]; -- en:3b3e14ba
L.DESC_INTERACTTARGET = [[
	Ermöglicht es dir, mit NPCs und Objekten in der Spielwelt zu interagieren.

	Bietet die gleiche Funktion wie der zentrierte Cursor, erfordert aber nicht,
	den Cursor oder das Fadenkreuz direkt auf das Ziel zu richten.

	Interaktionsobjekte werden hervorgehoben, wenn sie in Reichweite sind.
]]; -- en:b1478add
L.DESC_JUMP = [[
	Kann auch zum Auftauchen unter Wasser, Aufsteigen mit
	Flugmounts und Abheben oder Flügelschlagen beim Drachenreiten verwendet werden.

	Springen ist nützlich, um Bewegungslücken zu überbrücken, während du eine
	linkshändige Aktion ausführst, die deinen Daumen beansprucht.

	In einer normalen Belegung steuert der linke Stick deine Bewegung.
	Wenn du eine Steuerkreuz-Kombination in Bewegung drücken musst,
	kann Springen dazu dienen, deinen Vorwärtsschwung zu erhalten,
	während du kurz den Daumen vom Stick nimmst.
]]; -- en:4c032315
L.DESC_KEY_BUTTON1 = [[
	Wird verwendet, um den freien Cursor umzuschalten, mit dem du deinen Kamera-Stick als Mauszeiger benutzen kannst.
	Eine einzelne hier belegte Taste führt außerdem Linksklicks in der Oberfläche aus, solange der Cursor aktiv ist.
]]; -- en:e0d6e796
L.DESC_KEY_BUTTON2 = [[
	Wird verwendet, um den zentrierten Cursor umzuschalten, mit dem du an einer festen Mittelposition mit Objekten und Charakteren in der Spielwelt interagieren kannst.
	Eine einzelne hier belegte Taste führt außerdem Rechtsklicks in der Oberfläche aus, solange der Cursor aktiv ist.
]]; -- en:2c3e0f5e
L.DESC_QUICK_MENU = [[
	Ein Schnellzugriffsmenü, das gängige Aktionen während des Spiels
	zusammenfasst, wie z. B. das Würfeln auf Gruppenbeute, das Abbrechen
	von Stärkungszaubern oder das Verwenden eines Gegenstands aus den Taschen.
]]; -- en:0365846b
L.DESC_RAID_CURSOR = [[
	Schaltet einen Cursor um, der an deinen sichtbaren
	Einheitenfenstern haftet und es dir ermöglicht, freundliche
	Spieler zu heilen, während du ein anderes Ziel behältst.

	Der Schlachtzugscursor kann auch direkt zielen,
	wobei das Bewegen des Cursors dein aktuelles Ziel wechselt.

	Während der Verwendung belegt der Schlachtzugscursor einen Satz
	von Steuerkreuz-Kombinationen, um die Cursorposition zu steuern.

	Im Routing-Modus leitet der Cursor keine Makros oder mehrdeutigen
	Zauber um, wie z. B. die Buße eines Priesters.

	Siehe „Einheitenfenster anvisieren“ für eine Alternative.
]]; -- en:cacdf9c0
L.DESC_RING_CUSTOM = [[
	Ein Ringmenü, in das du Gegenstände, Zauber, Makros und Reittiere
	legen kannst, für die du keinen Platz auf der Aktionsleiste opfern willst.

	Halte zur Verwendung die Belegung gedrückt, neige deinen Stick in Richtung
	des gewünschten Eintrags und lasse die Belegung los.

	Um Einträge zu entfernen, folge der Tooltip-Aufforderung am fokussierten Eintrag.
]]; -- en:159abd06
L.DESC_RING_MENU = [[
	Ein Ringmenü, das gängige Fenster und häufige Aktionen
	an einem Ort zum schnellen Zugriff zusammenfasst.

	Der Ring lässt sich ohne separate Belegung auch über das
	Spielmenü öffnen, indem du die Seite wechselst.
]]; -- en:7ee244a1
L.DESC_RING_PET = [[
	Ein Ringmenü, mit dem du deinen aktuellen Begleiter steuern kannst.
]]; -- en:b1c4b5d3
L.DESC_RING_UTILITY = [[
	Ein Ringmenü, in das du Gegenstände, Zauber, Makros und Reittiere
	legen kannst, für die du keinen Platz auf der Aktionsleiste opfern willst.

	Halte zur Verwendung die Belegung gedrückt, neige deinen Stick in Richtung
	des gewünschten Eintrags und lasse die Belegung los.

	Um Einträge dem Ring hinzuzufügen, folge der Aufforderung des Interface-Cursors,
	oder hebe alternativ etwas mit dem Mauscursor auf und drücke die Belegung,
	um es in den Ring zu legen.

	Um Einträge zu entfernen, folge der Tooltip-Aufforderung am fokussierten Eintrag.

	Der Werkzeugring fügt automatisch Questgegenstände und temporäre
	Fähigkeiten hinzu, die du nicht auf deiner Aktionsleiste platziert hast.
]]; -- en:de107e96
L.DESC_TARGETNEARESTENEMY = [[
	Wechselt zwischen den nächsten feindlichen Zielen vor dir.
	Ohne aktuelles Ziel wird das mittigste Ziel ausgewählt.
	Andernfalls wird zwischen den nächstgelegenen Zielen gewechselt.

	Halte gedrückt, um Ziele hervorzuheben, bevor du entscheidest,
	das Ziel zu wechseln.

	Empfohlen als sekundäre Ziel-Belegung
	oder als primäre Ziel-Belegung im entspannten Spiel
	oder wenn der Ziel-Scan zu viel Präzision erfordert.

	Nicht empfohlen für Dungeons oder andere präzise Szenarien.
]]; -- en:981bc29c
L.DESC_TARGETSCANENEMY = [[
	Sucht in einem schmalen Kegel vor dir nach Gegnern.
	Halte gedrückt, um Ziele hervorzuheben, bevor du entscheidest,
	das Ziel zu wechseln.

	Besonders nützlich, um Ziele im Kampf
	mit hoher Präzision schnell zu wechseln.

	Die Zielpriorität ist visiergebunden, d. h. das Ziel
	näher am Mittelpunkt des Kegels wird zuerst
	ausgewählt. Dies kann dazu führen, dass ein entferntes
	Ziel einem näheren vorgezogen wird, wenn das entfernte
	Ziel näher am Mittelpunkt des Kegels liegt.

	Empfohlen als primäre Ziel-Belegung für die meisten Spieler.
]]; -- en:2de05bb9
L.DESC_TARGET_ANY = [[Halten, um mit dem Fadenkreuz auf eine beliebige Einheit zu zielen, freundlich oder feindlich. Loslassen wählt die Einheit, die das Fadenkreuz erfasst hat.]]; -- en:80342d8d
L.DESC_SHORTCUTS = [[Solange gehalten, trägt ein Satz von Tasten andere Belegungen, etwa vorherige und nächste Aktionsleistenseite, und ein Stick zoomt die Kamera. Der Satz wird in den Einstellungen gewählt.]]; -- en:96e70726
L.DESC_TARGETNEARESTFRIEND = [[Wechselt zwischen den freundlichen Spielern und Charakteren in deiner Nähe.]]; -- en:fe545284
L.DESC_TARGET_FRIENDLY = [[Halten, um mit dem Fadenkreuz auf freundliche Einheiten zu zielen. Kurzes Drücken wählt den nächsten Verbündeten. Zusammen mit „Feindliches Ziel“ gehalten, öffnet es die Kurzbefehle.]]; -- en:2a10707f
L.DESC_TARGET_HOSTILE = [[Halten, um mit dem Fadenkreuz auf feindliche Einheiten zu zielen. Kurzes Drücken wählt den nächsten Feind. Zusammen mit „Freundliches Ziel“ gehalten, öffnet es die Kurzbefehle.]]; -- en:a0bc0385
L.DESC_TOGGLEAUTORUN = [[
	Autolauf führt dazu, dass dein Charakter sich weiterhin
	in die Richtung bewegt, in die er schaut, ohne weitere Eingaben.

	Autolauf entlastet den Daumen bei langen Bewegungsphasen
	oder befreit ihn, um andere Dinge zu tun, während du unterwegs bist.
]]; -- en:9e97af4b
L.DESC_TOGGLEGAMEMENU = [[
	Die Menü-Belegung übernimmt alle Funktionen, die durch Drücken
	der Escape-Taste auf einer Tastatur ausgelöst werden. Sie führt unterschiedliche
	Aktionen je nach aktuellem Spielzustand aus.

	Laufende Aktionen im Zusammenhang mit Zaubern oder Zielen
	werden abgebrochen. Bei aktivem Ziel wird das Ziel zurückgesetzt.
	Beim Wirken eines Zaubers wird das Zaubern unterbrochen.

	Die Belegung übernimmt auch verschiedene andere Fälle, abhängig
	davon, was gerade auf dem Bildschirm angezeigt wird. Ist z. B.
	ein Fenster wie das Zauberbuch geöffnet, wird die Belegung die
	notwendige Aktion ausführen, um es zu schließen oder zu verbergen.

	Trifft nichts davon zu, wird das Spielmenü beim Drücken
	geöffnet oder geschlossen.
]]; -- en:adfccfe4
L.DESC_TOOLBAR = [[
	Öffnet die Werkzeugleiste der Aktionsleiste, die Mikromenü,
	Taschenplätze und Verknüpfungen enthält.
]]; -- en:6e06df6e
L.DEVICE_DESC_PLAYSTATION4 = [[
	Der PlayStation-4-Controller, auch bekannt als DualShock 4, ist das Gamepad der vorherigen Generation von Sony.

	Es ist ein funktionsreiches Gamepad mit Touchpad, Bewegungssteuerung und Unterstützung für alle seine Tasten im Spiel.

	Um alle Funktionen nutzen zu können, musst du eventuell „PlayStation Accessories“ (Windows) installieren.
]]; -- en:7bea4ad9
L.DEVICE_DESC_PLAYSTATION5 = [[
	Der PlayStation-5-Controller, auch bekannt als DualSense, ist derzeit das beste Gamepad für World of Warcraft.

	Es ist das funktionsreichste verfügbare Gamepad mit Bewegungssteuerung, Touchpad und – im Falle der Edge-Variante – nativen Rückseiten-Paddles.
	Alle Tasten am Gamepad können im Spiel verwendet werden.

	Um alle Funktionen nutzen zu können, musst du eventuell „PlayStation Accessories“ (Windows) installieren.
]]; -- en:c5f15091
L.DEVICE_DESC_STEAMDECK = [[
	Steam Decks führen World of Warcraft typischerweise über Proton via Steam-Client aus.

	Beim Spielen über Steam sollte das Gerät ein Spielprofil verwenden, das mindestens ein Standard-Xbox-Layout abdeckt.

	Gamepad mit Maus-Trackpad bietet eine solide Grundlage.

	Steam Decks können ihre Paddles in World of Warcraft nicht nativ nutzen.
	Die Paddles lassen sich per Emulation belegen oder über Tastatur-Tasten in den Steam-Input-Einstellungen.

	Die spielinterne Steam-Deck-Voreinstellung kann sich aufgrund des ähnlichen Steuerungslayouts auch für andere Handheld-PCs eignen.
]]; -- en:2a5e4173
L.DEVICE_DESC_SWITCHPRO = [[
	Der Nintendo-Switch-Pro-Controller hat ein ähnliches Layout wie der Xbox-Controller, aber mit vertauschten Tastenbeschriftungen.

	Der Pro-Controller hat vier zentrale Tasten und damit einen kleinen Vorteil gegenüber einem Standard-Xbox-Controller.

	Der Nintendo-Switch-2-Pro-Controller kann seine Paddles oder die C-Taste im Spiel nicht nativ nutzen.
	Mit externer Software wie Steam oder reWASD lassen sie sich auf Tastatur-Tasten legen und im Spiel verwenden.
]]; -- en:79260874
L.DEVICE_DESC_XBOX = [[
	Xbox-Varianten sind die häufigsten Gamepads und werden von World of Warcraft gut unterstützt.

	Der Xbox-Elite-Controller kann seine Paddles im Spiel nicht nativ nutzen, sie lassen sich aber als Simulation anderer Gamepad-Tasten verwenden,
	mit Hilfe der Xbox-Accessories-App (Windows).

	Mit externer Software wie Steam oder reWASD lassen sich die Paddles auf Tastatur-Tasten legen und im Spiel verwenden.

	Die mittlere Taste ist für den Xbox-Guide reserviert und kann im Spiel nicht verwendet werden.

	Auch für Steam Input empfohlen, da konsistent mit dem Xbox-360-Controller, den es emuliert.
]]; -- en:654501d3
L.EXPORT_DATA_TEXT = [[

|cFFFFFF00Exportieren|r

Wähle die Daten aus, die du exportieren möchtest. Unten wird eine Zeichenkette erzeugt, die du in einem anderen Client einfügen oder mit anderen teilen kannst.

Verwende %s, um die Zeichenkette zu kopieren.
]]; -- en:1741e6a6
L.IMPORT_DATA_TEXT = [[

|cFFFFFF00Importieren|r

Füge unten eine exportierte Zeichenkette ein, lade und wähle dann die zu importierenden Daten aus. Importierte Daten überschreiben deine aktuellen Daten, sofern zutreffend.

Verwende %s, um die Zeichenkette aus der Quelle zu kopieren, und %s, um sie unten einzufügen.
]]; -- en:145f78fb
L.IMPORT_FAILED_TEXT = [[

|cFFFFFF00Importieren|r

Import fehlgeschlagen:
]]; -- en:a7555666
L.LINK_COPY = [[
	Link zu %s.

	Strg+A zum Auswählen und Strg+C zum Kopieren.

	Füge (Strg+V) den Link in deinem Webbrowser ein.
]]; -- en:3f396345
L.LINK_DISCORD_TEXT = [[
	Die Community, in der du Hilfe findest, über Gameplay diskutierst, Ideen teilst und Gleichgesinnte triffst.

	Klicke hier, um dem Server beizutreten.
]]; -- en:e2f9740c
L.LINK_PATREON_TEXT = [[
	Die Entwicklung und Pflege dieses Addons kosten viel Zeit und Mühe,
	aber ConsolePort wird immer komplett kostenlos nutzbar bleiben.

	Werde Patreon-Unterstützer, um deinen Discord-Status freizuschalten und im Gegenzug die Zukunft des Projekts zu fördern.

	Klicke hier, um Patreon-Unterstützer zu werden.
]]; -- en:3cc9532e
L.LINK_PAYPAL_TEXT = [[
	Spenden fließen direkt in die Entwicklung und Pflege des Addons zurück.

	Jeder Beitrag, ob groß oder klein, wird sehr geschätzt.

	Klicke hier, um per PayPal zu spenden.
]]; -- en:28c6265a
L.PROMPT_MOUSE_BINDING_CHORD = [[
	%s ist mit %s belegt: Es klickt in die Spielwelt. Als %s in der Oberfläche zu dienen erfordert eine einzelne Taste, daher wurde das abgeschaltet.

	Um eine Taste für die Oberfläche zu wählen, siehe %s > %s > %s.
]]; -- en:6bd55d64
L.PROMPT_MOUSE_EMULATION = [[%s dient als %s in der Oberfläche, solange der Cursor aktiv ist, und ist jetzt auch mit %s belegt, um in die Spielwelt zu klicken.]]; -- en:24ae4e58
L.REMOVE_RING_TEXT = [[|cFFFFFF00%s entfernen|r
Bist du sicher, dass du den Ring entfernen möchtest?]]; -- en:1a461a1a
L.RING_MENU_DESC = [[Erstelle eigene Ringmenüs, in die du Gegenstände, Zauber, Makros und Reittiere legen kannst, für die du keinen Platz auf der Aktionsleiste opfern willst.

Halte zur Verwendung die ausgewählte Belegung gedrückt, neige deinen Stick in Richtung des gewünschten Eintrags und lasse die Belegung los.

Der Standardring – der |CFF00FF00Werkzeugring|r – hat besondere Eigenschaften, die Questen und Welt-Interaktion erleichtern, und ist nicht statisch. Er fügt Einträge automatisch hinzu und entfernt sie wieder, wenn nötig.

Wenn du einen Ring für deine Rotation und nicht nur für Hilfsmittel erstellen willst, ist ein eigener Ring dafür sehr zu empfehlen.]]; -- en:39d4577b
L.SLOT_NO_BINDING = [[
|cFFFFFF00Belegung festlegen|r

%s in %s hat keine zugewiesene Belegung.

Drücke eine Tastenkombination, um eine neue Belegung für diesen Platz auszuwählen.

]]; -- en:74326275
L.SLOT_SET_BINDING = [[
|cFFFFFF00Belegung festlegen|r

Drücke eine Tastenkombination, um eine neue Belegung für %s auszuwählen.

]]; -- en:d1933130
---------------------------------------------------------------
-- Literals
---------------------------------------------------------------
L['%d%%'] = '%d%%';
L['%s (%s)'] = '%s (%s)';
L['%s (+%d%%)'] = '%s (+%d%%)';
L['%s (account default)'] = '%s (Account-Standard)';
L['%s (chosen for this character)'] = '%s (für diesen Charakter gewählt)';
L['%s / %s'] = '%s / %s';
L['%s / %s (%d%%)'] = '%s / %s (%d%%)';
L['%s Button %d'] = '%s Taste %d';
L['%s is off by default and has been switched off. Turn it on under Settings > Modules.'] = '%s ist standardmäßig aus und wurde abgeschaltet. Schalte es unter Einstellungen > Module ein.';
L['%s remaining'] = '%s verbleibend';
L['%s will be disabled the next time the interface is reloaded.'] = '%s wird beim nächsten Neuladen der Benutzeroberfläche deaktiviert.';
L['%s: %s'] = '%s: %s';
L['2D deadzone for camera that takes into account pitch and yaw movement together.'] = '2D-Deadzone für die Kamera, die Pitch- und Yaw-Bewegungen gemeinsam berücksichtigt.';
L['2D deadzone for movement that takes into account X and Y movement together.'] = '2D-Deadzone für Bewegung, die X- und Y-Bewegung gemeinsam berücksichtigt.';
L['A bar on the left carries your bindings. Each rule on it is a condition with a cable to a bar on the right.'] = 'Eine Leiste links trägt deine Belegungen. Jede Regel darauf ist eine Bedingung mit einem Kabel zu einer Leiste rechts.';
L['A button cluster for all modifiers of a single button.'] = 'Ein Tasten-Cluster für alle Modifikatoren einer einzelnen Taste.';
L['A cluster bar with a toolbar below it, laid out horizontally.'] = 'Eine Cluster-Leiste mit darunter horizontal angeordneter Werkzeugleiste.';
L['A cluster bar with a toolbar below it.'] = 'Eine Cluster-Leiste mit darunter angeordneter Werkzeugleiste.';
L['A condition is a macro conditional, and a custom condition takes any of them. Scan the code for the full list.'] = 'Eine Bedingung ist eine Makrobedingung, und eine eigene Bedingung akzeptiert jede davon. Scanne den Code für die vollständige Liste.';
L['A divider to separate elements.'] = 'Ein Trenner zum Aufteilen von Elementen.';
L['A friendly soft target can be acquired while having an enemy hard target.'] = 'Ein freundliches Soft-Ziel kann erfasst werden, während ein feindliches Hard-Ziel aktiv ist.';
L['A modifier combination with nothing bound does nothing, instead of falling back to the unmodified button.'] = 'Eine Modifikator-Kombination ohne Belegung tut nichts, statt auf die unmodifizierte Taste zurückzufallen.';
L['A regular action bar.'] = 'Eine reguläre Aktionsleiste.';
L['A ring of buttons for pet commands.'] = 'Ein Ring aus Tasten für Begleiterbefehle.';
L['A rule applies to the buttons ConsolePort shows on its action bars.'] = 'Eine Regel gilt für die Tasten, die ConsolePort auf seinen Aktionsleisten zeigt.';
L['A texture or atlas with conditional file, size, color and scale.'] = 'Eine Textur oder ein Atlas mit bedingter Datei, Größe, Farbe und Skalierung.';
L['About'] = 'Über';
L['Acceleration of cursor per second as it continues to move.'] = 'Beschleunigung des Cursors pro Sekunde, während er sich weiter bewegt.';
L['Accent Color'] = 'Akzentfarbe';
L['Accept Button'] = 'Bestätigen-Taste';
L['Action'] = 'Aktion';
L['Action Bar'] = 'Aktionsleiste';
L['Action Bar Configuration'] = 'Aktionsleisten-Konfiguration';
L['Action bar is scaled separately.'] = 'Die Aktionsleiste wird separat skaliert.';
L['Action Bar Loadout'] = 'Aktionsleisten-Belegung';
L['Action Bar Loadout (Deprecated)'] = 'Aktionsleisten-Belegung (Veraltet)';
L['Action Bar Paging'] = 'Aktionsleisten-Seitenwechsel';
L['Action Bar Presets'] = 'Aktionsleisten-Voreinstellungen';
L['Action Bar Setup'] = 'Aktionsleisten-Einrichtung';
L['Action Button'] = 'Aktionstaste';
L['Action Button Group'] = 'Aktionstasten-Gruppe';
L['Action Page'] = 'Aktionsseite';
L['Action Page Condition'] = 'Aktionsseiten-Bedingung';
L['Action Page Response'] = 'Aktionsseiten-Antwort';
L['Activate targeting components only while their bindings are in use.'] = 'Anvisier-Komponenten nur aktivieren, solange ihre Belegungen verwendet werden.';
L['Active Color'] = 'Aktive Farbe';
L['Active Device'] = 'Aktives Gerät';
L['Add a new element to your loadout.'] = 'Füge deiner Belegung ein neues Element hinzu.';
L['Add condition'] = 'Bedingung hinzufügen';
L['Add Key'] = 'Taste hinzufügen';
L['Add Layer'] = 'Ebene hinzufügen';
L['Add Row'] = 'Zeile hinzufügen';
L['Add slot range'] = 'Platzbereich hinzufügen';
L['Add the interact binding to the interact tooltip.'] = 'Fügt dem Interaktions-Tooltip die Interaktionstaste hinzu.';
L['Add to %s'] = 'Zu %s hinzufügen';
L['Add, remove or reset a frame from cursor stack.'] = 'Ein Fenster vom Cursor-Stapel hinzufügen, entfernen oder zurücksetzen.';
L['Affects both mouse and gamepad.'] = 'Wirkt sich auf Maus und Gamepad aus.';
L['Aim With Reticle'] = 'Mit Fadenkreuz zielen';
L['Alignment'] = 'Ausrichtung';
L['Alignment of the counter text on buttons.'] = 'Ausrichtung des Zählertextes auf den Tasten.';
L['Alignment of the hotkey text on buttons.'] = 'Ausrichtung des Hotkey-Textes auf den Tasten.';
L['Alignment of the macro text on buttons.'] = 'Ausrichtung des Makrotextes auf den Tasten.';
L['All characters'] = 'Alle Charaktere';
L['All combines all connected devices into one.'] = '„Alle“ fasst alle verbundenen Geräte zu einem zusammen.';
L['Allow binding discrete radial stick inputs.'] = 'Erlaubt das Binden diskreter radialer Stick-Eingaben.';
L['Allow binding multiple combos to the same binding.'] = 'Erlaubt das Binden mehrerer Kombinationen an dieselbe Belegung.';
L['Allow Binding Overlap'] = 'Belegungsüberlappung erlauben';
L['Allow casting on mouseover targets, when enabled in the game options.'] = 'Erlaubt Zauber auf Mouseover-Ziele, wenn in den Spieloptionen aktiviert.';
L['Allow cursor to interact with and show preference for group loot frames.'] = 'Erlaubt dem Cursor, mit Gruppenbeute-Fenstern zu interagieren und ihnen Vorrang zu geben.';
L['Allow cursor to interact with and show preference for popups and static dialogs.'] = 'Erlaubt dem Cursor, mit Pop-ups und statischen Dialogen zu interagieren und ihnen Vorrang zu geben.';
L['Allow cursor to interact with the entire interface, not only panels.'] = 'Erlaubt dem Cursor, mit dem gesamten Interface zu interagieren, nicht nur mit Fenstern.';
L['Allow Radial Bindings'] = 'Radiale Belegungen erlauben';
L['Allows the use of the touchpad to control cursor movement.'] = 'Erlaubt die Verwendung des Touchpads zur Steuerung der Cursorbewegung.';
L['Alphabet to use for dictionary suggestions and word processing.'] = 'Alphabet für Wörterbuchvorschläge und Wortverarbeitung.';
L['Alt held'] = 'Alt gehalten';
L['Always keep cursor centered and visible when controlling camera.'] = 'Cursor immer zentriert und sichtbar halten, wenn die Kamera gesteuert wird.';
L['Always Show'] = 'Immer anzeigen';
L['Always Show All Buttons'] = 'Immer alle Tasten anzeigen';
L['Always Show Cursor'] = 'Cursor immer anzeigen';
L['Always show nameplate for soft enemy target.'] = 'Namensplakette für feindliches Soft-Ziel immer anzeigen.';
L['Always show nameplate for soft friendly target.'] = 'Namensplakette für freundliches Soft-Ziel immer anzeigen.';
L['An action button in a group.'] = 'Eine Aktionstaste in einer Gruppe.';
L['Analog Movement'] = 'Analoge Bewegung';
L['Anchor'] = 'Anker';
L['Anchor point of parent to pair with.'] = 'Ankerpunkt des Elterns, mit dem gekoppelt wird.';
L['Anchor point of the counter text on buttons.'] = 'Ankerpunkt des Zählertextes auf den Tasten.';
L['Anchor point of the hotkey icon on group buttons.'] = 'Ankerpunkt des Hotkey-Symbols auf Gruppentasten.';
L['Anchor point of the hotkey text on buttons.'] = 'Ankerpunkt des Hotkey-Textes auf den Tasten.';
L['Anchor point of the macro text on buttons.'] = 'Ankerpunkt des Makrotextes auf den Tasten.';
L['Anchor point to attach.'] = 'Ankerpunkt zum Anhängen.';
L['Appearance'] = 'Aussehen';
L['Apply default settings to the current category or all settings.'] = 'Standardeinstellungen auf die aktuelle Kategorie oder alle Einstellungen anwenden.';
L['Arc Allowance'] = 'Bogentoleranz';
L['Are you sure you want to delete %s from %s?'] = 'Bist du sicher, dass du %s aus %s löschen möchtest?';
L['Are you sure you want to overwrite %s with %s?'] = 'Bist du sicher, dass du %s mit %s überschreiben möchtest?';
L['Are you sure you want to regenerate the keyboard dictionary? You will lose all custom phrases.'] = 'Bist du sicher, dass du das Tastatur-Wörterbuch neu erzeugen möchtest? Du verlierst alle benutzerdefinierten Phrasen.';
L['Are you sure you want to reset all device profiles?'] = 'Bist du sicher, dass du alle Geräteprofile zurücksetzen möchtest?';
L['Are you sure you want to reset the keyboard grid layout?'] = 'Soll das Gitterlayout der Tastatur wirklich zurückgesetzt werden?';
L['Are you sure you want to reset the keyboard layout?'] = 'Bist du sicher, dass du das Tastaturlayout zurücksetzen möchtest?';
L['Are you sure you want to reset your device profile?'] = 'Bist du sicher, dass du dein Geräteprofil zurücksetzen möchtest?';
L['Are you sure you want to wipe the keyboard dictionary? It currently contains %d words.'] = 'Bist du sicher, dass du das Tastatur-Wörterbuch leeren möchtest? Es enthält derzeit %d Wörter.';
L['Area where the interact key can find a suitable target.'] = 'Bereich, in dem die Interaktionstaste ein passendes Ziel finden kann.';
L['Art'] = 'Grafik';
L['Artifact Power'] = 'Artefaktmacht';
L['Artwork flavor.'] = 'Artwork-Variante.';
L['Artwork for the interface.'] = 'Artwork für das Interface.';
L['Artwork style.'] = 'Artwork-Stil.';
L['Assign or clear bindings for this set.'] = 'Belegungen für dieses Set zuweisen oder löschen.';
L['Assist Mode'] = 'Unterstützungsmodus';
L['Attach the enemy, friendly, aiming and reticle tooltips to the name plate of the unit, when it has one.'] = 'Heftet die Tooltips für Feind, Freund, Zielen und Fadenkreuz an die Namensplakette der Einheit, sofern sie eine hat.';
L['Attach the interact tooltip to the name plate of the unit, when it has one.'] = 'Heftet den Interaktions-Tooltip an die Namensplakette der Einheit, sofern sie eine hat.';
L['Auto-adjusts your camera, allowing you to control movement with a single stick.'] = 'Passt deine Kamera automatisch an, sodass du die Bewegung mit einem einzigen Stick steuern kannst.';
L['Auto-Sell Gear Level Limit'] = 'Automatisches Verkaufen: Ausrüstungs-Levellimit';
L['Auto-Sell Junk'] = 'Müll automatisch verkaufen';
L['Auto-set target to match soft target.'] = 'Ziel automatisch passend zum Soft-Ziel setzen.';
L['Automatic Binding Backups'] = 'Automatische Belegungs-Backups';
L['Automatic Cursor Timeout'] = 'Automatisches Cursor-Timeout';
L['Automatically add tracked quest items and extra spells to main utility ring.'] = 'Verfolgte Quest-Gegenstände und zusätzliche Zauber automatisch zum Haupt-Werkzeugring hinzufügen.';
L['Automatically backup your bindings when you change them, for import and export.'] = 'Belegungen beim Ändern automatisch sichern, für Import und Export.';
L['Automatically Bind Extra Items'] = 'Zusatzgegenstände automatisch binden';
L['Automatically Control Cursor Pickups'] = 'Cursor bei Aufnehmen automatisch steuern';
L['Automatically control cursor when picking up items.'] = 'Cursor automatisch steuern, wenn Gegenstände aufgenommen werden.';
L['Automatically disabled if an inactive component is clicked from a macro.'] = 'Wird automatisch deaktiviert, wenn eine inaktive Komponente aus einem Makro geklickt wird.';
L['Automatically sell junk when interacting with a merchant.'] = 'Beim Interagieren mit einem Händler automatisch Müll verkaufen.';
L['Axis Interpretation'] = 'Achseninterpretation';
L['Azerite'] = 'Azerit';
L['Bag controls on the toolbar.'] = 'Taschensteuerung auf der Werkzeugleiste.';
L['Bags'] = 'Taschen';
L['Balance'] = 'Gleichgewicht';
L['Battery Level'] = 'Akkustand';
L['Behavior'] = 'Verhalten';
L['Bind Cursor Items'] = 'Cursor-Gegenstände binden';
L['Binding Catch Timeframe'] = 'Belegungs-Erfassungsfenster';
L['Blend Mode'] = 'Mischmodus';
L['Blend mode of the artwork.'] = 'Mischmodus des Artworks.';
L['Blizzard Bars'] = 'Blizzard-Leisten';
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
L['Border Vertex Color'] = 'Rand-Vertexfarbe';
L['Bottom Bar Text Format'] = 'Textformat untere Leiste';
L['Bottom Bar Text Visibility'] = 'Textsichtbarkeit untere Leiste';
L['Breadth'] = 'Breite';
L['Breadth of the divider.'] = 'Breite des Trenners.';
L['Button %d'] = 'Taste %d';
L['Button or combination used to click when a given condition applies, but act as a normal binding otherwise.'] = 'Taste oder Kombination zum Klicken, wenn eine bestimmte Bedingung zutrifft, ansonsten wie eine normale Belegung.';
L['Button Set'] = 'Tastensatz';
L['Button that emulates '] = 'Taste, die ';
L['Button that emulates the '] = 'Taste, die die ';
L['Button to cancel or exit the quick menu.'] = 'Taste, um das Schnellmenü abzubrechen oder zu verlassen.';
L['Button to handle cancel actions, such as exiting menus.'] = 'Taste für Abbrechen-Aktionen, z. B. zum Verlassen von Menüs.';
L['Button to handle contextual actions, such as adding items to the utility ring or passing on loot.'] = 'Taste für kontextuelle Aktionen, z. B. Gegenstände zum Werkzeugring hinzufügen oder Beute passen.';
L['Button to handle contextual actions, such as adding items to the utility ring.'] = 'Taste für kontextuelle Aktionen, z. B. Gegenstände zum Werkzeugring hinzufügen.';
L['Button to insert suggested word.'] = 'Taste zum Einfügen eines vorgeschlagenen Wortes.';
L['Button to move the cursor down.'] = 'Taste, um den Cursor nach unten zu bewegen.';
L['Button to move the cursor left.'] = 'Taste, um den Cursor nach links zu bewegen.';
L['Button to move the cursor right.'] = 'Taste, um den Cursor nach rechts zu bewegen.';
L['Button to move the cursor up.'] = 'Taste, um den Cursor nach oben zu bewegen.';
L['Button to replicate left click. This is the primary interface action.'] = 'Taste zum Replizieren des Linksklicks. Dies ist die primäre Interface-Aktion.';
L['Button to replicate right click. This is the secondary interface action.'] = 'Taste zum Replizieren des Rechtsklicks. Dies ist die sekundäre Interface-Aktion.';
L['Button to select next suggested word.'] = 'Taste zum Auswählen des nächsten vorgeschlagenen Wortes.';
L['Button to select previous suggested word.'] = 'Taste zum Auswählen des vorherigen vorgeschlagenen Wortes.';
L['Button to switch to the next keyboard layer.'] = 'Taste zum Wechseln auf die nächste Tastaturebene.';
L['Button to type the selected key.'] = 'Taste zum Eingeben der ausgewählten Taste.';
L['Button to use for combo hotkey 1.'] = 'Taste für Kombo-Hotkey 1.';
L['Button to use for combo hotkey 2.'] = 'Taste für Kombo-Hotkey 2.';
L['Button to use for combo hotkey 3.'] = 'Taste für Kombo-Hotkey 3.';
L['Button to use for combo hotkey 4.'] = 'Taste für Kombo-Hotkey 4.';
L['Button to use for combo hotkey 5.'] = 'Taste für Kombo-Hotkey 5.';
L['Button to use for combo hotkey 6.'] = 'Taste für Kombo-Hotkey 6.';
L['Button to use for combo hotkey 7.'] = 'Taste für Kombo-Hotkey 7.';
L['Button to use for combo hotkey 8.'] = 'Taste für Kombo-Hotkey 8.';
L['Button to use to erase characters.'] = 'Taste zum Löschen von Zeichen.';
L['Button to use to move the cursor leftwards.'] = 'Taste, um den Cursor nach links zu bewegen.';
L['Button to use to move the cursor rightwards.'] = 'Taste, um den Cursor nach rechts zu bewegen.';
L['Button to use to trigger the enter command.'] = 'Taste zum Auslösen des Enter-Befehls.';
L['Button to use to trigger the escape command.'] = 'Taste zum Auslösen des Escape-Befehls.';
L['Button to use to trigger the space command.'] = 'Taste zum Auslösen des Leerzeichen-Befehls.';
L['Button used to close a ring without using anything. The game menu key also closes the ring.'] = 'Taste, mit der ein Ring geschlossen wird, ohne etwas zu benutzen. Die Spielmenü-Taste schließt den Ring ebenfalls.';
L['Button used to confirm a selected item from a ring.'] = 'Taste zum Bestätigen eines aus einem Ring ausgewählten Eintrags.';
L['Button used to remove a selected item from an editable ring.'] = 'Taste zum Entfernen eines ausgewählten Eintrags aus einem editierbaren Ring.';
L['Button |cFF00FFFF%s|r'] = 'Taste |cFF00FFFF%s|r';
L['Buttons'] = 'Tasten';
L['Buttons in the cluster bar.'] = 'Tasten in der Cluster-Leiste.';
L['Buttons in the group.'] = 'Tasten in der Gruppe.';
L['By default, shows modifiers on mouseover and on cooldown.'] = 'Zeigt Modifikatoren standardmäßig beim Mouseover und bei Abklingzeiten.';
L['Cable in hand: %s. Drop it on a bar to plug it in.'] = 'Kabel in der Hand: %s. Lege es auf einer Leiste ab, um es einzustecken.';
L['Camera 2D Deadzone'] = 'Kamera 2D-Deadzone';
L['Camera Look'] = 'Kamera-Blick';
L['Camera Look is a temporary turn of the camera based on the current analog input.'] = 'Kamera-Blick ist eine temporäre Kameradrehung basierend auf der aktuellen analogen Eingabe.';
L['Camera Pitch Axis'] = 'Kamera-Pitch-Achse';
L['Camera Pitch Speed'] = 'Kamera-Pitch-Geschwindigkeit';
L['Camera Pitch-Only Deadzone'] = 'Kamera-Pitch-Only-Deadzone';
L['Camera speed for pitch - moving up/down.'] = 'Kamerageschwindigkeit für Pitch – nach oben/unten bewegen.';
L['Camera speed for yaw - turning left/right.'] = 'Kamerageschwindigkeit für Yaw – nach links/rechts drehen.';
L['Camera Yaw Axis'] = 'Kamera-Yaw-Achse';
L['Camera Yaw Speed'] = 'Kamera-Yaw-Geschwindigkeit';
L['Camera Yaw-Only Deadzone'] = 'Kamera-Yaw-Only-Deadzone';
L['Cancel Button'] = 'Abbrechen-Taste';
L['Cannot open configuration menu in combat.'] = 'Konfigurationsmenü kann nicht im Kampf geöffnet werden.';
L['Cannot swap bags in combat.'] = 'Taschen können im Kampf nicht getauscht werden.';
L['Casting Bar'] = 'Zauberleiste';
L['Casting this spell without an assistable target opens the ring to pick the target.'] = 'Das Wirken dieses Zaubers ohne unterstützbares Ziel öffnet den Ring zur Zielauswahl.';
L['Center Gap'] = 'Mittel-Abstand';
L['Center gap, as fraction of overall crosshair size.'] = 'Mittel-Abstand als Bruchteil der gesamten Fadenkreuzgröße.';
L['Change before touchpad moves the cursor.'] = 'Schwelle, bevor das Touchpad den Cursor bewegt.';
L['Change bluetooth state for active device.'] = 'Bluetooth-Status für aktives Gerät ändern.';
L['Change or print a value from the active device configuration.'] = 'Wert aus der aktiven Gerätekonfiguration ändern oder ausgeben.';
L['Character Specific'] = 'Charakterspezifisch';
L['Charging'] = 'Lädt';
L['Choose'] = 'Auswählen';
L['Choose a negative value to invert the axis.'] = 'Wähle einen negativen Wert, um die Achse zu invertieren.';
L['Choose what the bottom or only watch bar text displays.'] = 'Wählt, was der Text der unteren oder einzigen Beobachtungsleiste anzeigt.';
L['Choose what the top watch bar text displays.'] = 'Wählt, was der Text der oberen Beobachtungsleiste anzeigt.';
L['Choose when to show text on the bottom or only watch bar.'] = 'Wählt, wann Text auf der unteren oder einzigen Beobachtungsleiste angezeigt wird.';
L['Choose when to show text on the top watch bar.'] = 'Wählt, wann Text auf der oberen Beobachtungsleiste angezeigt wird.';
L['Class Bar'] = 'Klassenleiste';
L['Class Colored Health'] = 'Klassenfarbene Gesundheit';
L['Clear all items from this set.'] = 'Alle Einträge aus diesem Set löschen.';
L['Clear Binding'] = 'Belegung löschen';
L['Clear configured gamepad bindings and reload interface.'] = 'Konfigurierte Gamepad-Belegungen löschen und Interface neu laden.';
L['Clear Focus Deadzone'] = 'Fokus-Deadzone löschen';
L['Clear Focus Mode'] = 'Fokus-Modus löschen';
L['Clear Focus Time'] = 'Fokus-Löschzeit';
L['Clear Slot'] = 'Platz leeren';
L['Clear slot or binding'] = 'Platz oder Belegung löschen';
L['Click here to reset your device profile.'] = 'Klicke hier, um dein Geräteprofil zurückzusetzen.';
L['Click on Down'] = 'Klick bei Drücken';
L['Click Override Button'] = 'Klick-Override-Taste';
L['Click Override Condition'] = 'Klick-Override-Bedingung';
L['Click to close.'] = 'Klicken zum Schließen.';
L['Click to equip this bag in the slot.'] = 'Klicken, um diese Tasche im Platz anzulegen.';
L['Click to open.'] = 'Klicken zum Öffnen.';
L['Cluster Action Bar'] = 'Cluster-Aktionsleiste';
L['Cluster Handle'] = 'Cluster-Griff';
L['Cluster Modifier Toggle'] = 'Cluster-Modifikator-Umschalter';
L['Clusters'] = 'Cluster';
L['Color'] = 'Farbe';
L['Color accent of radial menu items.'] = 'Farbakzent radialer Menüeinträge.';
L['Color and opacity of the empty portion of the watch bars.'] = 'Farbe und Deckkraft des leeren Teils der Beobachtungsleisten.';
L['Color of a partially selected slice.'] = 'Farbe eines teilweise ausgewählten Segments.';
L['Color of the active slice.'] = 'Farbe des aktiven Segments.';
L['Color of the cooldown swipe effect on buttons.'] = 'Farbe des Abklingzeit-Wischeffekts auf den Tasten.';
L['Color of the counter text on buttons.'] = 'Farbe des Zählertextes auf den Tasten.';
L['Color of the divider.'] = 'Farbe des Trenners.';
L['Color of the hotkey text on buttons.'] = 'Farbe des Hotkey-Textes auf den Tasten.';
L['Color of the macro text on buttons.'] = 'Farbe des Makrotextes auf den Tasten.';
L['Color of the main XP bar.'] = 'Farbe der Haupt-XP-Leiste.';
L['Color of the mana indicator on buttons.'] = 'Farbe der Mana-Anzeige auf den Tasten.';
L['Color of the range indicator on buttons.'] = 'Farbe der Reichweiten-Anzeige auf den Tasten.';
L['Color of the reticle and the aim indicator.'] = 'Farbe des Visiers und der Zielanzeige.';
L['Color of the sticky selection slice.'] = 'Farbe des Sticky-Auswahl-Segments.';
L['Color of the vertices on the border of buttons.'] = 'Farbe der Vertices am Rand der Tasten.';
L['Color the health bars in the target ring by class.'] = 'Färbt die Gesundheitsbalken im Ziel-Ring nach Klasse.';
L['Color tint for combo hotkey 1.'] = 'Farbton für Kombo-Hotkey 1.';
L['Color tint for combo hotkey 2.'] = 'Farbton für Kombo-Hotkey 2.';
L['Color tint for combo hotkey 3.'] = 'Farbton für Kombo-Hotkey 3.';
L['Color tint for combo hotkey 4.'] = 'Farbton für Kombo-Hotkey 4.';
L['Color tint for combo hotkey 5.'] = 'Farbton für Kombo-Hotkey 5.';
L['Color tint for combo hotkey 6.'] = 'Farbton für Kombo-Hotkey 6.';
L['Color tint for combo hotkey 7.'] = 'Farbton für Kombo-Hotkey 7.';
L['Color tint for combo hotkey 8.'] = 'Farbton für Kombo-Hotkey 8.';
L['Colors are written as AARRGGBB in hexadecimal.'] = 'Farben werden hexadezimal als AARRGGBB geschrieben.';
L['Combat bar'] = 'Kampfleiste';
L['Combination to show, written with the same shorthand as a modifier driver.'] = 'Anzuzeigende Kombination, in derselben Kurzschreibweise wie ein Modifikator-Treiber.';
L['Combine with '] = 'Kombiniere mit ';
L['Combine with use on demand for full cursor control.'] = 'Kombiniere mit „Bei Bedarf“ für volle Cursor-Kontrolle.';
L['Combined Input Overlap Time'] = 'Kombi-Eingabe-Überlappungszeit';
L['Combo Button 1'] = 'Kombo-Taste 1';
L['Combo Button 2'] = 'Kombo-Taste 2';
L['Combo Button 3'] = 'Kombo-Taste 3';
L['Combo Button 4'] = 'Kombo-Taste 4';
L['Combo Button 5'] = 'Kombo-Taste 5';
L['Combo Button 6'] = 'Kombo-Taste 6';
L['Combo Button 7'] = 'Kombo-Taste 7';
L['Combo Button 8'] = 'Kombo-Taste 8';
L['Combo Color 1'] = 'Kombo-Farbe 1';
L['Combo Color 2'] = 'Kombo-Farbe 2';
L['Combo Color 3'] = 'Kombo-Farbe 3';
L['Combo Color 4'] = 'Kombo-Farbe 4';
L['Combo Color 5'] = 'Kombo-Farbe 5';
L['Combo Color 6'] = 'Kombo-Farbe 6';
L['Combo Color 7'] = 'Kombo-Farbe 7';
L['Combo Color 8'] = 'Kombo-Farbe 8';
L['Comma-separated list of container frames to scan for unit frames and action buttons.'] = 'Kommagetrennte Liste von Containerrahmen, die nach Einheitenfenstern und Aktionsschaltflächen durchsucht werden.';
L['Command Modifier'] = 'Befehls-Modifikator';
L['Command the key runs instead of typing text.'] = 'Befehl, den die Taste ausführt, statt Text einzugeben.';
L['Common'] = 'Häufig';
L['Configure the casting bar.'] = 'Konfiguriere die Zauberleiste.';
L['Configure the class related bar.'] = 'Konfiguriere die klassenbezogene Leiste.';
L['Connect your controller.'] = 'Verbinde deinen Controller.';
L['Connected device(s):'] = 'Verbundene(s) Gerät(e):';
L['ConsolePort'] = 'ConsolePort';
L['ConsolePort_Menu'] = 'ConsolePort_Menu';
L['Context Button'] = 'Kontext-Taste';
L['Controls the cutoff range where an interactable target or object can be found.'] = 'Steuert die Grenzreichweite, bei der ein interagierbares Ziel oder Objekt gefunden werden kann.';
L['Controls when your character starts running. Expressed as a fraction of your total movement stick radius.'] = 'Steuert, wann dein Charakter zu rennen beginnt. Als Bruchteil deines gesamten Bewegungs-Stick-Radius.';
L['Copy'] = 'Kopieren';
L['Copy %s from %s:'] = '%s von %s kopieren:';
L['Copy this element to a new name.'] = 'Dieses Element unter neuem Namen kopieren.';
L['Correlation between stick position and pie selection.'] = 'Korrelation zwischen Stick-Position und Tortenauswahl.';
L['Could not identify the macro in action slot %d; it will be left out of the export.'] = 'Das Makro in Aktionsplatz %d konnte nicht identifiziert werden; es wird aus dem Export ausgelassen.';
L['Create Binding Preset'] = 'Belegungs-Voreinstellung erstellen';
L['Critical'] = 'Kritisch';
L['Critical, Low, Medium, High, Wired/Charging, or Unknown/Disconnected.'] = 'Kritisch, Niedrig, Mittel, Hoch, Verkabelt/Lädt oder Unbekannt/Getrennt.';
L['Crossbar: Minimal'] = 'Crossbar: Minimal';
L['Crossbar: Triggers'] = 'Crossbar: Trigger';
L['Crossbar: Triple'] = 'Crossbar: Dreifach';
L['Crosshair'] = 'Fadenkreuz';
L['Crosshair: four lines around a gap. Reticle: a small dot.'] = 'Fadenkreuz: vier Linien um eine Lücke. Visier: ein kleiner Punkt.';
L['Ctrl held'] = 'Strg gehalten';
L['Current/Max'] = 'Aktuell/Max';
L['Cursor Acceleration'] = 'Cursor-Beschleunigung';
L['Cursor acceleration for touchpad control.'] = 'Cursor-Beschleunigung für Touchpad-Steuerung.';
L['Cursor appears on demand, instead of in response to a panel showing up.'] = 'Cursor erscheint bei Bedarf, statt als Reaktion auf ein erscheinendes Fenster.';
L['Cursor hides when you start moving, if free of obstacles.'] = 'Cursor versteckt sich beim Bewegen, sofern frei von Hindernissen.';
L['Cursor Max Speed'] = 'Cursor-Höchstgeschwindigkeit';
L['Cursor Move Threshold'] = 'Cursor-Bewegungsschwelle';
L['Cursor Speed'] = 'Cursor-Geschwindigkeit';
L['Cursor speed for touchpad control.'] = 'Cursor-Geschwindigkeit für Touchpad-Steuerung.';
L['Cursor Start Speed'] = 'Cursor-Startgeschwindigkeit';
L['Custom %d-%d'] = 'Eigener Bereich %d-%d';
L['Custom color to use for the touchpad LED.'] = 'Benutzerdefinierte Farbe für die Touchpad-LED.';
L['Custom condition'] = 'Eigene Bedingung';
L['Cyan'] = 'Cyan';
L['Deadzone for simple point-to-select rings.'] = 'Deadzone für einfache Point-to-Select-Ringe.';
L['Deadzone to clear focus after intercepting stick input.'] = 'Deadzone zum Löschen des Fokus nach Stick-Eingabe.';
L['Decrease'] = 'Verringern';
L['Decrease lightness'] = 'Helligkeit verringern';
L['Decrease opacity'] = 'Deckkraft verringern';
L['Default Action'] = 'Standardaktion';
L['Default to '] = 'Standardmäßig ';
L['Delay before reactivating interface cursor after leaving combat, in seconds.'] = 'Verzögerung, bevor der Interface-Cursor nach Verlassen des Kampfes reaktiviert wird, in Sekunden.';
L['Delay before starting to adjust angle when camera control is idle, in seconds.'] = 'Verzögerung vor dem Justieren des Winkels bei inaktiver Kamerasteuerung, in Sekunden.';
L['Delay is doubled if you are dead.'] = 'Verzögerung verdoppelt sich, wenn du tot bist.';
L['Delay until a movement is repeated, when holding down a direction, in seconds.'] = 'Verzögerung, bis eine Bewegung beim Halten einer Richtung wiederholt wird, in Sekunden.';
L['Delay until the first movement is repeated, when holding down a direction, in seconds.'] = 'Verzögerung, bis die erste Bewegung beim Halten einer Richtung wiederholt wird, in Sekunden.';
L['Delete Key'] = 'Taste löschen';
L['Delete Layer'] = 'Ebene löschen';
L['Delete layer %s?'] = 'Ebene %s löschen?';
L['Delete Row'] = 'Zeile löschen';
L['Delete the row holding the selected key?'] = 'Die Zeile mit der ausgewählten Taste löschen?';
L['Delete the selected key?'] = 'Die ausgewählte Taste löschen?';
L['Delete this element.'] = 'Dieses Element löschen.';
L['Depth'] = 'Tiefe';
L['Depth of the divider.'] = 'Tiefe des Trenners.';
L['Designed for the directional pad followed by face buttons.'] = 'Ausgelegt für das Steuerkreuz, gefolgt von den Aktionstasten.';
L['Designed for the directional pad without a modifier.'] = 'Ausgelegt für das Steuerkreuz ohne Modifikator.';
L['Detected %d out of 8 possible sensors.'] = '%d von 8 möglichen Sensoren erkannt.';
L['Detected %d valid button(s).'] = '%d gültige Taste(n) erkannt.';
L['Device Information'] = 'Geräteinformationen';
L['Device Mappings'] = 'Gerätezuordnungen';
L['Device Profiles'] = 'Geräteprofile';
L['Device Selection'] = 'Geräteauswahl';
L['Device Settings'] = 'Geräteeinstellungen';
L['Diamond Grid'] = 'Rautengitter';
L['Dictionary Match Alphabet'] = 'Wörterbuch-Match-Alphabet';
L['Dictionary Match Pattern'] = 'Wörterbuch-Match-Muster';
L['Direction'] = 'Richtung';
L['Direction for flyout buttons, such as portals, poisons, and pet utilities.'] = 'Richtung für Flyout-Tasten, z. B. Portale, Gifte und Begleiter-Werkzeuge.';
L['Direction of the button cluster.'] = 'Richtung des Tasten-Clusters.';
L['Disable Drag and Drop'] = 'Ziehen und Ablegen deaktivieren';
L['Disable dragging and dropping abilities on action bars.'] = 'Ziehen und Ablegen von Fähigkeiten auf Aktionsleisten deaktivieren.';
L['Disable free-roaming mouse cursor when you jump.'] = 'Freien Mauscursor beim Springen deaktivieren.';
L['Disable free-roaming mouse cursor when you use your sticks.'] = 'Freien Mauscursor bei Stick-Verwendung deaktivieren.';
L['Disable Hotkey Rendering'] = 'Hotkey-Darstellung deaktivieren';
L['Disable if your mouse cursor is invisible.'] = 'Deaktiviere, wenn dein Mauscursor unsichtbar ist.';
L['Disable repeated cursor movements - each click will only move the cursor once.'] = 'Wiederholte Cursor-Bewegungen deaktivieren – jeder Klick bewegt den Cursor nur einmal.';
L['Disable Repeated Movement'] = 'Wiederholte Bewegung deaktivieren';
L['Disable to use discrete legacy movement controls.'] = 'Deaktiviere, um diskrete Legacy-Bewegungssteuerung zu verwenden.';
L['Disable Wrapping'] = 'Umlauf deaktivieren';
L['Disables customization to hotkeys on regular action bars.'] = 'Deaktiviert die Anpassung von Hotkeys auf regulären Aktionsleisten.';
L['Disabling this may cause worse performance with many panels open.'] = 'Deaktivieren kann bei vielen geöffneten Fenstern zu schlechterer Performance führen.';
L['Disconnected'] = 'Getrennt';
L['Discord'] = 'Discord';
L['Disenchant'] = 'Entzaubern';
L['Display icon next to the power level for the current active gamepad.'] = 'Symbol neben dem Akkustand für das aktuell aktive Gamepad anzeigen.';
L['Display power level for the current active gamepad.'] = 'Akkustand für das aktuell aktive Gamepad anzeigen.';
L['Display power level status text for the current active gamepad.'] = 'Akkustand-Statustext für das aktuell aktive Gamepad anzeigen.';
L['Display the action bar grid when picking up a spell on the cursor.'] = 'Aktionsleisten-Raster beim Aufnehmen eines Zaubers auf den Cursor anzeigen.';
L['Displays a briefing for newly acquired abilities.'] = 'Zeigt einen Briefing-Text für neu erworbene Fähigkeiten an.';
L['Divider'] = 'Trenner';
L['Do you want to load settings for %s?'] = 'Möchtest du Einstellungen für %s laden?';
L['Does not affect actual ability to interact with the target, which may have a different range.'] = 'Beeinflusst nicht die tatsächliche Fähigkeit, mit dem Ziel zu interagieren, die eine andere Reichweite haben kann.';
L['Donate via PayPal'] = 'Via PayPal spenden';
L['Dot Size'] = 'Punktgröße';
L['Double Tap Modifier'] = 'Doppeltipp-Modifikator';
L['Double Tap Timeframe'] = 'Doppeltipp-Zeitfenster';
L['Doubled Bar'] = 'Doppelte Leiste';
L['Drag the cable to another bar, or left click to pick it up.'] = 'Ziehe das Kabel auf eine andere Leiste oder nimm es mit Linksklick auf.';
L['Drag the name to change the order. The first rule that applies wins.'] = 'Ziehe den Namen, um die Reihenfolge zu ändern. Die erste zutreffende Regel gewinnt.';
L['Dynamic Pitch'] = 'Dynamischer Pitch';
L['Dynamic will use the button set that does not conflict with your '] = '„Dynamisch“ verwendet den Tastensatz, der nicht mit deinem ';
L['E.g. '] = 'z. B. ';
L['Edit Binding'] = 'Belegung bearbeiten';
L['Edit Mode'] = 'Bearbeitungsmodus';
L['Edit Slot'] = 'Platz bearbeiten';
L['Every layer needs at least one key.'] = 'Jede Ebene braucht mindestens eine Taste.';
L['Export action bar paging'] = 'Aktionsleisten-Seitenwechsel exportieren';
L['Filled by the game'] = 'Vom Spiel gefüllt';
L['First slot of the new target. It covers %d slots from there.'] = 'Erster Platz des neuen Ziels. Es umfasst von dort an %d Plätze.';
L['Flying'] = 'Fliegend';
L['Friendly target'] = 'Freundliches Ziel';
L['Gamepad Bar %d'] = 'Gamepad-Leiste %d';
L['Gamepad Bars'] = 'Gamepad-Leisten';
L['Gamepad Extra Bars'] = 'Gamepad-Zusatzleisten';
L['Gap'] = 'Lücke';
L['Grid Position'] = 'Gitterposition';
L['Gyro'] = 'Gyroskop';
L['Gyro Scale'] = 'Gyroskop-Skalierung';
L['Has bindings'] = 'Hat Belegungen';
L['Height of the key in rows.'] = 'Höhe der Taste in Zeilen.';
L['Help'] = 'Hilfe';
L['Hostile target'] = 'Feindliches Ziel';
L['How far the gyro pointer travels for a given tilt.'] = 'Wie weit sich der Gyroskop-Zeiger bei einer bestimmten Neigung bewegt.';
L['In a group'] = 'In einer Gruppe';
L['In combat'] = 'Im Kampf';
L['Include the current action bar paging in the preset data.'] = 'Den aktuellen Aktionsleisten-Seitenwechsel in die Voreinstellungsdaten aufnehmen.';
L['Indoors'] = 'Drinnen';
L['Key'] = 'Taste';
L['Key %s failed: %s'] = 'Taste %s fehlgeschlagen: %s';
L['Key %s has nothing to pick from right now.'] = 'Taste %s hat gerade nichts zur Auswahl.';
L['Keyboard Bars'] = 'Tastatur-Leisten';
L['Keyboard Grid Layout'] = 'Tastatur-Gitterlayout';
L['Keyboard grid layout has been updated.'] = 'Das Gitterlayout der Tastatur wurde aktualisiert.';
L['Keyboard Labels'] = 'Tastaturbeschriftungen';
L['Keyboard Layout'] = 'Tastaturlayout';
L['Keyboard Radial Layout'] = 'Tastatur-Radiallayout';
L['Label'] = 'Beschriftung';
L['Layer'] = 'Ebene';
L['Layer: %s'] = 'Ebene: %s';
L['Layers'] = 'Ebenen';
L['Macro condition, without brackets. Example: combat,harm'] = 'Makrobedingung, ohne Klammern. Beispiel: combat,harm';
L['Modifier States'] = 'Modifikatorzustände';
L['Mounted'] = 'Aufgesessen';
L['Name of the layer, shown on keys that switch to it.'] = 'Name der Ebene, angezeigt auf Tasten, die zu ihr wechseln.';
L['Next Layer'] = 'Nächste Ebene';
L['Out of combat'] = 'Außerhalb des Kampfes';
L['Outdoors'] = 'Draußen';
L['Override bar'] = 'Überschreibungsleiste';
L['Page of %s'] = 'Seite von %s';
L['Pick a condition on the empty jack of a bar, then click the bar to plug into. Drag a cable to move it, drag the name of a rule to change the order, and right click a jack to remove the rule.'] = 'Wähle an der leeren Buchse einer Leiste eine Bedingung und klicke dann auf die Leiste, in die gesteckt werden soll. Ziehe ein Kabel, um es zu versetzen, ziehe den Namen einer Regel, um die Reihenfolge zu ändern, und klicke mit rechts auf eine Buchse, um die Regel zu entfernen.';
L['Pick when this bar shows another bar, then pick that bar.'] = 'Wähle, wann diese Leiste eine andere Leiste zeigt, und wähle dann diese Leiste.';
L['Pointer'] = 'Zeiger';
L['Possess bar'] = 'Besessenheitsleiste';
L['Quick Bar %d'] = 'Schnellleiste %d';
L['Quick Bars'] = 'Schnellleisten';
L['Radial'] = 'Radial';
L['Remove %s and every rule that pages to it?'] = '%s und jede Regel entfernen, die dorthin wechselt?';
L['Remove every paging rule of %s?'] = 'Alle Seitenwechsel-Regeln von %s entfernen?';
L['Remove the rule %s from %s?'] = 'Die Regel %s von %s entfernen?';
L['Reset'] = 'Zurücksetzen';
L['Reset action bar paging to the defaults? Every paging rule you made is removed.'] = 'Aktionsleisten-Seitenwechsel auf die Standardwerte zurücksetzen? Jede von dir erstellte Seitenwechsel-Regel wird entfernt.';
L['Reset the keyboard to the default layout. Nothing is written until you save.'] = 'Setzt die Tastatur auf das Standardlayout zurück. Nichts wird gespeichert, bis du speicherst.';
L['Reset the keyboard to the default layout?'] = 'Tastatur auf das Standardlayout zurücksetzen?';
L['Restore Default'] = 'Standard wiederherstellen';
L['Right click to remove the rule.'] = 'Rechtsklick, um die Regel zu entfernen.';
L['Save the layouts and close the editor.'] = 'Speichert die Layouts und schließt den Editor.';
L['Screen position of the grid keyboard. Drag the keyboard frame by its border to move it.'] = 'Bildschirmposition der Gittertastatur. Ziehe den Tastaturrahmen am Rand, um ihn zu verschieben.';
L['Select a free bar to give it bindings and paging rules.'] = 'Wähle eine freie Leiste, um ihr Belegungen und Seitenwechsel-Regeln zu geben.';
L['Several bars page to this bar. Bindings are set on those bars.'] = 'Mehrere Leisten wechseln auf diese Leiste. Belegungen werden auf jenen Leisten festgelegt.';
L['Shift held'] = 'Umschalt gehalten';
L['Slots %s'] = 'Plätze %s';
L['Set %d'] = 'Set %d';
L['Slots %s, set %d'] = 'Plätze %s, Set %d';
L['Stance/Form %d'] = 'Haltung/Gestalt %d';
L['Stances and Forms'] = 'Haltungen und Gestalten';
L['Stealth bar'] = 'Verstohlenheitsleiste';
L['Stealthed'] = 'Verstohlen';
L['Sticks'] = 'Sticks';
L['Swimming'] = 'Schwimmend';
L['Temporary shapeshift'] = 'Vorübergehende Gestaltwandlung';
L['The game blocked that input here. Your text was kept.'] = 'Das Spiel hat diese Eingabe hier blockiert. Dein Text wurde behalten.';
L['Type Key'] = 'Taste eingeben';
L['What the binding does when no hotkey prompt is selected.'] = 'Was die Belegung tut, wenn keine Hotkey-Anzeige ausgewählt ist.';
L['empty'] = 'leer';
L['Emulate '] = 'Emulieren ';
L['Emulate P1 '] = 'P1 emulieren ';
L['Emulate P2 '] = 'P2 emulieren ';
L['Emulate P3 '] = 'P3 emulieren ';
L['Emulate P4 '] = 'P4 emulieren ';
L['Enable'] = 'Aktivieren';
L['Enable all modifier states for the cluster, including unmapped modifiers.'] = 'Alle Modifikator-Zustände für den Cluster aktivieren, einschließlich nicht zugeordneter Modifikatoren.';
L['Enable Animation'] = 'Animation aktivieren';
L['Enable casting bar ownership.'] = 'Besitz der Zauberleiste aktivieren.';
L['Enable class bar ownership.'] = 'Besitz der Klassenleiste aktivieren.';
L['Enable Cooldown Numbers'] = 'Abklingzeit-Zahlen aktivieren';
L['Enable Group Loot'] = 'Gruppenbeute aktivieren';
L['Enable Interact Key'] = 'Interaktionstaste aktivieren';
L['Enable interact key to interact with objects and creatures in the game world.'] = 'Interaktionstaste aktivieren, um mit Objekten und Kreaturen in der Spielwelt zu interagieren.';
L['Enable Lazy Loading'] = 'Verzögertes Laden aktivieren';
L['Enable Mouse Handling'] = 'Maus-Steuerung aktivieren';
L['Enable Player Interact'] = 'Spieler-Interaktion aktivieren';
L['Enable Popups'] = 'Popups aktivieren';
L['Enable separate strafe angle threshold for when your character is in the air.'] = 'Separate Strafe-Winkel-Schwelle aktivieren, wenn dein Charakter in der Luft ist.';
L['Enable Sound'] = 'Ton aktivieren';
L['Enable Strafe Angle (Jump)'] = 'Strafe-Winkel aktivieren (Sprung)';
L['Enable Tint'] = 'Tönung aktivieren';
L['Enable touch tap to press touchpad buttons.'] = 'Berührungs-Tippen zum Drücken von Touchpad-Tasten aktivieren.';
L['Enable Touchpad Cursor'] = 'Touchpad-Cursor aktivieren';
L['Enable Vehicle'] = 'Fahrzeug aktivieren';
L['Enable Watch Bars'] = 'Beobachtungsleisten aktivieren';
L['Enemy Soft Targeting'] = 'Feindliches Soft-Zielsystem';
L['Enter'] = 'Eingabe';
L['Equippable items of poor quality will not be sold while your character is below this level.'] = 'Anlegbare Gegenstände schlechter Qualität werden nicht verkauft, solange dein Charakter unter diesem Level ist.';
L['Erase'] = 'Löschen';
L['Escape'] = 'Esc';
L['Every element type in one layout, for testing.'] = 'Jeder Elementtyp in einem Layout, zum Testen.';
L['Exit the vehicle you are currently controlling.'] = 'Verlasse das Fahrzeug, das du gerade steuerst.';
L['Exit Vehicle'] = 'Fahrzeug verlassen';
L['Explicit only matches hard locked targets through using a targeting binding, while implicit matches targets you attack.'] = 'Explizit passt nur hart gelockte Ziele über eine Zielbelegung, während implizit Ziele passt, die du angreifst.';
L['Export'] = 'Exportieren';
L['Export %s to a string:'] = '%s zu einer Zeichenkette exportieren:';
L['Export action page logic'] = 'Aktionsseiten-Logik exportieren';
L['Export All'] = 'Alle exportieren';
L['Export all your custom presets to a string that can be shared with others.'] = 'Alle deine benutzerdefinierten Voreinstellungen zu einer teilbaren Zeichenkette exportieren.';
L['Export current options'] = 'Aktuelle Optionen exportieren';
L['Export serialized settings for sharing or backup.'] = 'Serialisierte Einstellungen zum Teilen oder Sichern exportieren.';
L['Export this preset to a string that can be shared with others.'] = 'Diese Voreinstellung zu einer teilbaren Zeichenkette exportieren.';
L['Expressed in milliseconds. Pressing any combination of modifier and button will cancel the effect.'] = 'In Millisekunden. Drücken einer beliebigen Kombination aus Modifikator und Taste bricht den Effekt ab.';
L['Fade Buttons'] = 'Tasten ausblenden';
L['Fade out the pet ring when not moused over.'] = 'Begleiterring ausblenden, wenn nicht über ihn gefahren wird.';
L['Fade out the watch bars when not mousing over the toolbar.'] = 'Beobachtungsleisten ausblenden, wenn nicht über die Werkzeugleiste gefahren wird.';
L['Fade Watch Bars'] = 'Beobachtungsleisten ausblenden';
L['Features'] = 'Funktionen';
L['File'] = 'Datei';
L['Filter Condition'] = 'Filter-Bedingung';
L['Filter condition to find raid cursor frames, as a boolean expression in Lua.'] = 'Filter-Bedingung zum Finden von Schlachtzugscursor-Fenstern, als boolescher Ausdruck in Lua.';
L['Flavor'] = 'Variante';
L['Flyout Direction'] = 'Flyout-Richtung';
L['FOAS Adjust Delay'] = 'FOAS-Anpassungsverzögerung';
L['FOAS Adjust Ease In'] = 'FOAS-Einblendung';
L['Follow Layer'] = 'Ebene folgen';
L['Follow On A Stick (FOAS)'] = 'Follow On A Stick (FOAS)';
L['Font Flags'] = 'Schrift-Flags';
L['Font flags of the counter text on buttons.'] = 'Schrift-Flags des Zählertextes auf den Tasten.';
L['Font flags of the hotkey text on buttons.'] = 'Schrift-Flags des Hotkey-Textes auf den Tasten.';
L['Font flags of the macro text on buttons.'] = 'Schrift-Flags des Makrotextes auf den Tasten.';
L['Font Size'] = 'Schriftgröße';
L['Font size of the counter text on buttons.'] = 'Schriftgröße des Zählertextes auf den Tasten.';
L['Font size of the hotkey text on buttons.'] = 'Schriftgröße des Hotkey-Textes auf den Tasten.';
L['Font size of the macro text on buttons.'] = 'Schriftgröße des Makrotextes auf den Tasten.';
L['Font size of the ring slice buttons.'] = 'Schriftgröße der Ringsegment-Tasten.';
L['for this character only'] = 'nur für diesen Charakter';
L['Force Hard Target'] = 'Hartes Ziel erzwingen';
L['Form %d'] = 'Gestalt %d';
L['Format'] = 'Format';
L['Frame level of the element.'] = 'Fenster-Level des Elements.';
L['Frame Level Offset'] = 'Fenster-Level-Offset';
L['Frame level offset of the hotkey prompt, relative to the unit frame.'] = 'Fenster-Level-Offset des Hotkey-Prompts relativ zum Einheitenfenster.';
L['Frame Scan Containers'] = 'Rahmen-Scan-Container';
L['Frame strata of the element.'] = 'Fenster-Strata des Elements.';
L['Free Cursor Timein'] = 'Freier Cursor-Einblendung';
L['Frees your mouse cursor when used, if the cursor is currently center-fixed or hidden.'] = 'Befreit deinen Mauscursor, wenn der Cursor derzeit mittig fixiert oder versteckt ist.';
L['Friend Soft Targeting'] = 'Freundliches Soft-Zielsystem';
L['Friendly Players Only'] = 'Nur freundliche Spieler';
L['Full State Modifier'] = 'Voll-Status-Modifikator';
L['Gallery'] = 'Galerie';
L['Game Menu'] = 'Spielmenü';
L['Gamepad bar that swaps to the stance or form bar, the way the main action bar does for a keyboard.'] = 'Gamepad-Leiste, die zur Haltungs- oder Gestaltleiste wechselt, so wie es die Hauptaktionsleiste bei der Tastatur tut.';
L['Global color of the tint effect on the toolbar and dividers.'] = 'Globale Farbe des Tint-Effekts auf Werkzeugleiste und Trennern.';
L['Global Scale'] = 'Globale Skalierung';
L['Global Visibility'] = 'Globale Sichtbarkeit';
L['Glyph'] = 'Glyphe';
L['Green'] = 'Grün';
L['Grid'] = 'Gitter';
L['Ground Targeting Cursor'] = 'Cursor für Bodenzielsystem';
L['Ground targeting means anything you place on the ground.'] = 'Bodenzielsystem bedeutet alles, was du am Boden platzierst.';
L['Ground Tilt'] = 'Bodenneigung';
L['Ground-targeted spells use the free cursor instead of the center-fixed reticle.'] = 'Bodenzielzauber nutzen den freien Cursor statt des mittig fixierten Visiers.';
L['Group buttons by modifier in a diamond layout.'] = 'Tasten nach Modifikator in einem Rautenlayout gruppieren.';
L['Group buttons by modifier in a grid layout.'] = 'Tasten nach Modifikator in einem Gitterlayout gruppieren.';
L['Group buttons for left and right triggers, with modifier swapping.'] = 'Tasten für linken und rechten Trigger mit Modifikator-Tausch gruppieren.';
L['Group buttons in a single crossbar layout, with modifier swapping.'] = 'Tasten in einem einzelnen Crossbar-Layout mit Modifikator-Tausch gruppieren.';
L['Group buttons in three layouts, with modifier swapping.'] = 'Tasten in drei Layouts mit Modifikator-Tausch gruppieren.';
L['Groups'] = 'Gruppen';
L['Guide'] = 'Anleitung';
L['Height'] = 'Höhe';
L['Height of the artwork.'] = 'Höhe des Artworks.';
L['Height of the cluster bar.'] = 'Höhe der Cluster-Leiste.';
L['Height of the crosshair, in scaled pixel units.'] = 'Höhe des Fadenkreuzes in skalierten Pixeleinheiten.';
L['Height of the group.'] = 'Höhe der Gruppe.';
L['Hidden'] = 'Ausgeblendet';
L['Hide'] = 'Ausblenden';
L['Hide Action Bar 2'] = 'Aktionsleiste 2 ausblenden';
L['Hide Action Bar 3'] = 'Aktionsleiste 3 ausblenden';
L['Hide Action Bar 4'] = 'Aktionsleiste 4 ausblenden';
L['Hide Action Bar 5'] = 'Aktionsleiste 5 ausblenden';
L['Hide Action Bar 6'] = 'Aktionsleiste 6 ausblenden';
L['Hide Action Bar 7'] = 'Aktionsleiste 7 ausblenden';
L['Hide Action Bar 8'] = 'Aktionsleiste 8 ausblenden';
L['Hide Blizzard\'s action bar 2 instead of leaving it on screen next to the gamepad bars.'] = 'Blendet Blizzards Aktionsleiste 2 aus, statt sie neben den Gamepad-Leisten auf dem Bildschirm zu lassen.';
L['Hide Blizzard\'s action bar 3 instead of leaving it on screen next to the gamepad bars.'] = 'Blendet Blizzards Aktionsleiste 3 aus, statt sie neben den Gamepad-Leisten auf dem Bildschirm zu lassen.';
L['Hide Blizzard\'s action bar 4 instead of leaving it on screen next to the gamepad bars.'] = 'Blendet Blizzards Aktionsleiste 4 aus, statt sie neben den Gamepad-Leisten auf dem Bildschirm zu lassen.';
L['Hide Blizzard\'s action bar 5 instead of leaving it on screen next to the gamepad bars.'] = 'Blendet Blizzards Aktionsleiste 5 aus, statt sie neben den Gamepad-Leisten auf dem Bildschirm zu lassen.';
L['Hide Blizzard\'s action bar 6 instead of leaving it on screen next to the gamepad bars.'] = 'Blendet Blizzards Aktionsleiste 6 aus, statt sie neben den Gamepad-Leisten auf dem Bildschirm zu lassen.';
L['Hide Blizzard\'s action bar 7 instead of leaving it on screen next to the gamepad bars.'] = 'Blendet Blizzards Aktionsleiste 7 aus, statt sie neben den Gamepad-Leisten auf dem Bildschirm zu lassen.';
L['Hide Blizzard\'s action bar 8 instead of leaving it on screen next to the gamepad bars.'] = 'Blendet Blizzards Aktionsleiste 8 aus, statt sie neben den Gamepad-Leisten auf dem Bildschirm zu lassen.';
L['Hide Cursor on Jump'] = 'Cursor beim Springen ausblenden';
L['Hide Cursor On Movement'] = 'Cursor bei Bewegung ausblenden';
L['Hide Cursor on Stick Input'] = 'Cursor bei Stick-Eingabe ausblenden';
L['Hide Flyout Buttons'] = 'Flyout-Tasten ausblenden';
L['Hide Macro Text'] = 'Makrotext ausblenden';
L['Hide the class bar.'] = 'Klassenleiste ausblenden.';
L['Hide the macro text on buttons.'] = 'Makrotext auf den Tasten ausblenden.';
L['High'] = 'Hoch';
L['Higher is slower.'] = 'Höher ist langsamer.';
L['Higher values appear on top of lower values. Valid range 0-10000.'] = 'Höhere Werte erscheinen über niedrigeren. Gültiger Bereich 0–10000.';
L['Highlight Color'] = 'Hervorhebungs-Farbe';
L['Hold a ring binding without moving the stick to open the ring editor.'] = 'Halte eine Ringbelegung, ohne den Stick zu bewegen, um den Ring-Editor zu öffnen.';
L['Hold to Edit'] = 'Halten zum Bearbeiten';
L['Honor'] = 'Ehre';
L['Horizontal Offset'] = 'Horizontaler Offset';
L['Horizontal offset from anchor point.'] = 'Horizontaler Offset vom Ankerpunkt.';
L['Horizontal offset of the counter text on buttons.'] = 'Horizontaler Offset des Zählertextes auf den Tasten.';
L['Horizontal offset of the hotkey icon on group buttons.'] = 'Horizontaler Offset des Hotkey-Symbols auf Gruppentasten.';
L['Horizontal offset of the hotkey prompt position, in pixels.'] = 'Horizontaler Offset der Hotkey-Prompt-Position in Pixeln.';
L['Horizontal offset of the hotkey text on buttons.'] = 'Horizontaler Offset des Hotkey-Textes auf den Tasten.';
L['Horizontal offset of the macro text on buttons.'] = 'Horizontaler Offset des Makrotextes auf den Tasten.';
L['Horizontal Padding'] = 'Horizontale Polsterung';
L['Hotkey Anchor'] = 'Hotkey-Anker';
L['Hotkey Offset X'] = 'Hotkey-Offset X';
L['Hotkey Offset Y'] = 'Hotkey-Offset Y';
L['Hotkey prompts appear on applicable name plates.'] = 'Hotkey-Prompts erscheinen auf zutreffenden Namensplaketten.';
L['Hotkey prompts linger on unit frames after targeting.'] = 'Hotkey-Prompts bleiben nach dem Anvisieren auf den Einheitenfenstern.';
L['Hotkey Relative Anchor'] = 'Hotkey relativer Anker';
L['Hotkey Size'] = 'Hotkey-Größe';
L['Hotkeys activate their target immediately.'] = 'Hotkeys aktivieren ihr Ziel sofort.';
L['Hotkeys always target the same unit.'] = 'Hotkeys zielen immer auf dieselbe Einheit.';
L['Hotkeys control your focus target instead of your current target.'] = 'Hotkeys steuern dein Fokus-Ziel statt deines aktuellen Ziels.';
L['Hotkeys use '] = 'Hotkeys verwenden ';
L['Hover'] = 'Mauszeiger';
L['Hover - Default'] = 'Mauszeiger - Standard';
L['How flat the ground is drawn under the aim indicator. Lower values match a camera closer to the ground.'] = 'Wie flach der Boden unter der Zielanzeige gezeichnet wird. Niedrigere Werte passen zu einer Kamera näher am Boden.';
L['How long the cursor should take to transition from one node to another.'] = 'Wie lange der Cursor zum Übergang von einem Knoten zum nächsten brauchen soll.';
L['How to clear focus after intercepting stick input.'] = 'Wie der Fokus nach Stick-Eingabe gelöscht wird.';
L['Import'] = 'Importieren';
L['Import serialized preset(s) from an external source.'] = 'Serialisierte Voreinstellung(en) aus externer Quelle importieren.';
L['Import serialized preset(s):'] = 'Serialisierte Voreinstellung(en) importieren:';
L['Import serialized settings from an external source.'] = 'Serialisierte Einstellungen aus externer Quelle importieren.';
L['In Combat'] = 'Im Kampf';
L['Inactive Opacity'] = 'Inaktive Deckkraft';
L['Include the current action page logic in the preset data.'] = 'Aktuelle Aktionsseiten-Logik in die Voreinstellungsdaten einschließen.';
L['Include the current options from the %s tab in the preset data.'] = 'Aktuelle Optionen aus dem %s-Reiter in die Voreinstellungsdaten einschließen.';
L['Increase'] = 'Erhöhen';
L['Increase lightness'] = 'Helligkeit erhöhen';
L['Increase opacity'] = 'Deckkraft erhöhen';
L['Insert'] = 'Einfügen';
L['Insert Suggestion'] = 'Vorschlag einfügen';
L['Intensity'] = 'Intensität';
L['Intensity of the gradient.'] = 'Intensität des Verlaufs.';
L['Interact Tooltip Binding Hint'] = 'Tastenhinweis im Interaktions-Tooltip';
L['Interact Tooltip on Name Plate'] = 'Interaktions-Tooltip an Namensplakette';
L['Interact Tooltip Without Background'] = 'Interaktions-Tooltip ohne Hintergrund';
L['Interface Cursor'] = 'Interface-Cursor';
L['Interference'] = 'Störung';
L['Invert Pitch'] = 'Neigung umkehren';
L['Invert the camera pitch axis - moving up/down.'] = 'Kehrt die Neigungsachse der Kamera um - Bewegung nach oben/unten.';
L['Invert the camera yaw axis - turning left/right.'] = 'Kehrt die Drehachse der Kamera um - Drehung nach links/rechts.';
L['Invert Yaw'] = 'Drehung umkehren';
L['Inverted'] = 'Invertiert';
L['Item, spell and unit menus for the interface cursor, plus an optional game menu replacement.'] = 'Gegenstands-, Zauber- und Einheitenmenüs für den Interface-Cursor sowie ein optionaler Ersatz für das Spielmenü.';
L['Join Discord'] = 'Discord beitreten';
L['Keep a tooltip up for as long as its unit exists, with no fade.'] = 'Lässt einen Tooltip stehen, solange seine Einheit existiert, ohne Ausblenden.';
L['Keep Tooltip Shown'] = 'Tooltip angezeigt lassen';
L['Keeps your character centered to reduce motion sickness.'] = 'Hält deinen Charakter zentriert, um Übelkeit zu reduzieren.';
L['Key %d'] = 'Taste %d';
L['Keyboard'] = 'Tastatur';
L['Keyboard button to emulate the back button.'] = 'Tastaturtaste zur Emulation der Zurück-Taste.';
L['Keyboard button to emulate the forward button.'] = 'Tastaturtaste zur Emulation der Vorwärts-Taste.';
L['Keyboard button to emulate the pad 5 button.'] = 'Tastaturtaste zur Emulation der Pad-5-Taste.';
L['Keyboard button to emulate the pad 6 button.'] = 'Tastaturtaste zur Emulation der Pad-6-Taste.';
L['Keyboard button to emulate the paddle 1 button.'] = 'Tastaturtaste zur Emulation der Paddle-1-Taste.';
L['Keyboard button to emulate the paddle 2 button.'] = 'Tastaturtaste zur Emulation der Paddle-2-Taste.';
L['Keyboard button to emulate the paddle 3 button.'] = 'Tastaturtaste zur Emulation der Paddle-3-Taste.';
L['Keyboard button to emulate the paddle 4 button.'] = 'Tastaturtaste zur Emulation der Paddle-4-Taste.';
L['Keyboard button to emulate the social button.'] = 'Tastaturtaste zur Emulation der Sozial-Taste.';
L['Keyboard button to emulate the system button.'] = 'Tastaturtaste zur Emulation der System-Taste.';
L['Keyboard Layout Editor'] = 'Tastatur-Layout-Editor';
L['Larger value for easier taps.'] = 'Größerer Wert für leichteres Tippen.';
L['Layout'] = 'Layout';
L['Lazy loading has been disabled to activate the raid cursor.'] = 'Verzögertes Laden wurde deaktiviert, um den Schlachtzugscursor zu aktivieren.';
L['Lazy loading has been disabled to activate the target ring.'] = 'Verzögertes Laden wurde deaktiviert, um den Ziel-Ring zu aktivieren.';
L['Lazy loading has been disabled to activate unit hotkeys.'] = 'Verzögertes Laden wurde deaktiviert, um Einheiten-Hotkeys zu aktivieren.';
L['LED Color Type'] = 'LED-Farbtyp';
L['LED Custom Color'] = 'Benutzerdefinierte LED-Farbe';
L['Left'] = 'Links';
L['left click'] = 'Linksklick';
L['Level'] = 'Stufe';
L['Load'] = 'Laden';
L['Loaded binding preset %s.'] = 'Belegungs-Voreinstellung %s wurde geladen.';
L['Loadout'] = 'Belegung';
L['Looks like a regular action bar, but shows the button combination rather than the action slot.'] = 'Sieht aus wie eine reguläre Aktionsleiste, zeigt aber die Tastenkombination statt des Aktionsslots an.';
L['Low'] = 'Niedrig';
L['Lua pattern to match words for dictionary lookups.'] = 'Lua-Muster zum Abgleichen von Wörtern für Wörterbuch-Suchen.';
L['M1 is Shift, M2 is Ctrl, M3 is Alt. M2M1 is both held, M1M1 is the doubled bar.'] = 'M1 ist Umschalt, M2 ist Strg, M3 ist Alt. M2M1 sind beide gehalten, M1M1 ist die doppelte Leiste.';
L['Macro condition to automatically load a binding preset by name when the condition applies.'] = 'Makro-Bedingung, um automatisch eine Belegungs-Voreinstellung anhand ihres Namens zu laden, wenn die Bedingung zutrifft.';
L['Macro condition to evaluate action bar page.'] = 'Makro-Bedingung zur Auswertung der Aktionsseite.';
L['Macro condition to override the strafe angle threshold for combat.'] = 'Makro-Bedingung zum Überschreiben der Strafe-Winkel-Schwelle für den Kampf.';
L['Macro condition to override the strafe angle threshold for travel.'] = 'Makro-Bedingung zum Überschreiben der Strafe-Winkel-Schwelle für Reisen.';
L['Macro Text'] = 'Makrotext';
L['Main Button Border Style'] = 'Haupttasten-Rahmenstil';
L['Maintain offset relative to scale.'] = 'Offset relativ zur Skalierung beibehalten.';
L['Make sure your choice does not conflict with your bindings.'] = 'Stelle sicher, dass deine Wahl nicht mit deinen Belegungen kollidiert.';
L['Make this preset the default layout for all new characters.'] = 'Diese Voreinstellung zum Standard-Layout für alle neuen Charaktere machen.';
L['Marks your hidden center cursor position at all times.'] = 'Markiert jederzeit die Position deines verborgenen mittigen Cursors.';
L['Match appropriate soft target to locked target.'] = 'Passendes Soft-Ziel zum gelockten Ziel zuordnen.';
L['Max Pitch'] = 'Max. Pitch';
L['Max time for a touch to register a tap/click, in milliseconds.'] = 'Maximale Zeit für eine Berührung, um als Tipp/Klick registriert zu werden, in Millisekunden.';
L['Max Yaw'] = 'Max. Yaw';
L['Maximum Pitch adjust for the camera "look" feature.'] = 'Maximale Pitch-Anpassung für die Kamera-„Blick“-Funktion.';
L['Maximum Yaw adjust for the camera "look" feature.'] = 'Maximale Yaw-Anpassung für die Kamera-„Blick“-Funktion.';
L['Medium'] = 'Mittel';
L['Menu'] = 'Menü';
L['Menu buttons to display on the toolbar.'] = 'Menüknöpfe für die Werkzeugleiste.';
L['Menus'] = 'Menüs';
L['Micro Menu'] = 'Mikromenü';
L['Milliseconds a tooltip stays up before it fades.'] = 'Millisekunden, die ein Tooltip stehen bleibt, bevor er ausgeblendet wird.';
L['Modifications'] = 'Modifikationen';
L['Modifier'] = 'Modifikator';
L['Modifier 1: Shift'] = 'Modifikator 1: Umschalt';
L['Modifier 2: Ctrl'] = 'Modifikator 2: Strg';
L['Modifier 3: Alt'] = 'Modifikator 3: Alt';
L['Modifier Order'] = 'Modifikator-Reihenfolge';
L['Modifier Tap Window'] = 'Modifikator-Tipp-Fenster';
L['Modifiers'] = 'Modifikatoren';
L['Modules'] = 'Module';
L['Mouseover Cast'] = 'Mouseover-Zauber';
L['Move'] = 'Verschieben';
L['Move Down'] = 'Nach unten';
L['Move Left'] = 'Nach links bewegen';
L['Move one of the sticks.'] = 'Einen der Sticks bewegen.';
L['Move Right'] = 'Nach rechts bewegen';
L['Move the frame with the sticks or the mouse. Confirm to save, cancel to restore.'] = 'Bewege den Rahmen mit den Sticks oder der Maus. Bestätigen speichert, Abbrechen stellt wieder her.';
L['Move Up'] = 'Nach oben';
L['Movement'] = 'Bewegung';
L['Movement Deadzone'] = 'Bewegungs-Deadzone';
L['Movement is analog, translated from your movement stick angle.'] = 'Bewegung ist analog, übersetzt aus dem Winkel deines Bewegungs-Sticks.';
L['Movement X Axis'] = 'Bewegungs-X-Achse';
L['Movement Y Axis'] = 'Bewegungs-Y-Achse';
L['Name Plate Tooltip Delay'] = 'Verzögerung für Namensplaketten-Tooltip';
L['Navigate the interface with the gamepad using a virtual cursor.'] = 'Navigiere die Benutzeroberfläche mit dem Gamepad über einen virtuellen Cursor.';
L['Needs to be long enough to press and release the button.'] = 'Muss lang genug sein, um die Taste zu drücken und loszulassen.';
L['Nested Rings'] = 'Verschachtelte Ringe';
L['Next Word'] = 'Nächstes Wort';
L['No axis input detected yet.'] = 'Noch keine Achsen-Eingabe erkannt.';
L['No binding preset named %s exists.'] = 'Es gibt keine Belegungs-Voreinstellung namens %s.';
L['No button input detected yet.'] = 'Noch keine Tasten-Eingabe erkannt.';
L['No buttons were detected during the test.'] = 'Während des Tests wurden keine Tasten erkannt.';
L['No sensors were detected.'] = 'Keine Sensoren erkannt.';
L['No spare bags in inventory.'] = 'Keine Ersatztaschen im Inventar.';
L['Normal background color of pie slices.'] = 'Normale Hintergrundfarbe der Tortensegmente.';
L['Normal Color'] = 'Normalfarbe';
L['Notch'] = 'Kerbe';
L['Nudge Modifier'] = 'Anstoß-Modifikator';
L['Number of buttons in the page.'] = 'Anzahl der Tasten auf der Seite.';
L['Number of buttons per row or column.'] = 'Anzahl der Tasten pro Zeile oder Spalte.';
L['Numbers + Pct'] = 'Zahlen + Prozent';
L['Offset'] = 'Offset';
L['Offset of pointer arrow, from the selected node center, in pixels.'] = 'Offset des Zeigerpfeils vom Knotenmittelpunkt, in Pixeln.';
L['Offset X'] = 'Offset X';
L['Offset Y'] = 'Offset Y';
L['Offsets the camera horizontally from your character, for a more cinematic view.'] = 'Versetzt die Kamera horizontal von deinem Charakter, für eine filmischere Sicht.';
L['Only open the unit menu when interacting with friendly players.'] = 'Öffnet das Einheitenmenü nur bei der Interaktion mit freundlichen Spielern.';
L['Only recommended for super users.'] = 'Nur für fortgeschrittene Benutzer empfohlen.';
L['Only use taps for cursor clicks, do not use tap presses.'] = 'Verwende nur Tipps für Cursor-Klicks, keine Tipp-Drücke.';
L['Opacity'] = 'Deckkraft';
L['Opacity of inactive hotkey prompts on unit frames after targeting.'] = 'Deckkraft inaktiver Hotkey-Prompts auf Einheitenfenstern nach dem Anvisieren.';
L['Open'] = 'Öffnen';
L['Open Designer'] = 'Designer öffnen';
L['Open Main Config'] = 'Hauptkonfiguration öffnen';
L['Open the configuration menu for the action bar.'] = 'Konfigurationsmenü für die Aktionsleiste öffnen.';
L['Open the main configuration window.'] = 'Hauptkonfigurationsfenster öffnen.';
L['Open the main edit mode window.'] = 'Haupt-Bearbeitungsmodus-Fenster öffnen.';
L['Open the unit menu for the target unit.'] = 'Einheitenmenü für das Ziel-Einheit öffnen.';
L['Open unit menu when interacting with other players.'] = 'Einheitenmenü beim Interagieren mit anderen Spielern öffnen.';
L['Optimize Algorithm'] = 'Algorithmus optimieren';
L['or'] = 'oder';
L['Orientation'] = 'Ausrichtung';
L['Orientation of the page.'] = 'Ausrichtung der Seite.';
L['Orthodox'] = 'Orthodox';
L['Out of Combat'] = 'Außerhalb des Kampfes';
L['Out of Mana Color'] = 'Mana-Mangel-Farbe';
L['Out of Range Color'] = 'Außer-Reichweite-Farbe';
L['Outcome'] = 'Ergebnis';
L['Over Shoulder'] = 'Über der Schulter';
L['Override'] = 'Überschreibung';
L['Override Class File'] = 'Klassendatei überschreiben';
L['Override class theme for interface styling.'] = 'Klassen-Theme für Interface-Styling überschreiben.';
L['Padding between buttons horizontally.'] = 'Abstand zwischen Tasten horizontal.';
L['Padding between buttons vertically.'] = 'Abstand zwischen Tasten vertikal.';
L['Page'] = 'Seite';
L['Page Condition'] = 'Seiten-Bedingung';
L['Page Hotkeys'] = 'Seiten-Hotkeys';
L['Page Response'] = 'Seiten-Antwort';
L['Page |cFF00FFFF%s|r'] = 'Seite |cFF00FFFF%s|r';
L['Patreon'] = 'Patreon';
L['PayPal'] = 'PayPal';
L['Percent'] = 'Prozent';
L['Performs an action and closes the menu.'] = 'Führt eine Aktion aus und schließt das Menü.';
L['Performs an action without closing the menu.'] = 'Führt eine Aktion aus, ohne das Menü zu schließen.';
L['Pet Ring'] = 'Begleiterring';
L['Pet Ring Position'] = 'Begleiter-Ring-Position';
L['Pet Ring Stick'] = 'Begleiter-Ring-Stick';
L['Pick a replacement bag from your inventory.'] = 'Wähle eine Ersatztasche aus deinem Inventar.';
L['Pick up'] = 'Aufnehmen';
L['Pickup'] = 'Aufnahme';
L['Pitch Axis'] = 'Pitch-Achse';
L['Pitch-only deadzone for camera, applied before the 2D deadzone.'] = 'Pitch-Only-Deadzone für die Kamera, vor der 2D-Deadzone angewendet.';
L['Pitches the camera upwards as you zoom out.'] = 'Neigt die Kamera nach oben, wenn du herauszoomst.';
L['Place in slot'] = 'In Platz einfügen';
L['Place on action bar'] = 'Auf Aktionsleiste platzieren';
L['Play a sound when the pointer arrow reaches its destination.'] = 'Sound abspielen, wenn der Zeigerpfeil sein Ziel erreicht.';
L['Please provide a unique name for a new %s in %s:'] = 'Bitte gib einen eindeutigen Namen für ein neues %s in %s an:';
L['Plural Button'] = 'Plural-Taste';
L['Pointer arrow rotates in the direction of travel, and portraits scale up and down on movement.'] = 'Zeigerpfeil rotiert in Bewegungsrichtung, und Porträts skalieren bei Bewegung hoch und runter.';
L['Pointer arrow rotates in the direction of travel.'] = 'Zeigerpfeil rotiert in Bewegungsrichtung.';
L['Pointer Offset'] = 'Zeiger-Offset';
L['Pointer Size'] = 'Zeiger-Größe';
L['Position'] = 'Position';
L['Position of the artwork.'] = 'Position des Artworks.';
L['Position of the button cluster.'] = 'Position des Tasten-Clusters.';
L['Position of the button.'] = 'Position der Taste.';
L['Position of the class bar.'] = 'Position der Klassenleiste.';
L['Position of the cluster bar.'] = 'Position der Cluster-Leiste.';
L['Position of the divider.'] = 'Position des Trenners.';
L['Position of the element.'] = 'Position des Elements.';
L['Position of the glyph.'] = 'Position der Glyphe.';
L['Position of the group.'] = 'Position der Gruppe.';
L['Position of the page.'] = 'Position der Seite.';
L['Position of the pet ring.'] = 'Position des Begleiterrings.';
L['Position of the texture.'] = 'Position der Textur.';
L['Position of the toolbar.'] = 'Position der Werkzeugleiste.';
L['Position of the watch bar.'] = 'Position der Beobachtungsleiste.';
L['Power Level'] = 'Akkustand';
L['Preferred size of radial menus, in pixels.'] = 'Bevorzugte Größe radialer Menüs, in Pixeln.';
L['Preset Load Condition'] = 'Voreinstellungs-Ladebedingung';
L['Presets'] = 'Voreinstellungen';
L['Press a ring binding to place a cursor item into the bound ring.'] = 'Drücke eine Ring-Tastenbelegung, um einen Cursor-Gegenstand in den gebundenen Ring zu legen.';
L['Press and Hold'] = 'Drücken und Halten';
L['Press your gamepad buttons to test them.'] = 'Drücke deine Gamepad-Tasten, um sie zu testen.';
L['Pressing Ctrl then Shift is a different layer from Shift then Ctrl.'] = 'Strg und dann Umschalt zu drücken ist eine andere Ebene als Umschalt und dann Strg.';
L['Prevent the cursor from wrapping when navigating.'] = 'Verhindert, dass der Cursor beim Navigieren umläuft.';
L['Previous Word'] = 'Vorheriges Wort';
L['Primary accept button, to use or confirm a quick menu action.'] = 'Primäre Bestätigen-Taste, um eine Schnellmenü-Aktion zu verwenden oder zu bestätigen.';
L['Primary Button'] = 'Primäre Taste';
L['Primary Stick'] = 'Primärer Stick';
L['Purple'] = 'Lila';
L['Quick Menu'] = 'Schnellmenü';
L['Radial Menus'] = 'Radiale Menüs';
L['Radial on-screen keyboard for typing with the gamepad.'] = 'Radiale Bildschirmtastatur zum Tippen mit dem Gamepad.';
L['Raid Cursor'] = 'Schlachtzugscursor';
L['Re-apply config for the active device.'] = 'Konfiguration für das aktive Gerät erneut anwenden.';
L['Reactivation Delay'] = 'Reaktivierungs-Verzögerung';
L['Realm'] = 'Realm';
L['Recharge'] = 'Aufladung';
L['Recommended as first choice modifier.'] = 'Als erste Wahl als Modifikator empfohlen.';
L['Recommended as second choice modifier.'] = 'Als zweite Wahl als Modifikator empfohlen.';
L['Red'] = 'Rot';
L['Reduces unexpected camera movement to reduce motion sickness.'] = 'Reduziert unerwartete Kamerabewegungen, um Übelkeit zu vermindern.';
L['Regenerate Dictionary'] = 'Wörterbuch neu erzeugen';
L['Regular'] = 'Regulär';
L['Relative Anchor'] = 'Relativer Anker';
L['Relative anchor point of the counter text on buttons.'] = 'Relativer Ankerpunkt des Zählertextes auf den Tasten.';
L['Relative anchor point of the hotkey icon on group buttons.'] = 'Relativer Ankerpunkt des Hotkey-Symbols auf Gruppentasten.';
L['Relative anchor point of the hotkey text on buttons.'] = 'Relativer Ankerpunkt des Hotkey-Textes auf den Tasten.';
L['Relative anchor point of the macro text on buttons.'] = 'Relativer Ankerpunkt des Makrotextes auf den Tasten.';
L['Relative Rescale'] = 'Relative Reskalierung';
L['Releasing Target Friendly (Hold) without picking a target selects the nearest friend.'] = 'Loslassen von Freundliches Ziel (Halten) ohne Auswahl wählt den nächsten Freund.';
L['Releasing Target Hostile (Hold) without picking a target selects the nearest enemy.'] = 'Loslassen von Feindliches Ziel (Halten) ohne Auswahl wählt den nächsten Feind.';
L['Releasing the button with the stick below this keeps the camera moving.'] = 'Wird die Taste losgelassen, während der Stick darunter liegt, bewegt sich die Kamera weiter.';
L['Reload'] = 'Neu laden';
L['Remaining'] = 'Verbleibend';
L['Remove all saved settings and bindings, disable addon, and reload interface.'] = 'Alle gespeicherten Einstellungen und Belegungen entfernen, Addon deaktivieren und Interface neu laden.';
L['Remove all saved settings and reload interface.'] = 'Alle gespeicherten Einstellungen entfernen und Interface neu laden.';
L['Remove Button'] = 'Entfernen-Taste';
L['Remove from %s'] = 'Aus %s entfernen';
L['Remove the background of the interact tooltip while it sits on a name plate.'] = 'Entfernt den Hintergrund des Interaktions-Tooltips, solange er an einer Namensplakette sitzt.';
L['Remove this set. This action cannot be undone.'] = 'Dieses Set entfernen. Diese Aktion kann nicht rückgängig gemacht werden.';
L['Rename'] = 'Umbenennen';
L['Rename %s in %s:'] = '%s in %s umbenennen:';
L['Rename this element.'] = 'Dieses Element umbenennen.';
L['Repeated Movement Delay'] = 'Wiederholte Bewegungs-Verzögerung';
L['Repeated Movement First Delay'] = 'Wiederholte Bewegungs-Erstverzögerung';
L['Replaces the default action bars with a layout designed for gamepad play.'] = 'Ersetzt die Standard-Aktionsleisten durch ein für das Gamepad entworfenes Layout.';
L['Replaces the default loot frame with a custom version optimized for controller navigation.'] = 'Ersetzt das Standard-Beute-Fenster durch eine für Controller-Navigation optimierte Version.';
L['Replaces the game menu with a controller-friendly menu and a quick access ring.'] = 'Ersetzt das Spielmenü durch ein controllerfreundliches Menü und einen Schnellzugriffsring.';
L['Request early landing from the taxi you are currently riding.'] = 'Frühe Landung vom Taxi anfordern, das du gerade reitest.';
L['Requires '] = 'Benötigt ';
L['Requires /reload to fully unhook when disabled.'] = 'Benötigt /reload, um beim Deaktivieren vollständig entkoppelt zu werden.';
L['Requires a touchpad with LED support.'] = 'Benötigt ein Touchpad mit LED-Unterstützung.';
L['Requires reload.'] = 'Benötigt Neuladen.';
L['Requires Settings > Hide Cursor on Stick Input set to None.'] = 'Benötigt Einstellungen > „Cursor bei Stick-Eingabe ausblenden“ auf Keine gesetzt.';
L['Requires the mouseover cast option in the game combat settings.'] = 'Erfordert die Mouseover-Zauber-Option in den Kampfeinstellungen des Spiels.';
L['Requires Toggle Interface Cursor binding to use the cursor.'] = 'Benötigt die Belegung „Interface-Cursor umschalten“, um den Cursor zu nutzen.';
L['Reset all mapping configurations and reload. (will not affect bindings)'] = 'Alle Mapping-Konfigurationen zurücksetzen und neu laden. (Belegungen nicht betroffen)';
L['Response to condition for custom processing.'] = 'Antwort auf Bedingung für benutzerdefinierte Verarbeitung.';
L['Reticle'] = 'Visier';
L['Reticle Position'] = 'Visierposition';
L['Return Button'] = 'Zurück-Taste';
L['Returns to the previous menu.'] = 'Kehrt zum vorherigen Menü zurück.';
L['Reverse Mouse Handling'] = 'Maus-Steuerung umkehren';
L['Reverse Order'] = 'Reihenfolge umkehren';
L['Reverse the order of the buttons.'] = 'Reihenfolge der Tasten umkehren.';
L['right click'] = 'Rechtsklick';
L['Ring Manager'] = 'Ring-Manager';
L['Ring Scale'] = 'Ring-Skalierung';
L['Ring Size'] = 'Ringgröße';
L['Rings'] = 'Ringe';
L['Rings (Account)'] = 'Ringe (Account)';
L['Rings (Character)'] = 'Ringe (Charakter)';
L['Rotation'] = 'Rotation';
L['Rotation of the divider.'] = 'Rotation des Trenners.';
L['Run / Walk Threshold'] = 'Rennen-/Gehen-Schwelle';
L['Run Tests'] = 'Tests ausführen';
L['Save as default'] = 'Als Standard speichern';
L['Save preset from %s:'] = 'Voreinstellung von %s speichern:';
L['Save your current loadout to the preset list.'] = 'Aktuelle Belegung in die Voreinstellungs-Liste speichern.';
L['Scale'] = 'Skalierung';
L['Scale of all radial menus, relative to UI scale.'] = 'Skalierung aller radialen Menüs, relativ zur UI-Skalierung.';
L['Scale of most ConsolePort frames, relative to UI scale.'] = 'Skalierung der meisten ConsolePort-Fenster, relativ zur UI-Skalierung.';
L['Scale of the cursor.'] = 'Skalierung des Cursors.';
L['Scale of the game menu and radial companion.'] = 'Skalierung des Spielmenüs und der radialen Begleitung.';
L['Scale of the keyboard.'] = 'Skalierung der Tastatur.';
L['Scale of the pet ring.'] = 'Skalierung des Begleiterrings.';
L['Scale of the toolbar menu when opened by the notch.'] = 'Skalierung des Werkzeugleisten-Menüs, wenn es über die Kerbe geöffnet wird.';
L['Screen position of the ring.'] = 'Bildschirmposition des Rings.';
L['Secondary accept button, to use or confirm a quick menu action.'] = 'Sekundäre Bestätigen-Taste, um eine Schnellmenü-Aktion zu verwenden oder zu bestätigen.';
L['Seconds a unit must stay picked before its tooltip shows on the name plate.'] = 'Sekunden, die eine Einheit ausgewählt bleiben muss, bevor ihr Tooltip an der Namensplakette erscheint.';
L['Select a device from the list to continue.'] = 'Wähle ein Gerät aus der Liste, um fortzufahren.';
L['Select a slot to bind %s and place this action.'] = 'Wähle einen Platz, um %s zu belegen und diese Aktion zu platzieren.';
L['Select a slot to place this action.'] = 'Wähle einen Platz, um diese Aktion zu platzieren.';
L['Select the device you want to configure.'] = 'Wähle das Gerät, das du konfigurieren möchtest.';
L['Select the device you want to use.'] = 'Wähle das Gerät, das du verwenden möchtest.';
L['Selecting an item on a ring will stick until another item is chosen.'] = 'Die Auswahl eines Eintrags auf einem Ring bleibt haften, bis ein anderer Eintrag gewählt wird.';
L['Sell'] = 'Verkaufen';
L['Sensors'] = 'Sensoren';
L['Set %d |cFF757575(%s)|r'] = 'Set %d |cFF757575(%s)|r';
L['Set binding'] = 'Belegung setzen';
L['Sets if range should be a hard cutoff, even for something you can interact with.'] = 'Legt fest, ob die Reichweite eine harte Grenze sein soll, selbst für etwas, mit dem du interagieren kannst.';
L['Share Across Characters'] = 'Über Charaktere teilen';
L['Share them'] = 'Teilen';
L['shared by all characters'] = 'von allen Charakteren geteilt';
L['Shift-click to Edit Binding'] = 'Umschalt-Klick zum Bearbeiten der Belegung';
L['Shift-right-click to Clear Binding'] = 'Umschalt-Rechtsklick zum Löschen der Belegung';
L['Show a color tint on the toolbar.'] = 'Farbtönung auf der Werkzeugleiste anzeigen.';
L['Show Ability Briefings'] = 'Fähigkeits-Briefings anzeigen';
L['Show Action Bar Grid on Spell Pickup'] = 'Aktionsleisten-Raster beim Aufnehmen eines Zaubers anzeigen';
L['Show active buffs in the quick menu.'] = 'Aktive Buffs im Schnellmenü anzeigen.';
L['Show active debuffs in the quick menu.'] = 'Aktive Debuffs im Schnellmenü anzeigen.';
L['Show Aim Indicator'] = 'Zielanzeige anzeigen';
L['Show Aiming Tooltip'] = 'Ziel-Tooltip anzeigen';
L['Show All Action Bars'] = 'Alle Aktionsleisten anzeigen';
L['Show all enabled combinations in the cluster at all times.'] = 'Alle aktivierten Kombinationen im Cluster jederzeit anzeigen.';
L['Show bonus bar configuration for characters without stances.'] = 'Bonusleisten-Konfiguration für Charaktere ohne Haltungen anzeigen.';
L['Show connected devices.'] = 'Verbundene Geräte anzeigen.';
L['Show Default Button'] = 'Standard-Taste anzeigen';
L['Show Enemy Nameplate'] = 'Feindliche Namensplakette anzeigen';
L['Show Enemy Target Icon'] = 'Feindliches Ziel-Symbol anzeigen';
L['Show Enemy Tooltip'] = 'Feindlichen Tooltip anzeigen';
L['Show Flyout Buttons'] = 'Flyout-Tasten anzeigen';
L['Show Flyouts'] = 'Flyouts anzeigen';
L['Show Friendly Nameplate'] = 'Freundliche Namensplakette anzeigen';
L['Show Friendly Target Icon'] = 'Freundliches Ziel-Symbol anzeigen';
L['Show Friendly Tooltip'] = 'Freundlichen Tooltip anzeigen';
L['Show Gauge'] = 'Anzeige anzeigen';
L['Show Grid'] = 'Raster anzeigen';
L['Show group loot rolls in the quick menu, allowing you to roll on items using gamepad buttons while in combat.'] = 'Gruppenbeute-Würfe im Schnellmenü anzeigen, damit du im Kampf mit Gamepad-Tasten würfeln kannst.';
L['Show Hard Target Tooltip'] = 'Tooltip des festen Ziels anzeigen';
L['Show help for command(s).'] = 'Hilfe für Befehl(e) anzeigen.';
L['Show Hotkeys'] = 'Hotkeys anzeigen';
L['Show icon above the current enemy soft target.'] = 'Symbol über dem aktuellen feindlichen Soft-Ziel anzeigen.';
L['Show icon above the current friendly soft target.'] = 'Symbol über dem aktuellen freundlichen Soft-Ziel anzeigen.';
L['Show icon above the current interactable object.'] = 'Symbol über dem aktuellen interagierbaren Objekt anzeigen.';
L['Show icon above the current interactable target.'] = 'Symbol über dem aktuellen interagierbaren Ziel anzeigen.';
L['Show Interact Tooltip'] = 'Interaktions-Tooltip anzeigen';
L['Show item type in the quick menu.'] = 'Gegenstandstyp im Schnellmenü anzeigen.';
L['Show Main Icons'] = 'Haupt-Symbole anzeigen';
L['Show Modifier Icons'] = 'Modifikator-Symbole anzeigen';
L['Show numerical cooldown text on buttons.'] = 'Numerischen Abklingzeit-Text auf den Tasten anzeigen.';
L['Show Object Icon'] = 'Objekt-Symbol anzeigen';
L['Show on Name Plates'] = 'Auf Namensplaketten anzeigen';
L['Show pet action bar in the quick menu.'] = 'Begleiter-Aktionsleiste im Schnellmenü anzeigen.';
L['Show ping commands in the quick menu.'] = 'Ping-Befehle im Schnellmenü anzeigen.';
L['Show Portrait'] = 'Porträt anzeigen';
L['Show portrait for the current unit, with health percentage and applicable spell casts.'] = 'Porträt für die aktuelle Einheit anzeigen, mit Lebenspunkten in Prozent und zutreffenden Zauberwirkungen.';
L['Show Reticle'] = 'Visier anzeigen';
L['Show Reticle Tooltip'] = 'Fadenkreuz-Tooltip anzeigen';
L['Show Status Text'] = 'Statustext anzeigen';
L['Show Swing Timer'] = 'Schwungtimer anzeigen';
L['Show Target Icon'] = 'Ziel-Symbol anzeigen';
L['Show the default mouse action button.'] = 'Standard-Maus-Aktionstaste anzeigen.';
L['Show the empty buttons in the page.'] = 'Leere Tasten auf der Seite anzeigen.';
L['Show the flyout of small buttons for the button cluster.'] = 'Flyout der kleinen Tasten für den Tasten-Cluster anzeigen.';
L['Show the hotkeys on the buttons.'] = 'Hotkeys auf den Tasten anzeigen.';
L['Show the icons for main buttons.'] = 'Symbole für Haupttasten anzeigen.';
L['Show the icons for modifier buttons.'] = 'Symbole für Modifikator-Tasten anzeigen.';
L['Show the notch at all times instead of on mouse over.'] = 'Kerbe immer anzeigen statt nur beim Darüberfahren.';
L['Show the pet power and health status.'] = 'Begleiter-Macht- und Lebensstatus anzeigen.';
L['Show the pet ring when in a vehicle.'] = 'Begleiterring anzeigen, wenn du in einem Fahrzeug bist.';
L['Show the tooltip of each unit picked while holding a hold-to-target binding.'] = 'Zeigt den Tooltip jeder Einheit, die beim Halten einer Halten-zum-Zielen-Belegung erfasst wird.';
L['Show the tooltip of the interactable you are facing.'] = 'Zeigt den Tooltip des Interaktionsobjekts, dem du zugewandt bist.';
L['Show the tooltip of the unit under the reticle while the cursor is hidden or centered.'] = 'Zeigt den Tooltip der Einheit unter dem Fadenkreuz, solange der Cursor verborgen oder zentriert ist.';
L['Show the tooltip of your current target whenever no aiming, interact or reticle tooltip is showing.'] = 'Zeigt den Tooltip deines aktuellen Ziels, solange kein Ziel-, Interaktions- oder Fadenkreuz-Tooltip angezeigt wird.';
L['Show the tooltip of your enemy soft target.'] = 'Zeigt den Tooltip deines feindlichen Soft-Ziels.';
L['Show the tooltip of your friendly soft target.'] = 'Zeigt den Tooltip deines freundlichen Soft-Ziels.';
L['Show the watch bars at the bottom of the toolbar.'] = 'Beobachtungsleisten am unteren Rand der Werkzeugleiste anzeigen.';
L['Show tooltips on buttons when moused over.'] = 'Tooltips auf den Tasten anzeigen, wenn darüber gefahren wird.';
L['Show Type Icon'] = 'Typ-Symbol anzeigen';
L['Show whichever layer is currently active, instead of a fixed combination.'] = 'Zeigt die gerade aktive Ebene statt einer festen Kombination.';
L['Showing it again requires a reload.'] = 'Um sie wieder anzuzeigen, ist ein Neuladen nötig.';
L['Shows the buttons that make up a modifier combination.'] = 'Zeigt die Tasten, aus denen eine Modifikator-Kombination besteht.';
L['Sit'] = 'Hinsetzen';
L['Size'] = 'Größe';
L['Size of each button icon.'] = 'Größe jedes Tastensymbols.';
L['Size of pointer arrow, in pixels.'] = 'Größe des Zeigerpfeils, in Pixeln.';
L['Size of the button cluster.'] = 'Größe des Tasten-Clusters.';
L['Size of the hotkey icon on group buttons.'] = 'Größe des Hotkey-Symbols auf Gruppentasten.';
L['Size of the reticle dot, in scaled pixel units.'] = 'Größe des Visierpunkts in skalierten Pixeln.';
L['Size of the texture.'] = 'Größe der Textur.';
L['Size of unit hotkeys, in pixels.'] = 'Größe der Einheiten-Hotkeys, in Pixeln.';
L['Slots'] = 'Plätze';
L['Space'] = 'Leertaste';
L['Space between icons.'] = 'Abstand zwischen Symbolen.';
L['Spacing'] = 'Abstand';
L['Speed of cursor when it starts moving.'] = 'Geschwindigkeit des Cursors, wenn er beginnt sich zu bewegen.';
L['Split stack'] = 'Stapel teilen';
L['Start moving the configuration window.'] = 'Beginne, das Konfigurationsfenster zu bewegen.';
L['Starting point of the page.'] = 'Anfangspunkt der Seite.';
L['Status Bar'] = 'Status-Leiste';
L['Stick to use for main radial actions.'] = 'Stick für radiale Hauptaktionen.';
L['Stick to use for the pet ring. Default follows the radial menu primary stick.'] = 'Stick für den Begleiter-Ring. Standard folgt dem primären Stick der Ringmenüs.';
L['Stick to use for this ring. Default follows the radial menu primary stick.'] = 'Stick für diesen Ring. Standard folgt dem primären Stick der Ringmenüs.';
L['Sticky Color'] = 'Sticky-Farbe';
L['Sticky Selection'] = 'Sticky-Auswahl';
L['Stop sharing them'] = 'Nicht mehr teilen';
L['Strafe Angle (Combat)'] = 'Strafe-Winkel (Kampf)';
L['Strafe Angle (Jump)'] = 'Strafe-Winkel (Sprung)';
L['Strafe Angle (Travel)'] = 'Strafe-Winkel (Reisen)';
L['Strafe Angle Macro Condition (Combat)'] = 'Strafe-Winkel-Makro-Bedingung (Kampf)';
L['Strafe Angle Macro Condition (Travel)'] = 'Strafe-Winkel-Makro-Bedingung (Reisen)';
L['Strata'] = 'Strata';
L['Strict Modifier Bindings'] = 'Strenge Modifikator-Belegungen';
L['Stride'] = 'Schrittweite';
L['Style'] = 'Stil';
L['Style of the border around main buttons.'] = 'Stil des Rahmens um die Haupttasten.';
L['Support on Patreon'] = 'Auf Patreon unterstützen';
L['Swap Bag'] = 'Tasche tauschen';
L['Swap to a specified action bar layout.'] = 'Zu einem bestimmten Aktionsleisten-Layout wechseln.';
L['Swipe Color'] = 'Wisch-Farbe';
L['Switch Button'] = 'Wechseln-Taste';
L['Switch the action bar layout to %s? Your current layout will be replaced.'] = 'Aktionsleisten-Layout zu %s wechseln? Dein aktuelles Layout wird ersetzt.';
L['Switches between the main menu and the radial companion.'] = 'Wechselt zwischen dem Hauptmenü und der radialen Begleitung.';
L['Synchronize Bindings'] = 'Belegungen synchronisieren';
L['Synchronize Config'] = 'Konfiguration synchronisieren';
L['Tab Target Friendly on Release'] = 'Tab-Ziel Freund beim Loslassen';
L['Tab Target Hostile on Release'] = 'Tab-Ziel Feind beim Loslassen';
L['Take ownership of, and move the bag slots to the toolbar.'] = 'Taschenplätze übernehmen und auf die Werkzeugleiste verschieben.';
L['Take ownership of, and move the micro menu buttons to the toolbar.'] = 'Mikromenü-Tasten übernehmen und in die Werkzeugleiste verschieben.';
L['Tank'] = 'Tank';
L['Tap to Latch'] = 'Tippen zum Einrasten';
L['Tap to Latch and Doubled Bar'] = 'Tippen zum Einrasten und doppelte Leiste';
L['Tapping a modifier latches it until tapped again. Holding always overrides.'] = 'Ein Tippen auf einen Modifikator rastet ihn ein, bis erneut getippt wird. Halten hat immer Vorrang.';
L['Taps for cursor clicks are right clicks instead of left.'] = 'Tipps für Cursor-Klicks sind Rechtsklicks statt Linksklicks.';
L['Target'] = 'Ziel';
L['Target Any Tab Targeting'] = 'Tab-Ziel bei beliebigem Ziel';
L['Target enemies automatically by looking at them.'] = 'Gegner automatisch anvisieren, indem du sie anschaust.';
L['Target friends automatically by looking at them.'] = 'Freunde automatisch anvisieren, indem du sie anschaust.';
L['Target Match Lock'] = 'Ziel-Match-Sperre';
L['Target Range'] = 'Ziel-Reichweite';
L['Target Range Hard Cutoff'] = 'Ziel-Reichweite harte Grenze';
L['Target Ring'] = 'Ziel-Ring';
L['Targeting Button Deadzone'] = 'Zieltaste: Totzone';
L['Targeting Button Pullback'] = 'Zieltaste: Rückzug';
L['Targeting Mode'] = 'Ziel-Modus';
L['Targeting tools: raid cursor, unit hotkeys and the target ring.'] = 'Zielwerkzeuge: Schlachtzugscursor, Einheiten-Hotkeys und der Zielring.';
L['Test Device'] = 'Gerät testen';
L['Texture'] = 'Textur';
L['The analog input for forward/back movement.'] = 'Die analoge Eingabe für Vorwärts-/Rückwärtsbewegung.';
L['The analog input for left/right Camera Yaw "look" feature.'] = 'Die analoge Eingabe für die Links-/Rechts-Yaw-„Blick“-Funktion.';
L['The analog input for left/right Camera Yaw.'] = 'Die analoge Eingabe für Links-/Rechts-Yaw.';
L['The analog input for left/right movement.'] = 'Die analoge Eingabe für Links-/Rechtsbewegung.';
L['The analog input for up/down Camera Pitch "look" feature.'] = 'Die analoge Eingabe für die Auf-/Ab-Pitch-„Blick“-Funktion.';
L['The analog input for up/down Camera Pitch.'] = 'Die analoge Eingabe für Auf-/Ab-Pitch.';
L['The configuration is accessible by the chat command %s or from the game menu.'] = 'Die Konfiguration ist über den Chat-Befehl %s oder das Spielmenü erreichbar.';
L['The game drops the modifier from a combination that has no binding and fires the unmodified button instead. This holds those combinations empty, so a held modifier always swaps the binding set.'] = 'Das Spiel entfernt den Modifikator aus einer Kombination ohne Belegung und löst stattdessen die unmodifizierte Taste aus. Diese Option hält solche Kombinationen leer, sodass ein gehaltener Modifikator immer den Belegungssatz wechselt.';
L['The micro menu with shortcuts and bag slots, opened by a notch or by mouse over.'] = 'Das Mikromenü mit Verknüpfungen und Taschenplätzen, geöffnet über eine Kerbe oder per Mauszeiger.';
L['The modifier can be used to nudge the cursor position with the directional pad.'] = 'Der Modifikator kann verwendet werden, um die Cursor-Position mit dem Steuerkreuz anzustoßen.';
L['The modifier can be used to scroll together with the directional pad.'] = 'Der Modifikator kann verwendet werden, um zusammen mit dem Steuerkreuz zu scrollen.';
L['The notch that opens the toolbar.'] = 'Die Kerbe, die die Werkzeugleiste öffnet.';
L['The quick menu binding can be used to close the menu as well.'] = 'Die Schnellmenü-Belegung kann auch zum Schließen des Menüs verwendet werden.';
L["The Reticle style shows the game's own swing timer instead."] = 'Der Visier-Stil zeigt stattdessen den spieleigenen Schwungtimer.';
L['The time it takes to transition from idle camera control to auto-adjustment (FOAS).'] = 'Die Zeit, die vom Leerlauf der Kamerasteuerung bis zur automatischen Anpassung (FOAS) vergeht.';
L['Thickness'] = 'Dicke';
L['Thickness in scaled pixel units.'] = 'Dicke in skalierten Pixeleinheiten.';
L['Thickness of the divider.'] = 'Dicke des Trenners.';
L['This button is necessary to use or sell an item directly from your bags.'] = 'Diese Taste ist notwendig, um einen Gegenstand direkt aus deinen Taschen zu verwenden oder zu verkaufen.';
L['This character'] = 'Dieser Charakter';
L['This feature is only available in Classic.'] = 'Diese Funktion ist nur in Classic verfügbar.';
L['This only affects gamepad bindings.'] = 'Dies betrifft nur Gamepad-Belegungen.';
L['This will not affect your bindings, interface settings or system-wide settings.'] = 'Dies betrifft nicht deine Belegungen, Interface-Einstellungen oder systemweiten Einstellungen.';
L['This will not work with Xbox controllers connected via bluetooth. The Xbox Adapter is required.'] = 'Dies funktioniert nicht mit Xbox-Controllern, die via Bluetooth verbunden sind. Der Xbox-Adapter ist erforderlich.';
L['Time in milliseconds for the opacity to change from one state to another.'] = 'Zeit in Millisekunden für die Deckkraft-Änderung von einem Zustand in den anderen.';
L['Time in seconds to automatically hide centered cursor.'] = 'Zeit in Sekunden, um den zentrierten Cursor automatisch zu verbergen.';
L['Time in seconds to enable free cursor.'] = 'Zeit in Sekunden, um den freien Cursor zu aktivieren.';
L['Time to clear focus after intercepting stick input, in seconds.'] = 'Zeit zum Löschen des Fokus nach Stick-Eingabe, in Sekunden.';
L['Timeframe to catch a binding in the configuration, in seconds.'] = 'Zeitfenster zum Erfassen einer Belegung in der Konfiguration, in Sekunden.';
L['Timeframe to toggle the mouse cursor when double-tapping a selected modifier.'] = 'Zeitfenster zum Umschalten des Mauscursors beim Doppeltippen eines ausgewählten Modifikators.';
L['Timeout clears focus after a set time, deadzone clears focus when stick input is neutral.'] = 'Timeout löscht den Fokus nach einer festgelegten Zeit, Deadzone löscht den Fokus, wenn die Stick-Eingabe neutral ist.';
L['Tint Color'] = 'Tönungs-Farbe';
L['Toggle visibility of all modifier flyouts for cluster action bars.'] = 'Sichtbarkeit aller Modifikator-Flyouts für Cluster-Aktionsleisten umschalten.';
L['Toggle visibility of all modifier flyouts.'] = 'Sichtbarkeit aller Modifikator-Flyouts umschalten.';
L['Toolbar'] = 'Werkzeugleiste';
L['Tooltip'] = 'Tooltip';
L['Tooltip Duration'] = 'Tooltip-Dauer';
L['Tooltips'] = 'Tooltips';
L['Top Bar Text Format'] = 'Textformat obere Leiste';
L['Top Bar Text Visibility'] = 'Textsichtbarkeit obere Leiste';
L['Top speed of cursor movement.'] = 'Höchstgeschwindigkeit der Cursor-Bewegung.';
L['Touch Tap Buttons'] = 'Berührungs-Tipp-Tasten';
L['Touch Tap Exclusive Click'] = 'Berührungs-Tipp Exklusiver Klick';
L['Touch Tap Max Time'] = 'Max. Berührungs-Tipp-Zeit';
L['Touch Tap Right Click'] = 'Berührungs-Tipp Rechtsklick';
L['Touchpad'] = 'Touchpad';
L['Transition'] = 'Übergang';
L['Transition time for opacity changes.'] = 'Übergangszeit für Deckkraft-Änderungen.';
L['Travel Time'] = 'Reisezeit';
L['Trigger button actions on press instead of release.'] = 'Tasten-Aktionen beim Drücken statt beim Loslassen auslösen.';
L['Triggers'] = 'Trigger';
L['Turn Character With Camera'] = 'Charakter mit Kamera drehen';
L['Turn your character facing when you turn your camera angle.'] = 'Dreht die Blickrichtung deines Charakters, wenn du den Kamerawinkel änderst.';
L['Type of LED color to use for the touchpad.'] = 'Typ der LED-Farbe für das Touchpad.';
L['Types are PlayStation, Xbox, or Generic.'] = 'Typen sind PlayStation, Xbox oder Generisch.';
L['Unit Hotkeys'] = 'Einheiten-Hotkeys';
L['Unit Pool'] = 'Einheiten-Pool';
L['Unit Targeting'] = 'Einheiten anvisieren';
L['Unit Tooltips on Name Plate'] = 'Einheiten-Tooltips an Namensplakette';
L['Units to watch, as lists of unit tokens selected by macro conditions. Use [] for the unconditional fallback.'] = 'Zu beobachtende Einheiten als Token-Listen, ausgewählt über Makro-Bedingungen. [] ist der bedingungslose Fallback.';
L['Unknown device selected.'] = 'Unbekanntes Gerät ausgewählt.';
L['Unlimited Navigation'] = 'Unbegrenzte Navigation';
L['Unmapped keyboard key(s) detected:'] = 'Nicht zugeordnete Tastatur-Taste(n) erkannt:';
L['Use a custom set of buttons for the game menu, otherwise the button set will be dynamically determined.'] = 'Einen benutzerdefinierten Tastensatz für das Spielmenü verwenden, ansonsten wird der Tastensatz dynamisch bestimmt.';
L['Use a targeting binding to turn a soft target into a hard target.'] = 'Verwende eine Zielbelegung, um ein Soft-Ziel in ein Hard-Ziel zu verwandeln.';
L['Use character specific addon settings for this character.'] = 'Charakterspezifische Addon-Einstellungen für diesen Charakter verwenden.';
L['Use Custom Button Set'] = 'Benutzerdefinierten Tastensatz verwenden';
L['Use Custom Loot Frame'] = 'Benutzerdefiniertes Beute-Fenster verwenden';
L['Use Default Hotkey Icons'] = 'Standard-Hotkey-Symbole verwenden';
L['Use Focus Mode'] = 'Fokus-Modus verwenden';
L['Use Global Loot Tooltip'] = 'Globalen Beute-Tooltip verwenden';
L['Use Hardware Mouse Cursor'] = 'Hardware-Mauscursor verwenden';
L['Use Instant Mode'] = 'Instant-Modus verwenden';
L['Use On Demand'] = 'Bei Bedarf verwenden';
L['Use optimized pathfinding algorithm for cursor movement.'] = 'Optimierten Pfadfindungs-Algorithmus für die Cursor-Bewegung verwenden.';
L['Use press and hold to navigate and use rings. Press, point, release.'] = '„Drücken und Halten“ zum Navigieren und Verwenden von Ringen nutzen. Drücken, zeigen, loslassen.';
L['Use Static Mode'] = 'Statischen Modus verwenden';
L['Use the hardware cursor provided by the operating system.'] = 'Den vom Betriebssystem bereitgestellten Hardware-Cursor verwenden.';
L['Use together with [@cursor] macros to place reticle spells in a single click.'] = 'Zusammen mit [@cursor]-Makros verwenden, um Visier-Zauber mit einem Klick zu platzieren.';
L['Used for interacting with the world, at a center-fixed position.'] = 'Zur Interaktion mit der Welt verwendet, an einer mittig-fixierten Position.';
L['Used when Press and Hold is disabled, and in nested rings.'] = 'Gilt bei deaktiviertem Drücken und Halten sowie in verschachtelten Ringen.';
L['Uses global tint color when transparent.'] = 'Verwendet die globale Tönungsfarbe bei Transparenz.';
L['Uses the default hotkey icons instead of the custom icons provided by ConsolePort.'] = 'Verwendet die Standard-Hotkey-Symbole statt der von ConsolePort bereitgestellten benutzerdefinierten Symbole.';
L['Utility rings for spells, items and macros, selected with the radial stick.'] = 'Nützliche Ringe für Zauber, Gegenstände und Makros, ausgewählt mit dem radialen Stick.';
L['Valid Action Deadzone'] = 'Gültige-Aktion-Deadzone';
L['Value below two may appear interlaced or not at all.'] = 'Werte unter zwei können verzahnt oder gar nicht erscheinen.';
L['Vertical Offset'] = 'Vertikaler Offset';
L['Vertical offset from anchor point.'] = 'Vertikaler Offset vom Ankerpunkt.';
L['Vertical offset of the counter text on buttons.'] = 'Vertikaler Offset des Zählertextes auf den Tasten.';
L['Vertical offset of the hotkey icon on group buttons.'] = 'Vertikaler Offset des Hotkey-Symbols auf Gruppentasten.';
L['Vertical offset of the hotkey prompt position, in pixels.'] = 'Vertikaler Offset der Hotkey-Prompt-Position in Pixeln.';
L['Vertical offset of the hotkey text on buttons.'] = 'Vertikaler Offset des Hotkey-Textes auf den Tasten.';
L['Vertical offset of the macro text on buttons.'] = 'Vertikaler Offset des Makrotextes auf den Tasten.';
L['Vertical Padding'] = 'Vertikale Polsterung';
L['Vertical position of the reticle, centered cursor and targeting, as fraction of screen height.'] = 'Vertikale Position von Visier, zentriertem Cursor und Zielsystem, als Anteil der Bildschirmhöhe.';
L['Visibility'] = 'Sichtbarkeit';
L['Visibility Condition'] = 'Sichtbarkeits-Bedingung';
L['Watch Bar'] = 'Beobachtungsleiste';
L['Watch Bar Backdrop Color'] = 'Hintergrundfarbe der Beobachtungsleisten';
L['Watch bars include XP, reputation, honor, artifact power, azerite, and house favor where available.'] = 'Beobachtungsleisten umfassen XP, Ruf, Ehre, Artefaktmacht, Azerit und, wo verfügbar, Hausgunst.';
L['When disabled, a button press will also act as a cursor click.'] = 'Wenn deaktiviert, agiert ein Tastendruck auch als Cursor-Klick.';
L['When disabled, rings can only be edited from the ConsolePort settings.'] = 'Wenn deaktiviert, können Ringe nur in den ConsolePort-Einstellungen bearbeitet werden.';
L['When disabled, you will need to press the accept button to confirm a selection.'] = 'Wenn deaktiviert, musst du die Bestätigen-Taste drücken, um eine Auswahl zu bestätigen.';
L['When enabled, a tap will act as a button press.'] = 'Wenn aktiviert, agiert ein Tipp als Tastendruck.';
L['When set to both sticks, cursor only disables when both sticks are used together.'] = 'Wenn auf beide Sticks gesetzt, wird der Cursor nur deaktiviert, wenn beide Sticks gleichzeitig verwendet werden.';
L['Whether client keybindings should be saved to the server.'] = 'Ob Client-Tastenbelegungen auf dem Server gespeichert werden sollen.';
L['Whether the keyboard should always be shown or only when a gamepad is active.'] = 'Ob die Tastatur immer angezeigt werden soll oder nur, wenn ein Gamepad aktiv ist.';
L['Whether to save character- and account-scoped variables to the server.'] = 'Ob Charakter- und Account-Variablen auf dem Server gespeichert werden sollen.';
L['Which button set to use for unit hotkeys.'] = 'Welcher Tastensatz für Einheiten-Hotkeys verwendet wird.';
L['Which modifier to use for modified commands.'] = 'Welcher Modifikator für modifizierte Befehle verwendet wird.';
L['Which modifier to use for nudging the cursor.'] = 'Welcher Modifikator zum Anstoßen des Cursors verwendet wird.';
L['Which modifier to use to toggle the mouse cursor when double-tapped.'] = 'Welcher Modifikator zum Umschalten des Mauscursors beim Doppeltippen verwendet wird.';
L['Which modifier to use with the movement buttons to move the cursor.'] = 'Welcher Modifikator mit den Bewegungstasten verwendet wird, um den Cursor zu bewegen.';
L['While disabled, cursor timeout, and toggling between free-roaming and center-fixed cursor are also disabled.'] = 'Wenn deaktiviert, sind auch Cursor-Timeout und Umschalten zwischen freiem und mittig-fixiertem Cursor deaktiviert.';
L['While held down, can simulate dragging by clicking on the directional pad.'] = 'Solange gehalten, kann das Ziehen durch Klicken auf das Steuerkreuz simuliert werden.';
L['While the condition is true, the bar shows the slots of the bar its cable is plugged into, and your bindings use those slots. Rules are checked from the top, and the first true rule wins. With no rule true, the bar shows its own slots.'] = 'Solange die Bedingung zutrifft, zeigt die Leiste die Plätze der Leiste, in die ihr Kabel gesteckt ist, und deine Belegungen nutzen diese Plätze. Regeln werden von oben geprüft, und die erste zutreffende Regel gewinnt. Trifft keine Regel zu, zeigt die Leiste ihre eigenen Plätze.';
L['Width'] = 'Breite';
L['Width of the artwork.'] = 'Breite des Artworks.';
L['Width of the cluster bar.'] = 'Breite der Cluster-Leiste.';
L['Width of the crosshair, in scaled pixel units.'] = 'Breite des Fadenkreuzes in skalierten Pixeleinheiten.';
L['Width of the group.'] = 'Breite der Gruppe.';
L['Width of the key in column units.'] = 'Breite der Taste in Spalteneinheiten.';
L['Width of the watch bar.'] = 'Breite der Beobachtungsleiste.';
L['Wipe Dictionary'] = 'Wörterbuch leeren';
L['Wired'] = 'Verkabelt';
L['Works like a regular action bar, which displays the action slots of a specified action page.'] = 'Funktioniert wie eine reguläre Aktionsleiste, die die Aktions-Slots einer angegebenen Aktionsseite anzeigt.';
L['World'] = 'Welt';
L['World interaction helpers: quick menu, loot frame and temporary ability prompts.'] = 'Hilfen für die Interaktion mit der Welt: Schnellmenü, Beutefenster und Hinweise für temporäre Fähigkeiten.';
L['X Offset'] = 'X-Offset';
L['XP'] = 'XP';
L['XP and reputation bars with a color tint, and the class specific bars.'] = 'EP- und Rufleisten mit Farbton sowie die klassenspezifischen Leisten.';
L['XP Bar Color'] = 'XP-Leisten-Farbe';
L['Y Offset'] = 'Y-Offset';
L['Yaw Axis'] = 'Yaw-Achse';
L['Yaw-only deadzone for camera, applied before the 2D deadzone.'] = 'Yaw-Only-Deadzone für die Kamera, vor der 2D-Deadzone angewendet.';
L['Your bar'] = 'Deine Leiste';
L['your current loadout'] = 'deine aktuelle Belegung';
---------------------------------------------------------------
-- Literal block entries
---------------------------------------------------------------
L['%s is already bound to\n%s\n\nDo you want to change it to\n%s?'] = [[%s ist bereits belegt mit
%s

Möchtest du es ändern zu
%s?]];
L['+ Normal\n- Inverted'] = [[+ Normal
- Invertiert]];
L['A modifier gets its own bar, which combines with nothing. With Tap to Latch, double tap to swap to it until tapped again. Without, tap then hold to use it while held.'] = [[Ein Modifikator erhält eine eigene Leiste, die sich mit nichts kombiniert. Mit Tippen zum Einrasten: doppelt tippen, um bis zum nächsten Tippen dorthin zu wechseln. Ohne: tippen und dann halten, um sie zu nutzen, solange gehalten wird.]];
L['Basic redirect cannot route macros or ambiguous spells. Use target mode or focus mode with [@focus] macros to control behavior.'] = [[Einfache Umleitung kann keine Makros oder mehrdeutigen Zauber leiten. Verwende Ziel-Modus oder Fokus-Modus mit [@focus]-Makros, um das Verhalten zu steuern.]];
L['Buttons emulating modifiers will instead trigger bindings when pressed and released within the time span.'] = [[Tasten, die Modifikatoren emulieren, lösen stattdessen Belegungen aus, wenn sie innerhalb des Zeitfensters gedrückt und losgelassen werden.]];
L['Change how the raid cursor acquires a target. Redirect and focus modes will reroute appropriate spells without changing your target.'] = [[Ändert, wie der Schlachtzugscursor ein Ziel erfasst. Umleitungs- und Fokusmodi leiten passende Zauber um, ohne dein Ziel zu wechseln.]];
L['Choose whether this character, or all characters, use their own loadout and bar settings or the shared ones. Bindings and action bar contents stay per character.'] = [[Wähle, ob dieser Charakter oder alle Charaktere ihre eigene Belegung und Leisteneinstellungen verwenden oder die geteilten. Tastenbelegungen und Aktionsleisteninhalte bleiben pro Charakter.]];
L['Container names are resolved from the global environment. Invalid entries are ignored; if no entry resolves, UIParent is used.'] = [[Containernamen werden aus der globalen Umgebung aufgelöst. Ungültige Einträge werden ignoriert; lässt sich kein Eintrag auflösen, wird UIParent verwendet.]];
L['Controls when your character transitions from strafing to facing your movement stick direction while in combat. Expressed in degrees, from looking straight forward.'] = [[Steuert, wann dein Charakter im Kampf vom Strafing zum Drehen in Bewegungsrichtung wechselt. Ausgedrückt in Grad, von gerade vorwärts gemessen.]];
L['Controls when your character transitions from strafing to facing your movement stick direction while in the air. Expressed in degrees, from looking straight forward.'] = [[Steuert, wann dein Charakter in der Luft vom Strafing zum Drehen in Bewegungsrichtung wechselt. Ausgedrückt in Grad, von gerade vorwärts gemessen.]];
L['Controls when your character transitions from strafing to facing your movement stick direction. Expressed in degrees, from looking straight forward.'] = [[Steuert, wann dein Charakter vom Strafing zum Drehen in Bewegungsrichtung wechselt. Ausgedrückt in Grad, von gerade vorwärts gemessen.]];
L['Descending order is canonical: M2M1 is the Ctrl and Shift modifiers held together. Other orders are distinct layers only while Modifier Order is enabled, and the same modifier twice, such as M1M1, is its doubled bar.'] = [[Absteigende Reihenfolge ist kanonisch: M2M1 sind die Modifikatoren Strg und Umschalt zusammen gehalten. Andere Reihenfolgen sind nur eigene Ebenen, solange Modifikator-Reihenfolge aktiviert ist, und derselbe Modifikator zweimal, etwa M1M1, ist seine doppelte Leiste.]];
L['Drawn on the key in place of its text. Plain text, or a texture or atlas escape sequence. A lua key keeps its label under its name.'] = [[Wird anstelle des Textes auf der Taste angezeigt. Reiner Text oder eine Textur- bzw. Atlas-Escape-Sequenz. Eine Lua-Taste behält ihre Beschriftung unter ihrem Namen.]];
L['Draws a ring around the reticle that fills over each auto attack swing. Dual wield splits it by hand. Dims while the target is out of swing range.'] = [[Zeichnet einen Ring um das Visier, der sich mit jedem Autoangriff füllt. Beidhändig wird er pro Hand geteilt. Gedimmt, solange das Ziel außerhalb der Nahkampfreichweite ist.]];
L["Draws an arrow on the ground from your character at the camera stick's angle while a targeting button is held."] = [[Zeichnet einen Pfeil auf dem Boden von deinem Charakter aus im Winkel des Kamera-Sticks, solange eine Zieltaste gehalten wird.]];
L['Duration after using gamepad and mouse at the same time before switching to just one or the other, in milliseconds.'] = [[Dauer nach gleichzeitiger Nutzung von Gamepad und Maus, bevor auf nur eines der beiden umgeschaltet wird, in Millisekunden.]];
L['Enable custom mouse handling, automating cursor toggling and timeout while using left and right mouse button emulation.'] = [[Benutzerdefinierte Maus-Steuerung aktivieren, automatisiert Cursor-Umschaltung und Timeout bei Verwendung der Links-/Rechts-Maus-Emulation.]];
L['Groups button combinations in circular clusters which switch between different actions when modifiers are used.'] = [[Gruppiert Tastenkombinationen in kreisförmigen Clustern, die zwischen verschiedenen Aktionen wechseln, wenn Modifikatoren verwendet werden.]];
L['How far the camera stick must be pushed while a targeting button is held before it picks targets instead of moving the camera.'] = [[Wie weit der Kamerastick bei gehaltener Zieltaste gedrückt werden muss, bevor er Ziele auswählt statt die Kamera zu bewegen.]];
L['How far the camera stick must ease back from its furthest push before the pick is released, letting the next push select again.'] = [[Wie weit der Kamerastick von seinem weitesten Ausschlag zurückgenommen werden muss, bevor die Auswahl freigegeben wird und der nächste Ausschlag erneut auswählt.]];
L['Left mouse button emulation toggles center-fixed mode instead of free-roaming mode. Right mouse button emulation toggles free-roaming mode instead of center-fixed mode.'] = [[Linke Maustasten-Emulation schaltet zwischen mittig-fixiertem Modus statt freiem Modus um. Rechte Maustasten-Emulation schaltet zwischen freiem Modus statt mittig-fixiertem Modus um.]];
L['Loadout and bar settings are currently %s.\n\n%s for this character, or for all characters? All characters sets the account default, which every character follows unless it has its own choice. The interface will reload. Nothing is deleted.'] = [[Belegung und Leisteneinstellungen sind derzeit %s.

%s für diesen Charakter oder für alle Charaktere? Alle Charaktere setzt den Account-Standard, dem jeder Charakter folgt, sofern er keine eigene Wahl getroffen hat. Das Interface wird neu geladen. Es wird nichts gelöscht.]];
L['Macro condition to enable the click override button. The default condition clicks right mouse button when there is no enemy target.'] = [[Makro-Bedingung zur Aktivierung der Klick-Override-Taste. Die Standardbedingung klickt die rechte Maustaste, wenn es kein feindliches Ziel gibt.]];
L['Notch: click the notch or press the binding, and the menu stays open. Hover: the menu slides out while the mouse is over the toolbar and closes shortly after it leaves, at its native size.'] = [[Kerbe: Klicke auf die Kerbe oder drücke die Belegung, und das Menü bleibt offen. Mauszeiger: Das Menü fährt aus, solange die Maus über der Werkzeugleiste ist, und schließt kurz nachdem sie sie verlässt, in Originalgröße.]];
L['Opacity is expressed in percentage, where 100 is fully visible and 0 is fully transparent. Values outside of the 0-100 range will be clamped.'] = [[Deckkraft in Prozent, wobei 100 vollständig sichtbar und 0 vollständig transparent ist. Werte außerhalb von 0–100 werden begrenzt.]];
L['Pressing Target Any (Hold) first selects the nearest enemy or friend. The reticle then adjusts the pick while held.'] = [[Beim Drücken von Beliebiges Ziel (Halten) wird zuerst der nächste Feind oder Freund ausgewählt. Das Fadenkreuz passt die Auswahl an, solange die Taste gehalten wird.]];
L['Radial types with the sticks and face buttons. Grid is a classic keyboard: the d-pad or left stick moves between keys, up from the top row reaches word suggestions, and the cursor, mouse or gyro can point and click.'] = [[Radial tippt mit den Sticks und den Aktionstasten. Gitter ist eine klassische Tastatur: Steuerkreuz oder linker Stick bewegen zwischen den Tasten, nach oben aus der obersten Zeile erreicht die Wortvorschläge, und Cursor, Maus oder Gyroskop können zeigen und klicken.]];
L['Sticks: each stick moves its own pointer over the grid and snaps to the nearest key on release. Gyro: tilt points at a key.'] = [[Sticks: Jeder Stick bewegt seinen eigenen Zeiger über das Gitter und rastet beim Loslassen auf der nächsten Taste ein. Gyroskop: Neigen zeigt auf eine Taste.]];
L['Takes the format of...\n'] = [[Hat das Format von…
]];
L['Text the key types. Wrap a lua chunk as <Name: code> to pick from the list it returns. Label changes how the key looks, not what it types.'] = [[Text, den die Taste eingibt. Umschließe einen Lua-Abschnitt als <Name: code>, um aus der zurückgegebenen Liste zu wählen. Beschriftung ändert das Aussehen der Taste, nicht die Eingabe.]];
L['The bindings underlying the button combinations will be unavailable while the cursor is in use.\n\nModifier can also be configured on a per button basis.'] = [[Die Belegungen, die den Tastenkombinationen zugrunde liegen, sind während der Cursor-Verwendung nicht verfügbar.

Modifikator kann auch pro Taste konfiguriert werden.]];
L['Use a shoulder button combined with crosshair for smooth and precise interactions. The click is performed at crosshair or cursor location.'] = [[Verwende eine Schultertaste in Kombination mit dem Fadenkreuz für sanfte und präzise Interaktionen. Der Klick erfolgt an der Fadenkreuz- oder Cursor-Position.]];
L['Use global game tooltip for loot information, allowing other addons to add information to lootable items.'] = [[Globalen Spiel-Tooltip für Beute-Informationen verwenden, damit andere Addons Informationen zu plünderbaren Gegenständen hinzufügen können.]];
L['When set to zero, always face your movement stick direction.\nWhen set to max, never face your movement stick direction.'] = [[Auf null gesetzt, drehst du dich immer in deine Bewegungs-Stick-Richtung.
Auf Max gesetzt, drehst du dich nie in deine Bewegungs-Stick-Richtung.]];
L['Your %s device has separate handling for Bluetooth and wired connection.\nWhich one are you using?'] = [[Dein %s-Gerät hat separate Behandlung für Bluetooth und kabelgebundene Verbindung.
Welche verwendest du?]];
---------------------------------------------------------------
-- Additional display strings
---------------------------------------------------------------
L['   Vendor: |cFF00FFFF%s|r, Product: |cFF00FFFF%s|r, Config: %s, Battery Level: %s'] = '   Hersteller: |cFF00FFFF%s|r, Produkt: |cFF00FFFF%s|r, Konfiguration: %s, Akkustand: %s';
L['%s was added to your utility ring. Use: %s'] = '%s wurde deinem Werkzeugring hinzugefügt. Verwenden: %s';
L['%s was removed from your utility ring.'] = '%s wurde aus deinem Werkzeugring entfernt.';
L['<none>'] = '<keiner>';
L['A doubled modifier is a bar of its own and cannot be combined with others.'] = 'Ein doppelter Modifikator ist eine eigene Leiste und kann nicht mit anderen kombiniert werden.';
L['Action Buttons'] = 'Aktionstasten';
L['Action bar settings have been reset to default.'] = 'Die Aktionsleisten-Einstellungen wurden auf Standard zurückgesetzt.';
L['All presets are valid.'] = 'Alle Voreinstellungen sind gültig.';
L['An override bar is active, used when the specific scenario does not have a vehicle UI.'] = 'Eine Übersteuerungsleiste ist aktiv; wird verwendet, wenn das jeweilige Szenario kein Fahrzeug-Interface hat.';
L['Arguments'] = 'Argumente';
L['Around'] = 'Rundum';
L['Artifact'] = 'Artefakt';
L['Bar'] = 'Leiste';
L['Beveled'] = 'Abgeschrägt';
L['Bindings are removed from the element.'] = 'Belegungen werden vom Element entfernt.';
L['Bindings are set to the element when it is hidden.'] = 'Belegungen werden dem Element zugewiesen, wenn es ausgeblendet ist.';
L['Bindings are set to the element when it is shown.'] = 'Belegungen werden dem Element zugewiesen, wenn es angezeigt wird.';
L['Bindings are set to the element.'] = 'Belegungen werden dem Element zugewiesen.';
L['Bluetooth set to %s for %s.'] = 'Bluetooth auf %s gesetzt für %s.';
L['Button that emulates the |cff0070ddAlt|r key. Hold this button to swap all your binding sets.'] = 'Taste, die die |cff0070ddAlt|r-Taste emuliert. Halte diese Taste, um alle deine Belegungssätze zu wechseln.';
L['Button that emulates the |cff0070ddCtrl|r key. Hold this button to swap your binding set.'] = 'Taste, die die |cff0070ddStrg|r-Taste emuliert. Halte diese Taste, um deinen Belegungssatz zu wechseln.';
L['Button that emulates the |cff0070ddShift|r key. Hold this button to swap your binding set.'] = 'Taste, die die |cff0070ddUmschalt|r-Taste emuliert. Halte diese Taste, um deinen Belegungssatz zu wechseln.';
L['Button that emulates |cff0070ddLeft Click|r while controlling the mouse cursor.'] = 'Taste, die einen |cff0070ddLinksklick|r emuliert, während du den Mauscursor steuerst.';
L['Button that emulates |cff0070ddRight Click|r while controlling the mouse cursor.'] = 'Taste, die einen |cff0070ddRechtsklick|r emuliert, während du den Mauscursor steuerst.';
L['Camera'] = 'Kamera';
L['Center'] = 'Mitte';
L['Changes the opacity of the element based on the condition.'] = 'Ändert die Deckkraft des Elements anhand der Bedingung.';
L['Class'] = 'Klasse';
L['Cone'] = 'Kegel';
L['Config was applied for your %s device.'] = 'Die Konfiguration wurde für dein %s-Gerät angewendet.';
L['Connected devices:'] = 'Verbundene Geräte:';
L['ConsolePort: upgrading action bar layout...'] = 'ConsolePort: Aktionsleisten-Layout wird aktualisiert...';
L['Ctrl'] = 'Strg';
L['CtrlShift'] = 'Strg+Umschalt';
L['Custom'] = 'Benutzerdefiniert';
L['Device test concluded.'] = 'Gerätetest abgeschlossen.';
L['Disabled'] = 'Deaktiviert';
L['DividerLeft'] = 'Trenner links';
L['DividerMid'] = 'Trenner Mitte';
L['DividerRight'] = 'Trenner rechts';
L['Double scale.'] = 'Doppelte Skalierung.';
L['Dragonriding'] = 'Drachenreiten';
L['Dynamic'] = 'Dynamisch';
L['Dynamic page number, matching the global page number.'] = 'Dynamische Seitenzahl, entspricht der globalen Seitenzahl.';
L['Dynamic will use the button set that does not conflict with your |cff0070ddL[Target Unit Frames (Hold)]|r binding.'] = '„Dynamisch“ verwendet den Tastensatz, der nicht mit deiner Belegung |cff0070ddL[Target Unit Frames (Hold)]|r kollidiert.';
L['Either'] = 'Beides';
L['Empty condition, always true.'] = 'Leere Bedingung, immer wahr.';
L['Enabled'] = 'Aktiviert';
L['Expired ring %s removed from %s.'] = 'Abgelaufener Ring %s wurde aus %s entfernt.';
L['Explicit'] = 'Explizit';
L['Faction'] = 'Fraktion';
L['Failed to add new ring with name %s, because it already exists.'] = 'Neuer Ring mit dem Namen %s konnte nicht hinzugefügt werden, da er bereits existiert.';
L['Frame %s was added under %s.'] = 'Fenster %s wurde unter %s hinzugefügt.';
L['Frame %s was registered to %s, but does not exist yet.'] = 'Fenster %s wurde für %s registriert, existiert aber noch nicht.';
L['Frame %s was removed from %s.'] = 'Fenster %s wurde aus %s entfernt.';
L['Frame %s was reset.'] = 'Fenster %s wurde zurückgesetzt.';
L['Frame owner %s is not eligble. Reason: %s'] = 'Fensterbesitzer %s ist nicht zulässig. Grund: %s';
L['Friendly'] = 'Freundlich';
L['Front'] = 'Vorne';
L['Fully opaque.'] = 'Vollständig deckend.';
L['Fully transparent.'] = 'Vollständig transparent.';
L['Global condition for the visibility of the action bar. This is shared across all action bars.'] = 'Globale Bedingung für die Sichtbarkeit der Aktionsleiste. Sie gilt für alle Aktionsleisten gemeinsam.';
L['GlyphLayer'] = 'Glyphen-Ebene';
L['GlyphShift'] = 'Glyphe Umschalt';
L['Group'] = 'Gruppe';
L['Half scale.'] = 'Halbe Skalierung.';
L['Half visible.'] = 'Halb sichtbar.';
L['Height condition of the texture. Accepts pairs of a macro condition and a height, or a single height.'] = 'Höhen-Bedingung der Textur. Akzeptiert Paare aus einer Makro-Bedingung und einer Höhe oder eine einzelne Höhe.';
L['Hide the action bar(s).'] = 'Blendet die Aktionsleiste(n) aus.';
L['Hide the element.'] = 'Blendet das Element aus.';
L['Hold Shift + Left Click to move.'] = 'Halte Umschalt + Linksklick zum Verschieben.';
L['Hostile'] = 'Feindlich';
L['Implicit'] = 'Implizit';
L['Invalid item removed from %s in slot %d.'] = 'Ungültiger Gegenstand aus %s in Platz %d entfernt.';
L['Invalid layout data, ignoring changes.'] = 'Ungültige Layout-Daten, Änderungen werden ignoriert.';
L['Invalid spell removed from %s in slot %d.'] = 'Ungültiger Zauber aus %s in Platz %d entfernt.';
L['Keep Character Centered'] = 'Charakter zentriert halten';
L['Keyboard command buttons were restored to your saved choices.'] = 'Die Befehlstasten der Tastatur wurden auf deine gespeicherte Auswahl zurückgesetzt.';
L['Keyboard dictionary has been reset to default.'] = 'Das Tastatur-Wörterbuch wurde auf Standard zurückgesetzt.';
L['Keyboard dictionary has been wiped.'] = 'Das Tastatur-Wörterbuch wurde geleert.';
L['Keyboard layout has been updated.'] = 'Das Tastatur-Layout wurde aktualisiert.';
L['Large'] = 'Groß';
L['Layout "%s" does not exist.'] = 'Layout „%s“ existiert nicht.';
L['Left Stick X'] = 'Linker Stick X';
L['Left Stick Y'] = 'Linker Stick Y';
L['Left Trigger'] = 'Linker Trigger';
L['Modifier condition of the element. Accepts pairs of a macro condition and a modifier.'] = 'Modifikator-Bedingung des Elements. Akzeptiert Paare aus einer Makro-Bedingung und einem Modifikator.';
L['Module selection now lives in the AddOns list; your modules were restored there.'] = 'Die Modulauswahl befindet sich jetzt in der AddOn-Liste; deine Module wurden dort wiederhergestellt.';
L['No active config found.'] = 'Keine aktive Konfiguration gefunden.';
L['No connected devices found.'] = 'Keine verbundenen Geräte gefunden.';
L['NoCombat'] = 'Außerhalb des Kampfes';
L['Nomod'] = 'Kein Modifikator';
L['Normal scale.'] = 'Normale Skalierung.';
L['Off'] = 'Aus';
L['Page number to forward to the response handler.'] = 'Seitenzahl, die an den Antwort-Handler weitergegeben wird.';
L['Petring'] = 'Begleiterring';
L['Player'] = 'Spieler';
L['Player action bar setup.'] = 'Aktionsleisten-Einrichtung des Spielers.';
L['Player is in a pet battle.'] = 'Der Spieler befindet sich in einem Haustierkampf.';
L['Possess bar is visible, such as Mind Control or Eyes of the Beast.'] = 'Die Besessenheitsleiste ist sichtbar, etwa bei Gedankenkontrolle oder Augen des Wildtiers.';
L['Prefix for matching a modifier being held.'] = 'Präfix zum Abgleich eines gehaltenen Modifikators.';
L['Preset %s cannot be modified.'] = 'Voreinstellung %s kann nicht geändert werden.';
L['Preset %s has been applied.'] = 'Voreinstellung %s wurde angewendet.';
L['Preset %s has been created.'] = 'Voreinstellung %s wurde erstellt.';
L['Preset %s has been deleted.'] = 'Voreinstellung %s wurde gelöscht.';
L['Preset %s is not a valid layout.'] = 'Voreinstellung %s ist kein gültiges Layout.';
L['Preset icon cannot be empty.'] = 'Das Symbol der Voreinstellung darf nicht leer sein.';
L['Preset key %s already exists.'] = 'Der Voreinstellungsschlüssel %s existiert bereits.';
L['Preset key cannot be empty.'] = 'Der Schlüssel der Voreinstellung darf nicht leer sein.';
L['Preset key is unchanged.'] = 'Der Schlüssel der Voreinstellung ist unverändert.';
L['Preset name cannot be empty.'] = 'Der Name der Voreinstellung darf nicht leer sein.';
L['Raid cursor scan failed due to combat lockdown. Waiting for combat to end...'] = 'Schlachtzugscursor-Scan wegen Kampfsperre fehlgeschlagen. Warte auf das Ende des Kampfes...';
L['Redirect'] = 'Umleitung';
L['Reduce Camera Motion'] = 'Kamerabewegung reduzieren';
L['Removed bindings that cannot be used: %s'] = 'Nicht verwendbare Belegungen wurden entfernt: %s';
L['Requires |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r to control each button individually.'] = 'Erfordert |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r, um jede Taste einzeln festzulegen.';
L['Resolves to the current override or vehicle page.'] = 'Ergibt die aktuelle Übersteuerungs- oder Fahrzeugseite.';
L['Right'] = 'Rechts';
L['Right Stick X'] = 'Rechter Stick X';
L['Right Stick Y'] = 'Rechter Stick Y';
L['Right Trigger'] = 'Rechter Trigger';
L['Rings settings have been reset to default.'] = 'Die Ring-Einstellungen wurden auf Standard zurückgesetzt.';
L['Scales the element to the applicable scale.'] = 'Skaliert das Element auf die zutreffende Skalierung.';
L['Selected page 1 (default)'] = 'Ausgewählte Seite 1 (Standard)';
L['Selected page 2'] = 'Ausgewählte Seite 2';
L['Selected page 3'] = 'Ausgewählte Seite 3';
L['Selected page 4'] = 'Ausgewählte Seite 4';
L['Selected page 5'] = 'Ausgewählte Seite 5';
L['Selected page 6'] = 'Ausgewählte Seite 6';
L['Sends the resulting page to the response handler for post-processing.'] = 'Sendet die resultierende Seite zur Nachbearbeitung an den Antwort-Handler.';
L['Sets or unsets applicable bindings to the element.'] = 'Weist dem Element zutreffende Belegungen zu oder entfernt sie.';
L['Sets the height of the texture to the applicable value.'] = 'Setzt die Höhe der Textur auf den zutreffenden Wert.';
L['Sets the resulting page to the action headers, which in turn update the action buttons.'] = 'Setzt die resultierende Seite auf die Aktions-Header, die wiederum die Aktionstasten aktualisieren.';
L['Sets the visibility of all action bar components based on the result of the condition.'] = 'Setzt die Sichtbarkeit aller Aktionsleisten-Komponenten anhand des Ergebnisses der Bedingung.';
L['Sets the width of the texture to the applicable value.'] = 'Setzt die Breite der Textur auf den zutreffenden Wert.';
L['Settings have been reset to default.'] = 'Die Einstellungen wurden auf Standard zurückgesetzt.';
L['Shift'] = 'Umschalt';
L['Shorthand for no modifiers.'] = 'Kurzform für keine Modifikatoren.';
L['Shorthand for the Alt modifier.'] = 'Kurzform für den Alt-Modifikator.';
L['Shorthand for the Ctrl modifier.'] = 'Kurzform für den Strg-Modifikator.';
L['Shorthand for the Shift modifier.'] = 'Kurzform für den Umschalt-Modifikator.';
L['Show Buffs'] = 'Stärkungszauber anzeigen';
L['Show Debuffs'] = 'Schwächungszauber anzeigen';
L['Show the action bar(s).'] = 'Zeigt die Aktionsleiste(n) an.';
L['Show the element.'] = 'Zeigt das Element an.';
L['Shows or hides the element based on the condition.'] = 'Zeigt oder verbirgt das Element anhand der Bedingung.';
L['Skipped layout element %s: %s'] = 'Layout-Element %s übersprungen: %s';
L['Snap'] = 'Einrasten';
L['Stance/Form 1'] = 'Haltung/Gestalt 1';
L['Stance/Form 2'] = 'Haltung/Gestalt 2';
L['Stance/Form 3'] = 'Haltung/Gestalt 3';
L['Stance/Form 4'] = 'Haltung/Gestalt 4';
L['States'] = 'Zustände';
L['Static page number to swap to.'] = 'Feste Seitenzahl, zu der gewechselt wird.';
L['Swaps the buttons to show the applicable modifier.'] = 'Wechselt die Tasten, um den zutreffenden Modifikator anzuzeigen.';
L['Tapping the same modifier twice needs the Doubled Bar option enabled.'] = 'Um denselben Modifikator zweimal anzutippen, muss die Option „Doppelte Leiste“ aktiviert sein.';
L['Temporarily shapeshifted, but not forms or stances that have their own action bar.'] = 'Vorübergehend gestaltgewandelt, jedoch keine Gestalten oder Haltungen mit eigener Aktionsleiste.';
L['TextureAtlas'] = 'Atlas-Textur';
L['TextureID'] = 'Textur-ID';
L['TexturePath'] = 'Texturpfad';
L['That button is reserved for %s.'] = 'Diese Taste ist für %s reserviert.';
L['The import data contains some outdated content. It will not be imported.'] = 'Die Importdaten enthalten veraltete Inhalte. Sie werden nicht importiert.';
L['The import data is invalid.'] = 'Die Importdaten sind ungültig.';
L['The resulting page number to set on the action headers.'] = 'Die resultierende Seitenzahl, die auf die Aktions-Header gesetzt wird.';
L['The resulting value from the condition handler.'] = 'Der resultierende Wert aus dem Bedingungs-Handler.';
L['The same modifier twice is its doubled bar, reached by double tapping it.'] = 'Derselbe Modifikator zweimal ergibt seine doppelte Leiste, die durch Doppeltippen erreicht wird.';
L['This action will remove all your saved settings and reload your interface.'] = 'Diese Aktion entfernt alle deine gespeicherten Einstellungen und lädt dein Interface neu.';
L['Those modifiers do not form a layer that can be bound.'] = 'Diese Modifikatoren bilden keine Ebene, die belegt werden kann.';
L['Timeout'] = 'Zeitlimit';
L['Tints the texture with the applicable color.'] = 'Färbt die Textur mit der zutreffenden Farbe ein.';
L['TouchPad X'] = 'Touchpad X';
L['TouchPad Y'] = 'Touchpad Y';
L['Unknown command |cFF00FFFF%s|r.'] = 'Unbekannter Befehl |cFF00FFFF%s|r.';
L['Usage: |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r'] = 'Verwendung: |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r';
L['Validating preset %s...'] = 'Voreinstellung %s wird überprüft...';
L['Value %s set at %s.'] = 'Wert %s wurde bei %s gesetzt.';
L['Value found for %s:'] = 'Wert für %s gefunden:';
L['Value not found for %s.'] = 'Kein Wert für %s gefunden.';
L['Variable |cFFFFFFFF%s|r reset to default.'] = 'Variable |cFFFFFFFF%s|r wurde auf Standard zurückgesetzt.';
L['Variable |cFFFFFFFF%s|r updated to:'] = 'Variable |cFFFFFFFF%s|r aktualisiert auf:';
L['Vehicle'] = 'Fahrzeug';
L['Vehicle UI is active.'] = 'Das Fahrzeug-Interface ist aktiv.';
L['VehicleL'] = 'Fahrzeug links';
L['VehicleR'] = 'Fahrzeug rechts';
L['Watchbar'] = 'Beobachtungsleiste';
L['Width condition of the texture. Accepts pairs of a macro condition and a width, or a single width.'] = 'Breiten-Bedingung der Textur. Akzeptiert Paare aus einer Makro-Bedingung und einer Breite oder eine einzelne Breite.';
L['Your gamepad configuration has changed.'] = 'Deine Gamepad-Konfiguration hat sich geändert.';
---------------------------------------------------------------
-- Additional block entries (multi-line values)
---------------------------------------------------------------
L['A simple value (number, string, boolean) to forward to the response handler where the real action page number is calculated.'] = [[Ein einfacher Wert (Zahl, Zeichenkette, Wahrheitswert), der an den Antwort-Handler weitergegeben wird, wo die tatsächliche Aktionsseitenzahl berechnet wird.]];
L['An override bar is active, can use either vehicle UI or an unskinned override bar.'] = [[Eine Übersteuerungsleiste ist aktiv; kann entweder das Fahrzeug-Interface oder eine ungestaltete Übersteuerungsleiste verwenden.]];
L['Binding override condition of the element. Accept pairs of a macro condition and an override state, or a single override state.'] = [[Belegungsüberschreibungs-Bedingung des Elements. Akzeptiert Paare aus einer Makro-Bedingung und einem Überschreibungszustand oder einen einzelnen Überschreibungszustand.]];
L['Button set to swap to, where n is the modifier number. Multiple modifiers can be combined.'] = [[Tastensatz, zu dem gewechselt wird, wobei n die Nummer des Modifikators ist. Mehrere Modifikatoren können kombiniert werden.]];
L['E.g. |cff0070dd[group:party] party1-4, player [] player|r watches your party while grouped, otherwise only yourself.'] = [[Z. B. beobachtet |cff0070dd[group:party] party1-4, player [] player|r in einer Gruppe deine Gruppe, ansonsten nur dich selbst.]];
L['Error while compiling:\n%s'] = [[Fehler beim Kompilieren:
%s]];
L['Failed to load %s. Reason: %s\nPlease check your installation.'] = [[%s konnte nicht geladen werden. Grund: %s
Bitte überprüfe deine Installation.]];
L['Failed to set binding %s to %s.\nPlease report this bug using in-game customer support.\nSteps to resolve for now:\n1. Backup bindings.\n2. Exit the game completely.\n3. Remove WTF/Account/%s/bindings-cache.wtf.\n4. Restart the game and restore bindings from backup.'] = [[Belegung %s konnte nicht auf %s gesetzt werden.
Bitte melde diesen Fehler über den Kundendienst im Spiel.
Schritte zur vorläufigen Behebung:
1. Belegungen sichern.
2. Das Spiel vollständig beenden.
3. WTF/Account/%s/bindings-cache.wtf löschen.
4. Das Spiel neu starten und die Belegungen aus der Sicherung wiederherstellen.]];
L['File condition of the texture. Accepts pairs of a macro condition and an atlas name or texture path, or a single atlas name or texture path.'] = [[Datei-Bedingung der Textur. Akzeptiert Paare aus einer Makro-Bedingung und einem Atlasnamen oder Texturpfad oder einen einzelnen Atlasnamen oder Texturpfad.]];
L['Global condition of the action bar page. Accepts pairs of a macro condition and a page number, or a single page number.'] = [[Globale Bedingung der Aktionsleistenseite. Akzeptiert Paare aus einer Makro-Bedingung und einer Seitenzahl oder eine einzelne Seitenzahl.]];
L['Global post-processing in Lua of the action bar page condition. This is shared across all action bars and systems. Restricted environment API only.'] = [[Globale Nachbearbeitung der Aktionsleistenseiten-Bedingung in Lua. Sie gilt für alle Aktionsleisten und Systeme gemeinsam. Nur die API der eingeschränkten Umgebung.]];
L['Invalid item removed from %s:\nID: %s\nLink: %s'] = [[Ungültiger Gegenstand aus %s entfernt:
ID: %s
Link: %s]];
L['Invalid raid cursor filter:\n%s\nThe default filter has been applied.'] = [[Ungültiger Schlachtzugscursor-Filter:
%s
Der Standardfilter wurde angewendet.]];
L['Invalid spell removed from %s:\nID: %s\nLink: %s'] = [[Ungültiger Zauber aus %s entfernt:
ID: %s
Link: %s]];
L['Method execution failed in %s handler:\n%s'] = [[Methodenausführung im %s-Handler fehlgeschlagen:
%s]];
L['Opacity condition of the element. Accepts pairs of a macro condition and an opacity in percentage, or a single opacity value.'] = [[Deckkraft-Bedingung des Elements. Akzeptiert Paare aus einer Makro-Bedingung und einer Deckkraft in Prozent oder einen einzelnen Deckkraftwert.]];
L['Page condition of the element. Accepts pairs of a macro condition and a page identifier, or a single page number.'] = [[Seiten-Bedingung des Elements. Akzeptiert Paare aus einer Makro-Bedingung und einer Seitenkennung oder eine einzelne Seitenzahl.]];
L['Raid cursor filter failed a test:\n%s\nThe default filter has been applied.'] = [[Der Schlachtzugscursor-Filter hat einen Test nicht bestanden:
%s
Der Standardfilter wurde angewendet.]];
L['Scale condition of the element. Accepts pairs of a macro condition and a scale in percentage, or a single scale value.'] = [[Skalierungs-Bedingung des Elements. Akzeptiert Paare aus einer Makro-Bedingung und einer Skalierung in Prozent oder einen einzelnen Skalierungswert.]];
L['Script execution failed in %s handler:\n%s'] = [[Skriptausführung im %s-Handler fehlgeschlagen:
%s]];
L['Shows the applicable atlas or texture file. A value containing a slash is a texture path, anything else is an atlas name.'] = [[Zeigt den zutreffenden Atlas oder die Texturdatei an. Ein Wert mit Schrägstrich ist ein Texturpfad, alles andere ein Atlasname.]];
L['Swaps the buttons to the applicable page, with the formula:\nslotID = (page - 1) * slots + offset + i'] = [[Wechselt die Tasten auf die zutreffende Seite, mit der Formel:
slotID = (page - 1) * slots + offset + i]];
L['Takes the format of...\n|cFF3FC7EB[condition] Preset Name; nil|r\n\nAuto-saved presets are named "Character (Specialization) Realm", using class instead of specialization on Classic.\n\nThe preset loads outside of combat when the condition applies. Character presets take precedence over device presets.'] = [[Hat das Format...
|cFF3FC7EB[Bedingung] Name der Voreinstellung; nil|r

Automatisch gespeicherte Voreinstellungen heißen „Charakter (Spezialisierung) Realm“; in Classic wird die Klasse statt der Spezialisierung verwendet.

Die Voreinstellung wird außerhalb des Kampfes geladen, wenn die Bedingung zutrifft. Charakter-Voreinstellungen haben Vorrang vor Geräte-Voreinstellungen.]];
L['Takes the format of...\n|cff0070dd[condition] angle; nil|r\n...where each condition/angle is separated by a semicolon, and "nil" clears the override.'] = [[Hat das Format...
|cff0070dd[Bedingung] Winkel; nil|r
...wobei jedes Paar aus Bedingung/Winkel durch ein Semikolon getrennt wird und „nil“ die Überschreibung aufhebt.]];
L['Takes the format of...\n|cff0070dd[condition] bindingID; nil|r\n...where each condition/binding is separated by a semicolon, and "nil" clears the override.'] = [[Hat das Format...
|cff0070dd[Bedingung] bindingID; nil|r
...wobei jedes Paar aus Bedingung/Belegung durch ein Semikolon getrennt wird und „nil“ die Überschreibung aufhebt.]];
L['Vertex color condition of the texture. Accepts pairs of a macro condition and a hexadecimal color, or a single color.'] = [[Vertexfarben-Bedingung der Textur. Akzeptiert Paare aus einer Makro-Bedingung und einer hexadezimalen Farbe oder eine einzelne Farbe.]];
L['Visibility condition of the element. Accepts pairs of a macro condition and a visibility state, or a single visibility state.'] = [[Sichtbarkeits-Bedingung des Elements. Akzeptiert Paare aus einer Makro-Bedingung und einem Sichtbarkeitszustand oder einen einzelnen Sichtbarkeitszustand.]];
L['|cff0070ddL[Aim With Reticle]|r targets the unit under the reticle on release, unless a hotkey was pressed.'] = '|cff0070ddL[Aim With Reticle]|r visiert beim Loslassen die Einheit unter dem Fadenkreuz an, sofern kein Hotkey gedrückt wurde.';
L['|cff0070ddnode|r is the current frame under scrutinization.\n|cff0070ddunit|r is the current unit ID for the frame.'] = [[|cff0070ddnode|r ist das aktuell geprüfte Fenster.
|cff0070ddunit|r ist die aktuelle Einheiten-ID des Fensters.]];
---------------------------------------------------------------
-- Option values
---------------------------------------------------------------
L['ADD'] = 'Additiv';
L['BACKGROUND'] = 'Hintergrund';
L['BLEND'] = 'Überblenden';
L['BOTTOM'] = 'Unten';
L['BOTTOMLEFT'] = 'Unten links';
L['BOTTOMRIGHT'] = 'Unten rechts';
L['CENTER'] = 'Mitte';
L['DIALOG'] = 'Dialog';
L['DOWN'] = 'Unten';
L['FULLSCREEN'] = 'Vollbild';
L['FULLSCREEN_DIALOG'] = 'Vollbild-Dialog';
L['HIGH'] = 'Hoch';
L['HORIZONTAL'] = 'Horizontal';
L['KBM'] = 'Tastatur & Maus';
L['LEFT'] = 'Links';
L['LOW'] = 'Niedrig';
L['MEDIUM'] = 'Mittel';
L['MONOCHROME'] = 'Monochrom';
L['OUTLINE'] = 'Umriss';
L['RIGHT'] = 'Rechts';
L['THICKOUTLINE'] = 'Dicker Umriss';
L['TOOLTIP'] = 'Tooltip';
L['TOP'] = 'Oben';
L['TOPLEFT'] = 'Oben links';
L['TOPRIGHT'] = 'Oben rechts';
L['UP'] = 'Oben';
L['VERTICAL'] = 'Vertikal';
L['ALT'] = 'Alt';
L['CTRL'] = 'Strg';
L['SHIFT'] = 'Umschalt';
L['ALT-CTRL'] = 'Alt-Strg';
L['ALT-SHIFT'] = 'Alt-Umschalt';
L['CTRL-SHIFT'] = 'Strg-Umschalt';
---------------------------------------------------------------
-- Cluster designs
---------------------------------------------------------------
L['Beveled Silver'] = 'Abgeschrägt Silber';
L['Round Silver'] = 'Rund Silber';
L['Round Gold'] = 'Rund Gold';
L['Hex Gold'] = 'Sechseck Gold';
L['Squared Gold'] = 'Quadrat Gold';
L['Cluster - %s'] = 'Cluster - %s';
L['Cluster - Orthodox'] = 'Cluster - Orthodox';
L['Cluster Design'] = 'Cluster-Design';
L['Choose the shape and finish of the cluster buttons. Gold designs also style the pet ring.'] = 'Wähle Form und Oberfläche der Cluster-Tasten. Gold-Designs gestalten auch den Begleiter-Ring.';
L['Cooldown Swipe Color'] = 'Abklingzeit-Wischfarbe';
L['Color and opacity of regular cooldown and swing timer shading.'] = 'Farbe und Deckkraft der Schattierung für normale Abklingzeiten und den Schlagtimer.';
L['Global Cooldown Swipe Color'] = 'Wischfarbe der globalen Abklingzeit';
L['Color and opacity of the global cooldown shading on cluster buttons.'] = 'Farbe und Deckkraft der Schattierung für die globale Abklingzeit auf Cluster-Tasten.';

---------------------------------------------------------------
-- Setup guide, shortcuts and paging
---------------------------------------------------------------
L['%d buttons'] = '%d Tasten';
L['%d degrees'] = '%d Grad';
L['%s held'] = '%s gehalten';
L['%s in that order'] = '%s in dieser Reihenfolge';
L['A button is one line: its name, x and y, then optional anchors and settings.'] = 'Eine Taste ist eine Zeile: ihr Name, x und y, danach optionale Anker und Einstellungen.';
L['A button prompt appears on each unit frame.'] = 'Auf jedem Einheitenfenster erscheint ein Tastenprompt.';
L['A classic keyboard. The d-pad moves between keys.'] = 'Eine klassische Tastatur. Das Steuerkreuz bewegt zwischen den Tasten.';
L['A cursor appears on your unit frames.'] = 'Auf deinen Einheitenfenstern erscheint ein Cursor.';
L['A good second targeting button, or the main one in relaxed play.'] = 'Eine gute zweite Anvisiertaste oder die Haupttaste beim entspannten Spielen.';
L['A loot window you step through with the d-pad.'] = 'Ein Beutefenster, das du mit dem Steuerkreuz durchgehst.';
L['A position is written as anchor, x and y. A second anchor before x is the anchor on the parent.'] = 'Eine Position wird als Anker, x und y geschrieben. Ein zweiter Anker vor x ist der Anker am übergeordneten Element.';
L['A short briefing when you learn an ability.'] = 'Eine kurze Einweisung, wenn du eine Fähigkeit erlernst.';
L['A short press of Target Friendly (Hold) or Target Hostile (Hold) selects the nearest friend or enemy. A longer hold only aims.'] = [[Kurzes Drücken von Freundliches Ziel (Halten) oder Feindliches Ziel (Halten) wählt den nächsten Verbündeten oder Feind. Längeres Halten zielt nur.]];
L['A short press targets the nearest enemy.'] = 'Kurzes Drücken wählt den nächsten Feind.';
L['A short press targets the nearest friend.'] = 'Kurzes Drücken wählt den nächsten Verbündeten.';
L['Action Bar Paging Ranges'] = 'Aktionsleisten-Seitenwechsel-Bereiche';
L['Action Bar Paging Sets'] = 'Aktionsleisten-Seitenwechsel-Sets';
L['Action Page %d'] = 'Aktionsseite %d';
L['Add this modifier to the ones held, or take it away.'] = 'Diesen Modifikator zu den gehaltenen hinzufügen oder wegnehmen.';
L['After %s is pressed, the bright buttons do something else until it is pressed again. The rest keep their binding.'] = [[Nachdem %s gedrückt wurde, tun die hellen Tasten etwas anderes, bis erneut gedrückt wird. Die übrigen behalten ihre Belegung.]];
L['Aim'] = 'Zielen';
L['Aim at enemies with the reticle. Release to target the one it picked.'] = 'Ziele mit dem Fadenkreuz auf Feinde. Loslassen wählt das erfasste Ziel.';
L['Aim at friends with the reticle. Release to target the one it picked.'] = 'Ziele mit dem Fadenkreuz auf Verbündete. Loslassen wählt das erfasste Ziel.';
L['An element starts with its type and name. Settings follow as name = value, and only those that differ from the default are listed.'] = [[Ein Element beginnt mit Typ und Name. Danach folgen Einstellungen als name = value, und nur die vom Standard abweichenden werden aufgeführt.]];
L['and %d more'] = 'und %d weitere';
L['Apply all'] = 'Alle anwenden';
L['Backpedal Threshold'] = 'Rückwärtsgeh-Schwelle';
L['Bar page'] = 'Leistenseite';
L['Below this value, your character walks backwards and keeps facing ahead.\nWhen set to zero, always turn around.'] = [[Unterhalb dieses Werts geht dein Charakter rückwärts und schaut weiter nach vorn.
Bei null drehst du dich immer um.]];
L['Binding this button carries while the shortcuts binding is held.'] = 'Belegung, die diese Taste trägt, während die Kurzbefehl-Belegung gehalten wird.';
L['Bindings the buttons carry while the shortcuts binding is held.'] = 'Belegungen, die die Tasten tragen, während die Kurzbefehl-Belegung gehalten wird.';
L['Blank'] = 'Leer';
L['Both hold buttons are on the left side. Your left hand swaps sets and your right hand presses.'] = 'Beide Haltetasten liegen links. Deine linke Hand wechselt die Sets, deine rechte drückt.';
L['Both Target Holds Open Shortcuts'] = 'Beide Zielen-Halten öffnen Kurzbefehle';
L['Bound to'] = 'Belegt mit';
L['Choose Binding'] = 'Belegung wählen';
L['Choose your features'] = 'Wähle deine Funktionen';
L['Clears all gamepad bindings, including the game defaults. The menu button and your mouse clicks stay, and keyboard bindings are left as they are.'] = [[Löscht alle Gamepad-Belegungen, auch die Spielstandards. Die Menütaste und deine Mausklicks bleiben, Tastaturbelegungen bleiben unverändert.]];
L['Click'] = 'Klick';
L['Click buttons'] = 'Klicktasten';
L['Closes the menu or window.'] = 'Schließt das Menü oder Fenster.';
L['ConsolePort has %d settings. Only these differ from the defaults on your gamepad.'] = 'ConsolePort hat %d Einstellungen. Nur diese weichen bei deinem Gamepad vom Standard ab.';
L['ConsolePort has %d settings. Your gamepad uses the default for every one of them, so there is nothing to apply here.'] = 'ConsolePort hat %d Einstellungen. Dein Gamepad nutzt bei jeder den Standard, hier gibt es also nichts anzuwenden.';
L['Context'] = 'Kontext';
L['Controls when pulling the movement stick back turns your character around. Expressed as a fraction of your total movement stick radius.'] = [[Steuert, wann sich dein Charakter beim Zurückziehen des Bewegungs-Sticks umdreht. Als Bruchteil deines gesamten Bewegungs-Stick-Radius.]];
L['Custom slot ranges used as paging targets.'] = 'Eigene Platzbereiche, die als Seitenwechsel-Ziele dienen.';
L['Customizable bindings for your gamepad. Every bar pages as a set.'] = 'Anpassbare Belegungen für dein Gamepad. Jede Leiste wechselt die Seite als Set.';
L['Customizable bindings for your gamepad. Only the main bar pages.'] = 'Anpassbare Belegungen für dein Gamepad. Nur die Hauptleiste wechselt die Seite.';
L['Detected'] = 'Erkannt';
L['Doubled bar of %s'] = 'Doppelte Leiste von %s';
L['Enemies'] = 'Feinde';
L['Every cable can be moved later in Settings, under Action Bar Paging.'] = 'Jedes Kabel kann später in den Einstellungen unter Aktionsleisten-Seitenwechsel verschoben werden.';
L['Every element of the layout as text. Edit it, then save to rebuild the action bars from it.'] = 'Jedes Element des Layouts als Text. Bearbeite ihn und speichere, um die Aktionsleisten daraus neu aufzubauen.';
L['Face the enemy you want. The one nearest the middle of the cone is picked.'] = 'Wende dich dem gewünschten Feind zu. Gewählt wird der, der der Mitte des Kegels am nächsten ist.';
L['Fade out the action bars while the legend is shown.'] = 'Die Aktionsleisten ausblenden, während die Legende angezeigt wird.';
L['First hold button'] = 'Erste Haltetaste';
L['For your %s'] = 'Für dein %s';
L['Gamepad Backend'] = 'Gamepad-Backend';
L['Give every button the binding it carries by default.'] = 'Jeder Taste wieder ihre Standardbelegung geben.';
L['Held together with Target Friendly, it opens the shortcuts.'] = 'Zusammen mit Freundliches Ziel gehalten, öffnet es die Kurzbefehle.';
L['Held together with Target Hostile, it opens the shortcuts.'] = 'Zusammen mit Feindliches Ziel gehalten, öffnet es die Kurzbefehle.';
L['Hide Action Bars Behind Legend'] = 'Aktionsleisten hinter Legende ausblenden';
L['Highlights the pick. Release to change your target.'] = 'Hebt die Auswahl hervor. Loslassen wechselt dein Ziel.';
L['Hold'] = 'Halten';
L['Hold %s and press %s or %s to change the bar page.'] = 'Halte %s und drücke %s oder %s, um die Leistenseite zu wechseln.';
L['Hold %s and press up or down to scroll a list.'] = 'Halte %s und drücke hoch oder runter, um eine Liste zu scrollen.';
L['Hold %s and use the d-pad to shift the pointer slightly.'] = 'Halte %s und nutze das Steuerkreuz, um den Zeiger leicht zu verschieben.';
L['Hold and click'] = 'Halten und klicken';
L['Hold buttons'] = 'Haltetasten';
L['Hold buttons are your modifiers: hold one and every button swaps to another set. Click buttons are your mouse clicks. Pick a preset, or set each button yourself on the right.'] = [[Haltetasten sind deine Modifikatoren: Halte eine, und jede Taste wechselt zu einem anderen Set. Klicktasten sind deine Mausklicks. Wähle eine Voreinstellung oder lege rechts jede Taste selbst fest.]];
L['Hold one and the bar shows the spells of that set.'] = 'Halte eine, und die Leiste zeigt die Zauber dieses Sets.';
L['Hold the button of a ring to show it.'] = 'Halte die Taste eines Rings, um ihn anzuzeigen.';
L['Hold to continue'] = 'Halten zum Fortfahren';
L['Hold to go back'] = 'Halten zum Zurückgehen';
L['Holding %s'] = '%s halten';
L['Holding Target Friendly and Target Hostile at the same time counts as holding the shortcuts binding.'] = 'Freundliches und Feindliches Ziel gleichzeitig zu halten, zählt wie das Halten der Kurzbefehl-Belegung.';
L['How fast the stick zooms the camera, in yards per second at full tilt.'] = 'Wie schnell der Stick die Kamera zoomt, in Metern pro Sekunde bei vollem Ausschlag.';
L['How it works'] = 'So funktioniert’s';
L['How you target'] = 'So visierst du an';
L['How your bars change'] = 'So wechseln deine Leisten';
L['If a line cannot be read, nothing is applied and the line is selected.'] = 'Kann eine Zeile nicht gelesen werden, wird nichts angewendet und die Zeile ausgewählt.';
L['In combat you always strafe and walk backwards, so you keep facing ahead. Out of combat you run where the stick points.'] = [[Im Kampf strafst du immer und gehst rückwärts, du schaust also weiter nach vorn. Außerhalb des Kampfes läufst du dorthin, wohin der Stick zeigt.]];
L['Keep the binding this button carries now.'] = 'Die aktuelle Belegung dieser Taste behalten.';
L['Keyboard keys'] = 'Tastaturtasten';
L['Keys sent by paddles or remapping software show up here.'] = 'Tasten, die von Paddles oder Remapping-Software gesendet werden, erscheinen hier.';
L['Layout Text'] = 'Layout-Text';
L['Left click'] = 'Linksklick';
L['Left stick'] = 'Linker Stick';
L['Left stick click is your left click. Right stick click is your right click.'] = 'Klick des linken Sticks ist dein Linksklick. Klick des rechten Sticks ist dein Rechtsklick.';
L['Legend Delay'] = 'Legenden-Verzögerung';
L['Line %d: %s'] = 'Zeile %d: %s';
L['LT, RT and both together each hold a bar of eight buttons. The d-pad alone is a quick bar. LB and RB target friends and enemies, and held together they open the shortcuts.'] = [[LT, RT und beide zusammen halten je eine Leiste mit acht Tasten. Das Steuerkreuz allein ist eine Schnellleiste. LB und RB visieren Verbündete und Feinde an, zusammen gehalten öffnen sie die Kurzbefehle.]];
L['Most gamepads play well on the default settings. Some work better with a few of them changed. Continue without applying to keep your own.'] = [[Die meisten Gamepads spielen sich mit den Standardeinstellungen gut. Manche funktionieren mit ein paar Änderungen besser. Fahre ohne Anwenden fort, um deine zu behalten.]];
L['Move both sticks and press each button. Everything the game receives lights up here.'] = 'Bewege beide Sticks und drücke jede Taste. Alles, was beim Spiel ankommt, leuchtet hier auf.';
L['Native'] = 'Nativ';
L['Never strafes or walks backwards. You always run where the stick points.'] = 'Kein Strafen oder Rückwärtsgehen. Du läufst immer dorthin, wohin der Stick zeigt.';
L['New abilities'] = 'Neue Fähigkeiten';
L['No button changes the bar page yet. Bind %s to change it.'] = 'Noch wechselt keine Taste die Leistenseite. Belege %s, um sie zu wechseln.';
L['No buttons bound. Build your own from scratch.'] = 'Keine Tasten belegt. Baue dein eigenes von Grund auf.';
L['No free macro slot for %s.'] = 'Kein freier Makroplatz für %s.';
L['none'] = 'keine';
L['None of these has a button yet. Pick one to see how it works and to give it a button.'] = 'Keines davon hat bisher eine Taste. Wähle eines, um zu sehen, wie es funktioniert, und ihm eine Taste zu geben.';
L['Not bound'] = 'Nicht belegt';
L['Not installed'] = 'Nicht installiert';
L['Not moved yet'] = 'Noch nicht bewegt';
L['Nothing held'] = 'Nichts gehalten';
L['Now'] = 'Jetzt';
L['Nudge'] = 'Anstoßen';
L['Number of action bar pages the previous and next page bindings step through, starting from the first.'] = [[Anzahl der Aktionsleistenseiten, die die Belegungen für vorherige und nächste Seite durchlaufen, beginnend bei der ersten.]];
L['Off after reload'] = 'Aus nach Neuladen';
L['On'] = 'An';
L['One bar for each stance or form'] = 'Eine Leiste je Haltung oder Gestalt';
L['One hold button under each index finger. Your bumpers stay free for other bindings.'] = 'Eine Haltetaste unter jedem Zeigefinger. Deine Bumper bleiben für andere Belegungen frei.';
L['One set of bars. Only the main bar changes, for stances, vehicles and possession.'] = 'Ein Set von Leisten. Nur die Hauptleiste wechselt, für Haltungen, Fahrzeuge und Besessenheit.';
L['Open a menu'] = 'Menü öffnen';
L['Opens the menu of an item or spell.'] = 'Öffnet das Menü eines Gegenstands oder Zaubers.';
L['Paddles %d to %d as keys'] = 'Paddles %d bis %d als Tasten';
L['Pages'] = 'Seiten';
L['Paging rules of action bars.'] = 'Seitenwechsel-Regeln der Aktionsleisten.';
L['Pick a starting layout'] = 'Wähle ein Start-Layout';
L['Pick a style or set the two angles yourself. Highlight a style and move the left stick to try it.'] = [[Wähle einen Stil oder stelle die beiden Winkel selbst ein. Markiere einen Stil und bewege den linken Stick, um ihn auszuprobieren.]];
L['Pick your gamepad'] = 'Wähle dein Gamepad';
L['Picks a friend near you, then the next one along.'] = 'Wählt einen Verbündeten in deiner Nähe, dann den nächsten.';
L['Picks the enemy nearest the middle of your view, then the next one along.'] = 'Wählt den Feind, der der Mitte deiner Sicht am nächsten ist, dann den nächsten.';
L['Pings, your buffs, loot rolls and items, on one button.'] = 'Pings, deine Buffs, Beutewürfe und Gegenstände auf einer Taste.';
L['Place a spell'] = 'Zauber platzieren';
L['Press'] = 'Drücken';
L['Press %s or %s to change the bar page.'] = 'Drücke %s oder %s, um die Leistenseite zu wechseln.';
L['Press it with the cursor on a spell or item, then choose Place on action bar.'] = 'Drücke sie mit dem Cursor auf einem Zauber oder Gegenstand und wähle dann Auf Aktionsleiste platzieren.';
L['Press it with the cursor on an item or spell to put it on a ring.'] = 'Drücke sie mit dem Cursor auf einem Gegenstand oder Zauber, um ihn in einen Ring zu legen.';
L['Press it with the cursor on an item or spell to see what you can do with it.'] = 'Drücke sie mit dem Cursor auf einem Gegenstand oder Zauber, um zu sehen, was du damit tun kannst.';
L['Press the buttons shown on your target.'] = 'Drücke die auf deinem Ziel angezeigten Tasten.';
L['Press the shortcuts binding once to turn shortcuts on and again to turn them off, in place of holding it.'] = [[Drücke die Kurzbefehl-Belegung einmal, um Kurzbefehle einzuschalten, und erneut, um sie auszuschalten, statt sie zu halten.]];
L['Quick menu'] = 'Schnellmenü';
L['Range'] = 'Reichweite';
L['Recommended as the main targeting button for most players.'] = 'Für die meisten Spieler als Haupt-Anvisiertaste empfohlen.';
L['Recommended settings'] = 'Empfohlene Einstellungen';
L['Replace your gamepad bindings and action bar paging with %s?'] = 'Deine Gamepad-Belegungen und den Aktionsleisten-Seitenwechsel durch %s ersetzen?';
L['Right click'] = 'Rechtsklick';
L['Right stick'] = 'Rechter Stick';
L['Right stick click is your left click. Left stick click is your right click.'] = 'Klick des rechten Sticks ist dein Linksklick. Klick des linken Sticks ist dein Rechtsklick.';
L["Same buttons as the game's own gamepad mode. LT and RT hold your spell bars."] = 'Dieselben Tasten wie im Gamepad-Modus des Spiels. LT und RT halten deine Zauberleisten.';
L['Scroll'] = 'Scrollen';
L['Second hold button'] = 'Zweite Haltetaste';
L['Seconds the shortcuts are held before the legend appears. A quick press shows nothing.'] = 'Sekunden, die die Kurzbefehle gehalten werden, bevor die Legende erscheint. Kurzes Drücken zeigt nichts.';
L['Set button'] = 'Taste festlegen';
L['Sets every line on the right at once.'] = 'Setzt alle Zeilen rechts auf einmal.';
L['Settings of features that are off are set as well.'] = 'Einstellungen ausgeschalteter Funktionen werden ebenfalls gesetzt.';
L['Shortcut on %s'] = 'Kurzbefehl auf %s';
L['Shortcuts'] = 'Kurzbefehle';
L['Show Legend'] = 'Legende anzeigen';
L['Show what each button does while shortcuts are held.'] = 'Anzeigen, was jede Taste tut, während Kurzbefehle gehalten werden.';
L['Show what the action buttons hold on this bar page. The bars stay on the page they are on.'] = 'Zeigt, was die Aktionstasten auf dieser Leistenseite enthalten. Die Leisten bleiben auf ihrer Seite.';
L['Shows the units of your group in a ring.'] = 'Zeigt die Einheiten deiner Gruppe in einem Ring.';
L['Spells and items go on the other buttons. Each hold button gives you another set.'] = 'Zauber und Gegenstände kommen auf die übrigen Tasten. Jede Haltetaste gibt dir ein weiteres Set.';
L['Spells go to the unit under the cursor while your target stays.'] = 'Zauber gehen auf die Einheit unter dem Cursor, während dein Ziel bleibt.';
L['Squared'] = 'Quadratisch';
L['Stance bars'] = 'Haltungsleisten';
L['Stance or form'] = 'Haltung oder Gestalt';
L['Stays as it is'] = 'Bleibt wie es ist';
L['Step from the last page to the first, and from the first page to the last.'] = 'Von der letzten Seite zur ersten und von der ersten zur letzten springen.';
L['Steps between the buttons of every open window. The cursor appears when a window opens.'] = 'Springt zwischen den Schaltflächen aller offenen Fenster. Der Cursor erscheint, wenn sich ein Fenster öffnet.';
L['Stick in green: you keep facing ahead and strafe.'] = 'Stick im Grünen: Du schaust weiter nach vorn und strafst.';
L['Stick in red: you turn and run that way.'] = 'Stick im Roten: Du drehst dich und läufst in diese Richtung.';
L['Stick pulled back a little, in blue: you back up.'] = 'Stick leicht zurückgezogen, im Blauen: Du gehst rückwärts.';
L['Stick that zooms the camera in and out while shortcuts are held.'] = 'Stick, der die Kamera heran- und herauszoomt, während Kurzbefehle gehalten werden.';
L['Strafes up to 115 degrees to each side, then turns to run where the stick points.'] = 'Strafst bis zu 115 Grad zu jeder Seite, dann drehst du dich und läufst dorthin, wohin der Stick zeigt.';
L['Suggestions'] = 'Vorschläge';
L['Suited to healing in a party of five.'] = 'Geeignet zum Heilen in einer Fünfergruppe.';
L['Suited to healing in a raid.'] = 'Geeignet zum Heilen im Schlachtzug.';
L['Talks to, loots or uses what you are facing, without aiming at it.'] = 'Spricht an, plündert oder benutzt, was vor dir ist, ohne darauf zu zielen.';
L['Tap'] = 'Tippen';
L['Tap Target Hold to Cycle'] = 'Zielen-Halten antippen zum Durchschalten';
L['Test your gamepad'] = 'Teste dein Gamepad';
L['The %s stick zooms.'] = 'Der %s-Stick zoomt.';
L['The bar shows other buttons while this holds.'] = 'Die Leiste zeigt andere Tasten, solange das gilt.';
L['The bar shows the buttons of the vehicle.'] = 'Die Leiste zeigt die Tasten des Fahrzeugs.';
L['The bar shows the spells of that stance or form.'] = 'Die Leiste zeigt die Zauber dieser Haltung oder Gestalt.';
L['The bar swaps to its buttons on that page.'] = 'Die Leiste wechselt zu ihren Tasten auf dieser Seite.';
L['The bar this modifier has to itself. It combines with nothing else.'] = 'Die Leiste, die dieser Modifikator für sich allein hat. Er wird mit nichts kombiniert.';
L['The d-pad moves it from frame to frame.'] = 'Das Steuerkreuz bewegt ihn von Fenster zu Fenster.';
L["The game's own gamepad targeting: a reticle for enemies on one button."] = 'Das Gamepad-Anvisieren des Spiels: ein Fadenkreuz für Feinde auf einer Taste.';
L["The game's own gamepad targeting: a reticle for friends on one button."] = 'Das Gamepad-Anvisieren des Spiels: ein Fadenkreuz für Verbündete auf einer Taste.';
L['The layout cannot be rebuilt in combat.'] = 'Das Layout kann im Kampf nicht neu aufgebaut werden.';
L['The main action of what the cursor is on.'] = 'Die Hauptaktion dessen, worauf der Cursor liegt.';
L['The paging rules of the starting layout page every gamepad bar with the set.'] = 'Die Seitenwechsel-Regeln des Start-Layouts wechseln jede Gamepad-Leiste mit dem Set.';
L['The rest stay on their defaults. Every setting is in the Settings tab, where it can be changed at any time.'] = 'Der Rest bleibt auf Standard. Jede Einstellung findest du im Reiter Einstellungen, wo du sie jederzeit ändern kannst.';
L['The second action, such as using an item.'] = 'Die zweite Aktion, etwa einen Gegenstand benutzen.';
L['These arrive as keyboard keys. Bind them as keys, or map them to gamepad buttons outside the game.'] = 'Diese kommen als Tastaturtasten an. Belege sie als Tasten oder ordne sie außerhalb des Spiels Gamepad-Tasten zu.';
L['This binds your buttons. Every button can be changed later.'] = 'Dies belegt deine Tasten. Jede Taste kann später geändert werden.';
L['This button keeps its own binding while shortcuts are held.'] = 'Diese Taste behält ihre eigene Belegung, während Kurzbefehle gehalten werden.';
L['This sets the button icons on screen. It does not change how your gamepad works.'] = 'Dies legt die Tastensymbole auf dem Bildschirm fest. Die Funktionsweise deines Gamepads ändert sich nicht.';
L['Tilt the stick toward a slot, then release the button to use it.'] = 'Neige den Stick zu einem Platz und lass dann die Taste los, um ihn zu benutzen.';
L['Tilt the stick toward a unit, then release to target it.'] = 'Neige den Stick zu einer Einheit und lass los, um sie anzuvisieren.';
L['Toggle'] = 'Umschalten';
L['Toggle Shortcuts'] = 'Kurzbefehle umschalten';
L['Try another backend if buttons on your device are missing or merged, such as the halves of a touchpad. Reconnect the device or restart the game if the change does not take effect.'] = [[Probiere ein anderes Backend, wenn Tasten deines Geräts fehlen oder zusammengelegt sind, etwa die Hälften eines Touchpads. Verbinde das Gerät neu oder starte das Spiel neu, falls die Änderung nicht wirkt.]];
L['Turn off the features you do not want. Each one can be changed later in Settings.'] = 'Schalte die Funktionen aus, die du nicht willst. Jede kann später in den Einstellungen geändert werden.';
L['Turn on or off'] = 'Ein- oder ausschalten';
L['Type with the sticks and the face buttons.'] = 'Tippe mit den Sticks und den Aktionstasten.';
L['Unit frames'] = 'Einheitenfenster';
L['Use this gamepad'] = 'Dieses Gamepad verwenden';
L['Use this layout'] = 'Dieses Layout verwenden';
L['Use this look'] = 'Diesen Look verwenden';
L['Use this preset'] = 'Diese Voreinstellung verwenden';
L['Use this style'] = 'Diesen Stil verwenden';
L['Vehicle bar'] = 'Fahrzeugleiste';
L['What each button does on its own.'] = 'Was jede Taste allein tut.';
L['What each button does when the modifiers are pressed in this order.'] = 'Was jede Taste tut, wenn die Modifikatoren in dieser Reihenfolge gedrückt werden.';
L['What each button does while this is held.'] = 'Was jede Taste tut, während dies gehalten wird.';
L['What you can interact with is highlighted when in range.'] = 'Womit du interagieren kannst, wird in Reichweite hervorgehoben.';
L['Which input backend the game reads your gamepad through.'] = 'Über welches Eingabe-Backend das Spiel dein Gamepad liest.';
L['While %s is held, the bright buttons do something else. The rest keep their binding.'] = 'Während %s gehalten wird, tun die hellen Tasten etwas anderes. Die übrigen behalten ihre Belegung.';
L['With %s'] = 'Mit %s';
L['Words appear as you type. Pick one to finish the word.'] = 'Beim Tippen erscheinen Wörter. Wähle eines, um das Wort zu vervollständigen.';
L['Wrap Around Pages'] = 'Seiten umlaufen';
L['Your bars come in three sets. Changing the bar page swaps every button to the next set.'] = 'Deine Leisten gibt es in drei Sets. Ein Wechsel der Leistenseite tauscht jede Taste zum nächsten Set.';
L['Your bars on the left, what they change to on the right.'] = 'Links deine Leisten, rechts, wozu sie wechseln.';
L['Your buttons can show other spells without any rebinding. A cable runs from a bar to what it shows instead, and its label says when.'] = [[Deine Tasten können andere Zauber zeigen, ganz ohne Neubelegung. Ein Kabel führt von einer Leiste zu dem, was sie stattdessen zeigt, und seine Beschriftung sagt, wann.]];
L['Your buttons will look like this'] = 'So werden deine Tasten aussehen';
L['Your layout put %d of these on a button. Pick one to see how it works and to give it a button.'] = [[Dein Layout hat %d davon auf eine Taste gelegt. Wähle eines, um zu sehen, wie es funktioniert, und ihm eine Taste zu geben.]];
L['Your own angles. They match none of the three styles.'] = 'Deine eigenen Winkel. Sie entsprechen keinem der drei Stile.';
L['Your own click buttons. They match neither preset.'] = 'Deine eigenen Klicktasten. Sie entsprechen keiner Voreinstellung.';
L['Your own hold buttons. They match neither preset.'] = 'Deine eigenen Haltetasten. Sie entsprechen keiner Voreinstellung.';
L['Your target changes.'] = 'Dein Ziel wechselt.';
L['Zoom Speed'] = 'Zoom-Geschwindigkeit';
L['Zoom Stick'] = 'Zoom-Stick';
L['%s to %s'] = '%s bis %s';
L['Add'] = 'Hinzufügen';
L['Apply'] = 'Anwenden';
L['Back'] = 'Zurück';
L['Both'] = 'Beide';
L['Cast'] = 'Wirken';
L['Combat'] = 'Kampf';
L['Friends'] = 'Freunde';
L['Look'] = 'Aussehen';
L['Loot'] = 'Beute';
L['Overview'] = 'Übersicht';
L['Page %d'] = 'Seite %d';
L['Release'] = 'Loslassen';
L['Select'] = 'Auswählen';
L['Settings'] = 'Einstellungen';
L['Travel'] = 'Reisen';

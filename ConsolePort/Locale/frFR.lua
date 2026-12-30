local L = select(2, ...).Locale;
---------------------------------------------------------------
-- frFR Français French
---------------------------------------------------------------
---------------------------------------------------------------
-- Short / curated keys
---------------------------------------------------------------
L.ACTIONBAR_FORM_ACTIVE_DESC  = "Cette forme est actuellement active, et ta barre d'action principale affiche les capacités qui lui sont associées."; -- en:b400a632
L.DESC_CAMERAZOOMIN           = 'Zoome la caméra. Maintiens pour un zoom continu.'; -- en:55f9b91f
L.DESC_CAMERAZOOMOUT          = 'Dézoome la caméra. Maintiens pour un zoom continu.'; -- en:a6b9d796
L.DESC_OPENALLBAGS            = 'Ouvre et ferme tous les sacs.'; -- en:4a74797f
L.DESC_RING_TARGET            = "Affiche votre pool d'unités dans un menu radial, vous permettant de cibler une unité avec le stick radial."; -- en:294b636e
L.DESC_TOGGLEWORLDMAP_CLASSIC = 'Bascule la carte du monde.'; -- en:00548e70
L.DESC_TOGGLEWORLDMAP_RETAIL  = 'Bascule la carte du monde combinée et le journal de quêtes.'; -- en:621a94e8
L.FORMAT_HOLD_BINDING         = '%s (maintenir)'; -- en:c3ecd1b3
L.FORMAT_RING_NUMERICAL       = 'Menu radial |cFF00FFFF%s|r'; -- en:68d18518
L.NAME_EASY_MOTION            = "Cibler les cadres d'unité (maintenir)"; -- en:e6f0c131
L.NAME_INSPECT                = 'Inspecter'; -- en:18ca87af
L.NAME_INTERACT               = 'Interaction intelligente'; -- en:482c925f
L.NAME_PAGE_NEXT              = 'Page suivante'; -- en:5e92f5f1
L.NAME_PAGE_PREVIOUS          = 'Page précédente'; -- en:27e16676
L.NAME_QUICK_MENU             = 'Menu rapide'; -- en:ed9a0668
L.NAME_RAID_CURSOR_FOCUS      = 'Curseur de raid (focus)'; -- en:d350d370
L.NAME_RAID_CURSOR_TARGET     = 'Curseur de raid (cible)'; -- en:8182d5d5
L.NAME_RAID_CURSOR_TOGGLE     = 'Basculer le curseur de raid'; -- en:79fb9d46
L.NAME_RING_MENU              = 'Menu radial principal'; -- en:8d7e5939
L.NAME_RING_PET               = 'Menu radial du familier'; -- en:8dab5a0e
L.NAME_RING_TARGET            = 'Menu radial de cible (maintenir)'; -- en:59e8a9cb
L.NAME_RING_UTILITY           = 'Menu radial utilitaire'; -- en:96bc880d
L.NAME_SHORTCUTS              = 'Raccourcis (maintenir)'; -- en:6a063f5e
L.NAME_TARGET_ANY             = "Cibler n'importe quelle unité (maintenir)"; -- en:a8e90f6e
L.NAME_TARGET_FRIENDLY        = 'Cibler un allié (maintenir)'; -- en:02e85141
L.NAME_TARGET_HOSTILE         = 'Cibler un ennemi (maintenir)'; -- en:bc8d3927
L.NAME_TOOLBAR                = "Afficher/masquer la barre d'outils"; -- en:06f55dd8
L.NAME_UI_CURSOR_TOGGLE       = "Basculer le curseur d'interface"; -- en:2d6091b5
L.PROMPT_MOUSE_BINDING_PLAIN  = "%s est assigné à %s : il clique dans le monde et sert de %s sur l'interface tant que le curseur est actif."; -- en:fd73841a
L.RING_EMPTY_DESC             = "Tu n'as encore aucune capacité dans ce menu radial."; -- en:044cf09a
---------------------------------------------------------------
-- Long / curated block entries
---------------------------------------------------------------
L.ACTIONBAR_FORM_DESC = [[Activer cette forme basculera automatiquement ta barre d'action principale pour afficher les capacités associées à cette forme.

La forme partage les raccourcis avec ta barre d'action principale, te permettant d'utiliser tes combos habituels pour accéder aux capacités dans cette forme.

Quand tu quittes cette forme, ta barre d'action principale reviendra à son état précédent, affichant tes capacités habituelles.]]; -- en:a751197a
L.ACTIONBAR_MAIN_DESC = [[La barre d'action principale est ton emplacement principal pour les capacités de rotation et autres actions fréquemment utilisées.

Cette barre est dynamique et peut automatiquement changer de page selon la situation actuelle.

Par exemple, la barre d'action principale basculera vers un ensemble spécial de capacités quand tu entres dans un véhicule, participes à un combat de mascottes, te métamorphoses en une autre forme, entres dans une posture de combat ou prends le contrôle d'une autre unité.

Cela te permet d'accéder à des capacités spécifiques au contexte sans avoir à changer manuellement la configuration de ta barre d'action.

Quand tu retournes à ton état normal, tes capacités habituelles réapparaîtront sur la barre.]]; -- en:8e47cecd
L.ACTIONBAR_PAGE_MISMATCH_DESC = [[Le numéro de page réel d'une barre d'action ne correspond pas toujours au nom affiché, en raison de la conception originale du système de barre d'action.

Cet écart peut être ignoré si tu n'utilises pas de solution de page d'action personnalisée. Les deux sont affichés pour référence.]]; -- en:9fd917fd
L.CLEAR_RING_TEXT = [[|cFFFFFF00Effacer %s|r
Es-tu sûr de vouloir effacer le menu radial ?]]; -- en:ebc807d8
L.DEFAULTS_SETTINGS_APPLIED = [[
	Les paramètres recommandés pour ton type de manette (%s) ont été appliqués.
]]; -- en:16be45b5
L.DEFAULTS_SETTINGS_NOTWEAK = [[
	Ton type de manette (%s) n'a aucun paramètre recommandé à appliquer.
]]; -- en:067a8a20
L.DESC_EASY_MOTION = [[
	Génère des raccourcis d'unité pour tes cadres d'unité affichés à l'écran,
	te permettant de basculer rapidement entre des cibles amicales.

	Pour l'utiliser, maintiens le raccourci, tape ensuite les
	touches indiquées sur ta cible choisie, puis relâche
	le raccourci pour changer de cible.

	Ce raccourci est fortement recommandé aux soigneurs dans le
	contenu à 5 joueurs, car il offre une méthode extrêmement rapide
	pour cibler en petits groupes.

	En raid, la complexité des entrées nécessaires
	pour isoler ta cible préférée peut être intimidante.
	Voir « Basculer le curseur de raid » pour une alternative.
]]; -- en:0f9384b6
L.DESC_EXTRAACTIONBUTTON1 = [[
	Le bouton d'action supplémentaire abrite une capacité temporaire utilisée dans
	diverses quêtes, scénarios et rencontres de boss.

	Quand ce raccourci n'est pas défini, le bouton d'action supplémentaire est toujours
	disponible sur le menu radial utilitaire.

	Ce bouton apparaît sur ta barre d'action manette comme un bouton d'action normal,
	mais tu ne peux pas changer son contenu.
]]; -- en:6dd42998
L.DESC_INSPECT = [[Ouvre le menu d'unité de la cible, avec les marqueurs de raid tant qu'un bouton de ciblage est maintenu. Utilise le bouton Inspecter du jeu.]]; -- en:0290b557
L.DESC_INTERACT = [[Interagit avec la cible souple, attaque la cible ennemie ou ramasse le butin. Maintenez pour basculer le butin automatique. Utilise le bouton Interagir du jeu.]]; -- en:3b3e14ba
L.DESC_INTERACTTARGET = [[
	Te permet d'interagir avec les PNJ et les objets du monde du jeu.

	A la même capacité que le curseur centré, mais ne nécessite pas
	de viser le curseur ou le réticule directement sur la cible.

	Les objets interactifs sont mis en évidence quand ils sont à portée.
]]; -- en:b1478add
L.DESC_JUMP = [[
	Peut aussi être utilisé pour nager vers le haut sous l'eau, monter avec
	les montures volantes, et décoller ou battre des ailes vers le haut en montant à dos de dragon.

	Sauter est utile pour combler les lacunes de déplacement pendant une
	action à main gauche qui nécessite ton pouce.

	Dans une configuration normale, le stick gauche contrôle ton déplacement.
	Si tu dois appuyer sur une combinaison du pavé directionnel en déplacement,
	sauter peut servir à maintenir ton élan vers l'avant, tout en relâchant
	brièvement ton pouce du stick.
]]; -- en:4c032315
L.DESC_KEY_BUTTON1 = [[
	Utilisé pour basculer le curseur libre, te permettant d'utiliser ton stick caméra comme un pointeur de souris.
	Un bouton seul assigné ici effectue aussi des clics gauches sur l'interface tant que le curseur est actif.
]]; -- en:e0d6e796
L.DESC_KEY_BUTTON2 = [[
	Utilisé pour basculer le curseur centré, te permettant d'interagir avec des objets et des personnages
	dans le monde du jeu, à une position fixe au centre.
	Un bouton seul assigné ici effectue aussi des clics droits sur l'interface tant que le curseur est actif.
]]; -- en:2c3e0f5e
L.DESC_QUICK_MENU = [[
	Un menu d'accès rapide qui rassemble les actions courantes effectuées
	pendant le jeu, telles que jeter les dés sur le butin de groupe, annuler
	des améliorations ou utiliser un objet du sac.
]]; -- en:0365846b
L.DESC_RAID_CURSOR = [[
	Bascule un curseur qui s'accroche à tes
	cadres d'unité à l'écran, te permettant de soigner des joueurs amicaux
	tout en maintenant une autre cible.

	Le curseur de raid peut aussi être défini pour cibler directement,
	où déplacer le curseur changera ta cible actuelle.

	Pendant son utilisation, le curseur de raid occupe un ensemble de
	combinaisons du pavé directionnel pour contrôler la position du curseur.

	En mode routage, le curseur ne redirige pas les macros ou
	les sorts ambigus, comme la Pénitence d'un prêtre.

	Voir « Cibler les cadres d'unité » pour une alternative.
]]; -- en:cacdf9c0
L.DESC_RING_CUSTOM = [[
	Un menu radial où tu peux ajouter tes objets, sorts, macros et
	montures pour lesquels tu ne veux pas sacrifier de place sur ta barre d'action.

	Pour l'utiliser, maintiens le raccourci, incline le stick dans la direction
	de l'objet que tu veux sélectionner, puis relâche le raccourci.

	Pour retirer des objets, suis l'invite d'infobulle quand tu as
	l'objet en question en focus.
]]; -- en:159abd06
L.DESC_RING_MENU = [[
	Un menu radial qui regroupe les panneaux courants et les actions fréquentes
	en un seul endroit pour un accès rapide.

	Le menu radial est aussi accessible depuis le menu du jeu sans
	raccourci séparé, en changeant de page.
]]; -- en:7ee244a1
L.DESC_RING_PET = [[
	Un menu radial qui te permet de contrôler ton familier actuel.
]]; -- en:b1c4b5d3
L.DESC_RING_UTILITY = [[
	Un menu radial où tu peux ajouter tes objets, sorts, macros et
	montures pour lesquels tu ne veux pas sacrifier de place sur ta barre d'action.

	Pour l'utiliser, maintiens le raccourci, incline le stick dans la direction
	de l'objet que tu veux sélectionner, puis relâche le raccourci.

	Pour ajouter des objets, suis l'invite du curseur d'interface,
	ou ramasse quelque chose sur ton curseur de souris et appuie sur le raccourci
	pour le déposer dans le menu radial.

	Pour retirer des objets, suis l'invite d'infobulle quand tu as
	l'objet en question en focus.

	Le menu radial utilitaire ajoute automatiquement les objets de quête et les
	capacités temporaires que tu n'as pas placés sur ta barre d'action.
]]; -- en:de107e96
L.DESC_TARGETNEARESTENEMY = [[
	Bascule entre les cibles ennemies les plus proches devant toi.
	Sans cible actuelle, l'ennemi le plus central sera sélectionné.
	Sinon, il fera défiler entre les cibles les plus proches.

	Maintiens pour mettre en évidence les cibles avant de décider
	de changer de cible.

	Recommandé pour une utilisation comme raccourci de ciblage secondaire,
	ou comme raccourci de ciblage principal dans le jeu décontracté ou si
	le scan de cible nécessite trop de précision pour être confortable.

	Non recommandé pour les donjons ou autres scénarios à haute précision.
]]; -- en:981bc29c
L.DESC_TARGETSCANENEMY = [[
	Scanne les ennemis dans un cône étroit devant toi.
	Maintiens pour mettre en évidence les cibles avant de décider
	de changer de cible.

	Particulièrement utile pour changer rapidement de cibles
	en combat avec une grande précision.

	La priorité de cible est biaisée vers la visée, ce qui veut dire que la
	cible la plus proche du centre du cône sera
	sélectionnée en premier. Cela peut résulter en la priorité d'une
	cible éloignée par rapport à une plus proche, si la cible éloignée
	est plus près du centre du cône.

	Recommandé comme raccourci de ciblage principal pour la plupart des joueurs.
]]; -- en:2de05bb9
L.DESC_TARGET_ANY = [[Maintenez pour viser n'importe quelle unité avec le réticule, alliée ou ennemie. Relâcher cible l'unité choisie par le réticule.]]; -- en:80342d8d
L.DESC_SHORTCUTS = [[Tant qu'il est maintenu, un ensemble de boutons porte d'autres raccourcis, comme la page précédente et suivante de la barre d'action, et un stick zoome la caméra. L'ensemble se choisit dans les réglages.]]; -- en:96e70726
L.DESC_TARGETNEARESTFRIEND = [[Bascule entre les joueurs et personnages alliés proches de toi.]]; -- en:fe545284
L.DESC_TARGET_FRIENDLY = [[Maintenez pour viser les unités alliées avec le réticule. Un appui court cible l'allié le plus proche. Maintenu avec Cibler un ennemi, il ouvre les raccourcis.]]; -- en:2a10707f
L.DESC_TARGET_HOSTILE = [[Maintenez pour viser les unités ennemies avec le réticule. Un appui court cible l'ennemi le plus proche. Maintenu avec Cibler un allié, il ouvre les raccourcis.]]; -- en:a0bc0385
L.DESC_TOGGLEAUTORUN = [[
	La course automatique fait que ton personnage continue à se déplacer
	dans la direction où il regarde sans aucune entrée de ta part.

	La course automatique soulage le pouce lors de longues phases
	de déplacement, ou libère ton pouce pour faire autre chose pendant que tu te déplaces.
]]; -- en:9e97af4b
L.DESC_TOGGLEGAMEMENU = [[
	Le raccourci menu gère toutes les fonctionnalités qui se produisent en appuyant
	sur la touche Échap d'un clavier. Il gère différentes actions selon
	l'état actuel du jeu.

	Si des actions sont en cours concernant des sorts ou des cibles,
	elles seront annulées. Appuyer sur le raccourci avec une cible active
	l'effacera. Appuyer sur le raccourci pendant l'incantation d'un sort
	interrompra l'incantation.

	Le raccourci gère aussi divers autres cas selon ce qui
	est actuellement affiché à l'écran. Par exemple, si un panneau
	est ouvert, comme le grimoire, le raccourci effectuera
	l'action nécessaire pour le fermer ou le masquer.

	Si aucun des cas ci-dessus ne s'applique, le menu du jeu s'ouvrira ou
	se fermera lorsqu'il est pressé.
]]; -- en:adfccfe4
L.DESC_TOOLBAR = [[
	Ouvre la barre d'outils de la barre d'action, qui contient le micro-menu,
	les emplacements de sacs et les raccourcis.
]]; -- en:6e06df6e
L.DEVICE_DESC_PLAYSTATION4 = [[
	La manette PlayStation 4, aussi connue sous le nom de DualShock 4, est la manette de génération précédente de Sony.

	C'est une manette riche en fonctionnalités avec un pavé tactile, des contrôles de mouvement, et un support de tous ses boutons dans le jeu.

	Pour profiter de toutes les fonctionnalités, il se peut que tu doives installer PlayStation Accessories (Windows).
]]; -- en:7bea4ad9
L.DEVICE_DESC_PLAYSTATION5 = [[
	La manette PlayStation 5, aussi connue sous le nom de DualSense, est actuellement la meilleure manette pour World of Warcraft.

	C'est la manette la plus complète disponible, avec des contrôles de mouvement, un pavé tactile, et dans le cas de la variante Edge, des palettes arrière natives.
	Tous les boutons de la manette peuvent être utilisés dans le jeu.

	Pour profiter de toutes les fonctionnalités, il se peut que tu doives installer PlayStation Accessories (Windows).
]]; -- en:c5f15091
L.DEVICE_DESC_STEAMDECK = [[
	Les Steam Decks exécutent généralement World of Warcraft via Proton à travers le client Steam.

	En jouant via Steam, l'appareil doit utiliser un profil de jeu qui couvre au moins une disposition Xbox standard.

	Manette avec pavé tactile de souris fournit une base solide.

	Les Steam Decks ne peuvent pas utiliser nativement leurs palettes dans World of Warcraft.
	Les palettes peuvent être mappées via l'émulation, ou avec des touches clavier dans les paramètres Steam Input.

	Le préréglage Steam Deck intégré au jeu peut aussi convenir à d'autres ordinateurs portatifs, en raison de la disposition de contrôle similaire.
]]; -- en:2a5e4173
L.DEVICE_DESC_SWITCHPRO = [[
	La manette Nintendo Switch Pro a une disposition similaire à la manette Xbox, mais avec des étiquettes de boutons inversées.

	La manette Pro a quatre boutons centraux, ce qui lui donne un léger avantage sur une manette Xbox standard.

	La manette Nintendo Switch 2 Pro ne peut pas utiliser nativement ses palettes ou son bouton C dans le jeu.
	Avec un logiciel externe, tel que Steam ou reWASD, ils peuvent être mappés à des touches clavier, permettant leur utilisation en jeu.
]]; -- en:79260874
L.DEVICE_DESC_XBOX = [[
	Les variantes Xbox sont les manettes les plus communes, et sont bien supportées par World of Warcraft.

	La manette Xbox Elite ne peut pas utiliser nativement ses palettes dans le jeu, mais elles peuvent être utilisées pour simuler d'autres boutons de manette,
	à l'aide de l'application Xbox Accessories (Windows).

	Avec un logiciel externe, tel que Steam ou reWASD, les palettes peuvent être mappées à des touches clavier, permettant leur utilisation en jeu.

	Le bouton central est réservé au Xbox Guide, et ne peut pas être utilisé dans le jeu.

	Aussi recommandé pour Steam Input, en cohérence avec la manette Xbox 360 qu'il émule.
]]; -- en:654501d3
L.EXPORT_DATA_TEXT = [[

|cFFFFFF00Exporter|r

Sélectionne quelles données tu veux exporter. Une chaîne sera générée ci-dessous, que tu peux ensuite coller dans un autre client, ou partager avec d'autres.

Utilise %s pour copier la chaîne.
]]; -- en:1741e6a6
L.IMPORT_DATA_TEXT = [[

|cFFFFFF00Importer|r

Colle une chaîne exportée ci-dessous, puis charge et sélectionne les données que tu veux importer. Les données importées écraseront tes données actuelles le cas échéant.

Utilise %s pour copier la chaîne depuis la source, et %s pour coller la chaîne ci-dessous.
]]; -- en:145f78fb
L.IMPORT_FAILED_TEXT = [[

|cFFFFFF00Importer|r

Échec de l'importation :
]]; -- en:a7555666
L.LINK_COPY = [[
	Lien vers %s.

	Ctrl+A pour sélectionner et Ctrl+C pour copier.

	Colle (Ctrl+V) le lien dans ton navigateur web.
]]; -- en:3f396345
L.LINK_DISCORD_TEXT = [[
	La communauté où tu peux trouver du soutien, discuter du gameplay, partager des idées et trouver des joueurs partageant les mêmes idées.

	Clique ici pour rejoindre le serveur.
]]; -- en:e2f9740c
L.LINK_PATREON_TEXT = [[
	Le développement et la maintenance de cet addon prennent beaucoup de temps et d'efforts,
	mais ConsolePort restera toujours entièrement gratuit.

	Deviens supporter sur Patreon pour débloquer ton badge Discord, et en retour soutenir l'avenir du projet.

	Clique ici pour devenir un patron.
]]; -- en:3cc9532e
L.LINK_PAYPAL_TEXT = [[
	Les dons sont directement réinvestis dans le développement et la maintenance de l'addon.

	Toute contribution, petite ou grande, est très appréciée.

	Clique ici pour faire un don via PayPal.
]]; -- en:28c6265a
L.PROMPT_MOUSE_BINDING_CHORD = [[
	%s est assigné à %s : il clique dans le monde. Servir de %s sur l'interface nécessite un bouton seul, cela a donc été désactivé.

	Pour choisir un bouton pour l'interface, voir %s > %s > %s.
]]; -- en:6bd55d64
L.PROMPT_MOUSE_EMULATION = [[%s sert de %s sur l'interface tant que le curseur est actif, et est désormais aussi assigné à %s pour cliquer dans le monde.]]; -- en:24ae4e58
L.REMOVE_RING_TEXT = [[|cFFFFFF00Supprimer %s|r
Es-tu sûr de vouloir supprimer le menu radial ?]]; -- en:1a461a1a
L.RING_MENU_DESC = [[Crée tes propres menus radiaux où tu peux ajouter tes objets, sorts, macros et montures pour lesquels tu ne veux pas sacrifier de place sur ta barre d'action.

Pour l'utiliser, maintiens le raccourci sélectionné, incline le stick dans la direction de l'objet que tu veux sélectionner, puis relâche le raccourci.

Le menu radial par défaut, le |CFF00FF00Menu radial utilitaire|r, a des propriétés spéciales pour faciliter les quêtes et l'interaction avec le monde, et n'est pas statique. Il ajoutera et retirera automatiquement des objets selon les besoins.

Si tu veux créer un menu radial à utiliser dans ta rotation et non simplement pour l'utilitaire, il est fortement recommandé d'utiliser un menu radial personnalisé à cette fin.]]; -- en:39d4577b
L.SLOT_NO_BINDING = [[
|cFFFFFF00Définir le raccourci|r

%s dans %s, n'a pas de raccourci attribué.

Appuie sur une combinaison de boutons pour sélectionner un nouveau raccourci pour cet emplacement.

]]; -- en:74326275
L.SLOT_SET_BINDING = [[
|cFFFFFF00Définir le raccourci|r

Appuie sur une combinaison de boutons pour sélectionner un nouveau raccourci pour %s.

]]; -- en:d1933130
---------------------------------------------------------------
-- Literals
---------------------------------------------------------------
L['%d%%'] = '%d%%';
L['%s (%s)'] = '%s (%s)';
L['%s (+%d%%)'] = '%s (+%d%%)';
L['%s (account default)'] = '%s (par défaut du compte)';
L['%s (chosen for this character)'] = '%s (choisi pour ce personnage)';
L['%s / %s'] = '%s / %s';
L['%s / %s (%d%%)'] = '%s / %s (%d%%)';
L['%s Button %d'] = '%s bouton %d';
L['%s is off by default and has been switched off. Turn it on under Settings > Modules.'] = '%s est désactivé par défaut et a été désactivé. Activez-le dans Paramètres > Modules.';
L['%s remaining'] = '%s restant';
L['%s will be disabled the next time the interface is reloaded.'] = "%s sera désactivé au prochain rechargement de l'interface.";
L['%s: %s'] = '%s: %s';
L['2D deadzone for camera that takes into account pitch and yaw movement together.'] = 'Zone morte 2D pour la caméra prenant en compte les mouvements de tangage et de lacet ensemble.';
L['2D deadzone for movement that takes into account X and Y movement together.'] = 'Zone morte 2D pour le déplacement prenant en compte les mouvements X et Y ensemble.';
L['A bar on the left carries your bindings. Each rule on it is a condition with a cable to a bar on the right.'] = "Une barre à gauche porte vos raccourcis. Chaque règle qu'elle contient est une condition reliée par un câble à une barre à droite.";
L['A button cluster for all modifiers of a single button.'] = "Un cluster de boutons pour tous les modificateurs d'un seul bouton.";
L['A cluster bar with a toolbar below it, laid out horizontally.'] = "Une barre cluster avec une barre d'outils en dessous, disposée horizontalement.";
L['A cluster bar with a toolbar below it.'] = "Une barre cluster avec une barre d'outils en dessous.";
L['A condition is a macro conditional, and a custom condition takes any of them. Scan the code for the full list.'] = "Une condition est une condition de macro, et une condition personnalisée accepte n'importe laquelle. Scannez le code pour la liste complète.";
L['A divider to separate elements.'] = 'Un séparateur pour séparer les éléments.';
L['A friendly soft target can be acquired while having an enemy hard target.'] = 'Une cible souple amicale peut être acquise tout en ayant une cible dure ennemie.';
L['A modifier combination with nothing bound does nothing, instead of falling back to the unmodified button.'] = 'Une combinaison de modificateur sans raccourci ne fait rien, au lieu de retomber sur le bouton non modifié.';
L['A regular action bar.'] = "Une barre d'action régulière.";
L['A ring of buttons for pet commands.'] = 'Un menu radial de boutons pour les commandes du familier.';
L['A rule applies to the buttons ConsolePort shows on its action bars.'] = "Une règle s'applique aux boutons que ConsolePort affiche sur ses barres d'actions.";
L['A texture or atlas with conditional file, size, color and scale.'] = 'Une texture ou un atlas avec fichier, taille, couleur et échelle conditionnels.';
L['About'] = 'À propos';
L['Acceleration of cursor per second as it continues to move.'] = "Accélération du curseur par seconde pendant qu'il continue de se déplacer.";
L['Accent Color'] = "Couleur d'accent";
L['Accept Button'] = 'Bouton Accepter';
L['Action'] = 'Action';
L['Action Bar'] = "Barre d'actions";
L['Action Bar Configuration'] = "Configuration de la barre d'action";
L['Action bar is scaled separately.'] = "La barre d'action est mise à l'échelle séparément.";
L['Action Bar Loadout'] = "Configuration de la barre d'action";
L['Action Bar Loadout (Deprecated)'] = "Configuration de la barre d'action (Obsolète)";
L['Action Bar Paging'] = "Pagination des barres d'actions";
L['Action Bar Presets'] = "Préréglages de barre d'action";
L['Action Bar Setup'] = "Configuration de barre d'action";
L['Action Button'] = "Bouton d'action";
L['Action Button Group'] = "Groupe de boutons d'action";
L['Action Page'] = "Page d'action";
L['Action Page Condition'] = "Condition de page d'action";
L['Action Page Response'] = "Réponse de page d'action";
L['Activate targeting components only while their bindings are in use.'] = 'Active les composants de ciblage uniquement lorsque leurs raccourcis sont utilisés.';
L['Active Color'] = 'Couleur active';
L['Active Device'] = 'Appareil actif';
L['Add a new element to your loadout.'] = 'Ajoute un nouvel élément à ta configuration.';
L['Add condition'] = 'Ajouter une condition';
L['Add Key'] = 'Ajouter une touche';
L['Add Layer'] = 'Ajouter une couche';
L['Add Row'] = 'Ajouter une ligne';
L['Add slot range'] = "Ajouter une plage d'emplacements";
L['Add the interact binding to the interact tooltip.'] = "Ajoute la touche d'interaction à l'infobulle d'interaction.";
L['Add to %s'] = 'Ajouter à %s';
L['Add, remove or reset a frame from cursor stack.'] = 'Ajoute, supprime ou réinitialise un cadre de la pile de curseur.';
L['Affects both mouse and gamepad.'] = 'Affecte à la fois la souris et la manette.';
L['Aim With Reticle'] = 'Viser avec le réticule';
L['Alignment'] = 'Alignement';
L['Alignment of the counter text on buttons.'] = 'Alignement du texte de compteur sur les boutons.';
L['Alignment of the hotkey text on buttons.'] = 'Alignement du texte de raccourci sur les boutons.';
L['Alignment of the macro text on buttons.'] = 'Alignement du texte de macro sur les boutons.';
L['All characters'] = 'Tous les personnages';
L['All combines all connected devices into one.'] = '« Tous » combine tous les appareils connectés en un.';
L['Allow binding discrete radial stick inputs.'] = "Autoriser l'attribution d'entrées de stick radiales discrètes.";
L['Allow binding multiple combos to the same binding.'] = 'Autoriser plusieurs combos liés au même raccourci.';
L['Allow Binding Overlap'] = 'Autoriser le chevauchement de raccourcis';
L['Allow casting on mouseover targets, when enabled in the game options.'] = "Permet de lancer des sorts sur la cible survolée, si l'option est activée dans les options du jeu.";
L['Allow cursor to interact with and show preference for group loot frames.'] = 'Autoriser le curseur à interagir avec et donner la préférence aux cadres de butin de groupe.';
L['Allow cursor to interact with and show preference for popups and static dialogs.'] = 'Autoriser le curseur à interagir avec et donner la préférence aux popups et aux dialogues statiques.';
L['Allow cursor to interact with the entire interface, not only panels.'] = "Autoriser le curseur à interagir avec toute l'interface, pas seulement les panneaux.";
L['Allow Radial Bindings'] = 'Autoriser les raccourcis radiaux';
L['Allows the use of the touchpad to control cursor movement.'] = "Autorise l'utilisation du pavé tactile pour contrôler le déplacement du curseur.";
L['Alphabet to use for dictionary suggestions and word processing.'] = 'Alphabet à utiliser pour les suggestions de dictionnaire et le traitement des mots.';
L['Alt held'] = 'Alt maintenu';
L['Always keep cursor centered and visible when controlling camera.'] = 'Garder toujours le curseur centré et visible lors du contrôle de la caméra.';
L['Always Show'] = 'Toujours afficher';
L['Always Show All Buttons'] = 'Toujours afficher tous les boutons';
L['Always Show Cursor'] = 'Toujours afficher le curseur';
L['Always show nameplate for soft enemy target.'] = 'Toujours afficher la plaque de nom pour la cible souple ennemie.';
L['Always show nameplate for soft friendly target.'] = 'Toujours afficher la plaque de nom pour la cible souple amicale.';
L['An action button in a group.'] = "Un bouton d'action dans un groupe.";
L['Analog Movement'] = 'Déplacement analogique';
L['Anchor'] = 'Ancre';
L['Anchor point of parent to pair with.'] = "Point d'ancrage du parent à apparier.";
L['Anchor point of the counter text on buttons.'] = "Point d'ancrage du texte de compteur sur les boutons.";
L['Anchor point of the hotkey icon on group buttons.'] = "Point d'ancrage de l'icône de raccourci sur les boutons de groupe.";
L['Anchor point of the hotkey text on buttons.'] = "Point d'ancrage du texte de raccourci sur les boutons.";
L['Anchor point of the macro text on buttons.'] = "Point d'ancrage du texte de macro sur les boutons.";
L['Anchor point to attach.'] = "Point d'ancrage auquel s'attacher.";
L['Appearance'] = 'Apparence';
L['Apply default settings to the current category or all settings.'] = 'Appliquer les paramètres par défaut à la catégorie actuelle ou à tous les paramètres.';
L['Arc Allowance'] = "Tolérance d'arc";
L['Are you sure you want to delete %s from %s?'] = 'Es-tu sûr de vouloir supprimer %s de %s ?';
L['Are you sure you want to overwrite %s with %s?'] = 'Es-tu sûr de vouloir écraser %s avec %s ?';
L['Are you sure you want to regenerate the keyboard dictionary? You will lose all custom phrases.'] = 'Es-tu sûr de vouloir régénérer le dictionnaire du clavier ? Tu perdras toutes les phrases personnalisées.';
L['Are you sure you want to reset all device profiles?'] = "Es-tu sûr de vouloir réinitialiser tous les profils d'appareil ?";
L['Are you sure you want to reset the keyboard grid layout?'] = 'Voulez-vous vraiment réinitialiser la disposition en grille du clavier ?';
L['Are you sure you want to reset the keyboard layout?'] = 'Es-tu sûr de vouloir réinitialiser la disposition du clavier ?';
L['Are you sure you want to reset your device profile?'] = "Es-tu sûr de vouloir réinitialiser ton profil d'appareil ?";
L['Are you sure you want to wipe the keyboard dictionary? It currently contains %d words.'] = 'Es-tu sûr de vouloir effacer le dictionnaire du clavier ? Il contient actuellement %d mots.';
L['Area where the interact key can find a suitable target.'] = "Zone où la touche d'interaction peut trouver une cible appropriée.";
L['Art'] = 'Illustration';
L['Artifact Power'] = 'Puissance d\'artefact';
L['Artwork flavor.'] = "Saveur d'artwork.";
L['Artwork for the interface.'] = "Artwork pour l'interface.";
L['Artwork style.'] = "Style d'artwork.";
L['Assign or clear bindings for this set.'] = 'Attribuer ou effacer les raccourcis pour ce jeu.';
L['Assist Mode'] = "Mode d'assistance";
L['Attach the enemy, friendly, aiming and reticle tooltips to the name plate of the unit, when it has one.'] = "Attache les infobulles ennemie, alliée, de visée et de réticule à la plaque de nom de l'unité, si elle en a une.";
L['Attach the interact tooltip to the name plate of the unit, when it has one.'] = "Attache l'infobulle d'interaction à la plaque de nom de l'unité, si elle en a une.";
L['Auto-adjusts your camera, allowing you to control movement with a single stick.'] = 'Ajuste automatiquement ta caméra, te permettant de contrôler le déplacement avec un seul stick.';
L['Auto-Sell Gear Level Limit'] = "Limite de niveau d'équipement pour vente automatique";
L['Auto-Sell Junk'] = 'Vendre automatiquement la camelote';
L['Auto-set target to match soft target.'] = 'Définir automatiquement la cible pour correspondre à la cible souple.';
L['Automatic Binding Backups'] = 'Sauvegardes automatiques des raccourcis';
L['Automatic Cursor Timeout'] = 'Délai automatique du curseur';
L['Automatically add tracked quest items and extra spells to main utility ring.'] = 'Ajouter automatiquement les objets de quête suivis et les sorts supplémentaires au menu radial utilitaire principal.';
L['Automatically backup your bindings when you change them, for import and export.'] = "Sauvegarder automatiquement tes raccourcis quand tu les modifies, pour l'importation et l'exportation.";
L['Automatically Bind Extra Items'] = 'Lier automatiquement les objets supplémentaires';
L['Automatically Control Cursor Pickups'] = 'Contrôler automatiquement les ramassages du curseur';
L['Automatically control cursor when picking up items.'] = "Contrôler automatiquement le curseur lors du ramassage d'objets.";
L['Automatically disabled if an inactive component is clicked from a macro.'] = 'Désactivé automatiquement si un composant inactif est cliqué depuis une macro.';
L['Automatically sell junk when interacting with a merchant.'] = "Vendre automatiquement la camelote lors de l'interaction avec un marchand.";
L['Axis Interpretation'] = "Interprétation d'axe";
L['Azerite'] = 'Azérite';
L['Bag controls on the toolbar.'] = "Commandes de sacs sur la barre d'outils.";
L['Bags'] = 'Sacs';
L['Balance'] = 'Équilibre';
L['Battery Level'] = 'Niveau de batterie';
L['Behavior'] = 'Comportement';
L['Bind Cursor Items'] = 'Lier les objets du curseur';
L['Binding Catch Timeframe'] = 'Fenêtre de capture de raccourci';
L['Blend Mode'] = 'Mode de fusion';
L['Blend mode of the artwork.'] = "Mode de fusion de l'artwork.";
L['Blizzard Bars'] = 'Barres Blizzard';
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
L['Border Vertex Color'] = 'Couleur de sommet de bordure';
L['Bottom Bar Text Format'] = 'Format du texte de la barre inférieure';
L['Bottom Bar Text Visibility'] = 'Visibilité du texte de la barre inférieure';
L['Breadth'] = 'Largeur';
L['Breadth of the divider.'] = 'Largeur du séparateur.';
L['Button %d'] = 'Bouton %d';
L['Button Set'] = 'Jeu de boutons';
L['Button that emulates '] = 'Bouton qui émule ';
L['Button that emulates the '] = 'Bouton qui émule la ';
L['Button to cancel or exit the quick menu.'] = 'Bouton pour annuler ou quitter le menu rapide.';
L['Button to handle cancel actions, such as exiting menus.'] = "Bouton pour gérer les actions d'annulation, telles que quitter les menus.";
L['Button to handle contextual actions, such as adding items to the utility ring.'] = "Bouton pour gérer les actions contextuelles, telles qu'ajouter des objets au menu radial utilitaire.";
L['Button to insert suggested word.'] = 'Bouton pour insérer le mot suggéré.';
L['Button to move the cursor down.'] = 'Bouton pour déplacer le curseur vers le bas.';
L['Button to move the cursor left.'] = 'Bouton pour déplacer le curseur vers la gauche.';
L['Button to move the cursor right.'] = 'Bouton pour déplacer le curseur vers la droite.';
L['Button to move the cursor up.'] = 'Bouton pour déplacer le curseur vers le haut.';
L['Button to replicate left click. This is the primary interface action.'] = "Bouton pour répliquer le clic gauche. C'est l'action principale d'interface.";
L['Button to replicate right click. This is the secondary interface action.'] = "Bouton pour répliquer le clic droit. C'est l'action secondaire d'interface.";
L['Button to select next suggested word.'] = 'Bouton pour sélectionner le mot suggéré suivant.';
L['Button to select previous suggested word.'] = 'Bouton pour sélectionner le mot suggéré précédent.';
L['Button to switch to the next keyboard layer.'] = 'Bouton pour passer à la couche de clavier suivante.';
L['Button to type the selected key.'] = 'Bouton pour saisir la touche sélectionnée.';
L['Button to use for combo hotkey 1.'] = 'Bouton à utiliser pour le combo raccourci 1.';
L['Button to use for combo hotkey 2.'] = 'Bouton à utiliser pour le combo raccourci 2.';
L['Button to use for combo hotkey 3.'] = 'Bouton à utiliser pour le combo raccourci 3.';
L['Button to use for combo hotkey 4.'] = 'Bouton à utiliser pour le combo raccourci 4.';
L['Button to use for combo hotkey 5.'] = 'Bouton à utiliser pour le combo raccourci 5.';
L['Button to use for combo hotkey 6.'] = 'Bouton à utiliser pour le combo raccourci 6.';
L['Button to use for combo hotkey 7.'] = 'Bouton à utiliser pour le combo raccourci 7.';
L['Button to use for combo hotkey 8.'] = 'Bouton à utiliser pour le combo raccourci 8.';
L['Button to use to erase characters.'] = 'Bouton à utiliser pour effacer des caractères.';
L['Button to use to move the cursor leftwards.'] = 'Bouton à utiliser pour déplacer le curseur vers la gauche.';
L['Button to use to move the cursor rightwards.'] = 'Bouton à utiliser pour déplacer le curseur vers la droite.';
L['Button to use to trigger the enter command.'] = 'Bouton à utiliser pour déclencher la commande Entrée.';
L['Button to use to trigger the escape command.'] = 'Bouton à utiliser pour déclencher la commande Échap.';
L['Button to use to trigger the space command.'] = 'Bouton à utiliser pour déclencher la commande Espace.';
L['Button used to close a ring without using anything. The game menu key also closes the ring.'] = 'Bouton qui ferme un anneau sans rien utiliser. La touche du menu du jeu ferme aussi l\'anneau.';
L['Button used to confirm a selected item from a ring.'] = 'Bouton utilisé pour confirmer un objet sélectionné depuis un menu radial.';
L['Button used to remove a selected item from an editable ring.'] = "Bouton utilisé pour retirer un objet sélectionné d'un menu radial éditable.";
L['Button |cFF00FFFF%s|r'] = 'Bouton |cFF00FFFF%s|r';
L['Buttons'] = 'Boutons';
L['Buttons in the cluster bar.'] = 'Boutons dans la barre cluster.';
L['Buttons in the group.'] = 'Boutons dans le groupe.';
L['By default, shows modifiers on mouseover and on cooldown.'] = 'Par défaut, affiche les modificateurs au survol et en temps de recharge.';
L['Cable in hand: %s. Drop it on a bar to plug it in.'] = 'Câble en main : %s. Déposez-le sur une barre pour le brancher.';
L['Camera 2D Deadzone'] = 'Zone morte 2D de caméra';
L['Camera Look'] = 'Regard caméra';
L['Camera Look is a temporary turn of the camera based on the current analog input.'] = "Le regard caméra est une rotation temporaire de la caméra basée sur l'entrée analogique actuelle.";
L['Camera Pitch Axis'] = 'Axe de tangage caméra';
L['Camera Pitch Speed'] = 'Vitesse de tangage caméra';
L['Camera Pitch-Only Deadzone'] = 'Zone morte tangage uniquement caméra';
L['Camera speed for pitch - moving up/down.'] = 'Vitesse de caméra pour le tangage – haut/bas.';
L['Camera speed for yaw - turning left/right.'] = 'Vitesse de caméra pour le lacet – tourner gauche/droite.';
L['Camera Yaw Axis'] = 'Axe de lacet caméra';
L['Camera Yaw Speed'] = 'Vitesse de lacet caméra';
L['Camera Yaw-Only Deadzone'] = 'Zone morte lacet uniquement caméra';
L['Cancel Button'] = 'Bouton Annuler';
L['Cannot open configuration menu in combat.'] = "Impossible d'ouvrir le menu de configuration en combat.";
L['Cannot swap bags in combat.'] = 'Impossible de changer de sac en combat.';
L['Casting Bar'] = "Barre d'incantation";
L['Casting this spell without an assistable target opens the ring to pick the target.'] = 'Lancer ce sort sans cible assistable ouvre le menu radial pour choisir la cible.';
L['Center Gap'] = 'Écart central';
L['Center gap, as fraction of overall crosshair size.'] = 'Écart central, en fraction de la taille globale du réticule.';
L['Change before touchpad moves the cursor.'] = 'Seuil avant que le pavé tactile ne déplace le curseur.';
L['Change bluetooth state for active device.'] = "Changer l'état Bluetooth pour l'appareil actif.";
L['Change or print a value from the active device configuration.'] = "Changer ou afficher une valeur depuis la configuration d'appareil active.";
L['Character Specific'] = 'Spécifique au personnage';
L['Charging'] = 'En charge';
L['Choose'] = 'Choisir';
L['Choose a negative value to invert the axis.'] = "Choisis une valeur négative pour inverser l'axe.";
L['Choose what the bottom or only watch bar text displays.'] = "Choisit ce qu'affiche le texte de la barre de surveillance inférieure ou unique.";
L['Choose what the top watch bar text displays.'] = "Choisit ce qu'affiche le texte de la barre de surveillance supérieure.";
L['Choose when to show text on the bottom or only watch bar.'] = 'Choisit quand afficher le texte sur la barre de surveillance inférieure ou unique.';
L['Choose when to show text on the top watch bar.'] = 'Choisit quand afficher le texte sur la barre de surveillance supérieure.';
L['Class Bar'] = 'Barre de classe';
L['Class Colored Health'] = 'Santé aux couleurs de classe';
L['Clear all items from this set.'] = 'Effacer tous les objets de ce jeu.';
L['Clear Binding'] = 'Effacer le raccourci';
L['Clear configured gamepad bindings and reload interface.'] = "Effacer les raccourcis manette configurés et recharger l'interface.";
L['Clear Focus Deadzone'] = "Zone morte d'effacement de focus";
L['Clear Focus Mode'] = "Mode d'effacement de focus";
L['Clear Focus Time'] = "Temps d'effacement de focus";
L['Clear Slot'] = "Effacer l'emplacement";
L['Clear slot or binding'] = "Effacer l'emplacement ou le raccourci";
L['Click here to reset your device profile.'] = "Clique ici pour réinitialiser ton profil d'appareil.";
L['Click on Down'] = "Clic à l'appui";
L['Click Override Button'] = 'Bouton de remplacement de clic';
L['Click Override Condition'] = 'Condition de remplacement de clic';
L['Click to close.'] = 'Cliquer pour fermer.';
L['Click to equip this bag in the slot.'] = "Cliquer pour équiper ce sac dans l'emplacement.";
L['Click to open.'] = 'Cliquer pour ouvrir.';
L['Cluster Action Bar'] = "Barre d'action cluster";
L['Cluster Handle'] = 'Poignée cluster';
L['Cluster Modifier Toggle'] = 'Bascule de modificateur cluster';
L['Clusters'] = 'Clusters';
L['Color'] = 'Couleur';
L['Color accent of radial menu items.'] = 'Accent de couleur des éléments de menu radial.';
L['Color and opacity of the empty portion of the watch bars.'] = 'Couleur et opacité de la partie vide des barres de suivi.';
L['Color of a partially selected slice.'] = "Couleur d'une tranche partiellement sélectionnée.";
L['Color of the active slice.'] = 'Couleur de la tranche active.';
L['Color of the cooldown swipe effect on buttons.'] = "Couleur de l'effet de balayage de temps de recharge sur les boutons.";
L['Color of the counter text on buttons.'] = 'Couleur du texte de compteur sur les boutons.';
L['Color of the divider.'] = 'Couleur du séparateur.';
L['Color of the hotkey text on buttons.'] = 'Couleur du texte de raccourci sur les boutons.';
L['Color of the macro text on buttons.'] = 'Couleur du texte de macro sur les boutons.';
L['Color of the main XP bar.'] = "Couleur de la barre d'XP principale.";
L['Color of the mana indicator on buttons.'] = "Couleur de l'indicateur de mana sur les boutons.";
L['Color of the range indicator on buttons.'] = "Couleur de l'indicateur de portée sur les boutons.";
L['Color of the reticle and the aim indicator.'] = "Couleur du viseur et de l'indicateur de visée.";
L['Color of the sticky selection slice.'] = 'Couleur de la tranche de sélection collante.';
L['Color of the vertices on the border of buttons.'] = 'Couleur des sommets sur la bordure des boutons.';
L['Color the health bars in the target ring by class.'] = 'Colore les barres de santé du menu radial de cible selon la classe.';
L['Color tint for combo hotkey 1.'] = 'Teinte de couleur pour le combo raccourci 1.';
L['Color tint for combo hotkey 2.'] = 'Teinte de couleur pour le combo raccourci 2.';
L['Color tint for combo hotkey 3.'] = 'Teinte de couleur pour le combo raccourci 3.';
L['Color tint for combo hotkey 4.'] = 'Teinte de couleur pour le combo raccourci 4.';
L['Color tint for combo hotkey 5.'] = 'Teinte de couleur pour le combo raccourci 5.';
L['Color tint for combo hotkey 6.'] = 'Teinte de couleur pour le combo raccourci 6.';
L['Color tint for combo hotkey 7.'] = 'Teinte de couleur pour le combo raccourci 7.';
L['Color tint for combo hotkey 8.'] = 'Teinte de couleur pour le combo raccourci 8.';
L['Colors are written as AARRGGBB in hexadecimal.'] = 'Les couleurs sont écrites en hexadécimal au format AARRGGBB.';
L['Combat bar'] = 'Barre de combat';
L['Combination to show, written with the same shorthand as a modifier driver.'] = "Combinaison à afficher, écrite avec la même notation abrégée qu'un pilote de modificateur.";
L['Combine with '] = 'Combiner avec ';
L['Combine with use on demand for full cursor control.'] = 'Combine avec « utilisation à la demande » pour un contrôle complet du curseur.';
L['Combined Input Overlap Time'] = "Temps de chevauchement d'entrée combinée";
L['Combo Button 1'] = 'Bouton combo 1';
L['Combo Button 2'] = 'Bouton combo 2';
L['Combo Button 3'] = 'Bouton combo 3';
L['Combo Button 4'] = 'Bouton combo 4';
L['Combo Button 5'] = 'Bouton combo 5';
L['Combo Button 6'] = 'Bouton combo 6';
L['Combo Button 7'] = 'Bouton combo 7';
L['Combo Button 8'] = 'Bouton combo 8';
L['Combo Color 1'] = 'Couleur combo 1';
L['Combo Color 2'] = 'Couleur combo 2';
L['Combo Color 3'] = 'Couleur combo 3';
L['Combo Color 4'] = 'Couleur combo 4';
L['Combo Color 5'] = 'Couleur combo 5';
L['Combo Color 6'] = 'Couleur combo 6';
L['Combo Color 7'] = 'Couleur combo 7';
L['Combo Color 8'] = 'Couleur combo 8';
L['Command Modifier'] = 'Modificateur de commande';
L['Command the key runs instead of typing text.'] = 'Commande exécutée par la touche au lieu de saisir du texte.';
L['Common'] = 'Courantes';
L['Configure the casting bar.'] = "Configurer la barre d'incantation.";
L['Configure the class related bar.'] = 'Configurer la barre liée à la classe.';
L['Connect your controller.'] = 'Connecte ta manette.';
L['Connected device(s):'] = 'Appareil(s) connecté(s) :';
L['ConsolePort'] = 'ConsolePort';
L['ConsolePort_Menu'] = 'ConsolePort_Menu';
L['Context Button'] = 'Bouton contextuel';
L['Controls the cutoff range where an interactable target or object can be found.'] = 'Contrôle la portée limite où une cible ou un objet interactif peut être trouvé.';
L['Controls when your character starts running. Expressed as a fraction of your total movement stick radius.'] = 'Contrôle quand ton personnage commence à courir. Exprimé en fraction du rayon total de ton stick de déplacement.';
L['Copy'] = 'Copier';
L['Copy %s from %s:'] = 'Copier %s depuis %s :';
L['Copy this element to a new name.'] = 'Copier cet élément sous un nouveau nom.';
L['Correlation between stick position and pie selection.'] = 'Corrélation entre la position du stick et la sélection en tarte.';
L['Could not identify the macro in action slot %d; it will be left out of the export.'] = "Impossible d'identifier la macro de l'emplacement d'action %d ; elle sera exclue de l'export.";
L['Create Binding Preset'] = 'Créer un préréglage de raccourci';
L['Critical'] = 'Critique';
L['Critical, Low, Medium, High, Wired/Charging, or Unknown/Disconnected.'] = 'Critique, Faible, Moyen, Élevé, Filaire/En charge, ou Inconnu/Déconnecté.';
L['Crossbar: Minimal'] = 'Crossbar : Minimal';
L['Crossbar: Triggers'] = 'Crossbar : Gâchettes';
L['Crossbar: Triple'] = 'Crossbar : Triple';
L['Crosshair'] = 'Réticule';
L['Crosshair: four lines around a gap. Reticle: a small dot.'] = "Réticule en croix : quatre traits autour d'un espace. Viseur : un petit point.";
L['Ctrl held'] = 'Ctrl maintenu';
L['Current/Max'] = 'Actuel/Max';
L['Cursor Acceleration'] = 'Accélération du curseur';
L['Cursor acceleration for touchpad control.'] = 'Accélération du curseur pour le contrôle par pavé tactile.';
L['Cursor appears on demand, instead of in response to a panel showing up.'] = "Le curseur apparaît à la demande, au lieu de répondre à l'apparition d'un panneau.";
L['Cursor hides when you start moving, if free of obstacles.'] = "Le curseur se cache quand tu commences à te déplacer, s'il n'y a pas d'obstacles.";
L['Cursor Max Speed'] = 'Vitesse maximale du curseur';
L['Cursor Move Threshold'] = 'Seuil de déplacement du curseur';
L['Cursor Speed'] = 'Vitesse du curseur';
L['Cursor speed for touchpad control.'] = 'Vitesse du curseur pour le contrôle par pavé tactile.';
L['Cursor Start Speed'] = 'Vitesse de départ du curseur';
L['Custom %d-%d'] = 'Personnalisé %d-%d';
L['Custom color to use for the touchpad LED.'] = 'Couleur personnalisée à utiliser pour la LED du pavé tactile.';
L['Custom condition'] = 'Condition personnalisée';
L['Cyan'] = 'Cyan';
L['Deadzone for simple point-to-select rings.'] = 'Zone morte pour les menus radiaux simples point-à-sélectionner.';
L['Deadzone to clear focus after intercepting stick input.'] = "Zone morte pour effacer le focus après interception de l'entrée de stick.";
L['Decrease'] = 'Diminuer';
L['Decrease lightness'] = 'Diminuer la luminosité';
L['Decrease opacity'] = "Diminuer l'opacité";
L['Default Action'] = 'Action par défaut';
L['Default to '] = 'Par défaut sur ';
L['Delay before reactivating interface cursor after leaving combat, in seconds.'] = "Délai avant la réactivation du curseur d'interface après être sorti de combat, en secondes.";
L['Delay before starting to adjust angle when camera control is idle, in seconds.'] = "Délai avant le début de l'ajustement de l'angle lorsque le contrôle de la caméra est inactif, en secondes.";
L['Delay is doubled if you are dead.'] = 'Le délai est doublé si tu es mort.';
L['Delay until a movement is repeated, when holding down a direction, in seconds.'] = "Délai avant qu'un mouvement ne soit répété, lors du maintien d'une direction, en secondes.";
L['Delay until the first movement is repeated, when holding down a direction, in seconds.'] = "Délai avant que le premier mouvement ne soit répété, lors du maintien d'une direction, en secondes.";
L['Delete Key'] = 'Supprimer la touche';
L['Delete Layer'] = 'Supprimer la couche';
L['Delete layer %s?'] = 'Supprimer la couche %s ?';
L['Delete Row'] = 'Supprimer la ligne';
L['Delete the row holding the selected key?'] = 'Supprimer la ligne contenant la touche sélectionnée ?';
L['Delete the selected key?'] = 'Supprimer la touche sélectionnée ?';
L['Delete this element.'] = 'Supprimer cet élément.';
L['Depth'] = 'Profondeur';
L['Depth of the divider.'] = 'Profondeur du séparateur.';
L['Designed for the directional pad followed by face buttons.'] = 'Conçu pour la croix directionnelle suivie des boutons de façade.';
L['Designed for the directional pad without a modifier.'] = 'Conçu pour la croix directionnelle sans modificateur.';
L['Detected %d out of 8 possible sensors.'] = '%d capteurs détectés sur 8 possibles.';
L['Detected %d valid button(s).'] = '%d bouton(s) valide(s) détecté(s).';
L['Device Information'] = "Informations sur l'appareil";
L['Device Mappings'] = "Mappages d'appareil";
L['Device Profiles'] = "Profils d'appareil";
L['Device Selection'] = "Sélection d'appareil";
L['Device Settings'] = "Paramètres d'appareil";
L['Diamond Grid'] = 'Grille en losange';
L['Dictionary Match Alphabet'] = 'Alphabet de correspondance de dictionnaire';
L['Dictionary Match Pattern'] = 'Motif de correspondance de dictionnaire';
L['Direction'] = 'Direction';
L['Direction for flyout buttons, such as portals, poisons, and pet utilities.'] = "Direction pour les boutons d'évent, tels que les portails, les poisons et les utilitaires de familier.";
L['Direction of the button cluster.'] = 'Direction du cluster de boutons.';
L['Disable Drag and Drop'] = 'Désactiver le glisser-déposer';
L['Disable dragging and dropping abilities on action bars.'] = "Désactiver le glisser-déposer des capacités sur les barres d'action.";
L['Disable free-roaming mouse cursor when you jump.'] = 'Désactiver le curseur de souris en mouvement libre quand tu sautes.';
L['Disable free-roaming mouse cursor when you use your sticks.'] = 'Désactiver le curseur de souris en mouvement libre quand tu utilises tes sticks.';
L['Disable Hotkey Rendering'] = 'Désactiver le rendu des raccourcis';
L['Disable if your mouse cursor is invisible.'] = 'Désactive si ton curseur de souris est invisible.';
L['Disable repeated cursor movements - each click will only move the cursor once.'] = "Désactiver les déplacements répétés du curseur – chaque clic ne déplacera le curseur qu'une fois.";
L['Disable Repeated Movement'] = 'Désactiver le déplacement répété';
L['Disable to use discrete legacy movement controls.'] = 'Désactive pour utiliser les commandes de déplacement héritées discrètes.';
L['Disable Wrapping'] = 'Désactiver le bouclage';
L['Disables customization to hotkeys on regular action bars.'] = "Désactive la personnalisation des raccourcis sur les barres d'action régulières.";
L['Disabling this may cause worse performance with many panels open.'] = 'Désactiver ceci peut entraîner de moins bonnes performances avec de nombreux panneaux ouverts.';
L['Disconnected'] = 'Déconnecté';
L['Discord'] = 'Discord';
L['Disenchant'] = 'Désenchanter';
L['Display icon next to the power level for the current active gamepad.'] = "Afficher l'icône à côté du niveau de batterie pour la manette active actuelle.";
L['Display power level for the current active gamepad.'] = 'Afficher le niveau de batterie pour la manette active actuelle.';
L['Display power level status text for the current active gamepad.'] = "Afficher le texte d'état du niveau de batterie pour la manette active actuelle.";
L['Display the action bar grid when picking up a spell on the cursor.'] = "Afficher la grille de la barre d'action lors du ramassage d'un sort sur le curseur.";
L['Displays a briefing for newly acquired abilities.'] = 'Affiche un briefing pour les capacités nouvellement acquises.';
L['Divider'] = 'Séparateur';
L['Do you want to load settings for %s?'] = 'Veux-tu charger les paramètres pour %s ?';
L['Does not affect actual ability to interact with the target, which may have a different range.'] = "N'affecte pas la capacité réelle à interagir avec la cible, qui peut avoir une portée différente.";
L['Donate via PayPal'] = 'Faire un don via PayPal';
L['Dot Size'] = 'Taille du point';
L['Double Tap Modifier'] = 'Modificateur de double-tap';
L['Double Tap Timeframe'] = 'Fenêtre de temps de double-tap';
L['Doubled Bar'] = 'Barre doublée';
L['Drag the cable to another bar, or left click to pick it up.'] = 'Faites glisser le câble vers une autre barre, ou cliquez gauche pour le prendre.';
L['Drag the name to change the order. The first rule that applies wins.'] = "Faites glisser le nom pour changer l'ordre. La première règle qui s'applique l'emporte.";
L['Dynamic Pitch'] = 'Tangage dynamique';
L['Dynamic will use the button set that does not conflict with your '] = "« Dynamique » utilisera le jeu de boutons qui n'entre pas en conflit avec ton ";
L['E.g. '] = 'P. ex. ';
L['Edit Binding'] = 'Modifier le raccourci';
L['Edit Mode'] = 'Mode édition';
L['Edit Slot'] = "Modifier l'emplacement";
L['Every layer needs at least one key.'] = "Chaque couche a besoin d'au moins une touche.";
L['Export action bar paging'] = "Exporter la pagination des barres d'actions";
L['Filled by the game'] = 'Remplie par le jeu';
L['First slot of the new target. It covers %d slots from there.'] = 'Premier emplacement de la nouvelle cible. Elle couvre %d emplacements à partir de là.';
L['Flying'] = 'En vol';
L['Friendly target'] = 'Cible amicale';
L['Gamepad Bar %d'] = 'Barre de manette %d';
L['Gamepad Bars'] = 'Barres de manette';
L['Gamepad Extra Bars'] = 'Barres de manette supplémentaires';
L['Gap'] = 'Espace';
L['Grid Position'] = 'Position de la grille';
L['Gyro Scale'] = 'Échelle du gyroscope';
L['Has bindings'] = 'A des raccourcis';
L['Height of the key in rows.'] = 'Hauteur de la touche en lignes.';
L['Help'] = 'Aide';
L['Hostile target'] = 'Cible hostile';
L['How far the gyro pointer travels for a given tilt.'] = 'Distance parcourue par le pointeur gyroscopique pour une inclinaison donnée.';
L['In a group'] = 'En groupe';
L['In combat'] = 'En combat';
L['Include the current action bar paging in the preset data.'] = "Inclure la pagination actuelle des barres d'actions dans les données du préréglage.";
L['Indoors'] = 'En intérieur';
L['Key'] = 'Touche';
L['Key %s failed: %s'] = 'La touche %s a échoué : %s';
L['Key %s has nothing to pick from right now.'] = "La touche %s n'a rien à proposer pour le moment.";
L['Keyboard Bars'] = 'Barres du clavier';
L['Keyboard Grid Layout'] = 'Disposition en grille du clavier';
L['Keyboard grid layout has been updated.'] = 'La disposition en grille du clavier a été mise à jour.';
L['Keyboard Labels'] = 'Libellés du clavier';
L['Keyboard Layout'] = 'Disposition du clavier';
L['Keyboard Radial Layout'] = 'Disposition radiale du clavier';
L['Label'] = 'Libellé';
L['Layer'] = 'Couche';
L['Layer: %s'] = 'Couche : %s';
L['Layers'] = 'Couches';
L['Macro condition, without brackets. Example: combat,harm'] = 'Condition de macro, sans crochets. Exemple : combat,harm';
L['Modifier States'] = 'États des modificateurs';
L['Mounted'] = 'Sur une monture';
L['Name of the layer, shown on keys that switch to it.'] = 'Nom de la couche, affiché sur les touches qui y basculent.';
L['Next Layer'] = 'Couche suivante';
L['Out of combat'] = 'Hors combat';
L['Outdoors'] = 'En extérieur';
L['Override bar'] = 'Barre de remplacement';
L['Page of %s'] = 'Page de %s';
L['Pick a condition on the empty jack of a bar, then click the bar to plug into. Drag a cable to move it, drag the name of a rule to change the order, and right click a jack to remove the rule.'] = "Choisissez une condition sur la prise vide d'une barre, puis cliquez sur la barre à brancher. Faites glisser un câble pour le déplacer, faites glisser le nom d'une règle pour changer l'ordre, et cliquez droit sur une prise pour retirer la règle.";
L['Pick when this bar shows another bar, then pick that bar.'] = 'Choisissez quand cette barre affiche une autre barre, puis choisissez cette barre.';
L['Pointer'] = 'Pointeur';
L['Possess bar'] = 'Barre de possession';
L['Quick Bar %d'] = 'Barre rapide %d';
L['Quick Bars'] = 'Barres rapides';
L['Radial'] = 'Radial';
L['Remove %s and every rule that pages to it?'] = 'Retirer %s et toutes les règles qui y renvoient ?';
L['Remove every paging rule of %s?'] = 'Retirer toutes les règles de pagination de %s ?';
L['Remove the rule %s from %s?'] = 'Retirer la règle %s de %s ?';
L['Reset'] = 'Réinitialiser';
L['Reset action bar paging to the defaults? Every paging rule you made is removed.'] = "Réinitialiser la pagination des barres d'actions aux valeurs par défaut ? Toutes les règles de pagination que vous avez créées sont retirées.";
L['Reset the keyboard to the default layout. Nothing is written until you save.'] = "Réinitialise le clavier à la disposition par défaut. Rien n'est enregistré avant la sauvegarde.";
L['Reset the keyboard to the default layout?'] = 'Réinitialiser le clavier à la disposition par défaut ?';
L['Restore Default'] = 'Restaurer la valeur par défaut';
L['Right click to remove the rule.'] = 'Clic droit pour retirer la règle.';
L['Save the layouts and close the editor.'] = "Enregistre les dispositions et ferme l'éditeur.";
L['Screen position of the grid keyboard. Drag the keyboard frame by its border to move it.'] = "Position à l'écran du clavier en grille. Faites glisser le cadre du clavier par sa bordure pour le déplacer.";
L['Select a free bar to give it bindings and paging rules.'] = 'Sélectionnez une barre libre pour lui donner des raccourcis et des règles de pagination.';
L['Several bars page to this bar. Bindings are set on those bars.'] = 'Plusieurs barres renvoient à cette barre. Les raccourcis se définissent sur ces barres.';
L['Shift held'] = 'Maj maintenu';
L['Slots %s'] = 'Emplacements %s';
L['Set %d'] = 'Ensemble %d';
L['Slots %s, set %d'] = 'Emplacements %s, ensemble %d';
L['Stance/Form %d'] = 'Posture/Forme %d';
L['Stances and Forms'] = 'Postures et formes';
L['Stealth bar'] = 'Barre de camouflage';
L['Stealthed'] = 'Camouflé';
L['Sticks'] = 'Sticks';
L['Swimming'] = 'En nage';
L['Temporary shapeshift'] = 'Changement de forme temporaire';
L['The game blocked that input here. Your text was kept.'] = 'Le jeu a bloqué cette saisie ici. Votre texte a été conservé.';
L['Type Key'] = 'Saisir la touche';
L['What the binding does when no hotkey prompt is selected.'] = 'Ce que fait l\'assignation quand aucune touche rapide n\'est sélectionnée.';
L['empty'] = 'vide';
L['Emulate '] = 'Émuler ';
L['Emulate P1 '] = 'Émuler P1 ';
L['Emulate P2 '] = 'Émuler P2 ';
L['Emulate P3 '] = 'Émuler P3 ';
L['Emulate P4 '] = 'Émuler P4 ';
L['Enable'] = 'Activer';
L['Enable all modifier states for the cluster, including unmapped modifiers.'] = 'Activer tous les états de modificateur pour le cluster, y compris les modificateurs non assignés.';
L['Enable Animation'] = "Activer l'animation";
L['Enable casting bar ownership.'] = "Activer la propriété de la barre d'incantation.";
L['Enable class bar ownership.'] = 'Activer la propriété de la barre de classe.';
L['Enable Cooldown Numbers'] = 'Activer les nombres de temps de recharge';
L['Enable Group Loot'] = 'Activer le butin de groupe';
L['Enable Interact Key'] = "Activer la touche d'interaction";
L['Enable interact key to interact with objects and creatures in the game world.'] = "Activer la touche d'interaction pour interagir avec les objets et les créatures du monde du jeu.";
L['Enable Lazy Loading'] = 'Activer le chargement différé';
L['Enable Mouse Handling'] = 'Activer la gestion de la souris';
L['Enable Player Interact'] = "Activer l'interaction avec le joueur";
L['Enable Popups'] = 'Activer les popups';
L['Enable separate strafe angle threshold for when your character is in the air.'] = "Activer un seuil d'angle de pas chassé distinct quand ton personnage est dans les airs.";
L['Enable Sound'] = 'Activer le son';
L['Enable Strafe Angle (Jump)'] = "Activer l'angle de pas chassé (saut)";
L['Enable Tint'] = 'Activer la teinte';
L['Enable touch tap to press touchpad buttons.'] = 'Activer le tap tactile pour appuyer sur les boutons du pavé tactile.';
L['Enable Touchpad Cursor'] = 'Activer le curseur du pavé tactile';
L['Enable Vehicle'] = 'Activer le véhicule';
L['Enable Watch Bars'] = 'Activer les barres de surveillance';
L['Enemy Soft Targeting'] = 'Ciblage souple ennemi';
L['Enter'] = 'Entrée';
L['Equippable items of poor quality will not be sold while your character is below this level.'] = 'Les objets équipables de mauvaise qualité ne seront pas vendus tant que ton personnage est en dessous de ce niveau.';
L['Erase'] = 'Effacer';
L['Escape'] = 'Échap';
L['Every element type in one layout, for testing.'] = "Chaque type d'élément dans une seule disposition, pour les tests.";
L['Exit the vehicle you are currently controlling.'] = 'Quitter le véhicule que tu contrôles actuellement.';
L['Exit Vehicle'] = 'Quitter le véhicule';
L['Export'] = 'Exporter';
L['Export %s to a string:'] = 'Exporter %s vers une chaîne :';
L['Export action page logic'] = "Exporter la logique de page d'action";
L['Export All'] = 'Tout exporter';
L['Export all your custom presets to a string that can be shared with others.'] = "Exporter tous tes préréglages personnalisés vers une chaîne pouvant être partagée avec d'autres.";
L['Export current options'] = 'Exporter les options actuelles';
L['Export serialized settings for sharing or backup.'] = 'Exporter les paramètres sérialisés pour le partage ou la sauvegarde.';
L['Export this preset to a string that can be shared with others.'] = "Exporter ce préréglage vers une chaîne pouvant être partagée avec d'autres.";
L['Expressed in milliseconds. Pressing any combination of modifier and button will cancel the effect.'] = "Exprimé en millisecondes. Appuyer sur n'importe quelle combinaison de modificateur et de bouton annulera l'effet.";
L['Fade Buttons'] = 'Estomper les boutons';
L['Fade out the pet ring when not moused over.'] = "Estomper le menu radial du familier lorsqu'il n'est pas survolé.";
L['Fade out the watch bars when not mousing over the toolbar.'] = "Estomper les barres de surveillance lorsque la barre d'outils n'est pas survolée.";
L['Fade Watch Bars'] = 'Estomper les barres de surveillance';
L['Features'] = 'Fonctionnalités';
L['File'] = 'Fichier';
L['Filter Condition'] = 'Condition de filtre';
L['Filter condition to find raid cursor frames, as a boolean expression in Lua.'] = "Condition de filtre pour trouver les cadres du curseur de raid, sous forme d'expression booléenne en Lua.";
L['Flavor'] = 'Saveur';
L['Flyout Direction'] = "Direction d'évent";
L['FOAS Adjust Delay'] = "Délai d'ajustement FOAS";
L['FOAS Adjust Ease In'] = 'Entrée progressive FOAS';
L['Follow Layer'] = 'Suivre la couche';
L['Follow On A Stick (FOAS)'] = 'Follow On A Stick (FOAS)';
L['Font Flags'] = 'Drapeaux de police';
L['Font flags of the counter text on buttons.'] = 'Drapeaux de police du texte de compteur sur les boutons.';
L['Font flags of the hotkey text on buttons.'] = 'Drapeaux de police du texte de raccourci sur les boutons.';
L['Font flags of the macro text on buttons.'] = 'Drapeaux de police du texte de macro sur les boutons.';
L['Font Size'] = 'Taille de police';
L['Font size of the counter text on buttons.'] = 'Taille de police du texte de compteur sur les boutons.';
L['Font size of the hotkey text on buttons.'] = 'Taille de police du texte de raccourci sur les boutons.';
L['Font size of the macro text on buttons.'] = 'Taille de police du texte de macro sur les boutons.';
L['Font size of the ring slice buttons.'] = 'Taille de police des boutons de tranche du menu radial.';
L['for this character only'] = 'pour ce personnage uniquement';
L['Force Hard Target'] = 'Forcer la cible dure';
L['Form %d'] = 'Forme %d';
L['Format'] = 'Format';
L['Frame level of the element.'] = "Niveau de cadre de l'élément.";
L['Frame Level Offset'] = 'Décalage du niveau de cadre';
L['Frame level offset of the hotkey prompt, relative to the unit frame.'] = "Décalage du niveau de cadre de l'invite de raccourci, relatif au cadre d'unité.";
L['Frame Scan Containers'] = "Conteneurs d'analyse des cadres";
L['Frame strata of the element.'] = "Strate de cadre de l'élément.";
L['Free Cursor Timein'] = 'Apparition du curseur libre';
L['Frees your mouse cursor when used, if the cursor is currently center-fixed or hidden.'] = "Libère ton curseur de souris lorsqu'utilisé, si le curseur est actuellement fixé au centre ou caché.";
L['Friend Soft Targeting'] = 'Ciblage souple ami';
L['Friendly Players Only'] = 'Joueurs amicaux uniquement';
L['Full State Modifier'] = "Modificateur d'état complet";
L['Gallery'] = 'Galerie';
L['Game Menu'] = 'Menu du jeu';
L['Global color of the tint effect on the toolbar and dividers.'] = "Couleur globale de l'effet de teinte sur la barre d'outils et les séparateurs.";
L['Global Scale'] = 'Échelle globale';
L['Global Visibility'] = 'Visibilité globale';
L['Glyph'] = 'Glyphe';
L['Green'] = 'Vert';
L['Grid'] = 'Grille';
L['Ground Targeting Cursor'] = 'Curseur de ciblage au sol';
L['Ground targeting means anything you place on the ground.'] = 'Le ciblage au sol désigne tout ce que tu places au sol.';
L['Ground Tilt'] = 'Inclinaison du sol';
L['Ground-targeted spells use the free cursor instead of the center-fixed reticle.'] = 'Les sorts ciblés au sol utilisent le curseur libre au lieu du viseur fixé au centre.';
L['Group buttons by modifier in a diamond layout.'] = 'Grouper les boutons par modificateur en disposition en losange.';
L['Group buttons by modifier in a grid layout.'] = 'Grouper les boutons par modificateur en disposition en grille.';
L['Group buttons for left and right triggers, with modifier swapping.'] = 'Grouper les boutons pour les gâchettes gauche et droite, avec basculement de modificateur.';
L['Group buttons in a single crossbar layout, with modifier swapping.'] = 'Grouper les boutons dans une seule disposition crossbar, avec basculement de modificateur.';
L['Group buttons in three layouts, with modifier swapping.'] = 'Grouper les boutons en trois dispositions, avec basculement de modificateur.';
L['Groups'] = 'Groupes';
L['Guide'] = 'Guide';
L['Height'] = 'Hauteur';
L['Height of the artwork.'] = "Hauteur de l'artwork.";
L['Height of the cluster bar.'] = 'Hauteur de la barre cluster.';
L['Height of the crosshair, in scaled pixel units.'] = "Hauteur du réticule, en unités de pixels mises à l'échelle.";
L['Height of the group.'] = 'Hauteur du groupe.';
L['Hidden'] = 'Masqué';
L['Hide'] = 'Masquer';
L['Hide Action Bar 2'] = 'Masquer la barre d\'action 2';
L['Hide Action Bar 3'] = 'Masquer la barre d\'action 3';
L['Hide Action Bar 4'] = 'Masquer la barre d\'action 4';
L['Hide Action Bar 5'] = 'Masquer la barre d\'action 5';
L['Hide Action Bar 6'] = 'Masquer la barre d\'action 6';
L['Hide Action Bar 7'] = 'Masquer la barre d\'action 7';
L['Hide Action Bar 8'] = 'Masquer la barre d\'action 8';
L['Hide Blizzard\'s action bar 2 instead of leaving it on screen next to the gamepad bars.'] = 'Masque la barre d\'action 2 de Blizzard au lieu de la laisser à l\'écran à côté des barres de manette.';
L['Hide Blizzard\'s action bar 3 instead of leaving it on screen next to the gamepad bars.'] = 'Masque la barre d\'action 3 de Blizzard au lieu de la laisser à l\'écran à côté des barres de manette.';
L['Hide Blizzard\'s action bar 4 instead of leaving it on screen next to the gamepad bars.'] = 'Masque la barre d\'action 4 de Blizzard au lieu de la laisser à l\'écran à côté des barres de manette.';
L['Hide Blizzard\'s action bar 5 instead of leaving it on screen next to the gamepad bars.'] = 'Masque la barre d\'action 5 de Blizzard au lieu de la laisser à l\'écran à côté des barres de manette.';
L['Hide Blizzard\'s action bar 6 instead of leaving it on screen next to the gamepad bars.'] = 'Masque la barre d\'action 6 de Blizzard au lieu de la laisser à l\'écran à côté des barres de manette.';
L['Hide Blizzard\'s action bar 7 instead of leaving it on screen next to the gamepad bars.'] = 'Masque la barre d\'action 7 de Blizzard au lieu de la laisser à l\'écran à côté des barres de manette.';
L['Hide Blizzard\'s action bar 8 instead of leaving it on screen next to the gamepad bars.'] = 'Masque la barre d\'action 8 de Blizzard au lieu de la laisser à l\'écran à côté des barres de manette.';
L['Hide Cursor on Jump'] = 'Masquer le curseur au saut';
L['Hide Cursor On Movement'] = 'Masquer le curseur en mouvement';
L['Hide Cursor on Stick Input'] = "Masquer le curseur à l'entrée de stick";
L['Hide Flyout Buttons'] = "Masquer les boutons d'évent";
L['Hide Macro Text'] = 'Masquer le texte de macro';
L['Hide the class bar.'] = 'Masquer la barre de classe.';
L['Hide the macro text on buttons.'] = 'Masquer le texte de macro sur les boutons.';
L['High'] = 'Élevé';
L['Higher is slower.'] = "Plus c'est élevé, plus c'est lent.";
L['Higher values appear on top of lower values. Valid range 0-10000.'] = 'Les valeurs plus élevées apparaissent au-dessus des plus basses. Plage valide 0-10000.';
L['Highlight Color'] = 'Couleur de surbrillance';
L['Hold a ring binding without moving the stick to open the ring editor.'] = "Maintiens un raccourci de menu radial sans bouger le stick pour ouvrir l'éditeur de menus radiaux.";
L['Hold to Edit'] = 'Maintenir pour modifier';
L['Honor'] = 'Honneur';
L['Horizontal Offset'] = 'Décalage horizontal';
L['Horizontal offset from anchor point.'] = "Décalage horizontal du point d'ancrage.";
L['Horizontal offset of the counter text on buttons.'] = 'Décalage horizontal du texte de compteur sur les boutons.';
L['Horizontal offset of the hotkey icon on group buttons.'] = "Décalage horizontal de l'icône de raccourci sur les boutons de groupe.";
L['Horizontal offset of the hotkey prompt position, in pixels.'] = "Décalage horizontal de la position de l'invite de raccourci, en pixels.";
L['Horizontal offset of the hotkey text on buttons.'] = 'Décalage horizontal du texte de raccourci sur les boutons.';
L['Horizontal offset of the macro text on buttons.'] = 'Décalage horizontal du texte de macro sur les boutons.';
L['Horizontal Padding'] = 'Marge horizontale';
L['Hotkey Anchor'] = 'Ancre de raccourci';
L['Hotkey Offset X'] = 'Décalage X de raccourci';
L['Hotkey Offset Y'] = 'Décalage Y de raccourci';
L['Hotkey prompts appear on applicable name plates.'] = 'Les invites de raccourcis apparaissent sur les plaques de nom applicables.';
L['Hotkey prompts linger on unit frames after targeting.'] = "Les invites de raccourcis persistent sur les cadres d'unité après ciblage.";
L['Hotkey Relative Anchor'] = 'Ancre relative de raccourci';
L['Hotkey Size'] = 'Taille de raccourci';
L['Hotkeys activate their target immediately.'] = 'Les raccourcis activent leur cible immédiatement.';
L['Hotkeys always target the same unit.'] = 'Les raccourcis ciblent toujours la même unité.';
L['Hotkeys control your focus target instead of your current target.'] = 'Les raccourcis contrôlent ta cible de focus au lieu de ta cible actuelle.';
L['Hotkeys use '] = 'Les raccourcis utilisent ';
L['Hover'] = 'Survol';
L['Hover - Default'] = 'Survol - Par défaut';
L['How long the cursor should take to transition from one node to another.'] = "Combien de temps le curseur doit prendre pour passer d'un nœud à un autre.";
L['How to clear focus after intercepting stick input.'] = "Comment effacer le focus après l'interception d'une entrée de stick.";
L['Import'] = 'Importer';
L['Import serialized preset(s) from an external source.'] = 'Importer des préréglages sérialisés depuis une source externe.';
L['Import serialized preset(s):'] = 'Importer des préréglages sérialisés :';
L['Import serialized settings from an external source.'] = 'Importer des paramètres sérialisés depuis une source externe.';
L['In Combat'] = 'En combat';
L['Inactive Opacity'] = 'Opacité inactive';
L['Include the current action page logic in the preset data.'] = "Inclure la logique de page d'action actuelle dans les données du préréglage.";
L['Include the current options from the %s tab in the preset data.'] = "Inclure les options actuelles de l'onglet %s dans les données du préréglage.";
L['Increase'] = 'Augmenter';
L['Increase lightness'] = 'Augmenter la luminosité';
L['Increase opacity'] = "Augmenter l'opacité";
L['Insert'] = 'Insérer';
L['Insert Suggestion'] = 'Insérer la suggestion';
L['Intensity'] = 'Intensité';
L['Intensity of the gradient.'] = 'Intensité du dégradé.';
L['Interact Tooltip Binding Hint'] = "Indication de touche dans l'infobulle d'interaction";
L['Interact Tooltip on Name Plate'] = "Infobulle d'interaction sur plaque de nom";
L['Interact Tooltip Without Background'] = "Infobulle d'interaction sans arrière-plan";
L['Interface Cursor'] = "Curseur d'interface";
L['Interference'] = 'Interférence';
L['Invert Pitch'] = 'Inverser le tangage';
L['Invert the camera pitch axis - moving up/down.'] = "Inverse l'axe de tangage de la caméra - mouvement haut/bas.";
L['Invert the camera yaw axis - turning left/right.'] = "Inverse l'axe de lacet de la caméra - rotation gauche/droite.";
L['Invert Yaw'] = 'Inverser le lacet';
L['Inverted'] = 'Inversé';
L['Item, spell and unit menus for the interface cursor, plus an optional game menu replacement.'] = "Menus d'objets, de sorts et d'unités pour le curseur d'interface, plus un remplacement facultatif du menu du jeu.";
L['Join Discord'] = 'Rejoindre Discord';
L['Keep a tooltip up for as long as its unit exists, with no fade.'] = 'Garde une infobulle affichée tant que son unité existe, sans fondu.';
L['Keep Tooltip Shown'] = "Garder l'infobulle affichée";
L['Keeps your character centered to reduce motion sickness.'] = 'Maintient ton personnage centré pour réduire le mal des transports.';
L['Key %d'] = 'Touche %d';
L['Keyboard'] = 'Clavier';
L['Keyboard button to emulate the back button.'] = 'Touche clavier pour émuler le bouton retour.';
L['Keyboard button to emulate the forward button.'] = 'Touche clavier pour émuler le bouton avancer.';
L['Keyboard button to emulate the pad 5 button.'] = 'Touche clavier pour émuler le bouton pad 5.';
L['Keyboard button to emulate the pad 6 button.'] = 'Touche clavier pour émuler le bouton pad 6.';
L['Keyboard button to emulate the paddle 1 button.'] = 'Touche clavier pour émuler le bouton palette 1.';
L['Keyboard button to emulate the paddle 2 button.'] = 'Touche clavier pour émuler le bouton palette 2.';
L['Keyboard button to emulate the paddle 3 button.'] = 'Touche clavier pour émuler le bouton palette 3.';
L['Keyboard button to emulate the paddle 4 button.'] = 'Touche clavier pour émuler le bouton palette 4.';
L['Keyboard button to emulate the social button.'] = 'Touche clavier pour émuler le bouton social.';
L['Keyboard button to emulate the system button.'] = 'Touche clavier pour émuler le bouton système.';
L['Keyboard Layout Editor'] = 'Éditeur de disposition de clavier';
L['Larger value for easier taps.'] = 'Valeur plus grande pour des taps plus faciles.';
L['Layout'] = 'Disposition';
L['Lazy loading has been disabled to activate the raid cursor.'] = 'Le chargement différé a été désactivé pour activer le curseur de raid.';
L['Lazy loading has been disabled to activate the target ring.'] = 'Le chargement différé a été désactivé pour activer le menu radial de cible.';
L['Lazy loading has been disabled to activate unit hotkeys.'] = "Le chargement différé a été désactivé pour activer les raccourcis d'unité.";
L['LED Color Type'] = 'Type de couleur LED';
L['LED Custom Color'] = 'Couleur LED personnalisée';
L['Left'] = 'Gauche';
L['left click'] = 'clic gauche';
L['Level'] = 'Niveau';
L['Load'] = 'Charger';
L['Loaded binding preset %s.'] = 'Préréglage de raccourci %s chargé.';
L['Loadout'] = 'Configuration';
L['Looks like a regular action bar, but shows the button combination rather than the action slot.'] = "Ressemble à une barre d'action régulière, mais affiche la combinaison de boutons plutôt que l'emplacement d'action.";
L['Low'] = 'Faible';
L['Lua pattern to match words for dictionary lookups.'] = 'Motif Lua pour correspondre aux mots pour les recherches de dictionnaire.';
L['M1 is Shift, M2 is Ctrl, M3 is Alt. M2M1 is both held, M1M1 is the doubled bar.'] = 'M1 est Maj, M2 est Ctrl, M3 est Alt. M2M1 correspond aux deux maintenus, M1M1 est la barre doublée.';
L['Macro condition to automatically load a binding preset by name when the condition applies.'] = "Condition de macro pour charger automatiquement un préréglage de raccourci par son nom lorsque la condition s'applique.";
L['Macro condition to evaluate action bar page.'] = "Condition de macro pour évaluer la page de barre d'action.";
L['Macro condition to override the strafe angle threshold for combat.'] = "Condition de macro pour remplacer le seuil d'angle de pas chassé pour le combat.";
L['Macro condition to override the strafe angle threshold for travel.'] = "Condition de macro pour remplacer le seuil d'angle de pas chassé pour les déplacements.";
L['Macro Text'] = 'Texte de macro';
L['Main Button Border Style'] = 'Style de bordure de bouton principal';
L['Maintain offset relative to scale.'] = "Maintenir le décalage par rapport à l'échelle.";
L['Make sure your choice does not conflict with your bindings.'] = "Assure-toi que ton choix n'entre pas en conflit avec tes raccourcis.";
L['Make this preset the default layout for all new characters.'] = 'Faire de ce préréglage la disposition par défaut pour tous les nouveaux personnages.';
L['Marks your hidden center cursor position at all times.'] = 'Marque à tout moment la position de ton curseur centré caché.';
L['Match appropriate soft target to locked target.'] = 'Faire correspondre la cible souple appropriée à la cible verrouillée.';
L['Max Pitch'] = 'Tangage max';
L['Max time for a touch to register a tap/click, in milliseconds.'] = "Temps maximum pour qu'un toucher enregistre un tap/clic, en millisecondes.";
L['Max Yaw'] = 'Lacet max';
L['Maximum Pitch adjust for the camera "look" feature.'] = 'Ajustement de tangage maximum pour la fonction « regard » caméra.';
L['Maximum Yaw adjust for the camera "look" feature.'] = 'Ajustement de lacet maximum pour la fonction « regard » caméra.';
L['Medium'] = 'Moyen';
L['Menu'] = 'Menu';
L['Menu buttons to display on the toolbar.'] = "Boutons de menu à afficher sur la barre d'outils.";
L['Menus'] = 'Menus';
L['Micro Menu'] = 'Micro-menu';
L['Milliseconds a tooltip stays up before it fades.'] = 'Millisecondes pendant lesquelles une infobulle reste affichée avant de disparaître.';
L['Modifications'] = 'Modifications';
L['Modifier'] = 'Modificateur';
L['Modifier 1: Shift'] = 'Modificateur 1 : Maj';
L['Modifier 2: Ctrl'] = 'Modificateur 2 : Ctrl';
L['Modifier 3: Alt'] = 'Modificateur 3 : Alt';
L['Modifier Order'] = 'Ordre des modificateurs';
L['Modifier Tap Window'] = 'Fenêtre de tap de modificateur';
L['Modifiers'] = 'Modificateurs';
L['Modules'] = 'Modules';
L['Mouseover Cast'] = 'Incantation au survol';
L['Move'] = 'Déplacer';
L['Move Down'] = 'Descendre';
L['Move Left'] = 'Déplacer à gauche';
L['Move one of the sticks.'] = 'Bouge un des sticks.';
L['Move Right'] = 'Déplacer à droite';
L['Move the frame with the sticks or the mouse. Confirm to save, cancel to restore.'] = 'Déplacez le cadre avec les sticks ou la souris. Confirmez pour enregistrer, annulez pour restaurer.';
L['Move Up'] = 'Monter';
L['Movement'] = 'Déplacement';
L['Movement Deadzone'] = 'Zone morte de déplacement';
L['Movement is analog, translated from your movement stick angle.'] = "Le déplacement est analogique, traduit de l'angle de ton stick de déplacement.";
L['Movement X Axis'] = 'Axe X de déplacement';
L['Movement Y Axis'] = 'Axe Y de déplacement';
L['Name Plate Tooltip Delay'] = "Délai de l'infobulle sur plaque de nom";
L['Navigate the interface with the gamepad using a virtual cursor.'] = "Naviguez dans l'interface avec la manette à l'aide d'un curseur virtuel.";
L['Needs to be long enough to press and release the button.'] = 'Doit être suffisamment long pour appuyer et relâcher le bouton.';
L['Nested Rings'] = 'Menus radiaux imbriqués';
L['Next Word'] = 'Mot suivant';
L['No axis input detected yet.'] = "Aucune entrée d'axe détectée pour l'instant.";
L['No binding preset named %s exists.'] = "Aucun préréglage de raccourci nommé %s n'existe.";
L['No button input detected yet.'] = "Aucune entrée de bouton détectée pour l'instant.";
L['No buttons were detected during the test.'] = "Aucun bouton n'a été détecté pendant le test.";
L['No sensors were detected.'] = "Aucun capteur n'a été détecté.";
L['No spare bags in inventory.'] = "Aucun sac de rechange dans l'inventaire.";
L['Normal background color of pie slices.'] = 'Couleur de fond normale des tranches de tarte.';
L['Normal Color'] = 'Couleur normale';
L['Notch'] = 'Encoche';
L['Nudge Modifier'] = 'Modificateur de coup de pouce';
L['Number of buttons in the page.'] = 'Nombre de boutons dans la page.';
L['Number of buttons per row or column.'] = 'Nombre de boutons par ligne ou colonne.';
L['Numbers + Pct'] = 'Nombres + Pct';
L['Offset'] = 'Décalage';
L['Offset of pointer arrow, from the selected node center, in pixels.'] = 'Décalage de la flèche pointeur, depuis le centre du nœud sélectionné, en pixels.';
L['Offset X'] = 'Décalage X';
L['Offset Y'] = 'Décalage Y';
L['Offsets the camera horizontally from your character, for a more cinematic view.'] = 'Décale la caméra horizontalement par rapport à ton personnage, pour une vue plus cinématique.';
L['Only open the unit menu when interacting with friendly players.'] = "N'ouvrir le menu d'unité que lors d'une interaction avec des joueurs amicaux.";
L['Only recommended for super users.'] = 'Recommandé uniquement pour les super-utilisateurs.';
L['Only use taps for cursor clicks, do not use tap presses.'] = "N'utiliser que des taps pour les clics de curseur, ne pas utiliser de pressions tap.";
L['Opacity'] = 'Opacité';
L['Opacity of inactive hotkey prompts on unit frames after targeting.'] = "Opacité des invites de raccourcis inactives sur les cadres d'unité après ciblage.";
L['Open'] = 'Ouverture';
L['Open Designer'] = 'Ouvrir le concepteur';
L['Open Main Config'] = 'Ouvrir la configuration principale';
L['Open the configuration menu for the action bar.'] = "Ouvrir le menu de configuration de la barre d'action.";
L['Open the main configuration window.'] = 'Ouvrir la fenêtre de configuration principale.';
L['Open the main edit mode window.'] = 'Ouvrir la fenêtre principale du mode édition.';
L['Open the unit menu for the target unit.'] = "Ouvrir le menu d'unité pour l'unité cible.";
L['Open unit menu when interacting with other players.'] = "Ouvrir le menu d'unité lors de l'interaction avec d'autres joueurs.";
L['Optimize Algorithm'] = "Optimiser l'algorithme";
L['or'] = 'ou';
L['Orientation'] = 'Orientation';
L['Orientation of the page.'] = 'Orientation de la page.';
L['Orthodox'] = 'Orthodoxe';
L['Out of Combat'] = 'Hors combat';
L['Out of Mana Color'] = 'Couleur en panne de mana';
L['Out of Range Color'] = 'Couleur hors de portée';
L['Outcome'] = 'Résultat';
L['Over Shoulder'] = "Par-dessus l'épaule";
L['Override'] = 'Remplacement';
L['Override Class File'] = 'Fichier de classe de remplacement';
L['Override class theme for interface styling.'] = "Remplacer le thème de classe pour le style d'interface.";
L['Padding between buttons horizontally.'] = 'Marge entre les boutons horizontalement.';
L['Padding between buttons vertically.'] = 'Marge entre les boutons verticalement.';
L['Page'] = 'Page';
L['Page Condition'] = 'Condition de page';
L['Page Hotkeys'] = 'Raccourcis de page';
L['Page Response'] = 'Réponse de page';
L['Page |cFF00FFFF%s|r'] = 'Page |cFF00FFFF%s|r';
L['Patreon'] = 'Patreon';
L['PayPal'] = 'PayPal';
L['Percent'] = 'Pourcentage';
L['Performs an action and closes the menu.'] = 'Effectue une action et ferme le menu.';
L['Performs an action without closing the menu.'] = 'Effectue une action sans fermer le menu.';
L['Pet Ring'] = 'Menu radial du familier';
L['Pet Ring Position'] = 'Position du menu radial de familier';
L['Pet Ring Stick'] = 'Stick du menu radial de familier';
L['Pick a replacement bag from your inventory.'] = 'Choisis un sac de remplacement dans ton inventaire.';
L['Pick up'] = 'Ramasser';
L['Pickup'] = 'Ramassage';
L['Pitch Axis'] = 'Axe de tangage';
L['Pitch-only deadzone for camera, applied before the 2D deadzone.'] = 'Zone morte tangage uniquement pour la caméra, appliquée avant la zone morte 2D.';
L['Pitches the camera upwards as you zoom out.'] = 'Incline la caméra vers le haut quand tu fais un zoom arrière.';
L['Place in slot'] = "Placer dans l'emplacement";
L['Place on action bar'] = "Placer sur la barre d'action";
L['Play a sound when the pointer arrow reaches its destination.'] = 'Jouer un son quand la flèche du pointeur atteint sa destination.';
L['Please provide a unique name for a new %s in %s:'] = 'Fournis un nom unique pour un nouveau %s dans %s :';
L['Plural Button'] = 'Bouton pluriel';
L['Pointer arrow rotates in the direction of travel.'] = 'La flèche du pointeur tourne dans la direction du déplacement.';
L['Pointer Offset'] = 'Décalage du pointeur';
L['Pointer Size'] = 'Taille du pointeur';
L['Position'] = 'Position';
L['Position of the artwork.'] = "Position de l'artwork.";
L['Position of the button cluster.'] = 'Position du cluster de boutons.';
L['Position of the button.'] = 'Position du bouton.';
L['Position of the class bar.'] = 'Position de la barre de classe.';
L['Position of the cluster bar.'] = 'Position de la barre cluster.';
L['Position of the divider.'] = 'Position du séparateur.';
L['Position of the element.'] = "Position de l'élément.";
L['Position of the glyph.'] = 'Position du glyphe.';
L['Position of the group.'] = 'Position du groupe.';
L['Position of the page.'] = 'Position de la page.';
L['Position of the pet ring.'] = 'Position du menu radial du familier.';
L['Position of the texture.'] = 'Position de la texture.';
L['Position of the toolbar.'] = "Position de la barre d'outils.";
L['Position of the watch bar.'] = 'Position de la barre de surveillance.';
L['Power Level'] = 'Niveau de batterie';
L['Preferred size of radial menus, in pixels.'] = 'Taille préférée des menus radiaux, en pixels.';
L['Preset Load Condition'] = 'Condition de chargement de préréglage';
L['Presets'] = 'Préréglages';
L['Press a ring binding to place a cursor item into the bound ring.'] = 'Appuyez sur un raccourci de menu radial pour placer un objet du curseur dans le menu radial lié.';
L['Press and Hold'] = 'Appuyer et maintenir';
L['Press your gamepad buttons to test them.'] = 'Appuie sur les boutons de ta manette pour les tester.';
L['Pressing Ctrl then Shift is a different layer from Shift then Ctrl.'] = 'Appuyer sur Ctrl puis Maj est une couche différente de Maj puis Ctrl.';
L['Prevent the cursor from wrapping when navigating.'] = 'Empêcher le curseur de boucler lors de la navigation.';
L['Previous Word'] = 'Mot précédent';
L['Primary accept button, to use or confirm a quick menu action.'] = "Bouton d'acceptation principal, pour utiliser ou confirmer une action de menu rapide.";
L['Primary Button'] = 'Bouton principal';
L['Primary Stick'] = 'Stick principal';
L['Purple'] = 'Violet';
L['Quick Menu'] = 'Menu rapide';
L['Radial Menus'] = 'Menus radiaux';
L['Radial on-screen keyboard for typing with the gamepad.'] = "Clavier radial à l'écran pour écrire avec la manette.";
L['Raid Cursor'] = 'Curseur de raid';
L['Re-apply config for the active device.'] = "Réappliquer la configuration pour l'appareil actif.";
L['Reactivation Delay'] = 'Délai de réactivation';
L['Realm'] = 'Royaume';
L['Recharge'] = 'Recharge';
L['Recommended as first choice modifier.'] = 'Recommandé comme premier choix de modificateur.';
L['Recommended as second choice modifier.'] = 'Recommandé comme deuxième choix de modificateur.';
L['Red'] = 'Rouge';
L['Reduces unexpected camera movement to reduce motion sickness.'] = 'Réduit les mouvements de caméra inattendus pour réduire le mal des transports.';
L['Regenerate Dictionary'] = 'Régénérer le dictionnaire';
L['Regular'] = 'Régulier';
L['Relative Anchor'] = 'Ancre relative';
L['Relative anchor point of the counter text on buttons.'] = "Point d'ancrage relatif du texte de compteur sur les boutons.";
L['Relative anchor point of the hotkey icon on group buttons.'] = "Point d'ancrage relatif de l'icône de raccourci sur les boutons de groupe.";
L['Relative anchor point of the hotkey text on buttons.'] = "Point d'ancrage relatif du texte de raccourci sur les boutons.";
L['Relative anchor point of the macro text on buttons.'] = "Point d'ancrage relatif du texte de macro sur les boutons.";
L['Relative Rescale'] = "Remise à l'échelle relative";
L['Releasing Target Friendly (Hold) without picking a target selects the nearest friend.'] = "Relâcher Cibler un allié (maintenir) sans sélection cible l'allié le plus proche.";
L['Releasing Target Hostile (Hold) without picking a target selects the nearest enemy.'] = "Relâcher Cibler un ennemi (maintenir) sans sélection cible l'ennemi le plus proche.";
L['Releasing the button with the stick below this keeps the camera moving.'] = 'Relâcher le bouton avec le stick en dessous de ce seuil laisse la caméra bouger.';
L['Reload'] = 'Recharger';
L['Remaining'] = 'Restant';
L['Remove all saved settings and bindings, disable addon, and reload interface.'] = "Supprimer tous les paramètres et raccourcis enregistrés, désactiver l'addon et recharger l'interface.";
L['Remove all saved settings and reload interface.'] = "Supprimer tous les paramètres enregistrés et recharger l'interface.";
L['Remove Button'] = 'Bouton Supprimer';
L['Remove from %s'] = 'Retirer de %s';
L['Remove the background of the interact tooltip while it sits on a name plate.'] = "Retire l'arrière-plan de l'infobulle d'interaction lorsqu'elle est sur une plaque de nom.";
L['Remove this set. This action cannot be undone.'] = 'Supprimer ce jeu. Cette action ne peut pas être annulée.';
L['Rename'] = 'Renommer';
L['Rename %s in %s:'] = 'Renommer %s dans %s :';
L['Rename this element.'] = 'Renommer cet élément.';
L['Repeated Movement Delay'] = 'Délai de déplacement répété';
L['Repeated Movement First Delay'] = 'Premier délai de déplacement répété';
L['Replaces the default action bars with a layout designed for gamepad play.'] = "Remplace les barres d'actions par défaut par une disposition conçue pour la manette.";
L['Replaces the default loot frame with a custom version optimized for controller navigation.'] = 'Remplace le cadre de butin par défaut par une version personnalisée optimisée pour la navigation à la manette.';
L['Replaces the game menu with a controller-friendly menu and a quick access ring.'] = "Remplace le menu du jeu par un menu adapté à la manette et un anneau d'accès rapide.";
L['Request early landing from the taxi you are currently riding.'] = 'Demander un atterrissage anticipé depuis le taxi que tu chevauches actuellement.';
L['Requires '] = 'Requiert ';
L['Requires /reload to fully unhook when disabled.'] = 'Nécessite /reload pour se détacher complètement quand désactivé.';
L['Requires a touchpad with LED support.'] = 'Nécessite un pavé tactile avec support LED.';
L['Requires reload.'] = 'Nécessite un rechargement.';
L['Requires Settings > Hide Cursor on Stick Input set to None.'] = "Nécessite Paramètres > « Masquer le curseur à l'entrée de stick » défini sur Aucun.";
L['Requires the mouseover cast option in the game combat settings.'] = "Nécessite l'option d'incantation au survol dans les paramètres de combat du jeu.";
L['Requires Toggle Interface Cursor binding to use the cursor.'] = "Nécessite le raccourci « Basculer le curseur d'interface » pour utiliser le curseur.";
L['Reset all mapping configurations and reload. (will not affect bindings)'] = "Réinitialiser toutes les configurations de mappage et recharger. (n'affectera pas les raccourcis)";
L['Response to condition for custom processing.'] = 'Réponse à la condition pour le traitement personnalisé.';
L['Reticle'] = 'Viseur';
L['Reticle Position'] = 'Position du viseur';
L['Return Button'] = 'Bouton Retour';
L['Returns to the previous menu.'] = 'Retourne au menu précédent.';
L['Reverse Mouse Handling'] = 'Inverser la gestion de la souris';
L['Reverse Order'] = "Inverser l'ordre";
L['Reverse the order of the buttons.'] = "Inverser l'ordre des boutons.";
L['right click'] = 'clic droit';
L['Ring Manager'] = 'Gestionnaire de menus radiaux';
L['Ring Scale'] = 'Échelle du menu radial';
L['Ring Size'] = 'Taille du menu radial';
L['Rings'] = 'Menus radiaux';
L['Rings (Account)'] = 'Menus radiaux (compte)';
L['Rings (Character)'] = 'Menus radiaux (personnage)';
L['Rotation'] = 'Rotation';
L['Rotation of the divider.'] = 'Rotation du séparateur.';
L['Run / Walk Threshold'] = 'Seuil de course / marche';
L['Run Tests'] = 'Lancer les tests';
L['Save as default'] = 'Enregistrer comme défaut';
L['Save preset from %s:'] = 'Enregistrer le préréglage depuis %s :';
L['Save your current loadout to the preset list.'] = 'Enregistrer ta configuration actuelle dans la liste des préréglages.';
L['Scale'] = 'Échelle';
L['Scale of all radial menus, relative to UI scale.'] = "Échelle de tous les menus radiaux, relative à l'échelle de l'interface.";
L['Scale of most ConsolePort frames, relative to UI scale.'] = "Échelle de la plupart des cadres ConsolePort, relative à l'échelle de l'interface.";
L['Scale of the cursor.'] = 'Échelle du curseur.';
L['Scale of the game menu and radial companion.'] = 'Échelle du menu du jeu et du compagnon radial.';
L['Scale of the keyboard.'] = 'Échelle du clavier.';
L['Scale of the pet ring.'] = 'Échelle du menu radial du familier.';
L['Scale of the toolbar menu when opened by the notch.'] = "Échelle du menu de la barre d'outils lorsqu'il est ouvert par l'encoche.";
L['Screen position of the ring.'] = "Position du menu radial à l'écran.";
L['Secondary accept button, to use or confirm a quick menu action.'] = "Bouton d'acceptation secondaire, pour utiliser ou confirmer une action de menu rapide.";
L['Seconds a unit must stay picked before its tooltip shows on the name plate.'] = 'Secondes pendant lesquelles une unité doit rester sélectionnée avant que son infobulle apparaisse sur la plaque de nom.';
L['Select a device from the list to continue.'] = 'Sélectionne un appareil dans la liste pour continuer.';
L['Select a slot to bind %s and place this action.'] = 'Sélectionnez un emplacement pour assigner %s et placer cette action.';
L['Select a slot to place this action.'] = 'Sélectionnez un emplacement pour placer cette action.';
L['Select the device you want to configure.'] = "Sélectionne l'appareil que tu veux configurer.";
L['Select the device you want to use.'] = "Sélectionne l'appareil que tu veux utiliser.";
L['Selecting an item on a ring will stick until another item is chosen.'] = "La sélection d'un objet sur un menu radial restera collée jusqu'à ce qu'un autre objet soit choisi.";
L['Sell'] = 'Vendre';
L['Sensors'] = 'Capteurs';
L['Set %d |cFF757575(%s)|r'] = 'Jeu %d |cFF757575(%s)|r';
L['Set binding'] = 'Définir le raccourci';
L['Sets if range should be a hard cutoff, even for something you can interact with.'] = 'Définit si la portée doit être une coupure dure, même pour quelque chose avec lequel tu peux interagir.';
L['Share Across Characters'] = 'Partager entre les personnages';
L['Share them'] = 'Les partager';
L['shared by all characters'] = 'partagés par tous les personnages';
L['Shift-click to Edit Binding'] = 'Maj+clic pour modifier le raccourci';
L['Shift-right-click to Clear Binding'] = 'Maj+clic droit pour effacer le raccourci';
L['Show a color tint on the toolbar.'] = "Afficher une teinte colorée sur la barre d'outils.";
L['Show Ability Briefings'] = 'Afficher les briefings de capacité';
L['Show Action Bar Grid on Spell Pickup'] = "Afficher la grille de barre d'action lors du ramassage d'un sort";
L['Show active buffs in the quick menu.'] = 'Afficher les buffs actifs dans le menu rapide.';
L['Show active debuffs in the quick menu.'] = 'Afficher les debuffs actifs dans le menu rapide.';
L['Show Aim Indicator'] = "Afficher l'indicateur de visée";
L['Show Aiming Tooltip'] = "Afficher l'infobulle de visée";
L['Show All Action Bars'] = "Afficher toutes les barres d'action";
L['Show all enabled combinations in the cluster at all times.'] = 'Afficher toutes les combinaisons activées dans le cluster en permanence.';
L['Show bonus bar configuration for characters without stances.'] = 'Afficher la configuration de la barre bonus pour les personnages sans postures.';
L['Show connected devices.'] = 'Afficher les appareils connectés.';
L['Show Default Button'] = 'Afficher le bouton par défaut';
L['Show Enemy Nameplate'] = 'Afficher la plaque de nom ennemie';
L['Show Enemy Target Icon'] = "Afficher l'icône de cible ennemie";
L['Show Enemy Tooltip'] = "Afficher l'infobulle ennemie";
L['Show Flyout Buttons'] = "Afficher les boutons d'évent";
L['Show Flyouts'] = 'Afficher les évents';
L['Show Friendly Nameplate'] = 'Afficher la plaque de nom amicale';
L['Show Friendly Target Icon'] = "Afficher l'icône de cible amicale";
L['Show Friendly Tooltip'] = "Afficher l'infobulle amicale";
L['Show Gauge'] = 'Afficher la jauge';
L['Show Grid'] = 'Afficher la grille';
L['Show Hard Target Tooltip'] = "Afficher l'infobulle de la cible verrouillée";
L['Show help for command(s).'] = "Afficher l'aide pour la/les commande(s).";
L['Show Hotkeys'] = 'Afficher les raccourcis';
L['Show icon above the current enemy soft target.'] = "Afficher l'icône au-dessus de la cible souple ennemie actuelle.";
L['Show icon above the current friendly soft target.'] = "Afficher l'icône au-dessus de la cible souple amicale actuelle.";
L['Show icon above the current interactable object.'] = "Afficher l'icône au-dessus de l'objet interactif actuel.";
L['Show icon above the current interactable target.'] = "Afficher l'icône au-dessus de la cible interactive actuelle.";
L['Show Interact Tooltip'] = "Afficher l'infobulle d'interaction";
L['Show item type in the quick menu.'] = "Afficher le type d'objet dans le menu rapide.";
L['Show Main Icons'] = 'Afficher les icônes principales';
L['Show Modifier Icons'] = 'Afficher les icônes de modificateur';
L['Show numerical cooldown text on buttons.'] = 'Afficher le texte numérique de temps de recharge sur les boutons.';
L['Show Object Icon'] = "Afficher l'icône d'objet";
L['Show on Name Plates'] = 'Afficher sur les plaques de nom';
L['Show pet action bar in the quick menu.'] = "Afficher la barre d'action du familier dans le menu rapide.";
L['Show ping commands in the quick menu.'] = 'Afficher les commandes de ping dans le menu rapide.';
L['Show Portrait'] = 'Afficher le portrait';
L['Show portrait for the current unit, with health percentage and applicable spell casts.'] = "Afficher le portrait pour l'unité actuelle, avec le pourcentage de santé et les incantations applicables.";
L['Show Reticle'] = 'Afficher le viseur';
L['Show Reticle Tooltip'] = "Afficher l'infobulle du réticule";
L['Show Status Text'] = "Afficher le texte d'état";
L['Show Swing Timer'] = 'Afficher le chronomètre de swing';
L['Show Target Icon'] = "Afficher l'icône de cible";
L['Show the default mouse action button.'] = "Afficher le bouton d'action de souris par défaut.";
L['Show the empty buttons in the page.'] = 'Afficher les boutons vides dans la page.';
L['Show the flyout of small buttons for the button cluster.'] = "Afficher l'évent des petits boutons pour le cluster de boutons.";
L['Show the hotkeys on the buttons.'] = 'Afficher les raccourcis sur les boutons.';
L['Show the icons for main buttons.'] = 'Afficher les icônes pour les boutons principaux.';
L['Show the icons for modifier buttons.'] = 'Afficher les icônes pour les boutons modificateurs.';
L['Show the notch at all times instead of on mouse over.'] = "Toujours afficher l'encoche au lieu de l'afficher au survol.";
L['Show the pet power and health status.'] = "Afficher l'état de puissance et de santé du familier.";
L['Show the pet ring when in a vehicle.'] = 'Afficher le menu radial du familier quand tu es dans un véhicule.';
L['Show the tooltip of each unit picked while holding a hold-to-target binding.'] = "Affiche l'infobulle de chaque unité choisie en maintenant un raccourci de ciblage maintenu.";
L['Show the tooltip of the interactable you are facing.'] = "Affiche l'infobulle de l'élément interactif auquel vous faites face.";
L['Show the tooltip of the unit under the reticle while the cursor is hidden or centered.'] = "Affiche l'infobulle de l'unité sous le réticule lorsque le curseur est masqué ou centré.";
L['Show the tooltip of your enemy soft target.'] = "Affiche l'infobulle de votre cible souple ennemie.";
L['Show the tooltip of your friendly soft target.'] = "Affiche l'infobulle de votre cible souple alliée.";
L['Show the watch bars at the bottom of the toolbar.'] = "Afficher les barres de surveillance en bas de la barre d'outils.";
L['Show tooltips on buttons when moused over.'] = 'Afficher les infobulles sur les boutons au survol.';
L['Show Type Icon'] = "Afficher l'icône de type";
L['Show whichever layer is currently active, instead of a fixed combination.'] = "Affiche la couche actuellement active, au lieu d'une combinaison fixe.";
L['Showing it again requires a reload.'] = 'La réafficher nécessite un rechargement.';
L['Shows the buttons that make up a modifier combination.'] = 'Affiche les boutons qui composent une combinaison de modificateurs.';
L['Sit'] = "S'asseoir";
L['Size'] = 'Taille';
L['Size of each button icon.'] = 'Taille de chaque icône de bouton.';
L['Size of pointer arrow, in pixels.'] = 'Taille de la flèche du pointeur, en pixels.';
L['Size of the button cluster.'] = 'Taille du cluster de boutons.';
L['Size of the hotkey icon on group buttons.'] = "Taille de l'icône de raccourci sur les boutons de groupe.";
L['Size of the reticle dot, in scaled pixel units.'] = "Taille du point du viseur, en pixels mis à l'échelle.";
L['Size of the texture.'] = 'Taille de la texture.';
L['Size of unit hotkeys, in pixels.'] = "Taille des raccourcis d'unité, en pixels.";
L['Slots'] = 'Emplacements';
L['Space'] = 'Espace';
L['Space between icons.'] = 'Espace entre les icônes.';
L['Spacing'] = 'Espacement';
L['Speed of cursor when it starts moving.'] = 'Vitesse du curseur quand il commence à se déplacer.';
L['Split stack'] = 'Diviser la pile';
L['Start moving the configuration window.'] = 'Commencer à déplacer la fenêtre de configuration.';
L['Starting point of the page.'] = 'Point de départ de la page.';
L['Status Bar'] = "Barre d'état";
L['Stick to use for main radial actions.'] = 'Stick à utiliser pour les actions radiales principales.';
L['Stick to use for the pet ring. Default follows the radial menu primary stick.'] = 'Stick à utiliser pour le menu radial de familier. Par défaut, suit le stick principal des menus radiaux.';
L['Stick to use for this ring. Default follows the radial menu primary stick.'] = 'Stick à utiliser pour ce menu radial. Par défaut, suit le stick principal des menus radiaux.';
L['Sticky Color'] = 'Couleur collante';
L['Sticky Selection'] = 'Sélection collante';
L['Stop sharing them'] = 'Arrêter de les partager';
L['Strafe Angle (Combat)'] = 'Angle de pas chassé (combat)';
L['Strafe Angle (Jump)'] = 'Angle de pas chassé (saut)';
L['Strafe Angle (Travel)'] = 'Angle de pas chassé (déplacement)';
L['Strafe Angle Macro Condition (Combat)'] = "Condition macro d'angle de pas chassé (combat)";
L['Strafe Angle Macro Condition (Travel)'] = "Condition macro d'angle de pas chassé (déplacement)";
L['Strata'] = 'Strate';
L['Strict Modifier Bindings'] = 'Raccourcis de modificateur stricts';
L['Stride'] = 'Foulée';
L['Style'] = 'Style';
L['Style of the border around main buttons.'] = 'Style de la bordure autour des boutons principaux.';
L['Support on Patreon'] = 'Soutenir sur Patreon';
L['Swap Bag'] = 'Changer de sac';
L['Swap to a specified action bar layout.'] = "Basculer vers une disposition de barre d'action spécifiée.";
L['Swipe Color'] = 'Couleur de balayage';
L['Switch Button'] = 'Bouton Basculer';
L['Switch the action bar layout to %s? Your current layout will be replaced.'] = "Passer la disposition de la barre d'actions à %s ? Votre disposition actuelle sera remplacée.";
L['Switches between the main menu and the radial companion.'] = 'Bascule entre le menu principal et le compagnon radial.';
L['Synchronize Bindings'] = 'Synchroniser les raccourcis';
L['Synchronize Config'] = 'Synchroniser la configuration';
L['Tab Target Friendly on Release'] = 'Ciblage tab allié au relâchement';
L['Tab Target Hostile on Release'] = 'Ciblage tab ennemi au relâchement';
L['Take ownership of, and move the bag slots to the toolbar.'] = "Prendre en charge les emplacements de sacs et les déplacer sur la barre d'outils.";
L['Take ownership of, and move the micro menu buttons to the toolbar.'] = "Prendre possession et déplacer les boutons du micro-menu vers la barre d'outils.";
L['Tank'] = 'Tank';
L['Tap to Latch'] = 'Taper pour verrouiller';
L['Tap to Latch and Doubled Bar'] = 'Taper pour verrouiller et barre doublée';
L['Tapping a modifier latches it until tapped again. Holding always overrides.'] = "Taper sur un modificateur le verrouille jusqu'au prochain appui. Le maintien a toujours la priorité.";
L['Taps for cursor clicks are right clicks instead of left.'] = 'Les taps pour les clics de curseur sont des clics droits au lieu de gauches.';
L['Target'] = 'Cible';
L['Target Any Tab Targeting'] = "Ciblage tab pour n'importe quelle unité";
L['Target enemies automatically by looking at them.'] = 'Cibler les ennemis automatiquement en les regardant.';
L['Target friends automatically by looking at them.'] = 'Cibler les amis automatiquement en les regardant.';
L['Target Match Lock'] = 'Verrou de correspondance de cible';
L['Target Range'] = 'Portée de cible';
L['Target Range Hard Cutoff'] = 'Coupure dure de portée de cible';
L['Target Ring'] = 'Menu radial de cible';
L['Targeting Button Deadzone'] = 'Bouton de ciblage : zone morte';
L['Targeting Button Pullback'] = 'Bouton de ciblage : retrait';
L['Targeting Mode'] = 'Mode de ciblage';
L['Targeting tools: raid cursor, unit hotkeys and the target ring.'] = "Outils de ciblage : curseur de raid, raccourcis d'unités et anneau de cible.";
L['Test Device'] = "Tester l'appareil";
L['Texture'] = 'Texture';
L['The analog input for forward/back movement.'] = "L'entrée analogique pour le déplacement avant/arrière.";
L['The analog input for left/right Camera Yaw "look" feature.'] = "L'entrée analogique pour la fonction « regard » lacet caméra gauche/droite.";
L['The analog input for left/right Camera Yaw.'] = "L'entrée analogique pour le lacet caméra gauche/droite.";
L['The analog input for left/right movement.'] = "L'entrée analogique pour le déplacement gauche/droite.";
L['The analog input for up/down Camera Pitch "look" feature.'] = "L'entrée analogique pour la fonction « regard » tangage caméra haut/bas.";
L['The analog input for up/down Camera Pitch.'] = "L'entrée analogique pour le tangage caméra haut/bas.";
L['The configuration is accessible by the chat command %s or from the game menu.'] = 'La configuration est accessible par la commande de chat %s ou depuis le menu du jeu.';
L['The game drops the modifier from a combination that has no binding and fires the unmodified button instead. This holds those combinations empty, so a held modifier always swaps the binding set.'] = 'Le jeu retire le modificateur d\'une combinaison sans raccourci et déclenche le bouton non modifié à la place. Cette option garde ces combinaisons vides, afin qu\'un modificateur maintenu change toujours de jeu de raccourcis.';
L['The micro menu with shortcuts and bag slots, opened by a notch or by mouse over.'] = 'Le micro-menu avec raccourcis et emplacements de sacs, ouvert par une encoche ou au survol de la souris.';
L['The modifier can be used to nudge the cursor position with the directional pad.'] = 'Le modificateur peut être utilisé pour donner un coup de pouce à la position du curseur avec le pavé directionnel.';
L['The modifier can be used to scroll together with the directional pad.'] = 'Le modificateur peut être utilisé pour faire défiler avec le pavé directionnel.';
L['The notch that opens the toolbar.'] = "L'encoche qui ouvre la barre d'outils.";
L['The quick menu binding can be used to close the menu as well.'] = 'Le raccourci du menu rapide peut aussi être utilisé pour fermer le menu.';
L["The Reticle style shows the game's own swing timer instead."] = 'Le style Viseur affiche à la place le chronomètre de swing du jeu.';
L['The time it takes to transition from idle camera control to auto-adjustment (FOAS).'] = "Le temps qu'il faut pour passer du contrôle de caméra inactif à l'ajustement automatique (FOAS).";
L['Thickness'] = 'Épaisseur';
L['Thickness in scaled pixel units.'] = "Épaisseur en unités de pixels mises à l'échelle.";
L['Thickness of the divider.'] = 'Épaisseur du séparateur.';
L['This button is necessary to use or sell an item directly from your bags.'] = 'Ce bouton est nécessaire pour utiliser ou vendre un objet directement depuis tes sacs.';
L['This character'] = 'Ce personnage';
L['This feature is only available in Classic.'] = "Cette fonctionnalité n'est disponible qu'en Classic.";
L['This only affects gamepad bindings.'] = "Cela n'affecte que les raccourcis de manette.";
L['This will not affect your bindings, interface settings or system-wide settings.'] = "Cela n'affectera pas tes raccourcis, paramètres d'interface ou paramètres système.";
L['This will not work with Xbox controllers connected via bluetooth. The Xbox Adapter is required.'] = "Cela ne fonctionnera pas avec les manettes Xbox connectées via Bluetooth. L'adaptateur Xbox est requis.";
L['Time in milliseconds for the opacity to change from one state to another.'] = "Temps en millisecondes pour que l'opacité passe d'un état à un autre.";
L['Time in seconds to automatically hide centered cursor.'] = 'Temps en secondes pour masquer automatiquement le curseur centré.';
L['Time in seconds to enable free cursor.'] = 'Temps en secondes pour activer le curseur libre.';
L['Time to clear focus after intercepting stick input, in seconds.'] = "Temps pour effacer le focus après l'interception d'une entrée de stick, en secondes.";
L['Timeframe to catch a binding in the configuration, in seconds.'] = 'Délai pour capturer un raccourci dans la configuration, en secondes.';
L['Timeframe to toggle the mouse cursor when double-tapping a selected modifier.'] = "Délai pour basculer le curseur de souris lors d'un double-tap d'un modificateur sélectionné.";
L['Timeout clears focus after a set time, deadzone clears focus when stick input is neutral.'] = "Le délai efface le focus après un temps défini, la zone morte efface le focus quand l'entrée de stick est neutre.";
L['Tint Color'] = 'Couleur de teinte';
L['Toggle visibility of all modifier flyouts for cluster action bars.'] = "Basculer la visibilité de tous les évents de modificateur pour les barres d'action cluster.";
L['Toggle visibility of all modifier flyouts.'] = 'Basculer la visibilité de tous les évents de modificateur.';
L['Toolbar'] = "Barre d'outils";
L['Tooltip'] = 'Infobulle';
L['Tooltip Duration'] = "Durée de l'infobulle";
L['Tooltips'] = 'Infobulles';
L['Top Bar Text Format'] = 'Format du texte de la barre supérieure';
L['Top Bar Text Visibility'] = 'Visibilité du texte de la barre supérieure';
L['Top speed of cursor movement.'] = 'Vitesse maximale de déplacement du curseur.';
L['Touch Tap Buttons'] = 'Boutons de tap tactile';
L['Touch Tap Exclusive Click'] = 'Clic exclusif au tap tactile';
L['Touch Tap Max Time'] = 'Temps max de tap tactile';
L['Touch Tap Right Click'] = 'Clic droit de tap tactile';
L['Touchpad'] = 'Pavé tactile';
L['Transition'] = 'Transition';
L['Transition time for opacity changes.'] = "Temps de transition pour les changements d'opacité.";
L['Travel Time'] = 'Temps de déplacement';
L['Trigger button actions on press instead of release.'] = "Déclencher les actions de bouton à l'appui plutôt qu'au relâchement.";
L['Triggers'] = 'Gâchettes';
L['Turn Character With Camera'] = 'Tourner le personnage avec la caméra';
L['Turn your character facing when you turn your camera angle.'] = 'Tourner la direction face de ton personnage quand tu tournes ton angle de caméra.';
L['Type of LED color to use for the touchpad.'] = 'Type de couleur LED à utiliser pour le pavé tactile.';
L['Types are PlayStation, Xbox, or Generic.'] = 'Les types sont PlayStation, Xbox ou Générique.';
L['Unit Hotkeys'] = "Raccourcis d'unité";
L['Unit Pool'] = "Pool d'unités";
L['Unit Targeting'] = 'Ciblage d\'unités';
L['Unit Tooltips on Name Plate'] = "Infobulles d'unité sur plaque de nom";
L['Units to watch, as lists of unit tokens selected by macro conditions. Use [] for the unconditional fallback.'] = 'Unités à surveiller, en listes de tokens choisies par conditions de macro. Utilisez [] comme repli inconditionnel.';
L['Unknown device selected.'] = 'Appareil inconnu sélectionné.';
L['Unlimited Navigation'] = 'Navigation illimitée';
L['Unmapped keyboard key(s) detected:'] = 'Touche(s) de clavier non mappée(s) détectée(s) :';
L['Use a custom set of buttons for the game menu, otherwise the button set will be dynamically determined.'] = 'Utilise un jeu personnalisé de boutons pour le menu du jeu, sinon le jeu de boutons sera déterminé dynamiquement.';
L['Use a targeting binding to turn a soft target into a hard target.'] = 'Utiliser un raccourci de ciblage pour transformer une cible souple en cible dure.';
L['Use character specific addon settings for this character.'] = "Utiliser les paramètres d'addon spécifiques au personnage pour ce personnage.";
L['Use Custom Button Set'] = 'Utiliser un jeu de boutons personnalisé';
L['Use Custom Loot Frame'] = 'Utiliser un cadre de butin personnalisé';
L['Use Default Hotkey Icons'] = 'Utiliser les icônes de raccourcis par défaut';
L['Use Focus Mode'] = 'Utiliser le mode focus';
L['Use Global Loot Tooltip'] = "Utiliser l'infobulle de butin globale";
L['Use Hardware Mouse Cursor'] = 'Utiliser le curseur de souris matériel';
L['Use Instant Mode'] = 'Utiliser le mode instantané';
L['Use On Demand'] = 'Utiliser à la demande';
L['Use optimized pathfinding algorithm for cursor movement.'] = 'Utiliser un algorithme optimisé de recherche de chemin pour le déplacement du curseur.';
L['Use press and hold to navigate and use rings. Press, point, release.'] = 'Utilise « appuyer et maintenir » pour naviguer et utiliser les menus radiaux. Appuie, pointe, relâche.';
L['Use Static Mode'] = 'Utiliser le mode statique';
L['Use the hardware cursor provided by the operating system.'] = "Utiliser le curseur matériel fourni par le système d'exploitation.";
L['Use together with [@cursor] macros to place reticle spells in a single click.'] = 'À utiliser avec les macros [@cursor] pour placer les sorts au réticule en un seul clic.';
L['Used for interacting with the world, at a center-fixed position.'] = 'Utilisé pour interagir avec le monde, à une position fixée au centre.';
L['Used when Press and Hold is disabled, and in nested rings.'] = 'Utilisé quand Maintenir est désactivé, et dans les anneaux imbriqués.';
L['Uses global tint color when transparent.'] = 'Utilise la couleur de teinte globale quand transparent.';
L['Uses the default hotkey icons instead of the custom icons provided by ConsolePort.'] = 'Utilise les icônes de raccourcis par défaut au lieu des icônes personnalisées fournies par ConsolePort.';
L['Utility rings for spells, items and macros, selected with the radial stick.'] = 'Anneaux utilitaires pour les sorts, objets et macros, sélectionnés avec le stick radial.';
L['Valid Action Deadzone'] = "Zone morte d'action valide";
L['Value below two may appear interlaced or not at all.'] = 'Une valeur inférieure à deux peut apparaître entrelacée ou pas du tout.';
L['Vertical Offset'] = 'Décalage vertical';
L['Vertical offset from anchor point.'] = "Décalage vertical du point d'ancrage.";
L['Vertical offset of the counter text on buttons.'] = 'Décalage vertical du texte de compteur sur les boutons.';
L['Vertical offset of the hotkey icon on group buttons.'] = "Décalage vertical de l'icône de raccourci sur les boutons de groupe.";
L['Vertical offset of the hotkey prompt position, in pixels.'] = "Décalage vertical de la position de l'invite de raccourci, en pixels.";
L['Vertical offset of the hotkey text on buttons.'] = 'Décalage vertical du texte de raccourci sur les boutons.';
L['Vertical offset of the macro text on buttons.'] = 'Décalage vertical du texte de macro sur les boutons.';
L['Vertical Padding'] = 'Marge verticale';
L['Vertical position of the reticle, centered cursor and targeting, as fraction of screen height.'] = "Position verticale du viseur, du curseur centré et du ciblage, en fraction de la hauteur de l'écran.";
L['Visibility'] = 'Visibilité';
L['Visibility Condition'] = 'Condition de visibilité';
L['Watch Bar'] = 'Barre de surveillance';
L['Watch Bar Backdrop Color'] = 'Couleur de fond des barres de suivi';
L['When disabled, a button press will also act as a cursor click.'] = 'Quand désactivé, un appui sur un bouton agira aussi comme un clic du curseur.';
L['When disabled, rings can only be edited from the ConsolePort settings.'] = 'Quand désactivé, les menus radiaux ne peuvent être modifiés que depuis les paramètres de ConsolePort.';
L['When disabled, you will need to press the accept button to confirm a selection.'] = "Quand désactivé, tu devras appuyer sur le bouton d'acceptation pour confirmer une sélection.";
L['When enabled, a tap will act as a button press.'] = 'Quand activé, un tap agira comme un appui sur un bouton.';
L['When set to both sticks, cursor only disables when both sticks are used together.'] = 'Quand défini sur les deux sticks, le curseur ne se désactive que quand les deux sticks sont utilisés ensemble.';
L['Whether client keybindings should be saved to the server.'] = 'Si les raccourcis clavier du client doivent être enregistrés sur le serveur.';
L['Whether the keyboard should always be shown or only when a gamepad is active.'] = 'Si le clavier doit toujours être affiché ou seulement quand une manette est active.';
L['Whether to save character- and account-scoped variables to the server.'] = 'Si les variables au niveau du personnage et du compte doivent être enregistrées sur le serveur.';
L['Which button set to use for unit hotkeys.'] = "Quel jeu de boutons utiliser pour les raccourcis d'unité.";
L['Which modifier to use for modified commands.'] = 'Quel modificateur utiliser pour les commandes modifiées.';
L['Which modifier to use for nudging the cursor.'] = 'Quel modificateur utiliser pour donner un coup de pouce au curseur.';
L['Which modifier to use to toggle the mouse cursor when double-tapped.'] = "Quel modificateur utiliser pour basculer le curseur de souris lors d'un double-tap.";
L['Which modifier to use with the movement buttons to move the cursor.'] = 'Quel modificateur utiliser avec les boutons de déplacement pour déplacer le curseur.';
L['While disabled, cursor timeout, and toggling between free-roaming and center-fixed cursor are also disabled.'] = 'Quand désactivé, le délai du curseur et le basculement entre curseur libre et fixé au centre sont aussi désactivés.';
L['While held down, can simulate dragging by clicking on the directional pad.'] = 'Tant que maintenu, peut simuler le glisser en cliquant sur le pavé directionnel.';
L['While the condition is true, the bar shows the slots of the bar its cable is plugged into, and your bindings use those slots. Rules are checked from the top, and the first true rule wins. With no rule true, the bar shows its own slots.'] = "Tant que la condition est vraie, la barre affiche les emplacements de la barre où son câble est branché, et vos raccourcis utilisent ces emplacements. Les règles sont vérifiées de haut en bas, et la première règle vraie l'emporte. Si aucune règle n'est vraie, la barre affiche ses propres emplacements.";
L['Width'] = 'Largeur';
L['Width of the artwork.'] = "Largeur de l'artwork.";
L['Width of the cluster bar.'] = 'Largeur de la barre cluster.';
L['Width of the crosshair, in scaled pixel units.'] = "Largeur du réticule, en unités de pixels mises à l'échelle.";
L['Width of the group.'] = 'Largeur du groupe.';
L['Width of the key in column units.'] = 'Largeur de la touche en unités de colonne.';
L['Width of the watch bar.'] = 'Largeur de la barre de surveillance.';
L['Wipe Dictionary'] = 'Effacer le dictionnaire';
L['Wired'] = 'Filaire';
L['Works like a regular action bar, which displays the action slots of a specified action page.'] = "Fonctionne comme une barre d'action régulière, qui affiche les emplacements d'action d'une page d'action spécifiée.";
L['World'] = 'Monde';
L['World interaction helpers: quick menu, loot frame and temporary ability prompts.'] = "Aides à l'interaction avec le monde : menu rapide, fenêtre de butin et invites de capacités temporaires.";
L['X Offset'] = 'Décalage X';
L['XP'] = 'XP';
L['XP and reputation bars with a color tint, and the class specific bars.'] = "Barres d'XP et de réputation avec une teinte de couleur, et les barres propres à la classe.";
L['XP Bar Color'] = "Couleur de la barre d'XP";
L['Y Offset'] = 'Décalage Y';
L['Yaw Axis'] = 'Axe de lacet';
L['Yaw-only deadzone for camera, applied before the 2D deadzone.'] = 'Zone morte lacet uniquement pour la caméra, appliquée avant la zone morte 2D.';
L['Your bar'] = 'Votre barre';
L['your current loadout'] = 'ta configuration actuelle';
---------------------------------------------------------------
-- Literal block entries
---------------------------------------------------------------
L['%s is already bound to\n%s\n\nDo you want to change it to\n%s?'] = [[%s est déjà attribué à
%s

Veux-tu le changer pour
%s ?]];
L['+ Normal\n- Inverted'] = [[+ Normal
- Inversé]];
L['A modifier gets its own bar, which combines with nothing. With Tap to Latch, double tap to swap to it until tapped again. Without, tap then hold to use it while held.'] = [[Un modificateur obtient sa propre barre, qui ne se combine avec rien. Avec Taper pour verrouiller : tapez deux fois pour y basculer jusqu'au prochain tapotement. Sans : tapez puis maintenez pour l'utiliser tant que le bouton est maintenu.]];
L['Basic redirect cannot route macros or ambiguous spells. Use target mode or focus mode with [@focus] macros to control behavior.'] = [[La redirection basique ne peut pas router les macros ou les sorts ambigus. Utilise le mode cible ou le mode focus avec des macros [@focus] pour contrôler le comportement.]];
L['Button or combination used to click when a given condition applies, but act as a normal binding otherwise.'] = [[Bouton ou combinaison utilisé pour cliquer quand une condition donnée s'applique, mais agir comme un raccourci normal sinon.]];
L['Button to handle contextual actions, such as adding items to the utility ring or passing on loot.'] = [[Bouton pour gérer les actions contextuelles, telles qu'ajouter des objets au menu radial utilitaire ou passer sur le butin.]];
L['Buttons emulating modifiers will instead trigger bindings when pressed and released within the time span.'] = [[Les boutons émulant des modificateurs déclencheront plutôt des raccourcis quand pressés et relâchés dans le délai imparti.]];
L['Change how the raid cursor acquires a target. Redirect and focus modes will reroute appropriate spells without changing your target.'] = [[Change la façon dont le curseur de raid acquiert une cible. Les modes redirection et focus redirigeront les sorts appropriés sans changer ta cible.]];
L['Choose whether this character, or all characters, use their own loadout and bar settings or the shared ones. Bindings and action bar contents stay per character.'] = [[Choisissez si ce personnage, ou tous les personnages, utilisent leur propre configuration et leurs réglages de barres ou ceux partagés. Les raccourcis et le contenu des barres d'actions restent propres à chaque personnage.]];
L['Comma-separated list of container frames to scan for unit frames and action buttons.'] = [[Liste de cadres conteneurs, séparés par des virgules, à parcourir pour trouver les cadres d'unité et les boutons d'action.]];
L['Container names are resolved from the global environment. Invalid entries are ignored; if no entry resolves, UIParent is used.'] = [[Les noms de conteneurs sont résolus depuis l'environnement global. Les entrées invalides sont ignorées ; si aucune entrée n'est résolue, UIParent est utilisé.]];
L['Controls when your character transitions from strafing to facing your movement stick direction while in combat. Expressed in degrees, from looking straight forward.'] = [[Contrôle quand ton personnage passe du pas chassé au tournage vers la direction de ton stick de déplacement en combat. Exprimé en degrés, depuis le regard droit devant.]];
L['Controls when your character transitions from strafing to facing your movement stick direction while in the air. Expressed in degrees, from looking straight forward.'] = [[Contrôle quand ton personnage passe du pas chassé au tournage vers la direction de ton stick de déplacement en l'air. Exprimé en degrés, depuis le regard droit devant.]];
L['Controls when your character transitions from strafing to facing your movement stick direction. Expressed in degrees, from looking straight forward.'] = [[Contrôle quand ton personnage passe du pas chassé au tournage vers la direction de ton stick de déplacement. Exprimé en degrés, depuis le regard droit devant.]];
L['Descending order is canonical: M2M1 is the Ctrl and Shift modifiers held together. Other orders are distinct layers only while Modifier Order is enabled, and the same modifier twice, such as M1M1, is its doubled bar.'] = [[L'ordre décroissant est canonique : M2M1 correspond aux modificateurs Ctrl et Maj maintenus ensemble. Les autres ordres ne sont des couches distinctes que lorsque l'Ordre des modificateurs est activé, et le même modificateur deux fois, comme M1M1, est sa barre doublée.]];
L['Drawn on the key in place of its text. Plain text, or a texture or atlas escape sequence. A lua key keeps its label under its name.'] = [[Affiché sur la touche à la place de son texte. Texte brut, ou séquence d'échappement de texture ou d'atlas. Une touche lua garde son libellé sous son nom.]];
L['Draws a ring around the reticle that fills over each auto attack swing. Dual wield splits it by hand. Dims while the target is out of swing range.'] = [[Dessine un anneau autour du viseur qui se remplit à chaque attaque automatique. L'ambidextrie le partage par main. Atténué tant que la cible est hors de portée de swing.]];
L["Draws an arrow on the ground from your character at the camera stick's angle while a targeting button is held."] = [[Dessine une flèche au sol partant de votre personnage à l'angle du stick caméra tant qu'un bouton de ciblage est maintenu.]];
L['Duration after using gamepad and mouse at the same time before switching to just one or the other, in milliseconds.'] = [[Durée après l'utilisation simultanée de la manette et de la souris avant de basculer vers l'un ou l'autre, en millisecondes.]];
L['Enable custom mouse handling, automating cursor toggling and timeout while using left and right mouse button emulation.'] = [[Activer la gestion de souris personnalisée, automatisant le basculement et le délai du curseur lors de l'utilisation de l'émulation des boutons gauche et droit de la souris.]];
L['Explicit only matches hard locked targets through using a targeting binding, while implicit matches targets you attack.'] = [[Explicite ne correspond qu'aux cibles verrouillées en dur via l'utilisation d'un raccourci de ciblage, tandis qu'implicite correspond aux cibles que tu attaques.]];
L['Gamepad bar that swaps to the stance or form bar, the way the main action bar does for a keyboard.'] = [[Barre de manette qui bascule vers la barre de posture ou de forme, comme le fait la barre d'action principale au clavier.]];
L['Groups button combinations in circular clusters which switch between different actions when modifiers are used.'] = [[Groupe les combinaisons de boutons en clusters circulaires qui basculent entre différentes actions quand des modificateurs sont utilisés.]];
L['How far the camera stick must be pushed while a targeting button is held before it picks targets instead of moving the camera.'] = [[Jusqu'où le stick caméra doit être poussé pendant qu'un bouton de ciblage est maintenu avant qu'il ne choisisse des cibles au lieu de déplacer la caméra.]];
L['How far the camera stick must ease back from its furthest push before the pick is released, letting the next push select again.'] = [[Jusqu'où le stick caméra doit revenir depuis sa poussée maximale avant que le choix ne soit libéré, permettant à la poussée suivante de sélectionner à nouveau.]];
L['How flat the ground is drawn under the aim indicator. Lower values match a camera closer to the ground.'] = [[À quel point le sol sous l'indicateur de visée est dessiné aplati. Des valeurs plus basses correspondent à une caméra plus proche du sol.]];
L['Left mouse button emulation toggles center-fixed mode instead of free-roaming mode. Right mouse button emulation toggles free-roaming mode instead of center-fixed mode.'] = [[L'émulation du bouton gauche de la souris bascule le mode fixé au centre au lieu du mode mouvement libre. L'émulation du bouton droit de la souris bascule le mode mouvement libre au lieu du mode fixé au centre.]];
L['Loadout and bar settings are currently %s.\n\n%s for this character, or for all characters? All characters sets the account default, which every character follows unless it has its own choice. The interface will reload. Nothing is deleted.'] = [[La configuration et les réglages de barres sont actuellement %s.

%s pour ce personnage, ou pour tous les personnages ? Tous les personnages définit la valeur par défaut du compte, que chaque personnage suit sauf s'il a fait son propre choix. L'interface sera rechargée. Rien n'est supprimé.]];
L['Macro condition to enable the click override button. The default condition clicks right mouse button when there is no enemy target.'] = [[Condition de macro pour activer le bouton de remplacement de clic. La condition par défaut clique sur le bouton droit de la souris quand il n'y a pas de cible ennemie.]];
L['Notch: click the notch or press the binding, and the menu stays open. Hover: the menu slides out while the mouse is over the toolbar and closes shortly after it leaves, at its native size.'] = [[Encoche : cliquez sur l'encoche ou appuyez sur le raccourci, et le menu reste ouvert. Survol : le menu se déploie tant que la souris est sur la barre d'outils et se referme peu après son départ, à sa taille d'origine.]];
L['Opacity is expressed in percentage, where 100 is fully visible and 0 is fully transparent. Values outside of the 0-100 range will be clamped.'] = [[L'opacité est exprimée en pourcentage, où 100 est entièrement visible et 0 entièrement transparent. Les valeurs hors de la plage 0-100 seront limitées.]];
L['Pointer arrow rotates in the direction of travel, and portraits scale up and down on movement.'] = [[La flèche du pointeur tourne dans la direction du déplacement, et les portraits agrandissent et rétrécissent en mouvement.]];
L['Pressing Target Any (Hold) first selects the nearest enemy or friend. The reticle then adjusts the pick while held.'] = [[Appuyer sur Cibler n'importe quelle unité (maintenir) sélectionne d'abord l'ennemi ou l'allié le plus proche. Le réticule ajuste ensuite la sélection tant que la touche est maintenue.]];
L['Radial types with the sticks and face buttons. Grid is a classic keyboard: the d-pad or left stick moves between keys, up from the top row reaches word suggestions, and the cursor, mouse or gyro can point and click.'] = [[Radial saisit avec les sticks et les boutons frontaux. Grille est un clavier classique : la croix directionnelle ou le stick gauche se déplace entre les touches, monter depuis la ligne du haut atteint les suggestions de mots, et le curseur, la souris ou le gyroscope peuvent pointer et cliquer.]];
L['Show group loot rolls in the quick menu, allowing you to roll on items using gamepad buttons while in combat.'] = [[Afficher les jets de butin de groupe dans le menu rapide, te permettant de jeter les dés sur les objets avec les boutons de manette en combat.]];
L['Show the tooltip of your current target whenever no aiming, interact or reticle tooltip is showing.'] = "Affiche l'infobulle de votre cible actuelle tant qu'aucune infobulle de visée, d'interaction ou de réticule n'est affichée.";
L['Sticks: each stick moves its own pointer over the grid and snaps to the nearest key on release. Gyro: tilt points at a key.'] = [[Sticks : chaque stick déplace son propre pointeur sur la grille et s'aligne sur la touche la plus proche au relâchement. Gyroscope : l'inclinaison pointe vers une touche.]];
L['Takes the format of...\n'] = [[Prend le format de…
]];
L['Text the key types. Wrap a lua chunk as <Name: code> to pick from the list it returns. Label changes how the key looks, not what it types.'] = [[Texte saisi par la touche. Encadrez un bloc lua comme <Name: code> pour choisir dans la liste qu'il renvoie. Le libellé change l'apparence de la touche, pas ce qu'elle saisit.]];
L['The bindings underlying the button combinations will be unavailable while the cursor is in use.\n\nModifier can also be configured on a per button basis.'] = [[Les raccourcis sous-jacents aux combinaisons de boutons seront indisponibles tant que le curseur est utilisé.

Le modificateur peut aussi être configuré bouton par bouton.]];
L['Use a shoulder button combined with crosshair for smooth and precise interactions. The click is performed at crosshair or cursor location.'] = [[Utilise un bouton d'épaule combiné au réticule pour des interactions fluides et précises. Le clic est effectué à l'emplacement du réticule ou du curseur.]];
L['Use global game tooltip for loot information, allowing other addons to add information to lootable items.'] = [[Utiliser l'infobulle de jeu globale pour les informations de butin, permettant à d'autres addons d'ajouter des informations aux objets pillables.]];
L['Watch bars include XP, reputation, honor, artifact power, azerite, and house favor where available.'] = [[Les barres de surveillance comprennent l'XP, la réputation, l'honneur, la puissance d'artefact, l'azérite et la faveur de la maison lorsqu'elle est disponible.]];
L['When set to zero, always face your movement stick direction.\nWhen set to max, never face your movement stick direction.'] = [[Quand défini à zéro, fais toujours face à ta direction de stick de déplacement.
Quand défini à max, ne fais jamais face à ta direction de stick de déplacement.]];
L['Your %s device has separate handling for Bluetooth and wired connection.\nWhich one are you using?'] = [[Ton appareil %s a une gestion séparée pour les connexions Bluetooth et filaire.
Laquelle utilises-tu ?]];
---------------------------------------------------------------
-- Additional display strings
---------------------------------------------------------------
L['   Vendor: |cFF00FFFF%s|r, Product: |cFF00FFFF%s|r, Config: %s, Battery Level: %s'] = '   Fabricant : |cFF00FFFF%s|r, Produit : |cFF00FFFF%s|r, Config : %s, Niveau de batterie : %s';
L['%d: |cFFFFFFFF%s|r'] = '%d : |cFFFFFFFF%s|r';
L['%s was added to your utility ring. Use: %s'] = '%s a été ajouté à ton menu radial utilitaire. Utilisation : %s';
L['%s was removed from your utility ring.'] = '%s a été retiré de ton menu radial utilitaire.';
L['<none>'] = '<aucun>';
L['A doubled modifier is a bar of its own and cannot be combined with others.'] = "Un modificateur doublé est une barre à part entière et ne peut pas être combiné avec d'autres.";
L['Action Buttons'] = "Boutons d'action";
L['Action bar settings have been reset to default.'] = "Les paramètres de barre d'action ont été réinitialisés par défaut.";
L['All presets are valid.'] = 'Tous les préréglages sont valides.';
L['An override bar is active, used when the specific scenario does not have a vehicle UI.'] = "Une barre de remplacement est active, utilisée quand le scénario en question n'a pas d'interface de véhicule.";
L['Around'] = 'Autour';
L['Artifact'] = 'Arme prodigieuse';
L['Bar'] = 'Barre';
L['Beveled'] = 'Biseauté';
L['Bindings are removed from the element.'] = "Les raccourcis sont retirés de l'élément.";
L['Bindings are set to the element when it is hidden.'] = "Les raccourcis sont assignés à l'élément quand il est masqué.";
L['Bindings are set to the element when it is shown.'] = "Les raccourcis sont assignés à l'élément quand il est affiché.";
L['Bindings are set to the element.'] = "Les raccourcis sont assignés à l'élément.";
L['Bluetooth set to %s for %s.'] = 'Bluetooth réglé sur %s pour %s.';
L['Button set to swap to, where n is the modifier number. Multiple modifiers can be combined.'] = 'Jeu de boutons vers lequel basculer, où n est le numéro du modificateur. Plusieurs modificateurs peuvent être combinés.';
L['Button that emulates the |cff0070ddAlt|r key. Hold this button to swap all your binding sets.'] = 'Bouton qui émule la touche |cff0070ddAlt|r. Maintiens ce bouton pour basculer tous tes jeux de raccourcis.';
L['Button that emulates the |cff0070ddCtrl|r key. Hold this button to swap your binding set.'] = 'Bouton qui émule la touche |cff0070ddCtrl|r. Maintiens ce bouton pour basculer ton jeu de raccourcis.';
L['Button that emulates the |cff0070ddShift|r key. Hold this button to swap your binding set.'] = 'Bouton qui émule la touche |cff0070ddMaj|r. Maintiens ce bouton pour basculer ton jeu de raccourcis.';
L['Button that emulates |cff0070ddLeft Click|r while controlling the mouse cursor.'] = 'Bouton qui émule le |cff0070ddclic gauche|r pendant le contrôle du curseur de souris.';
L['Button that emulates |cff0070ddRight Click|r while controlling the mouse cursor.'] = 'Bouton qui émule le |cff0070ddclic droit|r pendant le contrôle du curseur de souris.';
L['Camera'] = 'Caméra';
L['Center'] = 'Centre';
L['Changes the opacity of the element based on the condition.'] = "Modifie l'opacité de l'élément selon la condition.";
L['Class'] = 'Classe';
L['Cone'] = 'Cône';
L['Config was applied for your %s device.'] = 'La configuration a été appliquée à ton appareil %s.';
L['Connected devices:'] = 'Appareils connectés :';
L['ConsolePort: upgrading action bar layout...'] = "ConsolePort : mise à niveau de la disposition des barres d'action...";
L['CtrlShift'] = 'Ctrl+Maj';
L['Custom'] = 'Personnalisé';
L['Deadzone'] = 'Zone morte';
L['Device test concluded.'] = "Test de l'appareil terminé.";
L['Disabled'] = 'Désactivé';
L['DividerLeft'] = 'Séparateur gauche';
L['DividerMid'] = 'Séparateur central';
L['DividerRight'] = 'Séparateur droit';
L['Double scale.'] = 'Échelle double.';
L['Dragonriding'] = 'Vol à dos de dragon';
L['Dynamic'] = 'Dynamique';
L['Dynamic page number, matching the global page number.'] = 'Numéro de page dynamique, correspondant au numéro de page global.';
L['Either'] = "L'un ou l'autre";
L['Empty condition, always true.'] = 'Condition vide, toujours vraie.';
L['Enabled'] = 'Activé';
L['Expired ring %s removed from %s.'] = 'Menu radial expiré %s retiré de %s.';
L['Explicit'] = 'Explicite';
L['Failed to add new ring with name %s, because it already exists.'] = "Impossible d'ajouter un nouveau menu radial nommé %s, car il existe déjà.";
L['Frame %s was added under %s.'] = 'Le cadre %s a été ajouté sous %s.';
L['Frame %s was registered to %s, but does not exist yet.'] = "Le cadre %s a été enregistré pour %s, mais n'existe pas encore.";
L['Frame %s was removed from %s.'] = 'Le cadre %s a été retiré de %s.';
L['Frame %s was reset.'] = 'Le cadre %s a été réinitialisé.';
L['Frame owner %s is not eligble. Reason: %s'] = "Le propriétaire de cadre %s n'est pas éligible. Raison : %s";
L['Friendly'] = 'Amical';
L['Front'] = 'Devant';
L['Fully opaque.'] = 'Entièrement opaque.';
L['Fully transparent.'] = 'Entièrement transparent.';
L['Gamepad'] = 'Manette';
L['Global condition for the visibility of the action bar. This is shared across all action bars.'] = "Condition globale de visibilité de la barre d'action. Elle est partagée entre toutes les barres d'action.";
L['GlyphLayer'] = 'Glyphe de couche';
L['GlyphShift'] = 'Glyphe Maj';
L['Group'] = 'Groupe';
L['Gyro'] = 'Gyroscope';
L['Gyro X'] = 'Gyroscope X';
L['Gyro Y'] = 'Gyroscope Y';
L['Half scale.'] = 'Demi-échelle.';
L['Half visible.'] = 'À moitié visible.';
L['Hide the action bar(s).'] = "Masque la ou les barres d'action.";
L['Hide the element.'] = "Masque l'élément.";
L['Hold Shift + Left Click to move.'] = 'Maintiens Maj + clic gauche pour déplacer.';
L['Implicit'] = 'Implicite';
L['Invalid item removed from %s in slot %d.'] = "Objet invalide retiré de %s à l'emplacement %d.";
L['Invalid layout data, ignoring changes.'] = 'Données de disposition invalides, modifications ignorées.';
L['Invalid spell removed from %s in slot %d.'] = "Sort invalide retiré de %s à l'emplacement %d.";
L['Keep Character Centered'] = 'Garder le personnage centré';
L['Keyboard command buttons were restored to your saved choices.'] = 'Les boutons de commande du clavier ont été restaurés selon tes choix enregistrés.';
L['Keyboard dictionary has been reset to default.'] = 'Le dictionnaire du clavier a été réinitialisé par défaut.';
L['Keyboard dictionary has been wiped.'] = 'Le dictionnaire du clavier a été effacé.';
L['Keyboard layout has been updated.'] = 'La disposition du clavier a été mise à jour.';
L['Large'] = 'Grand';
L['Layout "%s" does not exist.'] = "La disposition « %s » n'existe pas.";
L['Left Stick X'] = 'Stick gauche X';
L['Left Stick Y'] = 'Stick gauche Y';
L['Left Trigger'] = 'Gâchette gauche';
L['Modifier condition of the element. Accepts pairs of a macro condition and a modifier.'] = "Condition de modificateur de l'élément. Accepte des paires composées d'une condition de macro et d'un modificateur.";
L['Module selection now lives in the AddOns list; your modules were restored there.'] = 'La sélection des modules se fait désormais dans la liste des AddOns ; tes modules y ont été restaurés.';
L['No active config found.'] = 'Aucune configuration active trouvée.';
L['No connected devices found.'] = 'Aucun appareil connecté trouvé.';
L['NoCombat'] = 'Hors combat';
L['Nomod'] = 'Sans modificateur';
L['Normal scale.'] = 'Échelle normale.';
L['Off'] = 'Désactivé';
L['Page number to forward to the response handler.'] = 'Numéro de page à transmettre au gestionnaire de réponse.';
L['Petring'] = 'Menu radial du familier';
L['Ping'] = 'Signal';
L['Player'] = 'Joueur';
L['Player action bar setup.'] = "Configuration de la barre d'action du joueur.";
L['Player is in a pet battle.'] = 'Le joueur est dans un combat de mascottes.';
L['Possess bar is visible, such as Mind Control or Eyes of the Beast.'] = 'La barre de possession est visible, par exemple avec Contrôle mental ou Œil de la bête.';
L['Prefix for matching a modifier being held.'] = 'Préfixe correspondant à un modificateur maintenu.';
L['Preset %s cannot be modified.'] = 'Le préréglage %s ne peut pas être modifié.';
L['Preset %s has been applied.'] = 'Le préréglage %s a été appliqué.';
L['Preset %s has been created.'] = 'Le préréglage %s a été créé.';
L['Preset %s has been deleted.'] = 'Le préréglage %s a été supprimé.';
L['Preset %s is not a valid layout.'] = "Le préréglage %s n'est pas une disposition valide.";
L['Preset icon cannot be empty.'] = "L'icône du préréglage ne peut pas être vide.";
L['Preset key %s already exists.'] = 'La clé de préréglage %s existe déjà.';
L['Preset key cannot be empty.'] = 'La clé du préréglage ne peut pas être vide.';
L['Preset key is unchanged.'] = 'La clé du préréglage est inchangée.';
L['Preset name cannot be empty.'] = 'Le nom du préréglage ne peut pas être vide.';
L['Raid cursor scan failed due to combat lockdown. Waiting for combat to end...'] = 'Le scan du curseur de raid a échoué à cause du verrouillage en combat. En attente de la fin du combat...';
L['Redirect'] = 'Redirection';
L['Reduce Camera Motion'] = 'Réduire les mouvements de la caméra';
L['Removed bindings that cannot be used: %s'] = 'Raccourcis inutilisables supprimés : %s';
L['Requires |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r to control each button individually.'] = 'Nécessite |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r pour contrôler chaque bouton individuellement.';
L['Resolves to the current override or vehicle page.'] = 'Correspond à la page de remplacement ou de véhicule actuelle.';
L['Right'] = 'Droite';
L['Right Stick X'] = 'Stick droit X';
L['Right Stick Y'] = 'Stick droit Y';
L['Right Trigger'] = 'Gâchette droite';
L['Rings settings have been reset to default.'] = 'Les paramètres des menus radiaux ont été réinitialisés par défaut.';
L['Scales the element to the applicable scale.'] = "Met l'élément à l'échelle applicable.";
L['Selected page 1 (default)'] = 'Page 1 sélectionnée (par défaut)';
L['Selected page 2'] = 'Page 2 sélectionnée';
L['Selected page 3'] = 'Page 3 sélectionnée';
L['Selected page 4'] = 'Page 4 sélectionnée';
L['Selected page 5'] = 'Page 5 sélectionnée';
L['Selected page 6'] = 'Page 6 sélectionnée';
L['Sends the resulting page to the response handler for post-processing.'] = 'Envoie la page obtenue au gestionnaire de réponse pour post-traitement.';
L['Sets or unsets applicable bindings to the element.'] = "Assigne ou retire les raccourcis applicables à l'élément.";
L['Sets the height of the texture to the applicable value.'] = 'Règle la hauteur de la texture sur la valeur applicable.';
L['Sets the resulting page to the action headers, which in turn update the action buttons.'] = "Applique la page obtenue aux en-têtes d'action, qui mettent à leur tour à jour les boutons d'action.";
L['Sets the visibility of all action bar components based on the result of the condition.'] = "Règle la visibilité de tous les composants de barre d'action selon le résultat de la condition.";
L['Sets the width of the texture to the applicable value.'] = 'Règle la largeur de la texture sur la valeur applicable.';
L['Settings have been reset to default.'] = 'Les paramètres ont été réinitialisés par défaut.';
L['Shift'] = 'Maj';
L['Shorthand for no modifiers.'] = 'Abréviation pour aucun modificateur.';
L['Shorthand for the Alt modifier.'] = 'Abréviation pour le modificateur Alt.';
L['Shorthand for the Ctrl modifier.'] = 'Abréviation pour le modificateur Ctrl.';
L['Shorthand for the Shift modifier.'] = 'Abréviation pour le modificateur Maj.';
L['Show Buffs'] = 'Afficher les améliorations';
L['Show Debuffs'] = 'Afficher les affaiblissements';
L['Show the action bar(s).'] = "Affiche la ou les barres d'action.";
L['Show the element.'] = "Affiche l'élément.";
L['Shows or hides the element based on the condition.'] = "Affiche ou masque l'élément selon la condition.";
L['Skipped layout element %s: %s'] = 'Élément de disposition %s ignoré : %s';
L['Snap'] = 'Aimantation';
L['Stance/Form 1'] = 'Posture/Forme 1';
L['Stance/Form 2'] = 'Posture/Forme 2';
L['Stance/Form 3'] = 'Posture/Forme 3';
L['Stance/Form 4'] = 'Posture/Forme 4';
L['States'] = 'États';
L['Static page number to swap to.'] = 'Numéro de page statique vers lequel basculer.';
L['Swaps the buttons to show the applicable modifier.'] = 'Bascule les boutons pour afficher le modificateur applicable.';
L['Tapping the same modifier twice needs the Doubled Bar option enabled.'] = "Taper deux fois le même modificateur nécessite l'activation de l'option Barre doublée.";
L['Temporarily shapeshifted, but not forms or stances that have their own action bar.'] = "Métamorphose temporaire, hors formes ou postures disposant de leur propre barre d'action.";
L['TextureAtlas'] = "Texture d'atlas";
L['TextureID'] = 'ID de texture';
L['TexturePath'] = 'Chemin de texture';
L['That button is reserved for %s.'] = 'Ce bouton est réservé à %s.';
L['The import data contains some outdated content. It will not be imported.'] = "Les données d'importation contiennent du contenu obsolète. Elles ne seront pas importées.";
L['The import data is invalid.'] = "Les données d'importation sont invalides.";
L['The resulting page number to set on the action headers.'] = "Le numéro de page obtenu à appliquer aux en-têtes d'action.";
L['The resulting value from the condition handler.'] = 'La valeur renvoyée par le gestionnaire de condition.';
L['The same modifier twice is its doubled bar, reached by double tapping it.'] = 'Le même modificateur deux fois désigne sa barre doublée, accessible en le tapant deux fois.';
L['This action will remove all your saved settings and reload your interface.'] = 'Cette action supprimera tous tes paramètres enregistrés et rechargera ton interface.';
L['Those modifiers do not form a layer that can be bound.'] = 'Ces modificateurs ne forment pas une couche pouvant recevoir des raccourcis.';
L['Timeout'] = 'Délai';
L['Tints the texture with the applicable color.'] = 'Teinte la texture avec la couleur applicable.';
L['TouchPad X'] = 'Pavé tactile X';
L['TouchPad Y'] = 'Pavé tactile Y';
L['Unknown command |cFF00FFFF%s|r.'] = 'Commande inconnue |cFF00FFFF%s|r.';
L['Usage: |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r'] = 'Utilisation : |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r';
L['Validating preset %s...'] = 'Validation du préréglage %s...';
L['Value %s set at %s.'] = 'Valeur %s définie à %s.';
L['Value found for %s:'] = 'Valeur trouvée pour %s :';
L['Value not found for %s.'] = 'Valeur introuvable pour %s.';
L['Variable |cFFFFFFFF%s|r reset to default.'] = 'Variable |cFFFFFFFF%s|r réinitialisée par défaut.';
L['Variable |cFFFFFFFF%s|r updated to:'] = 'Variable |cFFFFFFFF%s|r mise à jour :';
L['Vehicle'] = 'Véhicule';
L['Vehicle UI is active.'] = "L'interface de véhicule est active.";
L['VehicleL'] = 'Véhicule gauche';
L['VehicleR'] = 'Véhicule droit';
L['Watchbar'] = 'Barre de suivi';
L['Your gamepad configuration has changed.'] = 'La configuration de ta manette a changé.';
---------------------------------------------------------------
-- Additional block entries (multi-line values)
---------------------------------------------------------------
L['A simple value (number, string, boolean) to forward to the response handler where the real action page number is calculated.'] = [[Une valeur simple (nombre, chaîne, booléen) à transmettre au gestionnaire de réponse, où le véritable numéro de page d'action est calculé.]];
L['An override bar is active, can use either vehicle UI or an unskinned override bar.'] = [[Une barre de remplacement est active ; peut utiliser l'interface de véhicule ou une barre de remplacement sans habillage.]];
L['Binding override condition of the element. Accept pairs of a macro condition and an override state, or a single override state.'] = [[Condition de remplacement des raccourcis de l'élément. Accepte des paires composées d'une condition de macro et d'un état de remplacement, ou un seul état de remplacement.]];
L['Dynamic will use the button set that does not conflict with your |cff0070ddL[Target Unit Frames (Hold)]|r binding.'] = [[« Dynamique » utilisera le jeu de boutons qui n'entre pas en conflit avec ton raccourci |cff0070ddL[Target Unit Frames (Hold)]|r.]];
L['E.g. |cff0070dd[group:party] party1-4, player [] player|r watches your party while grouped, otherwise only yourself.'] = [[Ex. : |cff0070dd[group:party] party1-4, player [] player|r surveille ton groupe quand tu es groupé, sinon uniquement toi-même.]];
L['Error while compiling:\n%s'] = [[Erreur lors de la compilation :
%s]];
L['Failed to load %s. Reason: %s\nPlease check your installation.'] = [[Échec du chargement de %s. Raison : %s
Vérifie ton installation.]];
L['Failed to set binding %s to %s.\nPlease report this bug using in-game customer support.\nSteps to resolve for now:\n1. Backup bindings.\n2. Exit the game completely.\n3. Remove WTF/Account/%s/bindings-cache.wtf.\n4. Restart the game and restore bindings from backup.'] = [[Impossible d'assigner le raccourci %s à %s.
Signale ce bug via l'assistance clientèle en jeu.
Étapes pour résoudre le problème en attendant :
1. Sauvegarde tes raccourcis.
2. Quitte complètement le jeu.
3. Supprime WTF/Account/%s/bindings-cache.wtf.
4. Relance le jeu et restaure les raccourcis depuis la sauvegarde.]];
L['File condition of the texture. Accepts pairs of a macro condition and an atlas name or texture path, or a single atlas name or texture path.'] = [[Condition de fichier de la texture. Accepte des paires composées d'une condition de macro et d'un nom d'atlas ou d'un chemin de texture, ou un seul nom d'atlas ou chemin de texture.]];
L['Global condition of the action bar page. Accepts pairs of a macro condition and a page number, or a single page number.'] = [[Condition globale de la page de barre d'action. Accepte des paires composées d'une condition de macro et d'un numéro de page, ou un seul numéro de page.]];
L['Global post-processing in Lua of the action bar page condition. This is shared across all action bars and systems. Restricted environment API only.'] = [[Post-traitement global en Lua de la condition de page de barre d'action. Il est partagé entre toutes les barres d'action et tous les systèmes. API de l'environnement restreint uniquement.]];
L['Height condition of the texture. Accepts pairs of a macro condition and a height, or a single height.'] = [[Condition de hauteur de la texture. Accepte des paires composées d'une condition de macro et d'une hauteur, ou une seule hauteur.]];
L['Invalid item removed from %s:\nID: %s\nLink: %s'] = [[Objet invalide retiré de %s :
ID : %s
Lien : %s]];
L['Invalid raid cursor filter:\n%s\nThe default filter has been applied.'] = [[Filtre du curseur de raid invalide :
%s
Le filtre par défaut a été appliqué.]];
L['Invalid spell removed from %s:\nID: %s\nLink: %s'] = [[Sort invalide retiré de %s :
ID : %s
Lien : %s]];
L['Method execution failed in %s handler:\n%s'] = [[Échec de l'exécution de la méthode dans le gestionnaire %s :
%s]];
L['Opacity condition of the element. Accepts pairs of a macro condition and an opacity in percentage, or a single opacity value.'] = [[Condition d'opacité de l'élément. Accepte des paires composées d'une condition de macro et d'une opacité en pourcentage, ou une seule valeur d'opacité.]];
L['Page condition of the element. Accepts pairs of a macro condition and a page identifier, or a single page number.'] = [[Condition de page de l'élément. Accepte des paires composées d'une condition de macro et d'un identifiant de page, ou un seul numéro de page.]];
L['Raid cursor filter failed a test:\n%s\nThe default filter has been applied.'] = [[Le filtre du curseur de raid a échoué à un test :
%s
Le filtre par défaut a été appliqué.]];
L['Scale condition of the element. Accepts pairs of a macro condition and a scale in percentage, or a single scale value.'] = [[Condition d'échelle de l'élément. Accepte des paires composées d'une condition de macro et d'une échelle en pourcentage, ou une seule valeur d'échelle.]];
L['Script execution failed in %s handler:\n%s'] = [[Échec de l'exécution du script dans le gestionnaire %s :
%s]];
L['Shows the applicable atlas or texture file. A value containing a slash is a texture path, anything else is an atlas name.'] = [[Affiche l'atlas ou le fichier de texture applicable. Une valeur contenant une barre oblique est un chemin de texture, tout le reste est un nom d'atlas.]];
L['Swaps the buttons to the applicable page, with the formula:\nslotID = (page - 1) * slots + offset + i'] = [[Bascule les boutons vers la page applicable, selon la formule :
slotID = (page - 1) * slots + offset + i]];
L['Takes the format of...\n|cFF3FC7EB[condition] Preset Name; nil|r\n\nAuto-saved presets are named "Character (Specialization) Realm", using class instead of specialization on Classic.\n\nThe preset loads outside of combat when the condition applies. Character presets take precedence over device presets.'] = [[Prend le format...
|cFF3FC7EB[condition] Nom du préréglage; nil|r

Les préréglages enregistrés automatiquement sont nommés « Personnage (Spécialisation) Royaume », avec la classe à la place de la spécialisation sur Classic.

Le préréglage se charge hors combat quand la condition s'applique. Les préréglages de personnage ont priorité sur les préréglages d'appareil.]];
L['Takes the format of...\n|cff0070dd[condition] angle; nil|r\n...where each condition/angle is separated by a semicolon, and "nil" clears the override.'] = [[Prend le format...
|cff0070dd[condition] angle; nil|r
...où chaque condition/angle est séparé par un point-virgule, et « nil » efface le remplacement.]];
L['Takes the format of...\n|cff0070dd[condition] bindingID; nil|r\n...where each condition/binding is separated by a semicolon, and "nil" clears the override.'] = [[Prend le format...
|cff0070dd[condition] bindingID; nil|r
...où chaque condition/raccourci est séparé par un point-virgule, et « nil » efface le remplacement.]];
L['Vertex color condition of the texture. Accepts pairs of a macro condition and a hexadecimal color, or a single color.'] = [[Condition de couleur de sommet de la texture. Accepte des paires composées d'une condition de macro et d'une couleur hexadécimale, ou une seule couleur.]];
L['Visibility condition of the element. Accepts pairs of a macro condition and a visibility state, or a single visibility state.'] = [[Condition de visibilité de l'élément. Accepte des paires composées d'une condition de macro et d'un état de visibilité, ou un seul état de visibilité.]];
L['Width condition of the texture. Accepts pairs of a macro condition and a width, or a single width.'] = [[Condition de largeur de la texture. Accepte des paires composées d'une condition de macro et d'une largeur, ou une seule largeur.]];
L['|cff0070ddL[Aim With Reticle]|r targets the unit under the reticle on release, unless a hotkey was pressed.'] = '|cff0070ddL[Aim With Reticle]|r cible l\'unité sous le réticule au relâchement, sauf si une touche rapide a été pressée.';
L['|cff0070ddnode|r is the current frame under scrutinization.\n|cff0070ddunit|r is the current unit ID for the frame.'] = [[|cff0070ddnode|r est le cadre en cours d'examen.
|cff0070ddunit|r est l'ID d'unité actuel du cadre.]];
---------------------------------------------------------------
-- Option values
---------------------------------------------------------------
L['ADD'] = 'Additif';
L['BACKGROUND'] = 'Arrière-plan';
L['BLEND'] = 'Fondu';
L['BOTTOM'] = 'Bas';
L['BOTTOMLEFT'] = 'Bas gauche';
L['BOTTOMRIGHT'] = 'Bas droite';
L['CENTER'] = 'Centre';
L['DIALOG'] = 'Dialogue';
L['DOWN'] = 'Bas';
L['FULLSCREEN'] = 'Plein écran';
L['FULLSCREEN_DIALOG'] = 'Dialogue plein écran';
L['HIGH'] = 'Haut';
L['HORIZONTAL'] = 'Horizontal';
L['KBM'] = 'Clavier et souris';
L['LEFT'] = 'Gauche';
L['LOW'] = 'Bas';
L['MEDIUM'] = 'Moyen';
L['MONOCHROME'] = 'Monochrome';
L['OUTLINE'] = 'Contour';
L['RIGHT'] = 'Droite';
L['THICKOUTLINE'] = 'Contour épais';
L['TOOLTIP'] = 'Infobulle';
L['TOP'] = 'Haut';
L['TOPLEFT'] = 'Haut gauche';
L['TOPRIGHT'] = 'Haut droite';
L['UP'] = 'Haut';
L['VERTICAL'] = 'Vertical';
L['ALT'] = 'Alt';
L['CTRL'] = 'Ctrl';
L['SHIFT'] = 'Maj';
L['ALT-CTRL'] = 'Alt-Ctrl';
L['ALT-SHIFT'] = 'Alt-Maj';
L['CTRL-SHIFT'] = 'Ctrl-Maj';
---------------------------------------------------------------
-- Cluster designs
---------------------------------------------------------------
L['Beveled Silver'] = 'Argent biseauté';
L['Round Silver'] = 'Argent rond';
L['Round Gold'] = 'Or rond';
L['Hex Gold'] = 'Or hexagonal';
L['Squared Gold'] = 'Or carré';
L['Cluster - %s'] = 'Cluster - %s';
L['Cluster - Orthodox'] = 'Cluster - Orthodoxe';
L['Cluster Design'] = 'Style du cluster';
L['Choose the shape and finish of the cluster buttons. Gold designs also style the pet ring.'] = 'Choisis la forme et la finition des boutons du cluster. Les styles dorés habillent aussi le menu radial du familier.';
L['Cooldown Swipe Color'] = 'Couleur de balayage du temps de recharge';
L['Color and opacity of regular cooldown and swing timer shading.'] = "Couleur et opacité de l'ombrage des temps de recharge normaux et du minuteur d'attaque.";
L['Global Cooldown Swipe Color'] = 'Couleur de balayage du temps de recharge global';
L['Color and opacity of the global cooldown shading on cluster buttons.'] = "Couleur et opacité de l'ombrage du temps de recharge global sur les boutons du cluster.";

---------------------------------------------------------------
-- Setup guide, shortcuts and paging
---------------------------------------------------------------
L['%d buttons'] = '%d boutons';
L['%d degrees'] = '%d degrés';
L['%s held'] = '%s maintenu';
L['%s in that order'] = '%s dans cet ordre';
L['A button is one line: its name, x and y, then optional anchors and settings.'] = 'Un bouton tient sur une ligne : son nom, x et y, puis les ancres et réglages facultatifs.';
L['A button prompt appears on each unit frame.'] = "Une invite de bouton apparaît sur chaque cadre d'unité.";
L['A classic keyboard. The d-pad moves between keys.'] = "Un clavier classique. La croix directionnelle passe d'une touche à l'autre.";
L['A cursor appears on your unit frames.'] = "Un curseur apparaît sur tes cadres d'unité.";
L['A good second targeting button, or the main one in relaxed play.'] = 'Un bon bouton de ciblage secondaire, ou le principal en jeu décontracté.';
L['A loot window you step through with the d-pad.'] = 'Une fenêtre de butin que tu parcours avec la croix directionnelle.';
L['A position is written as anchor, x and y. A second anchor before x is the anchor on the parent.'] = "Une position s'écrit ancre, x et y. Une seconde ancre avant x est l'ancre sur le parent.";
L['A short briefing when you learn an ability.'] = 'Un bref exposé quand tu apprends une capacité.';
L['A short press of Target Friendly (Hold) or Target Hostile (Hold) selects the nearest friend or enemy. A longer hold only aims.'] = [[Un appui court sur Cibler un allié (maintenir) ou Cibler un ennemi (maintenir) sélectionne l'allié ou l'ennemi le plus proche. Un maintien plus long ne fait que viser.]];
L['A short press targets the nearest enemy.'] = "Un appui court cible l'ennemi le plus proche.";
L['A short press targets the nearest friend.'] = "Un appui court cible l'allié le plus proche.";
L['Action Bar Paging Ranges'] = "Plages de pagination des barres d'actions";
L['Action Bar Paging Sets'] = "Jeux de pagination des barres d'actions";
L['Action Page %d'] = "Page d'action %d";
L['Add this modifier to the ones held, or take it away.'] = 'Ajoute ce modificateur à ceux maintenus, ou le retire.';
L['After %s is pressed, the bright buttons do something else until it is pressed again. The rest keep their binding.'] = [[Après un appui sur %s, les boutons en surbrillance font autre chose jusqu'à un nouvel appui. Les autres gardent leur raccourci.]];
L['Aim'] = 'Viser';
L['Aim at enemies with the reticle. Release to target the one it picked.'] = "Vise les ennemis avec le réticule. Relâche pour cibler celui qu'il a choisi.";
L['Aim at friends with the reticle. Release to target the one it picked.'] = "Vise les alliés avec le réticule. Relâche pour cibler celui qu'il a choisi.";
L['An element starts with its type and name. Settings follow as name = value, and only those that differ from the default are listed.'] = [[Un élément commence par son type et son nom. Les réglages suivent sous la forme nom = valeur, et seuls ceux qui diffèrent de la valeur par défaut sont listés.]];
L['and %d more'] = 'et %d de plus';
L['Apply all'] = 'Tout appliquer';
L['Backpedal Threshold'] = 'Seuil de marche arrière';
L['Bar page'] = 'Page de barre';
L['Below this value, your character walks backwards and keeps facing ahead.\nWhen set to zero, always turn around.'] = [[En dessous de cette valeur, ton personnage recule en continuant de regarder devant.
Réglé sur zéro, il fait toujours demi-tour.]];
L['Binding this button carries while the shortcuts binding is held.'] = 'Raccourci que porte ce bouton tant que le raccourci « Raccourcis » est maintenu.';
L['Bindings the buttons carry while the shortcuts binding is held.'] = 'Raccourcis que portent les boutons tant que le raccourci « Raccourcis » est maintenu.';
L['Blank'] = 'Vierge';
L['Both hold buttons are on the left side. Your left hand swaps sets and your right hand presses.'] = 'Les deux boutons de maintien sont à gauche. Ta main gauche change de jeu et ta main droite appuie.';
L['Both Target Holds Open Shortcuts'] = 'Les deux ciblages maintenus ouvrent les Raccourcis';
L['Bound to'] = 'Attribué à';
L['Choose Binding'] = 'Choisir le raccourci';
L['Choose your features'] = 'Choisis tes fonctionnalités';
L['Clears all gamepad bindings, including the game defaults. The menu button and your mouse clicks stay, and keyboard bindings are left as they are.'] = [[Efface tous les raccourcis de la manette, y compris ceux du jeu par défaut. Le bouton de menu et tes clics de souris restent, et les raccourcis clavier ne changent pas.]];
L['Click'] = 'Clic';
L['Click buttons'] = 'Boutons de clic';
L['Closes the menu or window.'] = 'Ferme le menu ou la fenêtre.';
L['ConsolePort has %d settings. Only these differ from the defaults on your gamepad.'] = 'ConsolePort a %d réglages. Seuls ceux-ci diffèrent des valeurs par défaut pour ta manette.';
L['ConsolePort has %d settings. Your gamepad uses the default for every one of them, so there is nothing to apply here.'] = [[ConsolePort a %d réglages. Ta manette utilise la valeur par défaut pour chacun d'eux, il n'y a donc rien à appliquer ici.]];
L['Context'] = 'Contexte';
L['Controls when pulling the movement stick back turns your character around. Expressed as a fraction of your total movement stick radius.'] = [[Détermine quand tirer le stick de déplacement vers l'arrière fait faire demi-tour à ton personnage. Exprimé en fraction du rayon total de ton stick de déplacement.]];
L['Custom slot ranges used as paging targets.'] = "Plages d'emplacements personnalisées utilisées comme cibles de pagination.";
L['Customizable bindings for your gamepad. Every bar pages as a set.'] = 'Raccourcis personnalisables pour ta manette. Toutes les barres changent de page ensemble.';
L['Customizable bindings for your gamepad. Only the main bar pages.'] = 'Raccourcis personnalisables pour ta manette. Seule la barre principale change de page.';
L['Detected'] = 'Détecté';
L['Doubled bar of %s'] = 'Barre doublée de %s';
L['Enemies'] = 'Ennemis';
L['Every cable can be moved later in Settings, under Action Bar Paging.'] = "Chaque câble peut être déplacé plus tard dans les Paramètres, sous Pagination des barres d'actions.";
L['Every element of the layout as text. Edit it, then save to rebuild the action bars from it.'] = [[Tous les éléments de la disposition sous forme de texte. Modifie-le, puis enregistre pour reconstruire les barres d'actions à partir de celui-ci.]];
L['Face the enemy you want. The one nearest the middle of the cone is picked.'] = "Fais face à l'ennemi voulu. Celui le plus proche du milieu du cône est choisi.";
L['Fade out the action bars while the legend is shown.'] = "Estompe les barres d'actions tant que la légende est affichée.";
L['First hold button'] = 'Premier bouton de maintien';
L['For your %s'] = 'Pour ta %s';
L['Gamepad Backend'] = 'Backend de manette';
L['Give every button the binding it carries by default.'] = "Donne à chaque bouton le raccourci qu'il porte par défaut.";
L['Held together with Target Friendly, it opens the shortcuts.'] = 'Maintenu avec Cibler un allié, il ouvre les raccourcis.';
L['Held together with Target Hostile, it opens the shortcuts.'] = 'Maintenu avec Cibler un ennemi, il ouvre les raccourcis.';
L['Hide Action Bars Behind Legend'] = "Masquer les barres d'actions derrière la légende";
L['Highlights the pick. Release to change your target.'] = 'Met le choix en surbrillance. Relâche pour changer de cible.';
L['Hold'] = 'Maintenir';
L['Hold %s and press %s or %s to change the bar page.'] = 'Maintiens %s et appuie sur %s ou %s pour changer de page de barre.';
L['Hold %s and press up or down to scroll a list.'] = 'Maintiens %s et appuie sur haut ou bas pour faire défiler une liste.';
L['Hold %s and use the d-pad to shift the pointer slightly.'] = 'Maintiens %s et utilise la croix directionnelle pour déplacer légèrement le pointeur.';
L['Hold and click'] = 'Maintien et clic';
L['Hold buttons'] = 'Boutons de maintien';
L['Hold buttons are your modifiers: hold one and every button swaps to another set. Click buttons are your mouse clicks. Pick a preset, or set each button yourself on the right.'] = [[Les boutons de maintien sont tes modificateurs : maintiens-en un et tous les boutons passent à un autre jeu. Les boutons de clic sont tes clics de souris. Choisis un préréglage, ou définis chaque bouton toi-même à droite.]];
L['Hold one and the bar shows the spells of that set.'] = 'Maintiens-en un et la barre affiche les sorts de ce jeu.';
L['Hold the button of a ring to show it.'] = "Maintiens le bouton d'un menu radial pour l'afficher.";
L['Hold to continue'] = 'Maintiens pour continuer';
L['Hold to go back'] = 'Maintiens pour revenir';
L['Holding %s'] = 'Maintien de %s';
L['Holding Target Friendly and Target Hostile at the same time counts as holding the shortcuts binding.'] = 'Maintenir Cibler un allié et Cibler un ennemi en même temps revient à maintenir le raccourci « Raccourcis ».';
L['How fast the stick zooms the camera, in yards per second at full tilt.'] = 'Vitesse à laquelle le stick zoome la caméra, en mètres par seconde à pleine inclinaison.';
L['How it works'] = 'Fonctionnement';
L['How you target'] = 'Ta façon de cibler';
L['How your bars change'] = 'Comment tes barres changent';
L['If a line cannot be read, nothing is applied and the line is selected.'] = "Si une ligne ne peut pas être lue, rien n'est appliqué et la ligne est sélectionnée.";
L['In combat you always strafe and walk backwards, so you keep facing ahead. Out of combat you run where the stick points.'] = [[En combat, tu fais toujours des pas chassés et tu recules, ce qui te permet de regarder devant. Hors combat, tu cours là où pointe le stick.]];
L['Keep the binding this button carries now.'] = 'Garder le raccourci que ce bouton porte actuellement.';
L['Keyboard keys'] = 'Touches clavier';
L['Keys sent by paddles or remapping software show up here.'] = "Les touches envoyées par les palettes ou les logiciels de réaffectation s'affichent ici.";
L['Layout Text'] = 'Texte de la disposition';
L['Left click'] = 'Clic gauche';
L['Left stick'] = 'Stick gauche';
L['Left stick click is your left click. Right stick click is your right click.'] = 'Le clic du stick gauche est ton clic gauche. Le clic du stick droit est ton clic droit.';
L['Legend Delay'] = 'Délai de la légende';
L['Line %d: %s'] = 'Ligne %d : %s';
L['LT, RT and both together each hold a bar of eight buttons. The d-pad alone is a quick bar. LB and RB target friends and enemies, and held together they open the shortcuts.'] = [[LT, RT et les deux ensemble portent chacun une barre de huit boutons. La croix directionnelle seule est une barre rapide. LB et RB ciblent les alliés et les ennemis, et maintenus ensemble ils ouvrent les raccourcis.]];
L['Most gamepads play well on the default settings. Some work better with a few of them changed. Continue without applying to keep your own.'] = [[La plupart des manettes fonctionnent bien avec les réglages par défaut. Certaines marchent mieux avec quelques-uns modifiés. Continue sans appliquer pour garder les tiens.]];
L['Move both sticks and press each button. Everything the game receives lights up here.'] = "Bouge les deux sticks et appuie sur chaque bouton. Tout ce que le jeu reçoit s'allume ici.";
L['Native'] = 'Natif';
L['Never strafes or walks backwards. You always run where the stick points.'] = 'Jamais de pas chassés ni de marche arrière. Tu cours toujours là où pointe le stick.';
L['New abilities'] = 'Nouvelles capacités';
L['No button changes the bar page yet. Bind %s to change it.'] = 'Aucun bouton ne change encore de page de barre. Attribue %s pour en changer.';
L['No buttons bound. Build your own from scratch.'] = 'Aucun raccourci attribué. Construis les tiens de zéro.';
L['No free macro slot for %s.'] = 'Aucun emplacement de macro libre pour %s.';
L['none'] = 'aucun';
L['None of these has a button yet. Pick one to see how it works and to give it a button.'] = "Aucun de ceux-ci n'a encore de bouton. Choisis-en un pour voir comment il fonctionne et lui donner un bouton.";
L['Not bound'] = 'Non attribué';
L['Not installed'] = 'Non installé';
L['Not moved yet'] = 'Pas encore bougé';
L['Nothing held'] = 'Rien de maintenu';
L['Now'] = 'Actuel';
L['Nudge'] = 'Coup de pouce';
L['Number of action bar pages the previous and next page bindings step through, starting from the first.'] = "Nombre de pages de barre d'action que parcourent les raccourcis page suivante et précédente, à partir de la première.";
L['Off after reload'] = 'Désactivé après rechargement';
L['On'] = 'Activé';
L['One bar for each stance or form'] = 'Une barre pour chaque posture ou forme';
L['One hold button under each index finger. Your bumpers stay free for other bindings.'] = "Un bouton de maintien sous chaque index. Tes boutons d'épaule restent libres pour d'autres raccourcis.";
L['One set of bars. Only the main bar changes, for stances, vehicles and possession.'] = 'Un seul jeu de barres. Seule la barre principale change, pour les postures, les véhicules et la possession.';
L['Open a menu'] = 'Ouvrir un menu';
L['Opens the menu of an item or spell.'] = "Ouvre le menu d'un objet ou d'un sort.";
L['Paddles %d to %d as keys'] = 'Palettes %d à %d comme touches';
L['Paging rules of action bars.'] = "Règles de pagination des barres d'actions.";
L['Pick a starting layout'] = 'Choisis une disposition de départ';
L['Pick a style or set the two angles yourself. Highlight a style and move the left stick to try it.'] = [[Choisis un style ou règle les deux angles toi-même. Mets un style en surbrillance et bouge le stick gauche pour l'essayer.]];
L['Pick your gamepad'] = 'Choisis ta manette';
L['Picks a friend near you, then the next one along.'] = 'Choisit un allié près de toi, puis le suivant.';
L['Picks the enemy nearest the middle of your view, then the next one along.'] = "Choisit l'ennemi le plus proche du milieu de ta vue, puis le suivant.";
L['Pings, your buffs, loot rolls and items, on one button.'] = 'Signaux, tes améliorations, jets de butin et objets, sur un seul bouton.';
L['Place a spell'] = 'Placer un sort';
L['Press'] = 'Appuyer';
L['Press %s or %s to change the bar page.'] = 'Appuie sur %s ou %s pour changer de page de barre.';
L['Press it with the cursor on a spell or item, then choose Place on action bar.'] = "Appuie dessus avec le curseur sur un sort ou un objet, puis choisis Placer sur la barre d'action.";
L['Press it with the cursor on an item or spell to put it on a ring.'] = 'Appuie dessus avec le curseur sur un objet ou un sort pour le mettre dans un menu radial.';
L['Press it with the cursor on an item or spell to see what you can do with it.'] = 'Appuie dessus avec le curseur sur un objet ou un sort pour voir ce que tu peux en faire.';
L['Press the buttons shown on your target.'] = 'Appuie sur les boutons affichés sur ta cible.';
L['Press the shortcuts binding once to turn shortcuts on and again to turn them off, in place of holding it.'] = [[Appuie une fois sur le raccourci « Raccourcis » pour activer les raccourcis et une seconde fois pour les désactiver, au lieu de le maintenir.]];
L['Quick menu'] = 'Menu rapide';
L['Range'] = 'Portée';
L['Recommended as the main targeting button for most players.'] = 'Recommandé comme bouton de ciblage principal pour la plupart des joueurs.';
L['Recommended settings'] = 'Réglages recommandés';
L['Replace your gamepad bindings and action bar paging with %s?'] = "Remplacer les raccourcis de ta manette et la pagination des barres d'actions par %s ?";
L['Right click'] = 'Clic droit';
L['Right stick'] = 'Stick droit';
L['Right stick click is your left click. Left stick click is your right click.'] = 'Le clic du stick droit est ton clic gauche. Le clic du stick gauche est ton clic droit.';
L["Same buttons as the game's own gamepad mode. LT and RT hold your spell bars."] = 'Les mêmes boutons que le mode manette du jeu. LT et RT portent tes barres de sorts.';
L['Scroll'] = 'Défilement';
L['Second hold button'] = 'Second bouton de maintien';
L['Seconds the shortcuts are held before the legend appears. A quick press shows nothing.'] = "Secondes pendant lesquelles les raccourcis sont maintenus avant que la légende apparaisse. Un appui bref n'affiche rien.";
L['Set button'] = 'Définir le bouton';
L['Sets every line on the right at once.'] = "Règle toutes les lignes à droite d'un coup.";
L['Settings of features that are off are set as well.'] = 'Les réglages des fonctionnalités désactivées sont aussi définis.';
L['Shortcut on %s'] = 'Raccourci sur %s';
L['Shortcuts'] = 'Raccourcis';
L['Show Legend'] = 'Afficher la légende';
L['Show what each button does while shortcuts are held.'] = 'Affiche ce que fait chaque bouton tant que les raccourcis sont maintenus.';
L['Show what the action buttons hold on this bar page. The bars stay on the page they are on.'] = "Affiche ce que portent les boutons d'action sur cette page de barre. Les barres restent sur leur page actuelle.";
L['Shows the units of your group in a ring.'] = 'Affiche les unités de ton groupe dans un menu radial.';
L['Spells and items go on the other buttons. Each hold button gives you another set.'] = 'Les sorts et les objets vont sur les autres boutons. Chaque bouton de maintien te donne un autre jeu.';
L['Spells go to the unit under the cursor while your target stays.'] = "Les sorts visent l'unité sous le curseur tandis que ta cible reste la même.";
L['Squared'] = 'Carré';
L['Stance bars'] = 'Barres de posture';
L['Stance or form'] = 'Posture ou forme';
L['Stays as it is'] = 'Reste tel quel';
L['Step from the last page to the first, and from the first page to the last.'] = 'Passe de la dernière page à la première, et de la première à la dernière.';
L['Steps between the buttons of every open window. The cursor appears when a window opens.'] = "Parcourt les boutons de chaque fenêtre ouverte. Le curseur apparaît à l'ouverture d'une fenêtre.";
L['Stick in green: you keep facing ahead and strafe.'] = 'Stick dans le vert : tu continues de regarder devant et tu fais des pas chassés.';
L['Stick in red: you turn and run that way.'] = 'Stick dans le rouge : tu te tournes et tu cours dans cette direction.';
L['Stick pulled back a little, in blue: you back up.'] = 'Stick légèrement tiré en arrière, dans le bleu : tu recules.';
L['Stick that zooms the camera in and out while shortcuts are held.'] = 'Stick qui zoome la caméra avant et arrière tant que les raccourcis sont maintenus.';
L['Strafes up to 115 degrees to each side, then turns to run where the stick points.'] = "Fait des pas chassés jusqu'à 115 degrés de chaque côté, puis se tourne pour courir là où pointe le stick.";
L['Suited to healing in a party of five.'] = 'Adapté aux soins dans un groupe de cinq.';
L['Suited to healing in a raid.'] = 'Adapté aux soins en raid.';
L['Talks to, loots or uses what you are facing, without aiming at it.'] = 'Parle à, pille ou utilise ce qui est face à toi, sans le viser.';
L['Tap'] = 'Appui court';
L['Tap Target Hold to Cycle'] = 'Appui court sur le ciblage pour alterner';
L['Test your gamepad'] = 'Teste ta manette';
L['The %s stick zooms.'] = 'Le stick %s zoome.';
L['The bar shows other buttons while this holds.'] = "La barre affiche d'autres boutons tant que cela dure.";
L['The bar shows the buttons of the vehicle.'] = 'La barre affiche les boutons du véhicule.';
L['The bar shows the spells of that stance or form.'] = 'La barre affiche les sorts de cette posture ou forme.';
L['The bar swaps to its buttons on that page.'] = 'La barre passe à ses boutons de cette page.';
L['The bar this modifier has to itself. It combines with nothing else.'] = "La barre propre à ce modificateur. Il ne se combine avec rien d'autre.";
L['The d-pad moves it from frame to frame.'] = 'La croix directionnelle le déplace de cadre en cadre.';
L["The game's own gamepad targeting: a reticle for enemies on one button."] = 'Le ciblage manette du jeu : un réticule pour les ennemis sur un bouton.';
L["The game's own gamepad targeting: a reticle for friends on one button."] = 'Le ciblage manette du jeu : un réticule pour les alliés sur un bouton.';
L['The layout cannot be rebuilt in combat.'] = 'La disposition ne peut pas être reconstruite en combat.';
L['The main action of what the cursor is on.'] = "L'action principale de ce que le curseur survole.";
L['The paging rules of the starting layout page every gamepad bar with the set.'] = 'Les règles de pagination de la disposition de départ font changer de page toutes les barres de manette ensemble.';
L['The rest stay on their defaults. Every setting is in the Settings tab, where it can be changed at any time.'] = [[Les autres gardent leurs valeurs par défaut. Chaque réglage se trouve dans l'onglet Paramètres, où tu peux le modifier à tout moment.]];
L['The second action, such as using an item.'] = 'La seconde action, comme utiliser un objet.';
L['These arrive as keyboard keys. Bind them as keys, or map them to gamepad buttons outside the game.'] = [[Ils arrivent comme des touches clavier. Attribue-les comme touches, ou associe-les à des boutons de manette en dehors du jeu.]];
L['This binds your buttons. Every button can be changed later.'] = 'Ceci attribue tes boutons. Chaque bouton peut être changé plus tard.';
L['This button keeps its own binding while shortcuts are held.'] = 'Ce bouton garde son propre raccourci tant que les raccourcis sont maintenus.';
L['This sets the button icons on screen. It does not change how your gamepad works.'] = "Ceci définit les icônes de boutons à l'écran. Cela ne change pas le fonctionnement de ta manette.";
L['Tilt the stick toward a slot, then release the button to use it.'] = "Incline le stick vers un emplacement, puis relâche le bouton pour l'utiliser.";
L['Tilt the stick toward a unit, then release to target it.'] = 'Incline le stick vers une unité, puis relâche pour la cibler.';
L['Toggle'] = 'Bascule';
L['Toggle Shortcuts'] = 'Activer/désactiver les Raccourcis';
L['Try another backend if buttons on your device are missing or merged, such as the halves of a touchpad. Reconnect the device or restart the game if the change does not take effect.'] = [[Essaie un autre backend si des boutons de ton appareil manquent ou sont fusionnés, comme les moitiés d'un pavé tactile. Reconnecte l'appareil ou redémarre le jeu si le changement ne prend pas effet.]];
L['Turn off the features you do not want. Each one can be changed later in Settings.'] = 'Désactive les fonctionnalités dont tu ne veux pas. Chacune peut être changée plus tard dans les Paramètres.';
L['Turn on or off'] = 'Activer ou désactiver';
L['Type with the sticks and the face buttons.'] = 'Écris avec les sticks et les boutons de façade.';
L['Unit frames'] = "Cadres d'unité";
L['Use this gamepad'] = 'Utiliser cette manette';
L['Use this layout'] = 'Utiliser cette disposition';
L['Use this look'] = 'Utiliser cette apparence';
L['Use this preset'] = 'Utiliser ce préréglage';
L['Use this style'] = 'Utiliser ce style';
L['Vehicle bar'] = 'Barre de véhicule';
L['What each button does on its own.'] = 'Ce que fait chaque bouton seul.';
L['What each button does when the modifiers are pressed in this order.'] = 'Ce que fait chaque bouton quand les modificateurs sont pressés dans cet ordre.';
L['What each button does while this is held.'] = 'Ce que fait chaque bouton tant que ceci est maintenu.';
L['What you can interact with is highlighted when in range.'] = 'Ce avec quoi tu peux interagir est mis en surbrillance à portée.';
L['Which input backend the game reads your gamepad through.'] = "Le backend d'entrée par lequel le jeu lit ta manette.";
L['While %s is held, the bright buttons do something else. The rest keep their binding.'] = 'Tant que %s est maintenu, les boutons en surbrillance font autre chose. Les autres gardent leur raccourci.';
L['With %s'] = 'Avec %s';
L['Words appear as you type. Pick one to finish the word.'] = 'Des mots apparaissent pendant que tu écris. Choisis-en un pour finir le mot.';
L['Wrap Around Pages'] = 'Boucler sur les pages';
L['Your bars come in three sets. Changing the bar page swaps every button to the next set.'] = 'Tes barres existent en trois jeux. Changer de page de barre fait passer tous les boutons au jeu suivant.';
L['Your bars on the left, what they change to on the right.'] = "Tes barres à gauche, ce qu'elles deviennent à droite.";
L['Your buttons can show other spells without any rebinding. A cable runs from a bar to what it shows instead, and its label says when.'] = [[Tes boutons peuvent afficher d'autres sorts sans rien réattribuer. Un câble va d'une barre à ce qu'elle affiche à la place, et son étiquette indique quand.]];
L['Your buttons will look like this'] = 'Tes boutons ressembleront à ceci';
L['Your layout put %d of these on a button. Pick one to see how it works and to give it a button.'] = [[Ta disposition a placé %d d'entre eux sur un bouton. Choisis-en un pour voir comment il fonctionne et lui donner un bouton.]];
L['Your own angles. They match none of the three styles.'] = 'Tes propres angles. Ils ne correspondent à aucun des trois styles.';
L['Your own click buttons. They match neither preset.'] = 'Tes propres boutons de clic. Ils ne correspondent à aucun préréglage.';
L['Your own hold buttons. They match neither preset.'] = 'Tes propres boutons de maintien. Ils ne correspondent à aucun préréglage.';
L['Your target changes.'] = 'Ta cible change.';
L['Zoom Speed'] = 'Vitesse du zoom';
L['Zoom Stick'] = 'Stick de zoom';
L['%s to %s'] = '%s à %s';
L['Add'] = 'Ajouter';
L['Apply'] = 'Appliquer';
L['Back'] = 'Retour';
L['Both'] = 'Les deux';
L['Cast'] = 'Lancer';
L['Friends'] = 'Amis';
L['Look'] = 'Apparence';
L['Loot'] = 'Butin';
L['Overview'] = "Vue d'ensemble";
L['Release'] = 'Relâcher';
L['Select'] = 'Sélectionner';
L['Settings'] = 'Paramètres';
L['Travel'] = 'Déplacement';

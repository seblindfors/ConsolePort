local L = select(2, ...).Locale;
---------------------------------------------------------------
-- esES Español Spanish
---------------------------------------------------------------
---------------------------------------------------------------
-- Short / curated keys
---------------------------------------------------------------
L.ACTIONBAR_FORM_ACTIVE_DESC  = 'Esta forma está actualmente activa, y tu barra de acción principal muestra las habilidades asociadas con ella.'; -- en:b400a632
L.DESC_CAMERAZOOMIN           = 'Acerca la cámara. Mantén pulsado para zoom continuo.'; -- en:55f9b91f
L.DESC_CAMERAZOOMOUT          = 'Aleja la cámara. Mantén pulsado para zoom continuo.'; -- en:a6b9d796
L.DESC_OPENALLBAGS            = 'Abre y cierra todas las bolsas.'; -- en:4a74797f
L.DESC_RING_TARGET            = 'Muestra tu grupo de unidades en un menú radial, permitiéndote fijar una unidad como objetivo con el stick radial.'; -- en:294b636e
L.DESC_TOGGLEWORLDMAP_CLASSIC = 'Alterna el mapa del mundo.'; -- en:00548e70
L.DESC_TOGGLEWORLDMAP_RETAIL  = 'Alterna el mapa del mundo y el registro de misiones combinados.'; -- en:621a94e8
L.FORMAT_HOLD_BINDING         = '%s (mantener)'; -- en:c3ecd1b3
L.FORMAT_RING_NUMERICAL       = 'Menú radial |cFF00FFFF%s|r'; -- en:68d18518
L.NAME_EASY_MOTION            = 'Marcos de unidad de objetivo (mantener)'; -- en:e6f0c131
L.NAME_INSPECT                = 'Inspeccionar'; -- en:18ca87af
L.NAME_INTERACT               = 'Interacción inteligente'; -- en:482c925f
L.NAME_PAGE_NEXT              = 'Página siguiente'; -- en:5e92f5f1
L.NAME_PAGE_PREVIOUS          = 'Página anterior'; -- en:27e16676
L.NAME_QUICK_MENU             = 'Menú rápido'; -- en:ed9a0668
L.NAME_RAID_CURSOR_FOCUS      = 'Cursor de banda (Foco)'; -- en:d350d370
L.NAME_RAID_CURSOR_TARGET     = 'Cursor de banda (Objetivo)'; -- en:8182d5d5
L.NAME_RAID_CURSOR_TOGGLE     = 'Alternar cursor de banda'; -- en:79fb9d46
L.NAME_RING_MENU              = 'Menú radial'; -- en:8d7e5939
L.NAME_RING_PET               = 'Menú radial de mascota'; -- en:8dab5a0e
L.NAME_RING_TARGET            = 'Menú radial de objetivo (mantener)'; -- en:59e8a9cb
L.NAME_RING_UTILITY           = 'Menú radial de utilidad'; -- en:96bc880d
L.NAME_SHORTCUTS              = 'Atajos (mantener)'; -- en:6a063f5e
L.NAME_TARGET_ANY             = 'Cualquier objetivo (mantener)'; -- en:a8e90f6e
L.NAME_TARGET_FRIENDLY        = 'Objetivo amistoso (mantener)'; -- en:02e85141
L.NAME_TARGET_HOSTILE         = 'Objetivo hostil (mantener)'; -- en:bc8d3927
L.NAME_TOOLBAR                = 'Alternar barra de herramientas'; -- en:06f55dd8
L.NAME_UI_CURSOR_TOGGLE       = 'Alternar cursor de interfaz'; -- en:2d6091b5
L.PROMPT_MOUSE_BINDING_PLAIN  = '%s está asignado a %s: hace clic en el mundo y actúa como %s en la interfaz mientras el cursor está activo.'; -- en:fd73841a
L.RING_EMPTY_DESC             = 'Aún no tienes ninguna habilidad en este menú radial.'; -- en:044cf09a
---------------------------------------------------------------
-- Long / curated block entries
---------------------------------------------------------------
L.ACTIONBAR_FORM_DESC = [[Activar esta forma cambiará automáticamente tu barra de acción principal para mostrar las habilidades asociadas con esta forma.

La forma comparte asignaciones con tu barra de acción principal, permitiéndote usar tus combos habituales para acceder a las habilidades en esta forma.

Cuando salgas de esta forma, tu barra de acción principal volverá a su estado anterior, mostrando tus habilidades habituales.]]; -- en:a751197a
L.ACTIONBAR_MAIN_DESC = [[La barra de acción principal es tu ubicación principal para habilidades de rotación y otras acciones de uso frecuente.

Esta barra es dinámica y puede cambiar automáticamente a diferentes páginas según tu situación actual.

Por ejemplo, la barra de acción principal cambiará a un conjunto especial de habilidades cuando entres en un vehículo, participes en una batalla de mascotas, te transformes en otra forma, entres en una postura de combate o tomes el control de otra unidad.

Esto te permite acceder a habilidades específicas del contexto sin tener que cambiar manualmente la configuración de la barra de acción.

Cuando vuelvas a tu estado normal, tus habilidades habituales reaparecerán en la barra.]]; -- en:8e47cecd
L.ACTIONBAR_PAGE_MISMATCH_DESC = [[El número de página real de una barra de acción no siempre coincide con el nombre mostrado, debido a cómo se diseñó originalmente el sistema de barras de acción.

Esta discrepancia puede ignorarse si no usas una solución de página de acción personalizada. Ambos se muestran como referencia.]]; -- en:9fd917fd
L.CLEAR_RING_TEXT = [[|cFFFFFF00Vaciar %s|r
¿Seguro que quieres vaciar el menú radial?]]; -- en:ebc807d8
L.DEFAULTS_SETTINGS_APPLIED = [[
	Se han aplicado los ajustes recomendados para tu tipo de mando (%s).
]]; -- en:16be45b5
L.DEFAULTS_SETTINGS_NOTWEAK = [[
	Tu tipo de mando (%s) no tiene ningún ajuste recomendado que aplicar.
]]; -- en:067a8a20
L.DESC_EASY_MOTION = [[
	Genera teclas rápidas de unidad para los marcos de unidad de tu pantalla,
	permitiéndote cambiar rápidamente entre objetivos amistosos.

	Para usar, mantén pulsada la asignación, luego pulsa las teclas
	indicadas sobre tu objetivo elegido y suelta
	la asignación para cambiar de objetivo.

	Esta asignación está muy recomendada para sanadores en contenido de
	5 jugadores, ya que proporciona un método extremadamente rápido para
	dirigirse a objetivos en grupos pequeños.

	En bandas, la complejidad de la entrada necesaria
	para aislar tu objetivo preferido puede ser intimidante.
	Ver «Alternar cursor de banda» para una alternativa.
]]; -- en:0f9384b6
L.DESC_EXTRAACTIONBUTTON1 = [[
	El botón de acción adicional alberga una habilidad temporal usada en
	diversas misiones, escenarios y encuentros con jefes.

	Cuando esta asignación no está configurada, el botón de acción adicional siempre
	está disponible en el menú radial de utilidad.

	Este botón aparece en tu barra de acción de mando como un botón de acción normal,
	pero no puedes cambiar su contenido.
]]; -- en:6dd42998
L.DESC_INSPECT = [[Abre el menú de unidad del objetivo, con marcas de banda mientras se mantiene un botón de selección. Usa el botón Inspeccionar del propio juego.]]; -- en:0290b557
L.DESC_INTERACT = [[Interactúa con el objetivo suave, ataca al objetivo enemigo o saquea. Mantén para alternar el saqueo automático. Usa el botón Interactuar del propio juego.]]; -- en:3b3e14ba
L.DESC_INTERACTTARGET = [[
	Te permite interactuar con PNJ y objetos del mundo del juego.

	Tiene la misma capacidad que el cursor centrado, pero no requiere que apuntes
	con el cursor o la mira directamente al objetivo.

	Los objetos interactivos se resaltan cuando están dentro del rango.
]]; -- en:b1478add
L.DESC_JUMP = [[
	También se puede usar para nadar hacia arriba bajo el agua, ascender con
	monturas voladoras y despegar o batir las alas mientras vas a lomos de dragón.

	Saltar es útil para cubrir huecos en el movimiento mientras realizas una
	acción a mano izquierda que requiere tu pulgar.

	En una configuración normal, el stick izquierdo controla tu movimiento.
	Si necesitas pulsar una combo de cruceta en movimiento,
	saltar puede servir para mantener tu impulso hacia adelante, mientras retiras
	brevemente el pulgar del stick.
]]; -- en:4c032315
L.DESC_KEY_BUTTON1 = [[
	Se usa para alternar el cursor libre, permitiéndote usar tu stick de cámara como puntero de ratón.
	Un botón simple asignado aquí también hace clic izquierdo en la interfaz mientras el cursor está activo.
]]; -- en:e0d6e796
L.DESC_KEY_BUTTON2 = [[
	Se usa para alternar el cursor centrado, permitiéndote interactuar con objetos y personajes
	del mundo del juego en una posición fija central del ratón.
	Un botón simple asignado aquí también hace clic derecho en la interfaz mientras el cursor está activo.
]]; -- en:2c3e0f5e
L.DESC_QUICK_MENU = [[
	Un menú de acceso rápido que reúne las acciones más comunes durante el juego,
	como tirar el dado para el botín de grupo, cancelar mejoras
	o usar un objeto de las bolsas.
]]; -- en:0365846b
L.DESC_RAID_CURSOR = [[
	Alterna un cursor que se ajusta a tus
	marcos de unidad en pantalla, permitiéndote curar a jugadores amistosos
	mientras mantienes otro objetivo.

	El cursor de banda también puede configurarse para apuntar directamente,
	donde mover el cursor cambiará tu objetivo actual.

	Durante su uso, el cursor de banda ocupa un conjunto de
	combinaciones de cruceta para controlar la posición del cursor.

	En modo de redirección, el cursor no redirige macros ni
	hechizos ambiguos, como el Castigo de un sacerdote.

	Ver «Marcos de unidad de objetivo» para otra opción.
]]; -- en:cacdf9c0
L.DESC_RING_CUSTOM = [[
	Un menú radial donde puedes añadir tus objetos, hechizos, macros y
	monturas para los que no quieres sacrificar espacio de barra de acción.

	Para usarlo, mantén pulsada la asignación, inclina el stick en la dirección
	del objeto que quieres seleccionar y suelta la asignación.

	Para quitar objetos, sigue la indicación de la información de objeto cuando lo tengas enfocado.
]]; -- en:159abd06
L.DESC_RING_MENU = [[
	Un menú radial que reúne paneles habituales y acciones frecuentes
	en un solo lugar para un acceso rápido.

	El menú también es accesible desde el menú del juego sin necesidad de
	una asignación separada, cambiando de página.
]]; -- en:7ee244a1
L.DESC_RING_PET = [[
	Un menú radial que te permite controlar a tu mascota actual.
]]; -- en:b1c4b5d3
L.DESC_RING_UTILITY = [[
	Un menú radial donde puedes añadir tus objetos, hechizos, macros y
	monturas para los que no quieres sacrificar espacio de barra de acción.

	Para usarlo, mantén pulsada la asignación, inclina el stick en la dirección
	del objeto que quieres seleccionar y suelta la asignación.

	Para añadir objetos al menú, sigue la indicación del cursor de interfaz,
	o coge algo con el cursor del ratón y pulsa la asignación para soltarlo en el menú.

	Para quitar objetos, sigue la indicación de la información de objeto cuando lo tengas enfocado.

	El menú radial de utilidad añade automáticamente objetos de misión y habilidades
	temporales que no hayas colocado en la barra de acción.
]]; -- en:de107e96
L.DESC_TARGETNEARESTENEMY = [[
	Alterna entre los objetivos enemigos más cercanos delante de ti.
	Sin un objetivo actual, se seleccionará el enemigo más central.
	De lo contrario, se irá pasando entre los objetivos más cercanos.

	Mantén pulsado para resaltar objetivos antes de decidir
	cambiar de objetivo.

	Recomendado para uso como asignación secundaria de selección de objetivos,
	o como asignación principal en juego casual o si
	el escaneo de objetivos requiere demasiada precisión para ser cómodo.

	No recomendado para mazmorras u otros escenarios de alta precisión.
]]; -- en:981bc29c
L.DESC_TARGETSCANENEMY = [[
	Escanea enemigos en un cono estrecho delante de ti.
	Mantén pulsado para resaltar objetivos antes de decidir
	cambiar de objetivo.

	Especialmente útil para cambiar rápidamente de objetivos
	en combate con alta precisión.

	La prioridad de objetivo está sesgada hacia el apuntado, es decir, el
	objetivo más cercano al centro del cono se selecciona
	primero. Esto puede priorizar un
	objetivo distante sobre uno más cercano, si el objetivo distante
	está más cerca del centro del cono.

	Recomendado como asignación principal de selección de objetivos para la mayoría de jugadores.
]]; -- en:2de05bb9
L.DESC_TARGET_ANY = [[Mantén para apuntar a cualquier unidad con la retícula, amistosa u hostil. Al soltar se fija como objetivo la unidad elegida por la retícula.]]; -- en:80342d8d
L.DESC_SHORTCUTS = [[Mientras se mantiene, un conjunto de botones lleva otras asignaciones, como la página anterior y siguiente de la barra de acción, y un stick acerca o aleja la cámara. El conjunto se elige en los ajustes.]]; -- en:96e70726
L.DESC_TARGETNEARESTFRIEND = [[Alterna entre los jugadores y personajes amistosos que tienes cerca.]]; -- en:fe545284
L.DESC_TARGET_FRIENDLY = [[Mantén para apuntar a unidades amistosas con la retícula. Una pulsación corta fija como objetivo al aliado más cercano. Mantenido junto con Objetivo hostil, abre los atajos.]]; -- en:2a10707f
L.DESC_TARGET_HOSTILE = [[Mantén para apuntar a unidades hostiles con la retícula. Una pulsación corta fija como objetivo al enemigo más cercano. Mantenido junto con Objetivo amistoso, abre los atajos.]]; -- en:a0bc0385
L.DESC_TOGGLEAUTORUN = [[
	La carrera automática hará que tu personaje siga moviéndose
	en la dirección a la que mira sin ninguna entrada por tu parte.

	La carrera automática es útil para aliviar la fatiga del pulgar durante
	largas fases de movimiento, o para liberar tu pulgar para hacer otras cosas mientras te mueves.
]]; -- en:9e97af4b
L.DESC_TOGGLEGAMEMENU = [[
	La asignación de menú gestiona todas las funcionalidades que ocurren al pulsar
	la tecla Escape en un teclado. Gestiona diferentes acciones según
	el estado actual del juego.

	Si hay acciones en curso relacionadas con hechizos o selección de objetivos,
	se cancelarán. Pulsar la asignación con un objetivo activo
	lo eliminará. Pulsar la asignación mientras lanzas un hechizo
	interrumpirá el lanzamiento.

	La asignación también gestiona otros casos según lo que esté
	mostrado actualmente en la pantalla. Por ejemplo, si hay un panel
	abierto, como el libro de hechizos, la asignación realizará la
	acción necesaria para cerrarlo u ocultarlo.

	Si no se aplica ninguno de los casos anteriores, el menú del juego se abrirá o
	se cerrará al pulsarse.
]]; -- en:adfccfe4
L.DESC_TOOLBAR = [[
	Abre la barra de herramientas de la barra de acción, que contiene el micromenú,
	los espacios de bolsas y los accesos directos.
]]; -- en:6e06df6e
L.DEVICE_DESC_PLAYSTATION4 = [[
	El mando PlayStation 4, también conocido como DualShock 4, es el mando de la generación anterior de Sony.

	Es un mando con muchas funciones, con panel táctil, controles de movimiento y soporte para todos sus botones en el juego.

	Para aprovechar todas las funciones, puede que necesites instalar PlayStation Accessories (Windows).
]]; -- en:7bea4ad9
L.DEVICE_DESC_PLAYSTATION5 = [[
	El mando PlayStation 5, también conocido como DualSense, es actualmente el mejor mando para World of Warcraft.

	Es el mando más completo disponible, con controles de movimiento, panel táctil y, en el caso de la variante Edge, paletas traseras nativas.
	Todos los botones del mando pueden usarse en el juego.

	Para aprovechar todas las funciones, puede que necesites instalar PlayStation Accessories (Windows).
]]; -- en:c5f15091
L.DEVICE_DESC_STEAMDECK = [[
	Las Steam Decks suelen ejecutar World of Warcraft mediante Proton a través del cliente Steam.

	Al jugar mediante Steam, el dispositivo debería usar un perfil de juego que cubra al menos un diseño Xbox estándar.

	Mando con Trackpad de Ratón ofrece una base sólida.

	Las Steam Decks no pueden usar sus paletas de forma nativa en World of Warcraft.
	Las paletas pueden asignarse mediante emulación o con teclas de teclado en los ajustes de Steam Input.

	El preajuste de Steam Deck del juego también puede ser adecuado para otros ordenadores portátiles, debido al diseño de control similar.
]]; -- en:2a5e4173
L.DEVICE_DESC_SWITCHPRO = [[
	El mando Nintendo Switch Pro tiene un diseño similar al mando Xbox, pero con etiquetas de botones invertidas.

	El mando Pro tiene cuatro botones centrales, dándole una ligera ventaja sobre un mando Xbox estándar.

	El mando Nintendo Switch 2 Pro no puede usar sus paletas ni el botón C de forma nativa en el juego.
	Con software externo, como Steam o reWASD, pueden asignarse a teclas de teclado para permitir su uso en el juego.
]]; -- en:79260874
L.DEVICE_DESC_XBOX = [[
	Las variantes Xbox son los mandos más comunes y están bien soportadas por World of Warcraft.

	El mando Xbox Elite no puede usar sus paletas de forma nativa en el juego, pero pueden usarse para simular otros botones del mando,
	usando la aplicación Xbox Accessories (Windows).

	Con software externo, como Steam o reWASD, las paletas pueden asignarse a teclas de teclado para permitir su uso en el juego.

	El botón central está reservado para la Guía Xbox y no puede usarse en el juego.

	También recomendado para Steam Input, consistente con el mando Xbox 360 que emula.
]]; -- en:654501d3
L.EXPORT_DATA_TEXT = [[

|cFFFFFF00Exportar|r

Selecciona qué datos quieres exportar. Se generará una cadena debajo, que puedes pegar en otro cliente o compartir con otros.

Usa %s para copiar la cadena.
]]; -- en:1741e6a6
L.IMPORT_DATA_TEXT = [[

|cFFFFFF00Importar|r

Pega abajo una cadena exportada, luego carga y selecciona los datos que quieres importar. Los datos importados sobrescribirán tus datos actuales cuando aplique.

Usa %s para copiar la cadena desde el origen y %s para pegarla abajo.
]]; -- en:145f78fb
L.IMPORT_FAILED_TEXT = [[

|cFFFFFF00Importar|r

La importación ha fallado:
]]; -- en:a7555666
L.LINK_COPY = [[
	Enlace a %s.

	Ctrl+A para seleccionar y Ctrl+C para copiar.

	Pega (Ctrl+V) el enlace en tu navegador web.
]]; -- en:3f396345
L.LINK_DISCORD_TEXT = [[
	La comunidad donde puedes encontrar soporte, hablar sobre el juego, compartir ideas y encontrar jugadores afines.

	Haz clic aquí para unirte al servidor.
]]; -- en:e2f9740c
L.LINK_PATREON_TEXT = [[
	El desarrollo y mantenimiento de este addon requiere mucho tiempo y esfuerzo,
	pero ConsolePort siempre será totalmente gratuito.

	Conviértete en mecenas en Patreon para desbloquear tu insignia de Discord y, a cambio, apoyar el futuro del proyecto.

	Haz clic aquí para hacerte mecenas.
]]; -- en:3cc9532e
L.LINK_PAYPAL_TEXT = [[
	Las donaciones se reinvierten directamente en el desarrollo y mantenimiento del addon.

	Cualquier contribución, grande o pequeña, es muy apreciada.

	Haz clic aquí para donar mediante PayPal.
]]; -- en:28c6265a
L.PROMPT_MOUSE_BINDING_CHORD = [[
	%s está asignado a %s: hace clic en el mundo. Actuar como %s en la interfaz requiere un botón simple, así que se ha desactivado.

	Para elegir un botón para la interfaz, ve a %s > %s > %s.
]]; -- en:6bd55d64
L.PROMPT_MOUSE_EMULATION = [[%s actúa como %s en la interfaz mientras el cursor está activo, y ahora también está asignado a %s para hacer clic en el mundo.]]; -- en:24ae4e58
L.REMOVE_RING_TEXT = [[|cFFFFFF00Eliminar %s|r
¿Seguro que quieres eliminar el menú radial?]]; -- en:1a461a1a
L.RING_MENU_DESC = [[Crea tus propios menús radiales donde puedes añadir tus objetos, hechizos, macros y monturas para los que no quieres sacrificar espacio de barra de acción.

Para usarlo, mantén pulsada la asignación seleccionada, inclina el stick en la dirección del objeto que quieres seleccionar y suelta la asignación.

El menú radial por defecto, el |CFF00FF00Menú radial de utilidad|r, tiene propiedades especiales para facilitar las misiones y la interacción con el mundo, y no es estático. Añadirá y eliminará objetos automáticamente según sea necesario.

Si quieres crear un menú radial para usar en tu rotación y no solo para utilidad, se recomienda usar un menú radial personalizado para este propósito.]]; -- en:39d4577b
L.SLOT_NO_BINDING = [[
|cFFFFFF00Establecer asignación|r

%s en %s no tiene una asignación asignada.

Pulsa una combinación de botones para seleccionar una nueva asignación para esta ranura.

]]; -- en:74326275
L.SLOT_SET_BINDING = [[
|cFFFFFF00Establecer asignación|r

Pulsa una combinación de botones para seleccionar una nueva asignación para %s.

]]; -- en:d1933130
---------------------------------------------------------------
-- Literals
---------------------------------------------------------------
L['%d%%'] = '%d%%';
L['%s (%s)'] = '%s (%s)';
L['%s (+%d%%)'] = '%s (+%d%%)';
L['%s (account default)'] = '%s (predeterminado de la cuenta)';
L['%s (chosen for this character)'] = '%s (elegido para este personaje)';
L['%s / %s'] = '%s / %s';
L['%s / %s (%d%%)'] = '%s / %s (%d%%)';
L['%s Button %d'] = '%s botón %d';
L['%s is off by default and has been switched off. Turn it on under Settings > Modules.'] = '%s está desactivado por defecto y se ha desactivado. Actívalo en Ajustes > Módulos.';
L['%s remaining'] = '%s restante';
L['%s will be disabled the next time the interface is reloaded.'] = '%s se desactivará la próxima vez que se recargue la interfaz.';
L['%s: %s'] = '%s: %s';
L['2D deadzone for camera that takes into account pitch and yaw movement together.'] = 'Zona muerta 2D para la cámara que tiene en cuenta el movimiento de cabeceo y guiñada conjuntamente.';
L['2D deadzone for movement that takes into account X and Y movement together.'] = 'Zona muerta 2D para movimiento que tiene en cuenta el movimiento X e Y conjuntamente.';
L['A bar on the left carries your bindings. Each rule on it is a condition with a cable to a bar on the right.'] = 'Una barra de la izquierda lleva tus asignaciones. Cada regla en ella es una condición con un cable hacia una barra de la derecha.';
L['A button cluster for all modifiers of a single button.'] = 'Un clúster de botones para todos los modificadores de un solo botón.';
L['A cluster bar with a toolbar below it, laid out horizontally.'] = 'Una barra clúster con una barra de herramientas debajo, dispuesta horizontalmente.';
L['A cluster bar with a toolbar below it.'] = 'Una barra clúster con una barra de herramientas debajo.';
L['A condition is a macro conditional, and a custom condition takes any of them. Scan the code for the full list.'] = 'Una condición es un condicional de macro, y una condición personalizada admite cualquiera de ellos. Escanea el código para ver la lista completa.';
L['A divider to separate elements.'] = 'Un separador para separar elementos.';
L['A friendly soft target can be acquired while having an enemy hard target.'] = 'Un objetivo flexible amistoso puede adquirirse mientras se tiene un objetivo fijo enemigo.';
L['A modifier combination with nothing bound does nothing, instead of falling back to the unmodified button.'] = 'Una combinación de modificador sin asignación no hace nada, en lugar de recurrir al botón sin modificar.';
L['A regular action bar.'] = 'Una barra de acción normal.';
L['A ring of buttons for pet commands.'] = 'Un menú radial de botones para órdenes de mascota.';
L['A rule applies to the buttons ConsolePort shows on its action bars.'] = 'Una regla se aplica a los botones que ConsolePort muestra en sus barras de acción.';
L['A texture or atlas with conditional file, size, color and scale.'] = 'Una textura o atlas con archivo, tamaño, color y escala condicionales.';
L['About'] = 'Acerca de';
L['Acceleration of cursor per second as it continues to move.'] = 'Aceleración del cursor por segundo mientras sigue moviéndose.';
L['Accent Color'] = 'Color de acento';
L['Accept Button'] = 'Botón Aceptar';
L['Action'] = 'Acción';
L['Action Bar'] = 'Barra de acción';
L['Action Bar Configuration'] = 'Configuración de barra de acción';
L['Action bar is scaled separately.'] = 'La barra de acción se escala por separado.';
L['Action Bar Loadout'] = 'Loadout de barra de acción';
L['Action Bar Loadout (Deprecated)'] = 'Loadout de barra de acción (obsoleto)';
L['Action Bar Paging'] = 'Paginación de barras de acción';
L['Action Bar Presets'] = 'Preajustes de barra de acción';
L['Action Bar Setup'] = 'Configuración de barra de acción';
L['Action Button'] = 'Botón de acción';
L['Action Button Group'] = 'Grupo de botones de acción';
L['Action Page'] = 'Página de acción';
L['Action Page Condition'] = 'Condición de página de acción';
L['Action Page Response'] = 'Respuesta de página de acción';
L['Activate targeting components only while their bindings are in use.'] = 'Activa los componentes de selección de objetivo solo mientras sus asignaciones están en uso.';
L['Active Color'] = 'Color activo';
L['Active Device'] = 'Dispositivo activo';
L['Add a new element to your loadout.'] = 'Añade un nuevo elemento a tu loadout.';
L['Add condition'] = 'Añadir condición';
L['Add Key'] = 'Añadir tecla';
L['Add Layer'] = 'Añadir capa';
L['Add Row'] = 'Añadir fila';
L['Add slot range'] = 'Añadir rango de ranuras';
L['Add the interact binding to the interact tooltip.'] = 'Añade la tecla de interactuar a la información de interactuar.';
L['Add to %s'] = 'Añadir a %s';
L['Add, remove or reset a frame from cursor stack.'] = 'Añade, elimina o restablece un marco de la pila del cursor.';
L['Affects both mouse and gamepad.'] = 'Afecta tanto al ratón como al mando.';
L['Aim With Reticle'] = 'Apuntar con retícula';
L['Alignment'] = 'Alineación';
L['Alignment of the counter text on buttons.'] = 'Alineación del texto del contador en los botones.';
L['Alignment of the hotkey text on buttons.'] = 'Alineación del texto de tecla rápida en los botones.';
L['Alignment of the macro text on buttons.'] = 'Alineación del texto de macro en los botones.';
L['All characters'] = 'Todos los personajes';
L['All combines all connected devices into one.'] = '«Todos» combina todos los dispositivos conectados en uno.';
L['Allow binding discrete radial stick inputs.'] = 'Permitir vincular entradas radiales discretas del stick.';
L['Allow binding multiple combos to the same binding.'] = 'Permitir vincular múltiples combos a la misma asignación.';
L['Allow Binding Overlap'] = 'Permitir solapamiento de asignaciones';
L['Allow casting on mouseover targets, when enabled in the game options.'] = 'Permite lanzar hechizos al objetivo bajo el cursor, si está activado en las opciones del juego.';
L['Allow cursor to interact with and show preference for group loot frames.'] = 'Permitir que el cursor interactúe con marcos de botín de grupo y muestre preferencia por ellos.';
L['Allow cursor to interact with and show preference for popups and static dialogs.'] = 'Permitir que el cursor interactúe con popups y diálogos estáticos y muestre preferencia por ellos.';
L['Allow cursor to interact with the entire interface, not only panels.'] = 'Permitir que el cursor interactúe con toda la interfaz, no solo con paneles.';
L['Allow Radial Bindings'] = 'Permitir asignaciones radiales';
L['Allows the use of the touchpad to control cursor movement.'] = 'Permite el uso del panel táctil para controlar el movimiento del cursor.';
L['Alphabet to use for dictionary suggestions and word processing.'] = 'Alfabeto a usar para sugerencias de diccionario y procesamiento de palabras.';
L['Alt held'] = 'Alt pulsado';
L['Always keep cursor centered and visible when controlling camera.'] = 'Mantener siempre el cursor centrado y visible al controlar la cámara.';
L['Always Show'] = 'Mostrar siempre';
L['Always Show All Buttons'] = 'Mostrar siempre todos los botones';
L['Always Show Cursor'] = 'Mostrar siempre el cursor';
L['Always show nameplate for soft enemy target.'] = 'Mostrar siempre la placa de nombre para objetivo flexible enemigo.';
L['Always show nameplate for soft friendly target.'] = 'Mostrar siempre la placa de nombre para objetivo flexible amistoso.';
L['An action button in a group.'] = 'Un botón de acción en un grupo.';
L['Analog Movement'] = 'Movimiento analógico';
L['Anchor'] = 'Anclaje';
L['Anchor point of parent to pair with.'] = 'Punto de anclaje del padre con el que emparejar.';
L['Anchor point of the counter text on buttons.'] = 'Punto de anclaje del texto del contador en los botones.';
L['Anchor point of the hotkey icon on group buttons.'] = 'Punto de anclaje del icono de tecla rápida en botones de grupo.';
L['Anchor point of the hotkey text on buttons.'] = 'Punto de anclaje del texto de tecla rápida en los botones.';
L['Anchor point of the macro text on buttons.'] = 'Punto de anclaje del texto de macro en los botones.';
L['Anchor point to attach.'] = 'Punto de anclaje al que adjuntar.';
L['Appearance'] = 'Apariencia';
L['Apply default settings to the current category or all settings.'] = 'Aplicar ajustes predeterminados a la categoría actual o a todos los ajustes.';
L['Arc Allowance'] = 'Tolerancia de arco';
L['Are you sure you want to delete %s from %s?'] = '¿Seguro que quieres eliminar %s de %s?';
L['Are you sure you want to overwrite %s with %s?'] = '¿Seguro que quieres sobrescribir %s con %s?';
L['Are you sure you want to regenerate the keyboard dictionary? You will lose all custom phrases.'] = '¿Seguro que quieres regenerar el diccionario del teclado? Perderás todas las frases personalizadas.';
L['Are you sure you want to reset all device profiles?'] = '¿Seguro que quieres restablecer todos los perfiles de dispositivo?';
L['Are you sure you want to reset the keyboard grid layout?'] = '¿Seguro que quieres restablecer la disposición en rejilla del teclado?';
L['Are you sure you want to reset the keyboard layout?'] = '¿Seguro que quieres restablecer el diseño del teclado?';
L['Are you sure you want to reset your device profile?'] = '¿Seguro que quieres restablecer tu perfil de dispositivo?';
L['Are you sure you want to wipe the keyboard dictionary? It currently contains %d words.'] = '¿Seguro que quieres borrar el diccionario del teclado? Actualmente contiene %d palabras.';
L['Area where the interact key can find a suitable target.'] = 'Área donde la tecla de interacción puede encontrar un objetivo adecuado.';
L['Art'] = 'Arte';
L['Artifact Power'] = 'Poder de artefacto';
L['Artwork flavor.'] = 'Variante de artwork.';
L['Artwork for the interface.'] = 'Artwork para la interfaz.';
L['Artwork style.'] = 'Estilo de artwork.';
L['Assign or clear bindings for this set.'] = 'Asignar o borrar asignaciones para este conjunto.';
L['Assist Mode'] = 'Modo de asistencia';
L['Attach the enemy, friendly, aiming and reticle tooltips to the name plate of the unit, when it has one.'] = 'Fija la información de enemigo, amigo, apuntado y retícula a la placa de nombre de la unidad, si la tiene.';
L['Attach the interact tooltip to the name plate of the unit, when it has one.'] = 'Fija la información de interactuar a la placa de nombre de la unidad, si la tiene.';
L['Auto-adjusts your camera, allowing you to control movement with a single stick.'] = 'Ajusta automáticamente tu cámara, permitiéndote controlar el movimiento con un solo stick.';
L['Auto-Sell Gear Level Limit'] = 'Límite de nivel de equipo para autoventa';
L['Auto-Sell Junk'] = 'Vender basura automáticamente';
L['Auto-set target to match soft target.'] = 'Establecer automáticamente el objetivo para coincidir con el objetivo flexible.';
L['Automatic Binding Backups'] = 'Copias de seguridad automáticas de asignaciones';
L['Automatic Cursor Timeout'] = 'Tiempo de espera automático del cursor';
L['Automatically add tracked quest items and extra spells to main utility ring.'] = 'Añadir automáticamente objetos de misión rastreados y hechizos extra al menú radial principal de utilidad.';
L['Automatically backup your bindings when you change them, for import and export.'] = 'Hacer copia de seguridad automática de tus asignaciones al cambiarlas, para importar y exportar.';
L['Automatically Bind Extra Items'] = 'Asignar automáticamente objetos extra';
L['Automatically Control Cursor Pickups'] = 'Controlar automáticamente cogidas del cursor';
L['Automatically control cursor when picking up items.'] = 'Controlar automáticamente el cursor al coger objetos.';
L['Automatically disabled if an inactive component is clicked from a macro.'] = 'Se desactiva automáticamente si se hace clic en un componente inactivo desde una macro.';
L['Automatically sell junk when interacting with a merchant.'] = 'Vender basura automáticamente al interactuar con un comerciante.';
L['Axis Interpretation'] = 'Interpretación de eje';
L['Azerite'] = 'Azerita';
L['Bag controls on the toolbar.'] = 'Controles de bolsas en la barra de herramientas.';
L['Bags'] = 'Bolsas';
L['Balance'] = 'Equilibrio';
L['Battery Level'] = 'Nivel de batería';
L['Behavior'] = 'Comportamiento';
L['Bind Cursor Items'] = 'Vincular objetos del cursor';
L['Binding Catch Timeframe'] = 'Plazo de captura de asignación';
L['Blend Mode'] = 'Modo de mezcla';
L['Blend mode of the artwork.'] = 'Modo de mezcla del artwork.';
L['Blizzard Bars'] = 'Barras de Blizzard';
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
L['Border Vertex Color'] = 'Color de vértice del borde';
L['Bottom Bar Text Format'] = 'Formato del texto de la barra inferior';
L['Bottom Bar Text Visibility'] = 'Visibilidad del texto de la barra inferior';
L['Breadth'] = 'Anchura';
L['Breadth of the divider.'] = 'Anchura del separador.';
L['Button %d'] = 'Botón %d';
L['Button Set'] = 'Conjunto de botones';
L['Button that emulates '] = 'Botón que emula ';
L['Button that emulates the '] = 'Botón que emula la ';
L['Button to cancel or exit the quick menu.'] = 'Botón para cancelar o salir del menú rápido.';
L['Button to handle cancel actions, such as exiting menus.'] = 'Botón para gestionar acciones de cancelación, como salir de menús.';
L['Button to handle contextual actions, such as adding items to the utility ring or passing on loot.'] = 'Botón para gestionar acciones contextuales, como añadir objetos al menú radial de utilidad o pasar en el botín.';
L['Button to handle contextual actions, such as adding items to the utility ring.'] = 'Botón para gestionar acciones contextuales, como añadir objetos al menú radial de utilidad.';
L['Button to insert suggested word.'] = 'Botón para insertar palabra sugerida.';
L['Button to move the cursor down.'] = 'Botón para mover el cursor hacia abajo.';
L['Button to move the cursor left.'] = 'Botón para mover el cursor a la izquierda.';
L['Button to move the cursor right.'] = 'Botón para mover el cursor a la derecha.';
L['Button to move the cursor up.'] = 'Botón para mover el cursor hacia arriba.';
L['Button to replicate left click. This is the primary interface action.'] = 'Botón para replicar el clic izquierdo. Esta es la acción principal de interfaz.';
L['Button to replicate right click. This is the secondary interface action.'] = 'Botón para replicar el clic derecho. Esta es la acción secundaria de interfaz.';
L['Button to select next suggested word.'] = 'Botón para seleccionar la siguiente palabra sugerida.';
L['Button to select previous suggested word.'] = 'Botón para seleccionar la palabra sugerida anterior.';
L['Button to switch to the next keyboard layer.'] = 'Botón para cambiar a la siguiente capa del teclado.';
L['Button to type the selected key.'] = 'Botón para escribir la tecla seleccionada.';
L['Button to use for combo hotkey 1.'] = 'Botón a usar para combo 1.';
L['Button to use for combo hotkey 2.'] = 'Botón a usar para combo 2.';
L['Button to use for combo hotkey 3.'] = 'Botón a usar para combo 3.';
L['Button to use for combo hotkey 4.'] = 'Botón a usar para combo 4.';
L['Button to use for combo hotkey 5.'] = 'Botón a usar para combo 5.';
L['Button to use for combo hotkey 6.'] = 'Botón a usar para combo 6.';
L['Button to use for combo hotkey 7.'] = 'Botón a usar para combo 7.';
L['Button to use for combo hotkey 8.'] = 'Botón a usar para combo 8.';
L['Button to use to erase characters.'] = 'Botón a usar para borrar caracteres.';
L['Button to use to move the cursor leftwards.'] = 'Botón a usar para mover el cursor a la izquierda.';
L['Button to use to move the cursor rightwards.'] = 'Botón a usar para mover el cursor a la derecha.';
L['Button to use to trigger the enter command.'] = 'Botón a usar para activar la orden Enter.';
L['Button to use to trigger the escape command.'] = 'Botón a usar para activar la orden Escape.';
L['Button to use to trigger the space command.'] = 'Botón a usar para activar la orden Espacio.';
L['Button used to close a ring without using anything. The game menu key also closes the ring.'] = 'Botón que cierra un anillo sin usar nada. La tecla del menú del juego también cierra el anillo.';
L['Button used to confirm a selected item from a ring.'] = 'Botón usado para confirmar un objeto seleccionado de un menú radial.';
L['Button used to remove a selected item from an editable ring.'] = 'Botón usado para eliminar un objeto seleccionado de un menú radial editable.';
L['Button |cFF00FFFF%s|r'] = 'Botón |cFF00FFFF%s|r';
L['Buttons'] = 'Botones';
L['Buttons emulating modifiers will instead trigger bindings when pressed and released within the time span.'] = 'Los botones que emulan modificadores activarán asignaciones cuando se pulsen y suelten dentro del plazo.';
L['Buttons in the cluster bar.'] = 'Botones de la barra clúster.';
L['Buttons in the group.'] = 'Botones del grupo.';
L['By default, shows modifiers on mouseover and on cooldown.'] = 'Por defecto, muestra modificadores al pasar el ratón y en tiempo de reutilización.';
L['Cable in hand: %s. Drop it on a bar to plug it in.'] = 'Cable en mano: %s. Suéltalo sobre una barra para conectarlo.';
L['Camera 2D Deadzone'] = 'Zona muerta 2D de cámara';
L['Camera Look'] = 'Mirada de cámara';
L['Camera Look is a temporary turn of the camera based on the current analog input.'] = 'La mirada de cámara es un giro temporal de la cámara basado en la entrada analógica actual.';
L['Camera Pitch Axis'] = 'Eje de cabeceo de cámara';
L['Camera Pitch Speed'] = 'Velocidad de cabeceo de cámara';
L['Camera Pitch-Only Deadzone'] = 'Zona muerta de solo cabeceo de cámara';
L['Camera speed for pitch - moving up/down.'] = 'Velocidad de cámara para cabeceo — mover arriba/abajo.';
L['Camera speed for yaw - turning left/right.'] = 'Velocidad de cámara para guiñada — girar izquierda/derecha.';
L['Camera Yaw Axis'] = 'Eje de guiñada de cámara';
L['Camera Yaw Speed'] = 'Velocidad de guiñada de cámara';
L['Camera Yaw-Only Deadzone'] = 'Zona muerta de solo guiñada de cámara';
L['Cancel Button'] = 'Botón Cancelar';
L['Cannot open configuration menu in combat.'] = 'No se puede abrir el menú de configuración en combate.';
L['Cannot swap bags in combat.'] = 'No se pueden cambiar bolsas en combate.';
L['Casting Bar'] = 'Barra de lanzamiento';
L['Casting this spell without an assistable target opens the ring to pick the target.'] = 'Lanzar este hechizo sin un objetivo asistible abre el menú radial para elegir el objetivo.';
L['Center Gap'] = 'Hueco central';
L['Center gap, as fraction of overall crosshair size.'] = 'Hueco central, como fracción del tamaño global de la mira.';
L['Change before touchpad moves the cursor.'] = 'Umbral antes de que el panel táctil mueva el cursor.';
L['Change bluetooth state for active device.'] = 'Cambiar estado Bluetooth para el dispositivo activo.';
L['Change or print a value from the active device configuration.'] = 'Cambiar o imprimir un valor de la configuración del dispositivo activo.';
L['Character Specific'] = 'Específico del personaje';
L['Charging'] = 'Cargando';
L['Choose'] = 'Elegir';
L['Choose a negative value to invert the axis.'] = 'Elige un valor negativo para invertir el eje.';
L['Choose what the bottom or only watch bar text displays.'] = 'Elige qué muestra el texto de la barra de seguimiento inferior o única.';
L['Choose what the top watch bar text displays.'] = 'Elige qué muestra el texto de la barra de seguimiento superior.';
L['Choose when to show text on the bottom or only watch bar.'] = 'Elige cuándo mostrar texto en la barra de seguimiento inferior o única.';
L['Choose when to show text on the top watch bar.'] = 'Elige cuándo mostrar texto en la barra de seguimiento superior.';
L['Class Bar'] = 'Barra de clase';
L['Class Colored Health'] = 'Salud con color de clase';
L['Clear all items from this set.'] = 'Vaciar todos los objetos de este conjunto.';
L['Clear Binding'] = 'Borrar asignación';
L['Clear configured gamepad bindings and reload interface.'] = 'Borrar asignaciones de mando configuradas y recargar la interfaz.';
L['Clear Focus Deadzone'] = 'Zona muerta para borrar foco';
L['Clear Focus Mode'] = 'Modo de borrado de foco';
L['Clear Focus Time'] = 'Tiempo de borrado de foco';
L['Clear Slot'] = 'Vaciar ranura';
L['Clear slot or binding'] = 'Vaciar ranura o asignación';
L['Click here to reset your device profile.'] = 'Haz clic aquí para restablecer tu perfil de dispositivo.';
L['Click on Down'] = 'Clic al pulsar';
L['Click Override Button'] = 'Botón de sustitución de clic';
L['Click Override Condition'] = 'Condición de sustitución de clic';
L['Click to close.'] = 'Haz clic para cerrar.';
L['Click to equip this bag in the slot.'] = 'Haz clic para equipar esta bolsa en el espacio.';
L['Click to open.'] = 'Haz clic para abrir.';
L['Cluster Action Bar'] = 'Barra de acción clúster';
L['Cluster Handle'] = 'Asa del clúster';
L['Cluster Modifier Toggle'] = 'Alternar modificador de clúster';
L['Clusters'] = 'Clústeres';
L['Color'] = 'Color';
L['Color accent of radial menu items.'] = 'Acento de color de los elementos del menú radial.';
L['Color and opacity of the empty portion of the watch bars.'] = 'Color y opacidad de la parte vacía de las barras de seguimiento.';
L['Color of a partially selected slice.'] = 'Color de un trozo parcialmente seleccionado.';
L['Color of the active slice.'] = 'Color del trozo activo.';
L['Color of the cooldown swipe effect on buttons.'] = 'Color del efecto de barrido de tiempo de reutilización en los botones.';
L['Color of the counter text on buttons.'] = 'Color del texto del contador en los botones.';
L['Color of the divider.'] = 'Color del separador.';
L['Color of the hotkey text on buttons.'] = 'Color del texto de tecla rápida en los botones.';
L['Color of the macro text on buttons.'] = 'Color del texto de macro en los botones.';
L['Color of the main XP bar.'] = 'Color de la barra principal de XP.';
L['Color of the mana indicator on buttons.'] = 'Color del indicador de maná en los botones.';
L['Color of the range indicator on buttons.'] = 'Color del indicador de alcance en los botones.';
L['Color of the reticle and the aim indicator.'] = 'Color de la retícula y del indicador de puntería.';
L['Color of the sticky selection slice.'] = 'Color del trozo de selección pegajosa.';
L['Color of the vertices on the border of buttons.'] = 'Color de los vértices en el borde de los botones.';
L['Color the health bars in the target ring by class.'] = 'Colorea las barras de salud del menú radial de objetivo según la clase.';
L['Color tint for combo hotkey 1.'] = 'Tinte de color para combo 1.';
L['Color tint for combo hotkey 2.'] = 'Tinte de color para combo 2.';
L['Color tint for combo hotkey 3.'] = 'Tinte de color para combo 3.';
L['Color tint for combo hotkey 4.'] = 'Tinte de color para combo 4.';
L['Color tint for combo hotkey 5.'] = 'Tinte de color para combo 5.';
L['Color tint for combo hotkey 6.'] = 'Tinte de color para combo 6.';
L['Color tint for combo hotkey 7.'] = 'Tinte de color para combo 7.';
L['Color tint for combo hotkey 8.'] = 'Tinte de color para combo 8.';
L['Colors are written as AARRGGBB in hexadecimal.'] = 'Los colores se escriben en hexadecimal como AARRGGBB.';
L['Combat bar'] = 'Barra de combate';
L['Combination to show, written with the same shorthand as a modifier driver.'] = 'Combinación a mostrar, escrita con la misma abreviatura que un controlador de modificador.';
L['Combine with '] = 'Combinar con ';
L['Combine with use on demand for full cursor control.'] = 'Combina con uso bajo demanda para control completo del cursor.';
L['Combined Input Overlap Time'] = 'Tiempo de solapamiento de entrada combinada';
L['Combo Button 1'] = 'Botón combo 1';
L['Combo Button 2'] = 'Botón combo 2';
L['Combo Button 3'] = 'Botón combo 3';
L['Combo Button 4'] = 'Botón combo 4';
L['Combo Button 5'] = 'Botón combo 5';
L['Combo Button 6'] = 'Botón combo 6';
L['Combo Button 7'] = 'Botón combo 7';
L['Combo Button 8'] = 'Botón combo 8';
L['Combo Color 1'] = 'Color combo 1';
L['Combo Color 2'] = 'Color combo 2';
L['Combo Color 3'] = 'Color combo 3';
L['Combo Color 4'] = 'Color combo 4';
L['Combo Color 5'] = 'Color combo 5';
L['Combo Color 6'] = 'Color combo 6';
L['Combo Color 7'] = 'Color combo 7';
L['Combo Color 8'] = 'Color combo 8';
L['Comma-separated list of container frames to scan for unit frames and action buttons.'] = 'Lista de marcos contenedores, separados por comas, que se exploran en busca de marcos de unidad y botones de acción.';
L['Command Modifier'] = 'Modificador de orden';
L['Command the key runs instead of typing text.'] = 'Comando que ejecuta la tecla en lugar de escribir texto.';
L['Common'] = 'Comunes';
L['Configure the casting bar.'] = 'Configurar la barra de lanzamiento.';
L['Configure the class related bar.'] = 'Configurar la barra relacionada con la clase.';
L['Connect your controller.'] = 'Conecta tu mando.';
L['Connected device(s):'] = 'Dispositivo(s) conectado(s):';
L['ConsolePort'] = 'ConsolePort';
L['ConsolePort_Menu'] = 'ConsolePort_Menu';
L['Context Button'] = 'Botón de contexto';
L['Controls the cutoff range where an interactable target or object can be found.'] = 'Controla el rango de corte donde se puede encontrar un objetivo u objeto interactivo.';
L['Controls when your character starts running. Expressed as a fraction of your total movement stick radius.'] = 'Controla cuándo tu personaje empieza a correr. Expresado como fracción del radio total de tu stick de movimiento.';
L['Copy'] = 'Copiar';
L['Copy %s from %s:'] = 'Copiar %s de %s:';
L['Copy this element to a new name.'] = 'Copiar este elemento con un nombre nuevo.';
L['Correlation between stick position and pie selection.'] = 'Correlación entre posición del stick y selección en la rueda.';
L['Could not identify the macro in action slot %d; it will be left out of the export.'] = 'No se pudo identificar la macro en la ranura de acción %d; se omitirá en la exportación.';
L['Create Binding Preset'] = 'Crear preajuste de asignaciones';
L['Critical'] = 'Crítico';
L['Critical, Low, Medium, High, Wired/Charging, or Unknown/Disconnected.'] = 'Crítico, Bajo, Medio, Alto, Cargando con cable o Desconocido/Desconectado.';
L['Crossbar: Minimal'] = 'Crossbar: Mínima';
L['Crossbar: Triggers'] = 'Crossbar: Gatillos';
L['Crossbar: Triple'] = 'Crossbar: Triple';
L['Crosshair'] = 'Mira';
L['Crosshair: four lines around a gap. Reticle: a small dot.'] = 'Cruz: cuatro líneas alrededor de un hueco. Retícula: un punto pequeño.';
L['Ctrl held'] = 'Ctrl pulsado';
L['Current/Max'] = 'Actual/Máx';
L['Cursor Acceleration'] = 'Aceleración del cursor';
L['Cursor acceleration for touchpad control.'] = 'Aceleración del cursor para control con panel táctil.';
L['Cursor appears on demand, instead of in response to a panel showing up.'] = 'El cursor aparece bajo demanda, en lugar de responder a la aparición de un panel.';
L['Cursor hides when you start moving, if free of obstacles.'] = 'El cursor se oculta cuando empiezas a moverte, si no hay obstáculos.';
L['Cursor Max Speed'] = 'Velocidad máxima del cursor';
L['Cursor Move Threshold'] = 'Umbral de movimiento del cursor';
L['Cursor Speed'] = 'Velocidad del cursor';
L['Cursor speed for touchpad control.'] = 'Velocidad del cursor para control con panel táctil.';
L['Cursor Start Speed'] = 'Velocidad inicial del cursor';
L['Custom %d-%d'] = 'Personalizado %d-%d';
L['Custom color to use for the touchpad LED.'] = 'Color personalizado para el LED del panel táctil.';
L['Custom condition'] = 'Condición personalizada';
L['Cyan'] = 'Cian';
L['Deadzone for simple point-to-select rings.'] = 'Zona muerta para menús radiales simples de apuntar y seleccionar.';
L['Deadzone to clear focus after intercepting stick input.'] = 'Zona muerta para borrar el foco tras interceptar la entrada del stick.';
L['Decrease'] = 'Disminuir';
L['Decrease lightness'] = 'Disminuir luminosidad';
L['Decrease opacity'] = 'Disminuir opacidad';
L['Default Action'] = 'Acción predeterminada';
L['Default to '] = 'Por defecto a ';
L['Delay before reactivating interface cursor after leaving combat, in seconds.'] = 'Retardo antes de reactivar el cursor de interfaz tras salir de combate, en segundos.';
L['Delay before starting to adjust angle when camera control is idle, in seconds.'] = 'Retardo antes de empezar a ajustar el ángulo cuando el control de cámara está inactivo, en segundos.';
L['Delay is doubled if you are dead.'] = 'El retardo se duplica si estás muerto.';
L['Delay until a movement is repeated, when holding down a direction, in seconds.'] = 'Retardo hasta que un movimiento se repite, al mantener pulsada una dirección, en segundos.';
L['Delay until the first movement is repeated, when holding down a direction, in seconds.'] = 'Retardo hasta que se repite el primer movimiento, al mantener pulsada una dirección, en segundos.';
L['Delete Key'] = 'Eliminar tecla';
L['Delete Layer'] = 'Eliminar capa';
L['Delete layer %s?'] = '¿Eliminar la capa %s?';
L['Delete Row'] = 'Eliminar fila';
L['Delete the row holding the selected key?'] = '¿Eliminar la fila que contiene la tecla seleccionada?';
L['Delete the selected key?'] = '¿Eliminar la tecla seleccionada?';
L['Delete this element.'] = 'Eliminar este elemento.';
L['Depth'] = 'Profundidad';
L['Depth of the divider.'] = 'Profundidad del separador.';
L['Designed for the directional pad followed by face buttons.'] = 'Diseñado para la cruceta seguida de los botones frontales.';
L['Designed for the directional pad without a modifier.'] = 'Diseñado para la cruceta sin modificador.';
L['Detected %d out of 8 possible sensors.'] = 'Detectados %d de 8 sensores posibles.';
L['Detected %d valid button(s).'] = 'Detectado(s) %d botón(es) válido(s).';
L['Device Information'] = 'Información del dispositivo';
L['Device Mappings'] = 'Asignaciones del dispositivo';
L['Device Profiles'] = 'Perfiles de dispositivo';
L['Device Selection'] = 'Selección de dispositivo';
L['Device Settings'] = 'Ajustes del dispositivo';
L['Diamond Grid'] = 'Rejilla en rombo';
L['Dictionary Match Alphabet'] = 'Alfabeto de coincidencia de diccionario';
L['Dictionary Match Pattern'] = 'Patrón de coincidencia de diccionario';
L['Direction'] = 'Dirección';
L['Direction for flyout buttons, such as portals, poisons, and pet utilities.'] = 'Dirección para botones desplegables, como portales, venenos y utilidades de mascota.';
L['Direction of the button cluster.'] = 'Dirección del clúster de botones.';
L['Disable Drag and Drop'] = 'Desactivar arrastrar y soltar';
L['Disable dragging and dropping abilities on action bars.'] = 'Desactivar arrastrar y soltar habilidades en las barras de acción.';
L['Disable free-roaming mouse cursor when you jump.'] = 'Desactivar el cursor de ratón libre cuando saltas.';
L['Disable free-roaming mouse cursor when you use your sticks.'] = 'Desactivar el cursor de ratón libre cuando usas tus sticks.';
L['Disable Hotkey Rendering'] = 'Desactivar renderizado de teclas rápidas';
L['Disable if your mouse cursor is invisible.'] = 'Desactiva si tu cursor de ratón es invisible.';
L['Disable repeated cursor movements - each click will only move the cursor once.'] = 'Desactivar movimientos repetidos del cursor — cada clic moverá el cursor solo una vez.';
L['Disable Repeated Movement'] = 'Desactivar movimiento repetido';
L['Disable to use discrete legacy movement controls.'] = 'Desactiva para usar controles de movimiento heredados discretos.';
L['Disable Wrapping'] = 'Desactivar envoltura';
L['Disables customization to hotkeys on regular action bars.'] = 'Desactiva la personalización de teclas rápidas en barras de acción normales.';
L['Disabling this may cause worse performance with many panels open.'] = 'Desactivar esto puede causar peor rendimiento con muchos paneles abiertos.';
L['Disconnected'] = 'Desconectado';
L['Discord'] = 'Discord';
L['Disenchant'] = 'Desencantar';
L['Display icon next to the power level for the current active gamepad.'] = 'Mostrar icono junto al nivel de batería del mando activo actual.';
L['Display power level for the current active gamepad.'] = 'Mostrar nivel de batería del mando activo actual.';
L['Display power level status text for the current active gamepad.'] = 'Mostrar texto de estado del nivel de batería del mando activo actual.';
L['Display the action bar grid when picking up a spell on the cursor.'] = 'Mostrar la cuadrícula de la barra de acción al coger un hechizo en el cursor.';
L['Displays a briefing for newly acquired abilities.'] = 'Muestra un resumen para habilidades recién adquiridas.';
L['Divider'] = 'Separador';
L['Do you want to load settings for %s?'] = '¿Quieres cargar los ajustes para %s?';
L['Does not affect actual ability to interact with the target, which may have a different range.'] = 'No afecta a la capacidad real de interactuar con el objetivo, que puede tener un rango diferente.';
L['Donate via PayPal'] = 'Donar mediante PayPal';
L['Dot Size'] = 'Tamaño del punto';
L['Double Tap Modifier'] = 'Modificador de doble pulsación';
L['Double Tap Timeframe'] = 'Plazo de doble pulsación';
L['Doubled Bar'] = 'Barra doble';
L['Drag the cable to another bar, or left click to pick it up.'] = 'Arrastra el cable a otra barra, o haz clic izquierdo para cogerlo.';
L['Drag the name to change the order. The first rule that applies wins.'] = 'Arrastra el nombre para cambiar el orden. Gana la primera regla que se cumpla.';
L['Duration after using gamepad and mouse at the same time before switching to just one or the other, in milliseconds.'] = 'Duración tras usar mando y ratón al mismo tiempo antes de cambiar a solo uno u otro, en milisegundos.';
L['Dynamic Pitch'] = 'Cabeceo dinámico';
L['Dynamic will use the button set that does not conflict with your '] = '«Dinámico» usará el conjunto de botones que no entre en conflicto con tu ';
L['E.g. '] = 'P. ej. ';
L['Edit Binding'] = 'Editar asignación';
L['Edit Mode'] = 'Modo de edición';
L['Edit Slot'] = 'Editar ranura';
L['Every layer needs at least one key.'] = 'Cada capa necesita al menos una tecla.';
L['Export action bar paging'] = 'Exportar la paginación de barras de acción';
L['Filled by the game'] = 'La rellena el juego';
L['First slot of the new target. It covers %d slots from there.'] = 'Primera ranura del nuevo destino. Abarca %d ranuras a partir de ahí.';
L['Flying'] = 'Volando';
L['Friendly target'] = 'Objetivo amistoso';
L['Gamepad Bar %d'] = 'Barra de mando %d';
L['Gamepad Bars'] = 'Barras de mando';
L['Gamepad Extra Bars'] = 'Barras extra de mando';
L['Gap'] = 'Hueco';
L['Grid Position'] = 'Posición de la rejilla';
L['Gyro Scale'] = 'Escala del giroscopio';
L['Has bindings'] = 'Tiene asignaciones';
L['Height of the key in rows.'] = 'Altura de la tecla en filas.';
L['Help'] = 'Ayuda';
L['Hostile target'] = 'Objetivo hostil';
L['How far the gyro pointer travels for a given tilt.'] = 'Cuánto se desplaza el puntero del giroscopio para una inclinación dada.';
L['In a group'] = 'En grupo';
L['In combat'] = 'En combate';
L['Include the current action bar paging in the preset data.'] = 'Incluir la paginación actual de las barras de acción en los datos del preajuste.';
L['Indoors'] = 'En interiores';
L['Key'] = 'Tecla';
L['Key %s failed: %s'] = 'La tecla %s falló: %s';
L['Key %s has nothing to pick from right now.'] = 'La tecla %s no tiene nada que elegir ahora mismo.';
L['Keyboard Bars'] = 'Barras de teclado';
L['Keyboard Grid Layout'] = 'Disposición en rejilla del teclado';
L['Keyboard grid layout has been updated.'] = 'Se ha actualizado la disposición en rejilla del teclado.';
L['Keyboard Labels'] = 'Etiquetas del teclado';
L['Keyboard Layout'] = 'Disposición del teclado';
L['Keyboard Radial Layout'] = 'Disposición radial del teclado';
L['Label'] = 'Etiqueta';
L['Layer'] = 'Capa';
L['Layer: %s'] = 'Capa: %s';
L['Layers'] = 'Capas';
L['Macro condition, without brackets. Example: combat,harm'] = 'Condición de macro, sin corchetes. Ejemplo: combat,harm';
L['Modifier States'] = 'Estados de modificador';
L['Mounted'] = 'Montado';
L['Name of the layer, shown on keys that switch to it.'] = 'Nombre de la capa, mostrado en las teclas que cambian a ella.';
L['Next Layer'] = 'Siguiente capa';
L['Out of combat'] = 'Fuera de combate';
L['Outdoors'] = 'En exteriores';
L['Override bar'] = 'Barra de reemplazo';
L['Page of %s'] = 'Página de %s';
L['Pick a condition on the empty jack of a bar, then click the bar to plug into. Drag a cable to move it, drag the name of a rule to change the order, and right click a jack to remove the rule.'] = 'Elige una condición en el conector vacío de una barra y luego haz clic en la barra a la que conectarla. Arrastra un cable para moverlo, arrastra el nombre de una regla para cambiar el orden y haz clic derecho en un conector para quitar la regla.';
L['Pick when this bar shows another bar, then pick that bar.'] = 'Elige cuándo esta barra muestra otra barra y luego elige esa barra.';
L['Pointer'] = 'Puntero';
L['Possess bar'] = 'Barra de posesión';
L['Quick Bar %d'] = 'Barra rápida %d';
L['Quick Bars'] = 'Barras rápidas';
L['Radial'] = 'Radial';
L['Remove %s and every rule that pages to it?'] = '¿Quitar %s y todas las reglas que cambian a ella?';
L['Remove every paging rule of %s?'] = '¿Quitar todas las reglas de paginación de %s?';
L['Remove the rule %s from %s?'] = '¿Quitar la regla %s de %s?';
L['Reset'] = 'Restablecer';
L['Reset action bar paging to the defaults? Every paging rule you made is removed.'] = '¿Restablecer la paginación de barras de acción a los valores predeterminados? Se quitan todas las reglas de paginación que hayas creado.';
L['Reset the keyboard to the default layout. Nothing is written until you save.'] = 'Restablece el teclado a la disposición predeterminada. No se escribe nada hasta que guardes.';
L['Reset the keyboard to the default layout?'] = '¿Restablecer el teclado a la disposición predeterminada?';
L['Restore Default'] = 'Restaurar predeterminado';
L['Right click to remove the rule.'] = 'Clic derecho para quitar la regla.';
L['Save the layouts and close the editor.'] = 'Guarda las disposiciones y cierra el editor.';
L['Screen position of the grid keyboard. Drag the keyboard frame by its border to move it.'] = 'Posición en pantalla del teclado en rejilla. Arrastra el marco del teclado por su borde para moverlo.';
L['Select a free bar to give it bindings and paging rules.'] = 'Selecciona una barra libre para darle asignaciones y reglas de paginación.';
L['Several bars page to this bar. Bindings are set on those bars.'] = 'Varias barras cambian a esta barra. Las asignaciones se definen en esas barras.';
L['Shift held'] = 'Mayús pulsado';
L['Slots %s'] = 'Ranuras %s';
L['Set %d'] = 'Conjunto %d';
L['Slots %s, set %d'] = 'Ranuras %s, conjunto %d';
L['Stance/Form %d'] = 'Actitud/Forma %d';
L['Stances and Forms'] = 'Actitudes y formas';
L['Stealth bar'] = 'Barra de sigilo';
L['Stealthed'] = 'En sigilo';
L['Sticks'] = 'Sticks';
L['Swimming'] = 'Nadando';
L['Temporary shapeshift'] = 'Cambio de forma temporal';
L['The game blocked that input here. Your text was kept.'] = 'El juego bloqueó esa entrada aquí. Tu texto se ha conservado.';
L['Type Key'] = 'Escribir tecla';
L['What the binding does when no hotkey prompt is selected.'] = 'Qué hace la asignación cuando no se selecciona ningún indicador de tecla rápida.';
L['empty'] = 'vacía';
L['Emulate '] = 'Emular ';
L['Emulate P1 '] = 'Emular P1 ';
L['Emulate P2 '] = 'Emular P2 ';
L['Emulate P3 '] = 'Emular P3 ';
L['Emulate P4 '] = 'Emular P4 ';
L['Enable'] = 'Activar';
L['Enable all modifier states for the cluster, including unmapped modifiers.'] = 'Activar todos los estados de modificador para el clúster, incluyendo modificadores no mapeados.';
L['Enable Animation'] = 'Activar animación';
L['Enable casting bar ownership.'] = 'Activar propiedad de la barra de lanzamiento.';
L['Enable class bar ownership.'] = 'Activar propiedad de la barra de clase.';
L['Enable Cooldown Numbers'] = 'Activar números de tiempo de reutilización';
L['Enable Group Loot'] = 'Activar botín de grupo';
L['Enable Interact Key'] = 'Activar tecla de interacción';
L['Enable interact key to interact with objects and creatures in the game world.'] = 'Activar tecla de interacción para interactuar con objetos y criaturas del mundo del juego.';
L['Enable Lazy Loading'] = 'Activar carga diferida';
L['Enable Mouse Handling'] = 'Activar gestión del ratón';
L['Enable Player Interact'] = 'Activar interactuar con jugador';
L['Enable Popups'] = 'Activar popups';
L['Enable separate strafe angle threshold for when your character is in the air.'] = 'Activar umbral de ángulo de movimiento lateral separado para cuando tu personaje está en el aire.';
L['Enable Sound'] = 'Activar sonido';
L['Enable Strafe Angle (Jump)'] = 'Activar ángulo de movimiento lateral (salto)';
L['Enable Tint'] = 'Activar tinte';
L['Enable touch tap to press touchpad buttons.'] = 'Activar pulsación táctil para pulsar los botones del panel táctil.';
L['Enable Touchpad Cursor'] = 'Activar cursor del panel táctil';
L['Enable Vehicle'] = 'Activar vehículo';
L['Enable Watch Bars'] = 'Activar barras de seguimiento';
L['Enemy Soft Targeting'] = 'Selección flexible de enemigos';
L['Enter'] = 'Intro';
L['Equippable items of poor quality will not be sold while your character is below this level.'] = 'Los objetos equipables de mala calidad no se venderán mientras tu personaje esté por debajo de este nivel.';
L['Erase'] = 'Borrar';
L['Escape'] = 'Esc';
L['Every element type in one layout, for testing.'] = 'Todos los tipos de elemento en un solo diseño, para pruebas.';
L['Exit the vehicle you are currently controlling.'] = 'Salir del vehículo que estás controlando actualmente.';
L['Exit Vehicle'] = 'Salir del vehículo';
L['Export'] = 'Exportar';
L['Export %s to a string:'] = 'Exportar %s a una cadena:';
L['Export action page logic'] = 'Exportar lógica de página de acción';
L['Export All'] = 'Exportar todo';
L['Export all your custom presets to a string that can be shared with others.'] = 'Exportar todos tus preajustes personalizados a una cadena que puede compartirse con otros.';
L['Export current options'] = 'Exportar opciones actuales';
L['Export serialized settings for sharing or backup.'] = 'Exportar ajustes serializados para compartir o respaldar.';
L['Export this preset to a string that can be shared with others.'] = 'Exportar este preajuste a una cadena que puede compartirse con otros.';
L['Expressed in milliseconds. Pressing any combination of modifier and button will cancel the effect.'] = 'Expresado en milisegundos. Pulsar cualquier combinación de modificador y botón cancelará el efecto.';
L['Fade Buttons'] = 'Atenuar botones';
L['Fade out the pet ring when not moused over.'] = 'Atenuar el menú radial de mascota cuando no se pasa el ratón por encima.';
L['Fade out the watch bars when not mousing over the toolbar.'] = 'Atenuar las barras de seguimiento cuando no se pasa el ratón sobre la barra de herramientas.';
L['Fade Watch Bars'] = 'Atenuar barras de seguimiento';
L['Features'] = 'Funciones';
L['File'] = 'Archivo';
L['Filter Condition'] = 'Condición de filtro';
L['Filter condition to find raid cursor frames, as a boolean expression in Lua.'] = 'Condición de filtro para encontrar marcos del cursor de banda, como expresión booleana en Lua.';
L['Flavor'] = 'Variante';
L['Flyout Direction'] = 'Dirección desplegable';
L['FOAS Adjust Delay'] = 'Retardo de ajuste FOAS';
L['FOAS Adjust Ease In'] = 'Inicio gradual FOAS';
L['Follow Layer'] = 'Seguir capa';
L['Follow On A Stick (FOAS)'] = 'Seguir con un stick (FOAS)';
L['Font Flags'] = 'Atributos de fuente';
L['Font flags of the counter text on buttons.'] = 'Atributos de fuente del texto del contador en los botones.';
L['Font flags of the hotkey text on buttons.'] = 'Atributos de fuente del texto de tecla rápida en los botones.';
L['Font flags of the macro text on buttons.'] = 'Atributos de fuente del texto de macro en los botones.';
L['Font Size'] = 'Tamaño de fuente';
L['Font size of the counter text on buttons.'] = 'Tamaño de fuente del texto del contador en los botones.';
L['Font size of the hotkey text on buttons.'] = 'Tamaño de fuente del texto de tecla rápida en los botones.';
L['Font size of the macro text on buttons.'] = 'Tamaño de fuente del texto de macro en los botones.';
L['Font size of the ring slice buttons.'] = 'Tamaño de fuente de los botones de trozo del menú radial.';
L['for this character only'] = 'solo para este personaje';
L['Force Hard Target'] = 'Forzar objetivo fijo';
L['Form %d'] = 'Forma %d';
L['Format'] = 'Formato';
L['Frame level of the element.'] = 'Nivel de marco del elemento.';
L['Frame Level Offset'] = 'Desplazamiento de nivel de marco';
L['Frame level offset of the hotkey prompt, relative to the unit frame.'] = 'Desplazamiento del nivel de marco del aviso de tecla rápida, relativo al marco de unidad.';
L['Frame Scan Containers'] = 'Contenedores de exploración de marcos';
L['Frame strata of the element.'] = 'Estrato del marco del elemento.';
L['Free Cursor Timein'] = 'Aparición de cursor libre';
L['Frees your mouse cursor when used, if the cursor is currently center-fixed or hidden.'] = 'Libera tu cursor de ratón al usarlo, si el cursor está actualmente fijo en el centro u oculto.';
L['Friend Soft Targeting'] = 'Selección flexible de amigos';
L['Friendly Players Only'] = 'Solo jugadores amistosos';
L['Full State Modifier'] = 'Modificador de estado completo';
L['Gallery'] = 'Galería';
L['Game Menu'] = 'Menú del juego';
L['Gamepad bar that swaps to the stance or form bar, the way the main action bar does for a keyboard.'] = 'Barra de mando que cambia a la barra de actitud o forma, como hace la barra de acción principal con el teclado.';
L['Global color of the tint effect on the toolbar and dividers.'] = 'Color global del efecto de tinte en la barra de herramientas y los separadores.';
L['Global Scale'] = 'Escala global';
L['Global Visibility'] = 'Visibilidad global';
L['Glyph'] = 'Glifo';
L['Green'] = 'Verde';
L['Grid'] = 'Rejilla';
L['Ground Targeting Cursor'] = 'Cursor de selección en el suelo';
L['Ground targeting means anything you place on the ground.'] = 'La selección en el suelo significa todo lo que coloques en el suelo.';
L['Ground Tilt'] = 'Inclinación del suelo';
L['Ground-targeted spells use the free cursor instead of the center-fixed reticle.'] = 'Los hechizos dirigidos al suelo usan el cursor libre en lugar de la retícula fija en el centro.';
L['Group buttons by modifier in a diamond layout.'] = 'Agrupar botones por modificador en un diseño en rombo.';
L['Group buttons by modifier in a grid layout.'] = 'Agrupar botones por modificador en un diseño en rejilla.';
L['Group buttons for left and right triggers, with modifier swapping.'] = 'Agrupar botones para los gatillos izquierdo y derecho, con intercambio de modificador.';
L['Group buttons in a single crossbar layout, with modifier swapping.'] = 'Agrupar botones en un único diseño crossbar, con intercambio de modificador.';
L['Group buttons in three layouts, with modifier swapping.'] = 'Agrupar botones en tres diseños, con intercambio de modificador.';
L['Groups'] = 'Grupos';
L['Guide'] = 'Guía';
L['Height'] = 'Altura';
L['Height of the artwork.'] = 'Altura del artwork.';
L['Height of the cluster bar.'] = 'Altura de la barra clúster.';
L['Height of the crosshair, in scaled pixel units.'] = 'Altura de la mira, en unidades de píxel escaladas.';
L['Height of the group.'] = 'Altura del grupo.';
L['Hidden'] = 'Oculto';
L['Hide'] = 'Ocultar';
L['Hide Action Bar 2'] = 'Ocultar barra de acción 2';
L['Hide Action Bar 3'] = 'Ocultar barra de acción 3';
L['Hide Action Bar 4'] = 'Ocultar barra de acción 4';
L['Hide Action Bar 5'] = 'Ocultar barra de acción 5';
L['Hide Action Bar 6'] = 'Ocultar barra de acción 6';
L['Hide Action Bar 7'] = 'Ocultar barra de acción 7';
L['Hide Action Bar 8'] = 'Ocultar barra de acción 8';
L['Hide Blizzard\'s action bar 2 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta la barra de acción 2 de Blizzard en lugar de dejarla en pantalla junto a las barras del mando.';
L['Hide Blizzard\'s action bar 3 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta la barra de acción 3 de Blizzard en lugar de dejarla en pantalla junto a las barras del mando.';
L['Hide Blizzard\'s action bar 4 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta la barra de acción 4 de Blizzard en lugar de dejarla en pantalla junto a las barras del mando.';
L['Hide Blizzard\'s action bar 5 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta la barra de acción 5 de Blizzard en lugar de dejarla en pantalla junto a las barras del mando.';
L['Hide Blizzard\'s action bar 6 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta la barra de acción 6 de Blizzard en lugar de dejarla en pantalla junto a las barras del mando.';
L['Hide Blizzard\'s action bar 7 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta la barra de acción 7 de Blizzard en lugar de dejarla en pantalla junto a las barras del mando.';
L['Hide Blizzard\'s action bar 8 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta la barra de acción 8 de Blizzard en lugar de dejarla en pantalla junto a las barras del mando.';
L['Hide Cursor on Jump'] = 'Ocultar cursor al saltar';
L['Hide Cursor On Movement'] = 'Ocultar cursor al moverse';
L['Hide Cursor on Stick Input'] = 'Ocultar cursor con entrada del stick';
L['Hide Flyout Buttons'] = 'Ocultar botones desplegables';
L['Hide Macro Text'] = 'Ocultar texto de macro';
L['Hide the class bar.'] = 'Ocultar la barra de clase.';
L['Hide the macro text on buttons.'] = 'Ocultar el texto de macro en los botones.';
L['High'] = 'Alto';
L['Higher is slower.'] = 'Más alto es más lento.';
L['Higher values appear on top of lower values. Valid range 0-10000.'] = 'Valores más altos aparecen sobre valores más bajos. Rango válido 0-10000.';
L['Highlight Color'] = 'Color de resaltado';
L['Hold a ring binding without moving the stick to open the ring editor.'] = 'Mantén pulsada una asignación de menú radial sin mover el stick para abrir el editor de menús radiales.';
L['Hold to Edit'] = 'Mantener para editar';
L['Honor'] = 'Honor';
L['Horizontal Offset'] = 'Desplazamiento horizontal';
L['Horizontal offset from anchor point.'] = 'Desplazamiento horizontal desde el punto de anclaje.';
L['Horizontal offset of the counter text on buttons.'] = 'Desplazamiento horizontal del texto del contador en los botones.';
L['Horizontal offset of the hotkey icon on group buttons.'] = 'Desplazamiento horizontal del icono de tecla rápida en botones de grupo.';
L['Horizontal offset of the hotkey prompt position, in pixels.'] = 'Desplazamiento horizontal de la posición del aviso de tecla rápida, en píxeles.';
L['Horizontal offset of the hotkey text on buttons.'] = 'Desplazamiento horizontal del texto de tecla rápida en los botones.';
L['Horizontal offset of the macro text on buttons.'] = 'Desplazamiento horizontal del texto de macro en los botones.';
L['Horizontal Padding'] = 'Relleno horizontal';
L['Hotkey Anchor'] = 'Anclaje de tecla rápida';
L['Hotkey Offset X'] = 'Desplazamiento X de tecla rápida';
L['Hotkey Offset Y'] = 'Desplazamiento Y de tecla rápida';
L['Hotkey prompts appear on applicable name plates.'] = 'Los avisos de tecla rápida aparecen en las placas de nombre aplicables.';
L['Hotkey prompts linger on unit frames after targeting.'] = 'Los avisos de tecla rápida permanecen en los marcos de unidad tras seleccionar objetivo.';
L['Hotkey Relative Anchor'] = 'Anclaje relativo de tecla rápida';
L['Hotkey Size'] = 'Tamaño de tecla rápida';
L['Hotkeys activate their target immediately.'] = 'Las teclas rápidas activan su objetivo inmediatamente.';
L['Hotkeys always target the same unit.'] = 'Las teclas rápidas siempre apuntan a la misma unidad.';
L['Hotkeys control your focus target instead of your current target.'] = 'Las teclas rápidas controlan tu objetivo de foco en lugar de tu objetivo actual.';
L['Hotkeys use '] = 'Las teclas rápidas usan ';
L['Hover'] = 'Al pasar el ratón';
L['Hover - Default'] = 'Al pasar el ratón - Predeterminado';
L['How long the cursor should take to transition from one node to another.'] = 'Cuánto debería tardar el cursor en pasar de un nodo a otro.';
L['How to clear focus after intercepting stick input.'] = 'Cómo borrar el foco tras interceptar la entrada del stick.';
L['Import'] = 'Importar';
L['Import serialized preset(s) from an external source.'] = 'Importar preajuste(s) serializado(s) de una fuente externa.';
L['Import serialized preset(s):'] = 'Importar preajuste(s) serializado(s):';
L['Import serialized settings from an external source.'] = 'Importar ajustes serializados de una fuente externa.';
L['In Combat'] = 'En combate';
L['Inactive Opacity'] = 'Opacidad inactiva';
L['Include the current action page logic in the preset data.'] = 'Incluir la lógica de página de acción actual en los datos del preajuste.';
L['Include the current options from the %s tab in the preset data.'] = 'Incluir las opciones actuales de la pestaña %s en los datos del preajuste.';
L['Increase'] = 'Aumentar';
L['Increase lightness'] = 'Aumentar luminosidad';
L['Increase opacity'] = 'Aumentar opacidad';
L['Insert'] = 'Insertar';
L['Insert Suggestion'] = 'Insertar sugerencia';
L['Intensity'] = 'Intensidad';
L['Intensity of the gradient.'] = 'Intensidad del degradado.';
L['Interact Tooltip Binding Hint'] = 'Pista de tecla en información de interactuar';
L['Interact Tooltip on Name Plate'] = 'Información de interactuar en placa de nombre';
L['Interact Tooltip Without Background'] = 'Información de interactuar sin fondo';
L['Interface Cursor'] = 'Cursor de interfaz';
L['Interference'] = 'Interferencia';
L['Invert Pitch'] = 'Invertir inclinación';
L['Invert the camera pitch axis - moving up/down.'] = 'Invierte el eje de inclinación de la cámara - movimiento arriba/abajo.';
L['Invert the camera yaw axis - turning left/right.'] = 'Invierte el eje de giro de la cámara - rotación izquierda/derecha.';
L['Invert Yaw'] = 'Invertir giro';
L['Inverted'] = 'Invertido';
L['Item, spell and unit menus for the interface cursor, plus an optional game menu replacement.'] = 'Menús de objetos, hechizos y unidades para el cursor de interfaz, más un reemplazo opcional del menú del juego.';
L['Join Discord'] = 'Unirse a Discord';
L['Keep a tooltip up for as long as its unit exists, with no fade.'] = 'Mantiene la información visible mientras exista su unidad, sin desvanecerse.';
L['Keep Tooltip Shown'] = 'Mantener información visible';
L['Keeps your character centered to reduce motion sickness.'] = 'Mantiene a tu personaje centrado para reducir el mareo por movimiento.';
L['Key %d'] = 'Tecla %d';
L['Keyboard'] = 'Teclado';
L['Keyboard button to emulate the back button.'] = 'Tecla de teclado para emular el botón atrás.';
L['Keyboard button to emulate the forward button.'] = 'Tecla de teclado para emular el botón adelante.';
L['Keyboard button to emulate the pad 5 button.'] = 'Tecla de teclado para emular el botón pad 5.';
L['Keyboard button to emulate the pad 6 button.'] = 'Tecla de teclado para emular el botón pad 6.';
L['Keyboard button to emulate the paddle 1 button.'] = 'Tecla de teclado para emular el botón paleta 1.';
L['Keyboard button to emulate the paddle 2 button.'] = 'Tecla de teclado para emular el botón paleta 2.';
L['Keyboard button to emulate the paddle 3 button.'] = 'Tecla de teclado para emular el botón paleta 3.';
L['Keyboard button to emulate the paddle 4 button.'] = 'Tecla de teclado para emular el botón paleta 4.';
L['Keyboard button to emulate the social button.'] = 'Tecla de teclado para emular el botón social.';
L['Keyboard button to emulate the system button.'] = 'Tecla de teclado para emular el botón de sistema.';
L['Keyboard Layout Editor'] = 'Editor de disposición de teclado';
L['Larger value for easier taps.'] = 'Valor mayor para pulsaciones más fáciles.';
L['Layout'] = 'Disposición';
L['Lazy loading has been disabled to activate the raid cursor.'] = 'La carga diferida se ha desactivado para activar el cursor de banda.';
L['Lazy loading has been disabled to activate the target ring.'] = 'La carga diferida se ha desactivado para activar el menú radial de objetivo.';
L['Lazy loading has been disabled to activate unit hotkeys.'] = 'La carga diferida se ha desactivado para activar las teclas rápidas de unidad.';
L['LED Color Type'] = 'Tipo de color LED';
L['LED Custom Color'] = 'Color LED personalizado';
L['Left'] = 'Izquierda';
L['left click'] = 'clic izquierdo';
L['Level'] = 'Nivel';
L['Load'] = 'Cargar';
L['Loaded binding preset %s.'] = 'Preajuste de asignaciones %s cargado.';
L['Loadout'] = 'Loadout';
L['Looks like a regular action bar, but shows the button combination rather than the action slot.'] = 'Parece una barra de acción normal, pero muestra la combinación de botones en lugar de la ranura de acción.';
L['Low'] = 'Bajo';
L['Lua pattern to match words for dictionary lookups.'] = 'Patrón Lua para coincidir con palabras para búsquedas de diccionario.';
L['M1 is Shift, M2 is Ctrl, M3 is Alt. M2M1 is both held, M1M1 is the doubled bar.'] = 'M1 es Mayús, M2 es Ctrl, M3 es Alt. M2M1 son ambos mantenidos, M1M1 es la barra doble.';
L['Macro condition to automatically load a binding preset by name when the condition applies.'] = 'Condición de macro para cargar automáticamente un preajuste de asignaciones por nombre cuando la condición se cumple.';
L['Macro condition to evaluate action bar page.'] = 'Condición de macro para evaluar la página de barra de acción.';
L['Macro condition to override the strafe angle threshold for combat.'] = 'Condición de macro para sustituir el umbral de ángulo de movimiento lateral en combate.';
L['Macro condition to override the strafe angle threshold for travel.'] = 'Condición de macro para sustituir el umbral de ángulo de movimiento lateral en viaje.';
L['Macro Text'] = 'Texto de macro';
L['Main Button Border Style'] = 'Estilo de borde del botón principal';
L['Maintain offset relative to scale.'] = 'Mantener el desplazamiento relativo a la escala.';
L['Make sure your choice does not conflict with your bindings.'] = 'Asegúrate de que tu elección no entre en conflicto con tus asignaciones.';
L['Make this preset the default layout for all new characters.'] = 'Convertir este preajuste en el diseño por defecto para todos los personajes nuevos.';
L['Marks your hidden center cursor position at all times.'] = 'Marca en todo momento la posición de tu cursor centrado oculto.';
L['Match appropriate soft target to locked target.'] = 'Hacer coincidir el objetivo flexible apropiado con el objetivo fijo.';
L['Max Pitch'] = 'Cabeceo máx.';
L['Max time for a touch to register a tap/click, in milliseconds.'] = 'Tiempo máximo para que un toque registre una pulsación/clic, en milisegundos.';
L['Max Yaw'] = 'Guiñada máx.';
L['Maximum Pitch adjust for the camera "look" feature.'] = 'Ajuste máximo de cabeceo para la función «mirada» de la cámara.';
L['Maximum Yaw adjust for the camera "look" feature.'] = 'Ajuste máximo de guiñada para la función «mirada» de la cámara.';
L['Medium'] = 'Medio';
L['Menu'] = 'Menú';
L['Menu buttons to display on the toolbar.'] = 'Botones de menú a mostrar en la barra de herramientas.';
L['Menus'] = 'Menús';
L['Micro Menu'] = 'Micromenú';
L['Milliseconds a tooltip stays up before it fades.'] = 'Milisegundos que la información permanece visible antes de desvanecerse.';
L['Modifications'] = 'Modificaciones';
L['Modifier'] = 'Modificador';
L['Modifier 1: Shift'] = 'Modificador 1: Mayús';
L['Modifier 2: Ctrl'] = 'Modificador 2: Ctrl';
L['Modifier 3: Alt'] = 'Modificador 3: Alt';
L['Modifier Order'] = 'Orden de modificadores';
L['Modifier Tap Window'] = 'Ventana de pulsación de modificador';
L['Modifiers'] = 'Modificadores';
L['Modules'] = 'Módulos';
L['Mouseover Cast'] = 'Lanzamiento al apuntar';
L['Move'] = 'Mover';
L['Move Down'] = 'Bajar';
L['Move Left'] = 'Mover a la izquierda';
L['Move one of the sticks.'] = 'Mueve uno de los sticks.';
L['Move Right'] = 'Mover a la derecha';
L['Move the frame with the sticks or the mouse. Confirm to save, cancel to restore.'] = 'Mueve el marco con los sticks o el ratón. Confirma para guardar, cancela para restaurar.';
L['Move Up'] = 'Subir';
L['Movement'] = 'Movimiento';
L['Movement Deadzone'] = 'Zona muerta de movimiento';
L['Movement is analog, translated from your movement stick angle.'] = 'El movimiento es analógico, traducido del ángulo de tu stick de movimiento.';
L['Movement X Axis'] = 'Eje X de movimiento';
L['Movement Y Axis'] = 'Eje Y de movimiento';
L['Name Plate Tooltip Delay'] = 'Retraso de información en placa de nombre';
L['Navigate the interface with the gamepad using a virtual cursor.'] = 'Navega por la interfaz con el mando mediante un cursor virtual.';
L['Needs to be long enough to press and release the button.'] = 'Necesita ser lo bastante largo para pulsar y soltar el botón.';
L['Nested Rings'] = 'Menús radiales anidados';
L['Next Word'] = 'Palabra siguiente';
L['No axis input detected yet.'] = 'Aún no se ha detectado entrada de eje.';
L['No binding preset named %s exists.'] = 'No existe ningún preajuste de asignaciones llamado %s.';
L['No button input detected yet.'] = 'Aún no se ha detectado entrada de botón.';
L['No buttons were detected during the test.'] = 'No se detectaron botones durante la prueba.';
L['No sensors were detected.'] = 'No se detectaron sensores.';
L['No spare bags in inventory.'] = 'No hay bolsas de repuesto en el inventario.';
L['Normal background color of pie slices.'] = 'Color de fondo normal de los trozos de tarta.';
L['Normal Color'] = 'Color normal';
L['Notch'] = 'Muesca';
L['Nudge Modifier'] = 'Modificador de empuje';
L['Number of buttons in the page.'] = 'Número de botones en la página.';
L['Number of buttons per row or column.'] = 'Número de botones por fila o columna.';
L['Numbers + Pct'] = 'Números + Pct';
L['Offset'] = 'Desplazamiento';
L['Offset of pointer arrow, from the selected node center, in pixels.'] = 'Desplazamiento de la flecha del puntero, desde el centro del nodo seleccionado, en píxeles.';
L['Offset X'] = 'Desplazamiento X';
L['Offset Y'] = 'Desplazamiento Y';
L['Offsets the camera horizontally from your character, for a more cinematic view.'] = 'Desplaza la cámara horizontalmente respecto a tu personaje, para una vista más cinematográfica.';
L['Only open the unit menu when interacting with friendly players.'] = 'Abrir el menú de unidad solo al interactuar con jugadores amistosos.';
L['Only recommended for super users.'] = 'Solo recomendado para superusuarios.';
L['Only use taps for cursor clicks, do not use tap presses.'] = 'Usar solo pulsaciones para clics del cursor, no usar presiones de pulsación.';
L['Opacity'] = 'Opacidad';
L['Opacity of inactive hotkey prompts on unit frames after targeting.'] = 'Opacidad de avisos de tecla rápida inactivos en marcos de unidad tras seleccionar objetivo.';
L['Open'] = 'Apertura';
L['Open Designer'] = 'Abrir Diseñador';
L['Open Main Config'] = 'Abrir Configuración principal';
L['Open the configuration menu for the action bar.'] = 'Abrir el menú de configuración de la barra de acción.';
L['Open the main configuration window.'] = 'Abrir la ventana principal de configuración.';
L['Open the main edit mode window.'] = 'Abrir la ventana principal de modo edición.';
L['Open the unit menu for the target unit.'] = 'Abrir el menú de unidad para la unidad objetivo.';
L['Open unit menu when interacting with other players.'] = 'Abrir el menú de unidad al interactuar con otros jugadores.';
L['Optimize Algorithm'] = 'Optimizar algoritmo';
L['or'] = 'o';
L['Orientation'] = 'Orientación';
L['Orientation of the page.'] = 'Orientación de la página.';
L['Orthodox'] = 'Ortodoxo';
L['Out of Combat'] = 'Fuera de combate';
L['Out of Mana Color'] = 'Color de falta de maná';
L['Out of Range Color'] = 'Color de fuera de alcance';
L['Outcome'] = 'Resultado';
L['Over Shoulder'] = 'Sobre el hombro';
L['Override'] = 'Sustituir';
L['Override Class File'] = 'Archivo de clase de sustitución';
L['Override class theme for interface styling.'] = 'Sustituir el tema de clase para el estilo de interfaz.';
L['Padding between buttons horizontally.'] = 'Relleno entre botones horizontalmente.';
L['Padding between buttons vertically.'] = 'Relleno entre botones verticalmente.';
L['Page'] = 'Página';
L['Page Condition'] = 'Condición de página';
L['Page Hotkeys'] = 'Teclas rápidas de página';
L['Page Response'] = 'Respuesta de página';
L['Page |cFF00FFFF%s|r'] = 'Página |cFF00FFFF%s|r';
L['Patreon'] = 'Patreon';
L['PayPal'] = 'PayPal';
L['Percent'] = 'Porcentaje';
L['Performs an action and closes the menu.'] = 'Realiza una acción y cierra el menú.';
L['Performs an action without closing the menu.'] = 'Realiza una acción sin cerrar el menú.';
L['Pet Ring'] = 'Menú radial de mascota';
L['Pet Ring Position'] = 'Posición del menú radial de mascota';
L['Pet Ring Stick'] = 'Stick del menú radial de mascota';
L['Pick a replacement bag from your inventory.'] = 'Elige una bolsa de reemplazo de tu inventario.';
L['Pick up'] = 'Coger';
L['Pickup'] = 'Recoger';
L['Pitch Axis'] = 'Eje de cabeceo';
L['Pitch-only deadzone for camera, applied before the 2D deadzone.'] = 'Zona muerta de solo cabeceo para la cámara, aplicada antes de la zona muerta 2D.';
L['Pitches the camera upwards as you zoom out.'] = 'Inclina la cámara hacia arriba al alejar el zoom.';
L['Place in slot'] = 'Colocar en ranura';
L['Place on action bar'] = 'Colocar en barra de acción';
L['Play a sound when the pointer arrow reaches its destination.'] = 'Reproducir un sonido cuando la flecha del puntero alcance su destino.';
L['Please provide a unique name for a new %s in %s:'] = 'Por favor, proporciona un nombre único para un nuevo %s en %s:';
L['Plural Button'] = 'Botón plural';
L['Pointer arrow rotates in the direction of travel, and portraits scale up and down on movement.'] = 'La flecha del puntero rota en la dirección del movimiento, y los retratos se escalan hacia arriba y abajo al moverse.';
L['Pointer arrow rotates in the direction of travel.'] = 'La flecha del puntero rota en la dirección del movimiento.';
L['Pointer Offset'] = 'Desplazamiento del puntero';
L['Pointer Size'] = 'Tamaño del puntero';
L['Position'] = 'Posición';
L['Position of the artwork.'] = 'Posición del artwork.';
L['Position of the button cluster.'] = 'Posición del clúster de botones.';
L['Position of the button.'] = 'Posición del botón.';
L['Position of the class bar.'] = 'Posición de la barra de clase.';
L['Position of the cluster bar.'] = 'Posición de la barra clúster.';
L['Position of the divider.'] = 'Posición del separador.';
L['Position of the element.'] = 'Posición del elemento.';
L['Position of the glyph.'] = 'Posición del glifo.';
L['Position of the group.'] = 'Posición del grupo.';
L['Position of the page.'] = 'Posición de la página.';
L['Position of the pet ring.'] = 'Posición del menú radial de mascota.';
L['Position of the texture.'] = 'Posición de la textura.';
L['Position of the toolbar.'] = 'Posición de la barra de herramientas.';
L['Position of the watch bar.'] = 'Posición de la barra de seguimiento.';
L['Power Level'] = 'Nivel de batería';
L['Preferred size of radial menus, in pixels.'] = 'Tamaño preferido de los menús radiales, en píxeles.';
L['Preset Load Condition'] = 'Condición de carga de preajuste';
L['Presets'] = 'Preajustes';
L['Press a ring binding to place a cursor item into the bound ring.'] = 'Pulsa un atajo de menú radial para colocar un objeto del cursor en el menú radial vinculado.';
L['Press and Hold'] = 'Pulsar y mantener';
L['Press your gamepad buttons to test them.'] = 'Pulsa los botones de tu mando para probarlos.';
L['Pressing Ctrl then Shift is a different layer from Shift then Ctrl.'] = 'Pulsar Ctrl y luego Mayús es una capa distinta de Mayús y luego Ctrl.';
L['Prevent the cursor from wrapping when navigating.'] = 'Evitar que el cursor se envuelva al navegar.';
L['Previous Word'] = 'Palabra anterior';
L['Primary accept button, to use or confirm a quick menu action.'] = 'Botón principal de aceptar, para usar o confirmar una acción del menú rápido.';
L['Primary Button'] = 'Botón principal';
L['Primary Stick'] = 'Stick principal';
L['Purple'] = 'Morado';
L['Quick Menu'] = 'Menú rápido';
L['Radial Menus'] = 'Menús radiales';
L['Radial on-screen keyboard for typing with the gamepad.'] = 'Teclado radial en pantalla para escribir con el mando.';
L['Raid Cursor'] = 'Cursor de banda';
L['Re-apply config for the active device.'] = 'Volver a aplicar la configuración del dispositivo activo.';
L['Reactivation Delay'] = 'Retardo de reactivación';
L['Realm'] = 'Reino';
L['Recharge'] = 'Recarga';
L['Recommended as first choice modifier.'] = 'Recomendado como primera elección de modificador.';
L['Recommended as second choice modifier.'] = 'Recomendado como segunda elección de modificador.';
L['Red'] = 'Rojo';
L['Reduces unexpected camera movement to reduce motion sickness.'] = 'Reduce el movimiento de cámara inesperado para reducir el mareo por movimiento.';
L['Regenerate Dictionary'] = 'Regenerar diccionario';
L['Regular'] = 'Normal';
L['Relative Anchor'] = 'Anclaje relativo';
L['Relative anchor point of the counter text on buttons.'] = 'Punto de anclaje relativo del texto del contador en los botones.';
L['Relative anchor point of the hotkey icon on group buttons.'] = 'Punto de anclaje relativo del icono de tecla rápida en botones de grupo.';
L['Relative anchor point of the hotkey text on buttons.'] = 'Punto de anclaje relativo del texto de tecla rápida en los botones.';
L['Relative anchor point of the macro text on buttons.'] = 'Punto de anclaje relativo del texto de macro en los botones.';
L['Relative Rescale'] = 'Reescalado relativo';
L['Releasing Target Friendly (Hold) without picking a target selects the nearest friend.'] = 'Soltar Objetivo amistoso (mantener) sin seleccionar fija como objetivo al amigo más cercano.';
L['Releasing Target Hostile (Hold) without picking a target selects the nearest enemy.'] = 'Soltar Objetivo hostil (mantener) sin seleccionar fija como objetivo al enemigo más cercano.';
L['Releasing the button with the stick below this keeps the camera moving.'] = 'Soltar el botón con el stick por debajo de este valor mantiene la cámara en movimiento.';
L['Reload'] = 'Recargar';
L['Remaining'] = 'Restante';
L['Remove all saved settings and bindings, disable addon, and reload interface.'] = 'Eliminar todos los ajustes y asignaciones guardados, desactivar addon y recargar la interfaz.';
L['Remove all saved settings and reload interface.'] = 'Eliminar todos los ajustes guardados y recargar la interfaz.';
L['Remove Button'] = 'Botón Eliminar';
L['Remove from %s'] = 'Quitar de %s';
L['Remove the background of the interact tooltip while it sits on a name plate.'] = 'Quita el fondo de la información de interactuar mientras está en una placa de nombre.';
L['Remove this set. This action cannot be undone.'] = 'Eliminar este conjunto. Esta acción no se puede deshacer.';
L['Rename'] = 'Renombrar';
L['Rename %s in %s:'] = 'Renombrar %s en %s:';
L['Rename this element.'] = 'Renombrar este elemento.';
L['Repeated Movement Delay'] = 'Retardo de movimiento repetido';
L['Repeated Movement First Delay'] = 'Primer retardo de movimiento repetido';
L['Replaces the default action bars with a layout designed for gamepad play.'] = 'Sustituye las barras de acción predeterminadas por un diseño pensado para jugar con mando.';
L['Replaces the default loot frame with a custom version optimized for controller navigation.'] = 'Reemplaza el marco de botín por defecto con una versión personalizada optimizada para navegación con mando.';
L['Replaces the game menu with a controller-friendly menu and a quick access ring.'] = 'Sustituye el menú del juego por un menú adaptado al mando y un anillo de acceso rápido.';
L['Request early landing from the taxi you are currently riding.'] = 'Solicitar aterrizaje temprano desde el taxi que estás montando actualmente.';
L['Requires '] = 'Requiere ';
L['Requires /reload to fully unhook when disabled.'] = 'Requiere /reload para desengancharse completamente al desactivarse.';
L['Requires a touchpad with LED support.'] = 'Requiere un panel táctil con soporte LED.';
L['Requires reload.'] = 'Requiere recarga.';
L['Requires Settings > Hide Cursor on Stick Input set to None.'] = 'Requiere Ajustes > Ocultar cursor con entrada del stick configurado a Ninguno.';
L['Requires the mouseover cast option in the game combat settings.'] = 'Requiere la opción de lanzamiento al apuntar en los ajustes de combate del juego.';
L['Requires Toggle Interface Cursor binding to use the cursor.'] = 'Requiere la asignación Alternar cursor de interfaz para usar el cursor.';
L['Reset all mapping configurations and reload. (will not affect bindings)'] = 'Restablecer todas las configuraciones de asignación y recargar. (no afectará a las asignaciones)';
L['Response to condition for custom processing.'] = 'Respuesta a condición para procesamiento personalizado.';
L['Reticle'] = 'Retícula';
L['Reticle Position'] = 'Posición de la retícula';
L['Return Button'] = 'Botón Volver';
L['Returns to the previous menu.'] = 'Vuelve al menú anterior.';
L['Reverse Mouse Handling'] = 'Invertir gestión del ratón';
L['Reverse Order'] = 'Invertir orden';
L['Reverse the order of the buttons.'] = 'Invertir el orden de los botones.';
L['right click'] = 'clic derecho';
L['Ring Manager'] = 'Gestor de menús radiales';
L['Ring Scale'] = 'Escala del menú radial';
L['Ring Size'] = 'Tamaño del menú radial';
L['Rings'] = 'Menús radiales';
L['Rings (Account)'] = 'Menús radiales (cuenta)';
L['Rings (Character)'] = 'Menús radiales (personaje)';
L['Rotation'] = 'Rotación';
L['Rotation of the divider.'] = 'Rotación del separador.';
L['Run / Walk Threshold'] = 'Umbral de correr/andar';
L['Run Tests'] = 'Ejecutar pruebas';
L['Save as default'] = 'Guardar como predeterminado';
L['Save preset from %s:'] = 'Guardar preajuste de %s:';
L['Save your current loadout to the preset list.'] = 'Guardar tu loadout actual en la lista de preajustes.';
L['Scale'] = 'Escala';
L['Scale of all radial menus, relative to UI scale.'] = 'Escala de todos los menús radiales, relativa a la escala de la interfaz.';
L['Scale of most ConsolePort frames, relative to UI scale.'] = 'Escala de la mayoría de marcos de ConsolePort, relativa a la escala de la interfaz.';
L['Scale of the cursor.'] = 'Escala del cursor.';
L['Scale of the game menu and radial companion.'] = 'Escala del menú del juego y compañero radial.';
L['Scale of the keyboard.'] = 'Escala del teclado.';
L['Scale of the pet ring.'] = 'Escala del menú radial de mascota.';
L['Scale of the toolbar menu when opened by the notch.'] = 'Escala del menú de la barra de herramientas cuando se abre con la muesca.';
L['Screen position of the ring.'] = 'Posición del menú radial en pantalla.';
L['Secondary accept button, to use or confirm a quick menu action.'] = 'Botón secundario de aceptar, para usar o confirmar una acción del menú rápido.';
L['Seconds a unit must stay picked before its tooltip shows on the name plate.'] = 'Segundos que una unidad debe permanecer seleccionada antes de que su información aparezca en la placa de nombre.';
L['Select a device from the list to continue.'] = 'Selecciona un dispositivo de la lista para continuar.';
L['Select a slot to bind %s and place this action.'] = 'Selecciona una ranura para asignar %s y colocar esta acción.';
L['Select a slot to place this action.'] = 'Selecciona una ranura para colocar esta acción.';
L['Select the device you want to configure.'] = 'Selecciona el dispositivo que quieres configurar.';
L['Select the device you want to use.'] = 'Selecciona el dispositivo que quieres usar.';
L['Selecting an item on a ring will stick until another item is chosen.'] = 'Seleccionar un objeto en un menú radial se quedará pegado hasta que se elija otro objeto.';
L['Sell'] = 'Vender';
L['Sensors'] = 'Sensores';
L['Set %d |cFF757575(%s)|r'] = 'Conjunto %d |cFF757575(%s)|r';
L['Set binding'] = 'Establecer asignación';
L['Sets if range should be a hard cutoff, even for something you can interact with.'] = 'Establece si el alcance debe ser un corte fijo, incluso para algo con lo que puedes interactuar.';
L['Share Across Characters'] = 'Compartir entre personajes';
L['Share them'] = 'Compartirlos';
L['shared by all characters'] = 'compartidos por todos los personajes';
L['Shift-click to Edit Binding'] = 'Mayús+clic para editar asignación';
L['Shift-right-click to Clear Binding'] = 'Mayús+clic derecho para borrar asignación';
L['Show a color tint on the toolbar.'] = 'Mostrar un tinte de color en la barra de herramientas.';
L['Show Ability Briefings'] = 'Mostrar resúmenes de habilidades';
L['Show Action Bar Grid on Spell Pickup'] = 'Mostrar cuadrícula de barra de acción al coger hechizo';
L['Show active buffs in the quick menu.'] = 'Mostrar mejoras activas en el menú rápido.';
L['Show active debuffs in the quick menu.'] = 'Mostrar empeoramientos activos en el menú rápido.';
L['Show Aim Indicator'] = 'Mostrar indicador de puntería';
L['Show Aiming Tooltip'] = 'Mostrar información al apuntar';
L['Show All Action Bars'] = 'Mostrar todas las barras de acción';
L['Show all enabled combinations in the cluster at all times.'] = 'Mostrar todas las combinaciones activadas en el clúster en todo momento.';
L['Show bonus bar configuration for characters without stances.'] = 'Mostrar configuración de barra de bonificación para personajes sin posturas.';
L['Show connected devices.'] = 'Mostrar dispositivos conectados.';
L['Show Default Button'] = 'Mostrar botón por defecto';
L['Show Enemy Nameplate'] = 'Mostrar placa de nombre enemiga';
L['Show Enemy Target Icon'] = 'Mostrar icono de objetivo enemigo';
L['Show Enemy Tooltip'] = 'Mostrar información enemiga';
L['Show Flyout Buttons'] = 'Mostrar botones desplegables';
L['Show Flyouts'] = 'Mostrar desplegables';
L['Show Friendly Nameplate'] = 'Mostrar placa de nombre amistosa';
L['Show Friendly Target Icon'] = 'Mostrar icono de objetivo amistoso';
L['Show Friendly Tooltip'] = 'Mostrar información amistosa';
L['Show Gauge'] = 'Mostrar medidor';
L['Show Grid'] = 'Mostrar cuadrícula';
L['Show Hard Target Tooltip'] = 'Mostrar información del objetivo fijado';
L['Show help for command(s).'] = 'Mostrar ayuda para orden(es).';
L['Show Hotkeys'] = 'Mostrar teclas rápidas';
L['Show icon above the current enemy soft target.'] = 'Mostrar icono sobre el objetivo flexible enemigo actual.';
L['Show icon above the current friendly soft target.'] = 'Mostrar icono sobre el objetivo flexible amistoso actual.';
L['Show icon above the current interactable object.'] = 'Mostrar icono sobre el objeto interactivo actual.';
L['Show icon above the current interactable target.'] = 'Mostrar icono sobre el objetivo interactivo actual.';
L['Show Interact Tooltip'] = 'Mostrar información de interactuar';
L['Show item type in the quick menu.'] = 'Mostrar tipo de objeto en el menú rápido.';
L['Show Main Icons'] = 'Mostrar iconos principales';
L['Show Modifier Icons'] = 'Mostrar iconos de modificador';
L['Show numerical cooldown text on buttons.'] = 'Mostrar texto numérico de tiempo de reutilización en los botones.';
L['Show Object Icon'] = 'Mostrar icono de objeto';
L['Show on Name Plates'] = 'Mostrar en placas de nombre';
L['Show pet action bar in the quick menu.'] = 'Mostrar barra de acción de mascota en el menú rápido.';
L['Show ping commands in the quick menu.'] = 'Mostrar órdenes de ping en el menú rápido.';
L['Show Portrait'] = 'Mostrar retrato';
L['Show portrait for the current unit, with health percentage and applicable spell casts.'] = 'Mostrar retrato para la unidad actual, con porcentaje de salud e incantaciones aplicables.';
L['Show Reticle'] = 'Mostrar retícula';
L['Show Reticle Tooltip'] = 'Mostrar información de retícula';
L['Show Status Text'] = 'Mostrar texto de estado';
L['Show Swing Timer'] = 'Mostrar temporizador de golpe';
L['Show Target Icon'] = 'Mostrar icono de objetivo';
L['Show the default mouse action button.'] = 'Mostrar el botón de acción de ratón por defecto.';
L['Show the empty buttons in the page.'] = 'Mostrar los botones vacíos en la página.';
L['Show the flyout of small buttons for the button cluster.'] = 'Mostrar el desplegable de botones pequeños para el clúster de botones.';
L['Show the hotkeys on the buttons.'] = 'Mostrar las teclas rápidas en los botones.';
L['Show the icons for main buttons.'] = 'Mostrar los iconos para botones principales.';
L['Show the icons for modifier buttons.'] = 'Mostrar los iconos para botones de modificador.';
L['Show the notch at all times instead of on mouse over.'] = 'Mostrar siempre la muesca en lugar de solo al pasar el ratón.';
L['Show the pet power and health status.'] = 'Mostrar el estado de poder y salud de la mascota.';
L['Show the pet ring when in a vehicle.'] = 'Mostrar el menú radial de mascota cuando estés en un vehículo.';
L['Show the tooltip of each unit picked while holding a hold-to-target binding.'] = 'Muestra la información de cada unidad elegida mientras se mantiene una asignación de apuntado.';
L['Show the tooltip of the interactable you are facing.'] = 'Muestra la información del elemento interactivo que tienes delante.';
L['Show the tooltip of the unit under the reticle while the cursor is hidden or centered.'] = 'Muestra la información de la unidad bajo la retícula mientras el cursor está oculto o centrado.';
L['Show the tooltip of your enemy soft target.'] = 'Muestra la información de tu objetivo flexible enemigo.';
L['Show the tooltip of your friendly soft target.'] = 'Muestra la información de tu objetivo flexible amistoso.';
L['Show the watch bars at the bottom of the toolbar.'] = 'Mostrar las barras de seguimiento en la parte inferior de la barra de herramientas.';
L['Show tooltips on buttons when moused over.'] = 'Mostrar información en los botones al pasar el ratón.';
L['Show Type Icon'] = 'Mostrar icono de tipo';
L['Show whichever layer is currently active, instead of a fixed combination.'] = 'Muestra la capa activa en cada momento, en lugar de una combinación fija.';
L['Showing it again requires a reload.'] = 'Volver a mostrarla requiere recargar.';
L['Shows the buttons that make up a modifier combination.'] = 'Muestra los botones que componen una combinación de modificadores.';
L['Sit'] = 'Sentarse';
L['Size'] = 'Tamaño';
L['Size of each button icon.'] = 'Tamaño de cada icono de botón.';
L['Size of pointer arrow, in pixels.'] = 'Tamaño de la flecha del puntero, en píxeles.';
L['Size of the button cluster.'] = 'Tamaño del clúster de botones.';
L['Size of the hotkey icon on group buttons.'] = 'Tamaño del icono de tecla rápida en botones de grupo.';
L['Size of the reticle dot, in scaled pixel units.'] = 'Tamaño del punto de la retícula, en píxeles escalados.';
L['Size of the texture.'] = 'Tamaño de la textura.';
L['Size of unit hotkeys, in pixels.'] = 'Tamaño de las teclas rápidas de unidad, en píxeles.';
L['Slots'] = 'Espacios';
L['Space'] = 'Espacio';
L['Space between icons.'] = 'Espacio entre iconos.';
L['Spacing'] = 'Espaciado';
L['Speed of cursor when it starts moving.'] = 'Velocidad del cursor cuando empieza a moverse.';
L['Split stack'] = 'Dividir pila';
L['Start moving the configuration window.'] = 'Empezar a mover la ventana de configuración.';
L['Starting point of the page.'] = 'Punto de inicio de la página.';
L['Status Bar'] = 'Barra de estado';
L['Stick to use for main radial actions.'] = 'Stick a usar para las acciones radiales principales.';
L['Stick to use for the pet ring. Default follows the radial menu primary stick.'] = 'Stick a usar para el menú radial de mascota. Por defecto sigue el stick principal de los menús radiales.';
L['Stick to use for this ring. Default follows the radial menu primary stick.'] = 'Stick a usar para este menú radial. Por defecto sigue el stick principal de los menús radiales.';
L['Sticky Color'] = 'Color pegajoso';
L['Sticky Selection'] = 'Selección pegajosa';
L['Stop sharing them'] = 'Dejar de compartirlos';
L['Strafe Angle (Combat)'] = 'Ángulo de movimiento lateral (combate)';
L['Strafe Angle (Jump)'] = 'Ángulo de movimiento lateral (salto)';
L['Strafe Angle (Travel)'] = 'Ángulo de movimiento lateral (viaje)';
L['Strafe Angle Macro Condition (Combat)'] = 'Condición macro de ángulo de movimiento lateral (combate)';
L['Strafe Angle Macro Condition (Travel)'] = 'Condición macro de ángulo de movimiento lateral (viaje)';
L['Strata'] = 'Estrato';
L['Strict Modifier Bindings'] = 'Asignaciones de modificador estrictas';
L['Stride'] = 'Zancada';
L['Style'] = 'Estilo';
L['Style of the border around main buttons.'] = 'Estilo del borde alrededor de los botones principales.';
L['Support on Patreon'] = 'Apoyar en Patreon';
L['Swap Bag'] = 'Cambiar bolsa';
L['Swap to a specified action bar layout.'] = 'Cambiar a un diseño de barra de acción especificado.';
L['Swipe Color'] = 'Color de barrido';
L['Switch Button'] = 'Botón cambiar';
L['Switch the action bar layout to %s? Your current layout will be replaced.'] = '¿Cambiar el diseño de la barra de acción a %s? Tu diseño actual será reemplazado.';
L['Switches between the main menu and the radial companion.'] = 'Alterna entre el menú principal y el compañero radial.';
L['Synchronize Bindings'] = 'Sincronizar asignaciones';
L['Synchronize Config'] = 'Sincronizar configuración';
L['Tab Target Friendly on Release'] = 'Tabular objetivo amistoso al soltar';
L['Tab Target Hostile on Release'] = 'Tabular objetivo hostil al soltar';
L['Take ownership of, and move the bag slots to the toolbar.'] = 'Tomar control de los espacios de bolsas y moverlos a la barra de herramientas.';
L['Take ownership of, and move the micro menu buttons to the toolbar.'] = 'Tomar la propiedad y mover los botones del micromenú a la barra de herramientas.';
L['Tank'] = 'Tanque';
L['Tap to Latch'] = 'Tocar para fijar';
L['Tap to Latch and Doubled Bar'] = 'Tocar para fijar y barra doble';
L['Tapping a modifier latches it until tapped again. Holding always overrides.'] = 'Tocar un modificador lo fija hasta volver a tocarlo. Mantenerlo pulsado siempre tiene prioridad.';
L['Taps for cursor clicks are right clicks instead of left.'] = 'Las pulsaciones para clics del cursor son clics derechos en lugar de izquierdos.';
L['Target'] = 'Objetivo';
L['Target Any Tab Targeting'] = 'Tabular objetivo con cualquier objetivo';
L['Target enemies automatically by looking at them.'] = 'Seleccionar enemigos automáticamente mirándolos.';
L['Target friends automatically by looking at them.'] = 'Seleccionar amigos automáticamente mirándolos.';
L['Target Match Lock'] = 'Bloqueo de coincidencia de objetivo';
L['Target Range'] = 'Alcance de objetivo';
L['Target Range Hard Cutoff'] = 'Corte fijo de alcance de objetivo';
L['Target Ring'] = 'Menú radial de objetivo';
L['Targeting Button Deadzone'] = 'Botón de selección: zona muerta';
L['Targeting Button Pullback'] = 'Botón de selección: retroceso';
L['Targeting Mode'] = 'Modo de selección de objetivo';
L['Targeting tools: raid cursor, unit hotkeys and the target ring.'] = 'Herramientas de selección: cursor de banda, teclas rápidas de unidad y el anillo de objetivos.';
L['Test Device'] = 'Probar dispositivo';
L['Texture'] = 'Textura';
L['The analog input for forward/back movement.'] = 'La entrada analógica para el movimiento adelante/atrás.';
L['The analog input for left/right Camera Yaw "look" feature.'] = 'La entrada analógica para la función «mirada» de guiñada de cámara izquierda/derecha.';
L['The analog input for left/right Camera Yaw.'] = 'La entrada analógica para guiñada de cámara izquierda/derecha.';
L['The analog input for left/right movement.'] = 'La entrada analógica para el movimiento izquierda/derecha.';
L['The analog input for up/down Camera Pitch "look" feature.'] = 'La entrada analógica para la función «mirada» de cabeceo de cámara arriba/abajo.';
L['The analog input for up/down Camera Pitch.'] = 'La entrada analógica para cabeceo de cámara arriba/abajo.';
L['The configuration is accessible by the chat command %s or from the game menu.'] = 'La configuración es accesible mediante la orden de chat %s o desde el menú del juego.';
L['The game drops the modifier from a combination that has no binding and fires the unmodified button instead. This holds those combinations empty, so a held modifier always swaps the binding set.'] = 'El juego quita el modificador de una combinación sin asignación y activa el botón sin modificar en su lugar. Esta opción mantiene vacías esas combinaciones, de modo que un modificador mantenido siempre cambia el conjunto de asignaciones.';
L['The micro menu with shortcuts and bag slots, opened by a notch or by mouse over.'] = 'El micromenú con accesos directos y ranuras de bolsas, abierto con una muesca o al pasar el ratón.';
L['The modifier can be used to nudge the cursor position with the directional pad.'] = 'El modificador puede usarse para empujar la posición del cursor con la cruceta.';
L['The modifier can be used to scroll together with the directional pad.'] = 'El modificador puede usarse para desplazarse junto con la cruceta.';
L['The notch that opens the toolbar.'] = 'La muesca que abre la barra de herramientas.';
L['The quick menu binding can be used to close the menu as well.'] = 'La asignación del menú rápido también puede usarse para cerrar el menú.';
L["The Reticle style shows the game's own swing timer instead."] = 'El estilo Retícula muestra en su lugar el temporizador de golpe del propio juego.';
L['The time it takes to transition from idle camera control to auto-adjustment (FOAS).'] = 'El tiempo que tarda en pasar del control de cámara inactivo al ajuste automático (FOAS).';
L['Thickness'] = 'Grosor';
L['Thickness in scaled pixel units.'] = 'Grosor en unidades de píxel escaladas.';
L['Thickness of the divider.'] = 'Grosor del separador.';
L['This button is necessary to use or sell an item directly from your bags.'] = 'Este botón es necesario para usar o vender un objeto directamente desde tus bolsas.';
L['This character'] = 'Este personaje';
L['This feature is only available in Classic.'] = 'Esta función solo está disponible en Classic.';
L['This only affects gamepad bindings.'] = 'Esto solo afecta a las asignaciones de mando.';
L['This will not affect your bindings, interface settings or system-wide settings.'] = 'Esto no afectará a tus asignaciones, ajustes de interfaz ni ajustes del sistema.';
L['This will not work with Xbox controllers connected via bluetooth. The Xbox Adapter is required.'] = 'Esto no funcionará con mandos Xbox conectados por Bluetooth. Se requiere el adaptador Xbox.';
L['Time in milliseconds for the opacity to change from one state to another.'] = 'Tiempo en milisegundos para que la opacidad cambie de un estado a otro.';
L['Time in seconds to automatically hide centered cursor.'] = 'Tiempo en segundos para ocultar automáticamente el cursor centrado.';
L['Time in seconds to enable free cursor.'] = 'Tiempo en segundos para activar el cursor libre.';
L['Time to clear focus after intercepting stick input, in seconds.'] = 'Tiempo para borrar el foco tras interceptar la entrada del stick, en segundos.';
L['Timeframe to catch a binding in the configuration, in seconds.'] = 'Plazo para capturar una asignación en la configuración, en segundos.';
L['Timeframe to toggle the mouse cursor when double-tapping a selected modifier.'] = 'Plazo para alternar el cursor de ratón al doble pulsar un modificador seleccionado.';
L['Tint Color'] = 'Color de tinte';
L['Toggle visibility of all modifier flyouts for cluster action bars.'] = 'Alternar la visibilidad de todos los desplegables de modificador para barras de acción clúster.';
L['Toggle visibility of all modifier flyouts.'] = 'Alternar la visibilidad de todos los desplegables de modificador.';
L['Toolbar'] = 'Barra de herramientas';
L['Tooltip'] = 'Información';
L['Tooltip Duration'] = 'Duración de información';
L['Tooltips'] = 'Información';
L['Top Bar Text Format'] = 'Formato del texto de la barra superior';
L['Top Bar Text Visibility'] = 'Visibilidad del texto de la barra superior';
L['Top speed of cursor movement.'] = 'Velocidad máxima de movimiento del cursor.';
L['Touch Tap Buttons'] = 'Botones de pulsación táctil';
L['Touch Tap Exclusive Click'] = 'Clic exclusivo de pulsación táctil';
L['Touch Tap Max Time'] = 'Tiempo máximo de pulsación táctil';
L['Touch Tap Right Click'] = 'Clic derecho de pulsación táctil';
L['Touchpad'] = 'Panel táctil';
L['Transition'] = 'Transición';
L['Transition time for opacity changes.'] = 'Tiempo de transición para cambios de opacidad.';
L['Travel Time'] = 'Tiempo de viaje';
L['Trigger button actions on press instead of release.'] = 'Activar acciones de botón al pulsar en lugar de al soltar.';
L['Triggers'] = 'Gatillos';
L['Turn Character With Camera'] = 'Girar personaje con la cámara';
L['Turn your character facing when you turn your camera angle.'] = 'Gira la dirección hacia donde mira tu personaje cuando giras el ángulo de la cámara.';
L['Type of LED color to use for the touchpad.'] = 'Tipo de color LED a usar para el panel táctil.';
L['Types are PlayStation, Xbox, or Generic.'] = 'Los tipos son PlayStation, Xbox o Genérico.';
L['Unit Hotkeys'] = 'Teclas rápidas de unidad';
L['Unit Pool'] = 'Grupo de unidades';
L['Unit Targeting'] = 'Selección de unidades';
L['Unit Tooltips on Name Plate'] = 'Información de unidad en placa de nombre';
L['Units to watch, as lists of unit tokens selected by macro conditions. Use [] for the unconditional fallback.'] = 'Unidades a vigilar, como listas de tokens seleccionadas por condiciones de macro. Usa [] como alternativa incondicional.';
L['Unknown device selected.'] = 'Dispositivo desconocido seleccionado.';
L['Unlimited Navigation'] = 'Navegación ilimitada';
L['Unmapped keyboard key(s) detected:'] = 'Tecla(s) de teclado sin asignar detectada(s):';
L['Use a targeting binding to turn a soft target into a hard target.'] = 'Usar una asignación de selección para convertir un objetivo flexible en un objetivo fijo.';
L['Use character specific addon settings for this character.'] = 'Usar ajustes de addon específicos del personaje para este personaje.';
L['Use Custom Button Set'] = 'Usar conjunto de botones personalizado';
L['Use Custom Loot Frame'] = 'Usar marco de botín personalizado';
L['Use Default Hotkey Icons'] = 'Usar iconos de tecla rápida por defecto';
L['Use Focus Mode'] = 'Usar modo foco';
L['Use Global Loot Tooltip'] = 'Usar información de botín global';
L['Use Hardware Mouse Cursor'] = 'Usar cursor de ratón por hardware';
L['Use Instant Mode'] = 'Usar modo instantáneo';
L['Use On Demand'] = 'Usar bajo demanda';
L['Use optimized pathfinding algorithm for cursor movement.'] = 'Usar un algoritmo optimizado de búsqueda de rutas para el movimiento del cursor.';
L['Use press and hold to navigate and use rings. Press, point, release.'] = 'Usa pulsar y mantener para navegar y usar los menús radiales. Pulsa, apunta, suelta.';
L['Use Static Mode'] = 'Usar modo estático';
L['Use the hardware cursor provided by the operating system.'] = 'Usar el cursor por hardware proporcionado por el sistema operativo.';
L['Use together with [@cursor] macros to place reticle spells in a single click.'] = 'Usar junto con macros [@cursor] para colocar hechizos con mira en un solo clic.';
L['Used for interacting with the world, at a center-fixed position.'] = 'Usado para interactuar con el mundo, en una posición fija central.';
L['Used when Press and Hold is disabled, and in nested rings.'] = 'Se usa cuando Mantener pulsado está desactivado y en anillos anidados.';
L['Uses global tint color when transparent.'] = 'Usa el color de tinte global cuando es transparente.';
L['Uses the default hotkey icons instead of the custom icons provided by ConsolePort.'] = 'Usa los iconos de tecla rápida por defecto en lugar de los iconos personalizados proporcionados por ConsolePort.';
L['Utility rings for spells, items and macros, selected with the radial stick.'] = 'Anillos de utilidad para hechizos, objetos y macros, seleccionados con el stick radial.';
L['Valid Action Deadzone'] = 'Zona muerta de acción válida';
L['Value below two may appear interlaced or not at all.'] = 'Un valor por debajo de dos puede aparecer entrelazado o no aparecer en absoluto.';
L['Vertical Offset'] = 'Desplazamiento vertical';
L['Vertical offset from anchor point.'] = 'Desplazamiento vertical desde el punto de anclaje.';
L['Vertical offset of the counter text on buttons.'] = 'Desplazamiento vertical del texto del contador en los botones.';
L['Vertical offset of the hotkey icon on group buttons.'] = 'Desplazamiento vertical del icono de tecla rápida en botones de grupo.';
L['Vertical offset of the hotkey prompt position, in pixels.'] = 'Desplazamiento vertical de la posición del aviso de tecla rápida, en píxeles.';
L['Vertical offset of the hotkey text on buttons.'] = 'Desplazamiento vertical del texto de tecla rápida en los botones.';
L['Vertical offset of the macro text on buttons.'] = 'Desplazamiento vertical del texto de macro en los botones.';
L['Vertical Padding'] = 'Relleno vertical';
L['Visibility'] = 'Visibilidad';
L['Visibility Condition'] = 'Condición de visibilidad';
L['Watch Bar'] = 'Barra de seguimiento';
L['Watch Bar Backdrop Color'] = 'Color de fondo de las barras de seguimiento';
L['When disabled, a button press will also act as a cursor click.'] = 'Cuando está desactivado, una pulsación de botón también actuará como un clic del cursor.';
L['When disabled, rings can only be edited from the ConsolePort settings.'] = 'Cuando está desactivado, los menús radiales solo se pueden editar desde la configuración de ConsolePort.';
L['When disabled, you will need to press the accept button to confirm a selection.'] = 'Cuando está desactivado, necesitarás pulsar el botón de aceptar para confirmar una selección.';
L['When enabled, a tap will act as a button press.'] = 'Cuando está activado, una pulsación actuará como una pulsación de botón.';
L['When set to both sticks, cursor only disables when both sticks are used together.'] = 'Cuando se configura en ambos sticks, el cursor solo se desactiva cuando se usan ambos sticks juntos.';
L['Whether client keybindings should be saved to the server.'] = 'Si las asignaciones de teclado del cliente deben guardarse en el servidor.';
L['Whether the keyboard should always be shown or only when a gamepad is active.'] = 'Si el teclado debe mostrarse siempre o solo cuando un mando está activo.';
L['Whether to save character- and account-scoped variables to the server.'] = 'Si guardar las variables a nivel de personaje y cuenta en el servidor.';
L['Which button set to use for unit hotkeys.'] = 'Qué conjunto de botones usar para teclas rápidas de unidad.';
L['Which modifier to use for modified commands.'] = 'Qué modificador usar para órdenes modificadas.';
L['Which modifier to use for nudging the cursor.'] = 'Qué modificador usar para empujar el cursor.';
L['Which modifier to use to toggle the mouse cursor when double-tapped.'] = 'Qué modificador usar para alternar el cursor de ratón al doble pulsarlo.';
L['Which modifier to use with the movement buttons to move the cursor.'] = 'Qué modificador usar con los botones de movimiento para mover el cursor.';
L['While held down, can simulate dragging by clicking on the directional pad.'] = 'Mientras se mantenga pulsado, puede simular arrastrar haciendo clic en la cruceta.';
L['While the condition is true, the bar shows the slots of the bar its cable is plugged into, and your bindings use those slots. Rules are checked from the top, and the first true rule wins. With no rule true, the bar shows its own slots.'] = 'Mientras la condición se cumple, la barra muestra las ranuras de la barra a la que está conectado su cable, y tus asignaciones usan esas ranuras. Las reglas se comprueban desde arriba, y gana la primera que se cumpla. Si no se cumple ninguna regla, la barra muestra sus propias ranuras.';
L['Width'] = 'Anchura';
L['Width of the artwork.'] = 'Anchura del artwork.';
L['Width of the cluster bar.'] = 'Anchura de la barra clúster.';
L['Width of the crosshair, in scaled pixel units.'] = 'Anchura de la mira, en unidades de píxel escaladas.';
L['Width of the group.'] = 'Anchura del grupo.';
L['Width of the key in column units.'] = 'Anchura de la tecla en unidades de columna.';
L['Width of the watch bar.'] = 'Anchura de la barra de seguimiento.';
L['Wipe Dictionary'] = 'Borrar diccionario';
L['Wired'] = 'Con cable';
L['Works like a regular action bar, which displays the action slots of a specified action page.'] = 'Funciona como una barra de acción normal, que muestra las ranuras de acción de una página de acción especificada.';
L['World'] = 'Mundo';
L['World interaction helpers: quick menu, loot frame and temporary ability prompts.'] = 'Ayudas para interactuar con el mundo: menú rápido, ventana de botín y avisos de habilidades temporales.';
L['X Offset'] = 'Desplazamiento X';
L['XP'] = 'XP';
L['XP and reputation bars with a color tint, and the class specific bars.'] = 'Barras de EXP y reputación con un tinte de color, y las barras específicas de clase.';
L['XP Bar Color'] = 'Color de barra de XP';
L['Y Offset'] = 'Desplazamiento Y';
L['Yaw Axis'] = 'Eje de guiñada';
L['Yaw-only deadzone for camera, applied before the 2D deadzone.'] = 'Zona muerta de solo guiñada para la cámara, aplicada antes de la zona muerta 2D.';
L['Your bar'] = 'Tu barra';
L['your current loadout'] = 'tu loadout actual';
---------------------------------------------------------------
-- Literal block entries
---------------------------------------------------------------
L['%s is already bound to\n%s\n\nDo you want to change it to\n%s?'] = [[%s ya está asignado a
%s

¿Quieres cambiarlo a
%s?]];
L['+ Normal\n- Inverted'] = [[+ Normal
- Invertido]];
L['A modifier gets its own bar, which combines with nothing. With Tap to Latch, double tap to swap to it until tapped again. Without, tap then hold to use it while held.'] = [[Un modificador obtiene su propia barra, que no se combina con nada. Con Tocar para fijar: toca dos veces para cambiar a ella hasta volver a tocar. Sin él: toca y mantén para usarla mientras se mantiene.]];
L['Basic redirect cannot route macros or ambiguous spells. Use target mode or focus mode with [@focus] macros to control behavior.'] = [[La redirección básica no puede enrutar macros ni hechizos ambiguos. Usa el modo objetivo o el modo foco con macros [@focus] para controlar el comportamiento.]];
L['Button or combination used to click when a given condition applies, but act as a normal binding otherwise.'] = [[Botón o combinación usado para hacer clic cuando se aplica una condición dada, pero actúa como asignación normal en otro caso.]];
L['Change how the raid cursor acquires a target. Redirect and focus modes will reroute appropriate spells without changing your target.'] = [[Cambia cómo el cursor de banda adquiere un objetivo. Los modos de redirección y foco redirigirán hechizos apropiados sin cambiar tu objetivo.]];
L['Choose whether this character, or all characters, use their own loadout and bar settings or the shared ones. Bindings and action bar contents stay per character.'] = [[Elige si este personaje, o todos los personajes, usan su propio loadout y ajustes de barras o los compartidos. Los atajos y el contenido de las barras de acción siguen siendo por personaje.]];
L['Container names are resolved from the global environment. Invalid entries are ignored; if no entry resolves, UIParent is used.'] = [[Los nombres de los contenedores se resuelven desde el entorno global. Las entradas no válidas se ignoran; si ninguna entrada se resuelve, se usa UIParent.]];
L['Controls when your character transitions from strafing to facing your movement stick direction while in combat. Expressed in degrees, from looking straight forward.'] = [[Controla cuándo tu personaje pasa del movimiento lateral a mirar en la dirección de tu stick de movimiento mientras está en combate. Expresado en grados, desde mirar al frente.]];
L['Controls when your character transitions from strafing to facing your movement stick direction while in the air. Expressed in degrees, from looking straight forward.'] = [[Controla cuándo tu personaje pasa del movimiento lateral a mirar en la dirección de tu stick de movimiento mientras está en el aire. Expresado en grados, desde mirar al frente.]];
L['Controls when your character transitions from strafing to facing your movement stick direction. Expressed in degrees, from looking straight forward.'] = [[Controla cuándo tu personaje pasa del movimiento lateral a mirar en la dirección de tu stick de movimiento. Expresado en grados, desde mirar al frente.]];
L['Descending order is canonical: M2M1 is the Ctrl and Shift modifiers held together. Other orders are distinct layers only while Modifier Order is enabled, and the same modifier twice, such as M1M1, is its doubled bar.'] = [[El orden descendente es el canónico: M2M1 son los modificadores Ctrl y Mayús mantenidos juntos. Otros órdenes son capas distintas solo mientras Orden de modificadores está activado, y el mismo modificador dos veces, como M1M1, es su barra doble.]];
L['Drawn on the key in place of its text. Plain text, or a texture or atlas escape sequence. A lua key keeps its label under its name.'] = [[Se muestra en la tecla en lugar de su texto. Texto plano o una secuencia de escape de textura o atlas. Una tecla lua conserva su etiqueta bajo su nombre.]];
L['Draws a ring around the reticle that fills over each auto attack swing. Dual wield splits it by hand. Dims while the target is out of swing range.'] = [[Dibuja un anillo alrededor de la retícula que se llena con cada ataque automático. Con doble empuñadura se divide por mano. Se atenúa mientras el objetivo está fuera del alcance del golpe.]];
L["Draws an arrow on the ground from your character at the camera stick's angle while a targeting button is held."] = [[Dibuja una flecha en el suelo desde tu personaje en el ángulo del stick de cámara mientras se mantiene pulsado un botón de selección de objetivo.]];
L['Enable custom mouse handling, automating cursor toggling and timeout while using left and right mouse button emulation.'] = [[Activar gestión personalizada del ratón, automatizando el alternado del cursor y el tiempo de espera mientras se usa la emulación de botones izquierdo y derecho del ratón.]];
L['Explicit only matches hard locked targets through using a targeting binding, while implicit matches targets you attack.'] = [[Explícito solo coincide con objetivos fijos a través de usar una asignación de selección, mientras que implícito coincide con objetivos que atacas.]];
L['Groups button combinations in circular clusters which switch between different actions when modifiers are used.'] = [[Agrupa combinaciones de botones en clústeres circulares que alternan entre diferentes acciones cuando se usan modificadores.]];
L['How far the camera stick must be pushed while a targeting button is held before it picks targets instead of moving the camera.'] = [[Cuánto hay que empujar el stick de cámara mientras se mantiene un botón de selección antes de que elija objetivos en lugar de mover la cámara.]];
L['How far the camera stick must ease back from its furthest push before the pick is released, letting the next push select again.'] = [[Cuánto debe retroceder el stick de cámara desde su empuje máximo antes de liberar la elección, dejando que el siguiente empuje vuelva a seleccionar.]];
L['How flat the ground is drawn under the aim indicator. Lower values match a camera closer to the ground.'] = [[Cuán plano se dibuja el suelo bajo el indicador de puntería. Los valores más bajos corresponden a una cámara más cercana al suelo.]];
L['Left mouse button emulation toggles center-fixed mode instead of free-roaming mode. Right mouse button emulation toggles free-roaming mode instead of center-fixed mode.'] = [[La emulación del botón izquierdo del ratón alterna el modo fijo centrado en lugar del modo libre. La emulación del botón derecho del ratón alterna el modo libre en lugar del modo fijo centrado.]];
L['Loadout and bar settings are currently %s.\n\n%s for this character, or for all characters? All characters sets the account default, which every character follows unless it has its own choice. The interface will reload. Nothing is deleted.'] = [[El loadout y los ajustes de barras son actualmente %s.

¿%s para este personaje o para todos los personajes? Todos los personajes establece el valor predeterminado de la cuenta, que todos los personajes siguen salvo que tengan su propia elección. La interfaz se recargará. No se borra nada.]];
L['Macro condition to enable the click override button. The default condition clicks right mouse button when there is no enemy target.'] = [[Condición de macro para activar el botón de sustitución de clic. La condición por defecto hace clic derecho cuando no hay objetivo enemigo.]];
L['Notch: click the notch or press the binding, and the menu stays open. Hover: the menu slides out while the mouse is over the toolbar and closes shortly after it leaves, at its native size.'] = [[Muesca: haz clic en la muesca o pulsa la asignación, y el menú permanece abierto. Al pasar el ratón: el menú se despliega mientras el ratón está sobre la barra de herramientas y se cierra poco después de salir, a su tamaño original.]];
L['Opacity is expressed in percentage, where 100 is fully visible and 0 is fully transparent. Values outside of the 0-100 range will be clamped.'] = [[La opacidad se expresa en porcentaje, donde 100 es totalmente visible y 0 totalmente transparente. Los valores fuera del rango 0-100 se ajustarán.]];
L['Pressing Target Any (Hold) first selects the nearest enemy or friend. The reticle then adjusts the pick while held.'] = [[Al pulsar Cualquier objetivo (mantener) se selecciona primero al enemigo o amigo más cercano. La retícula ajusta después la selección mientras se mantiene.]];
L['Radial types with the sticks and face buttons. Grid is a classic keyboard: the d-pad or left stick moves between keys, up from the top row reaches word suggestions, and the cursor, mouse or gyro can point and click.'] = [[Radial escribe con los sticks y los botones frontales. Rejilla es un teclado clásico: la cruceta o el stick izquierdo se mueven entre teclas, subir desde la fila superior llega a las sugerencias de palabras, y el cursor, el ratón o el giroscopio pueden apuntar y hacer clic.]];
L['Show group loot rolls in the quick menu, allowing you to roll on items using gamepad buttons while in combat.'] = [[Mostrar tiradas de botín de grupo en el menú rápido, permitiéndote tirar el dado para objetos usando botones del mando en combate.]];
L['Show the tooltip of your current target whenever no aiming, interact or reticle tooltip is showing.'] = 'Muestra la información de tu objetivo actual mientras no se muestre información de apuntado, de interactuar ni de retícula.';
L['Sticks: each stick moves its own pointer over the grid and snaps to the nearest key on release. Gyro: tilt points at a key.'] = [[Sticks: cada stick mueve su propio puntero sobre la rejilla y se ajusta a la tecla más cercana al soltarlo. Giroscopio: inclinar apunta a una tecla.]];
L['Takes the format of...\n'] = [[Toma el formato de…
]];
L['Text the key types. Wrap a lua chunk as <Name: code> to pick from the list it returns. Label changes how the key looks, not what it types.'] = [[Texto que escribe la tecla. Envuelve un fragmento lua como <Name: code> para elegir de la lista que devuelve. La etiqueta cambia el aspecto de la tecla, no lo que escribe.]];
L['The bindings underlying the button combinations will be unavailable while the cursor is in use.\n\nModifier can also be configured on a per button basis.'] = [[Las asignaciones subyacentes a las combinaciones de botones no estarán disponibles mientras se usa el cursor.

El modificador también puede configurarse por botón.]];
L['Timeout clears focus after a set time, deadzone clears focus when stick input is neutral.'] = [[El tiempo de espera borra el foco tras un tiempo definido, la zona muerta borra el foco cuando la entrada del stick es neutral.]];
L['Use a custom set of buttons for the game menu, otherwise the button set will be dynamically determined.'] = [[Usar un conjunto personalizado de botones para el menú del juego, de lo contrario el conjunto se determinará dinámicamente.]];
L['Use a shoulder button combined with crosshair for smooth and precise interactions. The click is performed at crosshair or cursor location.'] = [[Usa un botón superior combinado con la mira para interacciones suaves y precisas. El clic se realiza en la posición de la mira o del cursor.]];
L['Use global game tooltip for loot information, allowing other addons to add information to lootable items.'] = [[Usar la información de juego global para información de botín, permitiendo a otros addons añadir información a objetos saqueables.]];
L['Vertical position of the reticle, centered cursor and targeting, as fraction of screen height.'] = [[Posición vertical de la retícula, el cursor centrado y la selección de objetivo, como fracción de la altura de la pantalla.]];
L['Watch bars include XP, reputation, honor, artifact power, azerite, and house favor where available.'] = [[Las barras de seguimiento incluyen XP, reputación, honor, poder de artefacto, azerita y favor de la casa cuando esté disponible.]];
L['When set to zero, always face your movement stick direction.\nWhen set to max, never face your movement stick direction.'] = [[Cuando se configura a cero, siempre mira en la dirección de tu stick de movimiento.
Cuando se configura al máximo, nunca mira en la dirección de tu stick de movimiento.]];
L['While disabled, cursor timeout, and toggling between free-roaming and center-fixed cursor are also disabled.'] = [[Mientras esté desactivado, el tiempo de espera del cursor y la alternancia entre cursor libre y fijo central también están desactivados.]];
L['Your %s device has separate handling for Bluetooth and wired connection.\nWhich one are you using?'] = [[Tu dispositivo %s tiene gestión separada para conexión Bluetooth y por cable.
¿Cuál estás usando?]];
---------------------------------------------------------------
-- Additional display strings
---------------------------------------------------------------
L['   Vendor: |cFF00FFFF%s|r, Product: |cFF00FFFF%s|r, Config: %s, Battery Level: %s'] = '   Fabricante: |cFF00FFFF%s|r, Producto: |cFF00FFFF%s|r, Configuración: %s, Nivel de batería: %s';
L['%s was added to your utility ring. Use: %s'] = '%s se ha añadido a tu menú radial de utilidad. Usa: %s';
L['%s was removed from your utility ring.'] = '%s se ha eliminado de tu menú radial de utilidad.';
L['<none>'] = '<ninguno>';
L['A doubled modifier is a bar of its own and cannot be combined with others.'] = 'Un modificador doble es una barra propia y no puede combinarse con otros.';
L['Action Buttons'] = 'Botones de acción';
L['Action bar settings have been reset to default.'] = 'Los ajustes de la barra de acción se han restablecido a los valores predeterminados.';
L['All presets are valid.'] = 'Todos los preajustes son válidos.';
L['An override bar is active, can use either vehicle UI or an unskinned override bar.'] = 'Hay una barra de sustitución activa; puede usar la interfaz de vehículo o una barra de sustitución sin aspecto propio.';
L['An override bar is active, used when the specific scenario does not have a vehicle UI.'] = 'Hay una barra de sustitución activa, usada cuando el escenario concreto no tiene interfaz de vehículo.';
L['Arguments'] = 'Argumentos';
L['Around'] = 'Alrededor';
L['Artifact'] = 'Artefacto';
L['Bar'] = 'Barra';
L['Beveled'] = 'Biselado';
L['Bindings are removed from the element.'] = 'Las asignaciones se quitan del elemento.';
L['Bindings are set to the element when it is hidden.'] = 'Las asignaciones se establecen en el elemento cuando está oculto.';
L['Bindings are set to the element when it is shown.'] = 'Las asignaciones se establecen en el elemento cuando se muestra.';
L['Bindings are set to the element.'] = 'Las asignaciones se establecen en el elemento.';
L['Bluetooth set to %s for %s.'] = 'Bluetooth establecido en %s para %s.';
L['Button set to swap to, where n is the modifier number. Multiple modifiers can be combined.'] = 'Conjunto de botones al que cambiar, donde n es el número del modificador. Se pueden combinar varios modificadores.';
L['Button that emulates the |cff0070ddAlt|r key. Hold this button to swap all your binding sets.'] = 'Botón que emula la tecla |cff0070ddAlt|r. Mantén pulsado este botón para cambiar todos tus conjuntos de asignaciones.';
L['Button that emulates the |cff0070ddCtrl|r key. Hold this button to swap your binding set.'] = 'Botón que emula la tecla |cff0070ddCtrl|r. Mantén pulsado este botón para cambiar tu conjunto de asignaciones.';
L['Button that emulates the |cff0070ddShift|r key. Hold this button to swap your binding set.'] = 'Botón que emula la tecla |cff0070ddMayús|r. Mantén pulsado este botón para cambiar tu conjunto de asignaciones.';
L['Button that emulates |cff0070ddLeft Click|r while controlling the mouse cursor.'] = 'Botón que emula el |cff0070ddclic izquierdo|r mientras controlas el cursor del ratón.';
L['Button that emulates |cff0070ddRight Click|r while controlling the mouse cursor.'] = 'Botón que emula el |cff0070ddclic derecho|r mientras controlas el cursor del ratón.';
L['Camera'] = 'Cámara';
L['Center'] = 'Centro';
L['Changes the opacity of the element based on the condition.'] = 'Cambia la opacidad del elemento según la condición.';
L['Class'] = 'Clase';
L['Cluster'] = 'Clúster';
L['Cone'] = 'Cono';
L['Config was applied for your %s device.'] = 'Se ha aplicado la configuración a tu dispositivo %s.';
L['Connected devices:'] = 'Dispositivos conectados:';
L['ConsolePort: upgrading action bar layout...'] = 'ConsolePort: actualizando la disposición de la barra de acción...';
L['CtrlShift'] = 'Ctrl+Mayús';
L['Custom'] = 'Personalizado';
L['Deadzone'] = 'Zona muerta';
L['Device test concluded.'] = 'Prueba de dispositivo finalizada.';
L['Disabled'] = 'Desactivado';
L['DividerLeft'] = 'Separador izquierdo';
L['DividerMid'] = 'Separador central';
L['DividerRight'] = 'Separador derecho';
L['Double scale.'] = 'Escala doble.';
L['Dragonriding'] = 'Dracoequitación';
L['Dynamic'] = 'Dinámico';
L['Dynamic page number, matching the global page number.'] = 'Número de página dinámico, que coincide con el número de página global.';
L['Either'] = 'Cualquiera';
L['Empty condition, always true.'] = 'Condición vacía, siempre verdadera.';
L['Enabled'] = 'Activado';
L['Expired ring %s removed from %s.'] = 'Menú radial caducado %s eliminado de %s.';
L['Explicit'] = 'Explícito';
L['Faction'] = 'Facción';
L['Failed to add new ring with name %s, because it already exists.'] = 'No se ha podido añadir un nuevo menú radial con el nombre %s porque ya existe.';
L['Frame %s was added under %s.'] = 'El marco %s se ha añadido bajo %s.';
L['Frame %s was registered to %s, but does not exist yet.'] = 'El marco %s se ha registrado en %s, pero aún no existe.';
L['Frame %s was removed from %s.'] = 'El marco %s se ha eliminado de %s.';
L['Frame %s was reset.'] = 'El marco %s se ha restablecido.';
L['Frame owner %s is not eligble. Reason: %s'] = 'El propietario de marco %s no es apto. Motivo: %s';
L['Friendly'] = 'Amistoso';
L['Front'] = 'Frontal';
L['Fully opaque.'] = 'Totalmente opaco.';
L['Fully transparent.'] = 'Totalmente transparente.';
L['Gamepad'] = 'Mando';
L['Global condition for the visibility of the action bar. This is shared across all action bars.'] = 'Condición global para la visibilidad de la barra de acción. Se comparte entre todas las barras de acción.';
L['GlyphLayer'] = 'Glifo de capa';
L['GlyphShift'] = 'Glifo de Mayús';
L['Group'] = 'Grupo';
L['Gyro'] = 'Giroscopio';
L['Gyro X'] = 'Giroscopio X';
L['Gyro Y'] = 'Giroscopio Y';
L['Half scale.'] = 'Media escala.';
L['Half visible.'] = 'Medio visible.';
L['Height condition of the texture. Accepts pairs of a macro condition and a height, or a single height.'] = 'Condición de altura de la textura. Acepta pares de una condición de macro y una altura, o una única altura.';
L['Hide the action bar(s).'] = 'Oculta la(s) barra(s) de acción.';
L['Hide the element.'] = 'Oculta el elemento.';
L['Hold Shift + Left Click to move.'] = 'Mantén Mayús + clic izquierdo para mover.';
L['Hostile'] = 'Hostil';
L['Implicit'] = 'Implícito';
L['Invalid item removed from %s in slot %d.'] = 'Objeto no válido eliminado de %s en la ranura %d.';
L['Invalid layout data, ignoring changes.'] = 'Datos de diseño no válidos; se ignoran los cambios.';
L['Invalid spell removed from %s in slot %d.'] = 'Hechizo no válido eliminado de %s en la ranura %d.';
L['Keep Character Centered'] = 'Mantener al personaje centrado';
L['Keyboard command buttons were restored to your saved choices.'] = 'Los botones de comando del teclado se han restaurado a tus opciones guardadas.';
L['Keyboard dictionary has been reset to default.'] = 'El diccionario del teclado se ha restablecido a los valores predeterminados.';
L['Keyboard dictionary has been wiped.'] = 'El diccionario del teclado se ha borrado.';
L['Keyboard layout has been updated.'] = 'El diseño del teclado se ha actualizado.';
L['Large'] = 'Grande';
L['Layout "%s" does not exist.'] = 'La disposición «%s» no existe.';
L['Left Stick X'] = 'Stick izquierdo X';
L['Left Stick Y'] = 'Stick izquierdo Y';
L['Left Trigger'] = 'Gatillo izquierdo';
L['Modifier condition of the element. Accepts pairs of a macro condition and a modifier.'] = 'Condición de modificador del elemento. Acepta pares de una condición de macro y un modificador.';
L['Module selection now lives in the AddOns list; your modules were restored there.'] = 'La selección de módulos está ahora en la lista de addons; tus módulos se han restaurado allí.';
L['No active config found.'] = 'No se ha encontrado ninguna configuración activa.';
L['No connected devices found.'] = 'No se han encontrado dispositivos conectados.';
L['NoCombat'] = 'Fuera de combate';
L['Nomod'] = 'Sin modificador';
L['Normal scale.'] = 'Escala normal.';
L['Off'] = 'Desactivado';
L['Page number to forward to the response handler.'] = 'Número de página que se reenvía al controlador de respuesta.';
L['Petring'] = 'Menú radial de mascota';
L['Ping'] = 'Señal';
L['Player'] = 'Jugador';
L['Player action bar setup.'] = 'Configuración de la barra de acción del jugador.';
L['Player is in a pet battle.'] = 'El jugador está en una batalla de mascotas.';
L['Possess bar is visible, such as Mind Control or Eyes of the Beast.'] = 'La barra de posesión está visible, como con Control mental u Ojos de la bestia.';
L['Prefix for matching a modifier being held.'] = 'Prefijo para detectar un modificador mantenido.';
L['Preset %s cannot be modified.'] = 'El preajuste %s no se puede modificar.';
L['Preset %s has been applied.'] = 'Se ha aplicado el preajuste %s.';
L['Preset %s has been created.'] = 'Se ha creado el preajuste %s.';
L['Preset %s has been deleted.'] = 'Se ha eliminado el preajuste %s.';
L['Preset %s is not a valid layout.'] = 'El preajuste %s no es una disposición válida.';
L['Preset icon cannot be empty.'] = 'El icono del preajuste no puede estar vacío.';
L['Preset key %s already exists.'] = 'La clave de preajuste %s ya existe.';
L['Preset key cannot be empty.'] = 'La clave del preajuste no puede estar vacía.';
L['Preset key is unchanged.'] = 'La clave del preajuste no ha cambiado.';
L['Preset name cannot be empty.'] = 'El nombre del preajuste no puede estar vacío.';
L['Raid cursor scan failed due to combat lockdown. Waiting for combat to end...'] = 'El escaneo del cursor de banda ha fallado por el bloqueo de combate. Esperando a que termine el combate...';
L['Redirect'] = 'Redirección';
L['Reduce Camera Motion'] = 'Reducir movimiento de la cámara';
L['Removed bindings that cannot be used: %s'] = 'Se han eliminado asignaciones que no se pueden usar: %s';
L['Requires |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r to control each button individually.'] = 'Requiere |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r para controlar cada botón individualmente.';
L['Resolves to the current override or vehicle page.'] = 'Se resuelve a la página de sustitución o de vehículo actual.';
L['Right'] = 'Derecha';
L['Right Stick X'] = 'Stick derecho X';
L['Right Stick Y'] = 'Stick derecho Y';
L['Right Trigger'] = 'Gatillo derecho';
L['Rings settings have been reset to default.'] = 'Los ajustes de menús radiales se han restablecido a los valores predeterminados.';
L['Scales the element to the applicable scale.'] = 'Escala el elemento a la escala correspondiente.';
L['Selected page 1 (default)'] = 'Página 1 seleccionada (predeterminada)';
L['Selected page 2'] = 'Página 2 seleccionada';
L['Selected page 3'] = 'Página 3 seleccionada';
L['Selected page 4'] = 'Página 4 seleccionada';
L['Selected page 5'] = 'Página 5 seleccionada';
L['Selected page 6'] = 'Página 6 seleccionada';
L['Sends the resulting page to the response handler for post-processing.'] = 'Envía la página resultante al controlador de respuesta para su posprocesamiento.';
L['Sets or unsets applicable bindings to the element.'] = 'Establece o quita las asignaciones correspondientes en el elemento.';
L['Sets the height of the texture to the applicable value.'] = 'Establece la altura de la textura en el valor correspondiente.';
L['Sets the resulting page to the action headers, which in turn update the action buttons.'] = 'Establece la página resultante en las cabeceras de acción, que a su vez actualizan los botones de acción.';
L['Sets the visibility of all action bar components based on the result of the condition.'] = 'Establece la visibilidad de todos los componentes de la barra de acción según el resultado de la condición.';
L['Sets the width of the texture to the applicable value.'] = 'Establece la anchura de la textura en el valor correspondiente.';
L['Settings have been reset to default.'] = 'Los ajustes se han restablecido a los valores predeterminados.';
L['Shift'] = 'Mayús';
L['Shorthand for no modifiers.'] = 'Abreviatura de ningún modificador.';
L['Shorthand for the Alt modifier.'] = 'Abreviatura del modificador Alt.';
L['Shorthand for the Ctrl modifier.'] = 'Abreviatura del modificador Ctrl.';
L['Shorthand for the Shift modifier.'] = 'Abreviatura del modificador Mayús.';
L['Show Buffs'] = 'Mostrar beneficios';
L['Show Debuffs'] = 'Mostrar perjuicios';
L['Show the action bar(s).'] = 'Muestra la(s) barra(s) de acción.';
L['Show the element.'] = 'Muestra el elemento.';
L['Shows or hides the element based on the condition.'] = 'Muestra u oculta el elemento según la condición.';
L['Skipped layout element %s: %s'] = 'Elemento de disposición %s omitido: %s';
L['Snap'] = 'Ajuste';
L['Stance/Form 1'] = 'Actitud/Forma 1';
L['Stance/Form 2'] = 'Actitud/Forma 2';
L['Stance/Form 3'] = 'Actitud/Forma 3';
L['Stance/Form 4'] = 'Actitud/Forma 4';
L['States'] = 'Estados';
L['Static page number to swap to.'] = 'Número de página estático al que cambiar.';
L['Swaps the buttons to show the applicable modifier.'] = 'Cambia los botones para mostrar el modificador correspondiente.';
L['Tapping the same modifier twice needs the Doubled Bar option enabled.'] = 'Tocar dos veces el mismo modificador requiere tener activada la opción Barra doble.';
L['Temporarily shapeshifted, but not forms or stances that have their own action bar.'] = 'Cambio de forma temporal, salvo las formas o actitudes que tienen su propia barra de acción.';
L['TextureAtlas'] = 'Textura de atlas';
L['TextureID'] = 'ID de textura';
L['TexturePath'] = 'Ruta de textura';
L['That button is reserved for %s.'] = 'Ese botón está reservado para %s.';
L['The import data contains some outdated content. It will not be imported.'] = 'Los datos de importación contienen contenido obsoleto. No se importarán.';
L['The import data is invalid.'] = 'Los datos de importación no son válidos.';
L['The resulting page number to set on the action headers.'] = 'El número de página resultante que se establece en las cabeceras de acción.';
L['The resulting value from the condition handler.'] = 'El valor resultante del controlador de condición.';
L['The same modifier twice is its doubled bar, reached by double tapping it.'] = 'El mismo modificador dos veces es su barra doble, a la que se llega tocándolo dos veces.';
L['This action will remove all your saved settings and reload your interface.'] = 'Esta acción eliminará todos tus ajustes guardados y recargará la interfaz.';
L['Those modifiers do not form a layer that can be bound.'] = 'Esos modificadores no forman una capa que se pueda asignar.';
L['Timeout'] = 'Tiempo de espera';
L['Tints the texture with the applicable color.'] = 'Tiñe la textura con el color correspondiente.';
L['TouchPad X'] = 'Panel táctil X';
L['TouchPad Y'] = 'Panel táctil Y';
L['Unknown command |cFF00FFFF%s|r.'] = 'Comando desconocido |cFF00FFFF%s|r.';
L['Usage: |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r'] = 'Uso: |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r';
L['Validating preset %s...'] = 'Validando el preajuste %s...';
L['Value %s set at %s.'] = 'Valor %s establecido en %s.';
L['Value found for %s:'] = 'Valor encontrado para %s:';
L['Value not found for %s.'] = 'Valor no encontrado para %s.';
L['Variable |cFFFFFFFF%s|r reset to default.'] = 'Variable |cFFFFFFFF%s|r restablecida al valor predeterminado.';
L['Variable |cFFFFFFFF%s|r updated to:'] = 'Variable |cFFFFFFFF%s|r actualizada a:';
L['Vehicle'] = 'Vehículo';
L['Vehicle UI is active.'] = 'La interfaz de vehículo está activa.';
L['VehicleL'] = 'Vehículo izquierdo';
L['VehicleR'] = 'Vehículo derecho';
L['Watchbar'] = 'Barra de seguimiento';
L['Width condition of the texture. Accepts pairs of a macro condition and a width, or a single width.'] = 'Condición de anchura de la textura. Acepta pares de una condición de macro y una anchura, o una única anchura.';
L['Your gamepad configuration has changed.'] = 'La configuración de tu mando ha cambiado.';
---------------------------------------------------------------
-- Additional block entries (multi-line values)
---------------------------------------------------------------
L['A simple value (number, string, boolean) to forward to the response handler where the real action page number is calculated.'] = [[Un valor simple (número, cadena, booleano) que se reenvía al controlador de respuesta, donde se calcula el número real de la página de acción.]];
L['Binding override condition of the element. Accept pairs of a macro condition and an override state, or a single override state.'] = [[Condición de sustitución de asignaciones del elemento. Acepta pares de una condición de macro y un estado de sustitución, o un único estado de sustitución.]];
L['Dynamic will use the button set that does not conflict with your |cff0070ddL[Target Unit Frames (Hold)]|r binding.'] = [[Dinámico usará el conjunto de botones que no entre en conflicto con tu asignación |cff0070ddL[Target Unit Frames (Hold)]|r.]];
L['E.g. |cff0070dd[group:party] party1-4, player [] player|r watches your party while grouped, otherwise only yourself.'] = [[P. ej., |cff0070dd[group:party] party1-4, player [] player|r vigila a tu grupo mientras estás agrupado; si no, solo a ti.]];
L['Error while compiling:\n%s'] = [[Error al compilar:
%s]];
L['Failed to load %s. Reason: %s\nPlease check your installation.'] = [[No se ha podido cargar %s. Motivo: %s
Comprueba tu instalación.]];
L['Failed to set binding %s to %s.\nPlease report this bug using in-game customer support.\nSteps to resolve for now:\n1. Backup bindings.\n2. Exit the game completely.\n3. Remove WTF/Account/%s/bindings-cache.wtf.\n4. Restart the game and restore bindings from backup.'] = [[No se ha podido establecer la asignación %s en %s.
Informa de este error mediante el servicio de atención al cliente del juego.
Pasos para resolverlo por ahora:
1. Haz una copia de seguridad de las asignaciones.
2. Sal del juego por completo.
3. Elimina WTF/Account/%s/bindings-cache.wtf.
4. Reinicia el juego y restaura las asignaciones desde la copia de seguridad.]];
L['File condition of the texture. Accepts pairs of a macro condition and an atlas name or texture path, or a single atlas name or texture path.'] = [[Condición de archivo de la textura. Acepta pares de una condición de macro y un nombre de atlas o ruta de textura, o un único nombre de atlas o ruta de textura.]];
L['Global condition of the action bar page. Accepts pairs of a macro condition and a page number, or a single page number.'] = [[Condición global de la página de barra de acción. Acepta pares de una condición de macro y un número de página, o un único número de página.]];
L['Global post-processing in Lua of the action bar page condition. This is shared across all action bars and systems. Restricted environment API only.'] = [[Posprocesamiento global en Lua de la condición de página de barra de acción. Se comparte entre todas las barras de acción y sistemas. Solo API del entorno restringido.]];
L['Invalid item removed from %s:\nID: %s\nLink: %s'] = [[Objeto no válido eliminado de %s:
ID: %s
Enlace: %s]];
L['Invalid raid cursor filter:\n%s\nThe default filter has been applied.'] = [[Filtro del cursor de banda no válido:
%s
Se ha aplicado el filtro predeterminado.]];
L['Invalid spell removed from %s:\nID: %s\nLink: %s'] = [[Hechizo no válido eliminado de %s:
ID: %s
Enlace: %s]];
L['Method execution failed in %s handler:\n%s'] = [[Fallo al ejecutar el método en el controlador %s:
%s]];
L['Opacity condition of the element. Accepts pairs of a macro condition and an opacity in percentage, or a single opacity value.'] = [[Condición de opacidad del elemento. Acepta pares de una condición de macro y una opacidad en porcentaje, o un único valor de opacidad.]];
L['Page condition of the element. Accepts pairs of a macro condition and a page identifier, or a single page number.'] = [[Condición de página del elemento. Acepta pares de una condición de macro y un identificador de página, o un único número de página.]];
L['Raid cursor filter failed a test:\n%s\nThe default filter has been applied.'] = [[El filtro del cursor de banda no ha superado una prueba:
%s
Se ha aplicado el filtro predeterminado.]];
L['Scale condition of the element. Accepts pairs of a macro condition and a scale in percentage, or a single scale value.'] = [[Condición de escala del elemento. Acepta pares de una condición de macro y una escala en porcentaje, o un único valor de escala.]];
L['Script execution failed in %s handler:\n%s'] = [[Fallo al ejecutar el script en el controlador %s:
%s]];
L['Shows the applicable atlas or texture file. A value containing a slash is a texture path, anything else is an atlas name.'] = [[Muestra el atlas o archivo de textura correspondiente. Un valor que contiene una barra es una ruta de textura; cualquier otro es un nombre de atlas.]];
L['Swaps the buttons to the applicable page, with the formula:\nslotID = (page - 1) * slots + offset + i'] = [[Cambia los botones a la página correspondiente, con la fórmula:
slotID = (page - 1) * slots + offset + i]];
L['Takes the format of...\n|cFF3FC7EB[condition] Preset Name; nil|r\n\nAuto-saved presets are named "Character (Specialization) Realm", using class instead of specialization on Classic.\n\nThe preset loads outside of combat when the condition applies. Character presets take precedence over device presets.'] = [[Toma el formato de…
|cFF3FC7EB[condición] Nombre del preajuste; nil|r

Los preajustes guardados automáticamente se llaman «Personaje (Especialización) Reino», usando la clase en lugar de la especialización en Classic.

El preajuste se carga fuera de combate cuando la condición se cumple. Los preajustes de personaje tienen prioridad sobre los de dispositivo.]];
L['Takes the format of...\n|cff0070dd[condition] angle; nil|r\n...where each condition/angle is separated by a semicolon, and "nil" clears the override.'] = [[Toma el formato de…
|cff0070dd[condición] ángulo; nil|r
…donde cada condición/ángulo se separa con punto y coma, y «nil» borra la sustitución.]];
L['Takes the format of...\n|cff0070dd[condition] bindingID; nil|r\n...where each condition/binding is separated by a semicolon, and "nil" clears the override.'] = [[Toma el formato de…
|cff0070dd[condición] bindingID; nil|r
…donde cada condición/asignación se separa con punto y coma, y «nil» borra la sustitución.]];
L['Vertex color condition of the texture. Accepts pairs of a macro condition and a hexadecimal color, or a single color.'] = [[Condición de color de vértice de la textura. Acepta pares de una condición de macro y un color hexadecimal, o un único color.]];
L['Visibility condition of the element. Accepts pairs of a macro condition and a visibility state, or a single visibility state.'] = [[Condición de visibilidad del elemento. Acepta pares de una condición de macro y un estado de visibilidad, o un único estado de visibilidad.]];
L['|cff0070ddL[Aim With Reticle]|r targets the unit under the reticle on release, unless a hotkey was pressed.'] = '|cff0070ddL[Aim With Reticle]|r selecciona la unidad bajo la retícula al soltar, salvo que se haya pulsado una tecla rápida.';
L['|cff0070ddnode|r is the current frame under scrutinization.\n|cff0070ddunit|r is the current unit ID for the frame.'] = [[|cff0070ddnode|r es el marco que se está examinando.
|cff0070ddunit|r es el ID de unidad actual del marco.]];
---------------------------------------------------------------
-- Option values
---------------------------------------------------------------
L['ADD'] = 'Aditivo';
L['BACKGROUND'] = 'Fondo';
L['BLEND'] = 'Mezcla';
L['BOTTOM'] = 'Abajo';
L['BOTTOMLEFT'] = 'Abajo a la izquierda';
L['BOTTOMRIGHT'] = 'Abajo a la derecha';
L['CENTER'] = 'Centro';
L['DIALOG'] = 'Diálogo';
L['DOWN'] = 'Abajo';
L['FULLSCREEN'] = 'Pantalla completa';
L['FULLSCREEN_DIALOG'] = 'Diálogo a pantalla completa';
L['HIGH'] = 'Alto';
L['HORIZONTAL'] = 'Horizontal';
L['KBM'] = 'Teclado y ratón';
L['LEFT'] = 'Izquierda';
L['LOW'] = 'Bajo';
L['MEDIUM'] = 'Medio';
L['MONOCHROME'] = 'Monocromo';
L['OUTLINE'] = 'Contorno';
L['RIGHT'] = 'Derecha';
L['THICKOUTLINE'] = 'Contorno grueso';
L['TOOLTIP'] = 'Descripción emergente';
L['TOP'] = 'Arriba';
L['TOPLEFT'] = 'Arriba a la izquierda';
L['TOPRIGHT'] = 'Arriba a la derecha';
L['UP'] = 'Arriba';
L['VERTICAL'] = 'Vertical';
L['ALT'] = 'Alt';
L['CTRL'] = 'Ctrl';
L['SHIFT'] = 'Mayús';
L['ALT-CTRL'] = 'Alt-Ctrl';
L['ALT-SHIFT'] = 'Alt-Mayús';
L['CTRL-SHIFT'] = 'Ctrl-Mayús';
---------------------------------------------------------------
-- Cluster designs
---------------------------------------------------------------
L['Beveled Silver'] = 'Plata biselada';
L['Round Silver'] = 'Plata redonda';
L['Round Gold'] = 'Oro redondo';
L['Hex Gold'] = 'Oro hexagonal';
L['Squared Gold'] = 'Oro cuadrado';
L['Cluster - %s'] = 'Clúster - %s';
L['Cluster - Orthodox'] = 'Clúster - Ortodoxo';
L['Cluster Design'] = 'Diseño del clúster';
L['Choose the shape and finish of the cluster buttons. Gold designs also style the pet ring.'] = 'Elige la forma y el acabado de los botones del clúster. Los diseños dorados también se aplican al menú radial de mascota.';
L['Cooldown Swipe Color'] = 'Color de barrido de reutilización';
L['Color and opacity of regular cooldown and swing timer shading.'] = 'Color y opacidad del sombreado de los tiempos de reutilización normales y del temporizador de golpe.';
L['Global Cooldown Swipe Color'] = 'Color de barrido de reutilización global';
L['Color and opacity of the global cooldown shading on cluster buttons.'] = 'Color y opacidad del sombreado del tiempo de reutilización global en los botones del clúster.';

---------------------------------------------------------------
-- Setup guide, shortcuts and paging
---------------------------------------------------------------
L['%d buttons'] = '%d botones';
L['%d degrees'] = '%d grados';
L['%s held'] = '%s pulsado';
L['%s in that order'] = '%s en ese orden';
L['A button is one line: its name, x and y, then optional anchors and settings.'] = 'Un botón es una línea: su nombre, x e y, y después anclajes y ajustes opcionales.';
L['A button prompt appears on each unit frame.'] = 'Aparece un aviso de botón en cada marco de unidad.';
L['A classic keyboard. The d-pad moves between keys.'] = 'Un teclado clásico. La cruceta se mueve entre las teclas.';
L['A cursor appears on your unit frames.'] = 'Aparece un cursor en tus marcos de unidad.';
L['A good second targeting button, or the main one in relaxed play.'] = 'Un buen segundo botón de selección de objetivo, o el principal para jugar relajado.';
L['A loot window you step through with the d-pad.'] = 'Una ventana de botín que recorres con la cruceta.';
L['A position is written as anchor, x and y. A second anchor before x is the anchor on the parent.'] = 'Una posición se escribe como anclaje, x e y. Un segundo anclaje antes de x es el anclaje en el elemento principal.';
L['A short briefing when you learn an ability.'] = 'Una breve explicación cuando aprendes una habilidad.';
L['A short press of Target Friendly (Hold) or Target Hostile (Hold) selects the nearest friend or enemy. A longer hold only aims.'] = [[Una pulsación corta de Objetivo amistoso u Objetivo hostil fija como objetivo al amigo o enemigo más cercano. Si mantienes más tiempo, solo apuntas.]];
L['A short press targets the nearest enemy.'] = 'Una pulsación corta selecciona al enemigo más cercano.';
L['A short press targets the nearest friend.'] = 'Una pulsación corta selecciona al amigo más cercano.';
L['Action Bar Paging Ranges'] = 'Rangos de paginación de barras de acción';
L['Action Bar Paging Sets'] = 'Conjuntos de paginación de barras de acción';
L['Action Page %d'] = 'Página de acción %d';
L['Add this modifier to the ones held, or take it away.'] = 'Añade este modificador a los que mantienes, o quítalo.';
L['After %s is pressed, the bright buttons do something else until it is pressed again. The rest keep their binding.'] = 'Al pulsar %s, los botones iluminados hacen otra cosa hasta que vuelvas a pulsarlo. El resto conserva su asignación.';
L['Aim'] = 'Apuntar';
L['Aim at enemies with the reticle. Release to target the one it picked.'] = 'Apunta a los enemigos con la retícula. Suelta para fijar como objetivo el que haya elegido.';
L['Aim at friends with the reticle. Release to target the one it picked.'] = 'Apunta a los amigos con la retícula. Suelta para fijar como objetivo el que haya elegido.';
L['An element starts with its type and name. Settings follow as name = value, and only those that differ from the default are listed.'] = [[Un elemento empieza con su tipo y nombre. Los ajustes siguen como nombre = valor, y solo se muestran los que difieren del valor predeterminado.]];
L['and %d more'] = 'y %d más';
L['Apply all'] = 'Aplicar todo';
L['Backpedal Threshold'] = 'Umbral de retroceso';
L['Bar page'] = 'Página de barra';
L['Below this value, your character walks backwards and keeps facing ahead.\nWhen set to zero, always turn around.'] = [[Por debajo de este valor, tu personaje camina hacia atrás y sigue mirando al frente.
Si es cero, siempre se da la vuelta.]];
L['Binding this button carries while the shortcuts binding is held.'] = 'Asignación que lleva este botón mientras se mantiene pulsada la asignación de atajos.';
L['Bindings the buttons carry while the shortcuts binding is held.'] = 'Asignaciones que llevan los botones mientras se mantiene pulsada la asignación de atajos.';
L['Blank'] = 'En blanco';
L['Both hold buttons are on the left side. Your left hand swaps sets and your right hand presses.'] = 'Los dos botones de mantener están en el lado izquierdo. La mano izquierda cambia de conjunto y la derecha pulsa.';
L['Both Target Holds Open Shortcuts'] = 'Ambos objetivos abren atajos';
L['Bound to'] = 'Asignado a';
L['Choose Binding'] = 'Elegir asignación';
L['Choose your features'] = 'Elige tus funciones';
L['Clears all gamepad bindings, including the game defaults. The menu button and your mouse clicks stay, and keyboard bindings are left as they are.'] = [[Borra todas las asignaciones del mando, incluidas las predeterminadas del juego. El botón de menú y los clics del ratón se conservan, y las asignaciones del teclado no se tocan.]];
L['Click'] = 'Clic';
L['Click buttons'] = 'Botones de clic';
L['Closes the menu or window.'] = 'Cierra el menú o la ventana.';
L['ConsolePort has %d settings. Only these differ from the defaults on your gamepad.'] = 'ConsolePort tiene %d ajustes. Solo estos difieren de los valores predeterminados en tu mando.';
L['ConsolePort has %d settings. Your gamepad uses the default for every one of them, so there is nothing to apply here.'] = 'ConsolePort tiene %d ajustes. Tu mando usa el valor predeterminado en todos, así que aquí no hay nada que aplicar.';
L['Context'] = 'Contexto';
L['Controls when pulling the movement stick back turns your character around. Expressed as a fraction of your total movement stick radius.'] = [[Controla cuándo tirar hacia atrás del stick de movimiento hace que tu personaje se dé la vuelta. Expresado como fracción del radio total de tu stick de movimiento.]];
L['Custom slot ranges used as paging targets.'] = 'Rangos de ranuras personalizados que se usan como destinos de paginación.';
L['Customizable bindings for your gamepad. Every bar pages as a set.'] = 'Asignaciones personalizables para tu mando. Todas las barras cambian de página como un conjunto.';
L['Customizable bindings for your gamepad. Only the main bar pages.'] = 'Asignaciones personalizables para tu mando. Solo la barra principal cambia de página.';
L['Detected'] = 'Detectado';
L['Doubled bar of %s'] = 'Barra doble de %s';
L['Enemies'] = 'Enemigos';
L['Every cable can be moved later in Settings, under Action Bar Paging.'] = 'Puedes mover cualquier cable más tarde en Ajustes, en Paginación de barras de acción.';
L['Every element of the layout as text. Edit it, then save to rebuild the action bars from it.'] = 'Todos los elementos del diseño como texto. Edítalo y guarda para reconstruir las barras de acción a partir de él.';
L['Face the enemy you want. The one nearest the middle of the cone is picked.'] = 'Mira hacia el enemigo que quieras. Se elige el más cercano al centro del cono.';
L['Fade out the action bars while the legend is shown.'] = 'Atenúa las barras de acción mientras se muestra la leyenda.';
L['First hold button'] = 'Primer botón de mantener';
L['For your %s'] = 'Para tu %s';
L['Gamepad Backend'] = 'Backend del mando';
L['Give every button the binding it carries by default.'] = 'Da a cada botón la asignación que lleva por defecto.';
L['Held together with Target Friendly, it opens the shortcuts.'] = 'Mantenido junto con Objetivo amistoso, abre los atajos.';
L['Held together with Target Hostile, it opens the shortcuts.'] = 'Mantenido junto con Objetivo hostil, abre los atajos.';
L['Hide Action Bars Behind Legend'] = 'Ocultar barras tras la leyenda';
L['Highlights the pick. Release to change your target.'] = 'Resalta la elección. Suelta para cambiar de objetivo.';
L['Hold'] = 'Mantener';
L['Hold %s and press %s or %s to change the bar page.'] = 'Mantén %s y pulsa %s o %s para cambiar la página de barra.';
L['Hold %s and press up or down to scroll a list.'] = 'Mantén %s y pulsa arriba o abajo para desplazarte por una lista.';
L['Hold %s and use the d-pad to shift the pointer slightly.'] = 'Mantén %s y usa la cruceta para mover ligeramente el puntero.';
L['Hold and click'] = 'Mantén y haz clic';
L['Hold buttons'] = 'Botones de mantener';
L['Hold buttons are your modifiers: hold one and every button swaps to another set. Click buttons are your mouse clicks. Pick a preset, or set each button yourself on the right.'] = [[Los botones de mantener son tus modificadores: mantén uno y todos los botones cambian a otro conjunto. Los botones de clic son los clics del ratón. Elige un preajuste o configura cada botón a la derecha.]];
L['Hold one and the bar shows the spells of that set.'] = 'Mantén uno y la barra muestra los hechizos de ese conjunto.';
L['Hold the button of a ring to show it.'] = 'Mantén pulsado el botón de un menú radial para mostrarlo.';
L['Hold to continue'] = 'Mantén para continuar';
L['Hold to go back'] = 'Mantén para volver';
L['Holding %s'] = 'Manteniendo %s';
L['Holding Target Friendly and Target Hostile at the same time counts as holding the shortcuts binding.'] = 'Mantener Objetivo amistoso y Objetivo hostil a la vez cuenta como mantener la asignación de atajos.';
L['How fast the stick zooms the camera, in yards per second at full tilt.'] = 'Velocidad a la que el stick acerca o aleja la cámara, en yardas por segundo con el stick al máximo.';
L['How it works'] = 'Cómo funciona';
L['How you target'] = 'Cómo seleccionas objetivos';
L['How your bars change'] = 'Cómo cambian tus barras';
L['If a line cannot be read, nothing is applied and the line is selected.'] = 'Si no se puede leer una línea, no se aplica nada y se selecciona esa línea.';
L['In combat you always strafe and walk backwards, so you keep facing ahead. Out of combat you run where the stick points.'] = [[En combate siempre te mueves de lado y hacia atrás, así que sigues mirando al frente. Fuera de combate corres hacia donde apunta el stick.]];
L['Keep the binding this button carries now.'] = 'Conservar la asignación que tiene ahora este botón.';
L['Keyboard keys'] = 'Teclas de teclado';
L['Keys sent by paddles or remapping software show up here.'] = 'Aquí aparecen las teclas que envían las paletas o el software de reasignación.';
L['Layout Text'] = 'Texto del diseño';
L['Left click'] = 'Clic izquierdo';
L['Left stick'] = 'Stick izquierdo';
L['Left stick click is your left click. Right stick click is your right click.'] = 'El clic del stick izquierdo es tu clic izquierdo. El clic del stick derecho es tu clic derecho.';
L['Legend Delay'] = 'Retardo de la leyenda';
L['Line %d: %s'] = 'Línea %d: %s';
L['LT, RT and both together each hold a bar of eight buttons. The d-pad alone is a quick bar. LB and RB target friends and enemies, and held together they open the shortcuts.'] = [[LT, RT y ambos a la vez mantienen cada uno una barra de ocho botones. La cruceta sola es una barra rápida. LB y RB seleccionan amigos y enemigos, y juntos abren los atajos.]];
L['Most gamepads play well on the default settings. Some work better with a few of them changed. Continue without applying to keep your own.'] = [[La mayoría de los mandos funcionan bien con los ajustes predeterminados. Algunos van mejor con unos pocos cambiados. Continúa sin aplicar para conservar los tuyos.]];
L['Move both sticks and press each button. Everything the game receives lights up here.'] = 'Mueve ambos sticks y pulsa cada botón. Todo lo que recibe el juego se ilumina aquí.';
L['Native'] = 'Nativo';
L['Never strafes or walks backwards. You always run where the stick points.'] = 'Nunca se mueve de lado ni hacia atrás. Siempre corres hacia donde apunta el stick.';
L['New abilities'] = 'Habilidades nuevas';
L['No button changes the bar page yet. Bind %s to change it.'] = 'Ningún botón cambia todavía la página de barra. Asigna %s para cambiarla.';
L['No buttons bound. Build your own from scratch.'] = 'Sin botones asignados. Crea el tuyo desde cero.';
L['No free macro slot for %s.'] = 'No hay ninguna ranura de macro libre para %s.';
L['none'] = 'ninguno';
L['None of these has a button yet. Pick one to see how it works and to give it a button.'] = 'Ninguna de estas tiene botón todavía. Elige una para ver cómo funciona y asignarle un botón.';
L['Not bound'] = 'Sin asignar';
L['Not installed'] = 'No instalado';
L['Not moved yet'] = 'Aún sin mover';
L['Nothing held'] = 'Nada pulsado';
L['Now'] = 'Ahora';
L['Nudge'] = 'Empuje';
L['Number of action bar pages the previous and next page bindings step through, starting from the first.'] = [[Número de páginas de barra de acción por las que pasan las asignaciones de página anterior y siguiente, empezando por la primera.]];
L['Off after reload'] = 'Desactivado tras recargar';
L['On'] = 'Activado';
L['One bar for each stance or form'] = 'Una barra por cada actitud o forma';
L['One hold button under each index finger. Your bumpers stay free for other bindings.'] = 'Un botón de mantener bajo cada dedo índice. Los botones superiores quedan libres para otras asignaciones.';
L['One set of bars. Only the main bar changes, for stances, vehicles and possession.'] = 'Un solo conjunto de barras. Solo cambia la barra principal, con actitudes, vehículos y posesión.';
L['Open a menu'] = 'Abrir un menú';
L['Opens the menu of an item or spell.'] = 'Abre el menú de un objeto o hechizo.';
L['Paddles %d to %d as keys'] = 'Paletas %d a %d como teclas';
L['Pages'] = 'Páginas';
L['Paging rules of action bars.'] = 'Reglas de paginación de las barras de acción.';
L['Pick a starting layout'] = 'Elige un diseño inicial';
L['Pick a style or set the two angles yourself. Highlight a style and move the left stick to try it.'] = 'Elige un estilo o define tú los dos ángulos. Resalta un estilo y mueve el stick izquierdo para probarlo.';
L['Pick your gamepad'] = 'Elige tu mando';
L['Picks a friend near you, then the next one along.'] = 'Elige un amigo cercano y luego el siguiente.';
L['Picks the enemy nearest the middle of your view, then the next one along.'] = 'Elige al enemigo más cercano al centro de tu vista y luego el siguiente.';
L['Pings, your buffs, loot rolls and items, on one button.'] = 'Señales, tus mejoras, tiradas de botín y objetos, en un solo botón.';
L['Place a spell'] = 'Colocar un hechizo';
L['Press'] = 'Pulsar';
L['Press %s or %s to change the bar page.'] = 'Pulsa %s o %s para cambiar la página de barra.';
L['Press it with the cursor on a spell or item, then choose Place on action bar.'] = 'Púlsalo con el cursor sobre un hechizo u objeto y elige Colocar en la barra de acción.';
L['Press it with the cursor on an item or spell to put it on a ring.'] = 'Púlsalo con el cursor sobre un objeto o hechizo para ponerlo en un menú radial.';
L['Press it with the cursor on an item or spell to see what you can do with it.'] = 'Púlsalo con el cursor sobre un objeto o hechizo para ver qué puedes hacer con él.';
L['Press the buttons shown on your target.'] = 'Pulsa los botones que se muestran en tu objetivo.';
L['Press the shortcuts binding once to turn shortcuts on and again to turn them off, in place of holding it.'] = 'Pulsa la asignación de atajos una vez para activarlos y otra para desactivarlos, en lugar de mantenerla.';
L['Quick menu'] = 'Menú rápido';
L['Range'] = 'Alcance';
L['Recommended as the main targeting button for most players.'] = 'Recomendado como botón principal de selección de objetivo para la mayoría de los jugadores.';
L['Recommended settings'] = 'Ajustes recomendados';
L['Replace your gamepad bindings and action bar paging with %s?'] = '¿Reemplazar las asignaciones del mando y la paginación de barras de acción por %s?';
L['Right click'] = 'Clic derecho';
L['Right stick'] = 'Stick derecho';
L['Right stick click is your left click. Left stick click is your right click.'] = 'El clic del stick derecho es tu clic izquierdo. El clic del stick izquierdo es tu clic derecho.';
L["Same buttons as the game's own gamepad mode. LT and RT hold your spell bars."] = 'Los mismos botones que el modo de mando propio del juego. LT y RT mantienen tus barras de hechizos.';
L['Scroll'] = 'Desplazar';
L['Second hold button'] = 'Segundo botón de mantener';
L['Seconds the shortcuts are held before the legend appears. A quick press shows nothing.'] = 'Segundos que se mantienen los atajos antes de que aparezca la leyenda. Una pulsación rápida no muestra nada.';
L['Set button'] = 'Asignar botón';
L['Sets every line on the right at once.'] = 'Cambia todas las líneas de la derecha a la vez.';
L['Settings of features that are off are set as well.'] = 'También se configuran los ajustes de las funciones desactivadas.';
L['Shortcut on %s'] = 'Atajo en %s';
L['Shortcuts'] = 'Atajos';
L['Show Legend'] = 'Mostrar leyenda';
L['Show what each button does while shortcuts are held.'] = 'Muestra lo que hace cada botón mientras se mantienen los atajos.';
L['Show what the action buttons hold on this bar page. The bars stay on the page they are on.'] = [[Muestra lo que contienen los botones de acción en esta página de barra. Las barras se quedan en la página en la que están.]];
L['Shows the units of your group in a ring.'] = 'Muestra las unidades de tu grupo en un menú radial.';
L['Spells and items go on the other buttons. Each hold button gives you another set.'] = 'Los hechizos y objetos van en los demás botones. Cada botón de mantener te da otro conjunto.';
L['Spells go to the unit under the cursor while your target stays.'] = 'Los hechizos van a la unidad bajo el cursor mientras conservas tu objetivo.';
L['Squared'] = 'Cuadrado';
L['Stance bars'] = 'Barras de actitud';
L['Stance or form'] = 'Actitud o forma';
L['Stays as it is'] = 'Se queda como está';
L['Step from the last page to the first, and from the first page to the last.'] = 'Pasa de la última página a la primera, y de la primera a la última.';
L['Steps between the buttons of every open window. The cursor appears when a window opens.'] = 'Recorre los botones de todas las ventanas abiertas. El cursor aparece cuando se abre una ventana.';
L['Stick in green: you keep facing ahead and strafe.'] = 'Stick en verde: sigues mirando al frente y te mueves de lado.';
L['Stick in red: you turn and run that way.'] = 'Stick en rojo: te giras y corres en esa dirección.';
L['Stick pulled back a little, in blue: you back up.'] = 'Stick un poco hacia atrás, en azul: retrocedes.';
L['Stick that zooms the camera in and out while shortcuts are held.'] = 'Stick que acerca y aleja la cámara mientras se mantienen los atajos.';
L['Strafes up to 115 degrees to each side, then turns to run where the stick points.'] = 'Se mueve de lado hasta 115 grados a cada lado y luego gira para correr hacia donde apunta el stick.';
L['Suggestions'] = 'Sugerencias';
L['Suited to healing in a party of five.'] = 'Adecuado para sanar en un grupo de cinco.';
L['Suited to healing in a raid.'] = 'Adecuado para sanar en una banda.';
L['Talks to, loots or uses what you are facing, without aiming at it.'] = 'Habla, saquea o usa aquello hacia lo que miras, sin apuntar.';
L['Tap'] = 'Tocar';
L['Tap Target Hold to Cycle'] = 'Tocar objetivo para alternar';
L['Test your gamepad'] = 'Prueba tu mando';
L['The %s stick zooms.'] = 'El stick %s controla el zoom.';
L['The bar shows other buttons while this holds.'] = 'La barra muestra otros botones mientras esto se cumpla.';
L['The bar shows the buttons of the vehicle.'] = 'La barra muestra los botones del vehículo.';
L['The bar shows the spells of that stance or form.'] = 'La barra muestra los hechizos de esa actitud o forma.';
L['The bar swaps to its buttons on that page.'] = 'La barra cambia a sus botones de esa página.';
L['The bar this modifier has to itself. It combines with nothing else.'] = 'La barra que este modificador tiene para sí solo. No se combina con nada.';
L['The d-pad moves it from frame to frame.'] = 'La cruceta lo mueve de marco en marco.';
L["The game's own gamepad targeting: a reticle for enemies on one button."] = 'La selección de objetivo propia del juego para mando: una retícula para enemigos en un botón.';
L["The game's own gamepad targeting: a reticle for friends on one button."] = 'La selección de objetivo propia del juego para mando: una retícula para amigos en un botón.';
L['The layout cannot be rebuilt in combat.'] = 'El diseño no se puede reconstruir en combate.';
L['The main action of what the cursor is on.'] = 'La acción principal de aquello sobre lo que está el cursor.';
L['The paging rules of the starting layout page every gamepad bar with the set.'] = 'Las reglas de paginación del diseño inicial cambian de página todas las barras del mando junto con el conjunto.';
L['The rest stay on their defaults. Every setting is in the Settings tab, where it can be changed at any time.'] = [[El resto conserva los valores predeterminados. Todos los ajustes están en la pestaña Ajustes, donde puedes cambiarlos en cualquier momento.]];
L['The second action, such as using an item.'] = 'La segunda acción, como usar un objeto.';
L['These arrive as keyboard keys. Bind them as keys, or map them to gamepad buttons outside the game.'] = 'Estas llegan como teclas de teclado. Asígnalas como teclas o conviértelas en botones del mando fuera del juego.';
L['This binds your buttons. Every button can be changed later.'] = 'Esto asigna tus botones. Puedes cambiar cualquier botón más tarde.';
L['This button keeps its own binding while shortcuts are held.'] = 'Este botón conserva su propia asignación mientras se mantienen los atajos.';
L['This sets the button icons on screen. It does not change how your gamepad works.'] = 'Esto define los iconos de botón en pantalla. No cambia cómo funciona tu mando.';
L['Tilt the stick toward a slot, then release the button to use it.'] = 'Inclina el stick hacia una ranura y suelta el botón para usarla.';
L['Tilt the stick toward a unit, then release to target it.'] = 'Inclina el stick hacia una unidad y suelta para fijarla como objetivo.';
L['Toggle'] = 'Alternar';
L['Toggle Shortcuts'] = 'Alternar atajos';
L['Try another backend if buttons on your device are missing or merged, such as the halves of a touchpad. Reconnect the device or restart the game if the change does not take effect.'] = [[Prueba otro backend si faltan botones de tu dispositivo o aparecen fusionados, como las mitades de un panel táctil. Vuelve a conectar el dispositivo o reinicia el juego si el cambio no surte efecto.]];
L['Turn off the features you do not want. Each one can be changed later in Settings.'] = 'Desactiva las funciones que no quieras. Puedes cambiar cada una más tarde en Ajustes.';
L['Turn on or off'] = 'Activar o desactivar';
L['Type with the sticks and the face buttons.'] = 'Escribe con los sticks y los botones frontales.';
L['Unit frames'] = 'Marcos de unidad';
L['Use this gamepad'] = 'Usar este mando';
L['Use this layout'] = 'Usar este diseño';
L['Use this look'] = 'Usar este aspecto';
L['Use this preset'] = 'Usar este preajuste';
L['Use this style'] = 'Usar este estilo';
L['Vehicle bar'] = 'Barra de vehículo';
L['What each button does on its own.'] = 'Lo que hace cada botón por sí solo.';
L['What each button does when the modifiers are pressed in this order.'] = 'Lo que hace cada botón cuando los modificadores se pulsan en este orden.';
L['What each button does while this is held.'] = 'Lo que hace cada botón mientras esto está pulsado.';
L['What you can interact with is highlighted when in range.'] = 'Aquello con lo que puedes interactuar se resalta cuando está al alcance.';
L['Which input backend the game reads your gamepad through.'] = 'Qué backend de entrada usa el juego para leer tu mando.';
L['While %s is held, the bright buttons do something else. The rest keep their binding.'] = 'Mientras %s está pulsado, los botones iluminados hacen otra cosa. El resto conserva su asignación.';
L['With %s'] = 'Con %s';
L['Words appear as you type. Pick one to finish the word.'] = 'Las palabras aparecen mientras escribes. Elige una para completar la palabra.';
L['Wrap Around Pages'] = 'Paginación circular';
L['Your bars come in three sets. Changing the bar page swaps every button to the next set.'] = 'Tus barras vienen en tres conjuntos. Al cambiar la página de barra, todos los botones pasan al siguiente conjunto.';
L['Your bars on the left, what they change to on the right.'] = 'Tus barras a la izquierda, y aquello a lo que cambian a la derecha.';
L['Your buttons can show other spells without any rebinding. A cable runs from a bar to what it shows instead, and its label says when.'] = [[Tus botones pueden mostrar otros hechizos sin reasignar nada. Un cable va de una barra a lo que se muestra en su lugar, y su etiqueta indica cuándo.]];
L['Your buttons will look like this'] = 'Tus botones se verán así';
L['Your layout put %d of these on a button. Pick one to see how it works and to give it a button.'] = 'Tu diseño puso %d de estas en un botón. Elige una para ver cómo funciona y asignarle un botón.';
L['Your own angles. They match none of the three styles.'] = 'Tus propios ángulos. No coinciden con ninguno de los tres estilos.';
L['Your own click buttons. They match neither preset.'] = 'Tus propios botones de clic. No coinciden con ningún preajuste.';
L['Your own hold buttons. They match neither preset.'] = 'Tus propios botones de mantener. No coinciden con ningún preajuste.';
L['Your target changes.'] = 'Tu objetivo cambia.';
L['Zoom Speed'] = 'Velocidad de zoom';
L['Zoom Stick'] = 'Stick de zoom';
L['%s to %s'] = '%s a %s';
L['Add'] = 'Añadir';
L['Apply'] = 'Aplicar';
L['Back'] = 'Atrás';
L['Both'] = 'Ambos';
L['Cast'] = 'Lanzar';
L['Combat'] = 'Combate';
L['Friends'] = 'Amigos';
L['Look'] = 'Aspecto';
L['Loot'] = 'Botín';
L['Overview'] = 'Resumen';
L['Page %d'] = 'Página %d';
L['Release'] = 'Soltar';
L['Select'] = 'Seleccionar';
L['Settings'] = 'Ajustes';
L['Test'] = 'Prueba';
L['Travel'] = 'Viaje';

local L = select(2, ...).Locale;
---------------------------------------------------------------
-- ptBR Português Brazilian Portuguese
---------------------------------------------------------------
---------------------------------------------------------------
-- Short / curated keys
---------------------------------------------------------------
L.ACTIONBAR_FORM_ACTIVE_DESC  = 'Esta forma está atualmente ativa, e sua barra de ação principal está exibindo as habilidades associadas a ela.'; -- en:b400a632
L.DESC_CAMERAZOOMIN           = 'Aproxima a câmera. Segure para zoom contínuo.'; -- en:55f9b91f
L.DESC_CAMERAZOOMOUT          = 'Afasta a câmera. Segure para zoom contínuo.'; -- en:a6b9d796
L.DESC_OPENALLBAGS            = 'Abre e fecha todas as mochilas.'; -- en:4a74797f
L.DESC_RING_TARGET            = 'Exibe seu pool de unidades em um menu radial, permitindo mirar uma unidade com o stick radial.'; -- en:294b636e
L.DESC_TOGGLEWORLDMAP_CLASSIC = 'Alterna o mapa do mundo.'; -- en:00548e70
L.DESC_TOGGLEWORLDMAP_RETAIL  = 'Alterna o mapa do mundo e diário de missões combinados.'; -- en:621a94e8
L.FORMAT_HOLD_BINDING         = '%s (segurar)'; -- en:c3ecd1b3
L.FORMAT_RING_NUMERICAL       = 'Menu radial |cFF00FFFF%s|r'; -- en:68d18518
L.NAME_EASY_MOTION            = 'Mirar quadros de unidade (segurar)'; -- en:e6f0c131
L.NAME_INSPECT                = 'Inspecionar'; -- en:18ca87af
L.NAME_INTERACT               = 'Interação inteligente'; -- en:482c925f
L.NAME_PAGE_NEXT              = 'Próxima página'; -- en:5e92f5f1
L.NAME_PAGE_PREVIOUS          = 'Página anterior'; -- en:27e16676
L.NAME_QUICK_MENU             = 'Menu rápido'; -- en:ed9a0668
L.NAME_RAID_CURSOR_FOCUS      = 'Cursor de raide (Foco)'; -- en:d350d370
L.NAME_RAID_CURSOR_TARGET     = 'Cursor de raide (Alvo)'; -- en:8182d5d5
L.NAME_RAID_CURSOR_TOGGLE     = 'Alternar cursor de raide'; -- en:79fb9d46
L.NAME_RING_MENU              = 'Menu radial'; -- en:8d7e5939
L.NAME_RING_PET               = 'Menu radial de mascote'; -- en:8dab5a0e
L.NAME_RING_TARGET            = 'Menu radial de alvo (segurar)'; -- en:59e8a9cb
L.NAME_RING_UTILITY           = 'Menu radial utilitário'; -- en:96bc880d
L.NAME_SHORTCUTS              = 'Atalhos (segurar)'; -- en:6a063f5e
L.NAME_TARGET_ANY             = 'Qualquer alvo (segurar)'; -- en:a8e90f6e
L.NAME_TARGET_FRIENDLY        = 'Alvo amistoso (segurar)'; -- en:02e85141
L.NAME_TARGET_HOSTILE         = 'Alvo hostil (segurar)'; -- en:bc8d3927
L.NAME_TOOLBAR                = 'Alternar barra de ferramentas'; -- en:06f55dd8
L.NAME_UI_CURSOR_TOGGLE       = 'Alternar cursor de interface'; -- en:2d6091b5
L.PROMPT_MOUSE_BINDING_PLAIN  = '%s está vinculado a %s: clica no mundo e age como %s na interface enquanto o cursor está ativo.'; -- en:fd73841a
L.PROMPT_MOUSE_EMULATION      = '%s age como %s na interface enquanto o cursor está ativo, e agora também está vinculado a %s para clicar no mundo.'; -- en:24ae4e58
L.RING_EMPTY_DESC             = 'Você ainda não tem nenhuma habilidade neste menu radial.'; -- en:044cf09a
---------------------------------------------------------------
-- Long / curated block entries
---------------------------------------------------------------
L.ACTIONBAR_FORM_DESC = [[Ativar esta forma mudará automaticamente sua barra de ação principal para exibir as habilidades associadas a esta forma.

A forma compartilha ligações com sua barra de ação principal, permitindo usar seus combos habituais para acessar as habilidades nesta forma.

Quando sair desta forma, sua barra de ação principal voltará ao estado anterior, exibindo suas habilidades habituais.]]; -- en:a751197a
L.ACTIONBAR_MAIN_DESC = [[A barra de ação principal é seu local principal para habilidades de rotação e outras ações usadas com frequência.

Esta barra é dinâmica e pode mudar automaticamente para diferentes páginas dependendo da sua situação atual.

Por exemplo, a barra de ação principal mudará para um conjunto especial de habilidades quando você entrar em um veículo, participar de uma batalha de mascotes, se transformar em uma forma diferente, entrar em uma postura de combate ou assumir o controle de outra unidade.

Isso permite acessar habilidades específicas do contexto sem precisar mudar manualmente a configuração da sua barra de ação.

Quando voltar ao seu estado normal, suas habilidades regulares reaparecerão na barra.]]; -- en:8e47cecd
L.ACTIONBAR_PAGE_MISMATCH_DESC = [[O número de página real de uma barra de ação nem sempre corresponde ao nome exibido, devido a como o sistema de barra de ação foi originalmente projetado.

Esta discrepância pode ser ignorada se você não está usando uma solução personalizada de página de ação. Ambos são mostrados como referência.]]; -- en:9fd917fd
L.CLEAR_RING_TEXT = [[|cFFFFFF00Limpar %s|r
Tem certeza que quer limpar o menu radial?]]; -- en:ebc807d8
L.DEFAULTS_SETTINGS_APPLIED = [[
	As configurações recomendadas para seu tipo de controle (%s) foram aplicadas.
]]; -- en:16be45b5
L.DEFAULTS_SETTINGS_NOTWEAK = [[
	Seu tipo de controle (%s) não tem nenhuma configuração recomendada para aplicar.
]]; -- en:067a8a20
L.DESC_EASY_MOTION = [[
	Gera teclas rápidas de unidade para os quadros de unidade na tela,
	permitindo alternar rapidamente entre alvos amigáveis.

	Para usar, segure a ligação, depois toque nas
	teclas indicadas no seu alvo escolhido, então solte
	a ligação para mudar de alvo.

	Esta ligação é altamente recomendada para curadores em conteúdo
	de 5 jogadores, pois fornece um método extremamente rápido de
	mirar em grupos menores.

	Em raides, a complexidade da entrada necessária
	para isolar seu alvo preferido pode ser intimidante.
	Ver «Alternar cursor de raide» para uma alternativa.
]]; -- en:0f9384b6
L.DESC_EXTRAACTIONBUTTON1 = [[
	O botão de ação extra abriga uma habilidade temporária usada em
	diversas missões, cenários e encontros de chefe.

	Quando esta ligação não está definida, o botão de ação extra está sempre
	disponível no menu radial utilitário.

	Este botão aparece na sua barra de ação de controle como um botão de ação normal,
	mas você não pode mudar seu conteúdo.
]]; -- en:6dd42998
L.DESC_INSPECT = [[Abre o menu de unidade do alvo, com marcadores de raide enquanto um botão de mira é segurado. Usa o botão Inspecionar do próprio jogo.]]; -- en:0290b557
L.DESC_INTERACT = [[Interage com o alvo suave, ataca o alvo inimigo ou saqueia. Segure para alternar o saque automático. Usa o botão Interagir do próprio jogo.]]; -- en:3b3e14ba
L.DESC_INTERACTTARGET = [[
	Permite que você interaja com NPCs e objetos no mundo do jogo.

	Tem a mesma capacidade do cursor central, mas não exige que você
	aponte o cursor ou a mira diretamente para o alvo.

	Objetos interativos são destacados quando estão no alcance.
]]; -- en:b1478add
L.DESC_JUMP = [[
	Também pode ser usado para nadar para cima embaixo d'água, subir com
	montarias voadoras e decolar ou bater asas para cima em montaria de dragão.

	Saltar é útil para cobrir lacunas no movimento enquanto faz uma
	ação à mão esquerda que exige seu polegar.

	Em uma configuração normal, o stick esquerdo controla seu movimento.
	Se precisa pressionar uma combinação do direcional em movimento,
	saltar pode servir para manter o impulso para frente, enquanto retira
	brevemente o polegar do stick.
]]; -- en:4c032315
L.DESC_KEY_BUTTON1 = [[
	Usado para alternar o cursor livre, permitindo usar seu stick de câmera como um ponteiro de mouse.
	Um botão simples vinculado aqui também faz clique esquerdo na interface enquanto o cursor está ativo.
]]; -- en:e0d6e796
L.DESC_KEY_BUTTON2 = [[
	Usado para alternar o cursor centralizado, permitindo interagir com objetos e personagens
	no mundo do jogo, em uma posição central fixa do mouse.
	Um botão simples vinculado aqui também faz clique direito na interface enquanto o cursor está ativo.
]]; -- en:2c3e0f5e
L.DESC_QUICK_MENU = [[
	Um menu de acesso rápido que reúne ações comuns realizadas
	durante o jogo, como rolar dados para saque em grupo, cancelar
	buffs ou usar um item das mochilas.
]]; -- en:0365846b
L.DESC_RAID_CURSOR = [[
	Alterna um cursor que se prende aos seus
	quadros de unidade na tela, permitindo curar jogadores amigáveis
	mantendo outro alvo.

	O cursor de raide também pode ser configurado para mirar diretamente,
	onde mover o cursor mudará seu alvo atual.

	Durante o uso, o cursor de raide ocupa um conjunto de
	combinações de direcional para controlar a posição do cursor.

	No modo de redirecionamento, o cursor não redireciona macros ou
	magias ambíguas, como a Penitência de um sacerdote.

	Ver «Mirar em quadros de unidade» para uma alternativa.
]]; -- en:cacdf9c0
L.DESC_RING_CUSTOM = [[
	Um menu radial onde você pode adicionar seus itens, magias, macros e
	montarias para os quais não quer sacrificar espaço da barra de ação.

	Para usar, segure a ligação, incline o stick na direção
	do item que quer selecionar e solte a ligação.

	Para remover itens, siga o aviso da dica de ferramenta quando estiver
	com o item em foco.
]]; -- en:159abd06
L.DESC_RING_MENU = [[
	Um menu radial que reúne painéis comuns e ações frequentes
	em um único lugar para acesso rápido.

	O menu também pode ser acessado pelo menu do jogo sem uma
	ligação separada, trocando de página.
]]; -- en:7ee244a1
L.DESC_RING_PET = [[
	Um menu radial que permite controlar seu mascote atual.
]]; -- en:b1c4b5d3
L.DESC_RING_UTILITY = [[
	Um menu radial onde você pode adicionar seus itens, magias, macros e
	montarias para os quais não quer sacrificar espaço da barra de ação.

	Para usar, segure a ligação, incline o stick na direção
	do item que quer selecionar e solte a ligação.

	Para adicionar itens ao menu, siga o aviso do cursor de interface,
	ou pegue algo com o cursor do mouse e pressione a ligação
	para soltá-lo no menu.

	Para remover itens, siga o aviso da dica de ferramenta quando estiver
	com o item em foco.

	O menu radial utilitário adiciona automaticamente itens de missão e habilidades
	temporárias que você não tenha colocado em sua barra de ação.
]]; -- en:de107e96
L.DESC_TARGETNEARESTENEMY = [[
	Alterna entre os alvos inimigos mais próximos à sua frente.
	Sem um alvo atual, o inimigo mais central será selecionado.
	Caso contrário, percorrerá os alvos mais próximos.

	Segure para destacar alvos antes de decidir
	trocar de alvo.

	Recomendado para uso como ligação secundária de seleção de alvo,
	ou como ligação principal em jogabilidade casual ou se
	o escaneamento de alvos exige precisão demais para ser confortável.

	Não recomendado para masmorras ou outros cenários de alta precisão.
]]; -- en:981bc29c
L.DESC_TARGETSCANENEMY = [[
	Escaneia inimigos em um cone estreito à sua frente.
	Segure para destacar alvos antes de decidir
	trocar de alvo.

	Especialmente útil para trocar rapidamente de alvos
	em combate com alta precisão.

	A prioridade de alvo é enviesada pela mira, ou seja, o
	alvo mais próximo do centro do cone será
	selecionado primeiro. Isso pode priorizar um
	alvo distante sobre um mais próximo, se o alvo distante
	estiver mais próximo do centro do cone.

	Recomendado como ligação principal de seleção de alvo para a maioria dos jogadores.
]]; -- en:2de05bb9
L.DESC_TARGET_ANY = [[Segure para mirar em qualquer unidade com a retícula, amistosa ou hostil. Ao soltar, mira a unidade escolhida pela retícula.]]; -- en:80342d8d
L.DESC_SHORTCUTS = [[Enquanto segurado, um conjunto de botões leva outros atalhos, como página anterior e próxima da barra de ação, e um analógico dá zoom na câmera. O conjunto é escolhido nas configurações.]]; -- en:96e70726
L.DESC_TARGETNEARESTFRIEND = [[Alterna entre os jogadores e personagens amistosos perto de você.]]; -- en:fe545284
L.DESC_TARGET_FRIENDLY = [[Segure para mirar em unidades amistosas com a retícula. Um toque curto mira o aliado mais próximo. Segurado junto com Alvo hostil, abre os atalhos.]]; -- en:2a10707f
L.DESC_TARGET_HOSTILE = [[Segure para mirar em unidades hostis com a retícula. Um toque curto mira o inimigo mais próximo. Segurado junto com Alvo amistoso, abre os atalhos.]]; -- en:a0bc0385
L.DESC_TOGGLEAUTORUN = [[
	A corrida automática fará seu personagem continuar se movendo
	na direção em que está olhando sem nenhuma entrada de sua parte.

	A corrida automática é útil para aliviar a fadiga do polegar durante
	longos períodos de movimento, ou para liberar o polegar para fazer outras coisas enquanto se move.
]]; -- en:9e97af4b
L.DESC_TOGGLEGAMEMENU = [[
	A ligação de menu gerencia todas as funcionalidades que ocorrem ao pressionar
	a tecla Esc em um teclado. Ela trata de diferentes ações com base no
	estado atual do jogo.

	Se houver ações em andamento relacionadas a magias ou seleção de alvos,
	elas serão canceladas. Pressionar a ligação com um alvo ativo
	o limpará. Pressionar a ligação durante a conjuração de uma magia
	interromperá a conjuração.

	A ligação também trata de vários outros casos dependendo do que está
	atualmente exibido na tela. Por exemplo, se um painel
	está aberto, como o grimório, a ligação realizará a
	ação necessária para fechá-lo ou ocultá-lo.

	Se nenhum dos casos acima se aplicar, o menu do jogo abrirá ou
	fechará quando pressionado.
]]; -- en:adfccfe4
L.DESC_TOOLBAR = [[
	Abre a barra de ferramentas da barra de ação, que contém o micromenu,
	os espaços de bolsas e os atalhos.
]]; -- en:6e06df6e
L.DEVICE_DESC_PLAYSTATION4 = [[
	O controle PlayStation 4, também conhecido como DualShock 4, é o controle da geração anterior da Sony.

	É um controle rico em recursos com touchpad, controles de movimento e suporte para todos os seus botões no jogo.

	Para aproveitar todos os recursos, talvez precise instalar o PlayStation Accessories (Windows).
]]; -- en:7bea4ad9
L.DEVICE_DESC_PLAYSTATION5 = [[
	O controle PlayStation 5, também conhecido como DualSense, é atualmente o melhor controle para World of Warcraft.

	É o controle mais completo disponível, com controles de movimento, touchpad e, no caso da variante Edge, paletas traseiras nativas.
	Todos os botões do controle podem ser usados no jogo.

	Para aproveitar todos os recursos, talvez precise instalar o PlayStation Accessories (Windows).
]]; -- en:c5f15091
L.DEVICE_DESC_STEAMDECK = [[
	Os Steam Decks normalmente executam World of Warcraft via Proton através do cliente Steam.

	Ao jogar via Steam, o dispositivo deve usar um perfil de jogo que cubra pelo menos um layout Xbox padrão.

	Controle com trackpad de mouse fornece uma base sólida.

	Os Steam Decks não podem usar suas paletas nativamente em World of Warcraft.
	As paletas podem ser mapeadas via emulação, ou com teclas de teclado nas configurações do Steam Input.

	A predefinição Steam Deck no jogo também pode ser adequada para outros computadores portáteis, devido ao layout de controle semelhante.
]]; -- en:2a5e4173
L.DEVICE_DESC_SWITCHPRO = [[
	O controle Nintendo Switch Pro tem um layout semelhante ao controle Xbox, mas com rótulos de botão invertidos.

	O controle Pro tem quatro botões centrais, dando uma leve vantagem sobre um controle Xbox padrão.

	O controle Nintendo Switch 2 Pro não pode usar suas paletas ou botão C nativamente no jogo.
	Com software externo, como Steam ou reWASD, eles podem ser mapeados para teclas de teclado, permitindo o uso no jogo.
]]; -- en:79260874
L.DEVICE_DESC_XBOX = [[
	As variantes Xbox são os controles mais comuns e são bem suportadas por World of Warcraft.

	O controle Xbox Elite não pode usar suas paletas nativamente no jogo, mas elas podem ser usadas para simular outros botões do controle,
	usando o aplicativo Xbox Accessories (Windows).

	Com software externo, como Steam ou reWASD, as paletas podem ser mapeadas para teclas de teclado, permitindo o uso no jogo.

	O botão central é reservado para o Xbox Guide e não pode ser usado no jogo.

	Também recomendado para Steam Input, consistente com o controle Xbox 360 que ele emula.
]]; -- en:654501d3
L.EXPORT_DATA_TEXT = [[

|cFFFFFF00Exportar|r

Selecione quais dados quer exportar. Uma string será gerada abaixo, que você pode colar em outro cliente, ou compartilhar com outras pessoas.

Use %s para copiar a string.
]]; -- en:1741e6a6
L.IMPORT_DATA_TEXT = [[

|cFFFFFF00Importar|r

Cole uma string exportada abaixo, então carregue e selecione os dados que quer importar. Os dados importados sobrescreverão seus dados atuais quando aplicável.

Use %s para copiar a string da fonte, e %s para colar a string abaixo.
]]; -- en:145f78fb
L.IMPORT_FAILED_TEXT = [[

|cFFFFFF00Importar|r

Falha na importação:
]]; -- en:a7555666
L.LINK_COPY = [[
	Link para %s.

	Ctrl+A para selecionar e Ctrl+C para copiar.

	Cole (Ctrl+V) o link no seu navegador.
]]; -- en:3f396345
L.LINK_DISCORD_TEXT = [[
	A comunidade onde você pode encontrar suporte, discutir jogabilidade, compartilhar ideias e encontrar jogadores afins.

	Clique aqui para entrar no servidor.
]]; -- en:e2f9740c
L.LINK_PATREON_TEXT = [[
	O desenvolvimento e manutenção deste addon exige muito tempo e esforço,
	mas o ConsolePort sempre será totalmente gratuito.

	Torne-se um apoiador no Patreon para desbloquear sua insígnia do Discord e, em troca, apoiar o futuro do projeto.

	Clique aqui para se tornar um patrono.
]]; -- en:3cc9532e
L.LINK_PAYPAL_TEXT = [[
	As doações são reinvestidas diretamente no desenvolvimento e manutenção do addon.

	Qualquer contribuição, grande ou pequena, é muito apreciada.

	Clique aqui para doar via PayPal.
]]; -- en:28c6265a
L.PROMPT_MOUSE_BINDING_CHORD = [[
	%s está vinculado a %s: clica no mundo. Agir como %s na interface exige um botão simples, então isso foi desativado.

	Para escolher um botão para a interface, veja %s > %s > %s.
]]; -- en:6bd55d64
L.REMOVE_RING_TEXT = [[|cFFFFFF00Remover %s|r
Tem certeza que quer remover o menu radial?]]; -- en:1a461a1a
L.RING_MENU_DESC = [[Crie seus próprios menus radiais onde pode adicionar seus itens, magias, macros e montarias para os quais não quer sacrificar espaço da barra de ação.

Para usar, segure a ligação selecionada, incline o stick na direção do item que quer selecionar e solte a ligação.

O menu radial padrão, o |CFF00FF00Menu radial utilitário|r, tem propriedades especiais para facilitar missões e interação com o mundo, e não é estático. Adicionará e removerá itens automaticamente conforme necessário.

Se quer criar um menu radial para usar em sua rotação e não apenas para utilidade, é altamente recomendado usar um menu radial personalizado para este propósito.]]; -- en:39d4577b
L.SLOT_NO_BINDING = [[
|cFFFFFF00Definir ligação|r

%s em %s não tem uma ligação atribuída.

Pressione uma combinação de botões para selecionar uma nova ligação para este slot.

]]; -- en:74326275
L.SLOT_SET_BINDING = [[
|cFFFFFF00Definir ligação|r

Pressione uma combinação de botões para selecionar uma nova ligação para %s.

]]; -- en:d1933130
---------------------------------------------------------------
-- Literals
---------------------------------------------------------------
L['%d%%'] = '%d%%';
L['%s (%s)'] = '%s (%s)';
L['%s (+%d%%)'] = '%s (+%d%%)';
L['%s (account default)'] = '%s (padrão da conta)';
L['%s (chosen for this character)'] = '%s (escolhido para este personagem)';
L['%s / %s'] = '%s / %s';
L['%s / %s (%d%%)'] = '%s / %s (%d%%)';
L['%s Button %d'] = '%s botão %d';
L['%s is off by default and has been switched off. Turn it on under Settings > Modules.'] = '%s fica desligado por padrão e foi desativado. Ative-o em Configurações > Módulos.';
L['%s remaining'] = '%s restante';
L['%s will be disabled the next time the interface is reloaded.'] = '%s será desativado na próxima vez que a interface for recarregada.';
L['%s: %s'] = '%s: %s';
L['2D deadzone for camera that takes into account pitch and yaw movement together.'] = 'Zona morta 2D para câmera que considera o movimento de inclinação e guinada juntos.';
L['2D deadzone for movement that takes into account X and Y movement together.'] = 'Zona morta 2D para movimento que considera o movimento X e Y juntos.';
L['A bar on the left carries your bindings. Each rule on it is a condition with a cable to a bar on the right.'] = 'Uma barra à esquerda carrega suas ligações. Cada regra nela é uma condição com um cabo até uma barra à direita.';
L['A button cluster for all modifiers of a single button.'] = 'Um cluster de botões para todos os modificadores de um único botão.';
L['A cluster bar with a toolbar below it, laid out horizontally.'] = 'Uma barra cluster com uma barra de ferramentas abaixo dela, disposta horizontalmente.';
L['A cluster bar with a toolbar below it.'] = 'Uma barra cluster com uma barra de ferramentas abaixo dela.';
L['A condition is a macro conditional, and a custom condition takes any of them. Scan the code for the full list.'] = 'Uma condição é uma condicional de macro, e uma condição personalizada aceita qualquer uma delas. Escaneie o código para ver a lista completa.';
L['A divider to separate elements.'] = 'Um divisor para separar elementos.';
L['A friendly soft target can be acquired while having an enemy hard target.'] = 'Um alvo flexível amigável pode ser adquirido enquanto se tem um alvo fixo inimigo.';
L['A modifier combination with nothing bound does nothing, instead of falling back to the unmodified button.'] = 'Uma combinação de modificador sem atalho não faz nada, em vez de recorrer ao botão sem modificador.';
L['A regular action bar.'] = 'Uma barra de ação normal.';
L['A ring of buttons for pet commands.'] = 'Um menu radial de botões para comandos de mascote.';
L['A rule applies to the buttons ConsolePort shows on its action bars.'] = 'Uma regra se aplica aos botões que o ConsolePort mostra em suas barras de ação.';
L['A texture or atlas with conditional file, size, color and scale.'] = 'Uma textura ou atlas com arquivo, tamanho, cor e escala condicionais.';
L['About'] = 'Sobre';
L['Acceleration of cursor per second as it continues to move.'] = 'Aceleração do cursor por segundo enquanto continua a se mover.';
L['Accent Color'] = 'Cor de destaque';
L['Accept Button'] = 'Botão Aceitar';
L['Action'] = 'Ação';
L['Action Bar'] = 'Barra de ação';
L['Action Bar Configuration'] = 'Configuração da barra de ação';
L['Action bar is scaled separately.'] = 'A barra de ação é escalonada separadamente.';
L['Action Bar Loadout'] = 'Loadout da barra de ação';
L['Action Bar Loadout (Deprecated)'] = 'Loadout da barra de ação (obsoleto)';
L['Action Bar Paging'] = 'Paginação das barras de ação';
L['Action Bar Presets'] = 'Predefinições da barra de ação';
L['Action Bar Setup'] = 'Configuração da barra de ação';
L['Action Button'] = 'Botão de ação';
L['Action Button Group'] = 'Grupo de botões de ação';
L['Action Page'] = 'Página de ação';
L['Action Page Condition'] = 'Condição da página de ação';
L['Action Page Response'] = 'Resposta da página de ação';
L['Activate targeting components only while their bindings are in use.'] = 'Ativa os componentes de seleção de alvo apenas enquanto suas ligações estão em uso.';
L['Active Color'] = 'Cor ativa';
L['Active Device'] = 'Dispositivo ativo';
L['Add a new element to your loadout.'] = 'Adicione um novo elemento ao seu loadout.';
L['Add condition'] = 'Adicionar condição';
L['Add Key'] = 'Adicionar tecla';
L['Add Layer'] = 'Adicionar camada';
L['Add Row'] = 'Adicionar linha';
L['Add slot range'] = 'Adicionar intervalo de slots';
L['Add the interact binding to the interact tooltip.'] = 'Adiciona a tecla de interação à dica de ferramenta de interação.';
L['Add to %s'] = 'Adicionar a %s';
L['Add, remove or reset a frame from cursor stack.'] = 'Adicione, remova ou redefina um quadro da pilha do cursor.';
L['Affects both mouse and gamepad.'] = 'Afeta tanto o mouse quanto o controle.';
L['Aim With Reticle'] = 'Mirar com retícula';
L['Alignment'] = 'Alinhamento';
L['Alignment of the counter text on buttons.'] = 'Alinhamento do texto do contador nos botões.';
L['Alignment of the hotkey text on buttons.'] = 'Alinhamento do texto da tecla rápida nos botões.';
L['Alignment of the macro text on buttons.'] = 'Alinhamento do texto da macro nos botões.';
L['All characters'] = 'Todos os personagens';
L['All combines all connected devices into one.'] = '«Todos» combina todos os dispositivos conectados em um só.';
L['Allow binding discrete radial stick inputs.'] = 'Permitir vincular entradas radiais discretas do stick.';
L['Allow binding multiple combos to the same binding.'] = 'Permitir vincular múltiplos combos à mesma ligação.';
L['Allow Binding Overlap'] = 'Permitir sobreposição de ligações';
L['Allow casting on mouseover targets, when enabled in the game options.'] = 'Permite lançar feitiços no alvo sob o cursor, quando ativado nas opções do jogo.';
L['Allow cursor to interact with and show preference for group loot frames.'] = 'Permitir que o cursor interaja e dê preferência aos quadros de saque em grupo.';
L['Allow cursor to interact with and show preference for popups and static dialogs.'] = 'Permitir que o cursor interaja e dê preferência a popups e diálogos estáticos.';
L['Allow cursor to interact with the entire interface, not only panels.'] = 'Permitir que o cursor interaja com toda a interface, não apenas com painéis.';
L['Allow Radial Bindings'] = 'Permitir ligações radiais';
L['Allows the use of the touchpad to control cursor movement.'] = 'Permite o uso do touchpad para controlar o movimento do cursor.';
L['Alphabet to use for dictionary suggestions and word processing.'] = 'Alfabeto para sugestões de dicionário e processamento de palavras.';
L['Alt held'] = 'Alt pressionado';
L['Always keep cursor centered and visible when controlling camera.'] = 'Manter sempre o cursor centralizado e visível ao controlar a câmera.';
L['Always Show'] = 'Sempre mostrar';
L['Always Show All Buttons'] = 'Mostrar sempre todos os botões';
L['Always Show Cursor'] = 'Sempre mostrar o cursor';
L['Always show nameplate for soft enemy target.'] = 'Mostrar sempre a placa de nome para alvo flexível inimigo.';
L['Always show nameplate for soft friendly target.'] = 'Mostrar sempre a placa de nome para alvo flexível amigável.';
L['An action button in a group.'] = 'Um botão de ação em um grupo.';
L['Analog Movement'] = 'Movimento analógico';
L['Anchor'] = 'Âncora';
L['Anchor point of parent to pair with.'] = 'Ponto de âncora do pai com o qual emparelhar.';
L['Anchor point of the counter text on buttons.'] = 'Ponto de âncora do texto do contador nos botões.';
L['Anchor point of the hotkey icon on group buttons.'] = 'Ponto de âncora do ícone de tecla rápida nos botões de grupo.';
L['Anchor point of the hotkey text on buttons.'] = 'Ponto de âncora do texto da tecla rápida nos botões.';
L['Anchor point of the macro text on buttons.'] = 'Ponto de âncora do texto da macro nos botões.';
L['Anchor point to attach.'] = 'Ponto de âncora para anexar.';
L['Appearance'] = 'Aparência';
L['Apply default settings to the current category or all settings.'] = 'Aplicar configurações padrão à categoria atual ou a todas as configurações.';
L['Arc Allowance'] = 'Tolerância de arco';
L['Are you sure you want to delete %s from %s?'] = 'Tem certeza que quer excluir %s de %s?';
L['Are you sure you want to overwrite %s with %s?'] = 'Tem certeza que quer sobrescrever %s com %s?';
L['Are you sure you want to regenerate the keyboard dictionary? You will lose all custom phrases.'] = 'Tem certeza que quer regenerar o dicionário do teclado? Você perderá todas as frases personalizadas.';
L['Are you sure you want to reset all device profiles?'] = 'Tem certeza que quer redefinir todos os perfis de dispositivo?';
L['Are you sure you want to reset the keyboard grid layout?'] = 'Tem certeza de que deseja redefinir o layout em grade do teclado?';
L['Are you sure you want to reset the keyboard layout?'] = 'Tem certeza que quer redefinir o layout do teclado?';
L['Are you sure you want to reset your device profile?'] = 'Tem certeza que quer redefinir seu perfil de dispositivo?';
L['Are you sure you want to wipe the keyboard dictionary? It currently contains %d words.'] = 'Tem certeza que quer limpar o dicionário do teclado? Atualmente contém %d palavras.';
L['Area where the interact key can find a suitable target.'] = 'Área onde a tecla de interação pode encontrar um alvo adequado.';
L['Art'] = 'Arte';
L['Artifact Power'] = 'Poder de artefato';
L['Artwork flavor.'] = 'Variante de artwork.';
L['Artwork for the interface.'] = 'Artwork para a interface.';
L['Artwork style.'] = 'Estilo de artwork.';
L['Assign or clear bindings for this set.'] = 'Atribuir ou limpar ligações para este conjunto.';
L['Assist Mode'] = 'Modo de assistência';
L['Attach the enemy, friendly, aiming and reticle tooltips to the name plate of the unit, when it has one.'] = 'Prende as dicas de ferramenta de inimigo, aliado, mira e retícula à placa de nome da unidade, quando houver.';
L['Attach the interact tooltip to the name plate of the unit, when it has one.'] = 'Prende a dica de ferramenta de interação à placa de nome da unidade, quando houver.';
L['Auto-adjusts your camera, allowing you to control movement with a single stick.'] = 'Ajusta automaticamente sua câmera, permitindo controlar o movimento com um único stick.';
L['Auto-Sell Gear Level Limit'] = 'Limite de nível de equipamento para autovenda';
L['Auto-Sell Junk'] = 'Vender lixo automaticamente';
L['Auto-set target to match soft target.'] = 'Definir o alvo automaticamente para corresponder ao alvo flexível.';
L['Automatic Binding Backups'] = 'Backups automáticos de ligações';
L['Automatic Cursor Timeout'] = 'Tempo limite automático do cursor';
L['Automatically add tracked quest items and extra spells to main utility ring.'] = 'Adicionar automaticamente itens de missão rastreados e magias extras ao menu radial utilitário principal.';
L['Automatically backup your bindings when you change them, for import and export.'] = 'Fazer backup automático de suas ligações quando as alterar, para importar e exportar.';
L['Automatically Bind Extra Items'] = 'Vincular itens extras automaticamente';
L['Automatically Control Cursor Pickups'] = 'Controlar coletas do cursor automaticamente';
L['Automatically control cursor when picking up items.'] = 'Controlar automaticamente o cursor ao pegar itens.';
L['Automatically disabled if an inactive component is clicked from a macro.'] = 'Desativado automaticamente se um componente inativo for clicado por uma macro.';
L['Automatically sell junk when interacting with a merchant.'] = 'Vender lixo automaticamente ao interagir com um comerciante.';
L['Axis Interpretation'] = 'Interpretação de eixo';
L['Azerite'] = 'Azerita';
L['Bag controls on the toolbar.'] = 'Controles de bolsas na barra de ferramentas.';
L['Bags'] = 'Bolsas';
L['Balance'] = 'Equilíbrio';
L['Battery Level'] = 'Nível da bateria';
L['Behavior'] = 'Comportamento';
L['Bind Cursor Items'] = 'Vincular itens do cursor';
L['Binding Catch Timeframe'] = 'Janela de captura de ligação';
L['Blend Mode'] = 'Modo de mistura';
L['Blend mode of the artwork.'] = 'Modo de mistura do artwork.';
L['Blizzard Bars'] = 'Barras da Blizzard';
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
L['Border Vertex Color'] = 'Cor de vértice da borda';
L['Bottom Bar Text Format'] = 'Formato do texto da barra inferior';
L['Bottom Bar Text Visibility'] = 'Visibilidade do texto da barra inferior';
L['Breadth'] = 'Largura';
L['Breadth of the divider.'] = 'Largura do divisor.';
L['Button %d'] = 'Botão %d';
L['Button or combination used to click when a given condition applies, but act as a normal binding otherwise.'] = 'Botão ou combinação usado para clicar quando uma condição se aplica, mas agir como uma ligação normal caso contrário.';
L['Button Set'] = 'Conjunto de botões';
L['Button that emulates '] = 'Botão que emula ';
L['Button that emulates the '] = 'Botão que emula a ';
L['Button to cancel or exit the quick menu.'] = 'Botão para cancelar ou sair do menu rápido.';
L['Button to handle cancel actions, such as exiting menus.'] = 'Botão para lidar com ações de cancelamento, como sair de menus.';
L['Button to handle contextual actions, such as adding items to the utility ring or passing on loot.'] = 'Botão para lidar com ações contextuais, como adicionar itens ao menu radial utilitário ou passar no saque.';
L['Button to handle contextual actions, such as adding items to the utility ring.'] = 'Botão para lidar com ações contextuais, como adicionar itens ao menu radial utilitário.';
L['Button to insert suggested word.'] = 'Botão para inserir palavra sugerida.';
L['Button to move the cursor down.'] = 'Botão para mover o cursor para baixo.';
L['Button to move the cursor left.'] = 'Botão para mover o cursor para a esquerda.';
L['Button to move the cursor right.'] = 'Botão para mover o cursor para a direita.';
L['Button to move the cursor up.'] = 'Botão para mover o cursor para cima.';
L['Button to replicate left click. This is the primary interface action.'] = 'Botão para replicar o clique esquerdo. Esta é a ação principal de interface.';
L['Button to replicate right click. This is the secondary interface action.'] = 'Botão para replicar o clique direito. Esta é a ação secundária de interface.';
L['Button to select next suggested word.'] = 'Botão para selecionar a próxima palavra sugerida.';
L['Button to select previous suggested word.'] = 'Botão para selecionar a palavra sugerida anterior.';
L['Button to switch to the next keyboard layer.'] = 'Botão para mudar para a próxima camada do teclado.';
L['Button to type the selected key.'] = 'Botão para digitar a tecla selecionada.';
L['Button to use for combo hotkey 1.'] = 'Botão para usar com combo 1.';
L['Button to use for combo hotkey 2.'] = 'Botão para usar com combo 2.';
L['Button to use for combo hotkey 3.'] = 'Botão para usar com combo 3.';
L['Button to use for combo hotkey 4.'] = 'Botão para usar com combo 4.';
L['Button to use for combo hotkey 5.'] = 'Botão para usar com combo 5.';
L['Button to use for combo hotkey 6.'] = 'Botão para usar com combo 6.';
L['Button to use for combo hotkey 7.'] = 'Botão para usar com combo 7.';
L['Button to use for combo hotkey 8.'] = 'Botão para usar com combo 8.';
L['Button to use to erase characters.'] = 'Botão para usar para apagar caracteres.';
L['Button to use to move the cursor leftwards.'] = 'Botão para usar para mover o cursor para a esquerda.';
L['Button to use to move the cursor rightwards.'] = 'Botão para usar para mover o cursor para a direita.';
L['Button to use to trigger the enter command.'] = 'Botão para usar para acionar o comando Enter.';
L['Button to use to trigger the escape command.'] = 'Botão para usar para acionar o comando Esc.';
L['Button to use to trigger the space command.'] = 'Botão para usar para acionar o comando Espaço.';
L['Button used to close a ring without using anything. The game menu key also closes the ring.'] = 'Botão que fecha um anel sem usar nada. A tecla do menu do jogo também fecha o anel.';
L['Button used to confirm a selected item from a ring.'] = 'Botão usado para confirmar um item selecionado de um menu radial.';
L['Button used to remove a selected item from an editable ring.'] = 'Botão usado para remover um item selecionado de um menu radial editável.';
L['Button |cFF00FFFF%s|r'] = 'Botão |cFF00FFFF%s|r';
L['Buttons'] = 'Botões';
L['Buttons in the cluster bar.'] = 'Botões na barra cluster.';
L['Buttons in the group.'] = 'Botões no grupo.';
L['By default, shows modifiers on mouseover and on cooldown.'] = 'Por padrão, mostra modificadores ao passar o mouse e durante o tempo de recarga.';
L['Cable in hand: %s. Drop it on a bar to plug it in.'] = 'Cabo na mão: %s. Solte-o sobre uma barra para conectá-lo.';
L['Camera 2D Deadzone'] = 'Zona morta 2D da câmera';
L['Camera Look'] = 'Olhar da câmera';
L['Camera Look is a temporary turn of the camera based on the current analog input.'] = 'O olhar da câmera é uma rotação temporária da câmera com base na entrada analógica atual.';
L['Camera Pitch Axis'] = 'Eixo de inclinação da câmera';
L['Camera Pitch Speed'] = 'Velocidade de inclinação da câmera';
L['Camera Pitch-Only Deadzone'] = 'Zona morta apenas de inclinação da câmera';
L['Camera speed for pitch - moving up/down.'] = 'Velocidade da câmera para inclinação — mover para cima/baixo.';
L['Camera speed for yaw - turning left/right.'] = 'Velocidade da câmera para guinada — virar esquerda/direita.';
L['Camera Yaw Axis'] = 'Eixo de guinada da câmera';
L['Camera Yaw Speed'] = 'Velocidade de guinada da câmera';
L['Camera Yaw-Only Deadzone'] = 'Zona morta apenas de guinada da câmera';
L['Cancel Button'] = 'Botão Cancelar';
L['Cannot open configuration menu in combat.'] = 'Não é possível abrir o menu de configuração em combate.';
L['Cannot swap bags in combat.'] = 'Não é possível trocar bolsas em combate.';
L['Casting Bar'] = 'Barra de conjuração';
L['Casting this spell without an assistable target opens the ring to pick the target.'] = 'Lançar este feitiço sem um alvo assistível abre o menu radial para escolher o alvo.';
L['Center Gap'] = 'Espaço central';
L['Center gap, as fraction of overall crosshair size.'] = 'Espaço central, como fração do tamanho total da mira.';
L['Change before touchpad moves the cursor.'] = 'Limite antes do touchpad mover o cursor.';
L['Change bluetooth state for active device.'] = 'Alterar estado Bluetooth para o dispositivo ativo.';
L['Change or print a value from the active device configuration.'] = 'Alterar ou imprimir um valor da configuração do dispositivo ativo.';
L['Character Specific'] = 'Específico do personagem';
L['Charging'] = 'Carregando';
L['Choose'] = 'Escolher';
L['Choose a negative value to invert the axis.'] = 'Escolha um valor negativo para inverter o eixo.';
L['Choose what the bottom or only watch bar text displays.'] = 'Escolha o que o texto da barra de observação inferior ou única exibe.';
L['Choose what the top watch bar text displays.'] = 'Escolha o que o texto da barra de observação superior exibe.';
L['Choose when to show text on the bottom or only watch bar.'] = 'Escolha quando mostrar texto na barra de observação inferior ou única.';
L['Choose when to show text on the top watch bar.'] = 'Escolha quando mostrar texto na barra de observação superior.';
L['Class Bar'] = 'Barra de classe';
L['Class Colored Health'] = 'Vida com cor de classe';
L['Clear all items from this set.'] = 'Limpar todos os itens deste conjunto.';
L['Clear Binding'] = 'Limpar ligação';
L['Clear configured gamepad bindings and reload interface.'] = 'Limpar ligações de controle configuradas e recarregar interface.';
L['Clear Focus Deadzone'] = 'Zona morta para limpar foco';
L['Clear Focus Mode'] = 'Modo de limpeza de foco';
L['Clear Focus Time'] = 'Tempo de limpeza de foco';
L['Clear Slot'] = 'Limpar slot';
L['Clear slot or binding'] = 'Limpar slot ou ligação';
L['Click here to reset your device profile.'] = 'Clique aqui para redefinir seu perfil de dispositivo.';
L['Click on Down'] = 'Clicar ao pressionar';
L['Click Override Button'] = 'Botão de substituição de clique';
L['Click Override Condition'] = 'Condição de substituição de clique';
L['Click to close.'] = 'Clique para fechar.';
L['Click to equip this bag in the slot.'] = 'Clique para equipar esta bolsa no espaço.';
L['Click to open.'] = 'Clique para abrir.';
L['Cluster Action Bar'] = 'Barra de ação cluster';
L['Cluster Handle'] = 'Manípulo cluster';
L['Cluster Modifier Toggle'] = 'Alternador de modificador cluster';
L['Clusters'] = 'Clusters';
L['Color'] = 'Cor';
L['Color accent of radial menu items.'] = 'Acento de cor dos itens do menu radial.';
L['Color and opacity of the empty portion of the watch bars.'] = 'Cor e opacidade da parte vazia das barras de acompanhamento.';
L['Color of a partially selected slice.'] = 'Cor de uma fatia parcialmente selecionada.';
L['Color of the active slice.'] = 'Cor da fatia ativa.';
L['Color of the cooldown swipe effect on buttons.'] = 'Cor do efeito de varredura do tempo de recarga nos botões.';
L['Color of the counter text on buttons.'] = 'Cor do texto do contador nos botões.';
L['Color of the divider.'] = 'Cor do divisor.';
L['Color of the hotkey text on buttons.'] = 'Cor do texto da tecla rápida nos botões.';
L['Color of the macro text on buttons.'] = 'Cor do texto da macro nos botões.';
L['Color of the main XP bar.'] = 'Cor da barra de XP principal.';
L['Color of the mana indicator on buttons.'] = 'Cor do indicador de mana nos botões.';
L['Color of the range indicator on buttons.'] = 'Cor do indicador de alcance nos botões.';
L['Color of the reticle and the aim indicator.'] = 'Cor da retícula e do indicador de mira.';
L['Color of the sticky selection slice.'] = 'Cor da fatia de seleção fixa.';
L['Color of the vertices on the border of buttons.'] = 'Cor dos vértices na borda dos botões.';
L['Color the health bars in the target ring by class.'] = 'Colore as barras de vida do menu radial de alvo por classe.';
L['Color tint for combo hotkey 1.'] = 'Matiz de cor para combo 1.';
L['Color tint for combo hotkey 2.'] = 'Matiz de cor para combo 2.';
L['Color tint for combo hotkey 3.'] = 'Matiz de cor para combo 3.';
L['Color tint for combo hotkey 4.'] = 'Matiz de cor para combo 4.';
L['Color tint for combo hotkey 5.'] = 'Matiz de cor para combo 5.';
L['Color tint for combo hotkey 6.'] = 'Matiz de cor para combo 6.';
L['Color tint for combo hotkey 7.'] = 'Matiz de cor para combo 7.';
L['Color tint for combo hotkey 8.'] = 'Matiz de cor para combo 8.';
L['Colors are written as AARRGGBB in hexadecimal.'] = 'As cores são escritas em hexadecimal como AARRGGBB.';
L['Combat bar'] = 'Barra de combate';
L['Combination to show, written with the same shorthand as a modifier driver.'] = 'Combinação a exibir, escrita com a mesma abreviação de um driver de modificador.';
L['Combine with '] = 'Combinar com ';
L['Combine with use on demand for full cursor control.'] = 'Combine com uso sob demanda para controle total do cursor.';
L['Combined Input Overlap Time'] = 'Tempo de sobreposição de entrada combinada';
L['Combo Button 1'] = 'Botão combo 1';
L['Combo Button 2'] = 'Botão combo 2';
L['Combo Button 3'] = 'Botão combo 3';
L['Combo Button 4'] = 'Botão combo 4';
L['Combo Button 5'] = 'Botão combo 5';
L['Combo Button 6'] = 'Botão combo 6';
L['Combo Button 7'] = 'Botão combo 7';
L['Combo Button 8'] = 'Botão combo 8';
L['Combo Color 1'] = 'Cor combo 1';
L['Combo Color 2'] = 'Cor combo 2';
L['Combo Color 3'] = 'Cor combo 3';
L['Combo Color 4'] = 'Cor combo 4';
L['Combo Color 5'] = 'Cor combo 5';
L['Combo Color 6'] = 'Cor combo 6';
L['Combo Color 7'] = 'Cor combo 7';
L['Combo Color 8'] = 'Cor combo 8';
L['Comma-separated list of container frames to scan for unit frames and action buttons.'] = 'Lista de quadros contêineres, separados por vírgula, a serem varridos em busca de quadros de unidade e botões de ação.';
L['Command Modifier'] = 'Modificador de comando';
L['Command the key runs instead of typing text.'] = 'Comando que a tecla executa em vez de digitar texto.';
L['Common'] = 'Comuns';
L['Configure the casting bar.'] = 'Configurar a barra de conjuração.';
L['Configure the class related bar.'] = 'Configurar a barra relacionada à classe.';
L['Connect your controller.'] = 'Conecte seu controle.';
L['Connected device(s):'] = 'Dispositivo(s) conectado(s):';
L['ConsolePort'] = 'ConsolePort';
L['ConsolePort_Menu'] = 'ConsolePort_Menu';
L['Context Button'] = 'Botão de contexto';
L['Controls the cutoff range where an interactable target or object can be found.'] = 'Controla o alcance de corte onde um alvo ou objeto interativo pode ser encontrado.';
L['Controls when your character starts running. Expressed as a fraction of your total movement stick radius.'] = 'Controla quando seu personagem começa a correr. Expresso como fração do raio total do seu stick de movimento.';
L['Copy'] = 'Copiar';
L['Copy %s from %s:'] = 'Copiar %s de %s:';
L['Copy this element to a new name.'] = 'Copiar este elemento com um novo nome.';
L['Correlation between stick position and pie selection.'] = 'Correlação entre posição do stick e seleção em pizza.';
L['Could not identify the macro in action slot %d; it will be left out of the export.'] = 'Não foi possível identificar a macro no slot de ação %d; ela ficará de fora da exportação.';
L['Create Binding Preset'] = 'Criar predefinição de ligação';
L['Critical'] = 'Crítico';
L['Critical, Low, Medium, High, Wired/Charging, or Unknown/Disconnected.'] = 'Crítico, Baixo, Médio, Alto, Com fio/Carregando, ou Desconhecido/Desconectado.';
L['Crossbar: Minimal'] = 'Crossbar: Minimalista';
L['Crossbar: Triggers'] = 'Crossbar: Gatilhos';
L['Crossbar: Triple'] = 'Crossbar: Triplo';
L['Crosshair'] = 'Mira';
L['Crosshair: four lines around a gap. Reticle: a small dot.'] = 'Mira: quatro linhas ao redor de um espaço. Retícula: um ponto pequeno.';
L['Ctrl held'] = 'Ctrl pressionado';
L['Current/Max'] = 'Atual/Máx';
L['Cursor Acceleration'] = 'Aceleração do cursor';
L['Cursor acceleration for touchpad control.'] = 'Aceleração do cursor para controle por touchpad.';
L['Cursor appears on demand, instead of in response to a panel showing up.'] = 'O cursor aparece sob demanda, em vez de em resposta a um painel aparecer.';
L['Cursor hides when you start moving, if free of obstacles.'] = 'O cursor se esconde quando você começa a se mover, se estiver livre de obstáculos.';
L['Cursor Max Speed'] = 'Velocidade máxima do cursor';
L['Cursor Move Threshold'] = 'Limite de movimento do cursor';
L['Cursor Speed'] = 'Velocidade do cursor';
L['Cursor speed for touchpad control.'] = 'Velocidade do cursor para controle por touchpad.';
L['Cursor Start Speed'] = 'Velocidade inicial do cursor';
L['Custom %d-%d'] = 'Personalizado %d-%d';
L['Custom color to use for the touchpad LED.'] = 'Cor personalizada para o LED do touchpad.';
L['Custom condition'] = 'Condição personalizada';
L['Cyan'] = 'Ciano';
L['Deadzone for simple point-to-select rings.'] = 'Zona morta para menus radiais simples de apontar e selecionar.';
L['Deadzone to clear focus after intercepting stick input.'] = 'Zona morta para limpar foco após interceptar entrada do stick.';
L['Decrease'] = 'Diminuir';
L['Decrease lightness'] = 'Diminuir luminosidade';
L['Decrease opacity'] = 'Diminuir opacidade';
L['Default Action'] = 'Ação padrão';
L['Default to '] = 'Padrão para ';
L['Delay before reactivating interface cursor after leaving combat, in seconds.'] = 'Atraso antes de reativar o cursor de interface após sair de combate, em segundos.';
L['Delay before starting to adjust angle when camera control is idle, in seconds.'] = 'Atraso antes de começar a ajustar o ângulo quando o controle de câmera está ocioso, em segundos.';
L['Delay is doubled if you are dead.'] = 'O atraso é dobrado se estiver morto.';
L['Delay until a movement is repeated, when holding down a direction, in seconds.'] = 'Atraso até um movimento ser repetido, ao segurar uma direção, em segundos.';
L['Delay until the first movement is repeated, when holding down a direction, in seconds.'] = 'Atraso até o primeiro movimento ser repetido, ao segurar uma direção, em segundos.';
L['Delete Key'] = 'Excluir tecla';
L['Delete Layer'] = 'Excluir camada';
L['Delete layer %s?'] = 'Excluir a camada %s?';
L['Delete Row'] = 'Excluir linha';
L['Delete the row holding the selected key?'] = 'Excluir a linha que contém a tecla selecionada?';
L['Delete the selected key?'] = 'Excluir a tecla selecionada?';
L['Delete this element.'] = 'Excluir este elemento.';
L['Depth'] = 'Profundidade';
L['Depth of the divider.'] = 'Profundidade do divisor.';
L['Designed for the directional pad followed by face buttons.'] = 'Projetado para o direcional seguido dos botões frontais.';
L['Designed for the directional pad without a modifier.'] = 'Projetado para o direcional sem modificador.';
L['Detected %d out of 8 possible sensors.'] = 'Detectado %d de 8 sensores possíveis.';
L['Detected %d valid button(s).'] = 'Detectado %d botão(ões) válido(s).';
L['Device Information'] = 'Informações do dispositivo';
L['Device Mappings'] = 'Mapeamentos do dispositivo';
L['Device Profiles'] = 'Perfis do dispositivo';
L['Device Selection'] = 'Seleção de dispositivo';
L['Device Settings'] = 'Configurações do dispositivo';
L['Diamond Grid'] = 'Grade em diamante';
L['Dictionary Match Alphabet'] = 'Alfabeto de correspondência do dicionário';
L['Dictionary Match Pattern'] = 'Padrão de correspondência do dicionário';
L['Direction'] = 'Direção';
L['Direction for flyout buttons, such as portals, poisons, and pet utilities.'] = 'Direção para botões pop-out, como portais, venenos e utilitários de mascote.';
L['Direction of the button cluster.'] = 'Direção do cluster de botões.';
L['Disable Drag and Drop'] = 'Desativar arrastar e soltar';
L['Disable dragging and dropping abilities on action bars.'] = 'Desativar arrastar e soltar habilidades nas barras de ação.';
L['Disable free-roaming mouse cursor when you jump.'] = 'Desativar cursor livre do mouse ao saltar.';
L['Disable free-roaming mouse cursor when you use your sticks.'] = 'Desativar cursor livre do mouse ao usar os sticks.';
L['Disable Hotkey Rendering'] = 'Desativar renderização de teclas rápidas';
L['Disable if your mouse cursor is invisible.'] = 'Desative se o cursor do mouse estiver invisível.';
L['Disable repeated cursor movements - each click will only move the cursor once.'] = 'Desativar movimentos repetidos do cursor — cada clique moverá o cursor apenas uma vez.';
L['Disable Repeated Movement'] = 'Desativar movimento repetido';
L['Disable to use discrete legacy movement controls.'] = 'Desative para usar controles de movimento legados discretos.';
L['Disable Wrapping'] = 'Desativar empacotamento';
L['Disables customization to hotkeys on regular action bars.'] = 'Desativa a personalização de teclas rápidas em barras de ação normais.';
L['Disabling this may cause worse performance with many panels open.'] = 'Desativar isso pode causar pior desempenho com muitos painéis abertos.';
L['Disconnected'] = 'Desconectado';
L['Discord'] = 'Discord';
L['Disenchant'] = 'Desencantar';
L['Display icon next to the power level for the current active gamepad.'] = 'Exibir ícone ao lado do nível de bateria para o controle ativo atual.';
L['Display power level for the current active gamepad.'] = 'Exibir nível de bateria para o controle ativo atual.';
L['Display power level status text for the current active gamepad.'] = 'Exibir texto de status do nível de bateria para o controle ativo atual.';
L['Display the action bar grid when picking up a spell on the cursor.'] = 'Exibir a grade da barra de ação ao pegar uma magia no cursor.';
L['Displays a briefing for newly acquired abilities.'] = 'Exibe um briefing para habilidades recém-adquiridas.';
L['Divider'] = 'Divisor';
L['Do you want to load settings for %s?'] = 'Quer carregar as configurações para %s?';
L['Does not affect actual ability to interact with the target, which may have a different range.'] = 'Não afeta a capacidade real de interagir com o alvo, que pode ter um alcance diferente.';
L['Donate via PayPal'] = 'Doar via PayPal';
L['Dot Size'] = 'Tamanho do ponto';
L['Double Tap Modifier'] = 'Modificador de toque duplo';
L['Double Tap Timeframe'] = 'Janela de tempo do toque duplo';
L['Doubled Bar'] = 'Barra dupla';
L['Drag the cable to another bar, or left click to pick it up.'] = 'Arraste o cabo para outra barra, ou clique com o botão esquerdo para pegá-lo.';
L['Drag the name to change the order. The first rule that applies wins.'] = 'Arraste o nome para mudar a ordem. A primeira regra que se aplica vence.';
L['Duration after using gamepad and mouse at the same time before switching to just one or the other, in milliseconds.'] = 'Duração após usar controle e mouse ao mesmo tempo antes de mudar para apenas um deles, em milissegundos.';
L['Dynamic Pitch'] = 'Inclinação dinâmica';
L['Dynamic will use the button set that does not conflict with your '] = '«Dinâmico» usará o conjunto de botões que não entra em conflito com sua ';
L['E.g. '] = 'P. ex. ';
L['Edit Binding'] = 'Editar ligação';
L['Edit Mode'] = 'Modo de edição';
L['Edit Slot'] = 'Editar slot';
L['Every layer needs at least one key.'] = 'Toda camada precisa de pelo menos uma tecla.';
L['Export action bar paging'] = 'Exportar a paginação das barras de ação';
L['Filled by the game'] = 'Preenchida pelo jogo';
L['First slot of the new target. It covers %d slots from there.'] = 'Primeiro slot do novo destino. Ele cobre %d slots a partir dali.';
L['Flying'] = 'Voando';
L['Friendly target'] = 'Alvo amigável';
L['Gamepad Bar %d'] = 'Barra de controle %d';
L['Gamepad Bars'] = 'Barras de controle';
L['Gamepad Extra Bars'] = 'Barras extras de controle';
L['Gap'] = 'Espaço';
L['Grid Position'] = 'Posição da grade';
L['Gyro Scale'] = 'Escala do giroscópio';
L['Has bindings'] = 'Tem ligações';
L['Height of the key in rows.'] = 'Altura da tecla em linhas.';
L['Help'] = 'Ajuda';
L['Hostile target'] = 'Alvo hostil';
L['How far the gyro pointer travels for a given tilt.'] = 'Quanto o ponteiro do giroscópio se desloca para uma dada inclinação.';
L['In a group'] = 'Em grupo';
L['In combat'] = 'Em combate';
L['Include the current action bar paging in the preset data.'] = 'Incluir a paginação atual das barras de ação nos dados da predefinição.';
L['Indoors'] = 'Em interiores';
L['Key'] = 'Tecla';
L['Key %s failed: %s'] = 'A tecla %s falhou: %s';
L['Key %s has nothing to pick from right now.'] = 'A tecla %s não tem nada para escolher no momento.';
L['Keyboard Bars'] = 'Barras de teclado';
L['Keyboard Grid Layout'] = 'Layout em grade do teclado';
L['Keyboard grid layout has been updated.'] = 'O layout em grade do teclado foi atualizado.';
L['Keyboard Labels'] = 'Rótulos do teclado';
L['Keyboard Layout'] = 'Layout do teclado';
L['Keyboard Radial Layout'] = 'Layout radial do teclado';
L['Label'] = 'Rótulo';
L['Layer'] = 'Camada';
L['Layer: %s'] = 'Camada: %s';
L['Layers'] = 'Camadas';
L['Macro condition, without brackets. Example: combat,harm'] = 'Condição de macro, sem colchetes. Exemplo: combat,harm';
L['Modifier States'] = 'Estados de modificador';
L['Mounted'] = 'Montado';
L['Name of the layer, shown on keys that switch to it.'] = 'Nome da camada, exibido nas teclas que mudam para ela.';
L['Next Layer'] = 'Próxima camada';
L['Out of combat'] = 'Fora de combate';
L['Outdoors'] = 'Em exteriores';
L['Override bar'] = 'Barra de substituição';
L['Page of %s'] = 'Página de %s';
L['Pick a condition on the empty jack of a bar, then click the bar to plug into. Drag a cable to move it, drag the name of a rule to change the order, and right click a jack to remove the rule.'] = 'Escolha uma condição no conector vazio de uma barra e depois clique na barra à qual conectar. Arraste um cabo para movê-lo, arraste o nome de uma regra para mudar a ordem e clique com o botão direito em um conector para remover a regra.';
L['Pick when this bar shows another bar, then pick that bar.'] = 'Escolha quando esta barra mostra outra barra e depois escolha essa barra.';
L['Pointer'] = 'Ponteiro';
L['Possess bar'] = 'Barra de possessão';
L['Quick Bar %d'] = 'Barra rápida %d';
L['Quick Bars'] = 'Barras rápidas';
L['Radial'] = 'Radial';
L['Remove %s and every rule that pages to it?'] = 'Remover %s e todas as regras que mudam para ela?';
L['Remove every paging rule of %s?'] = 'Remover todas as regras de paginação de %s?';
L['Remove the rule %s from %s?'] = 'Remover a regra %s de %s?';
L['Reset'] = 'Redefinir';
L['Reset action bar paging to the defaults? Every paging rule you made is removed.'] = 'Redefinir a paginação das barras de ação para os padrões? Todas as regras de paginação que você criou são removidas.';
L['Reset the keyboard to the default layout. Nothing is written until you save.'] = 'Redefine o teclado para o layout padrão. Nada é gravado até você salvar.';
L['Reset the keyboard to the default layout?'] = 'Redefinir o teclado para o layout padrão?';
L['Restore Default'] = 'Restaurar padrão';
L['Right click to remove the rule.'] = 'Clique com o botão direito para remover a regra.';
L['Save the layouts and close the editor.'] = 'Salva os layouts e fecha o editor.';
L['Screen position of the grid keyboard. Drag the keyboard frame by its border to move it.'] = 'Posição na tela do teclado em grade. Arraste a moldura do teclado pela borda para movê-lo.';
L['Select a free bar to give it bindings and paging rules.'] = 'Selecione uma barra livre para dar a ela ligações e regras de paginação.';
L['Several bars page to this bar. Bindings are set on those bars.'] = 'Várias barras mudam para esta barra. As ligações são definidas nessas barras.';
L['Shift held'] = 'Shift pressionado';
L['Slots %s'] = 'Slots %s';
L['Set %d'] = 'Conjunto %d';
L['Slots %s, set %d'] = 'Slots %s, conjunto %d';
L['Stance/Form %d'] = 'Postura/Forma %d';
L['Stances and Forms'] = 'Posturas e formas';
L['Stealth bar'] = 'Barra de furtividade';
L['Stealthed'] = 'Em furtividade';
L['Sticks'] = 'Analógicos';
L['Swimming'] = 'Nadando';
L['Temporary shapeshift'] = 'Mudança de forma temporária';
L['The game blocked that input here. Your text was kept.'] = 'O jogo bloqueou essa entrada aqui. Seu texto foi mantido.';
L['Type Key'] = 'Digitar tecla';
L['What the binding does when no hotkey prompt is selected.'] = 'O que a atribuição faz quando nenhum indicador de tecla de atalho está selecionado.';
L['empty'] = 'vazia';
L['Emulate '] = 'Emular ';
L['Emulate P1 '] = 'Emular P1 ';
L['Emulate P2 '] = 'Emular P2 ';
L['Emulate P3 '] = 'Emular P3 ';
L['Emulate P4 '] = 'Emular P4 ';
L['Enable'] = 'Ativar';
L['Enable all modifier states for the cluster, including unmapped modifiers.'] = 'Ativar todos os estados de modificador para o cluster, incluindo modificadores não mapeados.';
L['Enable Animation'] = 'Ativar animação';
L['Enable casting bar ownership.'] = 'Ativar propriedade da barra de conjuração.';
L['Enable class bar ownership.'] = 'Ativar propriedade da barra de classe.';
L['Enable Cooldown Numbers'] = 'Ativar números de tempo de recarga';
L['Enable Group Loot'] = 'Ativar saque em grupo';
L['Enable Interact Key'] = 'Ativar tecla de interação';
L['Enable interact key to interact with objects and creatures in the game world.'] = 'Ativar tecla de interação para interagir com objetos e criaturas no mundo do jogo.';
L['Enable Lazy Loading'] = 'Ativar carregamento sob demanda';
L['Enable Mouse Handling'] = 'Ativar gerenciamento do mouse';
L['Enable Player Interact'] = 'Ativar interagir com jogador';
L['Enable Popups'] = 'Ativar popups';
L['Enable separate strafe angle threshold for when your character is in the air.'] = 'Ativar limite de ângulo de movimento lateral separado para quando seu personagem está no ar.';
L['Enable Sound'] = 'Ativar som';
L['Enable Strafe Angle (Jump)'] = 'Ativar ângulo de movimento lateral (salto)';
L['Enable Tint'] = 'Ativar matiz';
L['Enable touch tap to press touchpad buttons.'] = 'Ativar toque tátil para pressionar os botões do touchpad.';
L['Enable Touchpad Cursor'] = 'Ativar cursor do touchpad';
L['Enable Vehicle'] = 'Ativar veículo';
L['Enable Watch Bars'] = 'Ativar barras de observação';
L['Enemy Soft Targeting'] = 'Alvo flexível inimigo';
L['Enter'] = 'Enter';
L['Equippable items of poor quality will not be sold while your character is below this level.'] = 'Itens equipáveis de qualidade ruim não serão vendidos enquanto seu personagem estiver abaixo deste nível.';
L['Erase'] = 'Apagar';
L['Escape'] = 'Esc';
L['Every element type in one layout, for testing.'] = 'Todos os tipos de elemento em um único layout, para testes.';
L['Exit the vehicle you are currently controlling.'] = 'Sair do veículo que está controlando atualmente.';
L['Exit Vehicle'] = 'Sair do veículo';
L['Export'] = 'Exportar';
L['Export %s to a string:'] = 'Exportar %s para uma string:';
L['Export action page logic'] = 'Exportar lógica da página de ação';
L['Export All'] = 'Exportar tudo';
L['Export all your custom presets to a string that can be shared with others.'] = 'Exportar todas as suas predefinições personalizadas para uma string que pode ser compartilhada com outros.';
L['Export current options'] = 'Exportar opções atuais';
L['Export serialized settings for sharing or backup.'] = 'Exportar configurações serializadas para compartilhar ou fazer backup.';
L['Export this preset to a string that can be shared with others.'] = 'Exportar esta predefinição para uma string que pode ser compartilhada com outros.';
L['Expressed in milliseconds. Pressing any combination of modifier and button will cancel the effect.'] = 'Expresso em milissegundos. Pressionar qualquer combinação de modificador e botão cancelará o efeito.';
L['Fade Buttons'] = 'Esmaecer botões';
L['Fade out the pet ring when not moused over.'] = 'Esmaecer o menu radial do mascote quando o mouse não está sobre ele.';
L['Fade out the watch bars when not mousing over the toolbar.'] = 'Esmaecer as barras de observação quando o mouse não está sobre a barra de ferramentas.';
L['Fade Watch Bars'] = 'Esmaecer barras de observação';
L['Features'] = 'Recursos';
L['File'] = 'Arquivo';
L['Filter Condition'] = 'Condição de filtro';
L['Filter condition to find raid cursor frames, as a boolean expression in Lua.'] = 'Condição de filtro para encontrar quadros do cursor de raide, como expressão booleana em Lua.';
L['Flavor'] = 'Variante';
L['Flyout Direction'] = 'Direção pop-out';
L['FOAS Adjust Delay'] = 'Atraso de ajuste FOAS';
L['FOAS Adjust Ease In'] = 'Início suave FOAS';
L['Follow Layer'] = 'Seguir camada';
L['Follow On A Stick (FOAS)'] = 'Follow On A Stick (FOAS)';
L['Font Flags'] = 'Flags de fonte';
L['Font flags of the counter text on buttons.'] = 'Flags de fonte do texto do contador nos botões.';
L['Font flags of the hotkey text on buttons.'] = 'Flags de fonte do texto da tecla rápida nos botões.';
L['Font flags of the macro text on buttons.'] = 'Flags de fonte do texto da macro nos botões.';
L['Font Size'] = 'Tamanho da fonte';
L['Font size of the counter text on buttons.'] = 'Tamanho de fonte do texto do contador nos botões.';
L['Font size of the hotkey text on buttons.'] = 'Tamanho de fonte do texto da tecla rápida nos botões.';
L['Font size of the macro text on buttons.'] = 'Tamanho de fonte do texto da macro nos botões.';
L['Font size of the ring slice buttons.'] = 'Tamanho de fonte dos botões de fatia do menu radial.';
L['for this character only'] = 'somente para este personagem';
L['Force Hard Target'] = 'Forçar alvo fixo';
L['Form %d'] = 'Forma %d';
L['Format'] = 'Formato';
L['Frame level of the element.'] = 'Nível de quadro do elemento.';
L['Frame Level Offset'] = 'Deslocamento de nível de quadro';
L['Frame level offset of the hotkey prompt, relative to the unit frame.'] = 'Deslocamento de nível de quadro do aviso de tecla rápida, relativo ao quadro de unidade.';
L['Frame Scan Containers'] = 'Contêineres de varredura de quadros';
L['Frame strata of the element.'] = 'Estrato de quadro do elemento.';
L['Free Cursor Timein'] = 'Tempo de aparição do cursor livre';
L['Frees your mouse cursor when used, if the cursor is currently center-fixed or hidden.'] = 'Libera seu cursor do mouse quando usado, se o cursor estiver atualmente fixo no centro ou oculto.';
L['Friend Soft Targeting'] = 'Alvo flexível amigável';
L['Friendly Players Only'] = 'Apenas jogadores amigáveis';
L['Full State Modifier'] = 'Modificador de estado completo';
L['Gallery'] = 'Galeria';
L['Game Menu'] = 'Menu do jogo';
L['Gamepad bar that swaps to the stance or form bar, the way the main action bar does for a keyboard.'] = 'Barra de controle que troca para a barra de postura ou forma, como a barra de ação principal faz no teclado.';
L['Global color of the tint effect on the toolbar and dividers.'] = 'Cor global do efeito de matiz na barra de ferramentas e divisores.';
L['Global Scale'] = 'Escala global';
L['Global Visibility'] = 'Visibilidade global';
L['Glyph'] = 'Glifo';
L['Green'] = 'Verde';
L['Grid'] = 'Grade';
L['Ground Targeting Cursor'] = 'Cursor de mira no chão';
L['Ground targeting means anything you place on the ground.'] = 'Mira no chão significa qualquer coisa que você coloca no chão.';
L['Ground Tilt'] = 'Inclinação do chão';
L['Ground-targeted spells use the free cursor instead of the center-fixed reticle.'] = 'Feitiços mirados no chão usam o cursor livre em vez da retícula fixa no centro.';
L['Group buttons by modifier in a diamond layout.'] = 'Agrupar botões por modificador em um layout em diamante.';
L['Group buttons by modifier in a grid layout.'] = 'Agrupar botões por modificador em um layout em grade.';
L['Group buttons for left and right triggers, with modifier swapping.'] = 'Agrupar botões para gatilhos esquerdo e direito, com troca de modificador.';
L['Group buttons in a single crossbar layout, with modifier swapping.'] = 'Agrupar botões em um único layout crossbar, com troca de modificador.';
L['Group buttons in three layouts, with modifier swapping.'] = 'Agrupar botões em três layouts, com troca de modificador.';
L['Groups'] = 'Grupos';
L['Groups button combinations in circular clusters which switch between different actions when modifiers are used.'] = 'Agrupa combinações de botões em clusters circulares que alternam entre diferentes ações quando modificadores são usados.';
L['Guide'] = 'Guia';
L['Height'] = 'Altura';
L['Height of the artwork.'] = 'Altura do artwork.';
L['Height of the cluster bar.'] = 'Altura da barra cluster.';
L['Height of the crosshair, in scaled pixel units.'] = 'Altura da mira, em unidades de pixel escalonadas.';
L['Height of the group.'] = 'Altura do grupo.';
L['Hidden'] = 'Oculto';
L['Hide'] = 'Ocultar';
L['Hide Action Bar 2'] = 'Ocultar barra de ação 2';
L['Hide Action Bar 3'] = 'Ocultar barra de ação 3';
L['Hide Action Bar 4'] = 'Ocultar barra de ação 4';
L['Hide Action Bar 5'] = 'Ocultar barra de ação 5';
L['Hide Action Bar 6'] = 'Ocultar barra de ação 6';
L['Hide Action Bar 7'] = 'Ocultar barra de ação 7';
L['Hide Action Bar 8'] = 'Ocultar barra de ação 8';
L['Hide Blizzard\'s action bar 2 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta a barra de ação 2 da Blizzard em vez de deixá-la na tela ao lado das barras do controle.';
L['Hide Blizzard\'s action bar 3 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta a barra de ação 3 da Blizzard em vez de deixá-la na tela ao lado das barras do controle.';
L['Hide Blizzard\'s action bar 4 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta a barra de ação 4 da Blizzard em vez de deixá-la na tela ao lado das barras do controle.';
L['Hide Blizzard\'s action bar 5 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta a barra de ação 5 da Blizzard em vez de deixá-la na tela ao lado das barras do controle.';
L['Hide Blizzard\'s action bar 6 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta a barra de ação 6 da Blizzard em vez de deixá-la na tela ao lado das barras do controle.';
L['Hide Blizzard\'s action bar 7 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta a barra de ação 7 da Blizzard em vez de deixá-la na tela ao lado das barras do controle.';
L['Hide Blizzard\'s action bar 8 instead of leaving it on screen next to the gamepad bars.'] = 'Oculta a barra de ação 8 da Blizzard em vez de deixá-la na tela ao lado das barras do controle.';
L['Hide Cursor on Jump'] = 'Ocultar cursor ao saltar';
L['Hide Cursor On Movement'] = 'Ocultar cursor em movimento';
L['Hide Cursor on Stick Input'] = 'Ocultar cursor em entrada do stick';
L['Hide Flyout Buttons'] = 'Ocultar botões pop-out';
L['Hide Macro Text'] = 'Ocultar texto da macro';
L['Hide the class bar.'] = 'Ocultar a barra de classe.';
L['Hide the macro text on buttons.'] = 'Ocultar o texto da macro nos botões.';
L['High'] = 'Alto';
L['Higher is slower.'] = 'Mais alto é mais lento.';
L['Higher values appear on top of lower values. Valid range 0-10000.'] = 'Valores mais altos aparecem acima dos mais baixos. Intervalo válido 0-10000.';
L['Highlight Color'] = 'Cor de destaque';
L['Hold a ring binding without moving the stick to open the ring editor.'] = 'Segure um atalho de menu radial sem mover o analógico para abrir o editor de menus radiais.';
L['Hold to Edit'] = 'Segurar para editar';
L['Honor'] = 'Honra';
L['Horizontal Offset'] = 'Deslocamento horizontal';
L['Horizontal offset from anchor point.'] = 'Deslocamento horizontal do ponto de âncora.';
L['Horizontal offset of the counter text on buttons.'] = 'Deslocamento horizontal do texto do contador nos botões.';
L['Horizontal offset of the hotkey icon on group buttons.'] = 'Deslocamento horizontal do ícone de tecla rápida nos botões de grupo.';
L['Horizontal offset of the hotkey prompt position, in pixels.'] = 'Deslocamento horizontal da posição do aviso de tecla rápida, em pixels.';
L['Horizontal offset of the hotkey text on buttons.'] = 'Deslocamento horizontal do texto da tecla rápida nos botões.';
L['Horizontal offset of the macro text on buttons.'] = 'Deslocamento horizontal do texto da macro nos botões.';
L['Horizontal Padding'] = 'Preenchimento horizontal';
L['Hotkey Anchor'] = 'Âncora de tecla rápida';
L['Hotkey Offset X'] = 'Deslocamento X de tecla rápida';
L['Hotkey Offset Y'] = 'Deslocamento Y de tecla rápida';
L['Hotkey prompts appear on applicable name plates.'] = 'Avisos de tecla rápida aparecem nas placas de nome aplicáveis.';
L['Hotkey prompts linger on unit frames after targeting.'] = 'Avisos de tecla rápida permanecem nos quadros de unidade após a seleção do alvo.';
L['Hotkey Relative Anchor'] = 'Âncora relativa de tecla rápida';
L['Hotkey Size'] = 'Tamanho de tecla rápida';
L['Hotkeys activate their target immediately.'] = 'As teclas rápidas ativam seu alvo imediatamente.';
L['Hotkeys always target the same unit.'] = 'As teclas rápidas sempre miram na mesma unidade.';
L['Hotkeys control your focus target instead of your current target.'] = 'As teclas rápidas controlam seu alvo focal em vez de seu alvo atual.';
L['Hotkeys use '] = 'As teclas rápidas usam ';
L['Hover'] = 'Ao passar o mouse';
L['Hover - Default'] = 'Ao passar o mouse - Padrão';
L['How long the cursor should take to transition from one node to another.'] = 'Quanto tempo o cursor deve levar para passar de um nó para outro.';
L['How to clear focus after intercepting stick input.'] = 'Como limpar o foco após interceptar entrada do stick.';
L['Import'] = 'Importar';
L['Import serialized preset(s) from an external source.'] = 'Importar predefinição(ões) serializada(s) de uma fonte externa.';
L['Import serialized preset(s):'] = 'Importar predefinição(ões) serializada(s):';
L['Import serialized settings from an external source.'] = 'Importar configurações serializadas de uma fonte externa.';
L['In Combat'] = 'Em combate';
L['Inactive Opacity'] = 'Opacidade inativa';
L['Include the current action page logic in the preset data.'] = 'Incluir a lógica de página de ação atual nos dados da predefinição.';
L['Include the current options from the %s tab in the preset data.'] = 'Incluir as opções atuais da aba %s nos dados da predefinição.';
L['Increase'] = 'Aumentar';
L['Increase lightness'] = 'Aumentar luminosidade';
L['Increase opacity'] = 'Aumentar opacidade';
L['Insert'] = 'Inserir';
L['Insert Suggestion'] = 'Inserir sugestão';
L['Intensity'] = 'Intensidade';
L['Intensity of the gradient.'] = 'Intensidade do gradiente.';
L['Interact Tooltip Binding Hint'] = 'Dica de tecla na dica de ferramenta de interação';
L['Interact Tooltip on Name Plate'] = 'Dica de ferramenta de interação em placa de nome';
L['Interact Tooltip Without Background'] = 'Dica de ferramenta de interação sem fundo';
L['Interface Cursor'] = 'Cursor de interface';
L['Interference'] = 'Interferência';
L['Invert Pitch'] = 'Inverter inclinação';
L['Invert the camera pitch axis - moving up/down.'] = 'Inverte o eixo de inclinação da câmera - movimento para cima/baixo.';
L['Invert the camera yaw axis - turning left/right.'] = 'Inverte o eixo de giro da câmera - rotação para a esquerda/direita.';
L['Invert Yaw'] = 'Inverter giro';
L['Inverted'] = 'Invertido';
L['Item, spell and unit menus for the interface cursor, plus an optional game menu replacement.'] = 'Menus de itens, feitiços e unidades para o cursor de interface, além de uma substituição opcional do menu do jogo.';
L['Join Discord'] = 'Entrar no Discord';
L['Keep a tooltip up for as long as its unit exists, with no fade.'] = 'Mantém uma dica de ferramenta visível enquanto a unidade existir, sem esmaecer.';
L['Keep Tooltip Shown'] = 'Manter dica de ferramenta visível';
L['Keeps your character centered to reduce motion sickness.'] = 'Mantém seu personagem centralizado para reduzir o enjoo de movimento.';
L['Key %d'] = 'Tecla %d';
L['Keyboard'] = 'Teclado';
L['Keyboard button to emulate the back button.'] = 'Tecla de teclado para emular o botão voltar.';
L['Keyboard button to emulate the forward button.'] = 'Tecla de teclado para emular o botão avançar.';
L['Keyboard button to emulate the pad 5 button.'] = 'Tecla de teclado para emular o botão pad 5.';
L['Keyboard button to emulate the pad 6 button.'] = 'Tecla de teclado para emular o botão pad 6.';
L['Keyboard button to emulate the paddle 1 button.'] = 'Tecla de teclado para emular o botão da paleta 1.';
L['Keyboard button to emulate the paddle 2 button.'] = 'Tecla de teclado para emular o botão da paleta 2.';
L['Keyboard button to emulate the paddle 3 button.'] = 'Tecla de teclado para emular o botão da paleta 3.';
L['Keyboard button to emulate the paddle 4 button.'] = 'Tecla de teclado para emular o botão da paleta 4.';
L['Keyboard button to emulate the social button.'] = 'Tecla de teclado para emular o botão social.';
L['Keyboard button to emulate the system button.'] = 'Tecla de teclado para emular o botão de sistema.';
L['Keyboard Layout Editor'] = 'Editor de layout de teclado';
L['Larger value for easier taps.'] = 'Valor maior para toques mais fáceis.';
L['Layout'] = 'Layout';
L['Lazy loading has been disabled to activate the raid cursor.'] = 'O carregamento sob demanda foi desativado para ativar o cursor de raide.';
L['Lazy loading has been disabled to activate the target ring.'] = 'O carregamento sob demanda foi desativado para ativar o menu radial de alvo.';
L['Lazy loading has been disabled to activate unit hotkeys.'] = 'O carregamento sob demanda foi desativado para ativar as teclas rápidas de unidade.';
L['LED Color Type'] = 'Tipo de cor LED';
L['LED Custom Color'] = 'Cor LED personalizada';
L['Left'] = 'Esquerda';
L['left click'] = 'clique esquerdo';
L['Level'] = 'Nível';
L['Load'] = 'Carregar';
L['Loaded binding preset %s.'] = 'Predefinição de ligação %s carregada.';
L['Loadout'] = 'Loadout';
L['Looks like a regular action bar, but shows the button combination rather than the action slot.'] = 'Parece uma barra de ação normal, mas mostra a combinação de botões em vez do slot de ação.';
L['Low'] = 'Baixo';
L['Lua pattern to match words for dictionary lookups.'] = 'Padrão Lua para corresponder palavras para pesquisas de dicionário.';
L['M1 is Shift, M2 is Ctrl, M3 is Alt. M2M1 is both held, M1M1 is the doubled bar.'] = 'M1 é Shift, M2 é Ctrl, M3 é Alt. M2M1 são ambos pressionados, M1M1 é a barra dupla.';
L['Macro condition to automatically load a binding preset by name when the condition applies.'] = 'Condição de macro para carregar automaticamente uma predefinição de ligação pelo nome quando a condição se aplica.';
L['Macro condition to evaluate action bar page.'] = 'Condição de macro para avaliar a página da barra de ação.';
L['Macro condition to override the strafe angle threshold for combat.'] = 'Condição de macro para substituir o limite de ângulo de movimento lateral para combate.';
L['Macro condition to override the strafe angle threshold for travel.'] = 'Condição de macro para substituir o limite de ângulo de movimento lateral para viagem.';
L['Macro Text'] = 'Texto da macro';
L['Main Button Border Style'] = 'Estilo da borda do botão principal';
L['Maintain offset relative to scale.'] = 'Manter deslocamento relativo à escala.';
L['Make sure your choice does not conflict with your bindings.'] = 'Certifique-se de que sua escolha não entra em conflito com suas ligações.';
L['Make this preset the default layout for all new characters.'] = 'Tornar esta predefinição o layout padrão para todos os novos personagens.';
L['Marks your hidden center cursor position at all times.'] = 'Marca a todo momento a posição do seu cursor central oculto.';
L['Match appropriate soft target to locked target.'] = 'Combinar alvo flexível apropriado ao alvo fixo.';
L['Max Pitch'] = 'Inclinação máx.';
L['Max time for a touch to register a tap/click, in milliseconds.'] = 'Tempo máximo para um toque registrar um toque/clique, em milissegundos.';
L['Max Yaw'] = 'Guinada máx.';
L['Maximum Pitch adjust for the camera "look" feature.'] = 'Ajuste máximo de inclinação para a função «olhar» da câmera.';
L['Maximum Yaw adjust for the camera "look" feature.'] = 'Ajuste máximo de guinada para a função «olhar» da câmera.';
L['Medium'] = 'Médio';
L['Menu'] = 'Menu';
L['Menu buttons to display on the toolbar.'] = 'Botões de menu para exibir na barra de ferramentas.';
L['Menus'] = 'Menus';
L['Micro Menu'] = 'Micromenu';
L['Milliseconds a tooltip stays up before it fades.'] = 'Milissegundos que uma dica de ferramenta fica visível antes de esmaecer.';
L['Modifications'] = 'Modificações';
L['Modifier'] = 'Modificador';
L['Modifier 1: Shift'] = 'Modificador 1: Shift';
L['Modifier 2: Ctrl'] = 'Modificador 2: Ctrl';
L['Modifier 3: Alt'] = 'Modificador 3: Alt';
L['Modifier Order'] = 'Ordem dos modificadores';
L['Modifier Tap Window'] = 'Janela de toque do modificador';
L['Modifiers'] = 'Modificadores';
L['Modules'] = 'Módulos';
L['Mouseover Cast'] = 'Lançamento por mouseover';
L['Move'] = 'Mover';
L['Move Down'] = 'Mover para baixo';
L['Move Left'] = 'Mover para a esquerda';
L['Move one of the sticks.'] = 'Mova um dos sticks.';
L['Move Right'] = 'Mover para a direita';
L['Move the frame with the sticks or the mouse. Confirm to save, cancel to restore.'] = 'Mova o quadro com os sticks ou o mouse. Confirme para salvar, cancele para restaurar.';
L['Move Up'] = 'Mover para cima';
L['Movement'] = 'Movimento';
L['Movement Deadzone'] = 'Zona morta de movimento';
L['Movement is analog, translated from your movement stick angle.'] = 'O movimento é analógico, traduzido do ângulo do seu stick de movimento.';
L['Movement X Axis'] = 'Eixo X de movimento';
L['Movement Y Axis'] = 'Eixo Y de movimento';
L['Name Plate Tooltip Delay'] = 'Atraso da dica de ferramenta em placa de nome';
L['Navigate the interface with the gamepad using a virtual cursor.'] = 'Navegue pela interface com o controle usando um cursor virtual.';
L['Needs to be long enough to press and release the button.'] = 'Precisa ser longo o suficiente para pressionar e soltar o botão.';
L['Nested Rings'] = 'Menus radiais aninhados';
L['Next Word'] = 'Próxima palavra';
L['No axis input detected yet.'] = 'Nenhuma entrada de eixo detectada ainda.';
L['No binding preset named %s exists.'] = 'Não existe nenhuma predefinição de ligação chamada %s.';
L['No button input detected yet.'] = 'Nenhuma entrada de botão detectada ainda.';
L['No buttons were detected during the test.'] = 'Nenhum botão foi detectado durante o teste.';
L['No sensors were detected.'] = 'Nenhum sensor foi detectado.';
L['No spare bags in inventory.'] = 'Nenhuma bolsa sobressalente no inventário.';
L['Normal background color of pie slices.'] = 'Cor de fundo normal das fatias da pizza.';
L['Normal Color'] = 'Cor normal';
L['Notch'] = 'Entalhe';
L['Nudge Modifier'] = 'Modificador de empurrão';
L['Number of buttons in the page.'] = 'Número de botões na página.';
L['Number of buttons per row or column.'] = 'Número de botões por linha ou coluna.';
L['Numbers + Pct'] = 'Números + Pct';
L['Offset'] = 'Deslocamento';
L['Offset of pointer arrow, from the selected node center, in pixels.'] = 'Deslocamento da seta do ponteiro, a partir do centro do nó selecionado, em pixels.';
L['Offset X'] = 'Deslocamento X';
L['Offset Y'] = 'Deslocamento Y';
L['Offsets the camera horizontally from your character, for a more cinematic view.'] = 'Desloca a câmera horizontalmente do seu personagem, para uma visão mais cinematográfica.';
L['Only open the unit menu when interacting with friendly players.'] = 'Abrir o menu de unidade apenas ao interagir com jogadores amigáveis.';
L['Only recommended for super users.'] = 'Recomendado apenas para super usuários.';
L['Only use taps for cursor clicks, do not use tap presses.'] = 'Usar apenas toques para cliques do cursor, não usar pressões de toque.';
L['Opacity'] = 'Opacidade';
L['Opacity of inactive hotkey prompts on unit frames after targeting.'] = 'Opacidade dos avisos inativos de tecla rápida nos quadros de unidade após a seleção do alvo.';
L['Open'] = 'Abertura';
L['Open Designer'] = 'Abrir Designer';
L['Open Main Config'] = 'Abrir Configuração principal';
L['Open the configuration menu for the action bar.'] = 'Abrir o menu de configuração da barra de ação.';
L['Open the main configuration window.'] = 'Abrir a janela de configuração principal.';
L['Open the main edit mode window.'] = 'Abrir a janela principal do modo de edição.';
L['Open the unit menu for the target unit.'] = 'Abrir o menu de unidade para a unidade alvo.';
L['Open unit menu when interacting with other players.'] = 'Abrir o menu de unidade ao interagir com outros jogadores.';
L['Optimize Algorithm'] = 'Otimizar algoritmo';
L['or'] = 'ou';
L['Orientation'] = 'Orientação';
L['Orientation of the page.'] = 'Orientação da página.';
L['Orthodox'] = 'Ortodoxo';
L['Out of Combat'] = 'Fora de combate';
L['Out of Mana Color'] = 'Cor de falta de mana';
L['Out of Range Color'] = 'Cor fora de alcance';
L['Outcome'] = 'Resultado';
L['Over Shoulder'] = 'Sobre o ombro';
L['Override'] = 'Substituir';
L['Override Class File'] = 'Arquivo de classe de substituição';
L['Override class theme for interface styling.'] = 'Substituir tema de classe para estilização de interface.';
L['Padding between buttons horizontally.'] = 'Preenchimento entre botões horizontalmente.';
L['Padding between buttons vertically.'] = 'Preenchimento entre botões verticalmente.';
L['Page'] = 'Página';
L['Page Condition'] = 'Condição de página';
L['Page Hotkeys'] = 'Teclas rápidas de página';
L['Page Response'] = 'Resposta de página';
L['Page |cFF00FFFF%s|r'] = 'Página |cFF00FFFF%s|r';
L['Patreon'] = 'Patreon';
L['PayPal'] = 'PayPal';
L['Percent'] = 'Porcentagem';
L['Performs an action and closes the menu.'] = 'Executa uma ação e fecha o menu.';
L['Performs an action without closing the menu.'] = 'Executa uma ação sem fechar o menu.';
L['Pet Ring'] = 'Menu radial de mascote';
L['Pet Ring Position'] = 'Posição do menu radial de mascote';
L['Pet Ring Stick'] = 'Stick do menu radial de mascote';
L['Pick a replacement bag from your inventory.'] = 'Escolha uma bolsa substituta do seu inventário.';
L['Pick up'] = 'Pegar';
L['Pickup'] = 'Coleta';
L['Pitch Axis'] = 'Eixo de inclinação';
L['Pitch-only deadzone for camera, applied before the 2D deadzone.'] = 'Zona morta apenas de inclinação para a câmera, aplicada antes da zona morta 2D.';
L['Pitches the camera upwards as you zoom out.'] = 'Inclina a câmera para cima conforme você dá zoom out.';
L['Place in slot'] = 'Colocar no slot';
L['Place on action bar'] = 'Colocar na barra de ação';
L['Play a sound when the pointer arrow reaches its destination.'] = 'Tocar um som quando a seta do ponteiro alcançar seu destino.';
L['Please provide a unique name for a new %s in %s:'] = 'Por favor, forneça um nome único para um novo %s em %s:';
L['Plural Button'] = 'Botão plural';
L['Pointer arrow rotates in the direction of travel, and portraits scale up and down on movement.'] = 'A seta do ponteiro gira na direção do movimento, e os retratos aumentam e diminuem com o movimento.';
L['Pointer arrow rotates in the direction of travel.'] = 'A seta do ponteiro gira na direção do movimento.';
L['Pointer Offset'] = 'Deslocamento do ponteiro';
L['Pointer Size'] = 'Tamanho do ponteiro';
L['Position'] = 'Posição';
L['Position of the artwork.'] = 'Posição do artwork.';
L['Position of the button cluster.'] = 'Posição do cluster de botões.';
L['Position of the button.'] = 'Posição do botão.';
L['Position of the class bar.'] = 'Posição da barra de classe.';
L['Position of the cluster bar.'] = 'Posição da barra cluster.';
L['Position of the divider.'] = 'Posição do divisor.';
L['Position of the element.'] = 'Posição do elemento.';
L['Position of the glyph.'] = 'Posição do glifo.';
L['Position of the group.'] = 'Posição do grupo.';
L['Position of the page.'] = 'Posição da página.';
L['Position of the pet ring.'] = 'Posição do menu radial de mascote.';
L['Position of the texture.'] = 'Posição da textura.';
L['Position of the toolbar.'] = 'Posição da barra de ferramentas.';
L['Position of the watch bar.'] = 'Posição da barra de observação.';
L['Power Level'] = 'Nível da bateria';
L['Preferred size of radial menus, in pixels.'] = 'Tamanho preferido dos menus radiais, em pixels.';
L['Preset Load Condition'] = 'Condição de carregamento de predefinição';
L['Presets'] = 'Predefinições';
L['Press a ring binding to place a cursor item into the bound ring.'] = 'Pressione um atalho de menu radial para colocar um item do cursor no menu radial vinculado.';
L['Press and Hold'] = 'Pressionar e segurar';
L['Press your gamepad buttons to test them.'] = 'Pressione os botões do seu controle para testá-los.';
L['Pressing Ctrl then Shift is a different layer from Shift then Ctrl.'] = 'Pressionar Ctrl e depois Shift é uma camada diferente de Shift e depois Ctrl.';
L['Prevent the cursor from wrapping when navigating.'] = 'Impedir que o cursor faça loop ao navegar.';
L['Previous Word'] = 'Palavra anterior';
L['Primary accept button, to use or confirm a quick menu action.'] = 'Botão de aceitação principal, para usar ou confirmar uma ação do menu rápido.';
L['Primary Button'] = 'Botão principal';
L['Primary Stick'] = 'Stick principal';
L['Purple'] = 'Roxo';
L['Quick Menu'] = 'Menu rápido';
L['Radial Menus'] = 'Menus radiais';
L['Radial on-screen keyboard for typing with the gamepad.'] = 'Teclado radial na tela para digitar com o controle.';
L['Raid Cursor'] = 'Cursor de raide';
L['Re-apply config for the active device.'] = 'Reaplicar configuração para o dispositivo ativo.';
L['Reactivation Delay'] = 'Atraso de reativação';
L['Realm'] = 'Reino';
L['Recharge'] = 'Recarga';
L['Recommended as first choice modifier.'] = 'Recomendado como primeira escolha de modificador.';
L['Recommended as second choice modifier.'] = 'Recomendado como segunda escolha de modificador.';
L['Red'] = 'Vermelho';
L['Reduces unexpected camera movement to reduce motion sickness.'] = 'Reduz movimento inesperado da câmera para reduzir o enjoo de movimento.';
L['Regenerate Dictionary'] = 'Regenerar dicionário';
L['Regular'] = 'Normal';
L['Relative Anchor'] = 'Âncora relativa';
L['Relative anchor point of the counter text on buttons.'] = 'Ponto de âncora relativo do texto do contador nos botões.';
L['Relative anchor point of the hotkey icon on group buttons.'] = 'Ponto de âncora relativo do ícone de tecla rápida nos botões de grupo.';
L['Relative anchor point of the hotkey text on buttons.'] = 'Ponto de âncora relativo do texto da tecla rápida nos botões.';
L['Relative anchor point of the macro text on buttons.'] = 'Ponto de âncora relativo do texto da macro nos botões.';
L['Relative Rescale'] = 'Redimensionamento relativo';
L['Releasing Target Friendly (Hold) without picking a target selects the nearest friend.'] = 'Soltar Alvo amistoso (segurar) sem selecionar mira o aliado mais próximo.';
L['Releasing Target Hostile (Hold) without picking a target selects the nearest enemy.'] = 'Soltar Alvo hostil (segurar) sem selecionar mira o inimigo mais próximo.';
L['Releasing the button with the stick below this keeps the camera moving.'] = 'Soltar o botão com o direcional abaixo disso mantém a câmera em movimento.';
L['Reload'] = 'Recarregar';
L['Remaining'] = 'Restante';
L['Remove all saved settings and bindings, disable addon, and reload interface.'] = 'Remover todas as configurações e ligações salvas, desativar addon e recarregar interface.';
L['Remove all saved settings and reload interface.'] = 'Remover todas as configurações salvas e recarregar interface.';
L['Remove Button'] = 'Botão Remover';
L['Remove from %s'] = 'Remover de %s';
L['Remove the background of the interact tooltip while it sits on a name plate.'] = 'Remove o fundo da dica de ferramenta de interação enquanto ela está em uma placa de nome.';
L['Remove this set. This action cannot be undone.'] = 'Remover este conjunto. Esta ação não pode ser desfeita.';
L['Rename'] = 'Renomear';
L['Rename %s in %s:'] = 'Renomear %s em %s:';
L['Rename this element.'] = 'Renomear este elemento.';
L['Repeated Movement Delay'] = 'Atraso de movimento repetido';
L['Repeated Movement First Delay'] = 'Primeiro atraso de movimento repetido';
L['Replaces the default action bars with a layout designed for gamepad play.'] = 'Substitui as barras de ação padrão por um layout projetado para jogar com controle.';
L['Replaces the default loot frame with a custom version optimized for controller navigation.'] = 'Substitui o quadro de saque padrão por uma versão personalizada otimizada para navegação com controle.';
L['Replaces the game menu with a controller-friendly menu and a quick access ring.'] = 'Substitui o menu do jogo por um menu adaptado ao controle e um anel de acesso rápido.';
L['Request early landing from the taxi you are currently riding.'] = 'Solicitar pouso antecipado do táxi que você está cavalgando atualmente.';
L['Requires '] = 'Requer ';
L['Requires /reload to fully unhook when disabled.'] = 'Requer /reload para desconectar completamente quando desativado.';
L['Requires a touchpad with LED support.'] = 'Requer um touchpad com suporte a LED.';
L['Requires reload.'] = 'Requer recarregamento.';
L['Requires Settings > Hide Cursor on Stick Input set to None.'] = 'Requer Configurações > Ocultar cursor em entrada do stick configurado para Nenhum.';
L['Requires the mouseover cast option in the game combat settings.'] = 'Requer a opção de lançamento por mouseover nas configurações de combate do jogo.';
L['Requires Toggle Interface Cursor binding to use the cursor.'] = 'Requer a ligação Alternar cursor de interface para usar o cursor.';
L['Reset all mapping configurations and reload. (will not affect bindings)'] = 'Redefinir todas as configurações de mapeamento e recarregar. (não afetará ligações)';
L['Response to condition for custom processing.'] = 'Resposta à condição para processamento personalizado.';
L['Reticle'] = 'Retícula';
L['Reticle Position'] = 'Posição da retícula';
L['Return Button'] = 'Botão Voltar';
L['Returns to the previous menu.'] = 'Retorna ao menu anterior.';
L['Reverse Mouse Handling'] = 'Inverter gerenciamento do mouse';
L['Reverse Order'] = 'Inverter ordem';
L['Reverse the order of the buttons.'] = 'Inverter a ordem dos botões.';
L['right click'] = 'clique direito';
L['Ring Manager'] = 'Gerenciador de menus radiais';
L['Ring Scale'] = 'Escala do menu radial';
L['Ring Size'] = 'Tamanho do menu radial';
L['Rings'] = 'Menus radiais';
L['Rings (Account)'] = 'Menus radiais (conta)';
L['Rings (Character)'] = 'Menus radiais (personagem)';
L['Rotation'] = 'Rotação';
L['Rotation of the divider.'] = 'Rotação do divisor.';
L['Run / Walk Threshold'] = 'Limite de correr/caminhar';
L['Run Tests'] = 'Executar testes';
L['Save as default'] = 'Salvar como padrão';
L['Save preset from %s:'] = 'Salvar predefinição de %s:';
L['Save your current loadout to the preset list.'] = 'Salvar seu loadout atual na lista de predefinições.';
L['Scale'] = 'Escala';
L['Scale of all radial menus, relative to UI scale.'] = 'Escala de todos os menus radiais, relativa à escala da interface.';
L['Scale of most ConsolePort frames, relative to UI scale.'] = 'Escala da maioria dos quadros ConsolePort, relativa à escala da interface.';
L['Scale of the cursor.'] = 'Escala do cursor.';
L['Scale of the game menu and radial companion.'] = 'Escala do menu do jogo e companheiro radial.';
L['Scale of the keyboard.'] = 'Escala do teclado.';
L['Scale of the pet ring.'] = 'Escala do menu radial de mascote.';
L['Scale of the toolbar menu when opened by the notch.'] = 'Escala do menu da barra de ferramentas quando aberto pelo entalhe.';
L['Screen position of the ring.'] = 'Posição do menu radial na tela.';
L['Secondary accept button, to use or confirm a quick menu action.'] = 'Botão de aceitação secundário, para usar ou confirmar uma ação do menu rápido.';
L['Seconds a unit must stay picked before its tooltip shows on the name plate.'] = 'Segundos que uma unidade precisa ficar selecionada antes de sua dica de ferramenta aparecer na placa de nome.';
L['Select a device from the list to continue.'] = 'Selecione um dispositivo da lista para continuar.';
L['Select a slot to bind %s and place this action.'] = 'Selecione um slot para vincular %s e colocar esta ação.';
L['Select a slot to place this action.'] = 'Selecione um slot para colocar esta ação.';
L['Select the device you want to configure.'] = 'Selecione o dispositivo que quer configurar.';
L['Select the device you want to use.'] = 'Selecione o dispositivo que quer usar.';
L['Selecting an item on a ring will stick until another item is chosen.'] = 'Selecionar um item em um menu radial fica fixo até que outro item seja escolhido.';
L['Sell'] = 'Vender';
L['Sensors'] = 'Sensores';
L['Set %d |cFF757575(%s)|r'] = 'Conjunto %d |cFF757575(%s)|r';
L['Set binding'] = 'Definir ligação';
L['Sets if range should be a hard cutoff, even for something you can interact with.'] = 'Define se o alcance deve ser um corte fixo, mesmo para algo com o qual você pode interagir.';
L['Share Across Characters'] = 'Compartilhar entre personagens';
L['Share them'] = 'Compartilhá-los';
L['shared by all characters'] = 'compartilhados por todos os personagens';
L['Shift-click to Edit Binding'] = 'Shift+clique para editar ligação';
L['Shift-right-click to Clear Binding'] = 'Shift+clique direito para limpar ligação';
L['Show a color tint on the toolbar.'] = 'Mostrar uma matiz colorida na barra de ferramentas.';
L['Show Ability Briefings'] = 'Mostrar briefings de habilidade';
L['Show Action Bar Grid on Spell Pickup'] = 'Mostrar grade da barra de ação ao pegar magia';
L['Show active buffs in the quick menu.'] = 'Mostrar buffs ativos no menu rápido.';
L['Show active debuffs in the quick menu.'] = 'Mostrar debuffs ativos no menu rápido.';
L['Show Aim Indicator'] = 'Mostrar indicador de mira';
L['Show Aiming Tooltip'] = 'Mostrar dica de ferramenta ao mirar';
L['Show All Action Bars'] = 'Mostrar todas as barras de ação';
L['Show all enabled combinations in the cluster at all times.'] = 'Mostrar todas as combinações ativadas no cluster o tempo todo.';
L['Show bonus bar configuration for characters without stances.'] = 'Mostrar configuração da barra bônus para personagens sem poses.';
L['Show connected devices.'] = 'Mostrar dispositivos conectados.';
L['Show Default Button'] = 'Mostrar botão padrão';
L['Show Enemy Nameplate'] = 'Mostrar placa de nome inimiga';
L['Show Enemy Target Icon'] = 'Mostrar ícone de alvo inimigo';
L['Show Enemy Tooltip'] = 'Mostrar dica de ferramenta inimiga';
L['Show Flyout Buttons'] = 'Mostrar botões pop-out';
L['Show Flyouts'] = 'Mostrar pop-outs';
L['Show Friendly Nameplate'] = 'Mostrar placa de nome amigável';
L['Show Friendly Target Icon'] = 'Mostrar ícone de alvo amigável';
L['Show Friendly Tooltip'] = 'Mostrar dica de ferramenta amigável';
L['Show Gauge'] = 'Mostrar medidor';
L['Show Grid'] = 'Mostrar grade';
L['Show group loot rolls in the quick menu, allowing you to roll on items using gamepad buttons while in combat.'] = 'Mostrar rolagens de saque em grupo no menu rápido, permitindo rolar dados em itens usando botões de controle em combate.';
L['Show Hard Target Tooltip'] = 'Mostrar dica de ferramenta do alvo fixo';
L['Show help for command(s).'] = 'Mostrar ajuda para comando(s).';
L['Show Hotkeys'] = 'Mostrar teclas rápidas';
L['Show icon above the current enemy soft target.'] = 'Mostrar ícone acima do alvo flexível inimigo atual.';
L['Show icon above the current friendly soft target.'] = 'Mostrar ícone acima do alvo flexível amigável atual.';
L['Show icon above the current interactable object.'] = 'Mostrar ícone acima do objeto interativo atual.';
L['Show icon above the current interactable target.'] = 'Mostrar ícone acima do alvo interativo atual.';
L['Show Interact Tooltip'] = 'Mostrar dica de ferramenta de interação';
L['Show item type in the quick menu.'] = 'Mostrar tipo de item no menu rápido.';
L['Show Main Icons'] = 'Mostrar ícones principais';
L['Show Modifier Icons'] = 'Mostrar ícones de modificador';
L['Show numerical cooldown text on buttons.'] = 'Mostrar texto numérico de tempo de recarga nos botões.';
L['Show Object Icon'] = 'Mostrar ícone de objeto';
L['Show on Name Plates'] = 'Mostrar em placas de nome';
L['Show pet action bar in the quick menu.'] = 'Mostrar barra de ação do mascote no menu rápido.';
L['Show ping commands in the quick menu.'] = 'Mostrar comandos de ping no menu rápido.';
L['Show Portrait'] = 'Mostrar retrato';
L['Show portrait for the current unit, with health percentage and applicable spell casts.'] = 'Mostrar retrato para a unidade atual, com porcentagem de vida e conjurações aplicáveis.';
L['Show Reticle'] = 'Mostrar retícula';
L['Show Reticle Tooltip'] = 'Mostrar dica de ferramenta da retícula';
L['Show Status Text'] = 'Mostrar texto de status';
L['Show Swing Timer'] = 'Mostrar temporizador de golpe';
L['Show Target Icon'] = 'Mostrar ícone de alvo';
L['Show the default mouse action button.'] = 'Mostrar o botão de ação de mouse padrão.';
L['Show the empty buttons in the page.'] = 'Mostrar os botões vazios na página.';
L['Show the flyout of small buttons for the button cluster.'] = 'Mostrar o pop-out de pequenos botões para o cluster de botões.';
L['Show the hotkeys on the buttons.'] = 'Mostrar as teclas rápidas nos botões.';
L['Show the icons for main buttons.'] = 'Mostrar os ícones para botões principais.';
L['Show the icons for modifier buttons.'] = 'Mostrar os ícones para botões modificadores.';
L['Show the notch at all times instead of on mouse over.'] = 'Mostrar o entalhe sempre, em vez de apenas ao passar o mouse.';
L['Show the pet power and health status.'] = 'Mostrar o status de poder e vida do mascote.';
L['Show the pet ring when in a vehicle.'] = 'Mostrar o menu radial do mascote quando em um veículo.';
L['Show the tooltip of each unit picked while holding a hold-to-target binding.'] = 'Mostra a dica de ferramenta de cada unidade escolhida ao segurar uma atribuição de mira.';
L['Show the tooltip of the interactable you are facing.'] = 'Mostra a dica de ferramenta do objeto interativo à sua frente.';
L['Show the tooltip of the unit under the reticle while the cursor is hidden or centered.'] = 'Mostra a dica de ferramenta da unidade sob a retícula enquanto o cursor está oculto ou centralizado.';
L['Show the tooltip of your enemy soft target.'] = 'Mostra a dica de ferramenta do seu alvo flexível inimigo.';
L['Show the tooltip of your friendly soft target.'] = 'Mostra a dica de ferramenta do seu alvo flexível aliado.';
L['Show the watch bars at the bottom of the toolbar.'] = 'Mostrar as barras de observação na parte inferior da barra de ferramentas.';
L['Show tooltips on buttons when moused over.'] = 'Mostrar dicas de ferramenta nos botões quando o mouse passa sobre eles.';
L['Show Type Icon'] = 'Mostrar ícone de tipo';
L['Show whichever layer is currently active, instead of a fixed combination.'] = 'Mostra a camada ativa no momento, em vez de uma combinação fixa.';
L['Showing it again requires a reload.'] = 'Mostrá-la novamente requer uma recarga.';
L['Shows the buttons that make up a modifier combination.'] = 'Mostra os botões que compõem uma combinação de modificadores.';
L['Sit'] = 'Sentar';
L['Size'] = 'Tamanho';
L['Size of each button icon.'] = 'Tamanho de cada ícone de botão.';
L['Size of pointer arrow, in pixels.'] = 'Tamanho da seta do ponteiro, em pixels.';
L['Size of the button cluster.'] = 'Tamanho do cluster de botões.';
L['Size of the hotkey icon on group buttons.'] = 'Tamanho do ícone de tecla rápida nos botões de grupo.';
L['Size of the reticle dot, in scaled pixel units.'] = 'Tamanho do ponto da retícula, em pixels escalonados.';
L['Size of the texture.'] = 'Tamanho da textura.';
L['Size of unit hotkeys, in pixels.'] = 'Tamanho das teclas rápidas de unidade, em pixels.';
L['Slots'] = 'Espaços';
L['Space'] = 'Espaço';
L['Space between icons.'] = 'Espaço entre os ícones.';
L['Spacing'] = 'Espaçamento';
L['Speed of cursor when it starts moving.'] = 'Velocidade do cursor quando começa a se mover.';
L['Split stack'] = 'Dividir pilha';
L['Start moving the configuration window.'] = 'Começar a mover a janela de configuração.';
L['Starting point of the page.'] = 'Ponto de partida da página.';
L['Status Bar'] = 'Barra de status';
L['Stick to use for main radial actions.'] = 'Stick para usar nas ações radiais principais.';
L['Stick to use for the pet ring. Default follows the radial menu primary stick.'] = 'Stick a usar para o menu radial de mascote. O padrão segue o stick principal dos menus radiais.';
L['Stick to use for this ring. Default follows the radial menu primary stick.'] = 'Stick a usar para este menu radial. O padrão segue o stick principal dos menus radiais.';
L['Sticky Color'] = 'Cor fixa';
L['Sticky Selection'] = 'Seleção fixa';
L['Stop sharing them'] = 'Parar de compartilhá-los';
L['Strafe Angle (Combat)'] = 'Ângulo de movimento lateral (combate)';
L['Strafe Angle (Jump)'] = 'Ângulo de movimento lateral (salto)';
L['Strafe Angle (Travel)'] = 'Ângulo de movimento lateral (viagem)';
L['Strafe Angle Macro Condition (Combat)'] = 'Condição de macro de ângulo de movimento lateral (combate)';
L['Strafe Angle Macro Condition (Travel)'] = 'Condição de macro de ângulo de movimento lateral (viagem)';
L['Strata'] = 'Estrato';
L['Strict Modifier Bindings'] = 'Atalhos de modificador estritos';
L['Stride'] = 'Passo';
L['Style'] = 'Estilo';
L['Style of the border around main buttons.'] = 'Estilo da borda em torno dos botões principais.';
L['Support on Patreon'] = 'Apoiar no Patreon';
L['Swap Bag'] = 'Trocar bolsa';
L['Swap to a specified action bar layout.'] = 'Trocar para um layout especificado de barra de ação.';
L['Swipe Color'] = 'Cor de varredura';
L['Switch Button'] = 'Botão Trocar';
L['Switch the action bar layout to %s? Your current layout will be replaced.'] = 'Mudar o layout da barra de ação para %s? Seu layout atual será substituído.';
L['Switches between the main menu and the radial companion.'] = 'Alterna entre o menu principal e o companheiro radial.';
L['Synchronize Bindings'] = 'Sincronizar ligações';
L['Synchronize Config'] = 'Sincronizar configuração';
L['Tab Target Friendly on Release'] = 'Alvo por tab amistoso ao soltar';
L['Tab Target Hostile on Release'] = 'Alvo por tab hostil ao soltar';
L['Take ownership of, and move the bag slots to the toolbar.'] = 'Assumir os espaços de bolsas e movê-los para a barra de ferramentas.';
L['Take ownership of, and move the micro menu buttons to the toolbar.'] = 'Assumir a propriedade e mover os botões do micromenu para a barra de ferramentas.';
L['Tank'] = 'Tanque';
L['Tap to Latch'] = 'Tocar para travar';
L['Tap to Latch and Doubled Bar'] = 'Tocar para travar e barra dupla';
L['Tapping a modifier latches it until tapped again. Holding always overrides.'] = 'Tocar em um modificador o trava até tocar novamente. Manter pressionado sempre tem prioridade.';
L['Taps for cursor clicks are right clicks instead of left.'] = 'Os toques para cliques do cursor são cliques direitos em vez de esquerdos.';
L['Target'] = 'Alvo';
L['Target Any Tab Targeting'] = 'Alvo por tab com qualquer alvo';
L['Target enemies automatically by looking at them.'] = 'Mirar inimigos automaticamente olhando para eles.';
L['Target friends automatically by looking at them.'] = 'Mirar amigos automaticamente olhando para eles.';
L['Target Match Lock'] = 'Bloqueio de correspondência de alvo';
L['Target Range'] = 'Alcance do alvo';
L['Target Range Hard Cutoff'] = 'Corte fixo do alcance do alvo';
L['Target Ring'] = 'Menu radial de alvo';
L['Targeting Button Deadzone'] = 'Botão de seleção: zona morta';
L['Targeting Button Pullback'] = 'Botão de seleção: recuo';
L['Targeting Mode'] = 'Modo de mira';
L['Targeting tools: raid cursor, unit hotkeys and the target ring.'] = 'Ferramentas de seleção de alvo: cursor de raide, teclas de atalho de unidade e o anel de alvos.';
L['Test Device'] = 'Testar dispositivo';
L['Texture'] = 'Textura';
L['The analog input for forward/back movement.'] = 'A entrada analógica para movimento para frente/trás.';
L['The analog input for left/right Camera Yaw "look" feature.'] = 'A entrada analógica para a função «olhar» de guinada da câmera esquerda/direita.';
L['The analog input for left/right Camera Yaw.'] = 'A entrada analógica para guinada da câmera esquerda/direita.';
L['The analog input for left/right movement.'] = 'A entrada analógica para movimento esquerda/direita.';
L['The analog input for up/down Camera Pitch "look" feature.'] = 'A entrada analógica para a função «olhar» de inclinação da câmera cima/baixo.';
L['The analog input for up/down Camera Pitch.'] = 'A entrada analógica para inclinação da câmera cima/baixo.';
L['The configuration is accessible by the chat command %s or from the game menu.'] = 'A configuração é acessível pelo comando de chat %s ou pelo menu do jogo.';
L['The game drops the modifier from a combination that has no binding and fires the unmodified button instead. This holds those combinations empty, so a held modifier always swaps the binding set.'] = 'O jogo remove o modificador de uma combinação sem atalho e aciona o botão sem modificador no lugar. Esta opção mantém essas combinações vazias, para que um modificador segurado sempre troque o conjunto de atalhos.';
L['The micro menu with shortcuts and bag slots, opened by a notch or by mouse over.'] = 'O micromenu com atalhos e slots de bolsas, aberto por um entalhe ou ao passar o mouse.';
L['The modifier can be used to nudge the cursor position with the directional pad.'] = 'O modificador pode ser usado para empurrar a posição do cursor com o direcional.';
L['The modifier can be used to scroll together with the directional pad.'] = 'O modificador pode ser usado para rolar junto com o direcional.';
L['The notch that opens the toolbar.'] = 'O entalhe que abre a barra de ferramentas.';
L['The quick menu binding can be used to close the menu as well.'] = 'A ligação do menu rápido também pode ser usada para fechar o menu.';
L["The Reticle style shows the game's own swing timer instead."] = 'O estilo Retícula mostra o temporizador de golpe do próprio jogo em vez disso.';
L['The time it takes to transition from idle camera control to auto-adjustment (FOAS).'] = 'O tempo que leva para passar do controle de câmera ocioso para o ajuste automático (FOAS).';
L['Thickness'] = 'Espessura';
L['Thickness in scaled pixel units.'] = 'Espessura em unidades de pixel escalonadas.';
L['Thickness of the divider.'] = 'Espessura do divisor.';
L['This button is necessary to use or sell an item directly from your bags.'] = 'Este botão é necessário para usar ou vender um item diretamente das suas mochilas.';
L['This character'] = 'Este personagem';
L['This feature is only available in Classic.'] = 'Este recurso está disponível apenas no Classic.';
L['This only affects gamepad bindings.'] = 'Isto afeta apenas as ligações de controle.';
L['This will not affect your bindings, interface settings or system-wide settings.'] = 'Isto não afetará suas ligações, configurações de interface ou configurações do sistema.';
L['This will not work with Xbox controllers connected via bluetooth. The Xbox Adapter is required.'] = 'Isto não funcionará com controles Xbox conectados via bluetooth. O adaptador Xbox é necessário.';
L['Time in milliseconds for the opacity to change from one state to another.'] = 'Tempo em milissegundos para a opacidade mudar de um estado para outro.';
L['Time in seconds to automatically hide centered cursor.'] = 'Tempo em segundos para ocultar automaticamente o cursor centralizado.';
L['Time in seconds to enable free cursor.'] = 'Tempo em segundos para ativar o cursor livre.';
L['Time to clear focus after intercepting stick input, in seconds.'] = 'Tempo para limpar foco após interceptar entrada do stick, em segundos.';
L['Timeframe to catch a binding in the configuration, in seconds.'] = 'Janela de tempo para capturar uma ligação na configuração, em segundos.';
L['Timeframe to toggle the mouse cursor when double-tapping a selected modifier.'] = 'Janela de tempo para alternar o cursor do mouse ao tocar duplo em um modificador selecionado.';
L['Timeout clears focus after a set time, deadzone clears focus when stick input is neutral.'] = 'O tempo limite limpa o foco após um tempo definido, a zona morta limpa o foco quando a entrada do stick é neutra.';
L['Tint Color'] = 'Cor de matiz';
L['Toggle visibility of all modifier flyouts for cluster action bars.'] = 'Alternar visibilidade de todos os pop-outs de modificador para barras de ação cluster.';
L['Toggle visibility of all modifier flyouts.'] = 'Alternar visibilidade de todos os pop-outs de modificador.';
L['Toolbar'] = 'Barra de ferramentas';
L['Tooltip'] = 'Dica de ferramenta';
L['Tooltip Duration'] = 'Duração da dica de ferramenta';
L['Tooltips'] = 'Dicas de ferramenta';
L['Top Bar Text Format'] = 'Formato do texto da barra superior';
L['Top Bar Text Visibility'] = 'Visibilidade do texto da barra superior';
L['Top speed of cursor movement.'] = 'Velocidade máxima do movimento do cursor.';
L['Touch Tap Buttons'] = 'Botões de toque tátil';
L['Touch Tap Exclusive Click'] = 'Clique exclusivo de toque tátil';
L['Touch Tap Max Time'] = 'Tempo máximo de toque tátil';
L['Touch Tap Right Click'] = 'Clique direito de toque tátil';
L['Touchpad'] = 'Touchpad';
L['Transition'] = 'Transição';
L['Transition time for opacity changes.'] = 'Tempo de transição para mudanças de opacidade.';
L['Travel Time'] = 'Tempo de viagem';
L['Trigger button actions on press instead of release.'] = 'Acionar ações de botão ao pressionar em vez de soltar.';
L['Triggers'] = 'Gatilhos';
L['Turn Character With Camera'] = 'Virar personagem com a câmera';
L['Turn your character facing when you turn your camera angle.'] = 'Vira a direção em que seu personagem está olhando quando você vira o ângulo da câmera.';
L['Type of LED color to use for the touchpad.'] = 'Tipo de cor LED para usar no touchpad.';
L['Types are PlayStation, Xbox, or Generic.'] = 'Os tipos são PlayStation, Xbox ou Genérico.';
L['Unit Hotkeys'] = 'Teclas rápidas de unidade';
L['Unit Pool'] = 'Pool de unidades';
L['Unit Targeting'] = 'Seleção de unidades';
L['Unit Tooltips on Name Plate'] = 'Dicas de ferramenta de unidade em placa de nome';
L['Units to watch, as lists of unit tokens selected by macro conditions. Use [] for the unconditional fallback.'] = 'Unidades a observar, como listas de tokens selecionadas por condições de macro. Use [] como alternativa incondicional.';
L['Unknown device selected.'] = 'Dispositivo desconhecido selecionado.';
L['Unlimited Navigation'] = 'Navegação ilimitada';
L['Unmapped keyboard key(s) detected:'] = 'Tecla(s) de teclado não mapeada(s) detectada(s):';
L['Use a targeting binding to turn a soft target into a hard target.'] = 'Usar uma ligação de seleção de alvo para transformar um alvo flexível em alvo fixo.';
L['Use character specific addon settings for this character.'] = 'Usar configurações de addon específicas do personagem para este personagem.';
L['Use Custom Button Set'] = 'Usar conjunto de botões personalizado';
L['Use Custom Loot Frame'] = 'Usar quadro de saque personalizado';
L['Use Default Hotkey Icons'] = 'Usar ícones de tecla rápida padrão';
L['Use Focus Mode'] = 'Usar modo foco';
L['Use Global Loot Tooltip'] = 'Usar dica de ferramenta de saque global';
L['Use Hardware Mouse Cursor'] = 'Usar cursor de mouse de hardware';
L['Use Instant Mode'] = 'Usar modo instantâneo';
L['Use On Demand'] = 'Usar sob demanda';
L['Use optimized pathfinding algorithm for cursor movement.'] = 'Usar algoritmo otimizado de busca de caminho para o movimento do cursor.';
L['Use press and hold to navigate and use rings. Press, point, release.'] = 'Use pressionar e segurar para navegar e usar menus radiais. Pressione, aponte, solte.';
L['Use Static Mode'] = 'Usar modo estático';
L['Use the hardware cursor provided by the operating system.'] = 'Usar o cursor de hardware fornecido pelo sistema operacional.';
L['Use together with [@cursor] macros to place reticle spells in a single click.'] = 'Use junto com macros [@cursor] para colocar magias com mira em um único clique.';
L['Used for interacting with the world, at a center-fixed position.'] = 'Usado para interagir com o mundo, em uma posição fixa central.';
L['Used when Press and Hold is disabled, and in nested rings.'] = 'Usado quando Pressionar e Segurar está desativado e em anéis aninhados.';
L['Uses global tint color when transparent.'] = 'Usa a cor de matiz global quando transparente.';
L['Uses the default hotkey icons instead of the custom icons provided by ConsolePort.'] = 'Usa os ícones de tecla rápida padrão em vez dos ícones personalizados fornecidos pelo ConsolePort.';
L['Utility rings for spells, items and macros, selected with the radial stick.'] = 'Anéis utilitários para feitiços, itens e macros, selecionados com o direcional radial.';
L['Valid Action Deadzone'] = 'Zona morta de ação válida';
L['Value below two may appear interlaced or not at all.'] = 'Um valor abaixo de dois pode aparecer entrelaçado ou não aparecer.';
L['Vertical Offset'] = 'Deslocamento vertical';
L['Vertical offset from anchor point.'] = 'Deslocamento vertical do ponto de âncora.';
L['Vertical offset of the counter text on buttons.'] = 'Deslocamento vertical do texto do contador nos botões.';
L['Vertical offset of the hotkey icon on group buttons.'] = 'Deslocamento vertical do ícone de tecla rápida nos botões de grupo.';
L['Vertical offset of the hotkey prompt position, in pixels.'] = 'Deslocamento vertical da posição do aviso de tecla rápida, em pixels.';
L['Vertical offset of the hotkey text on buttons.'] = 'Deslocamento vertical do texto da tecla rápida nos botões.';
L['Vertical offset of the macro text on buttons.'] = 'Deslocamento vertical do texto da macro nos botões.';
L['Vertical Padding'] = 'Preenchimento vertical';
L['Vertical position of the reticle, centered cursor and targeting, as fraction of screen height.'] = 'Posição vertical da retícula, do cursor centralizado e da seleção de alvo, como fração da altura da tela.';
L['Visibility'] = 'Visibilidade';
L['Visibility Condition'] = 'Condição de visibilidade';
L['Watch Bar'] = 'Barra de observação';
L['Watch Bar Backdrop Color'] = 'Cor de fundo das barras de acompanhamento';
L['Watch bars include XP, reputation, honor, artifact power, azerite, and house favor where available.'] = 'As barras de observação incluem XP, reputação, honra, poder de artefato, azerita e favor da casa quando disponível.';
L['When disabled, a button press will also act as a cursor click.'] = 'Quando desativado, uma pressão de botão também agirá como um clique do cursor.';
L['When disabled, rings can only be edited from the ConsolePort settings.'] = 'Quando desativado, os menus radiais só podem ser editados nas configurações do ConsolePort.';
L['When disabled, you will need to press the accept button to confirm a selection.'] = 'Quando desativado, você precisará pressionar o botão aceitar para confirmar uma seleção.';
L['When enabled, a tap will act as a button press.'] = 'Quando ativado, um toque agirá como uma pressão de botão.';
L['When set to both sticks, cursor only disables when both sticks are used together.'] = 'Quando definido para ambos os sticks, o cursor só desativa quando ambos os sticks são usados juntos.';
L['Whether client keybindings should be saved to the server.'] = 'Se as ligações de teclas do cliente devem ser salvas no servidor.';
L['Whether the keyboard should always be shown or only when a gamepad is active.'] = 'Se o teclado deve sempre ser mostrado ou apenas quando um controle está ativo.';
L['Whether to save character- and account-scoped variables to the server.'] = 'Se deve salvar variáveis no escopo de personagem e conta no servidor.';
L['Which button set to use for unit hotkeys.'] = 'Qual conjunto de botões usar para teclas rápidas de unidade.';
L['Which modifier to use for modified commands.'] = 'Qual modificador usar para comandos modificados.';
L['Which modifier to use for nudging the cursor.'] = 'Qual modificador usar para empurrar o cursor.';
L['Which modifier to use to toggle the mouse cursor when double-tapped.'] = 'Qual modificador usar para alternar o cursor do mouse ao tocar duplo.';
L['Which modifier to use with the movement buttons to move the cursor.'] = 'Qual modificador usar com os botões de movimento para mover o cursor.';
L['While held down, can simulate dragging by clicking on the directional pad.'] = 'Enquanto pressionado, pode simular arrastar clicando no direcional.';
L['While the condition is true, the bar shows the slots of the bar its cable is plugged into, and your bindings use those slots. Rules are checked from the top, and the first true rule wins. With no rule true, the bar shows its own slots.'] = 'Enquanto a condição for verdadeira, a barra mostra os slots da barra à qual seu cabo está conectado, e suas ligações usam esses slots. As regras são verificadas de cima para baixo, e a primeira regra verdadeira vence. Sem nenhuma regra verdadeira, a barra mostra seus próprios slots.';
L['Width'] = 'Largura';
L['Width of the artwork.'] = 'Largura do artwork.';
L['Width of the cluster bar.'] = 'Largura da barra cluster.';
L['Width of the crosshair, in scaled pixel units.'] = 'Largura da mira, em unidades de pixel escalonadas.';
L['Width of the group.'] = 'Largura do grupo.';
L['Width of the key in column units.'] = 'Largura da tecla em unidades de coluna.';
L['Width of the watch bar.'] = 'Largura da barra de observação.';
L['Wipe Dictionary'] = 'Limpar dicionário';
L['Wired'] = 'Com fio';
L['Works like a regular action bar, which displays the action slots of a specified action page.'] = 'Funciona como uma barra de ação normal, que exibe os slots de ação de uma página de ação especificada.';
L['World'] = 'Mundo';
L['World interaction helpers: quick menu, loot frame and temporary ability prompts.'] = 'Auxílios para interação com o mundo: menu rápido, janela de saque e avisos de habilidades temporárias.';
L['X Offset'] = 'Deslocamento X';
L['XP'] = 'XP';
L['XP and reputation bars with a color tint, and the class specific bars.'] = 'Barras de XP e reputação com um tom de cor, e as barras específicas da classe.';
L['XP Bar Color'] = 'Cor da barra de XP';
L['Y Offset'] = 'Deslocamento Y';
L['Yaw Axis'] = 'Eixo de guinada';
L['Yaw-only deadzone for camera, applied before the 2D deadzone.'] = 'Zona morta apenas de guinada para a câmera, aplicada antes da zona morta 2D.';
L['Your bar'] = 'Sua barra';
L['your current loadout'] = 'seu loadout atual';
---------------------------------------------------------------
-- Literal block entries
---------------------------------------------------------------
L['%s is already bound to\n%s\n\nDo you want to change it to\n%s?'] = [[%s já está ligado a
%s

Quer mudar para
%s?]];
L['+ Normal\n- Inverted'] = [[+ Normal
- Invertido]];
L['A modifier gets its own bar, which combines with nothing. With Tap to Latch, double tap to swap to it until tapped again. Without, tap then hold to use it while held.'] = [[Um modificador recebe sua própria barra, que não se combina com nada. Com Tocar para travar: toque duas vezes para trocar até tocar de novo. Sem: toque e segure para usá-la enquanto estiver pressionado.]];
L['Basic redirect cannot route macros or ambiguous spells. Use target mode or focus mode with [@focus] macros to control behavior.'] = [[O redirecionamento básico não pode rotear macros ou magias ambíguas. Use o modo alvo ou modo foco com macros [@focus] para controlar o comportamento.]];
L['Buttons emulating modifiers will instead trigger bindings when pressed and released within the time span.'] = [[Os botões emulando modificadores irão, em vez disso, acionar ligações quando pressionados e soltos dentro do intervalo de tempo.]];
L['Change how the raid cursor acquires a target. Redirect and focus modes will reroute appropriate spells without changing your target.'] = [[Altera como o cursor de raide adquire um alvo. Os modos de redirecionamento e foco redirecionarão magias apropriadas sem mudar seu alvo.]];
L['Choose whether this character, or all characters, use their own loadout and bar settings or the shared ones. Bindings and action bar contents stay per character.'] = [[Escolha se este personagem, ou todos os personagens, usam seu próprio loadout e configurações de barras ou os compartilhados. Atalhos e o conteúdo das barras de ação continuam por personagem.]];
L['Container names are resolved from the global environment. Invalid entries are ignored; if no entry resolves, UIParent is used.'] = [[Os nomes dos contêineres são resolvidos a partir do ambiente global. Entradas inválidas são ignoradas; se nenhuma entrada for resolvida, UIParent é usado.]];
L['Controls when your character transitions from strafing to facing your movement stick direction while in combat. Expressed in degrees, from looking straight forward.'] = [[Controla quando seu personagem passa do movimento lateral para virar na direção do seu stick de movimento em combate. Expresso em graus, a partir de olhar diretamente para frente.]];
L['Controls when your character transitions from strafing to facing your movement stick direction while in the air. Expressed in degrees, from looking straight forward.'] = [[Controla quando seu personagem passa do movimento lateral para virar na direção do seu stick de movimento no ar. Expresso em graus, a partir de olhar diretamente para frente.]];
L['Controls when your character transitions from strafing to facing your movement stick direction. Expressed in degrees, from looking straight forward.'] = [[Controla quando seu personagem passa do movimento lateral para virar na direção do seu stick de movimento. Expresso em graus, a partir de olhar diretamente para frente.]];
L['Descending order is canonical: M2M1 is the Ctrl and Shift modifiers held together. Other orders are distinct layers only while Modifier Order is enabled, and the same modifier twice, such as M1M1, is its doubled bar.'] = [[A ordem decrescente é a canônica: M2M1 são os modificadores Ctrl e Shift pressionados juntos. Outras ordens só são camadas distintas enquanto Ordem dos modificadores estiver ativada, e o mesmo modificador duas vezes, como M1M1, é a sua barra dupla.]];
L['Drawn on the key in place of its text. Plain text, or a texture or atlas escape sequence. A lua key keeps its label under its name.'] = [[Exibido na tecla no lugar do seu texto. Texto simples, ou uma sequência de escape de textura ou atlas. Uma tecla lua mantém seu rótulo sob seu nome.]];
L['Draws a ring around the reticle that fills over each auto attack swing. Dual wield splits it by hand. Dims while the target is out of swing range.'] = [[Desenha um anel ao redor da retícula que se preenche a cada ataque automático. Com duas armas é dividido por mão. Esmaece enquanto o alvo está fora do alcance do golpe.]];
L["Draws an arrow on the ground from your character at the camera stick's angle while a targeting button is held."] = [[Desenha uma seta no chão a partir do seu personagem no ângulo do analógico da câmera enquanto um botão de alvo é mantido pressionado.]];
L['Enable custom mouse handling, automating cursor toggling and timeout while using left and right mouse button emulation.'] = [[Ativar gerenciamento personalizado do mouse, automatizando a alternância e o tempo limite do cursor enquanto usa emulação dos botões esquerdo e direito do mouse.]];
L['Explicit only matches hard locked targets through using a targeting binding, while implicit matches targets you attack.'] = [[Explícito só corresponde a alvos fixos por meio do uso de uma ligação de seleção de alvo, enquanto implícito corresponde a alvos que você ataca.]];
L['How far the camera stick must be pushed while a targeting button is held before it picks targets instead of moving the camera.'] = [[Quanto o direcional da câmera precisa ser empurrado enquanto um botão de seleção é segurado antes de escolher alvos em vez de mover a câmera.]];
L['How far the camera stick must ease back from its furthest push before the pick is released, letting the next push select again.'] = [[Quanto o direcional da câmera precisa recuar do empurrão máximo antes de liberar a escolha, deixando o próximo empurrão selecionar de novo.]];
L['How flat the ground is drawn under the aim indicator. Lower values match a camera closer to the ground.'] = [[Quão achatado o chão sob o indicador de mira é desenhado. Valores menores correspondem a uma câmera mais próxima do chão.]];
L['Left mouse button emulation toggles center-fixed mode instead of free-roaming mode. Right mouse button emulation toggles free-roaming mode instead of center-fixed mode.'] = [[A emulação do botão esquerdo do mouse alterna o modo fixo no centro em vez do modo livre. A emulação do botão direito do mouse alterna o modo livre em vez do modo fixo no centro.]];
L['Loadout and bar settings are currently %s.\n\n%s for this character, or for all characters? All characters sets the account default, which every character follows unless it has its own choice. The interface will reload. Nothing is deleted.'] = [[O loadout e as configurações de barras estão atualmente %s.

%s para este personagem ou para todos os personagens? Todos os personagens define o padrão da conta, seguido por todo personagem que não tenha a própria escolha. A interface será recarregada. Nada é excluído.]];
L['Macro condition to enable the click override button. The default condition clicks right mouse button when there is no enemy target.'] = [[Condição de macro para ativar o botão de substituição de clique. A condição padrão clica com o botão direito quando não há alvo inimigo.]];
L['Notch: click the notch or press the binding, and the menu stays open. Hover: the menu slides out while the mouse is over the toolbar and closes shortly after it leaves, at its native size.'] = [[Entalhe: clique no entalhe ou pressione a ligação e o menu permanece aberto. Ao passar o mouse: o menu desliza para fora enquanto o mouse está sobre a barra de ferramentas e fecha logo após sair, no tamanho original.]];
L['Opacity is expressed in percentage, where 100 is fully visible and 0 is fully transparent. Values outside of the 0-100 range will be clamped.'] = [[A opacidade é expressa em porcentagem, onde 100 é totalmente visível e 0 é totalmente transparente. Valores fora da faixa 0-100 serão limitados.]];
L['Pressing Target Any (Hold) first selects the nearest enemy or friend. The reticle then adjusts the pick while held.'] = [[Ao pressionar Qualquer alvo (segurar), o inimigo ou aliado mais próximo é selecionado primeiro. A retícula então ajusta a seleção enquanto o botão é segurado.]];
L['Radial types with the sticks and face buttons. Grid is a classic keyboard: the d-pad or left stick moves between keys, up from the top row reaches word suggestions, and the cursor, mouse or gyro can point and click.'] = [[Radial digita com os analógicos e os botões frontais. Grade é um teclado clássico: o direcional ou o analógico esquerdo se move entre as teclas, subir da linha superior alcança as sugestões de palavras, e o cursor, o mouse ou o giroscópio podem apontar e clicar.]];
L['Show the tooltip of your current target whenever no aiming, interact or reticle tooltip is showing.'] = 'Mostra a dica de ferramenta do seu alvo atual enquanto nenhuma dica de ferramenta de mira, interação ou retícula estiver visível.';
L['Sticks: each stick moves its own pointer over the grid and snaps to the nearest key on release. Gyro: tilt points at a key.'] = [[Analógicos: cada analógico move seu próprio ponteiro sobre a grade e encaixa na tecla mais próxima ao soltar. Giroscópio: inclinar aponta para uma tecla.]];
L['Takes the format of...\n'] = [[Toma o formato de…
]];
L['Text the key types. Wrap a lua chunk as <Name: code> to pick from the list it returns. Label changes how the key looks, not what it types.'] = [[Texto que a tecla digita. Envolva um trecho lua como <Name: code> para escolher da lista que ele retorna. O rótulo muda a aparência da tecla, não o que ela digita.]];
L['The bindings underlying the button combinations will be unavailable while the cursor is in use.\n\nModifier can also be configured on a per button basis.'] = [[As ligações subjacentes às combinações de botões ficarão indisponíveis enquanto o cursor estiver em uso.

O modificador também pode ser configurado por botão.]];
L['Use a custom set of buttons for the game menu, otherwise the button set will be dynamically determined.'] = [[Usar um conjunto personalizado de botões para o menu do jogo, caso contrário o conjunto de botões será determinado dinamicamente.]];
L['Use a shoulder button combined with crosshair for smooth and precise interactions. The click is performed at crosshair or cursor location.'] = [[Use um botão de ombro combinado com a mira para interações suaves e precisas. O clique é executado na localização da mira ou do cursor.]];
L['Use global game tooltip for loot information, allowing other addons to add information to lootable items.'] = [[Usar dica de ferramenta global do jogo para informações de saque, permitindo que outros addons adicionem informações a itens saqueáveis.]];
L['When set to zero, always face your movement stick direction.\nWhen set to max, never face your movement stick direction.'] = [[Quando definido para zero, sempre vire na direção do seu stick de movimento.
Quando definido para máximo, nunca vire na direção do seu stick de movimento.]];
L['While disabled, cursor timeout, and toggling between free-roaming and center-fixed cursor are also disabled.'] = [[Enquanto desativado, o tempo limite do cursor e a alternância entre cursor livre e fixo central também estão desativados.]];
L['Your %s device has separate handling for Bluetooth and wired connection.\nWhich one are you using?'] = [[Seu dispositivo %s tem gerenciamento separado para conexão Bluetooth e com fio.
Qual você está usando?]];
---------------------------------------------------------------
-- Additional display strings
---------------------------------------------------------------
L['   Vendor: |cFF00FFFF%s|r, Product: |cFF00FFFF%s|r, Config: %s, Battery Level: %s'] = '   Fabricante: |cFF00FFFF%s|r, Produto: |cFF00FFFF%s|r, Configuração: %s, Nível da bateria: %s';
L['%s was added to your utility ring. Use: %s'] = '%s foi adicionado ao seu menu radial utilitário. Use: %s';
L['%s was removed from your utility ring.'] = '%s foi removido do seu menu radial utilitário.';
L['<none>'] = '<nenhum>';
L['A doubled modifier is a bar of its own and cannot be combined with others.'] = 'Um modificador duplo é uma barra própria e não pode ser combinado com outros.';
L['Action Buttons'] = 'Botões de ação';
L['Action bar settings have been reset to default.'] = 'As configurações da barra de ação foram redefinidas para o padrão.';
L['All presets are valid.'] = 'Todas as predefinições são válidas.';
L['An override bar is active, can use either vehicle UI or an unskinned override bar.'] = 'Uma barra de substituição está ativa; pode usar a interface de veículo ou uma barra de substituição sem visual próprio.';
L['An override bar is active, used when the specific scenario does not have a vehicle UI.'] = 'Uma barra de substituição está ativa, usada quando o cenário específico não tem uma interface de veículo.';
L['Arguments'] = 'Argumentos';
L['Around'] = 'Ao redor';
L['Artifact'] = 'Artefato';
L['Bar'] = 'Barra';
L['Beveled'] = 'Chanfrado';
L['Bindings are removed from the element.'] = 'As ligações são removidas do elemento.';
L['Bindings are set to the element when it is hidden.'] = 'As ligações são atribuídas ao elemento quando ele está oculto.';
L['Bindings are set to the element when it is shown.'] = 'As ligações são atribuídas ao elemento quando ele é exibido.';
L['Bindings are set to the element.'] = 'As ligações são atribuídas ao elemento.';
L['Bluetooth set to %s for %s.'] = 'Bluetooth definido como %s para %s.';
L['Button set to swap to, where n is the modifier number. Multiple modifiers can be combined.'] = 'Conjunto de botões para o qual trocar, onde n é o número do modificador. Vários modificadores podem ser combinados.';
L['Button that emulates the |cff0070ddAlt|r key. Hold this button to swap all your binding sets.'] = 'Botão que emula a tecla |cff0070ddAlt|r. Segure este botão para trocar todos os seus conjuntos de ligações.';
L['Button that emulates the |cff0070ddCtrl|r key. Hold this button to swap your binding set.'] = 'Botão que emula a tecla |cff0070ddCtrl|r. Segure este botão para trocar seu conjunto de ligações.';
L['Button that emulates the |cff0070ddShift|r key. Hold this button to swap your binding set.'] = 'Botão que emula a tecla |cff0070ddShift|r. Segure este botão para trocar seu conjunto de ligações.';
L['Button that emulates |cff0070ddLeft Click|r while controlling the mouse cursor.'] = 'Botão que emula o |cff0070ddclique esquerdo|r enquanto controla o cursor do mouse.';
L['Button that emulates |cff0070ddRight Click|r while controlling the mouse cursor.'] = 'Botão que emula o |cff0070ddclique direito|r enquanto controla o cursor do mouse.';
L['Camera'] = 'Câmera';
L['Center'] = 'Centro';
L['Changes the opacity of the element based on the condition.'] = 'Altera a opacidade do elemento com base na condição.';
L['Class'] = 'Classe';
L['Collage'] = 'Colagem';
L['Config was applied for your %s device.'] = 'A configuração foi aplicada ao seu dispositivo %s.';
L['Connected devices:'] = 'Dispositivos conectados:';
L['ConsolePort: upgrading action bar layout...'] = 'ConsolePort: atualizando o layout da barra de ação...';
L['CtrlShift'] = 'Ctrl+Shift';
L['Custom'] = 'Personalizado';
L['Deadzone'] = 'Zona morta';
L['Device test concluded.'] = 'Teste do dispositivo concluído.';
L['Disabled'] = 'Desativado';
L['DividerLeft'] = 'Divisor esquerdo';
L['DividerMid'] = 'Divisor central';
L['DividerRight'] = 'Divisor direito';
L['Double scale.'] = 'Escala dobrada.';
L['Dragonriding'] = 'Dragonaria';
L['Dynamic'] = 'Dinâmico';
L['Dynamic page number, matching the global page number.'] = 'Número de página dinâmico, correspondente ao número de página global.';
L['Either'] = 'Qualquer um';
L['Empty condition, always true.'] = 'Condição vazia, sempre verdadeira.';
L['Enabled'] = 'Ativado';
L['Expired ring %s removed from %s.'] = 'Menu radial expirado %s removido de %s.';
L['Explicit'] = 'Explícito';
L['Faction'] = 'Facção';
L['Failed to add new ring with name %s, because it already exists.'] = 'Falha ao adicionar um novo menu radial com o nome %s, pois ele já existe.';
L['Frame %s was added under %s.'] = 'O quadro %s foi adicionado em %s.';
L['Frame %s was registered to %s, but does not exist yet.'] = 'O quadro %s foi registrado em %s, mas ainda não existe.';
L['Frame %s was removed from %s.'] = 'O quadro %s foi removido de %s.';
L['Frame %s was reset.'] = 'O quadro %s foi redefinido.';
L['Frame owner %s is not eligble. Reason: %s'] = 'O dono de quadro %s não é elegível. Motivo: %s';
L['Friendly'] = 'Amigável';
L['Front'] = 'Frente';
L['Fully opaque.'] = 'Totalmente opaco.';
L['Fully transparent.'] = 'Totalmente transparente.';
L['Gamepad'] = 'Controle';
L['Global condition for the visibility of the action bar. This is shared across all action bars.'] = 'Condição global de visibilidade da barra de ação. É compartilhada por todas as barras de ação.';
L['GlyphLayer'] = 'Camada de glifo';
L['GlyphShift'] = 'Glifo Shift';
L['Group'] = 'Grupo';
L['Gyro'] = 'Giroscópio';
L['Gyro X'] = 'Giroscópio X';
L['Gyro Y'] = 'Giroscópio Y';
L['Half scale.'] = 'Metade da escala.';
L['Half visible.'] = 'Meio visível.';
L['Height condition of the texture. Accepts pairs of a macro condition and a height, or a single height.'] = 'Condição de altura da textura. Aceita pares de uma condição de macro e uma altura, ou uma única altura.';
L['Hide the action bar(s).'] = 'Ocultar a(s) barra(s) de ação.';
L['Hide the element.'] = 'Ocultar o elemento.';
L['Hold Shift + Left Click to move.'] = 'Segure Shift + clique esquerdo para mover.';
L['Hostile'] = 'Hostil';
L['Implicit'] = 'Implícito';
L['Invalid item removed from %s in slot %d.'] = 'Item inválido removido de %s no slot %d.';
L['Invalid layout data, ignoring changes.'] = 'Dados de layout inválidos, ignorando alterações.';
L['Invalid spell removed from %s in slot %d.'] = 'Magia inválida removida de %s no slot %d.';
L['Keep Character Centered'] = 'Manter personagem centralizado';
L['Keyboard command buttons were restored to your saved choices.'] = 'Os botões de comando do teclado foram restaurados para as suas escolhas salvas.';
L['Keyboard dictionary has been reset to default.'] = 'O dicionário do teclado foi redefinido para o padrão.';
L['Keyboard dictionary has been wiped.'] = 'O dicionário do teclado foi limpo.';
L['Keyboard layout has been updated.'] = 'O layout do teclado foi atualizado.';
L['Large'] = 'Grande';
L['Layout "%s" does not exist.'] = 'O layout "%s" não existe.';
L['Left Stick X'] = 'Stick esquerdo X';
L['Left Stick Y'] = 'Stick esquerdo Y';
L['Left Trigger'] = 'Gatilho esquerdo';
L['Modifier condition of the element. Accepts pairs of a macro condition and a modifier.'] = 'Condição de modificador do elemento. Aceita pares de uma condição de macro e um modificador.';
L['Module selection now lives in the AddOns list; your modules were restored there.'] = 'A seleção de módulos agora fica na lista de AddOns; seus módulos foram restaurados lá.';
L['No active config found.'] = 'Nenhuma configuração ativa encontrada.';
L['No connected devices found.'] = 'Nenhum dispositivo conectado encontrado.';
L['NoCombat'] = 'Fora de combate';
L['Nomod'] = 'Sem modificador';
L['Normal scale.'] = 'Escala normal.';
L['Off'] = 'Desligado';
L['Page number to forward to the response handler.'] = 'Número de página a encaminhar ao manipulador de resposta.';
L['Petring'] = 'Menu radial de mascote';
L['Player'] = 'Jogador';
L['Player action bar setup.'] = 'Configuração da barra de ação do jogador.';
L['Player is in a pet battle.'] = 'O jogador está em uma batalha de mascotes.';
L['Possess bar is visible, such as Mind Control or Eyes of the Beast.'] = 'A barra de possessão está visível, como em Controle Mental ou Olhos da Fera.';
L['Prefix for matching a modifier being held.'] = 'Prefixo para corresponder a um modificador pressionado.';
L['Preset %s cannot be modified.'] = 'A predefinição %s não pode ser modificada.';
L['Preset %s has been applied.'] = 'A predefinição %s foi aplicada.';
L['Preset %s has been created.'] = 'A predefinição %s foi criada.';
L['Preset %s has been deleted.'] = 'A predefinição %s foi excluída.';
L['Preset %s is not a valid layout.'] = 'A predefinição %s não é um layout válido.';
L['Preset icon cannot be empty.'] = 'O ícone da predefinição não pode ficar vazio.';
L['Preset key %s already exists.'] = 'A chave de predefinição %s já existe.';
L['Preset key cannot be empty.'] = 'A chave da predefinição não pode ficar vazia.';
L['Preset key is unchanged.'] = 'A chave da predefinição não foi alterada.';
L['Preset name cannot be empty.'] = 'O nome da predefinição não pode ficar vazio.';
L['Raid cursor scan failed due to combat lockdown. Waiting for combat to end...'] = 'A varredura do cursor de raide falhou devido ao bloqueio de combate. Aguardando o fim do combate...';
L['Redirect'] = 'Redirecionar';
L['Reduce Camera Motion'] = 'Reduzir movimento da câmera';
L['Removed bindings that cannot be used: %s'] = 'Ligações removidas por não poderem ser usadas: %s';
L['Requires |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r to control each button individually.'] = 'Requer |cff0070ddL[Button Set]|r > |cff0070ddL[Custom]|r para controlar cada botão individualmente.';
L['Resolves to the current override or vehicle page.'] = 'Resolve para a página atual de substituição ou de veículo.';
L['Right'] = 'Direita';
L['Right Stick X'] = 'Stick direito X';
L['Right Stick Y'] = 'Stick direito Y';
L['Right Trigger'] = 'Gatilho direito';
L['Rings settings have been reset to default.'] = 'As configurações dos menus radiais foram redefinidas para o padrão.';
L['Scales the element to the applicable scale.'] = 'Redimensiona o elemento para a escala aplicável.';
L['Selected page 1 (default)'] = 'Página 1 selecionada (padrão)';
L['Selected page 2'] = 'Página 2 selecionada';
L['Selected page 3'] = 'Página 3 selecionada';
L['Selected page 4'] = 'Página 4 selecionada';
L['Selected page 5'] = 'Página 5 selecionada';
L['Selected page 6'] = 'Página 6 selecionada';
L['Sends the resulting page to the response handler for post-processing.'] = 'Envia a página resultante ao manipulador de resposta para pós-processamento.';
L['Sets or unsets applicable bindings to the element.'] = 'Atribui ou remove as ligações aplicáveis ao elemento.';
L['Sets the height of the texture to the applicable value.'] = 'Define a altura da textura com o valor aplicável.';
L['Sets the resulting page to the action headers, which in turn update the action buttons.'] = 'Define a página resultante nos cabeçalhos de ação, que por sua vez atualizam os botões de ação.';
L['Sets the visibility of all action bar components based on the result of the condition.'] = 'Define a visibilidade de todos os componentes da barra de ação com base no resultado da condição.';
L['Sets the width of the texture to the applicable value.'] = 'Define a largura da textura com o valor aplicável.';
L['Settings have been reset to default.'] = 'As configurações foram redefinidas para o padrão.';
L['Shorthand for no modifiers.'] = 'Abreviação para nenhum modificador.';
L['Shorthand for the Alt modifier.'] = 'Abreviação para o modificador Alt.';
L['Shorthand for the Ctrl modifier.'] = 'Abreviação para o modificador Ctrl.';
L['Shorthand for the Shift modifier.'] = 'Abreviação para o modificador Shift.';
L['Show Buffs'] = 'Exibir bônus';
L['Show Debuffs'] = 'Exibir penalidades';
L['Show the action bar(s).'] = 'Mostrar a(s) barra(s) de ação.';
L['Show the element.'] = 'Mostrar o elemento.';
L['Shows or hides the element based on the condition.'] = 'Mostra ou oculta o elemento com base na condição.';
L['Skipped layout element %s: %s'] = 'Elemento de layout %s ignorado: %s';
L['Snap'] = 'Encaixe';
L['Stance/Form 1'] = 'Postura/Forma 1';
L['Stance/Form 2'] = 'Postura/Forma 2';
L['Stance/Form 3'] = 'Postura/Forma 3';
L['Stance/Form 4'] = 'Postura/Forma 4';
L['States'] = 'Estados';
L['Static page number to swap to.'] = 'Número de página estático para o qual trocar.';
L['Swaps the buttons to show the applicable modifier.'] = 'Troca os botões para mostrar o modificador aplicável.';
L['Tapping the same modifier twice needs the Doubled Bar option enabled.'] = 'Tocar duas vezes no mesmo modificador requer a opção Barra dupla ativada.';
L['Temporarily shapeshifted, but not forms or stances that have their own action bar.'] = 'Metamorfoseado temporariamente, exceto formas ou posturas que têm sua própria barra de ação.';
L['TextureAtlas'] = 'Textura de atlas';
L['TextureID'] = 'ID de textura';
L['TexturePath'] = 'Caminho de textura';
L['That button is reserved for %s.'] = 'Esse botão está reservado para %s.';
L['The import data contains some outdated content. It will not be imported.'] = 'Os dados de importação contêm conteúdo desatualizado. Eles não serão importados.';
L['The import data is invalid.'] = 'Os dados de importação são inválidos.';
L['The resulting page number to set on the action headers.'] = 'O número de página resultante a definir nos cabeçalhos de ação.';
L['The resulting value from the condition handler.'] = 'O valor resultante do manipulador de condição.';
L['The same modifier twice is its doubled bar, reached by double tapping it.'] = 'O mesmo modificador duas vezes é a sua barra dupla, acessada com um toque duplo nele.';
L['This action will remove all your saved settings and reload your interface.'] = 'Esta ação removerá todas as suas configurações salvas e recarregará sua interface.';
L['Those modifiers do not form a layer that can be bound.'] = 'Esses modificadores não formam uma camada que possa ser vinculada.';
L['Timeout'] = 'Tempo limite';
L['Tints the texture with the applicable color.'] = 'Tinge a textura com a cor aplicável.';
L['TouchPad X'] = 'Touchpad X';
L['TouchPad Y'] = 'Touchpad Y';
L['Unknown command |cFF00FFFF%s|r.'] = 'Comando desconhecido |cFF00FFFF%s|r.';
L['Usage: |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r'] = 'Uso: |cFFFFFFFF/consoleport|r |cFF00FFFF%s|r |cFF00FF00%s|r';
L['Validating preset %s...'] = 'Validando a predefinição %s...';
L['Value %s set at %s.'] = 'Valor %s definido em %s.';
L['Value found for %s:'] = 'Valor encontrado para %s:';
L['Value not found for %s.'] = 'Valor não encontrado para %s.';
L['Variable |cFFFFFFFF%s|r reset to default.'] = 'Variável |cFFFFFFFF%s|r redefinida para o padrão.';
L['Variable |cFFFFFFFF%s|r updated to:'] = 'Variável |cFFFFFFFF%s|r atualizada para:';
L['Vehicle'] = 'Veículo';
L['Vehicle UI is active.'] = 'A interface de veículo está ativa.';
L['VehicleL'] = 'Veículo esquerdo';
L['VehicleR'] = 'Veículo direito';
L['Vertex color condition of the texture. Accepts pairs of a macro condition and a hexadecimal color, or a single color.'] = 'Condição de cor de vértice da textura. Aceita pares de uma condição de macro e uma cor hexadecimal, ou uma única cor.';
L['Watchbar'] = 'Barra de observação';
L['Width condition of the texture. Accepts pairs of a macro condition and a width, or a single width.'] = 'Condição de largura da textura. Aceita pares de uma condição de macro e uma largura, ou uma única largura.';
L['Your gamepad configuration has changed.'] = 'A configuração do seu controle foi alterada.';
---------------------------------------------------------------
-- Additional block entries (multi-line values)
---------------------------------------------------------------
L['A simple value (number, string, boolean) to forward to the response handler where the real action page number is calculated.'] = [[Um valor simples (número, texto, booleano) a encaminhar ao manipulador de resposta, onde o número real da página de ação é calculado.]];
L['Binding override condition of the element. Accept pairs of a macro condition and an override state, or a single override state.'] = [[Condição de substituição de ligações do elemento. Aceita pares de uma condição de macro e um estado de substituição, ou um único estado de substituição.]];
L['Dynamic will use the button set that does not conflict with your |cff0070ddL[Target Unit Frames (Hold)]|r binding.'] = [[Dinâmico usará o conjunto de botões que não entra em conflito com a sua ligação |cff0070ddL[Target Unit Frames (Hold)]|r.]];
L['E.g. |cff0070dd[group:party] party1-4, player [] player|r watches your party while grouped, otherwise only yourself.'] = [[Ex.: |cff0070dd[group:party] party1-4, player [] player|r observa seu grupo enquanto você está agrupado; caso contrário, apenas você.]];
L['Error while compiling:\n%s'] = [[Erro ao compilar:
%s]];
L['Failed to load %s. Reason: %s\nPlease check your installation.'] = [[Falha ao carregar %s. Motivo: %s
Verifique sua instalação.]];
L['Failed to set binding %s to %s.\nPlease report this bug using in-game customer support.\nSteps to resolve for now:\n1. Backup bindings.\n2. Exit the game completely.\n3. Remove WTF/Account/%s/bindings-cache.wtf.\n4. Restart the game and restore bindings from backup.'] = [[Falha ao definir a ligação %s como %s.
Reporte este erro usando o suporte ao cliente dentro do jogo.
Passos para resolver por enquanto:
1. Faça backup das ligações.
2. Saia completamente do jogo.
3. Remova WTF/Account/%s/bindings-cache.wtf.
4. Reinicie o jogo e restaure as ligações do backup.]];
L['File condition of the texture. Accepts pairs of a macro condition and an atlas name or texture path, or a single atlas name or texture path.'] = [[Condição de arquivo da textura. Aceita pares de uma condição de macro e um nome de atlas ou caminho de textura, ou um único nome de atlas ou caminho de textura.]];
L['Global condition of the action bar page. Accepts pairs of a macro condition and a page number, or a single page number.'] = [[Condição global da página da barra de ação. Aceita pares de uma condição de macro e um número de página, ou um único número de página.]];
L['Global post-processing in Lua of the action bar page condition. This is shared across all action bars and systems. Restricted environment API only.'] = [[Pós-processamento global em Lua da condição de página da barra de ação. É compartilhado por todas as barras de ação e sistemas. Apenas API do ambiente restrito.]];
L['Invalid item removed from %s:\nID: %s\nLink: %s'] = [[Item inválido removido de %s:
ID: %s
Link: %s]];
L['Invalid raid cursor filter:\n%s\nThe default filter has been applied.'] = [[Filtro do cursor de raide inválido:
%s
O filtro padrão foi aplicado.]];
L['Invalid spell removed from %s:\nID: %s\nLink: %s'] = [[Magia inválida removida de %s:
ID: %s
Link: %s]];
L['Method execution failed in %s handler:\n%s'] = [[Falha na execução do método no manipulador %s:
%s]];
L['Opacity condition of the element. Accepts pairs of a macro condition and an opacity in percentage, or a single opacity value.'] = [[Condição de opacidade do elemento. Aceita pares de uma condição de macro e uma opacidade em porcentagem, ou um único valor de opacidade.]];
L['Page condition of the element. Accepts pairs of a macro condition and a page identifier, or a single page number.'] = [[Condição de página do elemento. Aceita pares de uma condição de macro e um identificador de página, ou um único número de página.]];
L['Raid cursor filter failed a test:\n%s\nThe default filter has been applied.'] = [[O filtro do cursor de raide falhou em um teste:
%s
O filtro padrão foi aplicado.]];
L['Scale condition of the element. Accepts pairs of a macro condition and a scale in percentage, or a single scale value.'] = [[Condição de escala do elemento. Aceita pares de uma condição de macro e uma escala em porcentagem, ou um único valor de escala.]];
L['Script execution failed in %s handler:\n%s'] = [[Falha na execução do script no manipulador %s:
%s]];
L['Shows the applicable atlas or texture file. A value containing a slash is a texture path, anything else is an atlas name.'] = [[Mostra o atlas ou arquivo de textura aplicável. Um valor que contém uma barra é um caminho de textura; qualquer outro é um nome de atlas.]];
L['Swaps the buttons to the applicable page, with the formula:\nslotID = (page - 1) * slots + offset + i'] = [[Troca os botões para a página aplicável, com a fórmula:
slotID = (page - 1) * slots + offset + i]];
L['Takes the format of...\n|cFF3FC7EB[condition] Preset Name; nil|r\n\nAuto-saved presets are named "Character (Specialization) Realm", using class instead of specialization on Classic.\n\nThe preset loads outside of combat when the condition applies. Character presets take precedence over device presets.'] = [[Usa o formato...
|cFF3FC7EB[condição] Nome da predefinição; nil|r

As predefinições salvas automaticamente são nomeadas "Personagem (Especialização) Reino", usando a classe em vez da especialização no Classic.

A predefinição é carregada fora de combate quando a condição se aplica. Predefinições de personagem têm precedência sobre predefinições de dispositivo.]];
L['Takes the format of...\n|cff0070dd[condition] angle; nil|r\n...where each condition/angle is separated by a semicolon, and "nil" clears the override.'] = [[Usa o formato...
|cff0070dd[condição] ângulo; nil|r
...onde cada condição/ângulo é separado por ponto e vírgula, e "nil" limpa a substituição.]];
L['Takes the format of...\n|cff0070dd[condition] bindingID; nil|r\n...where each condition/binding is separated by a semicolon, and "nil" clears the override.'] = [[Usa o formato...
|cff0070dd[condição] bindingID; nil|r
...onde cada condição/ligação é separada por ponto e vírgula, e "nil" limpa a substituição.]];
L['Visibility condition of the element. Accepts pairs of a macro condition and a visibility state, or a single visibility state.'] = [[Condição de visibilidade do elemento. Aceita pares de uma condição de macro e um estado de visibilidade, ou um único estado de visibilidade.]];
L['|cff0070ddL[Aim With Reticle]|r targets the unit under the reticle on release, unless a hotkey was pressed.'] = '|cff0070ddL[Aim With Reticle]|r seleciona a unidade sob a retícula ao soltar, a menos que uma tecla de atalho tenha sido pressionada.';
L['|cff0070ddnode|r is the current frame under scrutinization.\n|cff0070ddunit|r is the current unit ID for the frame.'] = [[|cff0070ddnode|r é o quadro atualmente em análise.
|cff0070ddunit|r é o ID de unidade atual do quadro.]];
---------------------------------------------------------------
-- Option values
---------------------------------------------------------------
L['ADD'] = 'Aditivo';
L['BACKGROUND'] = 'Plano de fundo';
L['BLEND'] = 'Mesclar';
L['BOTTOM'] = 'Inferior';
L['BOTTOMLEFT'] = 'Inferior esquerdo';
L['BOTTOMRIGHT'] = 'Inferior direito';
L['CENTER'] = 'Centro';
L['DIALOG'] = 'Diálogo';
L['DOWN'] = 'Para baixo';
L['FULLSCREEN'] = 'Tela cheia';
L['FULLSCREEN_DIALOG'] = 'Diálogo em tela cheia';
L['HIGH'] = 'Alto';
L['HORIZONTAL'] = 'Horizontal';
L['KBM'] = 'Teclado e mouse';
L['LEFT'] = 'Esquerda';
L['LOW'] = 'Baixo';
L['MEDIUM'] = 'Médio';
L['MONOCHROME'] = 'Monocromático';
L['OUTLINE'] = 'Contorno';
L['RIGHT'] = 'Direita';
L['THICKOUTLINE'] = 'Contorno espesso';
L['TOOLTIP'] = 'Dica';
L['TOP'] = 'Superior';
L['TOPLEFT'] = 'Superior esquerdo';
L['TOPRIGHT'] = 'Superior direito';
L['UP'] = 'Para cima';
L['VERTICAL'] = 'Vertical';
L['ALT'] = 'Alt';
L['CTRL'] = 'Ctrl';
L['SHIFT'] = 'Shift';
L['ALT-CTRL'] = 'Alt-Ctrl';
L['ALT-SHIFT'] = 'Alt-Shift';
L['CTRL-SHIFT'] = 'Ctrl-Shift';
---------------------------------------------------------------
-- Cluster designs
---------------------------------------------------------------
L['Beveled Silver'] = 'Prata chanfrado';
L['Round Silver'] = 'Prata redondo';
L['Round Gold'] = 'Ouro redondo';
L['Hex Gold'] = 'Ouro hexagonal';
L['Squared Gold'] = 'Ouro quadrado';
L['Cluster - %s'] = 'Cluster - %s';
L['Cluster - Orthodox'] = 'Cluster - Ortodoxo';
L['Cluster Design'] = 'Design do cluster';
L['Choose the shape and finish of the cluster buttons. Gold designs also style the pet ring.'] = 'Escolha a forma e o acabamento dos botões do cluster. Os designs dourados também se aplicam ao menu radial de mascote.';
L['Cooldown Swipe Color'] = 'Cor de varredura da recarga';
L['Color and opacity of regular cooldown and swing timer shading.'] = 'Cor e opacidade do sombreamento das recargas normais e do temporizador de golpe.';
L['Global Cooldown Swipe Color'] = 'Cor de varredura da recarga global';
L['Color and opacity of the global cooldown shading on cluster buttons.'] = 'Cor e opacidade do sombreamento da recarga global nos botões do cluster.';

---------------------------------------------------------------
-- Setup guide, shortcuts and paging
---------------------------------------------------------------
L['%d buttons'] = '%d botões';
L['%d degrees'] = '%d graus';
L['%s held'] = '%s pressionado';
L['%s in that order'] = '%s nessa ordem';
L['A button is one line: its name, x and y, then optional anchors and settings.'] = 'Um botão ocupa uma linha: o nome, x e y, depois âncoras e configurações opcionais.';
L['A button prompt appears on each unit frame.'] = 'Um aviso de botão aparece em cada quadro de unidade.';
L['A classic keyboard. The d-pad moves between keys.'] = 'Um teclado clássico. O direcional se move entre as teclas.';
L['A cursor appears on your unit frames.'] = 'Um cursor aparece nos seus quadros de unidade.';
L['A good second targeting button, or the main one in relaxed play.'] = 'Um bom segundo botão de mira, ou o principal em um jogo tranquilo.';
L['A loot window you step through with the d-pad.'] = 'Uma janela de saque que você percorre com o direcional.';
L['A position is written as anchor, x and y. A second anchor before x is the anchor on the parent.'] = 'Uma posição é escrita como âncora, x e y. Uma segunda âncora antes de x é a âncora no elemento pai.';
L['A short briefing when you learn an ability.'] = 'Um breve resumo quando você aprende uma habilidade.';
L['A short press of Target Friendly (Hold) or Target Hostile (Hold) selects the nearest friend or enemy. A longer hold only aims.'] = [[Um toque curto em Alvo amistoso ou Alvo hostil seleciona o aliado ou inimigo mais próximo. Segurar por mais tempo apenas mira.]];
L['A short press targets the nearest enemy.'] = 'Um toque curto seleciona o inimigo mais próximo.';
L['A short press targets the nearest friend.'] = 'Um toque curto seleciona o aliado mais próximo.';
L['Action Bar Paging Ranges'] = 'Intervalos de paginação das barras de ação';
L['Action Bar Paging Sets'] = 'Conjuntos de paginação das barras de ação';
L['Action Page %d'] = 'Página de ação %d';
L['Add this modifier to the ones held, or take it away.'] = 'Adicione este modificador aos pressionados, ou retire-o.';
L['After %s is pressed, the bright buttons do something else until it is pressed again. The rest keep their binding.'] = [[Depois que %s é pressionado, os botões destacados fazem outra coisa até que ele seja pressionado de novo. Os demais mantêm sua ligação.]];
L['Aim'] = 'Mirar';
L['Aim at enemies with the reticle. Release to target the one it picked.'] = 'Mire nos inimigos com a retícula. Solte para selecionar o que ela escolheu.';
L['Aim at friends with the reticle. Release to target the one it picked.'] = 'Mire nos aliados com a retícula. Solte para selecionar o que ela escolheu.';
L['An element starts with its type and name. Settings follow as name = value, and only those that differ from the default are listed.'] = [[Um elemento começa com seu tipo e nome. As configurações vêm em seguida como nome = valor, e apenas as que diferem do padrão são listadas.]];
L['and %d more'] = 'e mais %d';
L['Apply all'] = 'Aplicar tudo';
L['Backpedal Threshold'] = 'Limite para andar de costas';
L['Bar page'] = 'Página da barra';
L['Below this value, your character walks backwards and keeps facing ahead.\nWhen set to zero, always turn around.'] = [[Abaixo deste valor, seu personagem anda para trás e continua olhando para a frente.
Quando definido como zero, sempre se vira.]];
L['Binding this button carries while the shortcuts binding is held.'] = 'Ligação que este botão leva enquanto a ligação de atalhos é segurada.';
L['Bindings the buttons carry while the shortcuts binding is held.'] = 'Ligações que os botões levam enquanto a ligação de atalhos é segurada.';
L['Blank'] = 'Em branco';
L['Both hold buttons are on the left side. Your left hand swaps sets and your right hand presses.'] = 'Os dois botões de segurar ficam do lado esquerdo. A mão esquerda troca os conjuntos e a direita pressiona.';
L['Both Target Holds Open Shortcuts'] = 'Segurar os dois alvos abre os atalhos';
L['Bound to'] = 'Vinculado a';
L['Choose Binding'] = 'Escolher ligação';
L['Choose your features'] = 'Escolha seus recursos';
L['Clears all gamepad bindings, including the game defaults. The menu button and your mouse clicks stay, and keyboard bindings are left as they are.'] = [[Limpa todas as ligações do controle, incluindo os padrões do jogo. O botão de menu e os cliques do mouse permanecem, e as ligações do teclado ficam como estão.]];
L['Click'] = 'Clique';
L['Click buttons'] = 'Botões de clique';
L['Closes the menu or window.'] = 'Fecha o menu ou a janela.';
L['ConsolePort has %d settings. Only these differ from the defaults on your gamepad.'] = 'O ConsolePort tem %d configurações. Apenas estas diferem dos padrões no seu controle.';
L['ConsolePort has %d settings. Your gamepad uses the default for every one of them, so there is nothing to apply here.'] = 'O ConsolePort tem %d configurações. Seu controle usa o padrão em todas elas, então não há nada a aplicar aqui.';
L['Context'] = 'Contexto';
L['Controls when pulling the movement stick back turns your character around. Expressed as a fraction of your total movement stick radius.'] = [[Controla quando puxar o analógico de movimento para trás faz seu personagem se virar. Expresso como fração do raio total do analógico de movimento.]];
L['Custom slot ranges used as paging targets.'] = 'Intervalos de slots personalizados usados como destinos de paginação.';
L['Customizable bindings for your gamepad. Every bar pages as a set.'] = 'Ligações personalizáveis para o seu controle. Todas as barras mudam de página em conjunto.';
L['Customizable bindings for your gamepad. Only the main bar pages.'] = 'Ligações personalizáveis para o seu controle. Apenas a barra principal muda de página.';
L['Detected'] = 'Detectado';
L['Doubled bar of %s'] = 'Barra dupla de %s';
L['Enemies'] = 'Inimigos';
L['Every cable can be moved later in Settings, under Action Bar Paging.'] = 'Todos os cabos podem ser movidos depois em Configurações, em Paginação das barras de ação.';
L['Every element of the layout as text. Edit it, then save to rebuild the action bars from it.'] = 'Todos os elementos do layout em forma de texto. Edite e salve para reconstruir as barras de ação a partir dele.';
L['Face the enemy you want. The one nearest the middle of the cone is picked.'] = 'Fique de frente para o inimigo que deseja. O mais próximo do meio do cone é escolhido.';
L['Fade out the action bars while the legend is shown.'] = 'Esmaece as barras de ação enquanto a legenda é exibida.';
L['First hold button'] = 'Primeiro botão de segurar';
L['For your %s'] = 'Para seu %s';
L['Gamepad Backend'] = 'Backend do controle';
L['Give every button the binding it carries by default.'] = 'Dá a cada botão a ligação que ele tem por padrão.';
L['Held together with Target Friendly, it opens the shortcuts.'] = 'Segurado junto com Alvo amistoso, abre os atalhos.';
L['Held together with Target Hostile, it opens the shortcuts.'] = 'Segurado junto com Alvo hostil, abre os atalhos.';
L['Hide Action Bars Behind Legend'] = 'Ocultar barras de ação atrás da legenda';
L['Highlights the pick. Release to change your target.'] = 'Destaca a escolha. Solte para mudar de alvo.';
L['Hold'] = 'Segurar';
L['Hold %s and press %s or %s to change the bar page.'] = 'Segure %s e pressione %s ou %s para mudar a página da barra.';
L['Hold %s and press up or down to scroll a list.'] = 'Segure %s e pressione para cima ou para baixo para rolar uma lista.';
L['Hold %s and use the d-pad to shift the pointer slightly.'] = 'Segure %s e use o direcional para deslocar levemente o ponteiro.';
L['Hold and click'] = 'Segurar e clicar';
L['Hold buttons'] = 'Botões de segurar';
L['Hold buttons are your modifiers: hold one and every button swaps to another set. Click buttons are your mouse clicks. Pick a preset, or set each button yourself on the right.'] = [[Botões de segurar são seus modificadores: segure um e todos os botões trocam para outro conjunto. Botões de clique são seus cliques do mouse. Escolha uma predefinição ou defina cada botão à direita.]];
L['Hold one and the bar shows the spells of that set.'] = 'Segure um e a barra mostra as magias desse conjunto.';
L['Hold the button of a ring to show it.'] = 'Segure o botão de um menu radial para exibi-lo.';
L['Hold to continue'] = 'Segure para continuar';
L['Hold to go back'] = 'Segure para voltar';
L['Holding %s'] = 'Segurando %s';
L['Holding Target Friendly and Target Hostile at the same time counts as holding the shortcuts binding.'] = 'Segurar Alvo amistoso e Alvo hostil ao mesmo tempo conta como segurar a ligação de atalhos.';
L['How fast the stick zooms the camera, in yards per second at full tilt.'] = 'Velocidade com que o analógico aproxima ou afasta a câmera, em jardas por segundo com inclinação total.';
L['How it works'] = 'Como funciona';
L['How you target'] = 'Como você mira';
L['How your bars change'] = 'Como suas barras mudam';
L['If a line cannot be read, nothing is applied and the line is selected.'] = 'Se uma linha não puder ser lida, nada é aplicado e a linha é selecionada.';
L['In combat you always strafe and walk backwards, so you keep facing ahead. Out of combat you run where the stick points.'] = [[Em combate você sempre se move de lado e anda para trás, continuando virado para a frente. Fora de combate você corre para onde o analógico aponta.]];
L['Keep the binding this button carries now.'] = 'Manter a ligação que este botão tem agora.';
L['Keyboard keys'] = 'Teclas de teclado';
L['Keys sent by paddles or remapping software show up here.'] = 'Teclas enviadas por paletas ou por programas de remapeamento aparecem aqui.';
L['Layout Text'] = 'Texto do layout';
L['Left click'] = 'Clique esquerdo';
L['Left stick'] = 'Analógico esquerdo';
L['Left stick click is your left click. Right stick click is your right click.'] = 'Pressionar o analógico esquerdo é o seu clique esquerdo. Pressionar o analógico direito é o seu clique direito.';
L['Legend Delay'] = 'Atraso da legenda';
L['Line %d: %s'] = 'Linha %d: %s';
L['LT, RT and both together each hold a bar of eight buttons. The d-pad alone is a quick bar. LB and RB target friends and enemies, and held together they open the shortcuts.'] = [[LT, RT e os dois juntos seguram, cada um, uma barra de oito botões. O direcional sozinho é uma barra rápida. LB e RB miram aliados e inimigos e, segurados juntos, abrem os atalhos.]];
L['Most gamepads play well on the default settings. Some work better with a few of them changed. Continue without applying to keep your own.'] = [[A maioria dos controles funciona bem com as configurações padrão. Alguns funcionam melhor com algumas delas alteradas. Continue sem aplicar para manter as suas.]];
L['Move both sticks and press each button. Everything the game receives lights up here.'] = 'Mova os dois analógicos e pressione cada botão. Tudo o que o jogo recebe acende aqui.';
L['Native'] = 'Nativo';
L['Never strafes or walks backwards. You always run where the stick points.'] = 'Nunca se move de lado nem anda para trás. Você sempre corre para onde o analógico aponta.';
L['New abilities'] = 'Novas habilidades';
L['No button changes the bar page yet. Bind %s to change it.'] = 'Nenhum botão muda a página da barra ainda. Vincule %s para mudá-la.';
L['No buttons bound. Build your own from scratch.'] = 'Nenhum botão vinculado. Monte o seu do zero.';
L['No free macro slot for %s.'] = 'Não há slot de macro livre para %s.';
L['none'] = 'nenhum';
L['None of these has a button yet. Pick one to see how it works and to give it a button.'] = 'Nenhum destes tem um botão ainda. Escolha um para ver como funciona e dar um botão a ele.';
L['Not bound'] = 'Não vinculado';
L['Not installed'] = 'Não instalado';
L['Not moved yet'] = 'Ainda não movido';
L['Nothing held'] = 'Nada pressionado';
L['Now'] = 'Agora';
L['Nudge'] = 'Empurrar';
L['Number of action bar pages the previous and next page bindings step through, starting from the first.'] = 'Número de páginas da barra de ação percorridas pelas ligações de página anterior e próxima página, a partir da primeira.';
L['Off after reload'] = 'Desligado após recarregar';
L['On'] = 'Ligado';
L['One bar for each stance or form'] = 'Uma barra para cada postura ou forma';
L['One hold button under each index finger. Your bumpers stay free for other bindings.'] = 'Um botão de segurar sob cada dedo indicador. Os botões de ombro ficam livres para outras ligações.';
L['One set of bars. Only the main bar changes, for stances, vehicles and possession.'] = 'Um conjunto de barras. Apenas a barra principal muda, para posturas, veículos e possessão.';
L['Open a menu'] = 'Abrir um menu';
L['Opens the menu of an item or spell.'] = 'Abre o menu de um item ou magia.';
L['Paddles %d to %d as keys'] = 'Paletas %d a %d como teclas';
L['Pages'] = 'Páginas';
L['Paging rules of action bars.'] = 'Regras de paginação das barras de ação.';
L['Pick a starting layout'] = 'Escolha um layout inicial';
L['Pick a style or set the two angles yourself. Highlight a style and move the left stick to try it.'] = 'Escolha um estilo ou defina você mesmo os dois ângulos. Destaque um estilo e mova o analógico esquerdo para testá-lo.';
L['Pick your gamepad'] = 'Escolha seu controle';
L['Picks a friend near you, then the next one along.'] = 'Seleciona um aliado perto de você e depois o seguinte.';
L['Picks the enemy nearest the middle of your view, then the next one along.'] = 'Seleciona o inimigo mais próximo do meio da sua visão e depois o seguinte.';
L['Pings, your buffs, loot rolls and items, on one button.'] = 'Pings, seus bônus, rolagens de saque e itens, em um só botão.';
L['Place a spell'] = 'Colocar uma magia';
L['Press'] = 'Pressionar';
L['Press %s or %s to change the bar page.'] = 'Pressione %s ou %s para mudar a página da barra.';
L['Press it with the cursor on a spell or item, then choose Place on action bar.'] = 'Pressione com o cursor em uma magia ou item e escolha Colocar na barra de ação.';
L['Press it with the cursor on an item or spell to put it on a ring.'] = 'Pressione com o cursor em um item ou magia para colocá-lo em um menu radial.';
L['Press it with the cursor on an item or spell to see what you can do with it.'] = 'Pressione com o cursor em um item ou magia para ver o que fazer com ele.';
L['Press the buttons shown on your target.'] = 'Pressione os botões mostrados no seu alvo.';
L['Press the shortcuts binding once to turn shortcuts on and again to turn them off, in place of holding it.'] = 'Pressione a ligação de atalhos uma vez para ativar os atalhos e de novo para desativá-los, em vez de segurá-la.';
L['Quick menu'] = 'Menu rápido';
L['Range'] = 'Alcance';
L['Recommended as the main targeting button for most players.'] = 'Recomendado como botão principal de mira para a maioria dos jogadores.';
L['Recommended settings'] = 'Configurações recomendadas';
L['Replace your gamepad bindings and action bar paging with %s?'] = 'Substituir suas ligações do controle e a paginação das barras de ação por %s?';
L['Right click'] = 'Clique direito';
L['Right stick'] = 'Analógico direito';
L['Right stick click is your left click. Left stick click is your right click.'] = 'Pressionar o analógico direito é o seu clique esquerdo. Pressionar o analógico esquerdo é o seu clique direito.';
L["Same buttons as the game's own gamepad mode. LT and RT hold your spell bars."] = 'Os mesmos botões do modo de controle do próprio jogo. LT e RT seguram suas barras de magias.';
L['Scroll'] = 'Rolar';
L['Second hold button'] = 'Segundo botão de segurar';
L['Seconds the shortcuts are held before the legend appears. A quick press shows nothing.'] = 'Segundos em que os atalhos são segurados antes de a legenda aparecer. Um toque rápido não mostra nada.';
L['Set button'] = 'Definir botão';
L['Sets every line on the right at once.'] = 'Define de uma vez todas as linhas à direita.';
L['Settings of features that are off are set as well.'] = 'As configurações de recursos desligados também são definidas.';
L['Shortcut on %s'] = 'Atalho em %s';
L['Shortcuts'] = 'Atalhos';
L['Show Legend'] = 'Mostrar legenda';
L['Show what each button does while shortcuts are held.'] = 'Mostra o que cada botão faz enquanto os atalhos são segurados.';
L['Show what the action buttons hold on this bar page. The bars stay on the page they are on.'] = 'Mostra o que os botões de ação contêm nesta página da barra. As barras continuam na página em que estão.';
L['Shows the units of your group in a ring.'] = 'Mostra as unidades do seu grupo em um menu radial.';
L['Spells and items go on the other buttons. Each hold button gives you another set.'] = 'Magias e itens vão nos outros botões. Cada botão de segurar dá a você outro conjunto.';
L['Spells go to the unit under the cursor while your target stays.'] = 'As magias vão para a unidade sob o cursor enquanto seu alvo se mantém.';
L['Squared'] = 'Quadrado';
L['Stance bars'] = 'Barras de postura';
L['Stance or form'] = 'Postura ou forma';
L['Stays as it is'] = 'Fica como está';
L['Step from the last page to the first, and from the first page to the last.'] = 'Passa da última página para a primeira, e da primeira para a última.';
L['Steps between the buttons of every open window. The cursor appears when a window opens.'] = 'Percorre os botões de todas as janelas abertas. O cursor aparece quando uma janela se abre.';
L['Stick in green: you keep facing ahead and strafe.'] = 'Analógico no verde: você continua virado para a frente e se move de lado.';
L['Stick in red: you turn and run that way.'] = 'Analógico no vermelho: você se vira e corre nessa direção.';
L['Stick pulled back a little, in blue: you back up.'] = 'Analógico puxado um pouco para trás, no azul: você recua.';
L['Stick that zooms the camera in and out while shortcuts are held.'] = 'Analógico que aproxima e afasta a câmera enquanto os atalhos são segurados.';
L['Strafes up to 115 degrees to each side, then turns to run where the stick points.'] = 'Move-se de lado até 115 graus para cada lado e depois se vira para correr para onde o analógico aponta.';
L['Suggestions'] = 'Sugestões';
L['Suited to healing in a party of five.'] = 'Indicado para curar em um grupo de cinco.';
L['Suited to healing in a raid.'] = 'Indicado para curar em uma raide.';
L['Talks to, loots or uses what you are facing, without aiming at it.'] = 'Fala, saqueia ou usa aquilo para o qual você está virado, sem mirar.';
L['Tap'] = 'Tocar';
L['Tap Target Hold to Cycle'] = 'Toque no alvo (segurar) para alternar';
L['Test your gamepad'] = 'Teste seu controle';
L['The %s stick zooms.'] = 'O analógico %s controla o zoom.';
L['The bar shows other buttons while this holds.'] = 'A barra mostra outros botões enquanto isso durar.';
L['The bar shows the buttons of the vehicle.'] = 'A barra mostra os botões do veículo.';
L['The bar shows the spells of that stance or form.'] = 'A barra mostra as magias dessa postura ou forma.';
L['The bar swaps to its buttons on that page.'] = 'A barra troca para os botões que tem nessa página.';
L['The bar this modifier has to itself. It combines with nothing else.'] = 'A barra que este modificador tem só para si. Ele não combina com mais nada.';
L['The d-pad moves it from frame to frame.'] = 'O direcional o move de quadro em quadro.';
L["The game's own gamepad targeting: a reticle for enemies on one button."] = 'A mira de controle do próprio jogo: uma retícula para inimigos em um só botão.';
L["The game's own gamepad targeting: a reticle for friends on one button."] = 'A mira de controle do próprio jogo: uma retícula para aliados em um só botão.';
L['The layout cannot be rebuilt in combat.'] = 'O layout não pode ser reconstruído em combate.';
L['The main action of what the cursor is on.'] = 'A ação principal daquilo em que o cursor está.';
L['The paging rules of the starting layout page every gamepad bar with the set.'] = 'As regras de paginação do layout inicial mudam a página de todas as barras de controle junto com o conjunto.';
L['The rest stay on their defaults. Every setting is in the Settings tab, where it can be changed at any time.'] = [[As demais ficam no padrão. Todas as configurações estão na aba Configurações, onde podem ser alteradas a qualquer momento.]];
L['The second action, such as using an item.'] = 'A segunda ação, como usar um item.';
L['These arrive as keyboard keys. Bind them as keys, or map them to gamepad buttons outside the game.'] = 'Estas chegam como teclas de teclado. Vincule-as como teclas, ou mapeie-as para botões do controle fora do jogo.';
L['This binds your buttons. Every button can be changed later.'] = 'Isto vincula seus botões. Todos podem ser alterados depois.';
L['This button keeps its own binding while shortcuts are held.'] = 'Este botão mantém sua própria ligação enquanto os atalhos são segurados.';
L['This sets the button icons on screen. It does not change how your gamepad works.'] = 'Isto define os ícones de botão na tela. Não muda o funcionamento do seu controle.';
L['Tilt the stick toward a slot, then release the button to use it.'] = 'Incline o analógico para um slot e solte o botão para usá-lo.';
L['Tilt the stick toward a unit, then release to target it.'] = 'Incline o analógico para uma unidade e solte para selecioná-la.';
L['Toggle'] = 'Alternar';
L['Toggle Shortcuts'] = 'Alternar atalhos';
L['Try another backend if buttons on your device are missing or merged, such as the halves of a touchpad. Reconnect the device or restart the game if the change does not take effect.'] = [[Experimente outro backend se botões do seu dispositivo estiverem faltando ou mesclados, como as metades de um touchpad. Reconecte o dispositivo ou reinicie o jogo se a mudança não surtir efeito.]];
L['Turn off the features you do not want. Each one can be changed later in Settings.'] = 'Desligue os recursos que não quiser. Cada um pode ser alterado depois em Configurações.';
L['Turn on or off'] = 'Ligar ou desligar';
L['Type with the sticks and the face buttons.'] = 'Digite com os analógicos e os botões frontais.';
L['Unit frames'] = 'Quadros de unidade';
L['Use this gamepad'] = 'Usar este controle';
L['Use this layout'] = 'Usar este layout';
L['Use this look'] = 'Usar este visual';
L['Use this preset'] = 'Usar esta predefinição';
L['Use this style'] = 'Usar este estilo';
L['Vehicle bar'] = 'Barra de veículo';
L['What each button does on its own.'] = 'O que cada botão faz sozinho.';
L['What each button does when the modifiers are pressed in this order.'] = 'O que cada botão faz quando os modificadores são pressionados nesta ordem.';
L['What each button does while this is held.'] = 'O que cada botão faz enquanto isto é segurado.';
L['What you can interact with is highlighted when in range.'] = 'O que você pode interagir é destacado quando está ao alcance.';
L['Which input backend the game reads your gamepad through.'] = 'Qual backend de entrada o jogo usa para ler seu controle.';
L['While %s is held, the bright buttons do something else. The rest keep their binding.'] = 'Enquanto %s é segurado, os botões destacados fazem outra coisa. Os demais mantêm sua ligação.';
L['With %s'] = 'Com %s';
L['Words appear as you type. Pick one to finish the word.'] = 'Palavras aparecem conforme você digita. Escolha uma para completar a palavra.';
L['Wrap Around Pages'] = 'Páginas em ciclo';
L['Your bars come in three sets. Changing the bar page swaps every button to the next set.'] = 'Suas barras vêm em três conjuntos. Mudar a página da barra troca todos os botões para o próximo conjunto.';
L['Your bars on the left, what they change to on the right.'] = 'Suas barras à esquerda, aquilo para que mudam à direita.';
L['Your buttons can show other spells without any rebinding. A cable runs from a bar to what it shows instead, and its label says when.'] = [[Seus botões podem mostrar outras magias sem nenhuma nova ligação. Um cabo vai de uma barra até o que ela mostra no lugar, e o rótulo diz quando.]];
L['Your buttons will look like this'] = 'Seus botões ficarão assim';
L['Your layout put %d of these on a button. Pick one to see how it works and to give it a button.'] = 'Seu layout colocou %d destes em um botão. Escolha um para ver como funciona e dar um botão a ele.';
L['Your own angles. They match none of the three styles.'] = 'Seus próprios ângulos. Não correspondem a nenhum dos três estilos.';
L['Your own click buttons. They match neither preset.'] = 'Seus próprios botões de clique. Não correspondem a nenhuma das predefinições.';
L['Your own hold buttons. They match neither preset.'] = 'Seus próprios botões de segurar. Não correspondem a nenhuma das predefinições.';
L['Your target changes.'] = 'Seu alvo muda.';
L['Zoom Speed'] = 'Velocidade do zoom';
L['Zoom Stick'] = 'Analógico de zoom';
L['%s to %s'] = '%s a %s';
L['Add'] = 'Adicionar';
L['Apply'] = 'Aplicar';
L['Back'] = 'Voltar';
L['Both'] = 'Ambos';
L['Cast'] = 'Lançar';
L['Combat'] = 'Combate';
L['Friends'] = 'Amigos';
L['Look'] = 'Visual';
L['Loot'] = 'Saque';
L['Overview'] = 'Visão geral';
L['Page %d'] = 'Página %d';
L['Release'] = 'Soltar';
L['Select'] = 'Selecionar';
L['Settings'] = 'Configurações';
L['Test'] = 'Teste';
L['Travel'] = 'Viagem';

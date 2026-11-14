class_name TemaDoJogo
extends RefCounted
## A interface numa linguagem só (G-031): cerâmica grega de figuras negras. Terracota, preto de
## figura negra, creme e dourado, cantos retos, sem sombra de cartum. O tema é montado por código
## a partir de Paleta (a fonte única das cores) e fundido no tema padrão do motor pelo autoload
## Telas (aplicar): todo controle herda, também os que ficam em CanvasLayer (HUD, menus), que
## não herdam o tema da janela. Fontes de licença livre (SIL OFL 1.1, docs/CREDITOS.md): Cinzel nos
## títulos e botões (capitais de inscrição em pedra), Alegreya Sans no texto.
##
## Tamanhos de fonte: SÓ estes seis (até G-029 eram 22 tamanhos soltos). Em 1920×1080; o menor
## ainda se lê com a janela em 1280×720.

const LEGENDA := 28       ## rótulos pequenos: tecla, raridade, versão
const TEXTO := 34         ## o texto corrente: HUD, descrições, itens de lista
const DESTAQUE := 42      ## botões e o que precisa chamar a atenção numa linha
const SUBTITULO := 56     ## título de painel, nome numa carta, avisos
const TITULO := 76        ## nome da fase, título de tela
const GIGANTE := 128      ## o nome do jogo

const FONTE_DE_TITULO := preload("res://assets/fonts/Cinzel.ttf")
const FONTE_DE_TEXTO := preload("res://assets/fonts/AlegreyaSans-Bold.ttf")
const FONTE_DE_TEXTO_LEVE := preload("res://assets/fonts/AlegreyaSans-Medium.ttf")
const CONTORNO_DO_TEXTO := 8    ## o texto do HUD fica sobre o jogo: contorno de figura negra

static var _titulo: FontVariation


## A fonte dos títulos: Cinzel, negrito (o arquivo é variável).
static func fonte_de_titulo() -> Font:
	if _titulo == null:
		_titulo = FontVariation.new()
		_titulo.base_font = FONTE_DE_TITULO
		_titulo.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 800}
	return _titulo


## Funde o tema do jogo no tema padrão do motor e troca a fonte padrão. Chamado uma vez, pelo
## autoload Telas, antes de qualquer tela aparecer.
static func aplicar() -> void:
	var padrao := ThemeDB.get_default_theme()
	padrao.merge_with(criar())
	padrao.default_font = FONTE_DE_TEXTO
	padrao.default_font_size = TEXTO
	ThemeDB.fallback_font = FONTE_DE_TEXTO
	ThemeDB.fallback_font_size = TEXTO


static func criar() -> Theme:
	var tema := Theme.new()
	tema.default_font = FONTE_DE_TEXTO
	tema.default_font_size = TEXTO
	# Rótulos: creme com contorno de figura negra.
	tema.set_color("font_color", "Label", Paleta.TEXTO)
	tema.set_color("font_outline_color", "Label", Paleta.FIGURA_NEGRA)
	tema.set_constant("outline_size", "Label", CONTORNO_DO_TEXTO)
	# "Titulo": rótulo com a fonte de título. `theme_type_variation = "Titulo"` no nó.
	tema.set_type_variation("Titulo", "Label")
	tema.set_font("font", "Titulo", fonte_de_titulo())
	tema.set_font_size("font_size", "Titulo", TITULO)
	tema.set_color("font_color", "Titulo", Paleta.DOURADO_CLARO)
	tema.set_constant("outline_size", "Titulo", 12)
	# "Tinta": texto preto sobre terracota (dentro dos painéis de cerâmica), sem contorno.
	tema.set_type_variation("Tinta", "Label")
	tema.set_color("font_color", "Tinta", Paleta.TEXTO_ESCURO)
	tema.set_constant("outline_size", "Tinta", 0)
	tema.set_type_variation("TintaDeTitulo", "Label")
	tema.set_font("font", "TintaDeTitulo", fonte_de_titulo())
	tema.set_font_size("font_size", "TintaDeTitulo", SUBTITULO)
	tema.set_color("font_color", "TintaDeTitulo", Paleta.TEXTO_ESCURO)
	tema.set_constant("outline_size", "TintaDeTitulo", 0)
	# Botões: figura negra com filete de terracota; no foco e no mouse, invertem (terracota com
	# filete dourado). Cantos quase retos, sem sombra.
	tema.set_font("font", "Button", fonte_de_titulo())
	tema.set_font_size("font_size", "Button", DESTAQUE)
	tema.set_stylebox("normal", "Button", _caixa(Paleta.FIGURA_NEGRA, Paleta.TERRACOTA, 3))
	tema.set_stylebox("hover", "Button", _caixa(Paleta.TERRACOTA, Paleta.DOURADO, 4))
	tema.set_stylebox("pressed", "Button", _caixa(Paleta.TERRACOTA_ESCURA, Paleta.DOURADO, 4))
	tema.set_stylebox("disabled", "Button", _caixa(Color(Paleta.FIGURA_NEGRA, 0.6), Color(Paleta.TERRACOTA_ESCURA, 0.6), 3))
	tema.set_stylebox("focus", "Button", _caixa(Color(0, 0, 0, 0), Paleta.DOURADO_CLARO, 4))
	tema.set_color("font_color", "Button", Paleta.TEXTO)
	tema.set_color("font_hover_color", "Button", Paleta.TEXTO_ESCURO)
	tema.set_color("font_focus_color", "Button", Paleta.DOURADO_CLARO)
	tema.set_color("font_hover_pressed_color", "Button", Paleta.TEXTO_ESCURO)
	tema.set_color("font_pressed_color", "Button", Paleta.TEXTO)
	tema.set_color("font_disabled_color", "Button", Paleta.TEXTO_APAGADO)
	tema.set_constant("outline_size", "Button", 0)
	# "BotaoPequeno": botões de lista (menu de teste, galeria de sons): fonte de texto, margens curtas.
	tema.set_type_variation("BotaoPequeno", "Button")
	tema.set_font("font", "BotaoPequeno", FONTE_DE_TEXTO)
	tema.set_font_size("font_size", "BotaoPequeno", LEGENDA)
	for estado: Array in [["normal", Paleta.FIGURA_NEGRA, Paleta.TERRACOTA_ESCURA], ["hover", Paleta.TERRACOTA, Paleta.DOURADO],
			["pressed", Paleta.TERRACOTA_ESCURA, Paleta.DOURADO], ["focus", Color(0, 0, 0, 0), Paleta.DOURADO_CLARO]]:
		var caixa := _caixa(estado[1], estado[2], 2, 4)
		caixa.content_margin_left = 12.0
		caixa.content_margin_right = 12.0
		tema.set_stylebox(estado[0], "BotaoPequeno", caixa)
	# Barras: fundo de figura negra, miolo dourado.
	tema.set_stylebox("background", "ProgressBar", _caixa(Color(Paleta.FIGURA_NEGRA, 0.75), Paleta.FIGURA_NEGRA, 2, 4))
	tema.set_stylebox("fill", "ProgressBar", _caixa(Paleta.DOURADO, Paleta.FIGURA_NEGRA, 2, 4))
	# Controles deslizantes (volume) e a rolagem.
	tema.set_stylebox("slider", "HSlider", _caixa(Paleta.FIGURA_NEGRA, Paleta.TERRACOTA_ESCURA, 2, 6))
	tema.set_stylebox("grabber_area", "HSlider", _caixa(Paleta.DOURADO_ESCURO, Paleta.FIGURA_NEGRA, 2, 6))
	tema.set_stylebox("grabber_area_highlight", "HSlider", _caixa(Paleta.DOURADO, Paleta.FIGURA_NEGRA, 2, 6))
	tema.set_stylebox("panel", "PanelContainer", _caixa(Paleta.FIGURA_NEGRA, Paleta.TERRACOTA, 3, 18))
	return tema


static func _caixa(fundo: Color, borda: Color, largura_da_borda: int, margem := -1) -> StyleBoxFlat:
	var caixa := StyleBoxFlat.new()
	caixa.bg_color = fundo
	caixa.border_color = borda
	caixa.set_border_width_all(largura_da_borda)
	caixa.set_corner_radius_all(3)
	caixa.anti_aliasing = false
	if margem < 0:
		caixa.content_margin_left = 34.0
		caixa.content_margin_right = 34.0
		caixa.content_margin_top = 12.0
		caixa.content_margin_bottom = 12.0
	else:
		caixa.set_content_margin_all(margem)
	return caixa

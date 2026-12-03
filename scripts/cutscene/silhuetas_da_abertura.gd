class_name SilhuetasDaAbertura
extends Control
## O cenário de um quadro narrado (abertura e finais) em figura negra: só paisagem e arquitetura,
## nunca personagem (as pessoas são FiguraDeVaso). Fica parado; o que se mexe é a câmera e o
## parallax (QuadrosNarrados). Desenha em coordenadas de 1920 × 1080. Desde 2026-11-17 não há mais
## faixa de grega nem fileira de ondas atrás do texto (Gabriel: "as coisas embaixo não fazem
## sentido"): o terço de baixo da tela é do texto, sobre a faixa escura de QuadrosNarrados.
##   "creta"       o mar à noite, Creta, e os muros do Labirinto em cima da ilha;
##   "palacio"     o salão de Minos: colunas cretenses (mais largas em cima) e o chão;
##   "labirinto"   dentro do Labirinto: muros altos, corredores e portas que não dão em nada;
##   "torre"       a torre alta à direita, o mar embaixo;
##   "oficina"     a oficina de Dédalo: a mesa, a vela, as penas e as asas penduradas;
##   "mar"         o mar e a linha do horizonte;
##   "beira"       o alto da torre à esquerda, com a beira de onde Ícaro salta, e o mar lá embaixo;
##   "ceu"         só céu (nada desenhado);
##   "mar_alto"    o mar visto do alto (o fim do mito): ondas largas e as penas boiando.

const LARGURA := 1920.0
const ALTURA := 1080.0
const SOBRA := 240.0   ## o cenário passa isto das bordas da tela (o parallax e a aproximação o deslocam)

var tipo := "mar"
var cor := Paleta.FIGURA_NEGRA
## A arquitetura de fundo (colunas do palácio, muros do Labirinto) fica num terracota escuro: as
## figuras pretas na frente dela continuam legíveis (como o fundo e a figura nos vasos).
var cor_de_fundo := Paleta.TERRACOTA_ESCURA.darkened(0.2)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(LARGURA, ALTURA)


func _draw() -> void:
	match tipo:
		"creta":
			_mar(860.0, 0.55)
			draw_colored_polygon(PackedVector2Array([Vector2(-SOBRA, 900), Vector2(320, 700), Vector2(560, 740),
				Vector2(820, 640), Vector2(1180, 720), Vector2(1500, 690), Vector2(LARGURA + SOBRA, 900), Vector2(LARGURA + SOBRA, ALTURA + SOBRA), Vector2(-SOBRA, ALTURA + SOBRA)]), cor)
			_muros(Rect2(620, 560, 680, 90), 9)
		"palacio":
			draw_rect(Rect2(-SOBRA, 830, LARGURA + SOBRA * 2.0, 250 + SOBRA), cor)
			draw_rect(Rect2(-SOBRA, 120, LARGURA + SOBRA * 2.0, 46), cor_de_fundo)
			for x in [180.0, 520.0, 1400.0, 1740.0]:
				_coluna_cretense(Vector2(x, 830), 664.0)
		"labirinto":
			draw_rect(Rect2(-SOBRA, 860, LARGURA + SOBRA * 2.0, 220 + SOBRA), cor)
			for i in 7:   # muros em fila, cada vez mais perto, com portas
				var x := -100.0 + i * 330.0
				var alto := 520.0 + (i % 3) * 70.0
				draw_rect(Rect2(x, 860 - alto, 210, alto), cor_de_fundo)
				draw_rect(Rect2(x + 70, 860 - 170, 70, 170), Color(cor, 0.85))   # a porta, escura
		"torre":
			_mar(900.0, 1.0)
			_torre(Vector2(1380, 1080), 360.0, 560.0)
		"oficina":
			draw_rect(Rect2(-SOBRA, 860, LARGURA + SOBRA * 2.0, 220 + SOBRA), cor)
			draw_rect(Rect2(1180, 640, 560, 26), cor)                # a mesa
			draw_rect(Rect2(1210, 666, 22, 194), cor)
			draw_rect(Rect2(1688, 666, 22, 194), cor)
			draw_rect(Rect2(1300, 584, 18, 56), cor)                 # a vela
			draw_circle(Vector2(1309, 572), 9.0, Paleta.DOURADO_CLARO)
			for i in 5:                                               # penas na mesa
				var p := Vector2(1400 + i * 52.0, 630)
				draw_colored_polygon(PackedVector2Array([p + Vector2(-20, 4), p + Vector2(0, -3), p + Vector2(20, 4), p + Vector2(0, 7)]), cor)
			draw_line(Vector2(80, 140), Vector2(560, 140), cor, 8.0)  # a vara com as asas penduradas
			for x in [180.0, 420.0]:
				_asa_pendurada(Vector2(x, 146))
		"mar":
			_mar(820.0, 1.0)
		"beira":
			_mar(960.0, 0.8)
			_torre(Vector2(260, 1080), 460.0, 560.0)
		"mar_alto":
			_mar(560.0, 1.4)
		"ceu":
			pass


func _mar(nivel: float, forca: float) -> void:
	var pontos := PackedVector2Array([Vector2(-SOBRA, ALTURA + SOBRA)])
	for i in 61:   # passa das bordas: o parallax e a câmera deslocam o cenário
		var x := -SOBRA + i * 40.0
		pontos.append(Vector2(x, nivel + sin(i * 0.9) * 14.0 * forca))
	pontos.append(Vector2(LARGURA + SOBRA, ALTURA + SOBRA))
	draw_colored_polygon(pontos, Color(cor, 0.85))
	# só umas poucas cristas, perto do horizonte (embaixo fica o texto)
	for i in 9:
		var x := 90.0 + i * 220.0 + (i % 2) * 60.0
		draw_arc(Vector2(x, nivel + 40.0), 22.0, PI, TAU, 10, Color(Paleta.TERRACOTA_CLARA, 0.3), 3.0)


func _torre(base: Vector2, largura: float, altura: float) -> void:
	var topo := base.y - altura
	draw_rect(Rect2(base.x - largura / 2.0, topo, largura, altura), cor)
	for i in 5:   # ameias
		draw_rect(Rect2(base.x - largura / 2.0 + i * largura / 4.5, topo - 46.0, largura / 9.0, 48.0), cor)
	for i in 2:   # janelas
		draw_rect(Rect2(base.x - 16.0, topo + 160.0 + i * 190.0, 32.0, 80.0), Color(Paleta.TERRACOTA_ESCURA, 0.9))


## Os muros do Labirinto vistos de longe: blocos com aberturas, em cima da ilha.
func _muros(area: Rect2, blocos: int) -> void:
	var passo := area.size.x / blocos
	for i in blocos:
		var alto := area.size.y * (0.6 + 0.4 * float((i * 7) % 3) / 2.0)
		draw_rect(Rect2(area.position.x + i * passo, area.end.y - alto, passo * 0.82, alto), cor)


## A coluna cretense (a do palácio de Cnossos): mais larga em cima, com capitel redondo.
func _coluna_cretense(base: Vector2, altura: float) -> void:
	var topo := base.y - altura
	draw_colored_polygon(PackedVector2Array([base + Vector2(-34, 0), base + Vector2(34, 0),
		Vector2(base.x + 48, topo + 70), Vector2(base.x - 48, topo + 70)]), cor_de_fundo)
	draw_rect(Rect2(base.x - 70, topo + 30, 140, 40), cor_de_fundo)
	draw_rect(Rect2(base.x - 60, topo, 120, 30), cor_de_fundo)
	draw_line(Vector2(base.x - 64, topo + 50), Vector2(base.x + 64, topo + 50), Paleta.TERRACOTA, 2.0)


func _asa_pendurada(raiz: Vector2) -> void:
	for i in 6:
		var rumo := Vector2.DOWN.rotated(deg_to_rad(-25.0 + i * 10.0))
		var comprimento := 170.0 - i * 14.0
		var lado := rumo.orthogonal() * 9.0
		draw_colored_polygon(PackedVector2Array([raiz + lado * 0.4, raiz + rumo * comprimento * 0.5 + lado,
			raiz + rumo * comprimento, raiz + rumo * comprimento * 0.5 - lado, raiz - lado * 0.4]), cor)
		draw_line(raiz + rumo * 20.0, raiz + rumo * (comprimento - 8.0), Paleta.TERRACOTA, 1.5)

class_name SilhuetasDaAbertura
extends Control
## O cenário de um quadro da abertura (decisão L de 2026-11-16) em figura negra: só paisagem e
## arquitetura (o labirinto, Creta, a torre, o mar), nunca personagem. Fica parado; o que se mexe
## é a câmera e o parallax (AnimationPlayer da abertura). Desenha em coordenadas de 1920 × 1080.
##   "creta"       o mar à noite, a ilha e o Labirinto em grega embaixo;
##   "labirinto"   uma faixa larga de grega (o Labirinto) embaixo;
##   "torre"       a torre alta à direita, o mar embaixo;
##   "mar"         ondas embaixo;
##   "beira"       o alto da torre à esquerda, com a beira de onde Ícaro salta, e o mar lá embaixo.

const LARGURA := 1920.0
const ALTURA := 1080.0

var tipo := "mar"
var cor := Paleta.FIGURA_NEGRA


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(LARGURA, ALTURA)


func _draw() -> void:
	match tipo:
		"creta":
			_mar(860.0, 0.55)
			draw_colored_polygon(PackedVector2Array([Vector2(-60, 900), Vector2(320, 690), Vector2(560, 740),
				Vector2(820, 620), Vector2(1180, 720), Vector2(1500, 680), Vector2(1980, 900), Vector2(1980, 1100), Vector2(-60, 1100)]), cor)
			_grega(Rect2(260, 900, 1400, 150), 6)
		"labirinto":
			_grega(Rect2(0, 860, LARGURA, 220), 8)
		"torre":
			_mar(900.0, 1.0)
			_torre(Vector2(1380, 1080), 300.0, 820.0)
		"mar":
			_mar(820.0, 1.0)
		"beira":
			_mar(960.0, 0.8)
			_torre(Vector2(260, 1080), 460.0, 560.0)


func _mar(nivel: float, forca: float) -> void:
	var pontos := PackedVector2Array([Vector2(-20, ALTURA + 20)])
	for i in 49:
		var x := i * 40.0
		pontos.append(Vector2(x, nivel + sin(i * 0.9) * 14.0 * forca))
	pontos.append(Vector2(LARGURA + 20, ALTURA + 20))
	draw_colored_polygon(pontos, Color(cor, 0.85))
	for fila in 3:   # cristas das ondas em traço de cerâmica
		var y := nivel + 50.0 + fila * 55.0
		for i in 16:
			var x := i * 130.0 + fila * 45.0
			draw_arc(Vector2(x, y), 26.0, PI, TAU, 10, Color(Paleta.TERRACOTA_CLARA, 0.35), 4.0)


func _torre(base: Vector2, largura: float, altura: float) -> void:
	var topo := base.y - altura
	draw_rect(Rect2(base.x - largura / 2.0, topo, largura, altura), cor)
	for i in 5:   # ameias
		draw_rect(Rect2(base.x - largura / 2.0 + i * largura / 4.5, topo - 46.0, largura / 9.0, 48.0), cor)
	for i in 3:   # janelas
		draw_rect(Rect2(base.x - 16.0, topo + 160.0 + i * 190.0, 32.0, 80.0), Color(Paleta.TERRACOTA_ESCURA, 0.9))


## O Labirinto: uma grega (meandro) grossa, como numa faixa de vaso.
func _grega(area: Rect2, voltas: int) -> void:
	draw_rect(area, cor)
	var passo := area.size.x / voltas
	var traco := passo * 0.12
	var claro := Color(Paleta.TERRACOTA, 1.0)
	for i in voltas:
		var x := area.position.x + i * passo + passo * 0.15
		var y := area.position.y + area.size.y * 0.18
		var a := passo * 0.7
		var h := area.size.y * 0.64
		draw_rect(Rect2(x, y, a, traco), claro)
		draw_rect(Rect2(x + a - traco, y, traco, h), claro)
		draw_rect(Rect2(x + a * 0.3, y + h - traco, a * 0.7, traco), claro)
		draw_rect(Rect2(x + a * 0.3, y + h * 0.4, traco, h * 0.6), claro)
		draw_rect(Rect2(x + a * 0.3, y + h * 0.4, a * 0.4, traco), claro)
		draw_rect(Rect2(x, y, traco, h), claro)

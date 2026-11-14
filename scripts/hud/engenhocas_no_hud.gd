class_name EngenhocasNoHud
extends Control
## Os dois espaços de engenhoca no HUD (Q e E): o desenho da engenhoca, a tecla, e a recarga
## como um setor escuro que vai abrindo, com os segundos que faltam. Vazio fica só a moldura.

const LADO := 104.0
const ESPACO := 18.0
const COR_DO_CONTORNO := Paleta.FIGURA_NEGRA
const COR_DO_FUNDO := Color(Paleta.FIGURA_NEGRA, 0.7)
const COR_DA_TECLA := Paleta.TERRACOTA
const COR_DO_BRONZE := Paleta.BRONZE
const TECLAS := ["Q", "E"]

var _pulso: Array[float] = [0.0, 0.0]


func _ready() -> void:
	custom_minimum_size = Vector2(LADO * 2.0 + ESPACO, LADO + 16.0)
	Partida.engenhoca_recebida.connect(func(_tipo: Engenhocas.Tipo, espaco: int) -> void: _pulso[espaco] = 1.0)


func _process(delta: float) -> void:
	for i in _pulso.size():
		_pulso[i] = maxf(0.0, _pulso[i] - delta * 1.5)
	queue_redraw()


func _draw() -> void:
	var fonte := get_theme_default_font()
	for espaco in 2:
		var canto := Vector2(espaco * (LADO + ESPACO), 16.0)
		var caixa := Rect2(canto, Vector2(LADO, LADO))
		var tipo := Partida.engenhocas.no_espaco(espaco)
		# Espaço vazio não aparece (G-031): antes eram dois quadrados escuros desde o primeiro
		# segundo, antes de o jogador saber o que é engenhoca.
		if tipo == Engenhocas.Tipo.NENHUMA:
			continue
		draw_rect(caixa, COR_DO_FUNDO)
		var centro := caixa.get_center()
		if tipo != Engenhocas.Tipo.NENHUMA:
			_desenhar(tipo, centro, 1.0 + _pulso[espaco] * 0.3)
			var fracao := Partida.engenhocas.fracao_da_recarga(espaco)
			if fracao > 0.0:
				_setor(centro, LADO * 0.47, fracao, Color(Paleta.FIGURA_NEGRA, 0.75))
				var segundos := "%d" % ceili(Partida.engenhocas.recarga_restante(espaco))
				draw_string_outline(fonte, centro + Vector2(-40, 14), segundos, HORIZONTAL_ALIGNMENT_CENTER, 80, TemaDoJogo.DESTAQUE, 8, COR_DO_CONTORNO)
				draw_string(fonte, centro + Vector2(-40, 14), segundos, HORIZONTAL_ALIGNMENT_CENTER, 80, TemaDoJogo.DESTAQUE, Paleta.CREME)
		draw_rect(caixa, COR_DO_CONTORNO, false, 4.0)
		if _pulso[espaco] > 0.0:
			draw_rect(caixa.grow(6.0 * _pulso[espaco]), Color(Paleta.DOURADO_CLARO, _pulso[espaco]), false, 4.0)
		# A tecla, num canto, como uma tecla de cerâmica.
		var tecla := Rect2(canto + Vector2(-10, -14), Vector2(38, 38))
		draw_rect(tecla, COR_DA_TECLA)
		draw_rect(tecla, COR_DO_CONTORNO, false, 3.0)
		draw_string(fonte, tecla.position + Vector2(0, 29), TECLAS[espaco], HORIZONTAL_ALIGNMENT_CENTER, 38, TemaDoJogo.LEGENDA, COR_DO_CONTORNO)


func _desenhar(tipo: Engenhocas.Tipo, c: Vector2, escala: float) -> void:
	draw_set_transform(c, 0.0, Vector2.ONE * escala)
	match tipo:
		Engenhocas.Tipo.GANCHO:
			draw_line(Vector2(0, -34), Vector2(0, 10), COR_DO_BRONZE, 7.0)
			draw_arc(Vector2(-12, 10), 12.0, 0.0, PI, 12, COR_DO_BRONZE, 7.0)
			draw_line(Vector2(-24, 10), Vector2(-20, 0), COR_DO_BRONZE, 7.0)
			draw_circle(Vector2(0, -36), 7.0, COR_DO_BRONZE)
			draw_arc(Vector2(0, -36), 7.0, 0.0, TAU, 12, COR_DO_CONTORNO, 2.0)
		Engenhocas.Tipo.ESCUDO_DE_BRONZE:
			draw_circle(Vector2.ZERO, 34.0, COR_DO_BRONZE)
			draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 32, COR_DO_CONTORNO, 3.0)
			draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 32, Paleta.BRONZE_ESCURO, 3.0)
			draw_circle(Vector2.ZERO, 9.0, Paleta.DOURADO_CLARO)
		Engenhocas.Tipo.MOLA:
			draw_rect(Rect2(-30, -34, 60, 10), Paleta.TERRACOTA_ESCURA)
			var zigue := PackedVector2Array()
			for k in 7:
				zigue.append(Vector2(-18.0 if k % 2 else 18.0, -22.0 + k * 7.0))
			draw_polyline(zigue, COR_DO_BRONZE, 6.0)
			draw_rect(Rect2(-22, 24, 44, 9), Paleta.TERRACOTA_ESCURA)
		Engenhocas.Tipo.BONECO_DE_CERA:
			var cera := Paleta.CREME
			draw_colored_polygon(PackedVector2Array([Vector2(-18, 32), Vector2(18, 32), Vector2(9, -6), Vector2(-9, -6)]), cera)
			draw_circle(Vector2(0, -18), 13.0, cera)
			draw_arc(Vector2(0, -18), 13.0, 0.0, TAU, 16, COR_DO_CONTORNO, 2.0)
			draw_line(Vector2(0, -31), Vector2(0, -38), COR_DO_CONTORNO, 3.0)
	draw_set_transform(Vector2.ZERO)


## Setor que falta recarregar: começa cheio e vai abrindo no sentido do relógio.
func _setor(c: Vector2, raio: float, fracao: float, cor: Color) -> void:
	var pontos := PackedVector2Array([c])
	var passos := 32
	for i in passos + 1:
		var angulo := -PI / 2.0 + TAU * (1.0 - fracao) + TAU * fracao * i / passos
		pontos.append(c + Vector2(cos(angulo), sin(angulo)) * raio)
	draw_colored_polygon(pontos, cor)

class_name FiguraDeVaso
extends Control
## Uma figura parada no estilo dos vasos gregos de figura negra (2026-11-17, no lugar dos recortes
## de fotos de vasos da abertura, que liam como borrão: Gabriel achou "imagens sem sentido"). Tudo
## desenhado aqui, só com formas: silhueta de tinta preta, com os traços incisos (riscos finos cor
## de terracota sobre o preto, como o oleiro riscava o verniz) nas dobras da roupa e nas penas.
## Personagens PARADOS (decisão L): a pose é fixa; o que se mexe é a câmera, a luz e as partículas.
## Desenha numa caixa de 200 × 240 (os pés em y = 230) e escala para o `size` do Control.
##
## Poses (`pose`):
##   dedalo_de_pe          Dédalo, barba, túnica longa, de pé;
##   dedalo_olhando_acima  Dédalo de pé, a cabeça para cima, um braço apontando o céu;
##   dedalo_trabalhando    Dédalo sentado no banco, prendendo penas numa asa no colo;
##   dedalo_com_asas       Dédalo de pé com as asas abertas, um braço apontando (o conselho);
##   dedalo_voando         Dédalo voando, de lado;
##   icaro_menino          Ícaro menino, de pé, túnica curta;
##   icaro_com_asas        Ícaro de pé, asas abertas, olhando para cima;
##   icaro_saltando        Ícaro saltando, corpo inclinado para a frente, asas abertas;
##   icaro_voando          Ícaro voando, de lado, asas para cima;
##   icaro_caindo          Ícaro caindo de costas, asas desfeitas, penas soltas;
##   rei_no_trono          o rei Minos sentado no trono, com cetro e coroa;
##   passaro               um pássaro de asas abertas.
## `asas_de_ouro`: as asas em dourado (o final secreto). `espelhar`: vira para o outro lado.

const CAIXA := Vector2(200.0, 240.0)

var pose := "dedalo_de_pe"
var tinta := Paleta.FIGURA_NEGRA
var inciso := Paleta.TERRACOTA
var asas_de_ouro := false
var espelhar := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var escala := minf(size.x / CAIXA.x, size.y / CAIXA.y)
	var meio := (size - CAIXA * escala) / 2.0
	var lado := -1.0 if espelhar else 1.0
	draw_set_transform(meio + Vector2(CAIXA.x * escala if espelhar else 0.0, 0.0), 0.0, Vector2(escala * lado, escala))
	match pose:
		"dedalo_de_pe":
			_pessoa(_esqueleto(Vector2(100, 70), 0.0, [-70, -95], [70, 95], 0.0), true, true, 1.0)
		"dedalo_olhando_acima":
			_pessoa(_esqueleto(Vector2(100, 70), -35.0, [-60, -100], [205, 160], 0.0), true, true, 1.0)
		"dedalo_trabalhando":
			_banco(Vector2(92, 170))
			_pessoa(_sentado(Vector2(92, 98)), true, true, 1.0)
			_asa(Vector2(132, 150), -15.0, 70.0, 0.75, false)
		"dedalo_com_asas":
			var e := _esqueleto(Vector2(100, 70), 0.0, [-35, -60], [160, 175], 0.0)
			_asa(e["ombro"] + Vector2(-6, 6), 200.0, 100.0, 1.0, asas_de_ouro)
			_asa(e["ombro"] + Vector2(6, 6), -20.0, 100.0, 1.0, asas_de_ouro)
			_pessoa(e, true, true, 1.0)
		"dedalo_voando":
			_voando(Vector2(100, 120), true, 1.0)
		"icaro_menino":
			draw_set_transform(meio + Vector2(CAIXA.x * escala if espelhar else 0.0, 0.0) + Vector2(0, 70) * escala, 0.0, Vector2(escala * lado, escala) * 0.7)
			_pessoa(_esqueleto(Vector2(100, 70), 0.0, [-60, -80], [60, 80], 0.0), false, false, 1.0)
		"icaro_com_asas":
			var e := _esqueleto(Vector2(100, 72), -15.0, [-120, -150], [120, 150], 0.0)
			_asa(e["ombro"] + Vector2(-6, 4), 205.0, 110.0, 1.0, asas_de_ouro)
			_asa(e["ombro"] + Vector2(6, 4), -25.0, 110.0, 1.0, asas_de_ouro)
			_pessoa(e, false, false, 1.0)
		"icaro_saltando":
			var e := _esqueleto(Vector2(118, 80), 10.0, [-150, -170], [-20, -10], 20.0)
			_asa(e["ombro"] + Vector2(-4, 4), 235.0, 115.0, 1.0, asas_de_ouro)
			_asa(e["ombro"] + Vector2(4, 4), 290.0, 115.0, 1.0, asas_de_ouro)
			_pessoa(e, false, false, 1.0)
		"icaro_voando":
			_voando(Vector2(100, 120), false, 1.0)
		"icaro_caindo":
			_caindo(Vector2(100, 120))
		"rei_no_trono":
			_trono(Vector2(100, 150))
			var s := _sentado(Vector2(100, 92))
			s["mao_d"] = s["ombro"] + Vector2(40, -20)
			s["cotovelo_d"] = s["ombro"] + Vector2(26, 10)
			_pessoa(s, true, true, 1.0)
			draw_line(s["mao_d"] + Vector2(0, -60), s["mao_d"] + Vector2(0, 80), tinta, 5.0)   # o cetro
			draw_circle(s["mao_d"] + Vector2(0, -64), 7.0, tinta)
			_coroa(s["cabeca"])
		"passaro":
			_passaro(Vector2(100, 120), 1.0)
	draw_set_transform(Vector2.ZERO)


# --- o corpo ---------------------------------------------------------------------------------

## Um esqueleto de pé: cabeça em `cabeca`, cabeça inclinada `olhar` graus, braços dados por dois
## ângulos (ombro → cotovelo, cotovelo → mão; 0 = para baixo, positivo = para a frente),
## inclinação do corpo `inclina` graus.
func _esqueleto(cabeca: Vector2, olhar: float, braco_tras: Array, braco_frente: Array, inclina: float) -> Dictionary:
	var e := {}
	var giro := deg_to_rad(inclina)
	var de_pe := func(p: Vector2) -> Vector2: return cabeca + (p - cabeca).rotated(giro)
	e["olhar"] = olhar
	e["cabeca"] = cabeca
	e["ombro"] = de_pe.call(cabeca + Vector2(0, 30))
	e["quadril"] = de_pe.call(cabeca + Vector2(0, 92))
	e["joelho_e"] = de_pe.call(cabeca + Vector2(-8, 128))
	e["pe_e"] = de_pe.call(cabeca + Vector2(-14, 160))
	e["joelho_d"] = de_pe.call(cabeca + Vector2(10, 128))
	e["pe_d"] = de_pe.call(cabeca + Vector2(16, 160))
	e["cotovelo_e"] = e["ombro"] + Vector2.DOWN.rotated(deg_to_rad(braco_tras[0]) + giro) * 30.0
	e["mao_e"] = e["cotovelo_e"] + Vector2.DOWN.rotated(deg_to_rad(braco_tras[1]) + giro) * 28.0
	e["cotovelo_d"] = e["ombro"] + Vector2.DOWN.rotated(deg_to_rad(-braco_frente[0]) + giro) * 30.0
	e["mao_d"] = e["cotovelo_d"] + Vector2.DOWN.rotated(deg_to_rad(-braco_frente[1]) + giro) * 28.0
	return e


func _sentado(cabeca: Vector2) -> Dictionary:
	var e := _esqueleto(cabeca, 12.0, [-20, -40], [40, 80], 0.0)
	e["quadril"] = cabeca + Vector2(-6, 80)
	e["joelho_e"] = e["quadril"] + Vector2(36, 2)
	e["joelho_d"] = e["quadril"] + Vector2(40, 4)
	e["pe_e"] = e["joelho_e"] + Vector2(-2, 42)
	e["pe_d"] = e["joelho_d"] + Vector2(6, 42)
	return e


## A pessoa inteira: túnica, braços, pernas, cabeça (com barba, para os adultos) e os riscos incisos.
func _pessoa(e: Dictionary, longa: bool, barba: bool, _forca: float) -> void:
	var ombro: Vector2 = e["ombro"]
	var quadril: Vector2 = e["quadril"]
	var lado := (quadril - ombro).orthogonal().normalized()
	var barra: Vector2 = (e["joelho_e"] + e["joelho_d"]) / 2.0
	if longa:
		barra = (e["pe_e"] + e["pe_d"]) / 2.0 + Vector2(0, -6)
	# pernas atrás da túnica
	for k in ["e", "d"]:
		_membro(quadril, e["joelho_" + k], e["pe_" + k], 7.0)
		draw_circle(e["pe_" + k] + Vector2(3, 1), 5.0, tinta)
	# túnica: dos ombros à barra, abrindo
	var abre := 30.0 if longa else 24.0
	var tunica := PackedVector2Array([ombro + lado * 15.0, ombro - lado * 15.0,
		quadril - lado * 17.0, barra - lado * abre * 0.5 + (barra - quadril).orthogonal().normalized() * -abre * 0.5,
		barra + lado * abre * 0.5, quadril + lado * 17.0])
	tunica = PackedVector2Array([ombro + lado * 15.0, ombro - lado * 15.0, quadril - lado * 17.0,
		barra - lado * abre, barra + lado * abre, quadril + lado * 17.0])
	draw_colored_polygon(tunica, tinta)
	# dobras da túnica e o cinto, em inciso
	draw_line(quadril - lado * 16.0, quadril + lado * 16.0, inciso, 2.0)
	for f in [-0.5, 0.0, 0.5]:
		draw_line(quadril + lado * 17.0 * f + (barra - quadril) * 0.15, barra + lado * abre * f * 0.9, inciso, 1.5)
	# braços (por cima da túnica)
	for k in ["e", "d"]:
		_membro(ombro + lado * (12.0 if k == "e" else -12.0) * 0.6, e["cotovelo_" + k], e["mao_" + k], 6.0)
		draw_circle(e["mao_" + k], 5.0, tinta)
	# pescoço e cabeça
	var cabeca: Vector2 = e["cabeca"]
	draw_line(ombro, cabeca, tinta, 9.0)
	_cabeca(cabeca, e.get("olhar", 0.0), barba)


func _membro(de: Vector2, meio: Vector2, ate: Vector2, grossura: float) -> void:
	draw_line(de, meio, tinta, grossura * 2.0)
	draw_line(meio, ate, tinta, grossura * 1.7)
	draw_circle(meio, grossura, tinta)


## A cabeça de perfil (olhando para +x), girada `olhar` graus (negativo = para cima): crânio, nariz,
## cabelo; o olho e a orelha em inciso; barba nos adultos.
func _cabeca(c: Vector2, olhar: float, barba: bool) -> void:
	var giro := deg_to_rad(olhar)
	var g := func(p: Vector2) -> Vector2: return c + p.rotated(giro)
	draw_circle(c, 15.0, tinta)
	draw_colored_polygon(PackedVector2Array([g.call(Vector2(10, -6)), g.call(Vector2(22, 3)), g.call(Vector2(12, 6))]), tinta)   # nariz
	if barba:
		draw_colored_polygon(PackedVector2Array([g.call(Vector2(-6, 6)), g.call(Vector2(14, 8)), g.call(Vector2(10, 24)),
			g.call(Vector2(0, 30)), g.call(Vector2(-8, 16))]), tinta)
	# cabelo preso atrás
	draw_circle(g.call(Vector2(-14, 4)), 8.0, tinta)
	draw_arc(c, 11.0, PI * 0.95 + giro, PI * 1.55 + giro, 8, inciso, 1.5)   # a linha do cabelo
	draw_circle(g.call(Vector2(7, -3)), 2.2, inciso)   # o olho


func _coroa(c: Vector2) -> void:
	for i in 4:
		var x := -12.0 + i * 8.0
		draw_colored_polygon(PackedVector2Array([c + Vector2(x - 4, -12), c + Vector2(x, -26), c + Vector2(x + 4, -12)]), tinta)


## Uma asa de penas e cera, como nos vasos: o corpo cheio da asa (o braço e as penas curtas) e as
## penas longas na borda de fuga, a partir de `raiz`, apontando `angulo` graus (0 = para +x,
## positivo = para baixo), com `tamanho` de comprimento e `abertura` (1 = leque normal).
func _asa(raiz: Vector2, angulo: float, tamanho: float, abertura: float, de_ouro: bool) -> void:
	var cor := Paleta.DOURADO if de_ouro else tinta
	var risco := Paleta.DOURADO_CLARO if de_ouro else inciso
	var penas := 7
	var base := Vector2.RIGHT.rotated(deg_to_rad(angulo))
	var de := -8.0 * abertura
	var ate := 58.0 * abertura
	# o corpo da asa: um setor cheio até 55% do comprimento
	var corpo := PackedVector2Array([raiz])
	for k in 9:
		var rumo := base.rotated(deg_to_rad(lerpf(de, ate, k / 8.0)))
		corpo.append(raiz + rumo * tamanho * lerpf(0.62, 0.42, k / 8.0))
	draw_colored_polygon(corpo, cor)
	# as penas longas, largas, saindo da borda do corpo
	for i in penas:
		var f := float(i) / (penas - 1)
		var rumo := base.rotated(deg_to_rad(lerpf(de, ate, f)))
		var comprimento := tamanho * lerpf(1.0, 0.6, f)
		var largura := tamanho * 0.085
		var meio := raiz + rumo * comprimento * 0.55
		var lado := rumo.orthogonal() * largura
		draw_colored_polygon(PackedVector2Array([meio + lado, raiz + rumo * comprimento * 0.92 + lado * 0.7,
			raiz + rumo * comprimento, raiz + rumo * comprimento * 0.92 - lado * 0.7, meio - lado]), cor)
		draw_line(meio, raiz + rumo * (comprimento - 6.0), risco, 1.5)   # a haste
	# a fileira de cera e as penas curtas, em inciso
	for k in 3:
		draw_arc(raiz, tamanho * (0.2 + 0.13 * k), deg_to_rad(angulo + de) , deg_to_rad(angulo + ate), 10, risco, 1.5)


func _voando(c: Vector2, barba: bool, _forca: float) -> void:
	# o corpo deitado, de lado, braços abertos nas asas, pernas juntas para trás
	var cabeca := c + Vector2(48, -6)
	var ombro := c + Vector2(26, 0)
	var quadril := c + Vector2(-30, 6)
	_asa(ombro + Vector2(-4, -2), 188.0, 150.0, 1.55, asas_de_ouro)   # a de trás, abrindo para trás e para cima
	_membro(quadril, quadril + Vector2(-34, 6), quadril + Vector2(-66, 14), 7.0)
	_membro(quadril, quadril + Vector2(-32, 12), quadril + Vector2(-62, 24), 7.0)
	draw_colored_polygon(PackedVector2Array([ombro + Vector2(0, -14), ombro + Vector2(0, 14), quadril + Vector2(-14, 18), quadril + Vector2(-10, -12)]), tinta)
	draw_line(quadril + Vector2(0, -10), quadril + Vector2(0, 14), inciso, 2.0)
	draw_line(ombro, cabeca, tinta, 10.0)
	_cabeca(cabeca, -10.0, barba)
	_asa(ombro + Vector2(4, 2), 212.0, 140.0, 1.35, asas_de_ouro)   # a da frente


func _caindo(c: Vector2) -> void:
	# de costas, cabeça para baixo, braços para o alto, a asa desfeita e penas soltas
	var e := _esqueleto(c + Vector2(0, 60), 150.0, [170, 190], [160, 200], 165.0)
	_asa(e["ombro"] + Vector2(0, -4), 120.0, 70.0, 0.5, false)
	_pessoa(e, false, false, 1.0)
	for i in 6:
		var p := c + Vector2(-70 + i * 30.0, -80 + (i % 3) * 26.0)
		var rumo := Vector2.RIGHT.rotated(i * 1.3)
		draw_colored_polygon(PackedVector2Array([p - rumo * 14.0, p + rumo.orthogonal() * 4.0, p + rumo * 14.0, p - rumo.orthogonal() * 4.0]), tinta)
		draw_line(p - rumo * 11.0, p + rumo * 11.0, inciso, 1.0)


func _passaro(c: Vector2, _forca: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-34, 4), c + Vector2(30, -4), c + Vector2(44, 0), c + Vector2(30, 6), c + Vector2(-20, 10)]), tinta)
	draw_circle(c + Vector2(34, -2), 7.0, tinta)
	draw_colored_polygon(PackedVector2Array([c + Vector2(40, -2), c + Vector2(52, 1), c + Vector2(40, 3)]), tinta)
	_asa(c + Vector2(0, 0), 250.0, 70.0, 0.9, false)
	_asa(c + Vector2(4, 2), 290.0, 66.0, 0.9, false)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-30, 4), c + Vector2(-56, -6), c + Vector2(-52, 12)]), tinta)   # cauda


func _banco(c: Vector2) -> void:
	draw_rect(Rect2(c + Vector2(-28, 0), Vector2(56, 8)), tinta)
	draw_line(c + Vector2(-22, 8), c + Vector2(-26, 58), tinta, 5.0)
	draw_line(c + Vector2(22, 8), c + Vector2(26, 58), tinta, 5.0)


func _trono(c: Vector2) -> void:
	draw_rect(Rect2(c + Vector2(-40, -90), Vector2(10, 168)), tinta)   # o espaldar
	draw_circle(c + Vector2(-35, -94), 8.0, tinta)
	draw_rect(Rect2(c + Vector2(-40, 0), Vector2(80, 10)), tinta)
	draw_line(c + Vector2(-34, 10), c + Vector2(-38, 78), tinta, 6.0)
	draw_line(c + Vector2(34, 10), c + Vector2(38, 78), tinta, 6.0)
	draw_line(c + Vector2(-36, 40), c + Vector2(36, 40), inciso, 2.0)

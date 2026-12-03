extends CasoDeTeste
## Item 10 de 2026-11-17 (Gabriel): "o raio que gira no chefe (fase 4, ascensão) é IMPOSSÍVEL de
## evitar: tem de haver um jeito de não tomar dano". Pedido: sempre esquivável e legível, com o
## aviso na fonte antes do golpe e um caminho seguro em todo instante.

const AVISO_MINIMO := 0.8          ## segundos de aviso na fonte antes de qualquer feixe acender
const QUADRO := 1.0 / 60.0
const FOLGA_DO_CORPO := 0.35       ## o corpo de Ícaro (raio) além da metade do feixe


func teste_todo_feixe_acende_depois_de_um_aviso_na_fonte_de_pelo_menos_0_8_s() -> void:
	var aviso_seguido := 0.0
	var acenderam := 0
	var anterior := FeixesDoSol.Estado.APAGADO
	for i in 60 * 40:
		var agora := FeixesDoSol.estado(i * QUADRO)
		if agora == FeixesDoSol.Estado.ACESO and anterior != FeixesDoSol.Estado.ACESO:
			acenderam += 1
			verdadeiro(aviso_seguido >= AVISO_MINIMO, "aos %.2f s os feixes acenderam depois de só %.2f s de aviso" % [i * QUADRO, aviso_seguido])
		aviso_seguido = aviso_seguido + QUADRO if agora == FeixesDoSol.Estado.AVISO else 0.0
		anterior = agora
	verdadeiro(acenderam >= 5, "em 40 s os feixes acendem várias vezes (%d)" % acenderam)


func teste_entre_duas_janelas_os_feixes_apagam() -> void:
	var apagado := false
	for i in int(FeixesDoSol.ciclo() / QUADRO):
		if FeixesDoSol.estado(i * QUADRO) == FeixesDoSol.Estado.APAGADO:
			apagado = true
	verdadeiro(apagado, "o ciclo tem uma parte apagada")


## Em toda janela, de toda plataforma da ascensão e do alto, sobra um lugar a um pulo que nenhum
## feixe toca do primeiro ao último quadro aceso (conferido aqui quadro a quadro, com a geometria do
## próprio teste).
func teste_em_toda_janela_sobra_um_lugar_seguro_a_um_pulo() -> void:
	var plataformas := _plataformas()
	var janelas := 0
	var ameacou := 0
	for semente in 40:
		var sorteio := RandomNumberGenerator.new()
		sorteio.seed = semente + 1
		for piso: float in _pisos():
			var centro := _coracao(piso)
			var lugares := FeixesDoSol.lugares_perto(piso, plataformas, Plataforma.LARGURA_DA_CENA)
			verdadeiro(not lugares.is_empty(), "há lugares perto do piso %.1f" % piso)
			var angulo := FeixesDoSol.escolher_angulo(sorteio, centro, lugares)
			var algum := false
			for lugar: Vector3 in lugares:
				if _livre_a_janela_toda(centro, angulo, lugar):
					algum = true
			verdadeiro(algum, "semente %d, piso %.1f: nenhum lugar a um pulo escapa da janela (ângulo %.2f)" % [semente, piso, angulo])
			janelas += 1
			if not _livre_a_janela_toda(centro, angulo, Vector3(_x_do_piso(piso, plataformas), piso + 0.8, 0.0)):
				ameacou += 1
	# os feixes continuam sendo perigo: em boa parte das janelas, ficar parado onde está leva o golpe
	verdadeiro(float(ameacou) / janelas >= 0.15, "ficar parado leva o golpe em %d de %d janelas" % [ameacou, janelas])


func _livre_a_janela_toda(centro: Vector3, angulo: float, ponto: Vector3) -> bool:
	for i in int(Ajustes.FEIXES_ACESOS / QUADRO) + 1:
		var giro := angulo + Ajustes.GIRO_DOS_FEIXES * i * QUADRO
		for k in Ajustes.FEIXES_GIRANDO:
			var a := giro + TAU * k / Ajustes.FEIXES_GIRANDO
			var rumo := Vector3(cos(a), sin(a), 0.0)
			var ao_longo := (ponto - centro).dot(rumo)
			if ao_longo > 0.0 and (ponto - centro - rumo * ao_longo).length() <= Ajustes.LARGURA_DO_FEIXE / 2.0 + FOLGA_DO_CORPO:
				return false
	return true


func _plataformas() -> Array:
	var lista := ChefeSol.plataformas_da_ascensao()
	var alto := ChefeSol.ALTURA_DA_ASCENSAO + ChefeSol.DEGRAU_DA_ASCENSAO
	for x: float in Ajustes.CHAO_DA_ARENA:
		lista.append({"tipo": "fixa", "x": x, "y": alto})
	return lista


func _pisos() -> Array:
	var lista := [0.0]
	for p: Dictionary in ChefeSol.plataformas_da_ascensao():
		lista.append(p["y"])
	lista.append(ChefeSol.ALTURA_DA_ASCENSAO + ChefeSol.DEGRAU_DA_ASCENSAO)
	return lista


func _x_do_piso(piso: float, plataformas: Array) -> float:
	for p: Dictionary in plataformas:
		if is_equal_approx(p["y"], piso):
			return p["x"]
	return 0.0


## Onde o coração fica com Ícaro naquele piso (a regra da batalha: acima da câmera, até o alto).
func _coracao(piso: float) -> Vector3:
	var alto := ChefeSol.ALTURA_DA_ASCENSAO + ChefeSol.DEGRAU_DA_ASCENSAO
	var camera_y := CameraDaSubida.passo_na_arena(0.0, piso, CameraDaSubida.meia_altura_na_arena(), 0.0)
	return Vector3(0.0, minf(alto + Ajustes.CORACAO_ACIMA_DO_ALTO, camera_y + Ajustes.CORACAO_ACIMA_DA_CAMERA), 0.0)

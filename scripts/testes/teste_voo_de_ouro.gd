extends CasoDeTeste
## O Voo de Ouro com a câmera atrás (decisão 3 de 2026-11-27): Ícaro avança sozinho rumo ao coração
## do Sol, as teclas desviam para cima, baixo e os lados, as ondas da supernova vêm como anéis com
## um vão; bater fora do vão empurra para trás e não mata; chegar ao coração termina o voo.
## VooDeOuro.new(distancia, semente); avancar(delta, rumo) devolve os eventos do quadro.

const QUADRO := 1.0 / 60.0


## Roda o voo até chegar (ou até `limite` segundos); `piloto` dá o rumo a cada quadro.
func _voar(voo: VooDeOuro, piloto: Callable, limite := 60.0) -> Dictionary:
	var tempo := 0.0
	var empurroes := 0
	while tempo < limite:
		var eventos := voo.avancar(QUADRO, piloto.call(voo))
		tempo += QUADRO
		empurroes += eventos.count("empurrou")
		if "chegou" in eventos:
			return {"chegou": true, "tempo": tempo, "empurroes": empurroes}
	return {"chegou": false, "tempo": tempo, "empurroes": empurroes}


func teste_sem_tocar_em_nada_icaro_avanca_sozinho_e_chega_ao_coracao() -> void:
	var voo := VooDeOuro.new(80.0, 1)
	var fim := _voar(voo, func(_v: VooDeOuro) -> Vector2: return Vector2.ZERO)
	verdadeiro(fim["chegou"], "chegou ao coração (em %.1f s)" % fim["tempo"])
	verdadeiro(voo.chegou(), "e o voo diz que chegou")


func teste_as_teclas_desviam_para_os_lados_e_para_cima_sem_sair_do_corredor() -> void:
	var voo := VooDeOuro.new(80.0, 1)
	for i in 60:   # 1 s para a direita
		voo.avancar(QUADRO, Vector2.RIGHT)
	verdadeiro(voo.posicao.x > 2.0, "a direita desvia para a direita (x %.1f m)" % voo.posicao.x)
	for i in 60:   # 1 s para cima
		voo.avancar(QUADRO, Vector2(0.0, 1.0))   # o eixo das teclas: y positivo é para cima
	verdadeiro(voo.posicao.y > 2.0, "W/seta para cima sobe (y %.1f m)" % voo.posicao.y)
	for i in 600:  # 10 s segurando a direita
		voo.avancar(QUADRO, Vector2.RIGHT)
	verdadeiro(Vector2(voo.posicao.x, voo.posicao.y).length() <= Ajustes.RAIO_DO_CORREDOR + 0.001,
		"não passa da borda do corredor (%.2f m do eixo)" % Vector2(voo.posicao.x, voo.posicao.y).length())


func teste_a_onda_e_um_anel_com_um_vao_so_passa_quem_vai_pelo_vao() -> void:
	var vao := 0.0   # o vão aberto à direita do eixo
	verdadeiro(not VooDeOuro.onda_acerta(Vector2(3.0, 0.0), vao), "no meio do vão, passa")
	verdadeiro(not VooDeOuro.onda_acerta(Vector2(3.0, 1.0), vao), "na beira de dentro do vão (18°), passa")
	verdadeiro(VooDeOuro.onda_acerta(Vector2(-3.0, 0.0), vao), "do outro lado, bate")
	verdadeiro(VooDeOuro.onda_acerta(Vector2(0.0, 3.0), vao), "em cima (90° do vão), bate")
	verdadeiro(VooDeOuro.onda_acerta(Vector2(0.1, 0.0), vao), "parado no eixo, bate: o miolo é fechado")
	verdadeiro(not VooDeOuro.onda_acerta(Vector2(0.0, -3.0), -PI / 2.0), "o vão pode estar embaixo")


func teste_a_onda_que_bate_empurra_para_tras_e_o_voo_continua() -> void:
	var voo := VooDeOuro.new(80.0, 1)
	var antes := 0.0
	var depois := 0.0
	var empurrou := false
	for i in 60 * 8:   # 8 s parado no eixo: o miolo é fechado, a primeira onda bate
		antes = voo.posicao.z
		var eventos := voo.avancar(QUADRO, Vector2.ZERO)
		if "empurrou" in eventos:
			empurrou = true
			for j in 12:
				voo.avancar(QUADRO, Vector2.ZERO)
			depois = voo.posicao.z
			break
	verdadeiro(empurrou, "uma onda bateu em quem ficou parado no eixo")
	verdadeiro(depois > antes, "e empurrou para trás (z %.2f → %.2f)" % [antes, depois])
	var fim := _voar(voo, func(_v: VooDeOuro) -> Vector2: return Vector2.ZERO)
	verdadeiro(fim["chegou"], "o voo continua e chega ao coração (em mais %.1f s, %d empurrões)" % [fim["tempo"], fim["empurroes"]])


## O piloto que mira o vão da próxima onda (a que ainda não passou por ele).
func _pelo_vao(voo: VooDeOuro) -> Vector2:
	var aqui := Vector2(voo.posicao.x, voo.posicao.y)
	for onda: Dictionary in voo.ondas:
		if onda["z"] < voo.posicao.z:
			var alvo := Vector2.from_angle(onda["vao"]) * 3.0
			return (alvo - aqui).limit_length(1.0) if aqui.distance_to(alvo) > 0.3 else Vector2.ZERO
	return Vector2.ZERO


func teste_quem_passa_pelos_vaos_nao_e_empurrado_e_o_voo_dura_15_a_20_s() -> void:
	for semente in [1, 2, 3]:
		var voo := VooDeOuro.new(Ajustes.DISTANCIA_DO_VOO, semente)
		var fim := _voar(voo, _pelo_vao)
		verdadeiro(fim["chegou"] and fim["empurroes"] == 0, "semente %d: chegou sem ser empurrado (%d empurrões)" % [semente, fim["empurroes"]])
		verdadeiro(fim["tempo"] >= 15.0 and fim["tempo"] <= 20.0, "semente %d: o voo dura de 15 a 20 s (%.1f s)" % [semente, fim["tempo"]])

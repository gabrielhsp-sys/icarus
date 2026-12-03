extends CasoDeTeste
## O Voo de Ouro na vertical (decisões 2 e 3 de Gabriel, 2026-11-27): Ícaro sobe sozinho rumo ao
## coração do Sol, no alto; A/D (ou setas) movem para os lados; as ondas da supernova descem como
## faixas horizontais com um vão; bater fora do vão empurra para baixo e atrasa, sem ferir e sem
## matar; chegar ao coração termina o voo. VooDeOuro.new(altura, semente); avancar(delta, lado)
## devolve os eventos do quadro.

const QUADRO := 1.0 / 60.0


## Roda o voo até chegar (ou até `limite` segundos); `piloto` dá o lado (−1 a 1) a cada quadro.
func _voar(voo: VooDeOuro, piloto: Callable, limite := 90.0) -> Dictionary:
	var tempo := 0.0
	var empurroes := 0
	while tempo < limite:
		var eventos := voo.avancar(QUADRO, piloto.call(voo))
		tempo += QUADRO
		empurroes += eventos.count("empurrou")
		if "chegou" in eventos:
			return {"chegou": true, "tempo": tempo, "empurroes": empurroes}
	return {"chegou": false, "tempo": tempo, "empurroes": empurroes}


func teste_sem_tocar_em_nada_icaro_sobe_sozinho_e_chega_ao_coracao() -> void:
	var voo := VooDeOuro.new(60.0, 1, false)   # sem ondas: só a subida
	for i in 60:
		voo.avancar(QUADRO, 0.0)
	verdadeiro(voo.posicao.y > 3.0 and absf(voo.posicao.x) < 0.001, "em 1 s subiu sozinho (%.1f m), sem ir para o lado" % voo.posicao.y)
	var fim := _voar(voo, func(_v: VooDeOuro) -> float: return 0.0)
	verdadeiro(fim["chegou"] and voo.chegou(), "chegou ao coração, no alto (em mais %.1f s)" % fim["tempo"])


func teste_a_e_d_movem_para_os_lados_sem_sair_do_corredor() -> void:
	var voo := VooDeOuro.new(60.0, 1, false)
	for i in 60:   # 1 s para a direita
		voo.avancar(QUADRO, 1.0)
	verdadeiro(voo.posicao.x > 2.0, "D vai para a direita (x %.1f m)" % voo.posicao.x)
	for i in 600:  # 10 s segurando a esquerda
		voo.avancar(QUADRO, -1.0)
	quase_igual(voo.posicao.x, -Ajustes.LARGURA_DO_CORREDOR, "para na borda esquerda do corredor", 0.001)


func teste_a_faixa_que_bate_fora_do_vao_empurra_2_m_para_baixo_e_atrasa() -> void:
	var batido := VooDeOuro.new(60.0, 1, false)
	var livre := VooDeOuro.new(60.0, 1, false)
	for i in 60:   # 1 s subindo, no meio da arena
		batido.avancar(QUADRO, 0.0)
		livre.avancar(QUADRO, 0.0)
	# a colisão forçada: a faixa logo acima, com o vão na borda direita (Ícaro está no meio)
	batido.soltar_onda(batido.posicao.y + 1.0, Ajustes.LARGURA_DO_CORREDOR)
	var no_golpe := INF
	var mais_baixo := INF
	for i in 120:   # 2 s
		var eventos := batido.avancar(QUADRO, 0.0)
		livre.avancar(QUADRO, 0.0)
		if "empurrou" in eventos:
			no_golpe = batido.posicao.y
		mais_baixo = minf(mais_baixo, batido.posicao.y)
	verdadeiro(no_golpe < INF, "a faixa fora do vão bateu")
	quase_igual(no_golpe - mais_baixo, 2.0, "empurrou uns 2 m para baixo", 0.3)
	verdadeiro(livre.posicao.y - batido.posicao.y > 2.5,
		"e atrasou mais que o empurrão (a subida fica lenta um instante): %.1f m atrás" % (livre.posicao.y - batido.posicao.y))
	var fim := _voar(batido, func(_v: VooDeOuro) -> float: return 0.0)
	verdadeiro(fim["chegou"], "não fere nem mata: o voo continua e chega ao coração")


## Regressão (2026-11-27): no voo antigo, 28% das ondas que cruzavam Ícaro não batiam (a passagem
## comparava a onda de antes com Ícaro já movido). Com passos de quadro variados, toda faixa
## que cruza Ícaro fora do vão bate.
func teste_toda_faixa_que_cruza_icaro_fora_do_vao_bate_qualquer_que_seja_o_quadro() -> void:
	var bateram := 0
	for k in 40:
		var voo := VooDeOuro.new(60.0, k, false)
		var quadro := QUADRO * (0.6 + 0.03 * k)
		voo.soltar_onda(1.0 + 0.0137 * k, Ajustes.LARGURA_DO_CORREDOR)
		for i in 120:
			if "empurrou" in voo.avancar(quadro, 0.0):
				bateram += 1
				break
	igual(bateram, 40, "as 40 faixas bateram")


## O piloto que vai para o vão da próxima faixa acima dele.
func _pelo_vao(voo: VooDeOuro) -> float:
	var proxima := voo.proxima_onda()
	if proxima == null:
		return 0.0
	var falta := proxima.vao - voo.posicao.x
	return clampf(falta * 2.0, -1.0, 1.0) if absf(falta) > 0.2 else 0.0


func teste_as_ondas_descem_e_quem_passa_pelos_vaos_chega_em_15_a_20_s_sem_empurrao() -> void:
	for semente in [1, 2, 3]:
		var voo := VooDeOuro.new(Ajustes.ALTURA_DO_VOO, semente)
		var ondas := {}
		var tempo := 0.0
		var empurroes := 0
		while tempo < 60.0 and not voo.chegou():
			empurroes += voo.avancar(QUADRO, _pelo_vao(voo)).count("empurrou")
			tempo += QUADRO
			for onda in voo.ondas:
				ondas[onda.id] = true
		verdadeiro(voo.chegou() and empurroes == 0, "semente %d: chegou sem ser empurrado (%d empurrões)" % [semente, empurroes])
		verdadeiro(tempo >= 15.0 and tempo <= 20.0, "semente %d: o voo dura de 15 a 20 s (%.1f s)" % [semente, tempo])
		verdadeiro(ondas.size() >= 6, "semente %d: desceram %d faixas no caminho" % [semente, ondas.size()])
		var parado := VooDeOuro.new(Ajustes.ALTURA_DO_VOO, semente)
		var fim := _voar(parado, func(_v: VooDeOuro) -> float: return 0.0)
		verdadeiro(fim["chegou"] and fim["empurroes"] >= 2 and fim["tempo"] > tempo,
			"semente %d: quem fica parado leva empurrões (%d) e chega mais tarde (%.1f s)" % [semente, fim["empurroes"], fim["tempo"]])

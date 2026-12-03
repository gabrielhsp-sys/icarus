extends CasoDeTeste
## O escudo do guarda (2026-11-26, decisão 3): a flecha de Ícaro que vem de frente bate no escudo,
## não fere e quica para o lado de onde veio, subindo um pouco. A regra do lado que bloqueia é a de
## G-027 (VidaDoInimigo): de frente e sem vir de cima demais (ANGULO_DO_ESCUDO).


func teste_a_flecha_de_frente_bate_no_escudo_e_nao_fere() -> void:
	var vida := VidaDoInimigo.new(2, true)
	# guarda virado para a direita (1); a flecha anda para a esquerda: de frente
	verdadeiro(vida.bloqueia(Vector3.LEFT, 1.0), "de frente, o escudo segura")
	igual(vida.acertar(Vector3.LEFT, 1.0), VidaDoInimigo.Resultado.BLOQUEADA, "a flechada é bloqueada")
	igual(vida.restante(), 2, "sem dano")


func teste_por_tras_ou_de_cima_a_flecha_passa_e_nao_quica() -> void:
	var vida := VidaDoInimigo.new(2, true)
	verdadeiro(not vida.bloqueia(Vector3.RIGHT, 1.0), "pelas costas, não segura")
	verdadeiro(not vida.bloqueia(Vector3(-0.3, -1.0, 0.0).normalized(), 1.0), "de cima demais, não segura")
	verdadeiro(not VidaDoInimigo.new(1, false).bloqueia(Vector3.LEFT, 1.0), "sem escudo, nunca segura")
	igual(vida.restante(), 2, "perguntar não gasta vida")


func teste_o_quique_volta_para_o_lado_de_onde_a_flecha_veio_e_sobe() -> void:
	# (1, 0) quica para (-1, 0,5) normalizado: (-0,894, 0,447)
	var quique := Flecha.quique(Vector3.RIGHT)
	quase_igual(quique.x, -0.8944, "volta", 0.001)
	quase_igual(quique.y, 0.4472, "sobe", 0.001)
	quase_igual(quique.z, 0.0, "fica no plano do jogo")
	var de_baixo := Flecha.quique(Vector3(-0.8, 0.6, 0.0))
	verdadeiro(de_baixo.x > 0.0 and de_baixo.y > 0.6, "a que subia volta e sobe mais (%s)" % de_baixo)

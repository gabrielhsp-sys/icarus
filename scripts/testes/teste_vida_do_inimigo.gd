extends CasoDeTeste
## Vida dos inimigos (G-027, tabela em docs/REWORK.md): flechas para derrubar; o guarda com
## escudo aguenta 2 e bloqueia a flecha que vem de frente; quem aguenta mais de uma mostra a
## barrinha de vida.


func teste_o_guarda_cai_com_uma_flecha() -> void:
	var vida := VidaDoInimigo.new(1, false)
	igual(vida.acertar(Vector3.LEFT, 1.0), VidaDoInimigo.Resultado.DERRUBADO, "uma flecha")


func teste_o_guarda_com_escudo_aguenta_duas_flechas_por_tras() -> void:
	# Virado para a direita (1): a flecha que vem de trás anda para a direita (+x).
	var vida := VidaDoInimigo.new(2, true)
	igual(vida.acertar(Vector3.RIGHT, 1.0), VidaDoInimigo.Resultado.FERIDO, "primeira flecha")
	igual(vida.restante(), 1, "falta uma")
	igual(vida.acertar(Vector3.RIGHT, 1.0), VidaDoInimigo.Resultado.DERRUBADO, "segunda flecha")


func teste_o_escudo_bloqueia_a_flecha_de_frente_e_nao_a_de_cima() -> void:
	var vida := VidaDoInimigo.new(2, true)
	# Virado para a direita: de frente, a flecha anda para a esquerda (-x).
	igual(vida.acertar(Vector3.LEFT, 1.0), VidaDoInimigo.Resultado.BLOQUEADA, "de frente, na horizontal")
	igual(vida.acertar(Vector3(-1.0, -0.3, 0.0).normalized(), 1.0), VidaDoInimigo.Resultado.BLOQUEADA, "de frente, um pouco de cima")
	igual(vida.restante(), 2, "o escudo não deixou perder vida")
	igual(vida.acertar(Vector3(-0.3, -1.0, 0.0).normalized(), 1.0), VidaDoInimigo.Resultado.FERIDO, "de cima, quase na vertical")
	var sem_escudo := VidaDoInimigo.new(1, false)
	igual(sem_escudo.acertar(Vector3.LEFT, 1.0), VidaDoInimigo.Resultado.DERRUBADO, "sem escudo, de frente derruba")


func teste_so_quem_aguenta_mais_de_uma_mostra_a_barrinha() -> void:
	verdadeiro(not VidaDoInimigo.new(1, false).mostra_barra(), "guarda: sem barrinha")
	var com_escudo := VidaDoInimigo.new(2, true)
	verdadeiro(com_escudo.mostra_barra(), "guarda com escudo: com barrinha")
	quase_igual(com_escudo.fracao(), 1.0, "cheia")
	com_escudo.acertar(Vector3.RIGHT, 1.0)
	quase_igual(com_escudo.fracao(), 0.5, "metade depois de uma flecha")

extends CasoDeTeste
## Decisão G (2026-11-16): o raio da chuva nasce acima da tela, vindo do céu, e nunca aparece
## cortado, mesmo quando Ícaro pula e a câmera sobe. O chão (onde o raio bate) fica embaixo.

const MEIA_ALTURA := 6.2   ## metade da altura visível no plano do jogo (câmera do jogo, z = 0)


func teste_o_raio_comeca_acima_do_topo_da_tela_em_qualquer_altura_de_camera() -> void:
	var chao := 0.0
	for i in 31:
		var camera_y := chao - 3.0 + i * 0.75      # de 3 m abaixo do chão a 19,5 m acima (pulo, subida)
		var pontas := RaioDoCeu.extensao(camera_y, MEIA_ALTURA, chao)
		verdadeiro(pontas[0] >= camera_y + MEIA_ALTURA + 0.5,
			"câmera em %.2f: topo do raio %.2f acima do topo da tela %.2f" % [camera_y, pontas[0], camera_y + MEIA_ALTURA])


func teste_o_raio_desce_ate_o_chao_ou_passa_do_pe_da_tela() -> void:
	for chao in [-4.0, 0.0, 9.0]:
		for camera_y in [-2.0, 0.0, 5.0, 12.0]:
			var pontas := RaioDoCeu.extensao(camera_y, MEIA_ALTURA, chao)
			quase_igual(pontas[1], chao, "o raio bate no chão (%.1f) com a câmera em %.1f" % [chao, camera_y])
			verdadeiro(pontas[0] > pontas[1], "o topo fica acima do chão")


func teste_sem_chao_embaixo_o_raio_passa_do_pe_da_tela() -> void:
	var camera_y := 10.0
	var pontas := RaioDoCeu.extensao(camera_y, MEIA_ALTURA, RaioDoCeu.SEM_CHAO)
	verdadeiro(pontas[1] <= camera_y - MEIA_ALTURA - 0.5, "sem chão, o raio sai por baixo da tela: %.2f" % pontas[1])


func teste_a_meia_altura_visivel_vem_da_camera() -> void:
	# Câmera a 14 m do plano do jogo com 50° de campo vertical: 14 × tan(25°) = 6,53 m.
	quase_igual(RaioDoCeu.meia_altura_visivel(50.0, 14.0), 6.5283, "meia altura", 0.001)

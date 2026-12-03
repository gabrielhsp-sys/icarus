extends CasoDeTeste
## Decisão G (2026-11-16): o raio da chuva nasce acima da tela, vindo do céu, e nunca aparece
## cortado, mesmo quando Ícaro pula e a câmera sobe. Desde 2026-11-17 (o desenho de 34a3e5c, sem
## corte), ele atravessa a tela inteira: também termina abaixo do pé da tela.

const MEIA_ALTURA := 6.2   ## metade da altura visível no plano do jogo (câmera do jogo, z = 0)


func teste_o_raio_comeca_acima_do_topo_da_tela_em_qualquer_altura_de_camera() -> void:
	for i in 31:
		var camera_y := -3.0 + i * 0.75      # de 3 m abaixo do chão a 19,5 m acima (pulo, subida)
		var pontas := RaioDoCeu.extensao(camera_y, MEIA_ALTURA)
		verdadeiro(pontas[0] >= camera_y + MEIA_ALTURA + 0.5,
			"câmera em %.2f: topo do raio %.2f acima do topo da tela %.2f" % [camera_y, pontas[0], camera_y + MEIA_ALTURA])


func teste_o_raio_termina_abaixo_do_pe_da_tela_em_qualquer_altura_de_camera() -> void:
	for i in 31:
		var camera_y := -3.0 + i * 0.75
		var pontas := RaioDoCeu.extensao(camera_y, MEIA_ALTURA)
		verdadeiro(pontas[1] <= camera_y - MEIA_ALTURA - 0.5,
			"câmera em %.2f: o raio termina em %.2f, abaixo do pé da tela %.2f" % [camera_y, pontas[1], camera_y - MEIA_ALTURA])


func teste_a_meia_altura_visivel_vem_da_camera() -> void:
	# Câmera a 14 m do plano do jogo com 50° de campo vertical: 14 × tan(25°) = 6,53 m.
	quase_igual(RaioDoCeu.meia_altura_visivel(50.0, 14.0), 6.5283, "meia altura", 0.001)

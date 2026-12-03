extends CasoDeTeste
## Regra de alcance (G-027): de uma plataforma, Ícaro chega à próxima com o pulo máximo (Espaço
## segurado), sem asas e sem dash? Física fixa nestes testes (conta feita à mão): salto 9 m/s,
## gravidade 12 m/s² (altura máxima 3,375 m), 5 m/s para o lado com aceleração 25 m/s², a câmera
## deixa cair até 4,8 m abaixo do topo do salto, pula-pula multiplica o salto por 1,7.
## Da fixa e da móvel, Ícaro corre e decola com o centro a 0,3 m da borda; da instável (quebra
## logo) e do pula-pula (lança sozinho), conta saindo parado do centro, como no salto automático.

var alcance := Alcance.new(9.0, 12.0, 5.0, 25.0, 4.8, 1.7)


func _p(tipo: String, x: float, y: float) -> Dictionary:
	return {"tipo": tipo, "x": x, "y": y}


func teste_sobe_dois_metros_em_linha_reta() -> void:
	verdadeiro(alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 0, 2)), "2 m acima")


func teste_nao_sobe_alem_da_altura_do_salto_com_folga_para_pousar() -> void:
	# altura máxima 3,375 m; com 0,4 m de folga, até 2,975 m
	verdadeiro(alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 0, 2.9)), "2,9 m acima")
	verdadeiro(not alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 0, 3.2)), "3,2 m acima")


func teste_da_fixa_o_pulo_maximo_e_correndo_da_borda() -> void:
	# 2,5 m acima: voo de (9 + √(81 − 60)) / 12 = 1,132 s; correndo a 5 m/s anda 5,66 m (90% = 5,09 m);
	# decola a 0,3 m da borda (1,2 m do centro) e pousa a 1,0 m do centro do destino: |dx| ≤ 7,29 m
	verdadeiro(alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 7.2, 2.5)), "7,2 m para o lado")
	verdadeiro(not alcance.alcanca(_p("fixa", 0, 0), _p("fixa", -7.5, 2.5)), "7,5 m para o lado")


func teste_da_instavel_conta_saindo_parado_do_centro() -> void:
	# 2,5 m acima, parado no começo: anda 5,16 m (90% = 4,64 m); pousa a 1,0 m do centro: |dx| ≤ 5,64 m
	verdadeiro(alcance.alcanca(_p("instavel", 0, 0), _p("fixa", 5.4, 2.5)), "5,4 m da instável")
	verdadeiro(not alcance.alcanca(_p("instavel", 0, 0), _p("fixa", 6.0, 2.5)), "6 m da instável")
	verdadeiro(alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 6.0, 2.5)), "6 m da fixa")


func teste_pula_pula_alcanca_mais_alto() -> void:
	# 9 × 1,7 = 15,3 m/s: altura máxima 9,75 m
	verdadeiro(alcance.alcanca(_p("pula_pula", 0, 0), _p("fixa", 2, 7)), "7 m acima do pula-pula")
	verdadeiro(not alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 2, 7)), "7 m acima da fixa")


func teste_a_camera_nao_deixa_cair_muito_abaixo_do_topo_do_salto() -> void:
	# pula-pula: topo a 9,75 m; a câmera deixa cair até 4,8 m abaixo dele, então só a partir de 4,95 m
	verdadeiro(not alcance.alcanca(_p("pula_pula", 0, 0), _p("fixa", 1, 1)), "1 m acima do pula-pula")
	verdadeiro(alcance.alcanca(_p("pula_pula", 0, 0), _p("fixa", 1, 5.5)), "5,5 m acima do pula-pula")
	# salto normal: topo a 3,375 m; até 1,425 m abaixo da origem
	verdadeiro(alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 3, -1)), "1 m abaixo")
	verdadeiro(not alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 3, -2)), "2 m abaixo")


# --- Ajudas (etapa 1): dash e bater asas ajudam, mas nenhum pedaço pode exigir. ---------------
# Com ajudas fixas: um dash leva 3 m a mais para o lado; o bater de asas dá 6 m/s para cima no
# topo do salto, 6² / (2 × 12) = 1,5 m a mais de altura.

func teste_o_dash_alcanca_mais_longe_para_o_lado() -> void:
	var com_ajudas := alcance.com_ajudas(3.0, 6.0)
	# 2,5 m acima: sem ajuda até 7,29 m para o lado (conta acima); com o dash, até 10,29 m.
	verdadeiro(not alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 8.0, 2.5)), "8 m sem dash")
	verdadeiro(com_ajudas.alcanca(_p("fixa", 0, 0), _p("fixa", 8.0, 2.5)), "8 m com dash")


func teste_o_bater_de_asas_alcanca_mais_alto() -> void:
	var com_ajudas := alcance.com_ajudas(3.0, 6.0)
	# sem ajuda, até 2,975 m acima; com as asas, topo em 4,875 m, até 4,475 m.
	verdadeiro(not alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 0, 4.0)), "4 m sem asas")
	verdadeiro(com_ajudas.alcanca(_p("fixa", 0, 0), _p("fixa", 0, 4.0)), "4 m com asas")


func teste_as_ajudas_nunca_tiram_alcance() -> void:
	var com_ajudas := alcance.com_ajudas(3.0, 6.0)
	for destino in [_p("fixa", 5.4, 2.5), _p("fixa", 3, -1), _p("fixa", 0, 2.9), _p("fixa", 1, 5.5)]:
		for origem in [_p("fixa", 0, 0), _p("pula_pula", 0, 0)]:
			if alcance.alcanca(origem, destino):
				verdadeiro(com_ajudas.alcanca(origem, destino), "%s → %s" % [origem, destino])


func teste_a_regra_dos_pedacos_nao_conta_as_ajudas() -> void:
	# Com a física de Ajustes (a mesma destes testes), 8 m para o lado só com dash: a regra que
	# confere os pedaços (Alcance.do_jogo, usada em teste_pedacos) diz que não alcança.
	verdadeiro(not Alcance.do_jogo().alcanca(_p("fixa", 0, 0), _p("fixa", 8.0, 2.5)), "do_jogo sem ajudas")

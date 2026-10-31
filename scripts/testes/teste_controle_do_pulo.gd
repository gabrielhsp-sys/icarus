extends CasoDeTeste
## Pulo manual (G-027, docs/REWORK.md, Movimento): o Espaço pula, segurar pula mais alto, e no ar
## um toque bate as asas e segurar plana. Números fixos nestes testes: pode pular até 0,1 s depois
## de sair da borda; o Espaço apertado até 0,12 s antes de pousar vale; soltar antes de 0,18 s é
## toque. Quadros de 0,02 s.

const Q := 0.02


func _novo() -> ControleDoPulo:
	return ControleDoPulo.new(CargasDeAsa.new(), 0.1, 0.12, 0.18)


## Avança `quadros` quadros com o mesmo estado e devolve as ações que aconteceram.
func _passos(c: ControleDoPulo, quadros: int, no_chao: bool, espaco: bool, vy: float) -> Array:
	var acoes := []
	for i in quadros:
		var acao := c.passo(Q, no_chao, espaco, vy)
		if acao != ControleDoPulo.Acao.NADA:
			acoes.append(acao)
	return acoes


func teste_espaco_no_chao_pula() -> void:
	var c := _novo()
	igual(_passos(c, 3, true, false, 0.0), [], "parado no chão, sem Espaço")
	igual(c.passo(Q, true, true, 0.0), ControleDoPulo.Acao.PULAR, "apertou o Espaço no chão")


func teste_soltar_o_espaco_subindo_corta_o_pulo_uma_vez() -> void:
	var c := _novo()
	c.passo(Q, true, true, 0.0)
	igual(_passos(c, 5, false, true, 6.0), [], "segurando, subindo: sem corte")
	igual(c.passo(Q, false, false, 5.0), ControleDoPulo.Acao.CORTAR, "soltou subindo")
	igual(_passos(c, 5, false, false, 2.0), [], "depois do corte, nada")


func teste_segurar_ate_o_topo_nao_corta() -> void:
	var c := _novo()
	c.passo(Q, true, true, 0.0)
	igual(_passos(c, 20, false, true, 4.0), [], "subindo segurando")
	igual(_passos(c, 5, false, false, -1.0), [], "soltou já caindo: nada a cortar")


func teste_pula_logo_depois_de_sair_da_borda() -> void:
	var c := _novo()
	_passos(c, 3, true, false, 0.0)
	_passos(c, 4, false, false, -0.5)   # 0,08 s fora da borda
	igual(c.passo(Q, false, true, -1.0), ControleDoPulo.Acao.PULAR, "0,08 s depois de sair da borda")


func teste_tarde_demais_depois_da_borda_nao_pula() -> void:
	var c := _novo()
	_passos(c, 3, true, false, 0.0)
	_passos(c, 7, false, false, -1.0)   # 0,14 s fora da borda
	igual(c.passo(Q, false, true, -1.5), ControleDoPulo.Acao.NADA, "0,14 s depois de sair da borda")


func teste_a_tolerancia_da_borda_nao_vale_depois_de_pular() -> void:
	var c := _novo()
	c.passo(Q, true, true, 0.0)
	c.passo(Q, false, false, 8.0)
	igual(c.passo(Q, false, true, 8.0), ControleDoPulo.Acao.NADA, "segundo toque logo depois do pulo não é outro pulo")


func _caindo_sem_cargas(c: ControleDoPulo) -> void:
	c.passo(Q, true, true, 0.0)
	_passos(c, 30, false, true, 3.0)
	c.cargas.usar_asas()
	_passos(c, 10, false, false, -4.0)


func teste_espaco_apertado_pouco_antes_de_pousar_pula_ao_pousar() -> void:
	var c := _novo()
	_caindo_sem_cargas(c)
	_passos(c, 5, false, true, -5.0)    # apertou 0,1 s antes de pousar e segurou
	igual(c.passo(Q, true, true, 0.0), ControleDoPulo.Acao.PULAR, "pousou com o Espaço apertado há 0,1 s")


func teste_espaco_apertado_cedo_demais_nao_pula_ao_pousar() -> void:
	var c := _novo()
	_caindo_sem_cargas(c)
	_passos(c, 8, false, true, -5.0)    # 0,16 s antes de pousar
	igual(c.passo(Q, true, true, 0.0), ControleDoPulo.Acao.NADA, "pousou com o Espaço apertado há 0,16 s")


## Pulou, segurou e soltou no topo: está no ar, caindo, com as cargas do pulo.
func _no_ar(c: ControleDoPulo) -> void:
	c.passo(Q, true, true, 0.0)
	_passos(c, 30, false, true, 3.0)
	_passos(c, 15, false, false, -2.0)


func teste_um_toque_no_ar_bate_as_asas_uma_vez_por_pulo() -> void:
	var c := _novo()
	_no_ar(c)
	_passos(c, 3, false, true, -2.0)    # toque de 0,06 s
	# Bate as asas quando passa a tolerância do pouso (0,12 s depois do aperto), ainda no ar.
	igual(_passos(c, 4, false, false, -2.0), [ControleDoPulo.Acao.BATER_ASAS], "soltou o toque no ar")
	verdadeiro(not c.cargas.tem_asas(), "gastou a carga do pulo")
	_passos(c, 3, false, true, 3.0)
	igual(_passos(c, 6, false, false, 2.0), [], "segundo toque no mesmo pulo")


func teste_pousar_recarrega_as_asas() -> void:
	var c := _novo()
	_no_ar(c)
	_passos(c, 3, false, true, -2.0)
	_passos(c, 10, false, false, -3.0)
	_passos(c, 2, true, false, 0.0)
	verdadeiro(c.cargas.tem_asas() and c.cargas.tem_dash(), "pousou: asas e dash de volta")


func teste_segurar_um_aperto_no_ar_plana_quando_cai_sem_gastar_carga() -> void:
	var c := _novo()
	_no_ar(c)
	_passos(c, 12, false, true, -2.0)   # 0,24 s segurando, caindo
	verdadeiro(c.planando, "segurando no ar, caindo: plana")
	_passos(c, 1, false, false, -1.8)
	verdadeiro(not c.planando, "soltou: para de planar")
	verdadeiro(c.cargas.tem_asas(), "planar não gastou o bater de asas")


func teste_aperto_no_ar_subindo_so_plana_depois_de_comecar_a_cair() -> void:
	var c := _novo()
	c.passo(Q, true, true, 0.0)
	c.passo(Q, false, false, 8.0)       # soltou logo: pulo curto
	_passos(c, 12, false, true, 2.0)    # apertou de novo, ainda subindo
	verdadeiro(not c.planando, "subindo: ainda não plana")
	_passos(c, 1, false, true, -0.5)
	verdadeiro(c.planando, "começou a cair, ainda segurando: plana")


func teste_segurar_desde_o_chao_nao_plana_nem_gasta_carga() -> void:
	var c := _novo()
	c.passo(Q, true, true, 0.0)
	_passos(c, 40, false, true, 4.0)    # subindo segurando (pulo alto)
	_passos(c, 40, false, true, -3.0)   # caindo, ainda segurando o mesmo aperto
	verdadeiro(not c.planando, "o aperto do pulo não vira planar")
	c.passo(Q, false, false, -3.0)
	verdadeiro(c.cargas.tem_asas(), "nem gasta a carga ao soltar")


func teste_o_lancamento_do_pula_pula_nao_e_cortado_nem_vira_outro_pulo() -> void:
	var c := _novo()
	c.passo(Q, true, true, 0.0)          # pulou segurando e pousou no pula-pula ainda segurando
	_passos(c, 20, false, true, -2.0)
	c.passo(Q, true, true, 0.0)
	c.lancado()                          # o pula-pula lançou sozinho
	igual(_passos(c, 3, false, false, 14.0), [], "soltar o Espaço não corta o lançamento")
	igual(c.passo(Q, false, true, 13.0), ControleDoPulo.Acao.NADA, "apertar logo depois não é pulo")
	igual(_passos(c, 6, false, false, 13.0), [ControleDoPulo.Acao.BATER_ASAS], "é toque no ar: bate as asas")


func teste_a_carga_volta_no_pouso_e_nao_a_cada_quadro_no_chao() -> void:
	# Um dash gasto no chão só volta no próximo pouso (senão o dash no chão não teria limite).
	var c := _novo()
	_passos(c, 2, true, false, 0.0)
	c.cargas.usar_dash()
	_passos(c, 10, true, false, 0.0)
	verdadeiro(not c.cargas.tem_dash(), "parado no chão: o dash gasto não volta")
	c.passo(Q, true, true, 0.0)
	_passos(c, 20, false, true, -1.0)
	c.passo(Q, true, false, 0.0)
	verdadeiro(c.cargas.tem_dash(), "pousou: volta")


func teste_toque_curto_pouco_antes_de_pousar_com_carga_pula_e_nao_bate_as_asas() -> void:
	# Revisão: com a carga de asa disponível, o toque solto ainda no ar virava bater de asas e o
	# pulo guardado (tolerância do pouso) se perdia.
	var c := _novo()
	_no_ar(c)
	var acoes := _passos(c, 2, false, true, -5.0)     # toque de 0,04 s, 0,08 s antes de pousar
	acoes += _passos(c, 2, false, false, -5.0)
	acoes.append(c.passo(Q, true, false, 0.0))
	igual(acoes, [ControleDoPulo.Acao.PULAR], "pousou: pula, sem bater as asas antes")
	verdadeiro(c.cargas.tem_asas(), "a carga de asa ficou")

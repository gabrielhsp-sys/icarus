extends CasoDeTeste
## O chefe Sol (docs/REWORK.md, "Chefe Sol"): os atos da batalha, quando ele leva dano, a
## supernova e o que decide o final. Números fixos nestes testes: 40 flechas de vida, o ato da
## arena vai até sobrar 60% (24), um ataque a cada 3 s.

const A := ChefeSol.Ato
const F := ChefeSol.Flechada


func _novo(reliquias := 0) -> ChefeSol:
	return ChefeSol.new(40, 0.6, 3.0, reliquias)


func _flechar(chefe: ChefeSol, quantas: int) -> ChefeSol.Flechada:
	var ultima := F.IGNORADA
	for i in quantas:
		ultima = chefe.flechada()
	return ultima


func _ate_o_alto(chefe: ChefeSol) -> void:
	_flechar(chefe, 16)
	chefe.chegou_ao_alto()


func teste_comeca_na_arena_com_a_vida_cheia() -> void:
	var chefe := _novo()
	igual(chefe.ato, A.ARENA, "ato")
	igual(chefe.vida, 40, "vida")
	quase_igual(chefe.fracao_da_vida(), 1.0, "fração")


func teste_as_flechas_ferem_e_aos_60_por_cento_comeca_a_subida() -> void:
	var chefe := _novo()
	igual(_flechar(chefe, 15), F.FERIU, "15 flechas: 25 de vida, ainda na arena")
	igual(chefe.ato, A.ARENA, "arena")
	igual(chefe.flechada(), F.MUDOU_DE_ATO, "a 16ª leva a 24 (60%)")
	igual(chefe.ato, A.SUBIDA, "subida com o fogo")
	igual(chefe.vida, 24, "vida")


func teste_na_subida_o_sol_nao_leva_dano() -> void:
	var chefe := _novo()
	_flechar(chefe, 16)
	igual(chefe.flechada(), F.IGNORADA, "flecha na subida")
	igual(chefe.vida, 24, "vida igual")
	verdadeiro(not chefe.vulneravel(), "não vulnerável")


func teste_chegar_ao_alto_comeca_o_ato_final() -> void:
	var chefe := _novo()
	verdadeiro(not chefe.chegou_ao_alto(), "na arena, chegar ao alto não vale")
	_flechar(chefe, 16)
	verdadeiro(chefe.chegou_ao_alto(), "na subida, vale")
	igual(chefe.ato, A.ALTO, "ato final")
	verdadeiro(chefe.vulneravel(), "volta a levar dano")


func teste_a_um_golpe_da_vitoria_vem_a_supernova() -> void:
	var chefe := _novo()
	_ate_o_alto(chefe)
	igual(_flechar(chefe, 22), F.FERIU, "de 24 a 2")
	igual(chefe.flechada(), F.SUPERNOVA, "a flecha que deixa 1 de vida")
	igual(chefe.ato, A.SUPERNOVA, "supernova")
	igual(chefe.flechada(), F.IGNORADA, "na supernova não leva dano")
	igual(chefe.vida, 1, "fica a um golpe")


func teste_sem_as_tres_reliquias_icaro_cai_na_supernova() -> void:
	for reliquias in [0, 1, 2]:
		var chefe := _novo(reliquias)
		_ate_o_alto(chefe)
		_flechar(chefe, 23)
		igual(chefe.supernova_acabou(), ChefeSol.Desfecho.ICARO_CAI, "com %d relíquias" % reliquias)
		igual(chefe.ato, A.ICARO_CAIU, "a batalha acabou")
		igual(chefe.flechada(), F.IGNORADA, "não dá mais para ferir")


func teste_com_as_tres_reliquias_icaro_aguenta_e_vence_com_mais_uma_flecha() -> void:
	var chefe := _novo(3)
	_ate_o_alto(chefe)
	_flechar(chefe, 23)
	igual(chefe.supernova_acabou(), ChefeSol.Desfecho.ICARO_AGUENTA, "as 3 relíquias protegem as penas")
	igual(chefe.ato, A.EXAUSTO, "o Sol fica exausto")
	igual(chefe.flechada(), F.VENCEU, "a última flecha")
	igual(chefe.ato, A.VENCIDO, "vencido")
	igual(chefe.vida, 0, "sem vida")


func teste_um_ataque_a_cada_intervalo_e_nunca_o_mesmo_duas_vezes() -> void:
	var chefe := _novo()
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 7
	igual(chefe.avancar(2.9, sorteio), "", "antes do intervalo")
	var anterior := ""
	for i in 12:
		var ataque := chefe.avancar(0.1 if i == 0 else 3.0, sorteio)
		verdadeiro(ataque in ChefeSol.ATAQUES_POR_ATO[A.ARENA], "ataque %d é da arena: %s" % [i, ataque])
		verdadeiro(ataque != anterior, "não repete %s" % ataque)
		anterior = ataque


func teste_cada_ato_tem_os_seus_ataques() -> void:
	verdadeiro("olhar" in ChefeSol.ATAQUES_POR_ATO[A.ARENA], "o olhar do Sol é ataque da arena")
	verdadeiro(not "olhar" in ChefeSol.ATAQUES_POR_ATO[A.SUBIDA], "na subida não há olhar (não há onde ficar na sombra)")
	verdadeiro("feixes" in ChefeSol.ATAQUES_POR_ATO[A.ALTO], "feixes radiais no alto")
	var chefe := _novo()
	_flechar(chefe, 16)
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 3
	for i in 6:
		verdadeiro(chefe.avancar(3.0, sorteio) in ChefeSol.ATAQUES_POR_ATO[A.SUBIDA], "ataque da subida")


func teste_na_supernova_e_depois_nao_ha_ataques() -> void:
	var chefe := _novo(3)
	_ate_o_alto(chefe)
	_flechar(chefe, 23)
	var sorteio := RandomNumberGenerator.new()
	igual(chefe.avancar(30.0, sorteio), "", "supernova")
	chefe.supernova_acabou()
	igual(chefe.avancar(30.0, sorteio), "", "exausto")


func teste_a_subida_do_chefe_da_para_subir_so_com_o_pulo() -> void:
	# As plataformas da subida com o fogo seguem a mesma regra de alcance dos pedaços (sem asas nem dash).
	var alcance := Alcance.do_jogo()
	var plataformas: Array = ChefeSol.plataformas_da_subida()
	verdadeiro(plataformas.size() >= 10, "pelo menos 10 plataformas")
	for i in range(1, plataformas.size()):
		verdadeiro(alcance.alcanca(plataformas[i - 1], plataformas[i]), "da %d para a %d" % [i - 1, i])
	verdadeiro(plataformas[-1]["y"] >= ChefeSol.ALTURA_DA_SUBIDA - 3.0, "a última fica perto do alto")


func teste_o_atalho_de_teste_leva_ao_fim_da_batalha() -> void:
	# F1 (só debug): "Sol a um golpe" põe o chefe no ato final com 2 de vida.
	var chefe := _novo()
	chefe.pular_para_o_fim()
	igual(chefe.ato, A.ALTO, "ato final")
	igual(chefe.flechada(), F.SUPERNOVA, "uma flecha e vem a supernova")


## docs/REWORK.md, "Chefe Sol": "plataformas que somem". No alto (três lajes), some a laje em que
## Ícaro está ou a mais perto dele: ele precisa sair dela durante o aviso (G-046).
func teste_no_alto_as_plataformas_somem() -> void:
	verdadeiro("plataformas" in ChefeSol.ATAQUES_POR_ATO[A.ALTO], "plataformas que somem é ataque do alto")
	verdadeiro(not "plataformas" in ChefeSol.ATAQUES_POR_ATO[A.SUBIDA], "na subida não (o caminho é um só)")


func teste_some_a_laje_mais_perto_de_icaro() -> void:
	var lajes: Array[float] = [-6.5, 0.0, 6.5]
	igual(ChefeSol.laje_que_some(0.3, lajes), 1, "em cima da do meio, some a do meio")
	igual(ChefeSol.laje_que_some(-5.0, lajes), 0, "perto da esquerda, some a da esquerda")
	igual(ChefeSol.laje_que_some(9.0, lajes), 2, "fora das lajes, some a mais perto")
	igual(ChefeSol.laje_que_some(0.0, [] as Array[float]), -1, "sem lajes, nenhuma")

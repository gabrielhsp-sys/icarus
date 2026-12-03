extends CasoDeTeste
## A mira do guarda de Minos (G-027): ele mira por um tempo (a linha vermelha) e atira; um piscar
## sem ver Ícaro não recomeça a mira, sumir por mais tempo cancela. Números fixos nestes testes:
## mira de 1,2 s, recarga de 2 s, memória de 0,4 s; quadros de 0,1 s.

const Q := 0.1


func _nova() -> MiraDoGuarda:
	return MiraDoGuarda.new(1.2, 2.0, 0.4)


## Quantos quadros até o disparo (-1 = não atirou em `limite` quadros), com a visão de cada quadro.
func _quadros_ate_atirar(mira: MiraDoGuarda, ve: Callable, limite := 60) -> int:
	for i in limite:
		if mira.passo(Q, ve.call(i)):
			return i + 1
	return -1


func teste_icaro_parado_a_vista_leva_a_flecha_depois_da_mira() -> void:
	igual(_quadros_ate_atirar(_nova(), func(_i: int) -> bool: return true), 13, "1 quadro para ver + 1,2 s de mira")


func teste_um_piscar_sem_ver_nao_recomeca_a_mira() -> void:
	# Some da vista por 0,2 s no meio da mira (menos que a memória): a mira só pausa.
	var ve := func(i: int) -> bool: return not (i >= 5 and i < 7)
	igual(_quadros_ate_atirar(_nova(), ve), 15, "1,2 s de mira vista + 0,2 s pausada")


func teste_sumir_por_mais_que_a_memoria_cancela_a_mira() -> void:
	# Some por 0,5 s (mais que a memória de 0,4 s) e não volta: não atira.
	var ve := func(i: int) -> bool: return i < 5
	igual(_quadros_ate_atirar(_nova(), ve), -1, "sem disparo")


func teste_depois_do_disparo_recarrega_e_mira_de_novo() -> void:
	var mira := _nova()
	_quadros_ate_atirar(mira, func(_i: int) -> bool: return true)
	# 2 s de recarga (20 quadros), 1 quadro para ver, 1,2 s de mira (12 quadros).
	igual(_quadros_ate_atirar(mira, func(_i: int) -> bool: return true), 33, "segundo disparo")


## G-029: ver leva um instante, mira curta, e parado à vista a flecha sai cedo.
func _com_visao() -> MiraDoGuarda:
	return MiraDoGuarda.new(0.6, 2.0, 0.4, 0.2)


func teste_o_guarda_so_comeca_a_mirar_depois_de_ver_por_um_instante() -> void:
	var mira := _com_visao()
	mira.passo(Q, true)
	igual(mira.estado, MiraDoGuarda.Estado.VIGIANDO, "0,1 s vendo: ainda vigiando")
	mira.passo(Q, true)
	igual(mira.estado, MiraDoGuarda.Estado.MIRANDO, "0,2 s vendo: mirando")


func teste_parado_a_vista_a_flecha_sai_depois_de_ver_e_mirar() -> void:
	igual(_quadros_ate_atirar(_com_visao(), func(_i: int) -> bool: return true), 8, "0,2 s para ver + 0,6 s de mira")


func teste_sair_da_vista_antes_de_ser_visto_zera_o_instante() -> void:
	var mira := _com_visao()
	mira.passo(Q, true)
	mira.passo(Q, false)
	mira.passo(Q, true)
	igual(mira.estado, MiraDoGuarda.Estado.VIGIANDO, "piscou fora da vista: recomeça a ver")


## G-029: a flecha mira onde Ícaro vai estar. Alvo a 10 m, flecha a 20 m/s: 0,5 s de voo.
func teste_a_flecha_mira_onde_icaro_vai_estar() -> void:
	var ponto := MiraDoGuarda.ponto_previsto(Vector3.ZERO, Vector3(10.0, 0.0, 0.0), Vector3(5.0, 2.0, 0.0), 20.0, 1.0)
	igual(ponto, Vector3(12.5, 1.0, 0.0), "anda 2,5 m e sobe 1 m no voo")


func teste_a_antecipacao_parcial_deixa_uma_folga_para_escapar() -> void:
	var ponto := MiraDoGuarda.ponto_previsto(Vector3.ZERO, Vector3(10.0, 0.0, 0.0), Vector3(5.0, 0.0, 0.0), 20.0, 0.5)
	igual(ponto, Vector3(11.25, 0.0, 0.0), "metade do caminho previsto")


func teste_ninguem_parado_a_mira_e_o_proprio_alvo() -> void:
	igual(MiraDoGuarda.ponto_previsto(Vector3.ZERO, Vector3(3.0, 1.0, 0.0), Vector3.ZERO, 20.0, 1.0), Vector3(3.0, 1.0, 0.0), "parado")


## G-029: a mira trava um instante antes do disparo: a linha para de seguir e dá para sair da frente.
func teste_a_mira_trava_um_instante_antes_do_disparo() -> void:
	var mira := MiraDoGuarda.new(0.6, 2.0, 0.4, 0.0, 0.2)
	mira.passo(Q, true)   # começa a mirar
	igual(mira.travada(), false, "acabou de começar")
	for i in 3:
		mira.passo(Q, true)
	igual(mira.travada(), false, "0,3 s de mira: ainda segue")
	mira.passo(Q, true)
	igual(mira.travada(), true, "0,4 s de mira: faltam 0,2 s, travou")


func teste_sem_mirar_nao_ha_trava() -> void:
	igual(_nova().travada(), false, "vigiando")

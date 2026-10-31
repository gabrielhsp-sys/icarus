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

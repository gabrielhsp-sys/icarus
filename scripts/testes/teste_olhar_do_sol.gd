extends CasoDeTeste
## Olhar do Sol (docs/REWORK.md): calmo, aviso, explosão, e de novo. Tempos fixos nestes testes:
## 15 s calmo, 1,5 s de aviso, 1 s de explosão.

const E := OlharDoSol.Estado


func _novo() -> OlharDoSol:
	return OlharDoSol.new(15.0, 1.5, 1.0)


func teste_calmo_aviso_explosao_e_calmo_de_novo() -> void:
	var olhar := _novo()
	igual(olhar.estado(), E.CALMO, "começo")
	olhar.avancar(14.9)
	igual(olhar.estado(), E.CALMO, "aos 14,9 s")
	olhar.avancar(0.2)
	igual(olhar.estado(), E.AVISO, "aos 15,1 s")
	olhar.avancar(1.5)
	igual(olhar.estado(), E.EXPLOSAO, "aos 16,6 s")
	olhar.avancar(1.0)
	igual(olhar.estado(), E.CALMO, "aos 17,6 s")


func _ate_a_explosao(olhar: OlharDoSol) -> void:
	olhar.avancar(15.0 + 1.5 + 0.1)


func teste_na_luz_durante_a_explosao_e_um_golpe_so_por_olhar() -> void:
	var olhar := _novo()
	igual(olhar.exposto(true), OlharDoSol.Efeito.NADA, "na luz, mas calmo")
	_ate_a_explosao(olhar)
	igual(olhar.exposto(true), OlharDoSol.Efeito.GOLPE, "primeiro quadro na luz")
	igual(olhar.exposto(true), OlharDoSol.Efeito.NADA, "segundo quadro na luz, mesmo olhar")
	olhar.avancar(1.0 + 15.0 + 1.5)
	igual(olhar.exposto(true), OlharDoSol.Efeito.GOLPE, "próximo olhar")


func teste_na_sombra_nada_acontece() -> void:
	var olhar := _novo()
	_ate_a_explosao(olhar)
	igual(olhar.exposto(false), OlharDoSol.Efeito.NADA, "na sombra")
	olhar.avancar(0.5)
	igual(olhar.exposto(true), OlharDoSol.Efeito.GOLPE, "saiu da sombra no meio da explosão")


func teste_atena_bloqueia_um_olhar() -> void:
	var olhar := _novo()
	olhar.bloqueios_de_atena = 1
	_ate_a_explosao(olhar)
	igual(olhar.exposto(true), OlharDoSol.Efeito.BLOQUEADO_POR_ATENA, "primeiro olhar")
	igual(olhar.exposto(true), OlharDoSol.Efeito.NADA, "resto do mesmo olhar")
	olhar.avancar(1.0 + 15.0 + 1.5)
	igual(olhar.exposto(true), OlharDoSol.Efeito.GOLPE, "segundo olhar")


func teste_forcar_comeca_o_aviso_na_hora() -> void:
	var olhar := _novo()
	olhar.avancar(3.0)
	olhar.forcar()
	igual(olhar.estado(), OlharDoSol.Estado.AVISO, "forçado")
	olhar.avancar(1.6)
	igual(olhar.estado(), OlharDoSol.Estado.EXPLOSAO, "explosão depois do aviso")



func teste_o_olhar_fica_mais_frequente_a_cada_fase() -> void:
	# REWORK.md (mecânica central e tabela de G-028). Os segundos são ajuste (Ajustes).
	var intervalos: Array = Ajustes.INTERVALO_DO_OLHAR_POR_FASE
	igual(intervalos.size(), 5, "um intervalo por fase")
	for fase in range(1, 5):
		verdadeiro(intervalos[fase] < intervalos[fase - 1], "fase %d (%.0f s) mais frequente que a %d (%.0f s)" % [fase, intervalos[fase], fase - 1, intervalos[fase - 1]])

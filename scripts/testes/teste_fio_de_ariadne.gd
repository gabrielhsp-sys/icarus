extends CasoDeTeste
## Fio de Ariadne (docs/REWORK.md): cada queda para fora da tela que o fio salva gasta um
## carretel. A partida começa com 1.


func teste_a_primeira_queda_gasta_o_carretel_e_a_segunda_nao_e_salva() -> void:
	var fio := FioDeAriadne.new(1)
	igual(fio.carreteis(), 1, "no começo")
	verdadeiro(fio.salvar_da_queda(), "primeira queda")
	igual(fio.carreteis(), 0, "carretel gasto")
	verdadeiro(not fio.salvar_da_queda(), "segunda queda")


func teste_com_mais_carreteis_salva_mais_quedas() -> void:
	var fio := FioDeAriadne.new(2)
	verdadeiro(fio.salvar_da_queda(), "primeira")
	verdadeiro(fio.salvar_da_queda(), "segunda")
	verdadeiro(not fio.salvar_da_queda(), "terceira")

extends CasoDeTeste
## Carga de asa (docs/REWORK.md, glossário): 1 dash e 1 bater de asas por pulo; pousar recarrega
## os dois. Planar não gasta carga (não passa por aqui).


func teste_um_dash_por_pulo() -> void:
	var cargas := CargasDeAsa.new()
	verdadeiro(cargas.usar_dash(), "primeiro dash")
	verdadeiro(not cargas.usar_dash(), "segundo dash no mesmo pulo")


func teste_um_bater_de_asas_por_pulo_separado_do_dash() -> void:
	var cargas := CargasDeAsa.new()
	cargas.usar_dash()
	verdadeiro(cargas.usar_asas(), "asas depois do dash")
	verdadeiro(not cargas.usar_asas(), "asas de novo no mesmo pulo")


func teste_pousar_recarrega_os_dois() -> void:
	var cargas := CargasDeAsa.new()
	cargas.usar_dash()
	cargas.usar_asas()
	cargas.pousou()
	verdadeiro(cargas.usar_dash(), "dash depois de pousar")
	verdadeiro(cargas.usar_asas(), "asas depois de pousar")

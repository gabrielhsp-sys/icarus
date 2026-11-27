extends CasoDeTeste
## A pena recuperável (decisão 4 de 2026-11-27): a pena que um golpe arranca fica flutuando uns
## segundos perto de onde Ícaro foi atingido, pisca no último segundo e some; encostar nela
## devolve 1 pena. PenaPerdida é o relógio dela: avancar(delta), pode_pegar(), pegar(), sumiu(),
## visivel() (falso nos instantes apagados do pisca).

const QUADRO := 1.0 / 60.0


func _passar(pena: PenaPerdida, segundos: float) -> void:
	for i in roundi(segundos / QUADRO):
		pena.avancar(QUADRO)


func teste_a_pena_perdida_fica_3_s_e_some() -> void:
	var pena := PenaPerdida.new()
	_passar(pena, 2.9)
	verdadeiro(not pena.sumiu(), "aos 2,9 s ainda está lá")
	_passar(pena, 0.2)
	verdadeiro(pena.sumiu(), "aos 3,1 s sumiu")


func teste_so_pisca_no_ultimo_segundo() -> void:
	var pena := PenaPerdida.new()
	var apagada_antes := false
	for i in roundi(1.95 / QUADRO):
		pena.avancar(QUADRO)
		apagada_antes = apagada_antes or not pena.visivel()
	verdadeiro(not apagada_antes, "até 2 s fica acesa o tempo todo")
	var apagou := 0
	var acendeu := 0
	for i in roundi(0.95 / QUADRO):
		pena.avancar(QUADRO)
		if pena.visivel():
			acendeu += 1
		else:
			apagou += 1
	verdadeiro(apagou > 10 and acendeu > 10, "no último segundo pisca (%d quadros apagada, %d acesa)" % [apagou, acendeu])


func teste_pegar_vale_uma_vez_e_nao_no_instante_do_golpe() -> void:
	var pena := PenaPerdida.new()
	_passar(pena, 0.1)
	verdadeiro(not pena.pode_pegar(), "logo no golpe ainda não dá para pegar (ela está saindo de Ícaro)")
	_passar(pena, 0.4)
	verdadeiro(pena.pode_pegar() and pena.pegar(), "meio segundo depois, encostar pega")
	verdadeiro(not pena.pegar() and pena.sumiu(), "pegou uma vez, sumiu: não pega de novo")
	var tarde := PenaPerdida.new()
	_passar(tarde, 3.2)
	verdadeiro(not tarde.pegar(), "depois de sumir, não pega")

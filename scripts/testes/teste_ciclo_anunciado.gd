extends CasoDeTeste
## O relógio de três tempos (calmo, aviso, ativo) da rajada lateral e do olhar do Sol. Tempos
## fixos nestes testes: 4 s calmo, 1,2 s de aviso, 1,5 s ativo (os da rajada de G-028).

const E := CicloAnunciado.Estado


func teste_calmo_aviso_ativo_e_calmo_de_novo() -> void:
	var ciclo := CicloAnunciado.new(4.0, 1.2, 1.5)
	igual(ciclo.estado(), E.CALMO, "começo")
	ciclo.avancar(3.9)
	igual(ciclo.estado(), E.CALMO, "aos 3,9 s")
	ciclo.avancar(0.2)
	igual(ciclo.estado(), E.AVISO, "aos 4,1 s")
	ciclo.avancar(1.2)
	igual(ciclo.estado(), E.ATIVO, "aos 5,3 s")
	ciclo.avancar(1.5)
	igual(ciclo.estado(), E.CALMO, "aos 6,8 s")


func teste_um_passo_grande_nao_perde_o_compasso() -> void:
	# 4 + 1,2 + 1,5 = 6,7 s por volta: aos 13,5 s está 0,1 s dentro da terceira calma.
	var ciclo := CicloAnunciado.new(4.0, 1.2, 1.5)
	ciclo.avancar(13.5)
	igual(ciclo.estado(), E.CALMO, "duas voltas e 0,1 s")
	igual(ciclo.voltas(), 2, "dois avisos já começaram")
	ciclo.avancar(4.0)
	igual(ciclo.estado(), E.AVISO, "0,1 s dentro do terceiro aviso")


func teste_a_fracao_cresce_dentro_de_cada_tempo() -> void:
	var ciclo := CicloAnunciado.new(4.0, 1.2, 1.5)
	ciclo.avancar(4.0 + 0.6)
	quase_igual(ciclo.fracao(), 0.5, "meio do aviso", 0.001)

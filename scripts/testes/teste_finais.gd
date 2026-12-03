extends CasoDeTeste
## Os dois finais (docs/REWORK.md, "Chefe Sol"): sem as 3 relíquias, o final verdadeiro (Ícaro cai,
## o mito); com as 3, o final secreto (vence o Sol, asas de ouro, voo livre).


func teste_sem_as_tres_reliquias_e_o_final_verdadeiro() -> void:
	for reliquias in [0, 1, 2]:
		igual(Finais.qual(reliquias), Finais.Final.VERDADEIRO, "%d relíquias" % reliquias)
		verdadeiro(not Finais.aguenta_a_supernova(reliquias), "%d relíquias não protegem" % reliquias)


func teste_com_as_tres_reliquias_e_o_final_secreto() -> void:
	igual(Finais.qual(3), Finais.Final.SECRETO, "3 relíquias")
	verdadeiro(Finais.aguenta_a_supernova(3), "as 3 protegem as penas")


func teste_cada_final_leva_a_sua_cena() -> void:
	igual(Finais.cena(Finais.Final.VERDADEIRO), "res://scenes/cutscene/cutscene_final.tscn", "a queda que já existia")
	igual(Finais.cena(Finais.Final.SECRETO), "res://scenes/cutscene/voo_livre.tscn", "o voo livre com os créditos")

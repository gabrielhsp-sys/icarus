extends CasoDeTeste
## Engenhocas de Dédalo (docs/REWORK.md): dois espaços, Q e E; achadas em baús; cada uma tem
## tempo de recarga depois de usada. Recargas fixas nestes testes: gancho 4 s, escudo 10 s.

const G := Engenhocas.Tipo.GANCHO
const B := Engenhocas.Tipo.ESCUDO_DE_BRONZE


func _novas() -> Engenhocas:
	return Engenhocas.new({G: 4.0, B: 10.0})


func teste_a_primeira_achada_vai_para_q_e_a_segunda_para_e() -> void:
	var engenhocas := _novas()
	igual(engenhocas.receber(B), Engenhocas.Q, "escudo no Q")
	igual(engenhocas.receber(G), Engenhocas.E, "gancho no E")
	igual(engenhocas.no_espaco(Engenhocas.Q), B, "Q tem o escudo")


func teste_usar_comeca_a_recarga_e_so_volta_quando_ela_acaba() -> void:
	var engenhocas := _novas()
	engenhocas.receber(G)
	igual(engenhocas.usar(Engenhocas.Q), G, "usou o gancho")
	igual(engenhocas.usar(Engenhocas.Q), Engenhocas.Tipo.NENHUMA, "logo depois, recarregando")
	engenhocas.avancar(3.0)
	quase_igual(engenhocas.recarga_restante(Engenhocas.Q), 1.0, "falta 1 s")
	quase_igual(engenhocas.fracao_da_recarga(Engenhocas.Q), 0.25, "falta 1/4")
	igual(engenhocas.usar(Engenhocas.Q), Engenhocas.Tipo.NENHUMA, "aos 3 s")
	engenhocas.avancar(1.0)
	igual(engenhocas.usar(Engenhocas.Q), G, "aos 4 s, de novo")


func teste_espaco_vazio_nao_faz_nada_e_as_recargas_sao_separadas() -> void:
	var engenhocas := _novas()
	igual(engenhocas.usar(Engenhocas.E), Engenhocas.Tipo.NENHUMA, "E vazio")
	engenhocas.receber(B)
	engenhocas.receber(G)
	engenhocas.usar(Engenhocas.Q)
	igual(engenhocas.usar(Engenhocas.E), G, "E pronto mesmo com Q recarregando")


func teste_o_bau_so_da_o_que_ainda_falta() -> void:
	var engenhocas := _novas()
	igual(engenhocas.faltando().size(), 2, "nenhuma ainda")
	engenhocas.receber(G)
	igual(engenhocas.faltando(), [B], "falta o escudo")
	igual(engenhocas.receber(G), -1, "a repetida não entra")


func teste_pronta_diz_se_da_para_usar_sem_gastar() -> void:
	var engenhocas := _novas()
	verdadeiro(not engenhocas.pronta(Engenhocas.Q), "vazio não está pronto")
	engenhocas.receber(G)
	verdadeiro(engenhocas.pronta(Engenhocas.Q), "recebido, pronto")
	verdadeiro(engenhocas.pronta(Engenhocas.Q), "perguntar não gasta")
	engenhocas.usar(Engenhocas.Q)
	verdadeiro(not engenhocas.pronta(Engenhocas.Q), "recarregando")


func teste_existem_a_mola_portatil_e_o_boneco_de_cera() -> void:
	# G-028: engenhocas novas, achadas em baús como as outras.
	var engenhocas := Engenhocas.new(Ajustes.RECARGA_DAS_ENGENHOCAS)
	var faltando := engenhocas.faltando()
	verdadeiro(Engenhocas.Tipo.MOLA in faltando and Engenhocas.Tipo.BONECO_DE_CERA in faltando, "no sorteio do baú")
	igual(engenhocas.receber(Engenhocas.Tipo.MOLA), Engenhocas.Q, "a mola no Q")
	igual(engenhocas.receber(Engenhocas.Tipo.BONECO_DE_CERA), Engenhocas.E, "o boneco no E")
	igual(engenhocas.usar(Engenhocas.Q), Engenhocas.Tipo.MOLA, "usa a mola")
	verdadeiro(not engenhocas.pronta(Engenhocas.Q), "e ela recarrega")

extends CasoDeTeste
## Oficina de Dédalo (docs/REWORK.md, "Fora da partida"): melhorias permanentes compradas com
## penas douradas, guardadas entre partidas num arquivo próprio (os testes usam um só deles).
## Preços destes testes: os da tabela de Oficina.MELHORIAS (pulo: 10, 20 e 35; carretel: 25).

const ARQUIVO := "user://oficina_teste.cfg"
const R := Oficina.Resultado


func teste_comeca_sem_penas_e_sem_melhorias() -> void:
	var oficina := Oficina.new()
	igual(oficina.penas_douradas, 0, "penas douradas")
	for id in Oficina.MELHORIAS:
		igual(oficina.nivel(id), 0, "nível de %s" % id)


func teste_sem_melhoria_o_jogo_fica_igual() -> void:
	# A dificuldade não muda para quem não comprou nada (G-034).
	var oficina := Oficina.new()
	quase_igual(oficina.multiplicador_do_pulo(), 1.0, "pulo")
	quase_igual(oficina.multiplicador_da_velocidade(), 1.0, "velocidade")
	quase_igual(oficina.multiplicador_do_intervalo_das_flechas(), 1.0, "flechas")
	igual(oficina.penas_a_mais(), 0, "penas")
	igual(oficina.carreteis_a_mais(), 0, "carretéis")
	verdadeiro(not oficina.comeca_com_bencao(), "bênção inicial")
	quase_igual(oficina.sorte(), 1.0, "sorte")


func teste_comprar_gasta_as_penas_e_sobe_o_nivel() -> void:
	var oficina := Oficina.new()
	oficina.ganhar(30)
	igual(oficina.preco("pulo"), 10, "preço do 1º nível")
	igual(oficina.comprar("pulo"), R.COMPRADA, "comprou")
	igual(oficina.nivel("pulo"), 1, "nível")
	igual(oficina.penas_douradas, 20, "sobraram 20")
	igual(oficina.preco("pulo"), 20, "o 2º nível custa mais")
	verdadeiro(oficina.multiplicador_do_pulo() > 1.0, "o pulo melhorou")


func teste_sem_penas_nao_compra() -> void:
	var oficina := Oficina.new()
	oficina.ganhar(9)
	igual(oficina.comprar("pulo"), R.FALTAM_PENAS, "faltou 1")
	igual(oficina.nivel("pulo"), 0, "nível igual")
	igual(oficina.penas_douradas, 9, "penas iguais")


func teste_no_nivel_maximo_nao_compra_mais() -> void:
	var oficina := Oficina.new()
	oficina.ganhar(1000)
	igual(oficina.comprar("carretel"), R.COMPRADA, "o carretel a mais tem um nível só")
	igual(oficina.comprar("carretel"), R.NO_MAXIMO, "segunda vez")
	igual(oficina.preco("carretel"), -1, "sem preço no máximo")
	igual(oficina.penas_douradas, 975, "gastou só uma vez")
	igual(oficina.carreteis_a_mais(), 1, "um carretel a mais")


func teste_as_melhorias_ficam_guardadas_entre_partidas() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))
	var oficina := Oficina.new()
	oficina.ganhar(100)
	oficina.comprar("pulo")
	oficina.comprar("pulo")
	oficina.comprar("vida")
	igual(oficina.salvar(ARQUIVO), OK, "salvou")
	var lida := Oficina.ler(ARQUIVO)
	igual(lida.nivel("pulo"), 2, "pulo lido")
	igual(lida.nivel("vida"), 1, "vida lida")
	igual(lida.nivel("velocidade"), 0, "o que não comprou continua em 0")
	igual(lida.penas_douradas, oficina.penas_douradas, "penas douradas lidas")
	igual(lida.penas_a_mais(), 1, "uma pena a mais no começo")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))


func teste_sem_arquivo_ou_com_arquivo_estragado_comeca_do_zero_sem_quebrar() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))
	igual(Oficina.ler(ARQUIVO).penas_douradas, 0, "sem arquivo")
	var arquivo := ConfigFile.new()
	arquivo.set_value("oficina", "penas_douradas", -50)
	arquivo.set_value("melhorias", "pulo", 99)
	arquivo.set_value("melhorias", "melhoria_que_nao_existe", 2)
	arquivo.save(ARQUIVO)
	var lida := Oficina.ler(ARQUIVO)
	igual(lida.penas_douradas, 0, "penas negativas viram 0")
	igual(lida.nivel("pulo"), 3, "nível acima do máximo fica no máximo")
	igual(lida.nivel("melhoria_que_nao_existe"), 0, "melhoria desconhecida é ignorada")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))


func teste_penas_douradas_ganhas_numa_partida() -> void:
	# 1 a cada 50 m; 5 por chegar ao chefe; 20 pelo final verdadeiro; 40 pelo secreto.
	igual(Oficina.penas_da_partida(49.0, false, Finais.Final.NENHUM), 0, "49 m")
	igual(Oficina.penas_da_partida(450.0, false, Finais.Final.NENHUM), 9, "450 m")
	igual(Oficina.penas_da_partida(900.0, true, Finais.Final.NENHUM), 23, "chegou ao chefe e caiu")
	igual(Oficina.penas_da_partida(900.0, true, Finais.Final.VERDADEIRO), 43, "final verdadeiro")
	igual(Oficina.penas_da_partida(900.0, true, Finais.Final.SECRETO), 63, "final secreto")

extends Node
## Autoload "Partida": estado da partida em andamento — score, penas e poder ativo.
## Qualquer cena lê daqui (ex.: o HUD). A cena do jogo chama nova_partida() ao começar e
## encerrar() no fim; depois do fim, altura e golpes não mudam mais nada.

signal pena_perdida   ## o HUD escuta e solta a pena
signal golpe_absorvido   ## Fácil: o golpe não tirou pena (o HUD pode mostrar)
signal pena_reposta
signal engenhoca_recebida(tipo: Engenhocas.Tipo, espaco: int)   ## o tutorial ensina a engenhoca
signal engenhoca_usada(espaco: int)
signal bencao_escolhida(deus: Bencaos.Deus)
signal fio_usado
signal dracmas_mudaram(total: int)   ## o HUD mostra; a loja de Hermes gasta (G-028)
signal reliquia_achada(id: String)    ## G-028: o HUD mostra
signal desafio_comecou                ## a relíquia da Subida: subir sem levar golpe
signal desafio_perdido
signal conquista_ganha(id: String)    ## o HUD avisa na tela
signal pausou                ## o menu de pausa abriu (o tutorial ensina o ESC)
signal tutorial_refeito       ## o menu de pausa mandou refazer o tutorial

## O que o tutorial já ensinou, guardado entre partidas (Tutorial, user://tutorial.cfg).
var tutorial := Tutorial.new()
var _caminho_do_tutorial := Tutorial.CAMINHO_PADRAO

var placar := Placar.new(Ajustes.PONTOS_POR_METRO)
var poderes := Poderes.new(Ajustes.DURACAO_DOS_PODERES)
var penas := Penas.new(Ajustes.PENAS_NO_COMECO)
## O modo de dificuldade desta partida (decisão J): lido de Sons.opcoes em nova_partida.
var modo := ModoDeDificuldade.de("normal")
var _modo_de_teste := ""     ## as sondas fixam o modo sem mexer no arquivo de opções
var _golpes_da_partida := 0
var fio := FioDeAriadne.new(Ajustes.CARRETEIS_NO_COMECO)
var engenhocas := Engenhocas.new(Ajustes.RECARGA_DAS_ENGENHOCAS)
var bencaos := Bencaos.new()
var em_andamento := false
## Moeda da partida (G-028): inimigos derrubados dão dracmas; a loja de Hermes gasta.
var dracmas := 0
## Bênção de Atena: quantos olhares do Sol do chefe ela ainda bloqueia (G-030: na subida não há olhar).
var bloqueios_de_atena := 0
## Menu de teste (F1, só debug): sem perder penas e sem morrer na queda.
var invencivel := false
## Menu de teste: a próxima partida começa nesta fase (0 = Creta). Volta a 0 ao ser usada.
var fase_inicial := 0
## Recorde salvo no computador (Ajustes.RECORDE). Onde fica: ArquivoDeRecorde.
var recorde := Recorde.new()
## Relíquias de Dédalo guardadas entre partidas (G-028, user://reliquias.cfg).
var reliquias := Reliquias.new()
var _caminho_das_reliquias := Reliquias.CAMINHO_PADRAO
## Fora da partida (docs/REWORK.md): a Oficina de Dédalo (penas douradas e melhorias permanentes)
## e as Conquistas, guardadas entre partidas em user://oficina.cfg e user://conquistas.cfg.
var oficina := Oficina.new()
var conquistas := Conquistas.new()
var _caminho_da_oficina := Oficina.CAMINHO_PADRAO
var _caminho_das_conquistas := Conquistas.CAMINHO_PADRAO
## O que a partida já fez, para as conquistas.
var feitos := Feitos.new(Ajustes.PEDACOS_POR_FASE * Pedacos.ALTURA)
## Menu de teste (F1): quantas relíquias contam na batalha do chefe (-1 = as guardadas de verdade).
## Assim dá para ver os dois finais sem mexer no arquivo das relíquias de quem joga.
var reliquias_para_teste := -1
## A partida chegou ao chefe Sol; e, quando ela acaba, qual final teve (NENHUM = Ícaro morreu).
var chegou_ao_chefe := false
var final := Finais.Final.NENHUM
## O que a última partida rendeu (a tela de fim de partida e os créditos mostram).
var penas_douradas_da_partida := 0
var conquistas_da_partida: Array[String] = []
var ultima_foi_recorde := false            ## recorde de score
var ultima_altura_foi_recorde := false
var _caminho_do_recorde := ArquivoDeRecorde.CAMINHO_PADRAO


func _ready() -> void:
	_carregar_recorde()
	tutorial = Tutorial.ler(_caminho_do_tutorial, Ajustes.REFAZER_TUTORIAL)
	reliquias = Reliquias.ler(_caminho_das_reliquias)
	oficina = Oficina.ler(_caminho_da_oficina)
	conquistas = Conquistas.ler(_caminho_das_conquistas)
	fio_usado.connect(func() -> void: _conquistar(feitos.salvo_pelo_fio()))
	bencao_escolhida.connect(func(_deus: Bencaos.Deus) -> void: _conquistar(feitos.tem_bencaos(bencaos.escolhidas().size())))


## Troca o arquivo da Oficina (os testes de fumaça e as sondas usam um arquivo próprio).
func usar_arquivo_da_oficina(caminho: String) -> void:
	_caminho_da_oficina = caminho
	oficina = Oficina.ler(caminho)


func usar_arquivo_das_conquistas(caminho: String) -> void:
	_caminho_das_conquistas = caminho
	conquistas = Conquistas.ler(caminho)


## Compra uma melhoria na Oficina e guarda no arquivo.
func comprar_na_oficina(id: String) -> Oficina.Resultado:
	var resultado := oficina.comprar(id)
	if resultado == Oficina.Resultado.COMPRADA:
		oficina.salvar(_caminho_da_oficina)
	return resultado


## A partida cumpriu estas conquistas: as que ainda não tinha dão as penas douradas e ficam guardadas.
func _conquistar(ids: Array) -> void:
	for id: String in ids:
		if not conquistas.ganhar(id):
			continue
		oficina.ganhar(Conquistas.de(id)["penas"])
		conquistas_da_partida.append(id)
		conquistas.salvar(_caminho_das_conquistas)
		oficina.salvar(_caminho_da_oficina)
		conquista_ganha.emit(id)


## Troca o arquivo das relíquias (o teste de fumaça usa um arquivo próprio).
func usar_arquivo_de_reliquias(caminho: String) -> void:
	_caminho_das_reliquias = caminho
	reliquias = Reliquias.ler(caminho)


## Ícaro pegou a relíquia: fica guardada no arquivo na hora.
func achar_reliquia(id: String) -> void:
	if reliquias.achar(id):
		reliquias.salvar(_caminho_das_reliquias)
		reliquia_achada.emit(id)
		_conquistar(feitos.tem_reliquias(reliquias.quantas()))


## Menu de teste: dá todas ou esquece todas.
func definir_reliquias(todas: bool) -> void:
	reliquias.zerar()
	if todas:
		for id in Reliquias.TODAS:
			reliquias.achar(id)
	reliquias.salvar(_caminho_das_reliquias)
	reliquia_achada.emit("")


## Troca o arquivo do tutorial (o teste de fumaça usa um arquivo próprio, sempre do zero).
func usar_arquivo_de_tutorial(caminho: String) -> void:
	_caminho_do_tutorial = caminho
	tutorial = Tutorial.ler(caminho, true)


## Uma lição foi aprendida: guarda no arquivo.
func aprender(licao: String) -> void:
	if not tutorial.precisa_ensinar(licao):
		return
	tutorial.aprendeu(licao)
	tutorial.salvar(_caminho_do_tutorial)


## Esquece o que o tutorial ensinou e ensina tudo de novo (menu de pausa).
func refazer_tutorial() -> void:
	tutorial = Tutorial.new()
	tutorial.salvar(_caminho_do_tutorial)
	tutorial_refeito.emit()


## Ferramentas de teste (fumaça, sondas, captura): troca de uma vez todos os arquivos que a partida
## grava (recorde, tutorial do zero, relíquias, Oficina e Conquistas) por arquivos com `prefixo`, para
## não mexer no que é de quem joga. Devolve os caminhos, para a ferramenta apagar no fim. Save novo
## entra aqui, e não em cada ferramenta.
func usar_arquivos_de_teste(prefixo: String) -> Array[String]:
	var caminhos: Array[String] = []
	for nome in ["recorde", "tutorial", "reliquias", "oficina", "conquistas"]:
		var caminho := "user://%s_%s.cfg" % [prefixo, nome]
		DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
		caminhos.append(caminho)
	usar_arquivo_de_recorde(caminhos[0])
	usar_arquivo_de_tutorial(caminhos[1])
	usar_arquivo_de_reliquias(caminhos[2])
	usar_arquivo_da_oficina(caminhos[3])
	usar_arquivo_das_conquistas(caminhos[4])
	return caminhos


## Troca o arquivo do recorde (o teste de fumaça usa um arquivo próprio).
func usar_arquivo_de_recorde(caminho: String) -> void:
	_caminho_do_recorde = caminho
	_carregar_recorde()


## Começa uma partida. As melhorias da Oficina entram aqui: penas e carretéis a mais, a sorte nas
## bênçãos e a bênção inicial (uma comum sorteada).
func nova_partida() -> void:
	placar = Placar.new(Ajustes.PONTOS_POR_METRO)
	poderes = Poderes.new(Ajustes.DURACAO_DOS_PODERES)
	modo = ModoDeDificuldade.de(_modo_de_teste if _modo_de_teste != "" else Sons.opcoes.dificuldade)
	_golpes_da_partida = 0
	penas = Penas.new(modo.penas(Ajustes.PENAS_NO_COMECO) + oficina.penas_a_mais())
	fio = FioDeAriadne.new(Ajustes.CARRETEIS_NO_COMECO + oficina.carreteis_a_mais())
	engenhocas = Engenhocas.new(Ajustes.RECARGA_DAS_ENGENHOCAS)
	bencaos = Bencaos.new()
	bencaos.sorte = oficina.sorte()
	bloqueios_de_atena = 0
	dracmas = 0
	feitos = Feitos.new(Ajustes.PEDACOS_POR_FASE * Pedacos.ALTURA)
	chegou_ao_chefe = false
	final = Finais.Final.NENHUM
	penas_douradas_da_partida = 0
	conquistas_da_partida = []
	reliquias_para_teste = -1
	em_andamento = true
	if oficina.comeca_com_bencao():
		var comuns := Bencaos.Deus.values().filter(func(deus: int) -> bool: return Bencaos.RARIDADE[deus] == Bencaos.Raridade.COMUM)
		aplicar_bencao(comuns.pick_random())


## Ícaro ganha a bênção (no altar, na loja, na Oficina ou pelo menu de teste). A maioria vale
## pela consulta a Partida.bencaos; Atena guarda um bloqueio para o olhar do Sol do chefe (G-030,
## G-038). Devolve false se ele já tinha.
func aplicar_bencao(deus: Bencaos.Deus) -> bool:
	if bencaos.tem(deus):
		return false
	bencaos.escolher(deus)
	if deus == Bencaos.Deus.ATENA:
		bloqueios_de_atena += Ajustes.OLHARES_BLOQUEADOS_POR_ATENA
	elif deus == Bencaos.Deus.PENA_DE_ATENA:
		penas.aumentar_maximo(Ajustes.PENAS_A_MAIS_DE_ATENA)
		pena_reposta.emit()
	elif deus == Bencaos.Deus.MARE_DE_POSEIDON:
		fio.ganhar(Ajustes.CARRETEIS_DA_MARE)
	bencao_escolhida.emit(deus)
	return true


## A subida acabou e a batalha do chefe Sol vai começar: a partida continua (penas, bênçãos,
## engenhocas e dracmas vão junto).
func entrar_no_chefe() -> void:
	chegou_ao_chefe = true
	_conquistar(feitos.chegou_ao_chefe())


## As relíquias que contam na supernova.
func reliquias_no_chefe() -> int:
	return reliquias_para_teste if reliquias_para_teste >= 0 else reliquias.quantas()


## Um inimigo foi derrubado por Ícaro (as conquistas contam).
func inimigo_derrubado() -> void:
	if em_andamento:
		_conquistar(feitos.derrubou_inimigo())


## Ícaro comprou na loja de Hermes.
func comprou_na_loja() -> void:
	_conquistar(feitos.comprou())


## Fim da partida (Ícaro morreu, ou um dos dois finais): o score fica congelado, e é ele que os
## créditos mostram. Conta as penas douradas da partida e a conquista do final, e guarda tudo.
func encerrar(final_ := Finais.Final.NENHUM) -> void:
	if not em_andamento:
		return
	em_andamento = false
	final = final_
	_conquistar(feitos.terminou(final))
	penas_douradas_da_partida = Oficina.penas_da_partida(placar.altura_maxima(), chegou_ao_chefe, final)
	oficina.ganhar(penas_douradas_da_partida)
	oficina.salvar(_caminho_da_oficina)
	if Ajustes.RECORDE:
		ultima_foi_recorde = recorde.registrar_partida(placar.score(), placar.altura_maxima())
		ultima_altura_foi_recorde = recorde.ultima_altura_foi_recorde
		ArquivoDeRecorde.salvar(recorde, _caminho_do_recorde)


func registrar_altura(altura: float) -> void:
	if em_andamento:
		placar.registrar_altura(altura)
		_conquistar(feitos.subiu(placar.altura_maxima()))


## Um golpe arranca uma pena. Devolve true se Ícaro ficou sem nenhuma.
func arrancar_pena() -> bool:
	if not em_andamento or invencivel:
		return false
	_golpes_da_partida += 1
	if modo.absorve(_golpes_da_partida):   # Fácil: golpe sim, golpe não (a pena fica)
		golpe_absorvido.emit()
		return false
	penas.arrancar()
	feitos.levou_golpe()
	pena_perdida.emit()
	return penas.acabaram()


## As sondas (dificuldade e chefe) fixam o modo sem mexer em user://opcoes.cfg ("" = o das opções).
func definir_dificuldade_para_teste(qual: String) -> void:
	_modo_de_teste = qual


func ganhar_dracmas(quantas: int) -> void:
	if not em_andamento:
		return
	dracmas += quantas
	dracmas_mudaram.emit(dracmas)


## Gasta, se tiver: devolve se gastou.
func gastar_dracmas(quantas: int) -> bool:
	if not em_andamento or dracmas < quantas:
		return false
	dracmas -= quantas
	dracmas_mudaram.emit(dracmas)
	return true


## Uma pena solta: repõe uma, se couber. Devolve se repôs.
func repor_pena() -> bool:
	if not em_andamento or not penas.repor():
		return false
	pena_reposta.emit()
	return true


func _carregar_recorde() -> void:
	recorde = ArquivoDeRecorde.ler(_caminho_do_recorde) if Ajustes.RECORDE else Recorde.new()


func _process(delta: float) -> void:
	if em_andamento:
		poderes.avancar(delta)
		engenhocas.avancar(delta)

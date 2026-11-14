extends Node
## Autoload "Partida": estado da partida em andamento — score, penas e poder ativo.
## Qualquer cena lê daqui (ex.: o HUD). A cena do jogo chama nova_partida() ao começar e
## encerrar() no fim; depois do fim, altura e golpes não mudam mais nada.

signal pena_perdida   ## o HUD escuta e solta a pena
signal pena_reposta
signal engenhoca_recebida(tipo: Engenhocas.Tipo, espaco: int)   ## o tutorial ensina a engenhoca
signal engenhoca_usada(espaco: int)
signal bencao_escolhida(deus: Bencaos.Deus)
signal fio_usado
signal dracmas_mudaram(total: int)   ## o HUD mostra; a loja de Hermes gasta (G-028)
signal reliquia_achada(id: String)    ## G-028: o HUD mostra
signal desafio_comecou                ## a relíquia da Subida: subir sem levar golpe
signal desafio_perdido
signal pausou                ## o menu de pausa abriu (o tutorial ensina o ESC)
signal tutorial_refeito       ## o menu de pausa mandou refazer o tutorial

## O que o tutorial já ensinou, guardado entre partidas (Tutorial, user://tutorial.cfg).
var tutorial := Tutorial.new()
var _caminho_do_tutorial := Tutorial.CAMINHO_PADRAO

var placar := Placar.new(Ajustes.PONTOS_POR_METRO)
var poderes := Poderes.new(Ajustes.DURACAO_DOS_PODERES)
var penas := Penas.new(Ajustes.PENAS_NO_COMECO)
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
var ultima_foi_recorde := false            ## recorde de score
var ultima_altura_foi_recorde := false
var _caminho_do_recorde := ArquivoDeRecorde.CAMINHO_PADRAO


func _ready() -> void:
	_carregar_recorde()
	tutorial = Tutorial.ler(_caminho_do_tutorial, Ajustes.REFAZER_TUTORIAL)
	reliquias = Reliquias.ler(_caminho_das_reliquias)


## Troca o arquivo das relíquias (o teste de fumaça usa um arquivo próprio).
func usar_arquivo_de_reliquias(caminho: String) -> void:
	_caminho_das_reliquias = caminho
	reliquias = Reliquias.ler(caminho)


## Ícaro pegou a relíquia: fica guardada no arquivo na hora.
func achar_reliquia(id: String) -> void:
	if reliquias.achar(id):
		reliquias.salvar(_caminho_das_reliquias)
		reliquia_achada.emit(id)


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


## Troca o arquivo do recorde (o teste de fumaça usa um arquivo próprio).
func usar_arquivo_de_recorde(caminho: String) -> void:
	_caminho_do_recorde = caminho
	_carregar_recorde()


func nova_partida() -> void:
	placar = Placar.new(Ajustes.PONTOS_POR_METRO)
	poderes = Poderes.new(Ajustes.DURACAO_DOS_PODERES)
	penas = Penas.new(Ajustes.PENAS_NO_COMECO)
	fio = FioDeAriadne.new(Ajustes.CARRETEIS_NO_COMECO)
	engenhocas = Engenhocas.new(Ajustes.RECARGA_DAS_ENGENHOCAS)
	bencaos = Bencaos.new()
	bloqueios_de_atena = 0
	dracmas = 0
	em_andamento = true


## Fim da partida (chegada ao céu ou queda): o score fica congelado, e é ele que os
## créditos mostram.
func encerrar() -> void:
	if not em_andamento:
		return
	em_andamento = false
	if Ajustes.RECORDE:
		ultima_foi_recorde = recorde.registrar_partida(placar.score(), placar.altura_maxima())
		ultima_altura_foi_recorde = recorde.ultima_altura_foi_recorde
		ArquivoDeRecorde.salvar(recorde, _caminho_do_recorde)


func registrar_altura(altura: float) -> void:
	if em_andamento:
		placar.registrar_altura(altura)


## Um golpe arranca uma pena. Devolve true se Ícaro ficou sem nenhuma.
func arrancar_pena() -> bool:
	if not em_andamento or invencivel:
		return false
	penas.arrancar()
	pena_perdida.emit()
	return penas.acabaram()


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

extends Node
## Autoload "Sons": toca um som pelo nome (a ação). Desde G-027 cada ação tem candidatos em
## assets/audio/sons/<ação>/ e toca o que Gabriel escolheu na galeria de sons (F1), guardado em
## assets/audio/escolha_dos_sons.cfg; até haver escolha, o primeiro em ordem de nome
## (CatalogoDeSons). Sem candidato, silêncio, sem erro. Ação nova: ponha o nome em NOMES e crie
## a pasta. Som próprio de Gabriel: docs/ARQUITETURA.md, "O silêncio por um som".
## A música tema (assets/audio/musica_tema.ogg) toca em loop no menu e no jogo, sem recomeçar na
## troca de cena, porque o tocador vive neste autoload; sem o arquivo, silêncio. A abertura e os
## finais tocam a trilha deles (decisões 5 a 7 de 2026-11-27): "trilha_abertura" e "trilha_finais",
## com candidatos na galeria (F1) como os sons; até Gabriel escolher, toca a candidata 1.

const PASTA := "res://assets/audio/"
const PASTA_DOS_CANDIDATOS := "res://assets/audio/sons/"
const ARQUIVO_DAS_ESCOLHAS := "res://assets/audio/escolha_dos_sons.cfg"
const NOMES := ["pulo", "plataforma_quebrando", "flecha", "asas", "poder", "dano",
	"pula_pula", "acerto", "recorde", "clique", "pena_reposta", "queda", "aviso_do_sol",
	"explosao_do_sol", "luz_bloqueada", "dash", "bater_asas", "planar", "fio", "bau", "gancho",
	"escudo_de_bronze", "engenhoca_sem_alvo", "altar", "bencao", "raio", "guarda_mira",
	"flecha_inimiga", "guarda", "tutorial", "pouso", "passo", "escudo_bloqueou",
	# G-028: plataformas e obstáculos das fases altas
	"coluna_rachando", "coluna_desmoronando", "nuvem_sumindo", "espinhos", "corrente_de_vento",
	"rajada_aviso", "rajada",
	# G-028: inimigos das fases altas e dracmas
	"harpia_aviso", "harpia_ataque", "harpia_derrubado", "grifo_aviso", "grifo_ataque", "grifo_derrubado",
	"espirito_de_fogo_aviso", "espirito_de_fogo_ataque", "espirito_de_fogo_derrubado",
	"fenix_aviso", "fenix_ataque", "fenix_derrubado", "fenix_cinzas", "fenix_renasce", "dracmas",
	# G-028: relíquias, loja, eventos e engenhocas novas
	"reliquia", "desafio_vencido", "desafio_perdido", "loja", "compra", "ventania_aviso", "ventania",
	"raio_aviso", "trovao", "mola", "boneco_de_cera",
	# bloco 5 (G-051): chefe Sol e conquistas; o 1º candidato reaproveita um som que já está no
	# repositório, até Gabriel escolher outro na galeria
	"sol_ferido", "sol_vencido", "supernova", "chefe_fogo", "chefe_lanca_aviso", "chefe_lanca",
	"chefe_chuva_aviso", "chefe_chuva", "chefe_feixe_aviso", "chefe_feixe", "chefe_orbe", "conquista",
	# 2026-11-27: a faixa da supernova que bate no voo de ouro (empurra e atrasa)
	"onda_bateu",
	# 2026-11-27 (decisões 5 a 7): as trilhas da abertura e dos finais; tocam pelo tocar_trilha
	"trilha_abertura", "trilha_finais"]
const MUSICA := "musica_tema"
const EXTENSOES := ["ogg", "wav", "mp3"]
const BARRAMENTO_DA_MUSICA := "Musica"
const BARRAMENTO_DOS_EFEITOS := "Efeitos"

var _sons := {}            ## ação (ou a música) → som carregado que toca
var catalogo := CatalogoDeSons.new({})
var _caminho_das_escolhas := ARQUIVO_DAS_ESCOLHAS
var _galeria := AudioStreamPlayer.new()   ## o candidato que Gabriel está ouvindo na galeria
var _musica := AudioStreamPlayer.new()
var _em_loop := {}   ## nome → tocador que repete até parar_loop
var _tocando := ""   ## a música que está no tocador: MUSICA ou uma trilha
## Volumes de quem joga (menu de pausa), guardados entre partidas.
var opcoes := Opcoes.new()
var _caminho_das_opcoes := Opcoes.CAMINHO_PADRAO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for barramento in [BARRAMENTO_DA_MUSICA, BARRAMENTO_DOS_EFEITOS]:
		if AudioServer.get_bus_index(barramento) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, barramento)
	_musica.name = "Musica"
	_musica.bus = BARRAMENTO_DA_MUSICA
	add_child(_musica)
	usar_arquivo_de_opcoes(Opcoes.CAMINHO_PADRAO)
	_galeria.bus = BARRAMENTO_DOS_EFEITOS
	add_child(_galeria)
	for extensao in EXTENSOES:
		if ResourceLoader.exists(PASTA + MUSICA + "." + extensao):
			_sons[MUSICA] = load(PASTA + MUSICA + "." + extensao)
			break
	carregar_candidatos(_caminho_das_escolhas)


## Lê os candidatos de cada ação e as escolhas, e carrega o som que toca em cada ação.
func carregar_candidatos(caminho_das_escolhas: String) -> void:
	_caminho_das_escolhas = caminho_das_escolhas
	var candidatos := {}
	for nome in NOMES:
		var lista := []
		for arquivo in ResourceLoader.list_directory(PASTA_DOS_CANDIDATOS + nome):
			if arquivo.get_extension() in EXTENSOES:
				lista.append(arquivo)
		candidatos[nome] = lista
	catalogo = CatalogoDeSons.new(candidatos)
	catalogo.ler_escolhas(caminho_das_escolhas)
	for nome in NOMES:
		_carregar(nome)


func _carregar(nome: String) -> void:
	var arquivo := catalogo.arquivo_de(nome)
	_sons[nome] = load(caminho_do_candidato(nome, arquivo)) if arquivo != "" else null


func caminho_do_candidato(nome: String, arquivo: String) -> String:
	return PASTA_DOS_CANDIDATOS + nome + "/" + arquivo


## Galeria: toca um candidato, parando o anterior.
func ouvir(nome: String, arquivo: String) -> void:
	_galeria.stop()
	_galeria.stream = load(caminho_do_candidato(nome, arquivo))
	_galeria.play()


## Galeria: Gabriel escolheu este candidato. Guarda no arquivo do projeto e passa a tocá-lo.
func escolher(nome: String, arquivo: String) -> Error:
	catalogo.escolher(nome, arquivo)
	_carregar(nome)
	return catalogo.salvar_escolhas(_caminho_das_escolhas)


func tocar(nome: String) -> void:
	if not nome in NOMES:
		push_warning("Som sem nome registrado em Sons.NOMES: %s" % nome)
		return
	var som: AudioStream = _sons.get(nome)
	if som == null:
		return
	var tocador := AudioStreamPlayer.new()
	tocador.stream = som
	tocador.bus = BARRAMENTO_DOS_EFEITOS
	add_child(tocador)
	tocador.finished.connect(tocador.queue_free)
	tocador.play()


## Toca o som com o tom subindo durante `duracao` segundos (o aviso na fonte dos golpes do Senhor do
## Sol, 2026-11-17): quanto mais agudo, mais perto do golpe.
func tocar_subindo(nome: String, duracao: float) -> void:
	if not nome in NOMES or _sons.get(nome) == null:
		return
	var tocador := AudioStreamPlayer.new()
	tocador.stream = _sons[nome]
	tocador.bus = BARRAMENTO_DOS_EFEITOS
	tocador.pitch_scale = Ajustes.TOM_NO_COMECO_DO_AVISO
	add_child(tocador)
	tocador.finished.connect(tocador.queue_free)
	tocador.play()
	tocador.create_tween().tween_property(tocador, "pitch_scale", Ajustes.TOM_NO_FIM_DO_AVISO, maxf(0.05, duracao)) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Toca o som repetindo até parar_loop(nome) (o vento de planar). Chamar de novo não reinicia.
func tocar_em_loop(nome: String) -> void:
	if _em_loop.has(nome) or not nome in NOMES or _sons.get(nome) == null:
		return
	var tocador := AudioStreamPlayer.new()
	tocador.stream = _sons[nome]
	tocador.bus = BARRAMENTO_DOS_EFEITOS
	add_child(tocador)
	tocador.finished.connect(tocador.play)
	tocador.play()
	_em_loop[nome] = tocador


func parar_loop(nome: String) -> void:
	if _em_loop.has(nome):
		_em_loop[nome].queue_free()
		_em_loop.erase(nome)


## Começa a música tema em loop (se o arquivo existir). Chamar de novo não reinicia; se uma trilha
## (abertura, finais) está tocando, volta para a tema.
func tocar_musica() -> void:
	_tocar_no_tocador_da_musica(MUSICA)


## A trilha de um momento (decisões 5 a 7 de 2026-11-27): "trilha_abertura" ou "trilha_finais", a
## candidata escolhida na galeria (ou a 1), em loop, no lugar da tema.
func tocar_trilha(nome: String) -> void:
	_tocar_no_tocador_da_musica(nome)


## A música que está tocando agora (MUSICA, uma trilha ou "" em silêncio).
func musica_tocando() -> String:
	return _tocando if _musica.playing else ""


## A voz da narração fala: a música abaixa (MUSICA_DEBAIXO_DA_VOZ) e volta quando ela acaba.
func abaixar_musica(sim: bool) -> void:
	var alvo := Ajustes.VOLUME_DA_MUSICA + (Ajustes.MUSICA_DEBAIXO_DA_VOZ if sim else 0.0)
	create_tween().tween_property(_musica, "volume_db", alvo, 0.4)


func _tocar_no_tocador_da_musica(nome: String) -> void:
	var musica: AudioStream = _sons.get(nome)
	if not Ajustes.MUSICA or musica == null or (_musica.playing and _tocando == nome):
		return
	# Loop decidido por Gabriel em 2026-09-28: repete o arquivo inteiro, do fim ao segundo 0.
	# O silêncio final foi cortado no próprio .ogg, então o fade-out emenda direto no fade-in.
	if musica is AudioStreamOggVorbis or musica is AudioStreamMP3:
		musica.loop = true
		musica.loop_offset = 0.0
	elif musica is AudioStreamWAV:
		musica.loop_mode = AudioStreamWAV.LOOP_FORWARD
		musica.loop_end = int(musica.get_length() * musica.mix_rate)
	_musica.stream = musica
	_musica.volume_db = Ajustes.VOLUME_DA_MUSICA
	_musica.play()
	_tocando = nome


## Troca o arquivo das opções (o teste de fumaça usa um arquivo próprio) e aplica os volumes.
func usar_arquivo_de_opcoes(caminho: String) -> void:
	_caminho_das_opcoes = caminho
	opcoes = Opcoes.ler(caminho)
	_aplicar_volumes()


## Volume de 0 a 1 da música ou dos efeitos; guarda no arquivo das opções.
func definir_volume(barramento: String, volume: float) -> void:
	if barramento == BARRAMENTO_DA_MUSICA:
		opcoes.musica = clampf(volume, 0.0, 1.0)
	else:
		opcoes.efeitos = clampf(volume, 0.0, 1.0)
	_aplicar_volumes()
	opcoes.salvar(_caminho_das_opcoes)


## Acessibilidade (menu de pausa): menos clarões e menos tremor; guarda no arquivo das opções.
func definir_acessibilidade(menos_claroes: bool, menos_tremor: bool) -> void:
	opcoes.menos_claroes = menos_claroes
	opcoes.menos_tremor = menos_tremor
	opcoes.salvar(_caminho_das_opcoes)


## Jogo (tela inicial e pausa, decisões J e K): a dificuldade e o pulo automático; guarda no arquivo.
func definir_jogo(dificuldade: String, pulo_automatico: bool) -> void:
	opcoes.dificuldade = dificuldade if dificuldade in Opcoes.DIFICULDADES else "normal"
	opcoes.pulo_automatico = pulo_automatico
	opcoes.salvar(_caminho_das_opcoes)


func _aplicar_volumes() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BARRAMENTO_DA_MUSICA), Opcoes.em_decibeis(opcoes.musica))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BARRAMENTO_DOS_EFEITOS), Opcoes.em_decibeis(opcoes.efeitos))

extends Node
## Autoload "Sons": toca um som pelo nome. Cada nome procura um arquivo em assets/audio/
## (ex.: assets/audio/pulo.ogg). Enquanto o arquivo não existir, o som fica em silêncio,
## sem erro. Para acrescentar um som novo, ponha o nome em NOMES.
## A música tema (assets/audio/musica_tema.ogg) toca em loop da tela inicial ao fim, sem
## recomeçar na troca de cena, porque o tocador vive neste autoload; sem o arquivo, silêncio.

const PASTA := "res://assets/audio/"
const NOMES := ["pulo", "plataforma_quebrando", "flecha", "asas", "poder", "dano",
	"pula_pula", "acerto", "recorde", "clique", "pena_reposta", "queda", "aviso_do_sol",
	"explosao_do_sol", "luz_bloqueada", "dash", "bater_asas", "planar", "fio", "bau", "gancho",
	"escudo_de_bronze", "engenhoca_sem_alvo", "altar", "bencao", "raio", "guarda_mira",
	"flecha_inimiga", "guarda", "tutorial", "pouso", "passo", "escudo_bloqueou"]
const MUSICA := "musica_tema"
const EXTENSOES := ["ogg", "wav", "mp3"]
const BARRAMENTO_DA_MUSICA := "Musica"
const BARRAMENTO_DOS_EFEITOS := "Efeitos"

var _sons := {}
var _musica := AudioStreamPlayer.new()
var _em_loop := {}   ## nome → tocador que repete até parar_loop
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
	for nome in NOMES + [MUSICA]:
		for extensao in EXTENSOES:
			var caminho: String = PASTA + nome + "." + extensao
			if ResourceLoader.exists(caminho):
				_sons[nome] = load(caminho)
				break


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


## Começa a música tema em loop (se o arquivo existir). Chamar de novo não reinicia.
func tocar_musica() -> void:
	var musica: AudioStream = _sons.get(MUSICA)
	if not Ajustes.MUSICA or musica == null or _musica.playing:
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


func _aplicar_volumes() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BARRAMENTO_DA_MUSICA), Opcoes.em_decibeis(opcoes.musica))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BARRAMENTO_DOS_EFEITOS), Opcoes.em_decibeis(opcoes.efeitos))

extends CanvasLayer
## HUD (G-031: uma linguagem só, tamanhos de TemaDoJogo). No canto de cima, por ordem de
## importância: as penas (a vida) e o carretel; as relíquias e as dracmas; a altura em metros (o
## score são os metros × 10 e não tinha unidade: proposta G-044); o recorde; as bênçãos; o poder
## ativo com a barra. No alto, ao centro, uma coisa de cada vez: a faixa com o nome da fase e, logo
## abaixo, os avisos (em fila). O meio da tela fica livre para o pulo; o tutorial fica no rodapé.
## Lê a Partida.

var _contador := ContadorAnimado.new(Ajustes.RAPIDEZ_DA_CONTAGEM)
var _score_mostrado := -1

@onready var _score: Label = $Margem/Linhas/Altura
@onready var _recorde: Label = $Margem/Linhas/Recorde
@onready var _poder: Label = $Margem/Linhas/Poder
@onready var _barra: ProgressBar = $Margem/Linhas/BarraDoPoder
@onready var _faixa: Control = $Faixa
@onready var _nome_do_cenario: Label = $Faixa/Linhas/Nome
@onready var _frase_do_cenario: Label = $Faixa/Linhas/Frase
@onready var _aviso: Label = $Aviso
@onready var _bencaos: Label = $Margem/Linhas/Bencaos


var _dracmas: Label
var _fila_de_avisos: Array[String] = []
var _avisando := false


func _ready() -> void:
	# G-028: relíquias guardadas e dracmas da partida, embaixo das penas.
	var linha := HBoxContainer.new()
	linha.name = "Tesouro"
	linha.add_theme_constant_override("separation", 18)
	$Margem/Linhas.add_child(linha)
	$Margem/Linhas.move_child(linha, $Margem/Linhas/Vida.get_index() + 1)
	var reliquias := ReliquiasNoHud.new()
	reliquias.name = "Reliquias"
	linha.add_child(reliquias)
	_dracmas = Label.new()
	_dracmas.name = "Dracmas"
	_dracmas.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
	_dracmas.add_theme_color_override("font_color", Paleta.DOURADO_CLARO)
	_recorde.add_theme_color_override("font_color", Paleta.TEXTO_APAGADO)
	_score.add_theme_color_override("font_color", Paleta.DOURADO_CLARO)
	linha.add_child(_dracmas)
	_faixa.modulate.a = 0.0
	_faixa.add_to_group("titulo_da_fase")   # o aviso de conquista espera a faixa sair (não a cobre)
	_aviso.modulate.a = 0.0
	_recorde.visible = Ajustes.RECORDE and Partida.recorde.melhor_score > 0
	_recorde.text = Textos.RECORDE_NO_HUD % roundi(Partida.recorde.melhor_altura)


func _process(delta: float) -> void:
	var score := Partida.placar.score()
	if Ajustes.CONTAGEM_DO_SCORE:
		_contador.avancar(score, delta)
		score = _contador.valor()
	if score != _score_mostrado:
		if score > _score_mostrado and _score_mostrado >= 0 and Ajustes.CONTAGEM_DO_SCORE:
			_score.scale = Vector2(1.08, 1.08)
		_score_mostrado = score
		_score.text = Textos.ALTURA_NO_HUD % floori(score / Ajustes.PONTOS_POR_METRO)
	_score.scale = _score.scale.lerp(Vector2.ONE, 1.0 - exp(-12.0 * delta))
	_dracmas.text = Textos.DRACMAS_NO_HUD % Partida.dracmas
	var nomes := PackedStringArray()
	for deus in Partida.bencaos.escolhidas():
		nomes.append(Textos.DEUSES[deus])
	_bencaos.text = Textos.BENCAOS_NO_HUD % " · ".join(nomes) if not nomes.is_empty() else ""
	var ativo := Partida.poderes.ativo()
	if ativo == Poderes.Tipo.NENHUM:
		_poder.text = ""
		_barra.visible = false
	else:
		var restante := Partida.poderes.tempo_restante()
		_poder.text = Textos.PODER_NO_HUD % [Textos.NOMES_DOS_PODERES[ativo], ceili(restante)]
		_barra.visible = Ajustes.BARRA_DO_PODER
		_barra.max_value = Ajustes.DURACAO_DOS_PODERES[ativo]
		_barra.value = restante
		_barra.modulate = ItemDePoder.CORES[ativo]


## Faixa com o nome do cenário (e uma frase) ao entrar nele.
func mostrar_cenario(nome: String, frase: String) -> void:
	if not Ajustes.FAIXA_DO_CENARIO:
		return
	_nome_do_cenario.text = nome
	_frase_do_cenario.text = frase
	_frase_do_cenario.visible = frase != ""
	_faixa.position.y = -24.0
	_faixa.modulate.a = 0.02   # já conta como na tela: o aviso de conquista espera desde este quadro
	var entrada := create_tween()
	entrada.set_parallel()
	entrada.tween_property(_faixa, "modulate:a", 1.0, 0.3)
	entrada.tween_property(_faixa, "position:y", 0.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	entrada.chain().tween_interval(Ajustes.TEMPO_DA_FAIXA_DO_CENARIO)
	entrada.chain().tween_property(_faixa, "modulate:a", 0.0, 0.6)


## Aviso no alto, abaixo da faixa da fase ("Novo recorde!", a bênção ganha, a relíquia). Um de
## cada vez: se já há um na tela, o novo espera a vez (antes um apagava o outro, em cima de Ícaro).
func avisar(texto: String) -> void:
	if texto == "":
		return
	_fila_de_avisos.append(texto)
	if not _avisando:
		_proximo_aviso()


func _proximo_aviso() -> void:
	if _fila_de_avisos.is_empty():
		_avisando = false
		return
	_avisando = true
	_aviso.text = _fila_de_avisos.pop_front()
	_aviso.modulate.a = 0.0
	var aviso := create_tween()
	aviso.tween_property(_aviso, "modulate:a", 1.0, 0.18)
	aviso.tween_interval(Ajustes.TEMPO_DO_AVISO)
	aviso.tween_property(_aviso, "modulate:a", 0.0, 0.3)
	aviso.tween_callback(_proximo_aviso)

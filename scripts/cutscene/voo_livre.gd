extends Node3D
## O final secreto (docs/REWORK.md, "Chefe Sol"): Ícaro aguentou a supernova com as 3 relíquias,
## venceu o Sol e ganhou as asas de ouro. Ele voa livre ao fundo, no céu do jogo, enquanto os
## créditos sobem ao lado. Não há modo jogável depois: no fim dos créditos (ou com um clique)
## aparece "Voltar ao início". Composição e frase são proposta (G-050). Desde 2026-11-16 (G-054)
## não há painel atrás dos créditos (era o "quadrado cinza" que ficava vazio durante a frase): o
## texto tem contorno e começa a subir já na entrada; a frase fica na metade de Ícaro.

@onready var _icaro: Node3D = $Icaro
@onready var _modelo: ModeloDoIcaro = $Icaro/Visual
@onready var _fundo: CanvasLayer = $Fundo
@onready var _janela: Control = $Tela/Janela
@onready var _rolo: VBoxContainer = $Tela/Janela/Rolo
@onready var _frase: Label = $Tela/Frase
@onready var _score: Label = $Tela/Score
@onready var _voltar: Button = $Tela/Voltar
@onready var _clarao: ColorRect = $Tela/Clarao

var _tempo := 0.0
var _rolando := false


func _ready() -> void:
	EstiloToon.personagem(_modelo)
	_dourar_as_asas()
	_fundo.crescer_o_sol(0.6)
	_score.text = Textos.SEU_SCORE % Partida.placar.score()
	CreditosDoJogo.montar(_rolo)
	_voltar.text = Textos.VOLTAR_AO_INICIO
	_voltar.visible = false
	_voltar.pressed.connect(func() -> void: Telas.trocar_para(Telas.TELA_INICIAL))
	_frase.text = Textos.FRASE_DO_FINAL_SECRETO
	_frase.modulate.a = 0.0
	_clarao.modulate.a = Efeitos.forca_do_flash(Ajustes.FORCA_DO_CLARAO)
	create_tween().tween_property(_clarao, "modulate:a", 0.0, 1.2)
	Sons.tocar_musica()
	Sons.tocar("asas")
	await get_tree().process_frame
	_modelo.tocar(AnimacaoDoIcaro.PLANAR)
	_rolo.position.y = _janela.size.y * 0.55
	_rolando = true
	var frase := create_tween()
	frase.tween_property(_frase, "modulate:a", 1.0, 0.8)
	frase.tween_interval(Ajustes.TEMPO_DA_FRASE_FINAL)
	frase.tween_property(_frase, "modulate:a", 0.0, 0.8)


func _process(delta: float) -> void:
	_tempo += delta
	# voa livre: um oito largo e lento, subindo e descendo, as asas trocando entre planar e bater
	_icaro.position = Vector3(-2.2 + sin(_tempo * 0.35) * 1.6, 0.4 + sin(_tempo * 0.7) * 0.8, 0.0)
	_icaro.rotation.z = cos(_tempo * 0.35) * 0.12
	# bate as asas só na subida do oito, com folga para não ficar trocando de clipe
	var subindo := cos(_tempo * 0.7)
	if subindo > 0.75:
		_modelo.tocar(AnimacaoDoIcaro.SUBINDO)
	elif subindo < 0.45:
		_modelo.tocar(AnimacaoDoIcaro.PLANAR)
	_fundo.acompanhar(Ajustes.ALTURA_DO_CEU + _tempo * 2.0)
	if not _rolando:
		return
	_rolo.position.y -= Ajustes.VELOCIDADE_DOS_CREDITOS * delta
	if _rolo.position.y < -_rolo.size.y and not _voltar.visible:
		_mostrar_voltar()


func _unhandled_input(evento: InputEvent) -> void:
	if not _voltar.visible and (evento.is_action_pressed("ui_accept") or evento.is_action_pressed("atirar") \
			or evento.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		_mostrar_voltar()


func _mostrar_voltar() -> void:
	_voltar.visible = true
	_voltar.grab_focus()


## As asas do modelo (Asa_Dir e Asa_Esq) ficam de ouro, com o contorno de personagem.
func _dourar_as_asas() -> void:
	var ouro := EstiloToon.material_da_cor(Paleta.DOURADO, null, Paleta.CONTORNO, Ajustes.ESPESSURA_DO_CONTORNO_DOS_PERSONAGENS)
	for asa in _icaro.find_children("Asa_*", "MeshInstance3D", true, false):
		(asa as MeshInstance3D).material_override = ouro

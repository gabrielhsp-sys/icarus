class_name TutorialNaTela
extends Control
## O tutorial dentro do jogo (docs/REWORK.md): na primeira vez que cada mecânica é necessária,
## um painel de cerâmica mostra o ícone da tecla ou do mouse, pulsando, e uma frase curta (decisão I); ele some quando Ícaro usa a mecânica.
## O que já foi ensinado fica guardado (Partida.tutorial) e não volta nas próximas partidas.
## Uma lição por vez; as outras esperam a vez. Logo no começo (G-027): andar, pular, atirar e
## pausar, nesta ordem; depois as que aparecem quando a mecânica é necessária.

const LICOES_DO_COMECO := ["andar", "pular", "atirar", "pausar"]
## Dicas que valem agora ou nunca (2026-11-26): passam na frente, ficam guardadas ao aparecer e somem
## sozinhas depois de Ajustes.TEMPO_DA_DICA_NA_HORA.
const DICAS_NA_HORA := ["escudo", "voar"]

const MARGEM_DO_RODAPE := 44.0   ## do painel até a borda de baixo da tela

var licao_atual := ""
## A batalha do chefe sobe o painel para não cobrir a barra de vida do Sol.
var margem_do_rodape := MARGEM_DO_RODAPE
var _fila: Array[String] = []
var _painel: PainelDeCeramica
var _tempo := 0.0
var _pulos := 0
var _icaro: Icaro


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not Ajustes.TUTORIAL:
		return
	Partida.engenhoca_recebida.connect(func(tipo: Engenhocas.Tipo, espaco: int) -> void: _pedir("engenhoca_%d_%d" % [espaco, tipo]))
	Partida.engenhoca_usada.connect(func(espaco: int) -> void: _aprendeu_prefixo("engenhoca_%d_" % espaco))
	Partida.fio_usado.connect(func() -> void: _pedir("fio"))
	Partida.bencao_escolhida.connect(func(_deus: Bencaos.Deus) -> void: _aprendeu("altar"))
	Partida.pausou.connect(func() -> void: _aprendeu("pausar"))
	Partida.tutorial_refeito.connect(_recomecar)


func _process(delta: float) -> void:
	if not Ajustes.TUTORIAL:
		return
	if _icaro == null:
		_icaro = get_tree().get_first_node_in_group("icaro") as Icaro
		if _icaro != null:
			_icaro.pulou.connect(_ao_pular)
			_icaro.andou.connect(_aprendeu.bind("andar"))
			_icaro.atirou.connect(_aprendeu.bind("atirar"))
			_icaro.acao_de_asa.connect(_aprendeu)
			# Na batalha do chefe, a lição da sombra vem com o raio da morte (decisão E).
			var ataques := get_tree().get_first_node_in_group("ataques_do_sol")
			if ataques != null:
				ataques.raio_da_morte_comecou.connect(func() -> void: _pedir("sombra"))
				ataques.raio_da_morte_terminou.connect(_ao_terminar_o_raio_da_morte)
			for licao in LICOES_DO_COMECO:
				_pedir(licao)
	_tempo += delta
	if licao_atual == "fio" and _tempo > Ajustes.TEMPO_DA_LICAO_DO_FIO:
		_aprendeu("fio")
	if licao_atual == "" and Partida.tutorial.precisa_ensinar("altar") and _altar_a_vista():
		_pedir("altar")
	# 2026-11-26 (decisão 3): o primeiro guarda com escudo na tela mostra a dica na hora, uma vez
	# por save (fica guardada assim que aparece); some sozinha. O jogo não pausa.
	if licao_atual in DICAS_NA_HORA and _tempo > Ajustes.TEMPO_DA_DICA_NA_HORA:
		_aprendeu(licao_atual)
	elif licao_atual != "escudo" and Partida.tutorial.precisa_ensinar("escudo") and _guarda_com_escudo_a_vista():
		mostrar_na_hora("escudo")


func _ao_pular() -> void:
	_aprendeu("pular")
	_pulos += 1
	# As três lições de asa entram na fila juntas; uma por vez na tela, cada uma some ao ser usada.
	if _pulos >= Ajustes.PULOS_ANTES_DAS_LICOES_DE_ASA:
		_pedir("dash")
		_pedir("asas")
		_pedir("planar")


## A lição da sombra só é aprendida quando Ícaro passa um raio da morte inteiro sem o golpe da luz;
## se levou o golpe, o painel sai e volta no próximo.
func _ao_terminar_o_raio_da_morte(acertou: bool) -> void:
	if not acertou:
		_aprendeu("sombra")
	elif licao_atual == "sombra":
		_esconder()


func _guarda_com_escudo_a_vista() -> bool:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return false
	for inimigo in get_tree().get_nodes_in_group(Inimigo.GRUPO):
		if inimigo is Guarda and (inimigo as Guarda).com_escudo and camera.is_position_in_frustum((inimigo as Guarda).global_position):
			return true
	return false


## Uma lição que vale agora ou nunca (o guarda está na tela): passa na frente; a que estava na tela
## volta para o começo da fila. Fica guardada assim que aparece.
func mostrar_na_hora(licao: String) -> void:
	if not Ajustes.TUTORIAL or not Partida.tutorial.precisa_ensinar(licao) or licao == licao_atual:
		return
	_fila.erase(licao)
	if licao_atual != "":
		_fila.push_front(licao_atual)
		_tirar_o_painel()
	_mostrar(licao)
	Partida.aprender(licao)


func _altar_a_vista() -> bool:
	var camera := get_viewport().get_camera_3d()
	for altar in get_tree().get_nodes_in_group("altares"):
		if camera != null and absf(altar.global_position.y - camera.global_position.y) < 6.0:
			return true
	return false


## A lição é necessária agora: mostra (ou entra na fila), se ainda não foi ensinada.
func _pedir(licao: String) -> void:
	if not Partida.tutorial.precisa_ensinar(licao) or licao == licao_atual or licao in _fila:
		return
	if licao_atual != "":
		_fila.append(licao)
		return
	_mostrar(licao)


func _aprendeu(licao: String) -> void:
	Partida.aprender(licao)
	_fila.erase(licao)
	if licao == licao_atual:
		_esconder()


func _aprendeu_prefixo(prefixo: String) -> void:
	if licao_atual.begins_with(prefixo):
		_aprendeu(licao_atual)
	for licao in _fila.duplicate():
		if licao.begins_with(prefixo):
			_aprendeu(licao)


func _mostrar(licao: String) -> void:
	licao_atual = licao
	_tempo = 0.0
	var tecla: String
	var frase: String
	if licao.begins_with("engenhoca_"):
		var partes := licao.split("_")
		tecla = "Q" if int(partes[1]) == Engenhocas.Q else "E"
		frase = Textos.LICAO_DA_ENGENHOCA[int(partes[2])]
	else:
		tecla = Textos.LICOES[licao][0]
		frase = Textos.LICOES[licao][1]
	_painel = PainelDeCeramica.new()
	_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 22)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_painel.add_child(linha)
	# Decisão I: o ícone da tecla ou do mouse (Kenney Input Prompts), pulsando; desenhos de
	# cerâmica para o que não é tecla (sol, fio, altar).
	var icones: Array = IconesDeEntrada.da_acao(_acao_da_licao(licao))
	if icones.is_empty():
		icones = [tecla]
	for nome: String in icones:
		var icone := IconeDeTecla.criar(nome, true, licao in IconesDeEntrada.SEGURAR)
		icone.dobrar = licao in IconesDeEntrada.DOBRAR
		linha.add_child(icone)
	var rotulo := Label.new()
	rotulo.text = frase
	rotulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rotulo.theme_type_variation = &"Tinta"   # preto sobre terracota, sem contorno
	rotulo.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
	linha.add_child(rotulo)
	add_child(_painel)
	_painel.reset_size()
	# No rodapé, ao centro (G-031): o meio e o alto da tela ficam livres para as plataformas para
	# onde Ícaro pula. Até G-029 ficava no alto, por cima do caminho.
	var destino := Vector2((size.x - _painel.size.x) / 2.0, size.y - _painel.size.y - margem_do_rodape)
	_painel.position = destino + Vector2(0.0, 30.0)
	_painel.modulate.a = 0.0
	var entrada := _painel.create_tween().set_parallel()
	entrada.tween_property(_painel, "position", destino, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	entrada.tween_property(_painel, "modulate:a", 1.0, 0.2)
	Sons.tocar("tutorial")


## A ação de entrada de uma lição (as de engenhoca dizem Q ou E no nome).
func _acao_da_licao(licao: String) -> String:
	if licao.begins_with("engenhoca_"):
		return "engenhoca_q" if int(licao.split("_")[1]) == Engenhocas.Q else "engenhoca_e"
	return licao


func _esconder() -> void:
	_tirar_o_painel()
	if not _fila.is_empty():
		_mostrar(_fila.pop_front())


func _tirar_o_painel() -> void:
	var painel := _painel
	_painel = null
	licao_atual = ""
	if painel != null:
		var saida := painel.create_tween().set_parallel()
		saida.tween_property(painel, "modulate:a", 0.0, 0.25)
		saida.tween_property(painel, "position:y", painel.position.y + 30.0, 0.25)
		saida.chain().tween_callback(painel.queue_free)


## O menu de pausa mandou refazer: esquece a fila e começa de novo pelas lições do começo.
func _recomecar() -> void:
	_fila.clear()
	_pulos = 0
	if _painel != null:
		_painel.queue_free()
		_painel = null
	licao_atual = ""
	for licao in LICOES_DO_COMECO:
		_pedir(licao)


## Mostrando alguma lição agora (o teste de fumaça e a sonda olham isto).
func mostrando() -> bool:
	return _painel != null

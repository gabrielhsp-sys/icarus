extends SceneTree
## Captura de telas sem mão humana (não faz parte dos testes): abre o jogo COM janela, arruma a
## cena pelas mesmas funções do menu de teste (F1) e grava PNGs. Serve para comparar o visual
## antes e depois e para medir, no jogo de verdade, a linha do aviso de ataque (G-032).
##   godot --path . --resolution 1280x720 --script res://scripts/testes/captura_de_telas.gd -- <modo> <pasta>
## Modos: linha (aviso do guarda na horizontal, diagonal e vertical, e a faixa do grifo; imprime
## as pontas desenhadas contra as esperadas). Outros modos são acrescentados em _MODOS.
## Usa arquivos próprios de recorde, tutorial, relíquias e opções (apagados no fim) e deixa o
## áudio mudo só nesta execução. Rode uma instância do Godot de cada vez.
##
## Como a fumaça, não cita os tipos do jogo: este script é compilado antes dos autoloads.

const ARQUIVOS := ["user://captura_recorde.cfg", "user://captura_tutorial.cfg", "user://captura_reliquias.cfg",
	"user://captura_opcoes.cfg", "user://captura_escolhas.cfg"]
const LIMITE_DE_TEMPO := 240.0
const CENA_DO_GUARDA := "res://scenes/inimigos/guarda.tscn"
const CENA_DO_GRIFO := "res://scenes/inimigos/grifo.tscn"
const CENA_DA_HARPIA := "res://scenes/inimigos/harpia.tscn"
const CENA_DA_PLATAFORMA := "res://scenes/plataformas/plataforma_fixa.tscn"

var partida: Node
var telas: Node
var _pasta := "user://capturas"
var _falhas := 0


func _initialize() -> void:
	create_timer(LIMITE_DE_TEMPO).timeout.connect(func() -> void:
		print("[captura] passou de %d s; saindo" % LIMITE_DE_TEMPO)
		_sair(1))
	_rodar.call_deferred()


func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	var modo: String = args[0] if args.size() > 0 else "linha"
	if args.size() > 1:
		_pasta = args[1]
	DirAccess.make_dir_recursive_absolute(_pasta)
	partida = root.get_node("Partida")
	telas = root.get_node("Telas")
	for arquivo: String in ARQUIVOS:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	partida.usar_arquivo_de_recorde(ARQUIVOS[0])
	partida.usar_arquivo_de_tutorial(ARQUIVOS[1])
	partida.usar_arquivo_de_reliquias(ARQUIVOS[2])
	root.get_node("Sons").usar_arquivo_de_opcoes(ARQUIVOS[3])
	root.get_node("Sons").carregar_candidatos(ARQUIVOS[4])
	AudioServer.set_bus_mute(0, true)
	match modo:
		"linha":
			await _linha()
		_:
			print("[captura] modo desconhecido: %s" % modo)
			_falhas += 1
	_sair(1 if _falhas > 0 else 0)


func _sair(codigo: int) -> void:
	for arquivo: String in ARQUIVOS:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit(codigo)


# --- ferramentas -------------------------------------------------------------------------

func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	var imagem := root.get_texture().get_image()
	var caminho := _pasta.path_join(nome + ".png")
	imagem.save_png(caminho)
	print("[captura] %s" % caminho)


func _esperar(condicao: Callable, limite := 8.0) -> bool:
	var inicio := Time.get_ticks_msec()
	while not condicao.call():
		if (Time.get_ticks_msec() - inicio) / 1000.0 > limite:
			return false
		await physics_frame
	return true


func _abrir_o_jogo() -> Node:
	change_scene_to_file(telas.JOGO)
	await _esperar(func() -> bool: return current_scene != null and current_scene.name == "Jogo")
	var jogo := current_scene
	jogo.reiniciar_ao_cair = false
	partida.invencivel = true
	await create_timer(0.6).timeout
	return jogo


## Arena limpa: sem os inimigos sorteados e só com a plataforma do começo.
func _limpar(jogo: Node) -> void:
	for no in get_nodes_in_group("inimigos"):
		no.queue_free()
	for plataforma in jogo.get_node("Plataformas").get_children():
		if plataforma is Node3D and (plataforma as Node3D).global_position.y > 0.5:
			plataforma.queue_free()
	await process_frame


func _por(jogo: Node, cena: String, onde: Vector3, com_piso := false) -> Node3D:
	if com_piso:
		var piso: Node3D = (load(CENA_DA_PLATAFORMA) as PackedScene).instantiate()
		piso.position = onde
		jogo.add_child(piso)
	var no: Node3D = (load(cena) as PackedScene).instantiate()
	no.position = onde
	jogo.add_child(no)
	return no


func _parar_icaro(icaro: Node3D, onde := Vector3(0.0, 0.3, 0.0)) -> void:
	icaro.velocity = Vector3.ZERO
	icaro.position = onde


## Compara as pontas desenhadas com as pedidas e imprime; conta como falha acima de 2 cm ou 0,5°.
func _medir(nome: String, aviso: Node, de: Vector3, ate: Vector3) -> void:
	var pontas: Array = aviso.pontas()
	var desenhada: Vector3 = pontas[1] - pontas[0]
	var pedida := ate - de
	var erro_de_angulo := rad_to_deg(desenhada.angle_to(pedida)) if pedida.length() > 0.01 else 0.0
	var erro_das_pontas := maxf((pontas[0] as Vector3).distance_to(de), (pontas[1] as Vector3).distance_to(ate))
	var ok := erro_das_pontas <= 0.02 and erro_de_angulo <= 0.5
	if not ok:
		_falhas += 1
	print("[linha] %-28s pedido %.2f m | desenhado %.2f m | erro de ângulo %.2f° | pontas a %.3f m | largura %.2f m | %s" % [
		nome, pedida.length(), desenhada.length(), erro_de_angulo, erro_das_pontas, aviso.largura(), "ok" if ok else "FALHOU"])


# --- modo linha --------------------------------------------------------------------------

func _linha() -> void:
	var casos := [
		["guarda_horizontal", Vector3(6.0, 0.1, 0.0), true],
		["guarda_diagonal", Vector3(6.0, 4.2, 0.0), true],
		["guarda_vertical", Vector3(0.0, 6.5, 0.0), false],   # sem piso: o piso taparia a visão para baixo
	]
	for caso: Array in casos:
		var jogo := await _abrir_o_jogo()
		await _limpar(jogo)
		var icaro: Node3D = jogo.get_node("Icaro")
		_parar_icaro(icaro)
		var guarda := _por(jogo, CENA_DO_GUARDA, caso[1], caso[2])
		var aviso: Node = guarda.get_node("Mira")
		var olho: Vector3 = guarda.global_position + guarda.OLHO
		if not await _esperar(func() -> bool: return aviso.visible and guarda.mira.progresso() >= 0.3 and not guarda.mira.travada()):
			print("[linha] %s: o guarda não chegou a mirar" % caso[0])
			_falhas += 1
			continue
		_medir(caso[0] + " (seguindo)", aviso, olho, guarda._para_onde_atirar(olho))
		await _foto("A_%s_1_seguindo" % caso[0])
		if await _esperar(func() -> bool: return guarda.mira.travada(), 2.0):
			await physics_frame
			_medir(caso[0] + " (travada)", aviso, olho, guarda._para_onde_atirar(olho))
			await _foto("A_%s_2_travada" % caso[0])
		else:
			print("[linha] %s: a mira não travou" % caso[0])
			_falhas += 1
	# Harpia: diagonal de cima.
	var jogo_da_harpia := await _abrir_o_jogo()
	await _limpar(jogo_da_harpia)
	var icaro_da_harpia: Node3D = jogo_da_harpia.get_node("Icaro")
	_parar_icaro(icaro_da_harpia)
	var harpia := _por(jogo_da_harpia, CENA_DA_HARPIA, Vector3(-5.0, 5.0, 0.0))
	if await _esperar(func() -> bool: return harpia._linha.visible and harpia.ataque.progresso() >= 0.4):
		_medir("harpia", harpia._linha, harpia._comeco_da_linha(), harpia._fim_da_linha())
		await _foto("A_harpia")
	else:
		print("[linha] harpia: não avisou")
		_falhas += 1
	# Grifo: a faixa da investida.
	var jogo_do_grifo := await _abrir_o_jogo()
	await _limpar(jogo_do_grifo)
	var icaro_do_grifo: Node3D = jogo_do_grifo.get_node("Icaro")
	_parar_icaro(icaro_do_grifo)
	var grifo := _por(jogo_do_grifo, CENA_DO_GRIFO, Vector3(-7.0, 0.4, 0.0))
	if await _esperar(func() -> bool: return grifo._linha.visible and grifo.ataque.progresso() >= 0.5):
		_medir("grifo (faixa)", grifo._linha, grifo._comeco_da_linha(), grifo._fim_da_linha())
		var forma: SphereShape3D = grifo.get_node("Colisao").shape
		if absf(grifo._linha.largura() - forma.radius * 2.0) > 0.01:
			print("[linha] grifo: a faixa tem %.2f m e o corpo %.2f m" % [grifo._linha.largura(), forma.radius * 2.0])
			_falhas += 1
		await _foto("A_grifo_faixa")
	else:
		print("[linha] grifo: não avisou")
		_falhas += 1

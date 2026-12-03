extends SceneTree
## Sonda de dificuldade (G-028): um robô joga a partida de verdade (inimigos, eventos e obstáculos
## ligados) seguindo o caminho de plataformas em arcos com o tempo de voo da física (como quem
## pula bem: 0,25 s no chão, espera a móvel). Não substitui jogar: só mostra a direção. Dois robôs:
##   ingenuo   pula bem, mas não atira e não foge;
##   atirador  igual, e ainda atira no inimigo mais perto (mira perfeita, sem tempo de reação: bem
##             melhor que gente).
## Até G-029 havia o olhar do Sol e três robôs (ingenuo, so_sombra e sombra: os dois últimos se
## escondiam na sombra no aviso). Com G-030 a sombra saiu da subida: "so_sombra" vale como
## "ingenuo" e "sombra" como "atirador", para repetir os mesmos comandos de antes.
## Uso (não faz parte dos testes; leva uns 2 a 3 min por partida):
##   godot --headless --path . --script res://scripts/testes/sonda_de_dificuldade.gd -- ingenuo 1 2 3
## Com "modo=facil" ou "modo=dificil" entre os argumentos, joga nesse modo (padrão: Normal).
## Imprime, por partida: altura alcançada, fase, tempo e quantos golpes. Não grava nada (usa
## arquivos próprios de recorde, tutorial e relíquias, apagados no fim).

const ACELERAR := 4.0
const NO_CHAO := 0.25
const ESPERA_DA_MOVEL := 0.75
var _arquivos: Array[String] = []   ## preenchido por Partida.usar_arquivos_de_teste

var _robo := "ingenuo"
var _modo := ""
var _golpes := {}
var _tiro := 0.0


func _initialize() -> void:
	var args := Array(OS.get_cmdline_user_args())
	for a: String in args.duplicate():
		if a.begins_with("modo="):   # bloco 6 (decisão J): facil, normal ou dificil, sem mexer nas opções
			_modo = a.trim_prefix("modo=")
			args.erase(a)
	_robo = args[0] if args.size() > 0 else "ingenuo"
	_robo = {"so_sombra": "ingenuo", "sombra": "atirador"}.get(_robo, _robo)
	var sementes := []
	for a in args.slice(1):
		sementes.append(int(a))
	if sementes.is_empty():
		sementes = [1]
	_rodar.call_deferred(sementes)


func _rodar(sementes: Array) -> void:
	var partida: Node = root.get_node("Partida")
	_arquivos = partida.usar_arquivos_de_teste("sonda")   # recorde, tutorial, relíquias, Oficina e Conquistas próprios
	partida.definir_dificuldade_para_teste(_modo if _modo != "" else "normal")
	Engine.time_scale = ACELERAR
	Engine.physics_ticks_per_second = int(60 * ACELERAR)
	Engine.max_physics_steps_per_frame = 64
	var resultados := []
	for semente in sementes:
		resultados.append(await _uma_partida(partida, semente))
	print("\n[sonda] robô %s" % _robo)
	for r in resultados:
		print("[sonda] semente %d: %.0f m (fase %d), %.0f s, %s; golpes: %s" % [r["semente"], r["altura"], r["fase"] + 1, r["tempo"],
			"chegou ao céu" if r["ceu"] else "sem penas", r["golpes"]])
	for arquivo in _arquivos:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()


func _uma_partida(partida: Node, semente: int) -> Dictionary:
	_golpes = {}
	var jogo: Node = load("res://scenes/jogo/jogo.tscn").instantiate()
	jogo.get_node("Plataformas").semente = semente
	jogo.reiniciar_ao_cair = false
	root.add_child(jogo)
	current_scene = jogo
	await process_frame
	var icaro: Node3D = jogo.get_node("Icaro")
	icaro.set_physics_process(false)
	var conta := func() -> void:
		_golpes["inimigo ou obstáculo"] = _golpes.get("inimigo ou obstáculo", 0) + 1
	partida.pena_perdida.connect(conta)
	var caminho: Array = jogo.get_node("Plataformas")._fases["plataformas"].filter(func(p: Dictionary) -> bool: return not p.get("lateral", false))
	var alcance := Alcance.do_jogo()
	var tempo := 0.0
	var ceu := false
	var i := 0
	icaro.global_position = Vector3(caminho[0]["x"], caminho[0]["y"], 0.0)
	while i < caminho.size() - 1 and partida.penas.atual() > 0:
		var de: Dictionary = caminho[i]
		var para: Dictionary = caminho[i + 1]
		if para["y"] >= Ajustes.ALTURA_DO_CEU - 0.01:
			ceu = true   # para antes: entrar no céu troca a cena para a cutscene
			break
		# No chão: o tempo de pousar e pular, mais a espera da móvel.
		var parado := NO_CHAO + (ESPERA_DA_MOVEL if para["tipo"] == "movel" else 0.0)
		while parado > 0.0:
			var delta := await _quadro(jogo, icaro)
			tempo += delta
			parado -= delta
			if partida.penas.atual() == 0:
				break
		# O arco do salto até a próxima, no tempo de voo da física.
		var voo := alcance.tempo_de_voo(de, para)
		var v: float = Ajustes.VELOCIDADE_DO_SALTO * (Ajustes.MULTIPLICADOR_DO_PULA_PULA if de["tipo"] == "pula_pula" else 1.0)
		var t := 0.0
		while t < voo and partida.penas.atual() > 0:
			var delta := await _quadro(jogo, icaro)
			t = minf(voo, t + delta)
			tempo += delta
			icaro.global_position = Vector3(lerpf(de["x"], para["x"], t / voo), de["y"] + v * t - Ajustes.GRAVIDADE * t * t / 2.0, 0.0)
		i += 1
	var resultado := {"semente": semente, "altura": partida.placar.altura_maxima(), "tempo": tempo, "ceu": ceu,
		"fase": Cenarios.indice(partida.placar.altura_maxima(), Ajustes.ALTURA_DO_CEU), "golpes": _golpes.duplicate()}
	partida.pena_perdida.disconnect(conta)
	partida.encerrar()
	jogo.queue_free()
	await process_frame
	return resultado


## Um quadro de física: o contato de Ícaro (invulnerabilidade) anda, a altura conta, as telas que
## pausam (altar, loja) se resolvem, e o robô atirador atira. Devolve o delta.
func _quadro(jogo: Node, icaro: Node3D) -> float:
	await physics_frame
	var delta := 1.0 / 60.0
	icaro.contato.avancar(delta)
	root.get_node("Partida").registrar_altura(icaro.global_position.y)
	var escolha: Node = jogo.get_node("EscolhaDeBencao")
	if escolha.esta_aberta():
		escolha.escolher(0)
	var loja: Node = get_first_node_in_group("loja_na_tela")
	if loja != null and loja.aberta():
		loja.fechar()
	if _robo == "atirador":
		_tiro -= delta
		if _tiro <= 0.0:
			_atirar(jogo, icaro)
	return delta


func _atirar(jogo: Node, icaro: Node3D) -> void:
	var mais_perto: Node3D = null
	var melhor := 11.0
	for inimigo in get_nodes_in_group("inimigos"):
		var d: float = icaro.global_position.distance_to((inimigo as Node3D).global_position)
		if d < melhor:
			melhor = d
			mais_perto = inimigo
	if mais_perto == null:
		return
	_tiro = Ajustes.INTERVALO_ENTRE_FLECHAS
	var flecha: Node3D = load("res://scenes/flecha/flecha.tscn").instantiate()
	jogo.add_child(flecha)
	var saida: Vector3 = icaro.global_position + Vector3(0.0, 1.1, 0.0)
	flecha.lancar(saida, ((mais_perto.global_position + Vector3(0.0, 0.8, 0.0)) - saida).normalized())

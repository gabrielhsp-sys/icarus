extends SceneTree
## Sonda do chefe (decisão E de 2026-11-16; números: PROPOSTA G-059): não faz parte dos testes. Um
## robô luta a batalha do Senhor do Sol de verdade (Ícaro com a física e as teclas do jogo, os
## ataques da cena) e diz se venceu (chegou à supernova), em quanto tempo, quantos golpes levou e
## em que fase morreu. Serve para ver a direção de um ajuste do chefe: a meta é "vencível em 1 a 3
## tentativas por quem já chegou nele, no Normal".
##   ingenuo  atira na parte que leva dano, sobe a ascensão, mas ignora os avisos;
##   atento   o mesmo, e respeita os avisos: atrás da coluna no raio da morte, fora das lanças,
##            dos fios do leque, das bolas e dos orbes; na ascensão, espera o feixe passar.
## Começa com as penas cheias (5), sem bênção nem engenhoca, 1 carretel: o melhor caso de quem chega.
##   godot --headless --path . --script res://scripts/testes/sonda_do_chefe.gd -- atento 1 2 3 4 5
## Opcional: "modo=facil|normal|dificil" entre os argumentos (bloco 6). Rode uma instância do Godot de cada vez.
## Opcional (2026-11-26, decisão 4): "reliquias=0" ou "reliquias=3". Depois da supernova o robô segue:
## sem as 3, a supernova derrete as asas (final "mito"); com as 3, o voo de ouro com a câmera atrás
## (2026-11-27): Ícaro avança sozinho e o robô desvia com as teclas do voo (WASD) para o vão do
## próximo anel; conta o tempo do voo até o coração, os empurrões e os golpes (final "asas de ouro").
##
## Como a fumaça, não cita os tipos do jogo: este script é compilado antes dos autoloads.

const ACELERAR := 3.0
const LIMITE := 420.0            ## segundos de jogo por batalha
const MARGEM := 0.7              ## metros além da metade da largura de um golpe marcado
const PERTO_DO_ORBE := 2.6
const FOLGA_DO_FEIXE := 0.55     ## o atento passa a esta distância do feixe (o corpo e uma sobra)
const FASES := ["mãos", "máscara", "coração", "ascensão", "alto", "supernova", "voo de ouro", "vencido", "caiu"]
const LAJES := [-6.5, 0.0, 6.5]

var _robo := "ingenuo"
var _modo := ""
var _reliquias := -1   ## -1 = as do arquivo de teste (nenhuma)
var _arquivos: Array = []
var _golpes := 0
var _causas := {}
var _batalha: Node
var _tiro := 0.0
var _pulando := 0.0
var _caminho: Array = []
var _passo := 0
var _no_ar := 0.0
var _parado := 0.0
var _laje_do_pulo := INF     ## a laje para onde o pulo foi (no ar, o robô não muda de ideia)


func _initialize() -> void:
	var sementes := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("modo="):
			_modo = a.trim_prefix("modo=")
		elif a.begins_with("reliquias="):
			_reliquias = int(a.trim_prefix("reliquias="))
		elif a.is_valid_int():
			sementes.append(int(a))
		else:
			_robo = a
	if sementes.is_empty():
		sementes = [1]
	_rodar.call_deferred(sementes)


func _rodar(sementes: Array) -> void:
	var partida: Node = root.get_node("Partida")
	_arquivos = partida.usar_arquivos_de_teste("sonda_chefe")
	if _modo != "" and partida.has_method("definir_dificuldade_para_teste"):
		partida.definir_dificuldade_para_teste(_modo)
	AudioServer.set_bus_mute(0, true)
	Engine.time_scale = ACELERAR
	Engine.physics_ticks_per_second = int(60 * ACELERAR)
	Engine.max_physics_steps_per_frame = 64
	print("[chefe] robô %s%s" % [_robo, (" | modo " + _modo) if _modo != "" else ""])
	var vitorias := 0
	var mortes := {}
	for semente in sementes:
		var r := await _uma_batalha(partida, semente)
		if r["venceu"]:
			vitorias += 1
		else:
			mortes[r["fase"]] = mortes.get(r["fase"], 0) + 1
		print("[chefe] semente %d: %s (%s) em %.0f s | golpes %d %s | fase %s | vida %d/%d | final %s | voo %.1f s, golpes no voo %d, empurrões %d, morreu no voo %s" % [
			semente, "VENCEU" if r["venceu"] else "perdeu", r["fim"], r["tempo"], r["golpes"], r["causas"], r["fase"], r["vida"], r["vida_cheia"],
			r["final"], r["voo"], r["golpes_no_voo"], r["empurroes"], r["morreu_no_voo"]])
	print("[chefe] %s: venceu %d de %d | derrotas por fase %s" % [_robo, vitorias, sementes.size(), mortes])
	for arquivo: String in _arquivos:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	Engine.time_scale = 1.0
	quit(0)


func _uma_batalha(partida: Node, semente: int) -> Dictionary:
	seed(semente)
	_golpes = 0
	_caminho = []
	_causas = {}
	_laje_do_pulo = INF
	partida.nova_partida()
	if _reliquias >= 0:
		partida.reliquias_para_teste = _reliquias
	var conta := func() -> void:
		_golpes += 1
		var causa := _causa_provavel()
		_causas[causa] = _causas.get(causa, 0) + 1
	partida.pena_perdida.connect(conta)
	var batalha: Node = load("res://scenes/chefe/batalha_do_sol.tscn").instantiate()
	root.add_child(batalha)
	current_scene = batalha
	_batalha = batalha
	await process_frame
	var icaro: Node3D = batalha.get_node("Icaro")
	var tempo := 0.0
	var venceu := false
	var voo := 0.0
	var golpes_ate_a_supernova := 0
	while tempo < LIMITE:
		await physics_frame
		Engine.time_scale = ACELERAR   # o hit stop do jogo devolve a escala para 1: o robô a reimpõe
		var delta := 1.0 / 60.0
		tempo += delta
		if batalha.chefe.fase >= 5 and not venceu:   # SUPERNOVA: chegou ao fim da luta
			venceu = true
			_soltar_tudo()
			golpes_ate_a_supernova = _golpes
		if venceu:
			if batalha.chefe.fase == 6:   # VOO DE OURO: voa direto para o coração
				voo += delta
				_voar_para_o_coracao(batalha, icaro)
			if batalha.chefe.fase >= 7 or batalha._acabou or not is_instance_valid(icaro):
				break
			continue
		if batalha._acabou or partida.penas.acabaram() or not is_instance_valid(icaro):
			break
		_pilotar(batalha, icaro, delta)
	_soltar_tudo()
	var fim := "supernova" if venceu else ("tempo" if tempo >= LIMITE else ("penas" if partida.penas.acabaram() else "queda"))
	var r := {"fim": fim, "causas": _causas.duplicate(), "venceu": venceu, "tempo": tempo, "golpes": _golpes,
		"fase": FASES[batalha.chefe.fase], "vida": batalha.chefe.vida, "vida_cheia": batalha.chefe.vida_cheia,
		"final": {7: "asas de ouro", 8: "mito"}.get(batalha.chefe.fase, "-"), "voo": voo,
		"golpes_no_voo": (_golpes - golpes_ate_a_supernova) if venceu else 0,
		"empurroes": batalha.empurroes_no_voo,
		"morreu_no_voo": voo > 0.0 and batalha.chefe.fase == 6 and batalha._acabou}
	partida.pena_perdida.disconnect(conta)
	partida.encerrar()
	batalha.queue_free()
	await process_frame
	await process_frame
	return r


## O que estava no ar quando Ícaro levou o golpe.
func _causa_provavel() -> String:
	if _batalha == null:
		return "?"
	var ataques: Node = _batalha.get_node("Ataques")
	var icaro: Node3D = _batalha.get_node("Icaro")
	if ataques.varrendo:
		return FASES[_batalha.chefe.fase] + ":raio_da_morte"
	if ataques.feixes_acesos() and ataques.feixe_em(icaro.centro()):
		return FASES[_batalha.chefe.fase] + ":feixe"
	var tipos := {}
	for no in ataques.get_children():
		if no.has_method("nascendo") and no.global_position.distance_to(icaro.centro()) < 2.5:
			tipos["orbe"] = true
		elif no.has_method("lancar") and no.global_position.distance_to(icaro.centro()) < 2.5:
			tipos["bola"] = true
		elif no.has_method("largura") and no.has_method("pontas") and "x" in no and absf(no.x - icaro.global_position.x) < 1.5:
			tipos["lanca"] = true
	return FASES[_batalha.chefe.fase] + ":" + ("+".join(tipos.keys()) if not tipos.is_empty() else "outro")


# --- o piloto ------------------------------------------------------------------------------

func _pilotar(batalha: Node, icaro: Node3D, delta: float) -> void:
	_atirar(batalha, icaro, delta)
	if batalha.chefe.fase == 3:   # ASCENSÃO: o caminho é subir
		_soltar_tudo()
		_subir(batalha, icaro, delta)
		return
	var x: float = icaro.global_position.x
	var alvo_x := 0.0
	var pular := false
	if _robo == "atento":
		var fuga := _fugir(batalha, icaro)
		alvo_x = fuga[0]
		pular = fuga[1]
	# só pisa nas lajes: o alvo vai para a laje mais perto; mudar de laje é com pulo
	var laje_do_alvo: float = _laje_mais_perto(alvo_x)
	alvo_x = clampf(alvo_x, laje_do_alvo - 1.4, laje_do_alvo + 1.4)
	var laje_de_icaro: float = _laje_mais_perto(x)
	if laje_do_alvo != laje_de_icaro and absf(x - laje_de_icaro) > 1.0:
		pular = true
		if icaro.is_on_floor():
			_laje_do_pulo = laje_do_alvo
	# Bloco 6: no ar, mudar de alvo no meio do pulo jogava o robô no vão entre as lajes (a "queda"
	# do Difícil). Pulou para uma laje, vai até ela.
	if icaro.is_on_floor():
		if absf(x - _laje_do_pulo) < 1.6:
			_laje_do_pulo = INF
	elif _laje_do_pulo != INF:
		alvo_x = _laje_do_pulo
	_andar_para(x, alvo_x)
	_pular(icaro, pular, delta)


func _laje_mais_perto(x: float) -> float:
	var melhor: float = LAJES[0]
	for l: float in LAJES:
		if absf(l - x) < absf(melhor - x):
			melhor = l
	return melhor


## Na ascensão, como na sonda de dificuldade, o robô não erra pulo: vai de plataforma em plataforma
## em arcos no tempo de voo da física (Alcance), com uma pausa em cada uma. O atento espera na
## plataforma se um feixe vai passar pelo caminho durante o pulo.
func _subir(batalha: Node, icaro: Node3D, delta: float) -> void:
	icaro.contato.avancar(delta)
	if _caminho.is_empty():
		icaro.set_physics_process(false)
		icaro.velocity = Vector3.ZERO
		_caminho = [{"tipo": "fixa", "x": icaro.global_position.x, "y": maxf(icaro.global_position.y - 0.3, 0.0)}]
		_caminho.append_array(ChefeSol.plataformas_da_ascensao())
		_caminho.append({"tipo": "fixa", "x": 0.0, "y": batalha.ALTURA_DO_ALTO})
		_passo = 0
		_no_ar = -1.0
		_parado = 0.25
	if _passo >= _caminho.size() - 1:
		return
	var de: Dictionary = _caminho[_passo]
	var para: Dictionary = _caminho[_passo + 1]
	var voo: float = Alcance.do_jogo().tempo_de_voo(de, para)
	if _no_ar < 0.0:
		_parado -= delta
		icaro.global_position = Vector3(de["x"], de["y"] + 0.05, 0.0)
		batalha.get_node("Camera").piso = de["y"]   # sem a física, o robô diz à câmera onde pisou (a batalha usa is_on_floor)
		# o atento espera se o pulo cruza um feixe e ficar é seguro; se ficar não é seguro, vai
		var esperar := _robo == "atento" and _feixe_no_caminho(batalha, de, para, voo) and _ficar_e_seguro(batalha, de, voo + 1.0)
		if _parado <= 0.0 and not esperar:
			_no_ar = 0.0
		return
	_no_ar = minf(voo, _no_ar + delta)
	var t := _no_ar
	icaro.global_position = Vector3(lerpf(de["x"], para["x"], t / voo), de["y"] + Ajustes.VELOCIDADE_DO_SALTO * t - Ajustes.GRAVIDADE * t * t / 2.0, 0.0)
	if t >= voo:
		_passo += 1
		_no_ar = -1.0
		_parado = 0.25
		if _passo >= _caminho.size() - 1:   # no alto: a física volta
			icaro.global_position.y += 0.3
			icaro.set_physics_process(true)


## Algum feixe passa pelo arco de `de` a `para` nos próximos `voo` segundos, ou pela plataforma de
## chegada logo depois? (Feixes em janelas desde 2026-11-17: a cena diz o que é aceso e quando.)
func _feixe_no_caminho(batalha: Node, de: Dictionary, para: Dictionary, voo: float) -> bool:
	var ataques: Node = batalha.get_node("Ataques")
	for i in 31:
		var t := voo * i / 30.0
		var p := Vector3(lerpf(de["x"], para["x"], t / voo), de["y"] + Ajustes.VELOCIDADE_DO_SALTO * t - Ajustes.GRAVIDADE * t * t / 2.0 + 0.8, 0.0)
		for atraso in [-1.0 / 60.0, 0.0, 1.0 / 60.0, 2.0 / 60.0]:   # a física e o robô andam com um quadro de diferença
			if ataques.feixe_daqui_a(p, t + atraso, FOLGA_DO_FEIXE):
				return true
	var chegada := Vector3(para["x"], para["y"] + 0.8, 0.0)
	for k in 8:
		if ataques.feixe_daqui_a(chegada, voo + 0.25 * k, FOLGA_DO_FEIXE):
			return true
	return false


## Ficar onde está é seguro nos próximos `segundos`?
func _ficar_e_seguro(batalha: Node, onde: Dictionary, segundos: float) -> bool:
	var ataques: Node = batalha.get_node("Ataques")
	var ponto := Vector3(onde["x"], onde["y"] + 0.8, 0.0)
	for k in int(segundos / 0.1) + 1:
		if ataques.feixe_daqui_a(ponto, 0.1 * k, FOLGA_DO_FEIXE):
			return false
	return true


## O robô atento: desvia do que está avisado. Devolve [x, pular].
func _fugir(batalha: Node, icaro: Node3D) -> Array:
	var centro: Vector3 = icaro.centro()
	var ataques: Node = batalha.get_node("Ataques")
	var chefe: RefCounted = batalha.chefe
	# no alto: fica onde o feixe não está (lajes do alto)
	# o raio da morte: atrás da coluna mais perto, do lado de fora (a sombra)
	var sombra := false
	for no in ataques.get_children():
		if no.has_method("desenhar"):
			sombra = true
	if sombra or ataques.varrendo:
		var melhor := INF
		var abrigo := 0.0
		for coluna_x: float in batalha.COLUNAS_DA_ARENA:
			var x: float = coluna_x + Ajustes.LADO_DO_SOL * 0.6
			var fora: float = x + signf(x) * 1.0
			if absf(fora - centro.x) < melhor:
				melhor = absf(fora - centro.x)
				abrigo = fora
		return [abrigo, false]
	# o resto: o lugar mais perto, entre as lajes, sem golpe marcado nem bola chegando
	var faixas := []
	var bolas := []
	var orbes := []
	for mira: Array in ataques.miras_avisadas():   # a mão ou o olho aceso: o robô lê a fonte
		faixas.append([mira, 0.3 + MARGEM])
	for no in ataques.get_children():
		if no.has_method("largura") and no.has_method("pontas"):
			var p: Array = no.pontas()
			var largura: float = no.largura() if "x" in no else 0.3
			faixas.append([p, largura / 2.0 + MARGEM])
		elif no.has_method("nascendo"):
			orbes.append(no.global_position)
		elif no.has_method("lancar") and "_direcao" in no:
			bolas.append([no.global_position, no._direcao * no.velocidade])
	var perigo := func(px: float) -> float:
		var p := Vector3(px, centro.y, 0.0)
		var d := 0.0
		for f: Array in faixas:
			var perto := Geometry3D.get_closest_point_to_segment(p, f[0][0], f[0][1])
			if perto.distance_to(p) < f[1] + 0.35:
				d += 10.0
		for b: Array in bolas:
			for i in 5:
				var onde: Vector3 = b[0] + b[1] * (0.15 * i)
				if onde.distance_to(p) < 1.3:
					d += 6.0
		for o: Vector3 in orbes:
			var dist := o.distance_to(p)
			if dist < PERTO_DO_ORBE + 1.0:
				d += (PERTO_DO_ORBE + 1.0 - dist) * 3.0
		if chefe.fase == 4:
			for k in 6:
				if ataques.feixe_daqui_a(p + Vector3(0.0, 0.8, 0.0), 0.2 * k):
					d += 12.0
					break
		return d
	var alvo_x := 0.0   # sem perigo, volta ao meio: dali as flechas passam por cima das colunas
	var pular := false
	if not faixas.is_empty() or not bolas.is_empty() or not orbes.is_empty() or chefe.fase == 4:
		var melhor_x := alvo_x
		var melhor := INF
		for laje_x: float in LAJES:
			for i in range(-6, 7):
				var cx: float = laje_x + i * 0.25
				var custo: float = perigo.call(cx) + absf(cx - centro.x) * 0.15 + (8.0 if absf(laje_x - centro.x) > 2.2 else 0.0)
				if custo < melhor:
					melhor = custo
					melhor_x = cx
		alvo_x = melhor_x
		for b: Array in bolas:
			var vem: Vector3 = b[0] + b[1] * 0.25
			if vem.distance_to(centro) < 1.2 and (b[1] as Vector3).y < 0.0:
				pular = true
		for o: Vector3 in orbes:
			if o.distance_to(centro) < 1.6 and o.y <= centro.y + 0.5:
				pular = true
	return [alvo_x, pular]


func _andar_para(x: float, alvo_x: float) -> void:
	Input.action_release("mover_esquerda")
	Input.action_release("mover_direita")
	if alvo_x < x - 0.25:
		Input.action_press("mover_esquerda")
	elif alvo_x > x + 0.25:
		Input.action_press("mover_direita")


func _pular(icaro: Node3D, quer: bool, delta: float) -> void:
	if _pulando > 0.0:
		_pulando -= delta
		if _pulando <= 0.0:
			Input.action_release("asas")
		return
	if quer and icaro.is_on_floor():
		Input.action_press("asas")
		_pulando = 0.6


## No voo de ouro: Ícaro avança sozinho; as teclas do voo levam ao vão do próximo anel.
func _voar_para_o_coracao(batalha: Node, _icaro: Node3D) -> void:
	var rumo := Vector2.ZERO
	if batalha.voo != null:
		var aqui := Vector2(batalha.voo.posicao.x, batalha.voo.posicao.y)
		for onda: Dictionary in batalha.voo.ondas:
			if onda["z"] < batalha.voo.posicao.z:
				rumo = Vector2.from_angle(onda["vao"]) * 3.0 - aqui
				break
	for par in [["voar_direita", rumo.x > 0.3], ["voar_esquerda", rumo.x < -0.3], ["voar_cima", rumo.y > 0.3], ["voar_baixo", rumo.y < -0.3]]:
		if par[1]:
			Input.action_press(par[0])
		else:
			Input.action_release(par[0])


func _soltar_tudo() -> void:
	for acao in ["mover_esquerda", "mover_direita", "asas", "atirar", "voar_esquerda", "voar_direita", "voar_cima", "voar_baixo"]:
		Input.action_release(acao)
	_pulando = 0.0


## Atira na parte que leva dano (como quem joga com o mouse): no ritmo das flechas.
func _atirar(batalha: Node, icaro: Node3D, delta: float) -> void:
	_tiro -= delta
	var partes: Array = batalha.chefe.partes_vulneraveis()
	if _tiro > 0.0 or (partes.is_empty() and _robo != "atento"):
		return
	if partes.is_empty():
		partes = ["coracao"]
	_tiro = Ajustes.INTERVALO_ENTRE_FLECHAS
	var alvo: Node3D = batalha.get_node("SenhorDoSol").partes[partes[0]]
	if _robo == "atento":   # o orbe que chega perto vem antes (uma flecha o apaga, como no jogo)
		for no in batalha.get_node("Ataques").get_children():
			if no.has_method("nascendo") and not no.nascendo() and no.global_position.distance_to(icaro.centro()) < 6.0:
				alvo = no
				break
	var flecha: Node3D = load("res://scenes/flecha/flecha.tscn").instantiate()
	batalha.add_child(flecha)
	var saida: Vector3 = icaro.global_position + Vector3(0.0, 1.1, 0.0)
	var mira: Vector3 = alvo.centro() if alvo.has_method("centro") else alvo.global_position
	flecha.lancar(saida, (mira - saida).normalized())

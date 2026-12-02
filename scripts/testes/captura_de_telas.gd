extends SceneTree
## Captura de telas sem mão humana (não faz parte dos testes): abre o jogo COM janela, arruma a
## cena pelas mesmas funções do menu de teste (F1) e grava PNGs. Serve para comparar o visual
## antes e depois e para medir, no jogo de verdade, a linha do aviso de ataque (G-032).
##   godot --path . --resolution 1280x720 --script res://scripts/testes/captura_de_telas.gd -- <modo> <pasta>
## Modos:
##   linha   aviso do guarda na horizontal, diagonal e vertical, a harpia e a faixa do grifo;
##           imprime as pontas desenhadas contra as esperadas;
##   fases   as 5 fases, embaixo, no meio e no topo de cada uma, com os inimigos sorteados;
##   interface  tela inicial, começo com tutorial, HUD cheio, pausa, loja, altar, F1 e queda;
##   chefe   a batalha do Senhor do Sol (arena antes e no eclipse, cada fase e ataque, ascensão, alto, supernova),
##           a abertura, os dois finais e as telas fora da partida (fim, Oficina, Conquistas);
##   alvo    com Ícaro se mexendo, mede se a ponta da linha de aviso termina nele (roda sem janela);
##   visual  os 12 itens de 2026-11-17 (integração do chefe e dos efeitos, câmera da arena, raio
##           giratório, finais), em sequências de quadros para o que se mexe; um 3º argumento
##           opcional filtra pelo nome do grupo (chefe, avisos, chuva, camera, feixes, vento,
##           tempestade, finais);
##   icaro   (2026-11-26) Ícaro na subida (parado, no pulo e no arco, quando o modelo tem os
##           clipes), um guarda com escudo de perto e a arena do chefe;
##   voo     (2026-11-26) o Voo de Ouro com as 3 relíquias: a supernova, as relíquias girando e
##           virando asas de ouro, o voo pelas ondas (pilotado até o coração) e o toque final;
##   fps     (2026-11-26) mede os quadros por segundo de relógio, com vsync desligado, na subida
##           (Ícaro indo e vindo) e na arena do chefe (ataques ligados); rode com a resolução que
##           quer medir (ex.: --resolution 1920x1080) e sem --write-movie;
##   cutscene  (2026-11-27) toca uma cutscene inteira, como no jogo: um 3º argumento escolhe
##           abertura, mito ou ouro (os finais seguem uns segundos com os créditos); grave com
##           --write-movie (a pasta vem antes: -- cutscene <pasta> <nome>); com "fotos" no fim,
##           só um print perto do fim de cada quadro; com "creditos", os prints do fim (o cartão da
##           pontuação, os créditos e o "Voltar ao início");
##   pena    (2026-11-27) a pena recuperável: um golpe, a pena no ar ao lado de Ícaro (com uma
##           dracma solta perto, para comparar), o pisca do último segundo e Ícaro pegando;
##   movimento  (2026-11-27) Ícaro num piso largo: anda, pula, plana e atira segurando o clique;
##           imprime as flechas por segundo (rode com --write-movie para ter o vídeo);
##   clarao  (2026-11-27) sem as relíquias: o golpe final, a supernova, o clarão até o branco e o
##           começo da cutscene do mito (grave com --write-movie);
##   virar   (2026-12-02) Ícaro num piso largo trocando de direção várias vezes, parado (toques em A
##           e D) e andando (D e A segurados em seguida), com uma câmera de perto presa nele, para ver
##           os braços e as pernas na troca (grave com --write-movie);
##   vitrine  (2026-11-27) só o modelo de Ícaro, sem o jogo: cada clipe em 4 ângulos (frente, lado,
##           costas, três quartos), com luz neutra, para achar parte preta, solta ou atravessada;
##   medir   não abre o jogo: lê os PNGs da pasta e imprime o brilho médio e a fração de pixels
##           quase brancos de cada um (para comparar o estouro de branco antes e depois).
## Usa arquivos próprios de recorde, tutorial, relíquias e opções (apagados no fim) e deixa o
## áudio mudo só nesta execução. Rode uma instância do Godot de cada vez.
##
## Como a fumaça, não cita os tipos do jogo: este script é compilado antes dos autoloads.

const ARQUIVOS := ["user://captura_recorde.cfg", "user://captura_tutorial.cfg", "user://captura_reliquias.cfg",
	"user://captura_opcoes.cfg", "user://captura_escolhas.cfg", "user://captura_oficina.cfg", "user://captura_conquistas.cfg"]
const LIMITE_DE_TEMPO := 420.0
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
	partida.usar_arquivo_da_oficina(ARQUIVOS[5])
	partida.usar_arquivo_das_conquistas(ARQUIVOS[6])
	AudioServer.set_bus_mute(0, true)
	match modo:
		"linha":
			await _linha()
		"fases":
			await _fases()
		"interface":
			await _interface()
		"acessibilidade":
			await _acessibilidade()
		"chefe":
			await _chefe()
		"visual":
			await _visual(args[2] if args.size() > 2 else "")
		"alvo":
			await _alvo()
		"icaro":
			await _icaro_e_escudo()
		"fps":
			await _fps()
		"voo":
			await _voo_de_ouro()
		"cutscene":
			await _cutscene(args[2] if args.size() > 2 else "abertura")
		"pena":
			await _pena_recuperavel()
		"movimento":
			await _movimento()
		"virar":
			await _virar()
		"vitrine":
			await _vitrine()
		"clarao":
			await _clarao()
		"medir":
			_medir_a_pasta()
		"troca":   # abre o jogo duas vezes seguidas: serve para ver erros do motor na troca de cena
			for i in 2:
				var jogo := await _abrir_o_jogo()
				await _ir_para(jogo, 30.0 + 200.0 * i)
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
	print("[captura] %s | %s" % [caminho, _brilho(imagem)])


## Brilho médio (0 a 1) e fração de pixels quase brancos (os três canais acima de 0,92), numa
## amostra de 1 pixel a cada 8.
func _brilho(imagem: Image) -> String:
	var soma := 0.0
	var brancos := 0
	var total := 0
	for y in range(0, imagem.get_height(), 8):
		for x in range(0, imagem.get_width(), 8):
			var cor := imagem.get_pixel(x, y)
			soma += cor.get_luminance()
			if cor.r > 0.92 and cor.g > 0.92 and cor.b > 0.92:
				brancos += 1
			total += 1
	return "brilho médio %.2f, quase branco %.1f%%" % [soma / total, 100.0 * brancos / total]


func _medir_a_pasta() -> void:
	var nomes := Array(DirAccess.get_files_at(_pasta))
	nomes.sort()
	for nome: String in nomes:
		if not nome.ends_with(".png") or nome.begins_with("_"):
			continue
		var imagem := Image.load_from_file(_pasta.path_join(nome))
		if imagem != null:
			print("[medir] %-44s %s" % [nome, _brilho(imagem)])


func _esperar(condicao: Callable, limite := 8.0) -> bool:
	var inicio := Time.get_ticks_msec()
	while not condicao.call():
		if (Time.get_ticks_msec() - inicio) / 1000.0 > limite:
			return false
		await physics_frame
	return true


func _abrir_o_jogo() -> Node:
	var anterior := current_scene.get_instance_id() if current_scene != null else 0
	change_scene_to_file(telas.JOGO)
	await _esperar(func() -> bool: return current_scene != null and current_scene.get_instance_id() != anterior and current_scene.name == "Jogo")
	var jogo := current_scene
	jogo.reiniciar_ao_cair = false
	partida.invencivel = true
	paused = false
	await create_timer(0.6).timeout
	return jogo


## Fecha o que pausa o jogo no meio de uma captura: a escolha de bênção do altar e a loja.
func _fechar_o_que_pausa(jogo: Node) -> void:
	var escolha: Node = jogo.get_node_or_null("EscolhaDeBencao")
	if escolha != null and escolha.esta_aberta():
		escolha.escolher(0)
	var loja: Node = get_first_node_in_group("loja_na_tela")
	if loja != null and loja.aberta():
		loja.fechar()
	paused = false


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


# --- modo alvo -----------------------------------------------------------------------------

## Mede, com Ícaro se mexendo (vai e volta a cada 0,4 s), a distância da ponta desenhada da linha
## até o peito dele: enquanto a mira segue, a linha tem de terminar nele. Falha acima de 5 cm mais
## um quadro de física do movimento (o inimigo lê o peito antes de Ícaro andar naquele quadro).
## Roda também sem janela (--headless): não tira foto.
func _alvo() -> void:
	var movimentos := {"parado": Vector3.ZERO, "andando": Vector3(5.0, 0.0, 0.0), "subindo": Vector3(0.0, 9.0, 0.0),
		"caindo": Vector3(0.0, -9.0, 0.0), "diagonal": Vector3(5.0, 6.0, 0.0)}
	for quem: String in ["guarda", "harpia"]:
		for nome: String in movimentos:
			var jogo := await _abrir_o_jogo()
			await _limpar(jogo)
			var icaro: Node3D = jogo.get_node("Icaro")
			_parar_icaro(icaro, Vector3(0.0, 2.0, 0.0))
			icaro.set_physics_process(false)
			var inimigo: Node3D
			var aviso: Node
			if quem == "guarda":
				inimigo = _por(jogo, CENA_DO_GUARDA, Vector3(7.0, 2.0, 0.0), true)
				aviso = inimigo.get_node("Mira")
			else:
				inimigo = _por(jogo, CENA_DA_HARPIA, Vector3(-5.0, 6.0, 0.0))
				aviso = inimigo._linha
			var v: Vector3 = movimentos[nome]
			var tempo := 0.0
			var pior := 0.0
			var pior_x := 0.0
			var pior_y := 0.0
			var quadros := 0
			var limite := 6.0
			while limite > 0.0:
				await physics_frame
				var delta := 1.0 / Engine.physics_ticks_per_second
				limite -= delta
				tempo += delta
				var sentido := 1.0 if fmod(tempo, 0.8) < 0.4 else -1.0
				icaro.velocity = v * sentido
				icaro.position += icaro.velocity * delta
				var travada: bool = inimigo.mira.travada() if quem == "guarda" else false
				if aviso.visible and not travada:
					var pontas: Array = aviso.pontas()
					var fora: Vector3 = (pontas[1] as Vector3) - icaro.peito()
					pior = maxf(pior, fora.length())
					pior_x = maxf(pior_x, absf(fora.x))
					pior_y = maxf(pior_y, absf(fora.y))
					quadros += 1
				if quadros > 0 and not aviso.visible:
					break
			# Decisão F: a ponta segue suave (PontaDaLinha), com um atraso pequeno; tem de ficar sobre
			# o corpo de Ícaro (cápsula de 0,35 m de raio, peito a 0,6 m do topo e dos pés).
			var ok := quadros > 0 and pior_x <= 0.35 and pior_y <= 0.6
			if not ok:
				_falhas += 1
			print("[alvo] %-7s %-9s quadros seguindo %3d | pior distância da ponta ao peito %.2f m (x %.2f, y %.2f) | %s" % [
				quem, nome, quadros, pior, pior_x, pior_y, "ok" if ok else "FALHOU"])


# --- modo fases ----------------------------------------------------------------------------

## Leva Ícaro e a câmera para perto de `altura` e o põe em pé na plataforma segura mais próxima.
func _ir_para(jogo: Node, altura: float) -> void:
	var icaro: Node3D = jogo.get_node("Icaro")
	var camera: Node3D = jogo.get_node("Camera")
	icaro.set_physics_process(false)
	icaro.velocity = Vector3.ZERO
	icaro.position = Vector3(0.0, altura, 0.0)
	camera.position.y = altura + Ajustes.CAMERA_ACIMA_DE_ICARO
	partida.registrar_altura(altura)
	await create_timer(0.5).timeout
	var melhor: Node3D = null
	for plataforma in jogo.get_node("Plataformas").get_children():
		if plataforma is Node3D and plataforma.has_method("segura") and plataforma.segura():
			if melhor == null or absf(plataforma.global_position.y - altura) < absf(melhor.global_position.y - altura):
				melhor = plataforma
	if melhor != null:
		icaro.position = melhor.global_position + Vector3(0.0, 0.05, 0.0)
	icaro.set_physics_process(true)
	for i in 13:
		await create_timer(0.1).timeout
		_fechar_o_que_pausa(jogo)
	await create_timer(0.25).timeout


func _fases() -> void:
	var nomes := ["creta", "cidade", "subida", "nuvens", "ceu"]
	var altura_da_fase: float = Ajustes.PEDACOS_POR_FASE * Pedacos.ALTURA
	for fase in nomes.size():
		partida.fase_inicial = fase
		var jogo := await _abrir_o_jogo()
		var base := fase * altura_da_fase
		var paradas := [["1_baixo", base + 14.0], ["2_meio", base + altura_da_fase * 0.5], ["3_topo", base + altura_da_fase - 16.0]]
		for parada: Array in paradas:
			await _ir_para(jogo, parada[1])
			await _foto("F%d_%s_%s" % [fase + 1, nomes[fase], parada[0]])


# --- modo interface ------------------------------------------------------------------------

## Decisões I, J e K (2026-11-16): a tela inicial com a dificuldade, "Como jogar", as Opções, o
## tutorial com os ícones pulsando (cada lição do começo) e a pausa com as opções.
func _acessibilidade() -> void:
	change_scene_to_file(telas.TELA_INICIAL)
	await _esperar(func() -> bool: return current_scene != null and current_scene.name == "TelaInicial")
	await create_timer(1.0).timeout
	await _foto("A01_tela_inicial_dificuldade")
	var janela: Node = current_scene.abrir_como_jogar()
	await create_timer(0.6).timeout
	await _foto("A02_como_jogar")
	janela.fechar()
	janela = current_scene.abrir_opcoes()
	await create_timer(0.5).timeout
	await _foto("A03_opcoes")
	janela.fechar()
	await create_timer(0.2).timeout
	var jogo := await _abrir_o_jogo()
	var tutorial: Node = jogo.get_node("Hud/Tutorial")
	var n := 4
	for licao in ["andar", "pular", "atirar", "pausar", "planar", "dash"]:
		await _esperar(func() -> bool: return tutorial.mostrando(), 3.0)
		if tutorial.licao_atual != licao:
			tutorial._fila.erase(licao)
			tutorial._fila.push_front(licao)
			tutorial._aprendeu(tutorial.licao_atual)
		await create_timer(0.7).timeout
		await _foto("A%02d_tutorial_%s" % [n, licao])
		n += 1
		tutorial._aprendeu(licao)
	var pausa: Node = jogo.get_node("MenuDePausa")
	pausa.abrir()
	await create_timer(0.4).timeout
	await _foto("A%02d_pausa_com_opcoes" % n)
	pausa.abrir_como_jogar()
	await create_timer(0.5).timeout
	await _foto("A%02d_pausa_como_jogar" % (n + 1))
	pausa._como_jogar.fechar()
	pausa.continuar()


func _interface() -> void:
	change_scene_to_file(telas.TELA_INICIAL)
	await _esperar(func() -> bool: return current_scene != null and current_scene.name == "TelaInicial")
	await create_timer(1.0).timeout
	await _foto("I01_tela_inicial")
	current_scene.perguntar_se_sai()
	await create_timer(0.3).timeout
	await _foto("I02_sair_do_jogo")
	current_scene.ficar()
	var jogo := await _abrir_o_jogo()
	await create_timer(1.6).timeout
	await _foto("I03_inicio_faixa_e_tutorial")
	# HUD cheio: engenhocas, bênçãos, dracmas, poder e um aviso.
	var menu: Node = jogo.get_node("MenuDeTeste")
	partida.engenhocas.receber(Engenhocas.Tipo.GANCHO)
	partida.engenhoca_recebida.emit(Engenhocas.Tipo.GANCHO, 0)
	partida.engenhocas.receber(Engenhocas.Tipo.MOLA)
	partida.engenhoca_recebida.emit(Engenhocas.Tipo.MOLA, 1)
	for deus in [Bencaos.Deus.HERMES, Bencaos.Deus.ZEUS, Bencaos.Deus.EOLO]:
		jogo.aplicar_bencao(deus)
	partida.ganhar_dracmas(12)
	partida.poderes.ativar(Poderes.Tipo.VELOCIDADE)
	partida.arrancar_pena()
	jogo.get_node("Hud").avisar("Novo recorde!")
	await create_timer(1.4).timeout
	await _foto("I04_hud_completo")
	jogo.get_node("MenuDePausa").abrir()
	await create_timer(0.4).timeout
	await _foto("I05_pausa")
	jogo.get_node("MenuDePausa").continuar()
	menu.alternar()
	menu.abrir_loja()
	await create_timer(0.4).timeout
	await _foto("I06_loja_de_hermes")
	_fechar_o_que_pausa(jogo)
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 7
	jogo.get_node("EscolhaDeBencao").oferecer([Bencaos.Deus.SANDALIAS_DE_HERMES, Bencaos.Deus.ATENA, Bencaos.Deus.POSEIDON])
	await create_timer(0.6).timeout
	await _foto("I07_escolha_de_bencao")
	_fechar_o_que_pausa(jogo)
	menu.alternar()
	await create_timer(0.4).timeout
	await _foto("I08_menu_de_teste_f1")
	menu.alternar()
	paused = false


# --- chefe Sol, abertura, finais e telas fora da partida (bloco 5) --------------------------

func _trocar(cena: String, nome: String) -> Node:
	var anterior := current_scene.get_instance_id() if current_scene != null else 0
	telas.trocar_para(cena)
	await _esperar(func() -> bool: return current_scene != null and current_scene.get_instance_id() != anterior \
		and current_scene.name == nome and not telas.trocando(), 10.0)
	return current_scene


## Flecha as partes até caírem, esperando o olho abrir (pela batalha: com faísca e queda).
func _derrubar(batalha: Node, partes_: Array) -> void:
	for parte: String in partes_:
		var limite := 2000
		while batalha.chefe.viva(parte) and limite > 0:
			limite -= 1
			if not batalha.chefe.vulneravel(parte):
				batalha.chefe.abrir(parte)
			batalha._flechado(parte)
		await process_frame


func _chefe() -> void:
	# a abertura, um quadro de cada vez
	var abertura := await _trocar(telas.ABERTURA, "Abertura")
	for i in abertura.quantos_quadros():
		abertura.ir_para(abertura.inicio_do_quadro(i) + (4.0 if i == 6 else 3.2) + (3.5 if i == 7 else 0.0))
		await create_timer(0.5).timeout
		await _foto("C0%d_abertura_quadro_%d" % [i + 1, i + 1])
	abertura.set_process(false)
	# a batalha do Senhor do Sol (decisão E): a arena antes e durante o eclipse e cada fase
	partida.nova_partida()
	var batalha := await _trocar(telas.CHEFE, "BatalhaDoSol")
	batalha.reiniciar_ao_cair = false
	partida.invencivel = true
	var chefe: RefCounted = batalha.chefe
	chefe.adiar_ataques(999.0)
	await create_timer(0.15).timeout
	await _foto("S01_arena_antes_do_eclipse")
	await create_timer(Ajustes.TEMPO_DO_ECLIPSE + 0.6).timeout
	await _foto("S02_arena_no_eclipse")
	var ataques: Node = batalha.get_node("Ataques")
	# 1) mãos: a palma avisa (linhas brancas) e solta o leque
	ataques.comecar("abrir", "mao_dir")
	await create_timer(0.5).timeout
	await _foto("S03_maos_aviso_do_leque")
	ataques.comecar("leque", "mao_dir")
	await create_timer(0.45).timeout
	await _foto("S04_maos_leque")
	ataques.parar()
	await _derrubar(batalha, ["mao_esq", "mao_dir"])
	chefe.adiar_ataques(999.0)
	await create_timer(1.0).timeout
	await _foto("S05_mascara")
	# 2) máscara: o raio da morte (aviso com as sombras, depois a varredura) e as lanças
	ataques.comecar("raio_da_morte", "mascara")
	await create_timer(Ajustes.AVISO_DO_RAIO_DA_MORTE * 0.7).timeout
	await _foto("S06_raio_da_morte_aviso")
	await create_timer(Ajustes.AVISO_DO_RAIO_DA_MORTE * 0.3 + Ajustes.VARREDURA_DO_RAIO_DA_MORTE * 0.4).timeout
	await _foto("S07_raio_da_morte_varrendo")
	await create_timer(Ajustes.VARREDURA_DO_RAIO_DA_MORTE * 0.6 + 0.4).timeout
	ataques.comecar("lancas", "mascara")
	await create_timer(Ajustes.TEMPO_DO_AVISO_DA_CHUVA * 0.6).timeout
	await _foto("S08_lancas_aviso")
	await create_timer(Ajustes.TEMPO_DO_AVISO_DA_CHUVA * 0.4 + 0.12).timeout
	await _foto("S09_lancas")
	ataques.parar()
	await _derrubar(batalha, ["mascara"])
	chefe.adiar_ataques(999.0)
	await create_timer(1.2).timeout
	await _foto("S10_coracao_sem_casca")
	# 3) coração: Olhos do Sol e orbes
	ataques.comecar("olhos_do_sol", "coracao")
	ataques.comecar("orbes", "coracao")
	await create_timer(2.4).timeout
	await _foto("S11_coracao_olhos_e_orbes")
	ataques.parar()
	# 4) ascensão: o chão some, os feixes giram
	while chefe.fase == 2:   # CORACAO
		chefe.abrir("coracao")
		batalha._flechado("coracao")
	await create_timer(0.8).timeout
	await _foto("S12_ascensao_aviso")
	var icaro: Node3D = batalha.get_node("Icaro")
	icaro.velocity = Vector3.ZERO
	icaro.global_position = Vector3(4.5, 3.0 * 2.8 + 0.4, 0.0)
	await create_timer(2.6).timeout
	await _foto("S13_ascensao_feixes")
	# o alto e a supernova (sem relíquias)
	batalha.pular_para_o_fim()
	await create_timer(1.6).timeout
	await _foto("S14_alto")
	batalha.get_node("SenhorDoSol").partes["coracao"].atingido()
	await create_timer(Ajustes.TEMPO_DA_SUPERNOVA * 0.7).timeout
	await _foto("S15_supernova")
	await _esperar(func() -> bool: return current_scene != null and current_scene.name == "CutsceneFinal", 10.0)
	await create_timer(3.0).timeout
	await _foto("C18_final_verdadeiro_quadro_1")
	current_scene._mostrar_voltar()
	await create_timer(4.0).timeout
	await _foto("C19_final_verdadeiro_creditos")
	# o final secreto
	partida.reliquias_para_teste = 3
	var voo := await _trocar("res://scenes/cutscene/voo_livre.tscn", "VooLivre")
	await create_timer(3.0).timeout
	await _foto("C20_final_secreto_quadro_1")
	voo._mostrar_voltar()
	await create_timer(4.0).timeout
	await _foto("C21_final_secreto_creditos")
	voo._mostrar_voltar()
	# fora da partida
	partida.encerrar()
	await _trocar(telas.FIM_DE_PARTIDA, "FimDePartida")
	await create_timer(1.0).timeout
	await _foto("C22_fim_de_partida")
	await _trocar(telas.OFICINA, "Oficina")
	await create_timer(1.0).timeout
	await _foto("C23_oficina")
	await _trocar(telas.CONQUISTAS, "Conquistas")
	await create_timer(1.0).timeout
	await _foto("C24_conquistas")
	await _trocar(telas.TELA_INICIAL, "TelaInicial")
	await create_timer(1.5).timeout
	await _foto("C25_tela_inicial")


# --- visual (2026-11-17): os 12 itens, em sequências de quadros ------------------------------

## Uma sequência de `quantos` quadros, um a cada `passo` segundos.
func _sequencia(nome: String, quantos: int, passo: float) -> void:
	for i in quantos:
		await _foto("%s_%d" % [nome, i + 1])
		await create_timer(passo).timeout


func _visual(filtro: String) -> void:
	var quer := func(grupo: String) -> bool: return filtro == "" or filtro == grupo
	if quer.call("chefe") or quer.call("avisos") or quer.call("chuva") or quer.call("camera") or quer.call("feixes"):
		await _visual_do_chefe(quer)
	if quer.call("vento") or quer.call("tempestade"):
		await _visual_da_subida(quer)
	if quer.call("finais"):
		await _visual_dos_finais()


func _visual_do_chefe(quer: Callable) -> void:
	partida.nova_partida()
	var batalha := await _trocar(telas.CHEFE, "BatalhaDoSol")
	batalha.reiniciar_ao_cair = false
	partida.invencivel = true
	var chefe: RefCounted = batalha.chefe
	chefe.adiar_ataques(999.0)
	var ataques: Node = batalha.get_node("Ataques")
	var icaro: Node3D = batalha.get_node("Icaro")
	await create_timer(Ajustes.TEMPO_DO_ECLIPSE + 0.8).timeout
	if quer.call("chefe"):
		await _foto("V02_chefe_mãos_no_eclipse")
	if quer.call("avisos"):
		# item 1: o aviso antes do leque (a palma), um quadro a cada 0,15 s
		ataques.comecar("abrir", "mao_dir")
		await _sequencia("V01_aviso_do_leque", 5, 0.15)
		ataques.comecar("leque", "mao_dir")
		await _sequencia("V01_leque", 3, 0.15)
		ataques.parar()
	if quer.call("camera"):
		# item 5: Ícaro pula e bate as asas três vezes na arena
		icaro.global_position = Vector3(0.0, 0.3, 0.0)
		await create_timer(0.6).timeout
		for i in 3:
			icaro.velocity.y = 11.0
			await create_timer(0.35).timeout
		await _sequencia("V05_camera_pulando_na_arena", 6, 0.3)
	await _derrubar(batalha, ["mao_esq", "mao_dir"])
	chefe.adiar_ataques(999.0)
	await create_timer(1.2).timeout
	if quer.call("chefe"):
		await _foto("V04_chefe_mascara")
	if quer.call("avisos"):
		ataques.comecar("raio_da_morte", "mascara")
		await _sequencia("V01_aviso_do_raio_da_morte", 5, Ajustes.AVISO_DO_RAIO_DA_MORTE / 5.0)
		await _sequencia("V01_raio_da_morte", 3, 0.5)
		await create_timer(1.2).timeout
	if quer.call("chuva"):
		# item 3: a chuva com Ícaro pulando (a câmera sobe no meio do raio)
		ataques.comecar("lancas", "mascara")
		await _sequencia("V03_chuva_aviso", 3, Ajustes.TEMPO_DO_AVISO_DA_CHUVA / 3.0)
		icaro.velocity.y = 11.0
		await _sequencia("V03_chuva_raio", 4, 0.08)
		ataques.parar()
		await create_timer(1.0).timeout
	await _derrubar(batalha, ["mascara"])
	chefe.adiar_ataques(999.0)
	await create_timer(1.4).timeout
	if quer.call("chefe"):
		await _foto("V06_chefe_coracao")
	if quer.call("avisos"):
		ataques.comecar("olhos_do_sol", "coracao")
		ataques.comecar("orbes", "coracao")
		await _sequencia("V01_olhos_e_orbes", 6, 0.4)
		ataques.parar()
	while chefe.fase == 2:   # CORACAO
		chefe.abrir("coracao")
		batalha._flechado("coracao")
	if quer.call("feixes"):
		await create_timer(0.4).timeout
		icaro.velocity = Vector3.ZERO
		icaro.global_position = Vector3(4.5, 2.0 * 2.8 + 0.4, 0.0)
		await _sequencia("V10_feixes", 6, 0.5)
		await _sequencia("V10_feixes_girando", 6, 1.0)
	if quer.call("chefe"):
		batalha.pular_para_o_fim()
		await create_timer(2.0).timeout
		await _foto("V07_chefe_no_alto")


func _visual_da_subida(quer: Callable) -> void:
	var jogo := await _abrir_o_jogo()
	await _ir_para(jogo, 90.0)
	var icaro: Node3D = jogo.get_node("Icaro")
	if quer.call("vento"):
		# item 8: a corrente de vento (à esquerda) e a ventania (soprando) lado a lado
		var corrente := _por(jogo, "res://scenes/obstaculos/corrente_de_vento.tscn", icaro.global_position + Vector3(-5.0, -1.0, 0.0))
		var ventania: Node3D = (load("res://scenes/eventos/ventania.tscn") as PackedScene).instantiate()
		jogo.add_child(ventania)
		ventania.global_position = icaro.global_position
		ventania.lado = 1.0
		ventania.comecar()
		await create_timer(Ajustes.TEMPO_DO_AVISO_DA_VENTANIA + 0.6).timeout
		await _sequencia("V08_corrente_e_ventania", 4, 0.12)
		corrente.queue_free()
		ventania.queue_free()
		await create_timer(2.0).timeout
	if quer.call("tempestade"):
		var tempestade: Node3D = (load("res://scenes/eventos/tempestade.tscn") as PackedScene).instantiate()
		tempestade.set_physics_process(false)
		jogo.add_child(tempestade)
		tempestade.global_position = icaro.global_position - Vector3(0.0, 2.0, 0.0)
		tempestade.set("_icaro", icaro)
		tempestade.set_physics_process(true)
		tempestade.set("_proximo", 999.0)
		tempestade.marcar(icaro.global_position.x + 2.0)
		await _sequencia("V09_tempestade_aviso", 4, Ajustes.TEMPO_DO_AVISO_DO_RAIO / 4.0)
		await _sequencia("V09_tempestade_raio", 5, 0.05)


func _visual_dos_finais() -> void:
	# item 11: cada quadro dos dois finais e os créditos rolando sobre o último
	partida.nova_partida()
	for cena: Array in [["res://scenes/cutscene/cutscene_final.tscn", "CutsceneFinal", "V11_final_verdadeiro"],
			["res://scenes/cutscene/voo_livre.tscn", "VooLivre", "V11_final_secreto"]]:
		var final := await _trocar(cena[0], cena[1])
		for i in final.quantos_quadros():
			final.ir_para(final.inicio_do_quadro(i) + 3.4)
			await create_timer(0.4).timeout
			await _foto("%s_quadro_%d" % [cena[2], i + 1])
		final._mostrar_voltar()
		await create_timer(3.0).timeout
		await _foto(cena[2] + "_creditos_1")
		await create_timer(6.0).timeout
		await _foto(cena[2] + "_creditos_2")
	# item 12: cada quadro da abertura (perto do fim de cada um: as figuras já apareceram)
	var abertura := await _trocar(telas.ABERTURA, "Abertura")
	for i in abertura.quantos_quadros():
		abertura.ir_para(abertura.inicio_do_quadro(i) + (4.5 if i == 6 else 3.4) + (2.6 if i == 7 else 0.0))
		await create_timer(0.4).timeout
		await _foto("V12_abertura_quadro_%d" % (i + 1))
	abertura.set_process(false)


# --- icaro e fps (2026-11-26) ------------------------------------------------------------------

func _icaro_e_escudo() -> void:
	# a subida, com Ícaro parado, no pulo e no arco (os dois só se o modelo tiver os clipes)
	var jogo := await _abrir_o_jogo()
	await _ir_para(jogo, 30.0)
	var icaro: Node3D = jogo.get_node("Icaro")
	await _foto("I01_subida_parado")
	if icaro.has_method("pedir_tiro"):
		icaro.pedir_tiro()
		await _sequencia("I02_subida_arco", 5, 0.15)
		await create_timer(0.8).timeout
	if icaro.has_method("_saltar"):
		icaro._saltar()
		await _sequencia("I03_subida_pulo", 4, 0.15)
	# um guarda com escudo de perto, virado para Ícaro
	jogo = await _abrir_o_jogo()
	await _limpar(jogo)
	icaro = jogo.get_node("Icaro")
	_parar_icaro(icaro)
	var piso: Node3D = (load(CENA_DA_PLATAFORMA) as PackedScene).instantiate()
	piso.position = Vector3(5.0, 0.1, 0.0)
	jogo.add_child(piso)
	var guarda: Node3D = (load(CENA_DO_GUARDA) as PackedScene).instantiate()
	guarda.com_escudo = true
	guarda.position = Vector3(5.0, 0.1, 0.0)
	jogo.add_child(guarda)
	await create_timer(2.5).timeout
	await _foto("I04_guarda_com_escudo")
	# a flecha de frente bate no escudo e quica (decisão 3)
	for i in 2:
		var flecha: Node3D = (load("res://scenes/flecha/flecha.tscn") as PackedScene).instantiate()
		jogo.add_child(flecha)
		flecha.lancar(guarda.global_position + Vector3(-3.0, 0.9, 0.0), Vector3.RIGHT)
		await _sequencia("I04_quique_%d" % (i + 1), 5, 0.04)
		await create_timer(0.8).timeout
	# a arena do chefe
	partida.nova_partida()
	var batalha := await _trocar(telas.CHEFE, "BatalhaDoSol")
	batalha.reiniciar_ao_cair = false
	partida.invencivel = true
	batalha.chefe.adiar_ataques(999.0)
	await create_timer(Ajustes.TEMPO_DO_ECLIPSE + 0.8).timeout
	await _foto("I05_arena")


## Quadros desenhados por segundo de relógio, em janelas de 1 s, durante `segundos`.
func _medir_fps(nome: String, segundos: float, mexer: Callable) -> void:
	var amostras: Array[float] = []
	var inicio := Time.get_ticks_usec()
	var janela := inicio
	var quadros_na_janela := Engine.get_frames_drawn()
	while (Time.get_ticks_usec() - inicio) / 1000000.0 < segundos:
		mexer.call((Time.get_ticks_usec() - inicio) / 1000000.0)
		await process_frame
		var agora := Time.get_ticks_usec()
		if agora - janela >= 1000000:
			amostras.append((Engine.get_frames_drawn() - quadros_na_janela) * 1000000.0 / (agora - janela))
			janela = agora
			quadros_na_janela = Engine.get_frames_drawn()
	amostras.remove_at(0)   # o 1º segundo carrega sombras e shaders
	var soma := 0.0
	for a in amostras:
		soma += a
	print("[fps] %-8s %s | média %.1f | mínima %.1f | máxima %.1f | %d janelas de 1 s" % [nome,
		root.get_visible_rect().size, soma / amostras.size(), amostras.min(), amostras.max(), amostras.size()])


func _fps() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var jogo := await _abrir_o_jogo()
	await _ir_para(jogo, 30.0)
	await _medir_fps("subida", 11.0, func(t: float) -> void:
		var lado := "mover_direita" if fmod(t, 2.0) < 1.0 else "mover_esquerda"
		Input.action_release("mover_esquerda")
		Input.action_release("mover_direita")
		Input.action_press(lado))
	Input.action_release("mover_esquerda")
	Input.action_release("mover_direita")
	partida.nova_partida()
	var batalha := await _trocar(telas.CHEFE, "BatalhaDoSol")
	batalha.reiniciar_ao_cair = false
	partida.invencivel = true
	await create_timer(Ajustes.TEMPO_DO_ECLIPSE + 0.5).timeout
	await _medir_fps("arena", 11.0, func(_t: float) -> void: pass)


func _voo_de_ouro() -> void:
	partida.nova_partida()
	partida.reliquias_para_teste = 3
	var batalha := await _trocar(telas.CHEFE, "BatalhaDoSol")
	batalha.reiniciar_ao_cair = false
	partida.invencivel = true
	await create_timer(Ajustes.TEMPO_DO_ECLIPSE + 0.3).timeout
	batalha.pular_para_o_fim()
	await create_timer(1.0).timeout
	await _foto("V01_alto_a_um_golpe")
	var icaro: Node3D = batalha.get_node("Icaro")
	batalha.get_node("SenhorDoSol").partes["coracao"].atingido()
	await _sequencia("V02_supernova", 3, Ajustes.TEMPO_DA_SUPERNOVA / 3.0)
	await _esperar(func() -> bool: return batalha.chefe.fase == 6, 3.0)
	await _sequencia("V03_reliquias", 6, Ajustes.TEMPO_DAS_RELIQUIAS / 6.0)
	await _esperar(func() -> bool: return icaro.tem_asas_de_ouro(), 2.0)
	await _foto("V04_asas_de_ouro")
	var tempo := 0.0
	var foto := 0
	while batalha.chefe.fase == 6 and tempo < 40.0:
		var lado := 0.0   # o vão da próxima faixa (Ícaro sobe sozinho)
		var proxima: VooDeOuro.Onda = batalha.voo.proxima_onda()
		if proxima != null and absf(proxima.vao - batalha.voo.posicao.x) > 0.3:
			lado = signf(proxima.vao - batalha.voo.posicao.x)
		for par in [["voar_direita", lado > 0.0], ["voar_esquerda", lado < 0.0]]:
			if par[1]:
				Input.action_press(par[0])
			else:
				Input.action_release(par[0])
		await physics_frame
		tempo += 1.0 / Engine.physics_ticks_per_second
		if tempo > foto * 1.5:
			foto += 1
			await _foto("V05_voo_%02d" % foto)
	for acao in ["voar_direita", "voar_esquerda"]:
		Input.action_release(acao)
	print("[voo] voo de ouro durou %.1f s; fase %d; empurrões %d" % [tempo, batalha.chefe.fase, batalha.empurroes_no_voo])
	await _foto("V06_toque_no_coracao")
	await create_timer(Ajustes.TEMPO_DO_RESPIRO_ANTES_DO_FINAL + 1.5).timeout
	await _foto("V07_final_das_asas")


# --- modo movimento (2026-11-27) -------------------------------------------------------------
## Ícaro no chão limpo: anda para a direita e para a esquerda, pula, plana, e atira segurando o
## clique (o cursor à direita e acima). Imprime as flechas por segundo com o clique segurado. Serve
## de referência lado a lado (rode com --write-movie para ter o vídeo).
var _flechas_vistas := 0


func _contar_flecha(no: Node) -> void:
	if no.scene_file_path.ends_with("flecha/flecha.tscn"):
		_flechas_vistas += 1


func _segurar(acao: String, segundos: float) -> void:
	Input.action_press(acao)
	await create_timer(segundos).timeout
	Input.action_release(acao)


## Um piso largo, na altura da plataforma do começo (movimento, virar).
func _piso_largo(jogo: Node) -> void:
	var inicio: Node3D = null
	for plataforma in jogo.get_node("Plataformas").get_children():
		if plataforma is Node3D:
			inicio = plataforma
	for x in [-7.5, -5.0, -2.5, 2.5, 5.0, 7.5]:
		var piso: Node3D = (load(inicio.scene_file_path) as PackedScene).instantiate()
		piso.position = Vector3(inicio.position.x + x, inicio.position.y, inicio.position.z)
		print("[movimento] piso em %s (começo em %s)" % [piso.position, inicio.position])
		jogo.get_node("Plataformas").add_child(piso)


## Ícaro trocando de direção, parado e andando, com uma câmera de perto (bug do A/D, 2026-12-02).
func _virar() -> void:
	var jogo := await _abrir_o_jogo()
	await _limpar(jogo)
	_piso_largo(jogo)
	var icaro: Node3D = jogo.get_node("Icaro")
	_parar_icaro(icaro)
	var perto := Camera3D.new()
	perto.fov = 38.0
	icaro.add_child(perto)
	perto.position = Vector3(0.0, 1.2, 5.0)
	perto.look_at(icaro.global_position + Vector3(0.0, 0.85, 0.0))
	perto.make_current()
	await create_timer(1.0).timeout
	for i in 4:   # parado: toques curtos em D e em A
		await _segurar("mover_direita", 0.12)
		await create_timer(0.5).timeout
		await _segurar("mover_esquerda", 0.12)
		await create_timer(0.5).timeout
	for i in 3:   # andando: D segurado e logo A segurado
		await _segurar("mover_direita", 0.7)
		await _segurar("mover_esquerda", 0.7)
	await create_timer(0.8).timeout


func _movimento() -> void:
	var jogo := await _abrir_o_jogo()
	await _limpar(jogo)
	_piso_largo(jogo)
	var icaro: Node3D = jogo.get_node("Icaro")
	_parar_icaro(icaro)
	await create_timer(1.0).timeout
	await _foto("M01_parado")
	await _segurar("mover_direita", 1.2)
	await _segurar("mover_esquerda", 1.2)
	await create_timer(0.6).timeout
	await _segurar("asas", 0.12)          # um pulo
	await create_timer(1.6).timeout
	await _segurar("asas", 0.12)          # outro pulo, e segurar no ar plana
	await create_timer(0.5).timeout
	await _segurar("asas", 1.2)
	await create_timer(1.0).timeout
	# o arco: o cursor à direita e um pouco acima de Ícaro, o clique segurado
	var camera := root.get_camera_3d()
	var alvo := camera.unproject_position(icaro.global_position + Vector3(6.0, 2.5, 0.0))
	root.warp_mouse(alvo)
	var movimento := InputEventMouseMotion.new()
	movimento.position = alvo
	Input.parse_input_event(movimento)
	node_added.connect(_contar_flecha)
	var segurado := 3.0
	await _segurar("atirar", segurado)
	node_added.disconnect(_contar_flecha)
	print("[movimento] %d flechas em %.1f s de clique segurado (%.2f por segundo)" % [_flechas_vistas, segurado, _flechas_vistas / segurado])
	await _segurar("mover_direita", 0.8)
	Input.action_press("atirar")
	await _segurar("mover_esquerda", 1.0)   # atirando andando
	Input.action_release("atirar")
	await create_timer(1.0).timeout


# --- modo clarao (2026-11-27) -----------------------------------------------------------------
func _clarao() -> void:
	partida.nova_partida()
	partida.reliquias_para_teste = 0
	var batalha := await _trocar(telas.CHEFE, "BatalhaDoSol")
	batalha.reiniciar_ao_cair = false
	partida.invencivel = true
	await create_timer(Ajustes.TEMPO_DO_ECLIPSE + 0.3).timeout
	batalha.pular_para_o_fim()
	await create_timer(1.0).timeout
	batalha.get_node("SenhorDoSol").partes["coracao"].atingido()
	await _sequencia("C01_supernova", 3, Ajustes.TEMPO_DA_SUPERNOVA / 3.0)
	await _sequencia("C02_clarao", 4, (Ajustes.TEMPO_DO_CLARAO + Ajustes.CLARAO_SEGURA) / 4.0)
	await _sequencia("C03_mito", 4, Ajustes.CLARAO_SAINDO / 2.0)
	await create_timer(3.0).timeout


# --- modo vitrine (2026-11-27) ----------------------------------------------------------------
func _vitrine() -> void:
	var palco := Node3D.new()
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color(0.36, 0.38, 0.42)
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color(0.55, 0.55, 0.6)
	palco.add_child(ambiente)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-40.0, 30.0, 0.0)
	palco.add_child(sol)
	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 0.82, 2.6)
	camera.fov = 40.0
	palco.add_child(camera)
	var modelo: Node3D = (load("res://scenes/icaro/modelo_do_icaro.tscn") as PackedScene).instantiate()
	palco.add_child(modelo)
	change_scene_to_node(palco)
	await process_frame
	await process_frame
	camera.make_current()
	for clipe: String in ["Parado", "Andar", "Subindo", "Caindo", "Planar"]:
		modelo.tocar(clipe)
		for angulo in [0.0, 90.0, 180.0, 35.0]:
			modelo.rotation_degrees.y = angulo
			await create_timer(0.37).timeout
			await _foto("V_%s_%03d" % [clipe, int(angulo)])


# --- modo pena (2026-11-27) ------------------------------------------------------------------
func _pena_recuperavel() -> void:
	var jogo := await _abrir_o_jogo()
	await _limpar(jogo)
	var icaro: Node3D = jogo.get_node("Icaro")
	_parar_icaro(icaro)
	var dracma: Node3D = (load("res://scenes/itens/dracma_solta.tscn") as PackedScene).instantiate()
	jogo.add_child(dracma)
	dracma.global_position = Vector3(3.2, 1.6, 0.0)
	await create_timer(1.0).timeout
	partida.invencivel = false
	icaro.inimigo_encostou()
	await _sequencia("P01_pena_saindo", 3, 0.12)
	await create_timer(0.8).timeout
	await _foto("P02_pena_no_ar")
	await create_timer(Ajustes.TEMPO_DA_PENA_PERDIDA - 1.9).timeout
	await _sequencia("P03_pisca", 4, 0.1)
	await create_timer(1.2).timeout
	icaro.inimigo_encostou()
	await create_timer(0.8).timeout
	var pena: Node3D = null
	for no in jogo.get_children():
		if no.scene_file_path == "res://scenes/itens/pena_recuperavel.tscn":
			pena = no
	if pena != null:
		icaro.global_position = pena.global_position - Vector3(0.0, 0.8, 0.0)
	await _sequencia("P04_pegou", 3, 0.1)
	partida.invencivel = true


# --- modo cutscene (2026-11-27) --------------------------------------------------------------
func _cutscene(nome: String) -> void:
	partida.nova_partida()
	var cena: Array = {"abertura": [telas.ABERTURA, "Abertura"], "mito": ["res://scenes/cutscene/cutscene_final.tscn", "CutsceneFinal"],
		"ouro": ["res://scenes/cutscene/voo_livre.tscn", "VooLivre"]}[nome]
	var quadros := await _trocar(cena[0], cena[1])
	var total: float = quadros.duracao() if nome == "abertura" else quadros.duracao_dos_quadros() + 8.0
	print("[cutscene] %s: %d quadros, %.1f s" % [nome, quadros.quantos_quadros(), total])
	if "creditos" in OS.get_cmdline_user_args() and nome != "abertura":   # o fim: pontuação, créditos, voltar
		await create_timer(1.0).timeout
		quadros._mostrar_voltar()
		await create_timer(Ajustes.TROCA_NOS_CREDITOS * 2.0).timeout
		await _foto("F_%s_1_pontuacao" % nome)
		quadros._mostrar_voltar()
		await create_timer(Ajustes.TROCA_NOS_CREDITOS * 2.0).timeout
		await _foto("F_%s_2_creditos" % nome)
		quadros._mostrar_voltar()
		await create_timer(0.5).timeout
		await _foto("F_%s_3_voltar" % nome)
		return
	if "fotos" in OS.get_cmdline_user_args():   # só um print perto do fim de cada quadro
		for i in quadros.quantos_quadros():
			quadros.ir_para(quadros.inicio_do_quadro(i) + quadros.tempos[i] * 0.75)
			await create_timer(0.2).timeout
			await _foto("K_%s_%d" % [nome, i + 1])
		return
	await create_timer(total - (1.0 if nome == "abertura" else 0.0)).timeout

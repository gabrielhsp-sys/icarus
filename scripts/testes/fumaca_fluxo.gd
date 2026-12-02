extends SceneTree
## Teste de fumaça do jogo inteiro, sem janela. Não é teste de regra (esses são os
## teste_*.gd): ele joga pelas cenas de verdade e confere se cada etapa acontece.
##   flatpak run org.godotengine.Godot --headless --path . --script res://scripts/testes/fumaca_fluxo.gd
## Sai com código 0 se tudo passar e 1 se alguma etapa falhar ou se acontecer um erro de script no
## caminho (G-029), mesmo que as etapas passem: o Godot só imprime o erro e segue. Para testar mais
## rápido, só as etapas de combate: acrescente "-- combate" ao comando; só o final pelo caminho real
## (subida com as 3 relíquias achadas, batalha, vida zero, voo de ouro): "-- final_real".
##
## Aqui não se usam os tipos Icaro, Inimigo etc.: citá-los compilaria esses scripts antes
## de os autoloads existirem.

## Conta os erros que o Godot imprime (de script e do motor) enquanto as etapas rodam.
class ContadorDeErros extends Logger:
	var erros: Array[String] = []
	var _trava := Mutex.new()

	func _log_error(_funcao: String, arquivo: String, linha: int, codigo: String, motivo: String, _editor: bool, tipo: int, _pilha: Array[ScriptBacktrace]) -> void:
		if tipo != ERROR_TYPE_SCRIPT and tipo != ERROR_TYPE_ERROR:
			return
		_trava.lock()
		erros.append("%s:%d %s" % [arquivo, linha, motivo if motivo != "" else codigo])
		_trava.unlock()


var _falhas := 0
var _erros := ContadorDeErros.new()
# Os autoloads são lidos pela árvore: este script é compilado antes de eles existirem.
var partida: Node
var telas: Node


## Segundos para uma cena carregar numa troca: o carregar depende do disco (o Jogo levou de 0,4 a
## 2,4 s nas medições de 2026-11-27 e 2026-11-28); o comportamento que se confere tem limite próprio.
const FOLGA_PARA_CARREGAR_A_CENA := 8.0
const LIMITE_DE_TEMPO := 300.0
const ARQUIVO_DE_RECORDE := "user://recorde_fumaca.cfg"
const ARQUIVO_DO_TUTORIAL := "user://tutorial_fumaca.cfg"
const ARQUIVO_DAS_OPCOES := "user://opcoes_fumaca.cfg"
const ARQUIVO_DAS_ESCOLHAS := "user://escolhas_fumaca.cfg"
const ARQUIVO_DAS_RELIQUIAS := "user://reliquias_fumaca.cfg"
const ARQUIVO_DA_OFICINA := "user://oficina_fumaca.cfg"
const ARQUIVO_DAS_CONQUISTAS := "user://conquistas_fumaca.cfg"


func _initialize() -> void:
	OS.add_logger(_erros)
	create_timer(LIMITE_DE_TEMPO).timeout.connect(func() -> void:
		print("FALHOU  o teste passou de %d s (etapa travada ou erro de script)" % LIMITE_DE_TEMPO)
		quit(1))
	_rodar.call_deferred()


func _rodar() -> void:
	partida = root.get_node("Partida")
	telas = root.get_node("Telas")
	# Arquivo de recorde só do teste, para não mexer no recorde de quem joga.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DE_RECORDE))
	partida.usar_arquivo_de_recorde(ARQUIVO_DE_RECORDE)
	partida.usar_arquivo_de_tutorial(ARQUIVO_DO_TUTORIAL)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DAS_RELIQUIAS))
	partida.usar_arquivo_de_reliquias(ARQUIVO_DAS_RELIQUIAS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DA_OFICINA))
	partida.usar_arquivo_da_oficina(ARQUIVO_DA_OFICINA)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DAS_CONQUISTAS))
	partida.usar_arquivo_das_conquistas(ARQUIVO_DAS_CONQUISTAS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DAS_OPCOES))
	root.get_node("Sons").usar_arquivo_de_opcoes(ARQUIVO_DAS_OPCOES)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DAS_ESCOLHAS))
	root.get_node("Sons").carregar_candidatos(ARQUIVO_DAS_ESCOLHAS)
	change_scene_to_file(telas.TELA_INICIAL)
	confere(await _esperar_cena("TelaInicial"), "o jogo abre na tela inicial")
	if "final_real" in OS.get_cmdline_user_args():   # só o final pelo caminho real (laço rápido)
		await _voo_de_ouro_pelo_caminho_real()
		_terminar()
		return
	var versao: Label = current_scene.get_node_or_null("Versao")
	confere(versao != null and versao.visible and versao.text.begins_with("teste "), "a tela inicial mostra a versão do teste, para o feedback dos amigos")
	var musica: AudioStreamPlayer = root.get_node("Sons/Musica")
	var musica_adiantada := 60.0
	if Ajustes.MUSICA:
		confere(musica.playing, "a música tema toca na tela inicial")
		# Adianta a música: se a troca de cena a recomeçasse, ela voltaria para perto do 0.
		musica.seek(musica_adiantada)

	var inicial := current_scene
	await _tecla(KEY_ESCAPE)
	confere(inicial.pergunta_aberta(), "o ESC na tela inicial pergunta \"Sair do jogo?\"")
	await _tecla(KEY_ESCAPE)
	confere(not inicial.pergunta_aberta() and current_scene == inicial, "o ESC de novo fecha a pergunta, sem sair")
	inicial.get_node("Centro/Linhas/Sair").pressed.emit()
	confere(inicial.pergunta_aberta(), "o botão \"Sair\" também pergunta")
	inicial.ficar()
	confere(not inicial.pergunta_aberta(), "\"Ficar\" fecha a pergunta")
	confere(current_scene.get_node_or_null("Centro/Linhas/Fora/Oficina") != null and current_scene.get_node_or_null("Centro/Linhas/Fora/Conquistas") != null,
		"a tela inicial tem a Oficina e as Conquistas")
	# Acessibilidade (decisões I, J e K): Como jogar, Opções e a dificuldade antes de jogar
	inicial.get_node("Centro/Linhas/Ajuda/ComoJogar").pressed.emit()
	await process_frame
	var janela: Node = inicial._janela
	confere(is_instance_valid(janela) and janela.find_children("*", "IconeDeTecla", true, false).size() >= 10,
		"a tela inicial abre \"Como jogar\", com os ícones das teclas e do mouse")
	await _tecla(KEY_ESCAPE)
	await process_frame
	confere(not is_instance_valid(janela) and not inicial.pergunta_aberta(), "o ESC fecha \"Como jogar\" (sem perguntar se sai)")
	inicial.get_node("Centro/Linhas/Ajuda/Opcoes").pressed.emit()
	await process_frame
	janela = inicial._janela
	confere(is_instance_valid(janela) and not janela.painel.pulo_automatico.button_pressed and janela.painel.dificuldade["normal"].button_pressed,
		"as Opções abrem com o Normal e o pulo automático desligado")
	janela.painel.dificuldade["facil"].button_pressed = true
	confere(Opcoes.ler(ARQUIVO_DAS_OPCOES).dificuldade == "facil", "escolher a dificuldade guarda em opcoes.cfg")
	janela.fechar()
	await process_frame
	confere(inicial.get_node("Centro/Linhas/Dificuldade/Facil").button_pressed, "a tela inicial mostra a dificuldade escolhida")
	# os três modos (decisão J): a partida nova lê o modo escolhido
	var penas_no_modo := {}
	for modo in ["facil", "dificil", "normal"]:
		inicial.get_node("Centro/Linhas/Dificuldade/" + modo.capitalize()).button_pressed = true
		partida.nova_partida()
		penas_no_modo[modo] = partida.penas.atual()
		confere(partida.modo.nome == modo, "a partida nova joga no modo escolhido (%s)" % modo)
		partida.encerrar()
	confere(penas_no_modo["facil"] > penas_no_modo["normal"] and penas_no_modo["dificil"] < penas_no_modo["normal"],
		"Fácil começa com mais penas e Difícil com menos (%s)" % [penas_no_modo])
	confere(Opcoes.ler(ARQUIVO_DAS_OPCOES).dificuldade == "normal", "e volta ao Normal pelos botões da tela inicial")
	current_scene.get_node("Centro/Linhas/Jogar").pressed.emit()
	confere(await _esperar_cena("Abertura"), "na primeira vez, \"Jogar\" abre a abertura")
	_ilustrada(current_scene, "a abertura")
	var abertura := current_scene
	confere(abertura.duracao() >= 60.0 and abertura.duracao() <= 90.0 and abertura.quantos_quadros() == 8
		and abertura.get_node_or_null("Animacao") is AnimationPlayer,
		"a abertura conta o mito em 8 quadros, %.0f s, num AnimationPlayer (decisão L)" % abertura.duracao())
	var sons_da_abertura: Node = root.get_node("Sons")
	if Ajustes.MUSICA:
		confere(sons_da_abertura.musica_tocando() == "trilha_abertura" and sons_da_abertura.catalogo.candidatos("trilha_abertura").size() == 1
			and sons_da_abertura.catalogo.arquivo_de("trilha_abertura") == "1_incompetech_crusade.ogg",
			"a abertura toca a trilha dela, \"Crusade\" (a única que ficou, 2026-12-02), não a tema")
	await create_timer(1.0).timeout
	var apertou_em := Time.get_ticks_msec()
	Input.action_press("asas")
	await create_timer(0.4).timeout
	confere(current_scene == abertura and abertura.segurado() > 0.2, "um toque não pula: é preciso segurar (o anel enche)")
	# 2026-11-28 (intermitência diagnosticada): o limite único de 3 s juntava o pulo (0,9 s segurando)
	# com o carregar do Jogo, que varia com o disco (0,4 a 2,4 s medidos). Agora o pulo tem o limite
	# dele e o carregar, uma folga à parte, com o tempo medido na mensagem.
	await _esperar(func() -> bool: return telas.trocando(), QuadrosNarrados.TEMPO_PARA_PULAR)
	var comecou_em := Time.get_ticks_msec() - apertou_em
	confere(telas.trocando() and comecou_em <= int((QuadrosNarrados.TEMPO_PARA_PULAR + 0.3) * 1000.0),
		"segurar o Espaço pula a abertura (a troca começa %d ms depois do aperto)" % comecou_em)
	var pulou := await _esperar_cena("Jogo", FOLGA_PARA_CARREGAR_A_CENA)
	Input.action_release("asas")
	confere(pulou, "e o jogo abre (%d ms do aperto à tela clara)" % (Time.get_ticks_msec() - apertou_em))
	confere(not Tutorial.ler(ARQUIVO_DO_TUTORIAL).precisa_ensinar("abertura"), "a abertura fica guardada como vista")
	if Ajustes.MUSICA:
		confere(musica.playing and root.get_node("Sons").musica_tocando() == "musica_tema",
			"no jogo volta a música tema (depois da trilha da abertura)")
	var jogo := current_scene
	jogo.reiniciar_ao_cair = false
	var icaro: Node3D = jogo.get_node("Icaro")
	# Pulo manual (G-027): sem o Espaço, Ícaro fica na plataforma; segurar pula mais alto que tocar.
	# Parado, Ícaro é alvo fácil dos guardas sorteados: o teste os tira antes das etapas de movimento.
	await create_timer(1.0).timeout
	_tirar_inimigos_sorteados(jogo)
	if "combate" in OS.get_cmdline_user_args():   # só as etapas de combate, para testar mais rápido
		await _combate(jogo, icaro, partida)
		_terminar()
		return
	var tutorial: Node = jogo.get_node("Hud/Tutorial")
	confere(tutorial.licao_atual == "andar" and tutorial.mostrando(), "o tutorial começa ensinando a andar (A e D)")
	confere(icaro.is_on_floor() and partida.placar.altura_maxima() < 0.5, "sem o Espaço, Ícaro fica parado na plataforma")
	Input.action_press("mover_direita")
	await physics_frame
	await physics_frame
	Input.action_release("mover_direita")
	await create_timer(0.4).timeout
	confere(tutorial.licao_atual == "pular", "andar ensina a próxima: pular (Espaço)")
	icaro.velocity = Vector3.ZERO
	icaro.position = Vector3(0.0, 0.3, 0.0)
	await create_timer(0.3).timeout
	var alto := await _medir_pulo(icaro, 0.6)
	var baixo := await _medir_pulo(icaro, 0.05)
	confere(alto > 2.5, "o Espaço segurado pula alto (%.1f m)" % alto)
	confere(baixo > 0.3 and baixo < alto * 0.6, "soltar o Espaço cedo pula mais baixo (%.1f m contra %.1f m)" % [baixo, alto])
	confere(tutorial.licao_atual == "atirar", "pular ensina a próxima: atirar (clique)")
	await _icaro_de_d4bf62e(jogo, icaro)
	confere(tutorial.licao_atual == "pausar", "atirar ensina a próxima: pausar (Esc)")
	await _tecla(KEY_ESCAPE)
	await _tecla(KEY_ESCAPE)
	confere(not partida.tutorial.precisa_ensinar("pausar") and not paused, "pausar e continuar ensina o Esc")
	confere(jogo.get_node("Plataformas").get_child_count() > 8, "plataformas criadas acima")

	# A antecipação da câmera só desloca a imagem: a altura da câmera (que decide a queda)
	# nunca passa da maior altura de Ícaro mais o deslocamento normal.
	var camera: Camera3D = jogo.get_node("Camera")
	var passou_do_alvo := 0.0
	var fim_da_subida := Time.get_ticks_msec() + 1200
	while Time.get_ticks_msec() < fim_da_subida:
		await physics_frame
		passou_do_alvo = maxf(passou_do_alvo, camera.position.y - (partida.placar.altura_maxima() + Ajustes.CAMERA_ACIMA_DE_ICARO))
	confere(passou_do_alvo < 0.05, "a antecipação não sobe a altura que decide a queda (%.2f m)" % passou_do_alvo)

	var x_antes := icaro.position.x
	Input.action_press("mover_direita")
	await create_timer(0.5).timeout
	Input.action_release("mover_direita")
	confere(icaro.position.x > x_antes + 1.0, "D move Ícaro para a direita")
	icaro.position.x = 50.0
	await physics_frame
	await physics_frame
	confere(icaro.position.x <= Ajustes.LIMITE_LATERAL, "Ícaro não passa da borda lateral")
	# Sem o salto automático, andar para fora da plataforma é cair: volta para a entrada.
	icaro.velocity = Vector3.ZERO
	icaro.position = Vector3(0.0, 0.3, 0.0)

	# Tutorial: a lição do dash aparece depois de alguns pulos e some ao usar o dash.
	_tirar_inimigos_sorteados(jogo)
	for i in Ajustes.PULOS_ANTES_DAS_LICOES_DE_ASA:
		if tutorial.licao_atual == "dash":
			break
		await _medir_pulo(icaro, 0.2)
	await _esperar(func() -> bool: return tutorial.licao_atual == "dash", 2.0)
	confere(tutorial.licao_atual == "dash" and tutorial.mostrando(), "o tutorial mostra a lição do dash na primeira vez")

	# Dash, bater asas e planar: 1 dash e 1 bater de asas por pulo.
	await _esperar(func() -> bool: return icaro.is_on_floor(), 2.0)
	Input.action_press("asas")
	await _esperar(func() -> bool: return icaro.velocity.y > 2.0, 2.0)
	x_antes = icaro.position.x
	await _apertar("dash")
	await create_timer(Ajustes.TEMPO_DO_DASH + 0.05).timeout
	confere(icaro.position.x > x_antes + Ajustes.DISTANCIA_DO_DASH * 0.8, "Shift dá um dash para o lado (%.1f m)" % (icaro.position.x - x_antes))
	confere(not icaro.cargas.tem_dash(), "o dash gasta a carga do pulo")
	confere(tutorial.licao_atual != "dash" and not partida.tutorial.precisa_ensinar("dash"), "a lição do dash some ao usar e fica guardada")
	Input.action_release("asas")
	await physics_frame   # o controle precisa ver o Espaço solto antes do novo toque
	await physics_frame
	await _esperar(func() -> bool: return icaro.velocity.y < -1.0, 2.0)
	Input.action_press("asas")
	await physics_frame
	await physics_frame
	# G-028: a batida sai no quadro do aperto (antes, 0,12 s depois).
	confere(icaro.velocity.y > Ajustes.VELOCIDADE_DAS_ASAS * 0.8, "um novo aperto no Espaço, no ar, bate as asas para cima na hora (%.1f m/s)" % icaro.velocity.y)
	Input.action_release("asas")
	await _esperar(func() -> bool: return icaro.velocity.y < -1.0, 2.0)
	Input.action_press("asas")
	await create_timer(Ajustes.LIMIAR_DO_TOQUE + 0.25).timeout
	confere(icaro.planando and icaro.velocity.y >= -Ajustes.VELOCIDADE_DE_PLANAR - 0.01, "segurar o Espaço plana, mesmo sem carga (%.1f m/s)" % icaro.velocity.y)
	Input.action_release("asas")
	var piso: Node3D = load("res://scenes/plataformas/plataforma_fixa.tscn").instantiate()
	jogo.add_child(piso)
	piso.global_position = Vector3(icaro.position.x, icaro.position.y - 1.0, 0.0)
	await _esperar(func() -> bool: return icaro.cargas.tem_dash(), 3.0)
	confere(icaro.cargas.tem_dash() and icaro.cargas.tem_asas(), "pousar recarrega o dash e as asas")
	# Aperto caindo, a menos de 0,55 m do chão: o raio prevê o pouso e o aperto vira pulo guardado.
	await create_timer(0.1).timeout
	icaro.global_position.y = piso.global_position.y + 2.0
	icaro.velocity.y = 0.0
	await _esperar(func() -> bool: return not icaro.is_on_floor() and icaro.global_position.y - piso.global_position.y < 0.55, 2.0)
	var vy_no_aperto: float = icaro.velocity.y
	await _apertar("asas")
	await _esperar(func() -> bool: return icaro.velocity.y > Ajustes.VELOCIDADE_DO_SALTO * 0.8, 0.4)
	confere(icaro.velocity.y > Ajustes.VELOCIDADE_DO_SALTO * 0.8 and icaro.cargas.tem_asas(),
		"o aperto logo antes de pousar (caindo a %.1f m/s) vira pulo guardado, sem gastar as asas (%.1f m/s)" % [vy_no_aperto, icaro.velocity.y])
	await _esperar(func() -> bool: return icaro.is_on_floor(), 3.0)
	piso.queue_free()
	icaro.position.x = 0.0

	# Na altura da saída da flecha: saindo dos pés, ela começaria dentro do piso e pararia ali (G-029).
	var inimigo := _novo_inimigo(jogo, icaro.global_position + Vector3(4.0, 1.1, 0.0))
	var flecha: Node3D = load("res://scenes/flecha/flecha.tscn").instantiate()
	jogo.add_child(flecha)
	flecha.lancar(icaro.global_position + Vector3(0.0, 1.1, 0.0), Vector3.RIGHT)
	await create_timer(0.5).timeout
	confere(not is_instance_valid(inimigo), "a flecha mata o inimigo atingido")

	# Os inimigos que o jogo sorteou podem atingir Ícaro antes da etapa e deixá-lo invulnerável;
	# o teste tira esses inimigos e espera a invulnerabilidade acabar.
	_tirar_inimigos_sorteados(jogo)
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
	var penas_antes: int = partida.penas.atual()
	inimigo = _novo_inimigo(jogo, icaro.global_position + Vector3(0.0, 0.8, 0.0))
	await _esperar(func() -> bool: return icaro.contato.invulneravel())
	var tirou: bool = partida.penas.atual() == penas_antes - 1
	confere(tirou, "inimigo que encosta arranca uma pena")
	if not tirou:
		print("        estado: inimigo vivo %s, distância %.2f m, velocidade de Ícaro %s, invulnerável %s, partida em andamento %s, time_scale %.2f, penas %d → %d"
			% [is_instance_valid(inimigo), icaro.global_position.distance_to(inimigo.global_position) if is_instance_valid(inimigo) else -1.0,
			icaro.velocity, icaro.contato.invulneravel(), partida.em_andamento, Engine.time_scale, penas_antes, partida.penas.atual()])
	confere(icaro.contato.invulneravel(), "depois do dano Ícaro fica invulnerável")
	inimigo.queue_free()

	# Dano logo acima de uma plataforma: o empurrão tem de levar Ícaro para baixo dela (G-018).
	await create_timer(Ajustes.TEMPO_INVULNERAVEL + 0.2).timeout
	_tirar_inimigos_sorteados(jogo)
	var chao: Node3D = load("res://scenes/plataformas/plataforma_fixa.tscn").instantiate()
	jogo.add_child(chao)
	var altura_do_dano: float = icaro.position.y
	chao.global_position = Vector3(icaro.position.x, altura_do_dano - 0.3, 0.0)
	icaro.inimigo_encostou()
	var mais_baixo := altura_do_dano
	var fim_da_queda := Time.get_ticks_msec() + 600
	while Time.get_ticks_msec() < fim_da_queda:
		await physics_frame
		mais_baixo = minf(mais_baixo, icaro.position.y)
	confere(mais_baixo < altura_do_dano - 1.0, "o empurrão leva Ícaro para baixo da plataforma (%.1f m)" % (altura_do_dano - mais_baixo))
	chao.queue_free()

	await create_timer(Ajustes.TEMPO_INVULNERAVEL + 0.2).timeout
	_tirar_inimigos_sorteados(jogo)
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
	partida.poderes.ativar(Poderes.Tipo.ESCUDO)
	penas_antes = partida.penas.atual()
	inimigo = _novo_inimigo(jogo, icaro.global_position + Vector3(0.0, 0.8, 0.0))
	await _esperar(func() -> bool: return partida.poderes.ativo() != Poderes.Tipo.ESCUDO)
	confere(partida.poderes.ativo() == Poderes.Tipo.NENHUM, "o escudo some ao ser usado")
	confere(partida.penas.atual() == penas_antes, "o escudo absorve o inimigo, sem perder pena")
	confere(not icaro.contato.invulneravel(), "o escudo não deixa Ícaro piscando")
	var seguir := func() -> bool:
		inimigo.global_position = icaro.global_position + Vector3(0.0, 0.8, 0.0)
		return false
	await _esperar(seguir, 0.5)
	confere(partida.penas.atual() == penas_antes, "o inimigo absorvido não causa dano enquanto continua encostado")
	inimigo.queue_free()

	var pena: Node3D = load("res://scenes/itens/pena_solta.tscn").instantiate()
	jogo.add_child(pena)
	penas_antes = partida.penas.atual()
	pena.global_position = icaro.global_position + Vector3(0.0, 0.8, 0.0)
	await _esperar(func() -> bool: return partida.penas.atual() > penas_antes)
	confere(partida.penas.atual() == penas_antes + 1, "a pena solta repõe uma pena (%d → %d)" % [penas_antes, partida.penas.atual()])
	await process_frame
	confere(jogo.get_node("Hud/Margem/Linhas/Vida/Penas") != null, "o HUD mostra as penas")

	# Baú: dá uma engenhoca no Q; o escudo de bronze é cobertura portátil e recarrega.
	var bau: Node3D = load("res://scenes/itens/bau.tscn").instantiate()
	jogo.add_child(bau)
	bau.global_position = icaro.global_position
	await _esperar(func() -> bool: return partida.engenhocas.no_espaco(0) != Engenhocas.Tipo.NENHUMA)
	confere(partida.engenhocas.no_espaco(0) != Engenhocas.Tipo.NENHUMA, "o baú dá uma engenhoca no Q")
	bau.queue_free()
	partida.engenhocas = Engenhocas.new(Ajustes.RECARGA_DAS_ENGENHOCAS)
	partida.engenhocas.receber(Engenhocas.Tipo.ESCUDO_DE_BRONZE)
	partida.engenhocas.receber(Engenhocas.Tipo.GANCHO)
	confere(get_first_node_in_group("luz_e_sombra") == null and jogo.get_node_or_null("LuzESombra") == null,
		"na subida não existe Luz e Sombra: sem o nó, sem olhar do Sol, sem faixas (G-030)")
	await _apertar("engenhoca_q")
	confere(icaro.get_node_or_null("EscudoDeBronze") != null, "Q ergue o escudo de bronze")
	await physics_frame
	confere(Cobertura.no_caminho(icaro.centro() + Vector3(0.0, 10.0, 0.0), icaro.centro(), [icaro.get_node("EscudoDeBronze/Cobertura").caixa()]),
		"o escudo de bronze é cobertura sobre Ícaro (o que cai reto de cima não passa)")
	confere(not partida.engenhocas.pronta(0), "o escudo fica recarregando")
	await _esperar(func() -> bool: return icaro.get_node_or_null("EscudoDeBronze") == null, Ajustes.DURACAO_DO_ESCUDO_DE_BRONZE + 0.5)
	confere(icaro.get_node_or_null("EscudoDeBronze") == null, "o escudo some depois de %d s" % Ajustes.DURACAO_DO_ESCUDO_DE_BRONZE)
	var acima: Node3D = load("res://scenes/plataformas/plataforma_fixa.tscn").instantiate()
	jogo.add_child(acima)
	acima.global_position = icaro.global_position + Vector3(0.0, 5.0, 0.0)
	await physics_frame
	var mira: Vector2 = jogo.get_node("Camera").unproject_position(acima.global_position + Vector3(0, 1, 0))
	root.warp_mouse(mira)
	Input.warp_mouse(mira)
	await process_frame
	await _apertar("engenhoca_e")
	await create_timer(Ajustes.TEMPO_DO_GANCHO + 0.1).timeout
	confere(absf(icaro.global_position.y - acima.global_position.y) < 1.5 and not partida.engenhocas.pronta(1),
		"E lança o gancho na plataforma acima (Ícaro em %.1f, plataforma em %.1f)" % [icaro.global_position.y, acima.global_position.y])
	acima.queue_free()

	# Guarda de Minos: à vista mira (anunciado) e atira; com cobertura no caminho não vê; a flecha de Ícaro o mata.
	_tirar_inimigos_sorteados(jogo)
	var guarda: Node3D = load("res://scenes/inimigos/guarda.tscn").instantiate()
	jogo.add_child(guarda)
	var abrigo: Node3D = load("res://scenes/plataformas/plataforma_fixa.tscn").instantiate()
	jogo.add_child(abrigo)
	icaro.set_physics_process(false)
	icaro.velocity = Vector3.ZERO
	guarda.global_position = icaro.global_position + Vector3(6.0, 0.0, 0.0)
	# Uma plataforma no meio do caminho, na altura dos olhos: o topo dela fica 0,15 m acima da linha.
	abrigo.global_position = icaro.global_position + Vector3(3.0, 1.4, 0.0)
	await physics_frame
	await physics_frame
	confere(not guarda.enxerga(), "com uma plataforma no caminho, o guarda não enxerga Ícaro")
	abrigo.queue_free()
	await physics_frame
	await _esperar(func() -> bool: return guarda.estado == guarda.Estado.MIRANDO, 1.0)
	confere(guarda.estado == guarda.Estado.MIRANDO and guarda.get_node("Mira").visible, "à vista, sem depender de luz, o guarda mira e a mira aparece antes do disparo")
	var pontas_da_mira: Array = guarda.get_node("Mira").pontas()
	var olho_do_guarda: Vector3 = guarda.global_position + guarda.OLHO
	confere((pontas_da_mira[0] as Vector3).distance_to(olho_do_guarda) < 0.05 and (pontas_da_mira[1] as Vector3).distance_to(guarda._para_onde_atirar(olho_do_guarda)) < 0.05,
		"a linha do aviso vai do guarda até onde a flecha vai (G-032)")
	await _esperar(func() -> bool: return _contar(jogo, "res://scripts/inimigos/flecha_inimiga.gd") > 0, Ajustes.TEMPO_DE_MIRA + 0.5)
	confere(_contar(jogo, "res://scripts/inimigos/flecha_inimiga.gd") > 0, "depois da mira, o guarda atira")
	icaro.set_physics_process(true)
	var no_guarda: Node3D = load("res://scenes/flecha/flecha.tscn").instantiate()
	jogo.add_child(no_guarda)
	no_guarda.lancar(guarda.global_position + Vector3(-2.0, 0.9, 0.0), Vector3.RIGHT)
	await create_timer(0.4).timeout
	confere(is_instance_valid(guarda) and guarda.vida.restante() == 1, "a primeira flecha de Ícaro fere o guarda")
	var de_novo: Node3D = load("res://scenes/flecha/flecha.tscn").instantiate()
	jogo.add_child(de_novo)
	de_novo.lancar(guarda.global_position + Vector3(-2.0, 0.9, 0.0), Vector3.RIGHT)
	await create_timer(0.4).timeout
	confere(not is_instance_valid(guarda), "a segunda derruba o guarda")

	# Guarda com escudo (G-027): bloqueia a flecha de frente; por trás, aguenta 3, com barrinha.
	_tirar_inimigos_sorteados(jogo)
	var blindado: Node3D = load("res://scenes/inimigos/guarda.tscn").instantiate()
	blindado.com_escudo = true
	jogo.add_child(blindado)
	# na tela (a dica só vem com o guarda à vista): aqui Ícaro pode estar bem abaixo da câmera
	var camera_perto_do_guarda: Camera3D = jogo.get_node("Camera")
	# 2026-11-28 (intermitência diagnosticada): o nível é sorteado e, em ~10% dos lugares, uma plataforma
	# fica no caminho da flecha até o escudo; a flecha para no sólido (G-029) e a etapa falhava sem ferir
	# o guarda. O guarda vai para um lugar perto com o caminho livre.
	blindado.global_position = _com_caminho_livre(jogo, Vector3(icaro.global_position.x + 5.0,
		camera_perto_do_guarda.global_position.y - Ajustes.CAMERA_ACIMA_DE_ICARO, 0.0), Vector3(-2.5, 0.9, 0.0))
	await physics_frame
	await physics_frame
	confere(blindado.get_node("Barra").visible and blindado.get_node("Escudo").visible, "o guarda com escudo mostra o escudo e a barrinha de vida")
	# 2026-11-26 (decisão 3): o ícone sobre a cabeça e a dica do primeiro guarda com escudo, uma vez por save
	confere(blindado.get_node("IconeDoEscudo").visible, "o guarda com escudo tem o ícone de escudo sobre a cabeça")
	var dica: Node = jogo.get_node("Hud/Tutorial")
	await _esperar(func() -> bool: return dica.licao_atual == "escudo", 2.0)
	confere(dica.licao_atual == "escudo" and not paused, "o primeiro guarda com escudo mostra a dica do escudo, sem pausar o jogo")
	confere(not load("res://scripts/logica/tutorial.gd").ler(ARQUIVO_DO_TUTORIAL).precisa_ensinar("escudo"),
		"a dica do escudo fica guardada no save assim que aparece")
	await create_timer(1.0).timeout   # o guarda com escudo gira devagar até ficar de frente para Ícaro
	var no_escudo := _flecha_de_icaro(jogo, blindado.global_position + Vector3(-2.5, 0.9, 0.0), Vector3.RIGHT)
	await create_timer(0.2).timeout
	confere(blindado.vida.restante() == 3 and is_instance_valid(no_escudo) and no_escudo._direcao.x < 0.0 and no_escudo._direcao.y > 0.0,
		"a flecha de frente bate no escudo, não fere e quica de volta, subindo")
	await create_timer(Ajustes.TEMPO_DO_QUIQUE + 0.2).timeout
	confere(not is_instance_valid(no_escudo) and blindado.vida.restante() == 3, "a flecha quicada some sem ferir ninguém")
	blindado.atingido(Vector3.LEFT)    # por trás
	confere(is_instance_valid(blindado) and blindado.vida.restante() == 2 and blindado.get_node("Barra/Cheio").scale.x < 0.7,
		"por trás, a flecha tira vida e a barrinha diminui")
	await physics_frame
	confere(not blindado.get_node("Visual").visible or blindado._piscando > 0.0, "o guarda pisca com a flechada")
	blindado.atingido(Vector3.LEFT)
	blindado.atingido(Vector3.LEFT)
	await physics_frame
	confere(not is_instance_valid(blindado), "a terceira flecha por trás derruba o guarda com escudo")
	await _esperar(func() -> bool: return dica.licao_atual != "escudo", Ajustes.TEMPO_DA_DICA_NA_HORA + 1.0)
	var outro: Node3D = load("res://scenes/inimigos/guarda.tscn").instantiate()
	outro.com_escudo = true
	jogo.add_child(outro)
	outro.global_position = Vector3(icaro.global_position.x + 5.0, camera_perto_do_guarda.global_position.y - Ajustes.CAMERA_ACIMA_DE_ICARO, 0.0)
	await create_timer(1.0).timeout
	confere(dica.licao_atual != "escudo" and not "escudo" in dica._fila, "o segundo guarda com escudo não repete a dica")
	outro.queue_free()
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
	partida.repor_pena()

	# Altar: 3 bênçãos diferentes, o jogo pausa, a tecla 1 escolhe a primeira.
	var altar: Node3D = load("res://scenes/itens/altar.tscn").instantiate()
	jogo.add_child(altar)
	altar.global_position = icaro.global_position
	var escolha: Node = jogo.get_node("EscolhaDeBencao")
	await _esperar(func() -> bool: return escolha.esta_aberta())
	confere(escolha.esta_aberta() and paused, "o altar abre a escolha de bênção e pausa o jogo")
	confere(escolha._oferta.size() == 3, "o altar oferece 3 bênçãos")
	var primeira: int = escolha._oferta[0]
	var tecla := InputEventKey.new()
	tecla.physical_keycode = KEY_1
	tecla.pressed = true
	Input.parse_input_event(tecla)
	await process_frame
	await process_frame
	confere(not paused and partida.bencaos.tem(primeira), "a tecla 1 escolhe a primeira bênção e o jogo continua")
	altar.queue_free()
	for deus in Bencaos.Deus.values():
		jogo.aplicar_bencao(deus)
	confere(partida.bloqueios_de_atena >= 1, "Atena guarda um bloqueio para o olhar do Sol do chefe")
	var flechas_antes := _contar(jogo, "res://scripts/flecha/flecha.gd")
	icaro._atirar()
	confere(_contar(jogo, "res://scripts/flecha/flecha.gd") == flechas_antes + 2, "Ártemis: duas flechas por tiro")
	_tirar_inimigos_sorteados(jogo)
	var alvo := _novo_inimigo(jogo, icaro.global_position + Vector3(4.0, 0.8, 0.0))
	var vizinho := _novo_inimigo(jogo, icaro.global_position + Vector3(8.0, 3.0, 0.0))
	var de_zeus: Node3D = load("res://scenes/flecha/flecha.tscn").instantiate()
	jogo.add_child(de_zeus)
	de_zeus.lancar(icaro.global_position + Vector3(1.0, 0.8, 0.0), Vector3.RIGHT)
	await create_timer(0.5).timeout
	confere(not is_instance_valid(alvo) and not is_instance_valid(vizinho), "Zeus: o raio pula para o inimigo vizinho")
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
	icaro.luz_acertou()
	confere(_contar(jogo, "res://scripts/cenario/nuvem_de_sombra.gd") > 0, "Poseidon: o golpe chama uma nuvem (cobertura)")
	partida.repor_pena()

	await _fases_altas(jogo, icaro, partida)
	await _reliquias_e_eventos(jogo, icaro, partida)
	await _combate(jogo, icaro, partida)

	# Menu de teste (F1, só em build de debug): abre pausando, dá engenhoca, repõe penas, força o olhar.
	var menu: Node = jogo.get_node_or_null("MenuDeTeste")
	confere(menu != null and OS.is_debug_build(), "o menu de teste existe na build de debug")
	var f1 := InputEventKey.new()
	f1.physical_keycode = KEY_F1
	f1.pressed = true
	Input.parse_input_event(f1)
	await process_frame
	await process_frame
	confere(menu.aberto() and paused, "F1 abre o menu de teste e pausa")
	partida.engenhocas = Engenhocas.new(Ajustes.RECARGA_DAS_ENGENHOCAS)
	menu.dar_engenhoca(Engenhocas.Tipo.GANCHO)
	partida.penas.arrancar()
	menu.repor_penas()
	confere(partida.engenhocas.no_espaco(0) == Engenhocas.Tipo.GANCHO and partida.penas.atual() == Ajustes.PENAS_NO_COMECO,
		"o menu dá engenhoca e repõe as penas")
	# G-028: relíquias, loja, eventos e elite pelo F1.
	menu.definir_reliquias(true)
	confere(partida.reliquias.quantas() == 3, "o F1 dá as 3 relíquias")
	menu.definir_reliquias(false)
	confere(partida.reliquias.quantas() == 0, "o F1 zera as relíquias")
	var elite_do_menu: Node3D = menu.criar_elite("grifo")
	confere(not menu.aberto() and elite_do_menu.elite and elite_do_menu.tipo == "grifo", "o F1 cria um grifo de elite")
	elite_do_menu.queue_free()
	menu.alternar()
	menu.chamar_evento("ventania")
	await physics_frame
	var ventanias := get_nodes_in_group("se_apaga_sozinho")
	confere(not ventanias.is_empty() and ventanias[0].estado == "aviso", "o F1 chama a ventania")
	for no in ventanias:
		no.queue_free()
	menu.alternar()
	menu.abrir_loja()
	var loja_do_menu: Node = get_first_node_in_group("loja_na_tela")
	confere(loja_do_menu.aberta() and paused, "o F1 abre a loja de Hermes")
	loja_do_menu.fechar()
	menu.alternar()
	# F1 ampliado (G-027): invencível, altura e FPS, fim da fase e galeria de sons.
	menu.alternar_invencivel()
	var penas_antes_do_golpe: int = partida.penas.atual()
	icaro.luz_acertou()
	confere(partida.penas.atual() == penas_antes_do_golpe, "invencível, o golpe não tira pena")
	menu.alternar_invencivel()
	menu.alternar_medidas()
	await process_frame
	await process_frame   # o rótulo se atualiza no _process do menu
	confere(menu._medidas.visible and menu._medidas.text.contains(" m · ") and menu._medidas.text.ends_with("FPS"), "o F1 mostra a altura e o FPS (%s)" % menu._medidas.text)
	menu.alternar_medidas()
	menu.abrir_galeria()
	await process_frame
	var galeria: Node = menu._galeria
	var sons: Node = root.get_node("Sons")
	var com_candidatos := 0
	for acao in sons.NOMES:
		if sons.catalogo.candidatos(acao).size() >= 2:
			com_candidatos += 1
	confere(galeria != null and galeria._linhas.get_child_count() == sons.NOMES.size(), "o F1 abre a galeria de sons, com uma linha por ação")
	confere(com_candidatos * 2 > sons.NOMES.size(), "a maioria das ações tem pelo menos 2 candidatos (%d de %d)" % [com_candidatos, sons.NOMES.size()])
	var segundo: String = sons.catalogo.candidatos("pulo")[1]
	sons.escolher("pulo", segundo)
	confere(sons.catalogo.arquivo_de("pulo") == segundo and CatalogoDeSons.new({"pulo": sons.catalogo.candidatos("pulo")}).arquivo_de("pulo") != segundo,
		"escolher na galeria troca o som que toca")
	var lido := CatalogoDeSons.new({"pulo": sons.catalogo.candidatos("pulo")})
	lido.ler_escolhas(ARQUIVO_DAS_ESCOLHAS)
	confere(lido.arquivo_de("pulo") == segundo, "a escolha fica salva no arquivo")
	galeria.fechar()
	await process_frame
	confere(menu.aberto() and menu._galeria == null, "fechar a galeria volta ao menu de teste")
	var altura_antes: float = icaro.global_position.y
	menu.ir_para_o_fim_da_fase()
	await physics_frame
	confere(not menu.aberto() and icaro.global_position.y > altura_antes + 10.0, "o F1 pula para o fim da fase (%.0f m → %.0f m)" % [altura_antes, icaro.global_position.y])
	f1 = InputEventKey.new()
	f1.physical_keycode = KEY_F1
	f1.pressed = true
	Input.parse_input_event(f1)
	await process_frame
	await process_frame
	confere(menu._botao_da_sombra == null, "na subida o F1 não tem o botão do teste de sombra (G-030)")
	menu.alternar()
	partida.repor_pena()

	# Pausa (G-027): ESC pausa e abre o menu; o volume muda e fica guardado; ESC de novo continua.
	var pausa: Node = jogo.get_node("MenuDePausa")
	await _tecla(KEY_ESCAPE)
	confere(pausa.aberto() and paused, "ESC pausa o jogo e abre o menu de pausa")
	pausa._efeitos.value = 0.4
	confere(absf(Opcoes.ler(ARQUIVO_DAS_OPCOES).efeitos - 0.4) < 0.01 and AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Efeitos")) < -7.0,
		"o volume dos efeitos muda e fica guardado")
	pausa.abrir_como_jogar()
	await process_frame
	confere(is_instance_valid(pausa._como_jogar) and paused, "a pausa abre \"Como jogar\" por cima, com o jogo parado")
	await _tecla(KEY_ESCAPE)
	await process_frame
	confere(not is_instance_valid(pausa._como_jogar) and pausa.aberto(), "ESC fecha \"Como jogar\" e volta à pausa")
	await _tecla(KEY_ESCAPE)
	confere(not pausa.aberto() and not paused, "ESC de novo continua")
	# Pulo automático (decisão K): ligado, Ícaro pula sozinho ao pousar; desligado, fica parado
	var sons_: Node = root.get_node("Sons")
	await _esperar(func() -> bool: return icaro.is_on_floor(), 3.0)
	sons_.definir_jogo("normal", true)
	var altura_no_chao: float = icaro.global_position.y
	await _esperar(func() -> bool: return icaro.global_position.y > altura_no_chao + 1.0, 1.5)
	confere(icaro.global_position.y > altura_no_chao + 1.0 and Opcoes.ler(ARQUIVO_DAS_OPCOES).pulo_automatico,
		"com o pulo automático ligado, Ícaro pula sozinho (e a opção fica guardada)")
	sons_.definir_jogo("normal", false)
	await _esperar(func() -> bool: return icaro.is_on_floor(), 4.0)
	await create_timer(0.6).timeout
	confere(icaro.is_on_floor(), "desligado, Ícaro volta a ficar parado no chão")

	var item: Node3D = load("res://scenes/itens/item_de_poder.tscn").instantiate()
	item.tipo = Poderes.Tipo.PULO_ALTO
	jogo.add_child(item)
	item.global_position = icaro.global_position + Vector3(0.0, 0.8, 0.0)
	await _esperar(func() -> bool: return partida.poderes.ativo() == Poderes.Tipo.PULO_ALTO)
	confere(partida.poderes.ativo() == Poderes.Tipo.PULO_ALTO, "pegar o item ativa o poder")
	await process_frame
	await process_frame
	confere(jogo.get_node("Hud/Margem/Linhas/Poder").text.begins_with("Pulo alto"), "o HUD mostra o poder ativo")

	var instavel: Node3D = load("res://scenes/plataformas/plataforma_instavel.tscn").instantiate()
	jogo.add_child(instavel)
	instavel.ao_ser_pisada()
	await create_timer(Ajustes.TEMPO_PARA_QUEBRAR + 1.0).timeout
	confere(not is_instance_valid(instavel), "a plataforma instável quebra depois de pisada")

	partida.placar.registrar_altura(Ajustes.ALTURA_DO_CEU * 0.3)
	await physics_frame
	await physics_frame
	# G-031: um fundo só, que muda com a altura da câmera (antes, um por fase, com fade na troca).
	var ceu: ShaderMaterial = jogo.get_node("Fundo/Ceu").material
	var camera_do_jogo: Node3D = jogo.get_node("Camera")
	confere(absf(float(ceu.get_shader_parameter("subida")) - maxf(0.0, camera_do_jogo.position.y - Ajustes.CAMERA_ACIMA_DE_ICARO)) < 0.5,
		"o céu do fundo acompanha a altura da câmera (%.0f m)" % camera_do_jogo.position.y)
	confere(get_first_node_in_group("icaro") != null and jogo.get_node_or_null("CenarioDeFundo") != null, "o cenário de fundo em 3D existe e é só enfeite")

	# Com o reinício desligado, Ícaro pode estar caindo há tempo e muito rápido: zera a
	# velocidade para o primeiro quadro depois do teleporte não descer abaixo do céu.
	icaro.velocity = Vector3.ZERO
	icaro.position.y = Ajustes.ALTURA_DO_CEU + 5.0
	var chegou := await _esperar_cena("BatalhaDoSol")
	confere(chegou, "chegar ao céu leva à batalha do chefe Sol")
	if not chegou:
		print("        estado: altura registrada %.1f m, Ícaro em y = %.1f, partida em andamento: %s, cena: %s"
			% [partida.placar.altura_maxima(), icaro.position.y if is_instance_valid(icaro) else -1.0,
			partida.em_andamento, current_scene.name])
	await _batalha_ate_o_final_verdadeiro()
	# 2026-11-17 (item 11): o final é uma cutscene 2D em quadros; desde 2026-11-27 (decisão 8), depois
	# dos quadros vêm o cartão da pontuação e os créditos do grupo, no meio da tela
	var final := current_scene
	confere(final.name == "CutsceneFinal" and final.find_children("*", "Node3D", true, false).is_empty() \
		and final.quantos_quadros() == Ajustes.TEMPOS_DO_FINAL_DO_MITO.size() and final.get_node_or_null("Animacao") is AnimationPlayer,
		"o final verdadeiro é uma cutscene 2D em %d quadros, sem o modelo 3D de Ícaro" % Ajustes.TEMPOS_DO_FINAL_DO_MITO.size())
	_ilustrada(final, "o final do mito")
	if Ajustes.MUSICA:
		confere(root.get_node("Sons").musica_tocando() == "trilha_finais" and root.get_node("Sons").catalogo.candidatos("trilha_finais").size() == 1
			and root.get_node("Sons").catalogo.arquivo_de("trilha_finais") == "1_opengameart_ending_scene_orquestral.ogg",
			"o final toca a trilha de encerramento, \"Ending Scene\" (a única que ficou, 2026-12-02), não a tema")
	await create_timer(1.0).timeout
	Input.action_press("ui_accept")   # segurar para pular: vai aos créditos
	await create_timer(QuadrosNarrados.TEMPO_PARA_PULAR + 0.4).timeout
	Input.action_release("ui_accept")
	confere(final.etapa == "pontuacao" and not final.get_node("Tela/Voltar").visible, "segurar durante os quadros do final pula ao cartão da pontuação")
	await create_timer(1.6).timeout
	confere(Engine.time_scale == 1.0, "nenhuma câmera lenta fica para trás")
	var score_final: int = partida.placar.score()
	var cartao: Control = final.get_node("Tela/Cartao")
	confere(cartao.modulate.a > 0.9 and final.get_node("Palco").modulate.a < 0.05 and cartao.find_child("Score", true, false).text.ends_with(str(score_final)),
		"o cartão da pontuação vem sozinho, antes dos créditos, com a ilustração já apagada (score %d)" % score_final)
	confere(ArquivoDeRecorde.ler(ARQUIVO_DE_RECORDE).melhor_score == score_final, "o recorde foi salvo no arquivo")
	await create_timer(Ajustes.TEMPO_DO_CARTAO_DA_PONTUACAO).timeout
	var creditos := _texto_de(final.get_node("Tela/Creditos"))
	confere(final.etapa == "creditos" and final.get_node("Tela/Creditos").modulate.a > 0.9 and cartao.modulate.a < 0.05,
		"depois do cartão vêm os créditos, no lugar dele")
	confere("Danilo Firme" in creditos and "Gabriela Caproni" in creditos and "Ícaro modelado por Guilherme Falcucci" in creditos
		and CreditosDoJogo.LINHA_FINAL in creditos and not "Kenney" in creditos and not "CC-BY" in creditos,
		"os créditos mostram só o grupo, pela divisão de áreas, e apontam o repositório (decisão 8)")
	final._mostrar_voltar()
	final.get_node("Tela/Voltar").pressed.emit()
	confere(await _esperar_cena("TelaInicial"), "\"Voltar ao início\" leva à tela inicial")
	await _oficina_e_conquistas()

	current_scene.get_node("Centro/Linhas/Jogar").pressed.emit()
	confere(await _esperar_cena("Jogo"), "jogar de novo")
	var primeira_partida := current_scene
	var primeiro_placar: RefCounted = partida.placar
	await create_timer(0.5).timeout
	current_scene.reiniciar_ao_cair = true
	var icaro_novo: Node3D = current_scene.get_node("Icaro")
	await create_timer(1.5).timeout  # algumas plataformas pisadas: há uma "última segura"
	icaro_novo.position.y = current_scene.get_node("Camera").borda_de_baixo() - 5.0
	await _esperar(func() -> bool: return not icaro_novo.sendo_puxado and partida.fio.carreteis() == 0, Ajustes.TEMPO_DO_FIO + 1.0)
	await create_timer(0.3).timeout
	confere(current_scene == primeira_partida and partida.fio.carreteis() == 0, "o fio de Ariadne salva da primeira queda e gasta o carretel")
	confere(icaro_novo.position.y > current_scene.get_node("Camera").borda_de_baixo(), "o fio puxa Ícaro de volta para a tela (y %.1f)" % icaro_novo.position.y)
	for i in Ajustes.PENAS_NO_COMECO:
		await _esperar(func() -> bool: return not icaro_novo.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
		icaro_novo.luz_acertou()
	confere(icaro_novo.caido, "sem penas, Ícaro cai")
	icaro_novo.position.y = -40.0
	confere(await _esperar_cena("FimDePartida", 5.0), "cair sem carretel leva à tela de fim de partida")
	var fim := current_scene
	confere("penas douradas" in _texto_de(fim), "a tela de fim de partida mostra as penas douradas ganhas")
	fim.jogar_de_novo.pressed.emit()
	confere(await _esperar_cena("Jogo") and current_scene != primeira_partida, "\"Jogar de novo\" recomeça a partida")
	confere(partida.placar != primeiro_placar, "a partida nova começa com um placar novo")

	confere(current_scene.get_node_or_null("MarcaDeAltura") != null, "a partida nova mostra a marca do recorde")
	await create_timer(0.5).timeout
	confere(Tutorial.ler(ARQUIVO_DO_TUTORIAL).precisa_ensinar("dash") == false, "o que o tutorial ensinou ficou no arquivo")
	# 2026-12-02 (bloco 1 do fechamento): o relato "a abertura não abriu" no .exe de 28/11 era este
	# caminho. A abertura já vista fica no tutorial.cfg, que o editor, o --path e o .exe dividem
	# (%APPDATA%\Godot\app_userdata\Icarus); "Jogar" vai direto ao jogo até "Refazer o tutorial".
	current_scene.get_node("MenuDePausa").abrir()
	current_scene.get_node("MenuDePausa").voltar_ao_menu_inicial()
	await _esperar_cena("TelaInicial")
	current_scene.get_node("Centro/Linhas/Jogar").pressed.emit()
	confere(await _esperar_cena("Jogo", FOLGA_PARA_CARREGAR_A_CENA),
		"com a abertura já vista, \"Jogar\" vai direto ao jogo (o relato de 28/11)")
	await create_timer(0.5).timeout
	current_scene.get_node("MenuDePausa").abrir()
	current_scene.get_node("MenuDePausa").refazer_tutorial()
	await process_frame
	confere(not paused and current_scene.get_node("Hud/Tutorial").licao_atual == "andar" and Tutorial.ler(ARQUIVO_DO_TUTORIAL).precisa_ensinar("dash"),
		"refazer o tutorial (pausa) começa de novo pela lição de andar")
	current_scene.get_node("MenuDePausa").abrir()
	current_scene.get_node("MenuDePausa").voltar_ao_menu_inicial()
	confere(await _esperar_cena("TelaInicial") and not paused, "o menu de pausa volta ao menu inicial")
	current_scene.get_node("Centro/Linhas/Jogar").pressed.emit()
	confere(await _esperar_cena("Abertura"), "depois de refazer o tutorial, a abertura volta")
	current_scene.pular()
	await _esperar_cena("Jogo")
	current_scene.get_node("MenuDeTeste").alternar()
	await process_frame
	var painel_f1: Control = current_scene.get_node("MenuDeTeste")._painel
	confere(Rect2(Vector2.ZERO, painel_f1.get_viewport_rect().size).encloses(painel_f1.get_global_rect()),
		"o F1 cabe inteiro na tela (%s em %s)" % [painel_f1.get_global_rect(), painel_f1.get_viewport_rect().size])
	current_scene.get_node("MenuDeTeste").ir_para_a_fase(2)
	await create_timer(0.2).timeout
	confere(await _esperar_cena("Jogo") and current_scene.get_node("Icaro").global_position.y > 2.0 * Ajustes.PEDACOS_POR_FASE * Pedacos.ALTURA - 1.0,
		"o F1 vai direto para a 3ª fase (y %.0f m)" % current_scene.get_node("Icaro").global_position.y)
	await _final_secreto_pelo_f1()
	await _voo_de_ouro_pelo_caminho_real()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DAS_ESCOLHAS))
	root.get_node("Sons").carregar_candidatos("res://assets/audio/escolha_dos_sons.cfg")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DAS_OPCOES))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DE_RECORDE))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DO_TUTORIAL))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DAS_RELIQUIAS))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DA_OFICINA))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO_DAS_CONQUISTAS))
	_terminar()


## A batalha do Senhor do Sol de ponta a ponta, sem relíquias (decisão E): eclipse, casca, mãos,
## máscara e raio da morte (a coluna protege), coração, ascensão com feixes, alto, supernova e o
## final verdadeiro (a cutscene da queda).
func _batalha_ate_o_final_verdadeiro() -> void:
	var batalha := current_scene
	if batalha == null or batalha.name != "BatalhaDoSol":
		return
	batalha.reiniciar_ao_cair = false
	partida.invencivel = true   # os ataques acertam Ícaro parado; aqui se conferem os atos
	confere(partida.em_andamento and partida.chegou_ao_chefe, "a partida continua na batalha do chefe")
	confere(batalha.get_node_or_null("LuzESombra") != null, "Luz e Sombra existe na batalha do chefe (G-030)")
	var aviso_de_conquista: Node = root.get_node("Telas").aviso_de_conquista
	await _esperar(func() -> bool: return aviso_de_conquista.fila.mostrando() != "", 3.0)
	confere(aviso_de_conquista.fila.mostrando() != "" and aviso_de_conquista.get_child(0).position.y < 200.0
		and ("cara_a_cara" in aviso_de_conquista.mostradas or aviso_de_conquista.fila.na_fila("cara_a_cara")),
		"chegar ao Sol mostra o aviso de conquista no topo da tela, uma de cada vez (G-053; vistas: %s, agora: %s, na fila: %d)" % [
			aviso_de_conquista.mostradas, aviso_de_conquista.fila.mostrando(), aviso_de_conquista.fila.esperando()])
	var senhor: Node3D = batalha.get_node("SenhorDoSol")
	var partes: Dictionary = senhor.partes
	var chefe: RefCounted = batalha.chefe
	var barra: ProgressBar = batalha.get_node("BarraDoSol/Centro/Linhas/Vida")
	confere(partes.has("mao_esq") and partes.has("mao_dir") and partes.has("mascara") and partes.has("coracao"),
		"o Senhor do Sol tem máscara, duas mãos e coração (decisão E)")
	await create_timer(Ajustes.TEMPO_DO_ECLIPSE + 0.3).timeout
	confere(batalha.eclipse >= Ajustes.ESCURIDAO_DO_ECLIPSE - 0.01, "a arena entra em eclipse (o céu escurece)")
	chefe.adiar_ataques(999.0)
	var vida_antes: int = chefe.vida
	partes["coracao"].atingido()
	confere(chefe.vida == vida_antes and chefe.placas() == ChefeSol.PLACAS_DA_CASCA, "a flecha no coração bate na casca e ricocheteia")
	partes["mao_esq"].atingido()
	confere(chefe.vida == vida_antes, "com o olho da palma fechado, a mão não leva dano")
	chefe.abrir("mao_esq")
	partes["mao_esq"].atingido()
	confere(chefe.vida == vida_antes - 1 and is_equal_approx(barra.value, vida_antes - 1),
		"com o olho aberto, a flecha fere a mão e a barra desce (%d → %d)" % [vida_antes, chefe.vida])
	# Ícaro em pé na arena leva um golpe e não atravessa o chão (bloco 2: o chão é firme)
	var icaro: Node3D = batalha.get_node("Icaro")
	partida.invencivel = false
	icaro.inimigo_encostou()
	await create_timer(0.6).timeout
	confere(icaro.global_position.y > -0.5, "um golpe na arena não derruba Ícaro pelo chão (y = %.2f)" % icaro.global_position.y)
	partida.repor_pena()
	partida.invencivel = true
	# parar no meio de um ataque (troca de fase, supernova): nada que foi liberado é desenhado depois
	var ataques_do_sol: Node = batalha.get_node("Ataques")
	for pedido in [["abrir", "mao_dir"], ["lancas", "mascara"], ["raio_da_morte", "mascara"], ["olhos_do_sol", "coracao"], ["feixes", "coracao"]]:
		ataques_do_sol.comecar(pedido[0], pedido[1])
	await create_timer(0.3).timeout
	var erros_antes := _erros.erros.size()
	ataques_do_sol.parar()
	await create_timer(1.0).timeout
	confere(not ataques_do_sol.em_andamento() and _erros.erros.size() == erros_antes,
		"parar no meio dos ataques encerra todos, sem erro (%d erro(s) novo(s))" % (_erros.erros.size() - erros_antes))
	# item 1 de 2026-11-17: nenhum poder do chefe mostra linha no caminho; o aviso é a fonte acesa
	ataques_do_sol.comecar("lancas", "mascara")
	ataques_do_sol.comecar("abrir", "mao_dir")
	ataques_do_sol.comecar("olhos_do_sol", "coracao")
	await create_timer(0.4).timeout
	confere(ataques_do_sol.find_children("*", "RaioDoCeu", true, false).size() > 0
		and ataques_do_sol.find_children("*", "AvisoDeAtaque", true, false).is_empty()
		and batalha.get_node("SenhorDoSol").partes["mao_dir"]._aviso > 0.5,
		"os poderes do chefe avisam na fonte (a mão acende), sem linha ou faixa no caminho")
	await create_timer(Ajustes.TEMPO_DO_AVISO_DA_CHUVA).timeout
	confere(current_scene.find_children("*", "RaioDeLuz", true, false).size() > 0, "e cai como raio de luz")
	ataques_do_sol.parar()
	# as mãos caem: a máscara (o raio da morte; atrás da coluna, a luz não alcança)
	for mao in ["mao_esq", "mao_dir"]:
		while chefe.viva(mao):
			chefe.abrir(mao)
			partes[mao].atingido()
	confere(chefe.fase == ChefeSol.Fase.MASCARA and partes["mao_esq"].caida() and chefe.placas() == ChefeSol.PLACAS_DA_CASCA / 3,
		"as duas mãos caídas: a máscara, e a casca perde placas")
	chefe.adiar_ataques(999.0)
	var coluna := Vector3(batalha.COLUNAS_DA_ARENA[1] + Ajustes.LADO_DO_SOL * 0.6, 0.0, 0.0)
	icaro.velocity = Vector3.ZERO
	icaro.global_position = Vector3(coluna.x + 1.1, 0.3, 0.0)   # atrás da coluna, longe do olho
	partida.invencivel = false
	var penas_antes: int = partida.penas.atual()
	var acertou := [null]
	ataques_do_sol.raio_da_morte_terminou.connect(func(a: bool) -> void: acertou[0] = a, CONNECT_ONE_SHOT)
	ataques_do_sol.comecar("raio_da_morte", "mascara")
	await _esperar(func() -> bool: return acertou[0] != null, Ajustes.AVISO_DO_RAIO_DA_MORTE + Ajustes.VARREDURA_DO_RAIO_DA_MORTE + 1.0)
	confere(acertou[0] == false and partida.penas.atual() == penas_antes, "atrás da coluna, o raio da morte não acerta Ícaro")
	icaro.global_position = Vector3(0.0, 0.3, 0.0)   # no meio, sem sombra
	await create_timer(1.6).timeout
	acertou[0] = null
	ataques_do_sol.raio_da_morte_terminou.connect(func(a: bool) -> void: acertou[0] = a, CONNECT_ONE_SHOT)
	ataques_do_sol.comecar("raio_da_morte", "mascara")
	await _esperar(func() -> bool: return acertou[0] != null, Ajustes.AVISO_DO_RAIO_DA_MORTE + Ajustes.VARREDURA_DO_RAIO_DA_MORTE + 1.0)
	confere(acertou[0] == true and partida.penas.atual() < penas_antes, "no meio da arena, o raio da morte varre e acerta")
	partida.repor_pena()
	partida.invencivel = true
	while chefe.viva("mascara"):
		partes["mascara"].atingido()
	confere(chefe.fase == ChefeSol.Fase.CORACAO and chefe.placas() == 0, "a máscara caída: a casca se parte, o coração")
	chefe.adiar_ataques(999.0)
	vida_antes = chefe.vida
	partes["coracao"].atingido()
	confere(chefe.vida == vida_antes, "o coração fechado não leva dano")
	ataques_do_sol.comecar("olhos_do_sol", "coracao")
	await create_timer(0.5).timeout
	confere(ataques_do_sol._olhos.size() == Ajustes.OLHOS_DO_SOL, "os Olhos do Sol saem e orbitam o coração")
	# o coração até a vida do alto: a ascensão
	while chefe.fase == ChefeSol.Fase.CORACAO:
		chefe.abrir("coracao")
		partes["coracao"].atingido()
	confere(chefe.fase == ChefeSol.Fase.ASCENSAO, "o coração ferido começa a ascensão")
	await create_timer(Ajustes.AVISO_DO_CHAO_SUMINDO + 0.8).timeout
	confere(batalha._chao_da_arena.is_empty(), "o chão da arena some")
	await create_timer(Ajustes.AVISO_DOS_FEIXES + 0.3).timeout
	confere(ataques_do_sol.feixes_acesos(), "os feixes acendem e giram")
	vida_antes = chefe.vida
	partes["coracao"].atingido()
	confere(chefe.vida == vida_antes, "na ascensão nada leva dano")
	icaro.velocity = Vector3.ZERO
	icaro.global_position = Vector3(0.0, batalha.ALTURA_DO_ALTO + 0.4, 0.0)
	batalha.get_node("Camera").position.y = batalha.ALTURA_DO_ALTO + Ajustes.CAMERA_ACIMA_DE_ICARO
	await _esperar(func() -> bool: return chefe.fase == ChefeSol.Fase.ALTO, 3.0)
	confere(chefe.fase == ChefeSol.Fase.ALTO, "pousar no alto começa o golpe final")
	while chefe.fase == ChefeSol.Fase.ALTO:
		partes["coracao"].atingido()
	confere(chefe.fase == ChefeSol.Fase.SUPERNOVA and chefe.vida == 0, "a vida do Sol chega a zero e solta a supernova (decisão 4)")
	partida.invencivel = false
	# decisão 4 de 2026-11-27: sem as relíquias, o golpe final clareia a tela até o branco total
	await create_timer(Ajustes.TEMPO_DA_SUPERNOVA + 0.1 + Ajustes.TEMPO_DO_CLARAO / 2.0).timeout
	var no_meio: Color = telas.cortina()
	confere(no_meio.r > 0.99 and no_meio.g > 0.99 and no_meio.b > 0.99 and no_meio.a > 0.15 and no_meio.a < 0.95,
		"sem as 3 relíquias, a tela vai clareando até o branco (%.2f no meio do clarão)" % no_meio.a)
	# 2026-12-02 (pendência de 28/11): o aviso de "O mito" ficava por cima do branco; agora espera
	var aviso_no_clarao: Node = telas.aviso_de_conquista
	var aviso_no_meio: bool = aviso_no_clarao.na_tela()
	await create_timer(Ajustes.TEMPO_DO_CLARAO / 2.0 + Ajustes.CLARAO_SEGURA / 2.0).timeout
	confere(telas.cortina().a > 0.99 and current_scene.name == "BatalhaDoSol", "o branco total segura um instante (%.2f)" % telas.cortina().a)
	confere(not aviso_no_meio and not aviso_no_clarao.na_tela(),
		"o aviso de conquista espera o branco acabar (no meio do clarão: %s; no branco total: %s)" % [aviso_no_meio, aviso_no_clarao.na_tela()])
	var chegou := await _esperar_cena("CutsceneFinal", 3.0)
	confere(chegou and partida.final == Finais.Final.VERDADEIRO, "sem as 3 relíquias, Ícaro cai: final verdadeiro, a cutscene da queda")
	var animacao_do_mito: AnimationPlayer = current_scene.get_node("Animacao")
	confere(telas.cortina().a < 0.01 and animacao_do_mito.current_animation_position < current_scene.inicio_do_quadro(1),
		"o branco se desfaz sobre o primeiro quadro do mito (%.1f s)" % animacao_do_mito.current_animation_position)
	confere(partida.penas_douradas_da_partida > 0 and Conquistas.ler(ARQUIVO_DAS_CONQUISTAS).tem("o_mito"),
		"o final verdadeiro rende penas douradas (%d) e a conquista \"O mito\"" % partida.penas_douradas_da_partida)
	await _esperar(func() -> bool: return "o_mito" in aviso_no_clarao.mostradas and aviso_no_clarao.na_tela(), 3.0)
	confere("o_mito" in aviso_no_clarao.mostradas and aviso_no_clarao.na_tela(), "depois do branco, o aviso de \"O mito\" aparece")


## Da tela inicial: a Oficina compra uma melhoria e guarda; as Conquistas mostram as ganhas.
func _oficina_e_conquistas() -> void:
	current_scene.get_node("Centro/Linhas/Fora/Oficina").pressed.emit()
	confere(await _esperar_cena("Oficina"), "a tela inicial abre a Oficina de Dédalo")
	var saldo: int = partida.oficina.penas_douradas
	confere(current_scene.comprar("pulo") == Oficina.Resultado.COMPRADA and partida.oficina.penas_douradas < saldo,
		"a Oficina compra uma melhoria com penas douradas (%d → %d)" % [saldo, partida.oficina.penas_douradas])
	confere(Oficina.ler(ARQUIVO_DA_OFICINA).nivel("pulo") == 1, "a melhoria comprada fica guardada no arquivo")
	current_scene._voltar()
	confere(await _esperar_cena("TelaInicial"), "a Oficina volta à tela inicial")
	current_scene.get_node("Centro/Linhas/Fora/Conquistas").pressed.emit()
	confere(await _esperar_cena("Conquistas"), "a tela inicial abre as Conquistas")
	confere(("%d de %d" % [partida.conquistas.quantas(), Conquistas.LISTA.size()]) in _texto_de(current_scene) and partida.conquistas.quantas() >= 2,
		"as Conquistas mostram quantas foram ganhas (%d)" % partida.conquistas.quantas())
	current_scene._voltar()
	await _esperar_cena("TelaInicial")


## O atalho do F1 leva ao chefe com as 3 relíquias (sem mexer no arquivo delas) e ao final secreto.
func _final_secreto_pelo_f1() -> void:
	var menu: Node = current_scene.get_node("MenuDeTeste")
	menu.alternar()
	await process_frame
	menu.ir_ao_chefe(3)
	confere(await _esperar_cena("BatalhaDoSol") and not paused, "o F1 leva direto à batalha do chefe")
	confere(partida.reliquias_no_chefe() == 3 and Reliquias.ler(ARQUIVO_DAS_RELIQUIAS).quantas() == 0,
		"o F1 conta as 3 relíquias sem mexer no arquivo delas")
	var batalha := current_scene
	batalha.reiniciar_ao_cair = false
	partida.invencivel = true
	menu = batalha.get_node("MenuDeTeste")
	menu.alternar()
	await process_frame
	menu.sol_a_um_golpe()
	confere(not paused and batalha.chefe.fase == ChefeSol.Fase.ALTO and batalha.chefe.vida_da("coracao") == 1, "F1: o Sol a um golpe da supernova")
	var coracao: Node = batalha.get_node("SenhorDoSol").partes["coracao"]
	coracao.atingido()
	partida.invencivel = false
	confere(batalha.chefe.vida == 0 and batalha.chefe.fase == ChefeSol.Fase.SUPERNOVA, "a vida do Sol chega a zero: colapso e supernova")
	# Voo de Ouro (decisão 4 de 2026-11-26)
	await _esperar(func() -> bool: return batalha.chefe.fase == ChefeSol.Fase.VOO_DE_OURO, Ajustes.TEMPO_DA_SUPERNOVA + 1.5)
	confere(batalha.chefe.fase == ChefeSol.Fase.VOO_DE_OURO and not partida.penas.acabaram(), "com as 3 relíquias, depois da supernova vem o voo de ouro")
	var icaro_de_ouro: Node3D = batalha.get_node("Icaro")
	await _esperar(func() -> bool: return icaro_de_ouro.tem_asas_de_ouro(), Ajustes.TEMPO_DAS_RELIQUIAS + 1.0)
	var asa: MeshInstance3D = icaro_de_ouro.get_node("Visual").find_child("Asa_Dir", true, false)
	confere(icaro_de_ouro.tem_asas_de_ouro() and icaro_de_ouro.voando and asa.material_override != null,
		"as relíquias giram em volta de Ícaro e viram asas de ouro (as asas do modelo, tingidas); ele voa livre")
	var penas_no_voo: int = partida.penas.atual()
	# decisões 2 e 3 de 2026-11-27: a subida na vertical, a câmera de lado, as asas batendo
	var camera_do_voo: Camera3D = batalha.get_node("Camera")
	var visual_de_ouro: Node3D = icaro_de_ouro.get_node("Visual")
	var camera_no_comeco := camera_do_voo.global_position
	var altura_no_comeco := icaro_de_ouro.global_position.y
	await create_timer(3.0).timeout
	confere(icaro_de_ouro.global_position.y > altura_no_comeco + 8.0 and camera_do_voo.global_position.y > camera_no_comeco.y + 6.0
		and is_equal_approx(camera_do_voo.global_position.z, camera_no_comeco.z) and absf(camera_do_voo.rotation.x) < 0.01,
		"no voo Ícaro sobe sozinho (%.1f m em 3 s) e a câmera, de lado como na escalada, sobe junto" % (icaro_de_ouro.global_position.y - altura_no_comeco))
	confere(absf(angle_difference(visual_de_ouro.rotation.y, PI)) < 0.3, "Ícaro de costas para a câmera, as asas à vista")
	var clipe_do_voo: AnimationPlayer = visual_de_ouro.get_node("Modelo/AnimationPlayer")
	confere(String(clipe_do_voo.current_animation) == "Subindo" and clipe_do_voo.speed_scale > 1.0,
		"as asas batem: o clipe Subindo, mais rápido (%s, %.1fx)" % [clipe_do_voo.current_animation, clipe_do_voo.speed_scale])
	var de_lado := []
	for parte: Node3D in batalha.get_node("SenhorDoSol").partes.values():
		if parte.global_transform.basis.z.normalized().dot(Vector3.BACK) < 0.9:
			de_lado.append(parte.name)
	confere(de_lado.is_empty(), "o Sol, as mãos e o coração (2D) ficam de frente para a câmera de lado (fora: %s)" % [de_lado])
	confere(coracao.global_position.y > camera_do_voo.global_position.y,
		"o coração espera no alto da tela (%.1f m acima do meio)" % (coracao.global_position.y - camera_do_voo.global_position.y))
	var antes_do_d: float = batalha.voo.posicao.x
	Input.action_press("voar_direita")
	await create_timer(0.5).timeout
	Input.action_release("voar_direita")
	confere(batalha.voo.posicao.x > antes_do_d + 2.0, "D voa para a direita (%.1f m)" % (batalha.voo.posicao.x - antes_do_d))
	# a colisão forçada: uma faixa logo acima, com o vão do outro lado da arena
	var vao_longe := -Ajustes.LARGURA_DO_CORREDOR if batalha.voo.posicao.x > 0.0 else Ajustes.LARGURA_DO_CORREDOR
	batalha.voo.ondas.clear()   # só a faixa forçada no caminho (a próxima natural nasce 14 m acima)
	var empurroes_antes: int = batalha.empurroes_no_voo
	var penas_antes: int = partida.penas.atual()
	var antes_da_faixa: float = icaro_de_ouro.global_position.y
	batalha.voo.soltar_onda(batalha.voo.posicao.y + 1.0, vao_longe)
	await _esperar(func() -> bool: return batalha.empurroes_no_voo > empurroes_antes, 1.5)
	await create_timer(0.3).timeout
	confere(batalha.empurroes_no_voo == empurroes_antes + 1 and icaro_de_ouro.global_position.y < antes_da_faixa,
		"a faixa da supernova que bate fora do vão empurra Ícaro para baixo (%.1f m)" % (antes_da_faixa - icaro_de_ouro.global_position.y))
	confere(partida.penas.atual() == penas_antes and partida.penas.atual() == penas_no_voo and not batalha._acabou,
		"e não fere nem mata (penas %d, como no começo do voo)" % partida.penas.atual())
	batalha.voo.posicao.y = batalha.voo.altura - Ajustes.RAIO_DO_TOQUE - 0.05   # chega ao coração
	confere(await _esperar_cena("VooLivre", Ajustes.TEMPO_DO_RESPIRO_ANTES_DO_FINAL + 3.0) and partida.final == Finais.Final.SECRETO,
		"chegar ao coração é o golpe final: cutscene das asas de ouro")
	confere(Conquistas.ler(ARQUIVO_DAS_CONQUISTAS).tem("asas_de_ouro"), "o final secreto dá a conquista \"Asas de ouro\"")
	confere(current_scene.find_children("*", "Node3D", true, false).is_empty() and current_scene.quantos_quadros() == Ajustes.TEMPOS_DO_FINAL_DAS_ASAS.size(),
		"o final secreto é uma cutscene 2D em %d quadros (asas de ouro), sem o modelo 3D" % Ajustes.TEMPOS_DO_FINAL_DAS_ASAS.size())
	_ilustrada(current_scene, "o final das asas de ouro")
	current_scene._mostrar_voltar()   # vai à pontuação
	current_scene._mostrar_voltar()   # e aos créditos
	await create_timer(Ajustes.TROCA_NOS_CREDITOS * 1.6).timeout
	confere(current_scene.etapa == "creditos" and "Guilherme Falcucci" in _texto_de(current_scene.get_node("Tela/Creditos"))
		and current_scene.get_node("Tela/Creditos").modulate.a > 0.9, "os créditos do grupo também no final secreto")
	current_scene._mostrar_voltar()
	current_scene.get_node("Tela/Voltar").pressed.emit()
	confere(await _esperar_cena("TelaInicial"), "depois do voo livre, \"Voltar ao início\" (não há modo jogável depois)")


## Decisão 2 de 2026-11-27: pelo caminho do jogo, sem o F1 e sem relíquias de teste. As 3 relíquias
## guardadas como o pegar da subida guarda (Partida.achar_reliquia), a subida até o céu, a batalha
## fase a fase até a vida zero: vem o voo de ouro, e não a cutscene direto.
func _voo_de_ouro_pelo_caminho_real() -> void:
	current_scene.get_node("Centro/Linhas/Jogar").pressed.emit()
	await _esperar(func() -> bool: return current_scene != null and current_scene.name in ["Jogo", "Abertura"] and not telas.trocando(), 3.0)
	if current_scene.name == "Abertura":
		current_scene.pular()
		await _esperar_cena("Jogo")
	var jogo := current_scene
	jogo.reiniciar_ao_cair = false
	partida.invencivel = true
	for id: String in Reliquias.TODAS:
		partida.achar_reliquia(id)
	confere(partida.reliquias_para_teste == -1 and partida.reliquias_no_chefe() == 3,
		"caminho real: as 3 relíquias achadas na subida contam (sem relíquias de teste)")
	var icaro: Node3D = jogo.get_node("Icaro")
	await create_timer(0.5).timeout
	icaro.velocity = Vector3.ZERO
	icaro.position.y = Ajustes.ALTURA_DO_CEU + 5.0
	confere(await _esperar_cena("BatalhaDoSol"), "caminho real: chegar ao céu leva à batalha")
	var batalha := current_scene
	batalha.reiniciar_ao_cair = false
	partida.invencivel = true
	var chefe: RefCounted = batalha.chefe
	var partes: Dictionary = batalha.get_node("SenhorDoSol").partes
	await create_timer(Ajustes.TEMPO_DO_ECLIPSE + 0.3).timeout
	chefe.adiar_ataques(999.0)
	for mao: String in ["mao_esq", "mao_dir"]:
		while chefe.viva(mao):
			chefe.abrir(mao)
			partes[mao].atingido()
	while chefe.viva("mascara"):
		partes["mascara"].atingido()
	while chefe.fase == ChefeSol.Fase.CORACAO:
		chefe.abrir("coracao")
		partes["coracao"].atingido()
	icaro = batalha.get_node("Icaro")
	await create_timer(0.5).timeout
	icaro.velocity = Vector3.ZERO
	icaro.global_position = Vector3(0.0, batalha.ALTURA_DO_ALTO + 0.4, 0.0)
	batalha.get_node("Camera").position.y = batalha.ALTURA_DO_ALTO + Ajustes.CAMERA_ACIMA_DE_ICARO
	await _esperar(func() -> bool: return chefe.fase == ChefeSol.Fase.ALTO, 3.0)
	while chefe.fase == ChefeSol.Fase.ALTO:
		partes["coracao"].atingido()
	confere(chefe.vida == 0 and chefe.fase == ChefeSol.Fase.SUPERNOVA, "caminho real: a vida do Sol chega a zero e vem a supernova")
	await _esperar(func() -> bool: return chefe.fase != ChefeSol.Fase.SUPERNOVA or current_scene != batalha, Ajustes.TEMPO_DA_SUPERNOVA + 1.5)
	confere(current_scene == batalha and chefe.fase == ChefeSol.Fase.VOO_DE_OURO,
		"caminho real, com as 3 relíquias: depois da supernova vem o voo de ouro (cena %s, fase %s)" % [current_scene.name, ChefeSol.Fase.keys()[chefe.fase]])
	partida.definir_reliquias(false)
	current_scene.get_node("MenuDePausa").abrir()
	current_scene.get_node("MenuDePausa").voltar_ao_menu_inicial()
	await _esperar_cena("TelaInicial")



## Decisão 5 de 2026-11-27: cada quadro mostra a ilustração (com a moldura), e ela cabe inteira na
## tela mesmo no fim da aproximação.
func _ilustrada(cena: Node, nome: String) -> void:
	var palco: Node2D = cena.get_node("Palco")
	var com_imagem := 0
	var maior := 0.0
	for quadro in palco.get_children():
		var ilustracao: Sprite2D = quadro.get_node_or_null("Ilustracao")
		if ilustracao != null:
			com_imagem += 1
			var tamanho: Vector2 = ilustracao.texture.get_size() * ilustracao.scale * Ajustes.APROXIMACAO_DAS_ILUSTRACOES
			tamanho.x += 2.0 * Ajustes.DESLIZE_DAS_ILUSTRACOES * Ajustes.APROXIMACAO_DAS_ILUSTRACOES   # o deslize de lado
			maior = maxf(maior, maxf(tamanho.x / QuadrosNarrados.LARGURA, tamanho.y / QuadrosNarrados.ALTURA))
	confere(com_imagem == cena.quantos_quadros() and maior > 0.85 and maior <= 1.0,
		"%s: os %d quadros mostram a ilustração inteira (no máximo %.0f%% da tela)" % [nome, com_imagem, maior * 100.0])


## Todo o texto dos rótulos dentro de `no`, junto.
func _texto_de(no: Node) -> String:
	var partes := []
	for rotulo in no.find_children("*", "Label", true, false):
		partes.append((rotulo as Label).text)
	return "\n".join(partes)


func _terminar() -> void:
	for erro in _erros.erros:
		print("FALHOU  erro durante as etapas: %s" % erro)
	var ok := _falhas == 0 and _erros.erros.is_empty()
	print("\n%s" % ("fumaça ok" if ok else "%d etapa(s) falharam, %d erro(s) de script" % [_falhas, _erros.erros.size()]))
	quit(0 if ok else 1)


## Põe Ícaro em pé numa plataforma fixa nova, parado, e devolve a plataforma.
func _em_pe(jogo: Node, icaro: Node3D) -> Node3D:
	await _esperar(func() -> bool: return icaro.contato.pode_quicar(), 1.0)   # logo depois de um golpe, atravessa
	var piso: Node3D = load("res://scenes/plataformas/plataforma_fixa.tscn").instantiate()
	jogo.add_child(piso)
	piso.global_position = Vector3(0.0, icaro.global_position.y - 0.6, 0.0)
	icaro.global_position.x = 0.0
	icaro.velocity = Vector3.ZERO
	await _esperar(func() -> bool: return icaro.is_on_floor(), 2.0)
	return piso


## G-028: as plataformas, os obstáculos e os inimigos das fases altas.
func _fases_altas(jogo: Node, icaro: Node3D, partida: Node) -> void:
	_tirar_inimigos_sorteados(jogo)
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
	while partida.repor_pena():
		pass
	# Coluna que desmorona, na largura da Cidade: aguenta Ícaro um instante e cai.
	var coluna: Node3D = load("res://scenes/plataformas/plataforma_desmoronavel.tscn").instantiate()
	coluna.largura = Ajustes.LARGURA_DAS_PLATAFORMAS_POR_FASE[1]
	jogo.add_child(coluna)
	coluna.global_position = icaro.global_position - Vector3(0.0, 0.6, 0.0)
	icaro.velocity = Vector3.ZERO
	await _esperar(func() -> bool: return icaro.is_on_floor(), 2.0)
	confere(is_equal_approx(coluna.get_node("Colisao").shape.size.x, Ajustes.LARGURA_DAS_PLATAFORMAS_POR_FASE[1]) and icaro.is_on_floor(),
		"a coluna que desmorona tem a largura da Cidade e segura Ícaro")
	await create_timer(Ajustes.TEMPO_PARA_DESMORONAR * 0.5).timeout
	confere(is_instance_valid(coluna) and not coluna.get_node("Colisao").disabled, "a coluna ainda segura logo depois de pisada")
	await _esperar(func() -> bool: return not is_instance_valid(coluna) or coluna.get_node("Colisao").disabled, Ajustes.TEMPO_PARA_DESMORONAR + 0.5)
	confere(not is_instance_valid(coluna) or coluna.get_node("Colisao").disabled, "depois de um tempo, a coluna desmorona")
	# Nuvem que some e volta.
	var piso := await _em_pe(jogo, icaro)
	piso.queue_free()
	var nuvem: Node3D = load("res://scenes/plataformas/plataforma_nuvem.tscn").instantiate()
	jogo.add_child(nuvem)
	nuvem.global_position = icaro.global_position - Vector3(0.0, 0.05, 0.0)
	await _esperar(func() -> bool: return icaro.is_on_floor(), 2.0)
	await _esperar(func() -> bool: return nuvem.get_node("Colisao").disabled, Ajustes.TEMPO_DA_NUVEM + 0.5)
	confere(nuvem.get_node("Colisao").disabled and not nuvem.get_node("Cobertura").ligada, "a nuvem pisada some (sem chão e sem cobertura)")
	await _esperar(func() -> bool: return not nuvem.get_node("Colisao").disabled, Ajustes.TEMPO_PARA_A_NUVEM_VOLTAR + 0.5)
	confere(not nuvem.get_node("Colisao").disabled and nuvem.get_node("Cobertura").ligada, "e volta depois de %.0f s" % Ajustes.TEMPO_PARA_A_NUVEM_VOLTAR)
	nuvem.queue_free()
	# Espinhos de bronze: encostar é um golpe.
	piso = await _em_pe(jogo, icaro)
	var penas_antes: int = partida.penas.atual()
	var espinhos: Node3D = load("res://scenes/obstaculos/espinhos.tscn").instantiate()
	jogo.add_child(espinhos)
	espinhos.global_position = icaro.global_position
	await _esperar(func() -> bool: return partida.penas.atual() < penas_antes, 1.0)
	confere(partida.penas.atual() == penas_antes - 1, "encostar nos espinhos de bronze arranca uma pena")
	espinhos.queue_free()
	partida.repor_pena()
	piso.queue_free()
	# Corrente de vento: empurra para cima.
	piso = await _em_pe(jogo, icaro)
	var corrente: Node3D = load("res://scenes/obstaculos/corrente_de_vento.tscn").instantiate()
	jogo.add_child(corrente)
	corrente.global_position = icaro.global_position - Vector3(0.0, 0.5, 0.0)
	piso.queue_free()
	await create_timer(0.4).timeout
	confere(icaro.velocity.y > 2.0, "a corrente de vento empurra Ícaro para cima (%.1f m/s)" % icaro.velocity.y)
	corrente.queue_free()
	# Rajada lateral: anunciada, depois arrasta para o lado quem está na faixa.
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
	piso = await _em_pe(jogo, icaro)
	var rajada: Node3D = load("res://scenes/obstaculos/rajada_lateral.tscn").instantiate()
	rajada.lado = 1.0
	jogo.add_child(rajada)
	rajada.global_position = Vector3(0.0, icaro.global_position.y - 0.5, 0.0)
	rajada.ciclo.forcar()
	await physics_frame
	confere(not rajada.soprando() and rajada.get_node("Riscos").emitting, "a rajada avisa antes (riscos de vento) sem empurrar")
	var x_antes: float = icaro.global_position.x
	await _esperar(func() -> bool: return rajada.soprando(), Ajustes.TEMPO_DO_AVISO_DA_RAJADA + 0.3)
	await create_timer(0.8).timeout
	confere(icaro.global_position.x > x_antes + 0.5, "a rajada arrasta Ícaro para o lado (%.1f m)" % (icaro.global_position.x - x_antes))
	rajada.queue_free()
	piso.queue_free()
	piso = await _em_pe(jogo, icaro)
	await _inimigos_das_fases_altas(jogo, icaro, partida, piso)


func _novo_voador(jogo: Node, tipo: String, posicao: Vector3, elite := false) -> Node3D:
	var voador: Node3D = load("res://scenes/inimigos/%s.tscn" % tipo).instantiate()
	voador.elite = elite
	jogo.add_child(voador)
	voador.global_position = posicao
	return voador


func _flechar(inimigo: Node3D, vezes: int) -> void:
	for i in vezes:
		if is_instance_valid(inimigo):
			inimigo.atingido(Vector3.RIGHT)
	await process_frame   # o inimigo derrubado sai no fim do quadro


func _inimigos_das_fases_altas(jogo: Node, icaro: Node3D, partida: Node, piso: Node3D) -> void:
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
	while partida.repor_pena():
		pass
	# Harpia: avisa (linha vermelha) e mergulha. Desde G-030 não depende de luz: uma plataforma
	# logo acima de Ícaro (o que antes era "na sombra") não a impede de atacar.
	var abrigo: Node3D = load("res://scenes/plataformas/plataforma_fixa.tscn").instantiate()
	jogo.add_child(abrigo)
	abrigo.global_position = icaro.centro() + Vector3(-0.9, 2.0, 0.0)
	var harpia := _novo_voador(jogo, "harpia", icaro.global_position + Vector3(5.0, 2.0, 0.0))
	var penas_antes: int = partida.penas.atual()
	await _esperar(func() -> bool: return harpia.ataque.estado == MiraDoGuarda.Estado.MIRANDO, 1.0)
	await physics_frame
	confere(harpia._linha.visible and not harpia.atacando and partida.penas.atual() == penas_antes,
		"a harpia avisa com a linha vermelha antes de mergulhar, mesmo com uma plataforma logo acima de Ícaro")
	abrigo.queue_free()
	await _esperar(func() -> bool: return harpia._linha.esta_travada() or harpia.atacando, Ajustes.TEMPO_DO_AVISO_DOS_VOADORES + 0.5)
	confere(harpia._linha.esta_travada() and not harpia.atacando,
		"nos últimos instantes do aviso a linha da harpia mostra a trava (bloco 8 do polimento)")
	await _esperar(func() -> bool: return partida.penas.atual() < penas_antes, Ajustes.TEMPO_DO_AVISO_DOS_VOADORES + Ajustes.TEMPO_MAXIMO_DO_MERGULHO + 0.5)
	confere(partida.penas.atual() < penas_antes, "o mergulho da harpia acerta Ícaro parado")
	piso.queue_free()
	piso = await _em_pe(jogo, icaro)   # o golpe empurrou Ícaro para baixo do piso
	var dracmas_antes: int = partida.dracmas
	await _flechar(harpia, 3)
	confere(is_instance_valid(harpia) and harpia.vida.restante() == 1 and harpia._barra.visible, "a harpia aguenta 4 flechas e mostra a barrinha")
	await _flechar(harpia, 1)
	confere(not is_instance_valid(harpia) and partida.dracmas > dracmas_antes, "a 4ª flecha derruba a harpia e dá dracmas (%d)" % (partida.dracmas - dracmas_antes))
	# Elite: borda dourada, aguenta mais, mais dracmas.
	var elite := _novo_voador(jogo, "harpia", icaro.global_position + Vector3(-6.0, 6.0, 0.0), true)
	await physics_frame
	confere(elite.vida.restante() > Ajustes.FLECHAS_POR_INIMIGO["harpia"] and elite._visual.scale.x > 1.05, "a harpia de elite é maior e aguenta mais (%d flechas)" % elite.vida.restante())
	dracmas_antes = partida.dracmas
	await _flechar(elite, elite.vida.restante())
	confere(partida.dracmas - dracmas_antes == TiposDeInimigo.dracmas("harpia", true), "a elite dá mais dracmas (%d)" % (partida.dracmas - dracmas_antes))
	# Grifo: na faixa de altura dele, avisa e investe na horizontal.
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
	partida.repor_pena()
	penas_antes = partida.penas.atual()
	var grifo := _novo_voador(jogo, "grifo", Vector3(-8.0, icaro.global_position.y + 0.2, 0.0))
	await _esperar(func() -> bool: return grifo.ataque.estado == MiraDoGuarda.Estado.MIRANDO, 1.0)
	await physics_frame
	confere(grifo._linha.visible and not grifo.atacando, "o grifo marca a faixa antes de investir")
	var pontas_da_faixa: Array = grifo._linha.pontas()
	confere(absf((pontas_da_faixa[1] as Vector3).x) >= Ajustes.LIMITE_LATERAL - 0.05 and absf((pontas_da_faixa[0] as Vector3).y - (pontas_da_faixa[1] as Vector3).y) < 0.05 and grifo._linha.largura() > 1.0,
		"a faixa do grifo é horizontal, vai até a borda e tem a altura do corpo dele (G-032)")
	await _esperar(func() -> bool: return partida.penas.atual() < penas_antes, Ajustes.TEMPO_DO_AVISO_DO_GRIFO + 2.0)
	confere(partida.penas.atual() < penas_antes, "a investida do grifo acerta Ícaro na faixa")
	piso.queue_free()
	piso = await _em_pe(jogo, icaro)
	await _flechar(grifo, 5)
	confere(not is_instance_valid(grifo), "o grifo cai com 5 flechas")
	# Espírito de fogo: carrega (aviso) e cospe bola de fogo.
	var espirito := _novo_voador(jogo, "espirito_de_fogo", icaro.global_position + Vector3(6.0, 3.0, 0.0))
	await _esperar(func() -> bool: return _contar(jogo, "res://scripts/inimigos/flecha_inimiga.gd") > 0, Ajustes.TEMPO_DO_AVISO_DOS_VOADORES + 1.0)
	confere(_contar(jogo, "res://scripts/inimigos/flecha_inimiga.gd") > 0, "o espírito de fogo cospe uma bola de fogo depois do aviso")
	await _flechar(espirito, 3)
	confere(not is_instance_valid(espirito), "o espírito de fogo cai com 3 flechas")
	# Fênix: 5 flechas, vira brasa e renasce uma vez com 3.
	var fenix := _novo_voador(jogo, "fenix", icaro.global_position + Vector3(-7.0, 7.0, 0.0))
	await physics_frame
	await _flechar(fenix, 5)
	confere(is_instance_valid(fenix) and fenix.renascendo(), "a 5ª flecha não derruba a fênix: ela vira brasa")
	await _esperar(func() -> bool: return not fenix.renascendo(), Ajustes.TEMPO_DO_RENASCIMENTO_DA_FENIX + 0.5)
	confere(is_instance_valid(fenix) and fenix.vida.restante() == 3, "a fênix renasce com 3")
	await _flechar(fenix, 3)
	confere(not is_instance_valid(fenix), "e cai de vez com mais 3")
	# Guarda em torre: atira de mais longe que o guarda comum.
	var torre: Node3D = load("res://scenes/inimigos/guarda.tscn").instantiate()
	torre.tipo = "guarda_em_torre"
	jogo.add_child(torre)
	torre.global_position = icaro.global_position + Vector3(23.0, 0.0, 0.0)
	var comum: Node3D = load("res://scenes/inimigos/guarda.tscn").instantiate()
	jogo.add_child(comum)
	comum.global_position = icaro.global_position + Vector3(-23.0, 0.0, 0.0)
	await physics_frame
	await physics_frame
	confere(torre.get_node_or_null("Torre") != null and torre.enxerga() and not comum.enxerga() and torre.vida.restante() == 3,
		"o guarda em torre (3 flechas) enxerga a 23 m; o comum, não")
	torre.queue_free()
	comum.queue_free()
	piso.queue_free()
	_tirar_inimigos_sorteados(jogo)
	await _em_pe(jogo, icaro)


## G-028: relíquias, loja de Hermes, eventos, engenhocas e bênçãos novas.
func _reliquias_e_eventos(jogo: Node, icaro: Node3D, partida: Node) -> void:
	_tirar_inimigos_sorteados(jogo)
	partida.bencaos = Bencaos.new()   # as bênçãos sorteadas no altar mudariam o vento e as flechas
	var piso := await _em_pe(jogo, icaro)
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
	while partida.repor_pena():
		pass
	# Relíquia no fim do caminho lateral: pegar guarda no arquivo e aparece no HUD.
	confere(jogo.get_node_or_null("Hud/Margem/Linhas/Tesouro/Reliquias") != null and jogo.get_node_or_null("Hud/Margem/Linhas/Tesouro/Dracmas") != null,
		"o HUD mostra as relíquias e as dracmas")
	var reliquia: Node3D = load("res://scenes/itens/reliquia.tscn").instantiate()
	reliquia.id = "cidade"
	jogo.add_child(reliquia)
	reliquia.global_position = icaro.global_position
	await _esperar(func() -> bool: return partida.reliquias.tem("cidade"), 1.0)
	confere(partida.reliquias.tem("cidade") and Reliquias.ler(ARQUIVO_DAS_RELIQUIAS).tem("cidade"), "pegar a relíquia guarda no arquivo (entre partidas)")
	# Desafio da Subida: um golpe no caminho parte a relíquia.
	var selada: Node3D = load("res://scenes/itens/reliquia.tscn").instantiate()
	selada.id = "subida"
	selada.desafio = [icaro.global_position.y - 1.0, icaro.global_position.y + 20.0]
	jogo.add_child(selada)
	selada.global_position = icaro.global_position + Vector3(0.0, 20.0, 0.0)
	await physics_frame
	await physics_frame
	confere(selada.regra.estado == DesafioSemGolpe.Estado.EM_CURSO, "o desafio começa ao passar da altura dele")
	icaro.inimigo_encostou()
	await physics_frame
	confere(not is_instance_valid(selada) or selada.is_queued_for_deletion(), "um golpe no desafio parte a relíquia")
	confere(not partida.reliquias.tem("subida"), "e ela não fica guardada")
	piso.queue_free()
	piso = await _em_pe(jogo, icaro)
	# Loja de Hermes: a banca abre a loja; comprar gasta dracmas e entrega.
	partida.ganhar_dracmas(30)
	var banca: Node3D = load("res://scenes/itens/banca_de_hermes.tscn").instantiate()
	jogo.add_child(banca)
	banca.global_position = icaro.global_position
	await _esperar(func() -> bool: return paused, 1.0)
	var tela: Node = get_first_node_in_group("loja_na_tela")
	confere(tela != null and tela.aberta() and paused, "encostar na banca abre a loja de Hermes e pausa")
	var dracmas_antes: int = partida.dracmas
	var indice_das_penas: int = tela.loja.oferta.size() - 1
	icaro.inimigo_encostou()
	var penas_antes: int = partida.penas.atual()
	confere(tela.comprar(indice_das_penas) == LojaDeHermes.Resultado.COMPRADO and partida.dracmas == dracmas_antes - Ajustes.PRECO_DAS_PENAS,
		"comprar as penas gasta %d dracmas" % Ajustes.PRECO_DAS_PENAS)
	confere(partida.penas.atual() > penas_antes and tela.comprar(indice_das_penas) == LojaDeHermes.Resultado.VENDIDO, "repõe as penas e não vende de novo")
	await _comprar_pelos_botoes(tela, partida)
	tela.fechar()
	confere(not paused and not tela.aberta(), "sair da loja continua o jogo")
	banca.queue_free()
	piso.queue_free()
	piso = await _em_pe(jogo, icaro)
	# Ventania: avisa e arrasta.
	var ventania: Node3D = load("res://scenes/eventos/ventania.tscn").instantiate()
	ventania.lado = -1.0
	jogo.add_child(ventania)
	ventania.global_position = Vector3(0.0, icaro.global_position.y - 1.0, 0.0)
	await physics_frame
	await physics_frame
	confere(ventania.estado == "aviso", "a ventania avisa antes de soprar")
	var x_antes: float = icaro.global_position.x
	await _esperar(func() -> bool: return ventania.estado == "soprando", Ajustes.TEMPO_DO_AVISO_DA_VENTANIA + 0.5)
	await create_timer(1.0).timeout
	confere(icaro.global_position.x < x_antes - 0.5, "a ventania arrasta Ícaro (%.1f m)" % (icaro.global_position.x - x_antes))
	ventania.queue_free()
	piso.queue_free()
	piso = await _em_pe(jogo, icaro)
	# Tempestade de Zeus: o raio marcado cai depois do aviso e acerta quem está embaixo.
	var tempestade: Node3D = load("res://scenes/eventos/tempestade.tscn").instantiate()
	jogo.add_child(tempestade)
	tempestade.global_position = Vector3(0.0, icaro.global_position.y + 100.0, 0.0)   # fora da faixa: sem raios sorteados
	await physics_frame
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
	penas_antes = partida.penas.atual()
	for filho in jogo.get_children():   # pisos de etapas anteriores, acima de Ícaro, abrigariam do raio
		if filho.has_method("segura") and filho.global_position.y > icaro.global_position.y:
			filho.queue_free()
	await physics_frame
	tempestade.marcar(icaro.global_position.x)
	await create_timer(Ajustes.TEMPO_DO_AVISO_DO_RAIO * 0.5).timeout
	confere(partida.penas.atual() == penas_antes and tempestade.marcas() == 1, "o raio fica marcado (aviso) antes de cair")
	await _esperar(func() -> bool: return partida.penas.atual() < penas_antes, Ajustes.TEMPO_DO_AVISO_DO_RAIO)
	confere(partida.penas.atual() < penas_antes, "o raio cai no ponto marcado e acerta Ícaro")
	tempestade.queue_free()
	if is_instance_valid(piso):
		piso.queue_free()
	piso = await _em_pe(jogo, icaro)
	# Engenhocas novas: mola portátil (pula-pula embaixo dos pés) e boneco de cera (isca).
	partida.engenhocas = Engenhocas.new(Ajustes.RECARGA_DAS_ENGENHOCAS)
	partida.engenhocas.receber(Engenhocas.Tipo.MOLA)
	partida.engenhocas.receber(Engenhocas.Tipo.BONECO_DE_CERA)
	var guarda: Node3D = load("res://scenes/inimigos/guarda.tscn").instantiate()
	jogo.add_child(guarda)
	guarda.global_position = icaro.global_position + Vector3(8.0, 0.0, 0.0)
	await _apertar("engenhoca_e")
	await physics_frame
	confere(_contar(jogo, "res://scripts/engenhocas/boneco_de_cera.gd") == 1 and guarda._isca() != null, "E deixa o boneco de cera, e o guarda mira nele")
	guarda.queue_free()
	piso.queue_free()
	await _apertar("engenhoca_q")
	await _esperar(func() -> bool: return icaro.velocity.y > Ajustes.VELOCIDADE_DO_SALTO * 1.3, 2.0)
	confere(_contar(jogo, "res://scripts/engenhocas/mola_portatil.gd") == 1 and icaro.velocity.y > Ajustes.VELOCIDADE_DO_SALTO * 1.3,
		"Q põe a mola portátil, que lança Ícaro (%.1f m/s)" % icaro.velocity.y)
	# Bênçãos novas.
	var maximo: int = partida.penas.maximo
	var carreteis: int = partida.fio.carreteis()
	jogo.aplicar_bencao(Bencaos.Deus.PENA_DE_ATENA)
	jogo.aplicar_bencao(Bencaos.Deus.MARE_DE_POSEIDON)
	confere(partida.penas.maximo == maximo + 1 and partida.fio.carreteis() == carreteis + 1, "Pena de Atena dá uma pena e Maré de Poseidon um carretel")
	jogo.aplicar_bencao(Bencaos.Deus.FLECHA_DE_ARTEMIS)
	var primeiro := _novo_voador(jogo, "espirito_de_fogo", Vector3(icaro.global_position.x + 3.0, icaro.global_position.y + 8.0, 0.0))
	var segundo := _novo_voador(jogo, "espirito_de_fogo", Vector3(icaro.global_position.x + 6.0, icaro.global_position.y + 8.0, 0.0))
	await physics_frame
	var flecha: Node3D = load("res://scenes/flecha/flecha.tscn").instantiate()
	jogo.add_child(flecha)
	flecha.lancar(primeiro.centro() - Vector3(2.0, 0.0, 0.0), Vector3.RIGHT)
	await create_timer(0.4).timeout
	confere(is_instance_valid(primeiro) and is_instance_valid(segundo) and primeiro.vida.restante() == 2 and segundo.vida.restante() == 2,
		"Flecha de Ártemis: a flecha atravessa e acerta os dois")
	primeiro.queue_free()
	segundo.queue_free()
	partida.bencaos = Bencaos.new()
	partida.engenhocas = Engenhocas.new(Ajustes.RECARGA_DAS_ENGENHOCAS)
	partida.penas = Penas.new(Ajustes.PENAS_NO_COMECO)
	partida.fio = FioDeAriadne.new(Ajustes.CARRETEIS_NO_COMECO)
	await _em_pe(jogo, icaro)


## G-029: o combate. Flechas param no que é sólido.
func _combate(jogo: Node, icaro: Node3D, partida: Node) -> void:
	await _flechas_param_no_solido(jogo, icaro, partida)
	await _guarda_ve_e_acerta(jogo, icaro, partida)
	# Dracma num lugar arriscado (G-029): encostar dá dracmas e ela some.
	var dracmas_antes: int = partida.dracmas
	var dracma: Node3D = load("res://scenes/itens/dracma_solta.tscn").instantiate()
	jogo.add_child(dracma)
	dracma.global_position = icaro.global_position + Vector3(0.0, 0.8, 0.0)
	await _esperar(func() -> bool: return partida.dracmas > dracmas_antes, 1.0)
	await process_frame
	confere(partida.dracmas == dracmas_antes + Ajustes.VALOR_DA_DRACMA_SOLTA and not is_instance_valid(dracma), "pegar a dracma solta dá %d dracmas" % Ajustes.VALOR_DA_DRACMA_SOLTA)
	await _pena_recuperavel(jogo, icaro, partida)


## Decisão 4 de 2026-11-27: a pena arrancada fica no ar perto de Ícaro; encostar devolve 1; sem
## encostar, pisca e some; a flecha passa por ela.
func _pena_recuperavel(jogo: Node, icaro: Node3D, partida: Node) -> void:
	var achar := func() -> Node3D:
		for no in jogo.get_children():
			if no.scene_file_path == "res://scenes/itens/pena_recuperavel.tscn" and not no.is_queued_for_deletion():
				return no
		return null
	var invencivel_antes: bool = partida.invencivel
	partida.invencivel = false
	await _esperar(func() -> bool: return icaro.is_on_floor() and not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 1.0)
	var penas_cheias: int = partida.penas.atual()
	var onde_bateu: Vector3 = icaro.centro()
	icaro.inimigo_encostou()
	await process_frame
	var pena: Node3D = achar.call()
	confere(partida.penas.atual() == penas_cheias - 1 and pena != null, "o golpe arranca a pena e ela fica no ar (pena recuperável)")
	await create_timer(Ajustes.ESPERA_DA_PENA_PERDIDA + 0.1).timeout
	var longe: float = pena.global_position.distance_to(onde_bateu) if pena != null else 0.0
	confere(pena != null and longe > 0.8 and longe < 2.5 and partida.penas.atual() == penas_cheias - 1,
		"ela fica perto de onde Ícaro foi atingido (%.1f m) e não volta sozinha" % longe)
	var flecha: Node3D = load("res://scenes/flecha/flecha.tscn").instantiate()
	jogo.add_child(flecha)
	flecha.lancar(pena.global_position - Vector3(1.5, 0.0, 0.0), Vector3.RIGHT)
	await create_timer(0.15).timeout
	confere(is_instance_valid(flecha) and flecha.global_position.x > pena.global_position.x + 1.0 and is_instance_valid(pena),
		"a flecha passa pela pena: não para nem a pega")
	icaro.global_position = pena.global_position - Vector3(0.0, 0.8, 0.0)
	icaro.velocity = Vector3.ZERO
	await create_timer(0.2).timeout
	confere(partida.penas.atual() == penas_cheias and not is_instance_valid(pena), "encostar na pena devolve 1 pena")
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 1.0)
	icaro.inimigo_encostou()
	await process_frame
	pena = achar.call()
	await create_timer(Ajustes.TEMPO_DA_PENA_PERDIDA - 0.5).timeout
	var piscou := false
	for i in 20:
		await process_frame
		piscou = piscou or (is_instance_valid(pena) and not pena.visible)
	await create_timer(0.6).timeout
	confere(piscou and not is_instance_valid(pena) and partida.penas.atual() == penas_cheias - 1,
		"sem encostar, ela pisca no último segundo e some (%.0f s)" % Ajustes.TEMPO_DA_PENA_PERDIDA)
	partida.repor_pena()
	partida.invencivel = invencivel_antes


func _guarda_em(jogo: Node, posicao: Vector3, tipo := "guarda") -> Node3D:
	var guarda: Node3D = load("res://scenes/inimigos/guarda.tscn").instantiate()
	guarda.tipo = tipo
	jogo.add_child(guarda)
	guarda.global_position = posicao
	return guarda


## Um lugar perto de `base` em que o caminho da flecha (de base + `saida` até o corpo) não passa por
## nenhum sólido do nível sorteado.
func _com_caminho_livre(jogo: Node, base: Vector3, saida: Vector3) -> Vector3:
	for dy in [0.0, 1.5, -1.5, 3.0, -3.0]:
		for dx in [0.0, 1.0, -1.0, 2.0, -2.0]:
			var lugar: Vector3 = base + Vector3(dx, dy, 0.0)
			if Solido.no_caminho(jogo.get_world_3d(), lugar + saida, lugar + Vector3(saida.x * 0.15, saida.y, 0.0)) == null:
				return lugar
	return base


func _flecha_de_icaro(jogo: Node, saida: Vector3, direcao: Vector3) -> Node3D:
	var flecha: Node3D = load("res://scenes/flecha/flecha.tscn").instantiate()
	jogo.add_child(flecha)
	flecha.lancar(saida, direcao)
	return flecha


## Tudo longe de Ícaro (x = 40 em diante), para ele não ser alvo de nada.
func _flechas_param_no_solido(jogo: Node, icaro: Node3D, partida: Node) -> void:
	_tirar_inimigos_sorteados(jogo)
	var lugar := Vector3(40.0, icaro.global_position.y + 30.0, 0.0)
	# Plataforma: de baixo não acerta quem está em cima; por cima dela, acerta.
	var piso: Node3D = load("res://scenes/plataformas/plataforma_fixa.tscn").instantiate()
	jogo.add_child(piso)
	piso.global_position = lugar
	var em_cima := _guarda_em(jogo, lugar)
	await physics_frame
	var vida_cheia: int = em_cima.vida.restante()
	var por_baixo := _flecha_de_icaro(jogo, lugar + Vector3(0.0, -2.5, 0.0), Vector3.UP)
	await create_timer(0.5).timeout
	confere(is_instance_valid(em_cima) and em_cima.vida.restante() == vida_cheia, "a flecha de baixo não acerta o guarda em cima da plataforma")
	confere(not is_instance_valid(por_baixo), "e para na plataforma")
	_flecha_de_icaro(jogo, lugar + Vector3(-3.0, 0.9, 0.0), Vector3.RIGHT)
	await create_timer(0.3).timeout
	confere(not is_instance_valid(em_cima) or em_cima.vida.restante() < vida_cheia, "por cima da plataforma, a flecha acerta o guarda")
	if is_instance_valid(em_cima):
		em_cima.queue_free()
	piso.queue_free()
	await physics_frame
	# Coluna: um pouco atrás do plano do jogo, mas a flecha de Ícaro e a do inimigo param nela.
	lugar += Vector3(0.0, 10.0, 0.0)
	var coluna: Node3D = load("res://scenes/cenario/coluna.tscn").instantiate()
	coluna.position = lugar + Vector3(0.0, 0.0, -0.8)
	jogo.add_child(coluna)
	var atras_da_coluna := _guarda_em(jogo, lugar + Vector3(2.0, 0.0, 0.0))
	await physics_frame
	await physics_frame
	vida_cheia = atras_da_coluna.vida.restante()
	var na_coluna := _flecha_de_icaro(jogo, lugar + Vector3(-3.0, 0.9, 0.0), Vector3.RIGHT)
	await create_timer(0.4).timeout
	confere(is_instance_valid(atras_da_coluna) and atras_da_coluna.vida.restante() == vida_cheia and not is_instance_valid(na_coluna), "a flecha de Ícaro para na coluna")
	if is_instance_valid(atras_da_coluna):
		atras_da_coluna.queue_free()
	var inimiga: Node3D = load("res://scenes/inimigos/flecha_inimiga.tscn").instantiate()
	jogo.add_child(inimiga)
	inimiga.lancar(lugar + Vector3(3.0, 0.9, 0.0), Vector3.LEFT)
	await create_timer(0.3 * Ajustes.VELOCIDADE_DA_FLECHA / Ajustes.VELOCIDADE_DA_FLECHA_INIMIGA).timeout
	confere(not is_instance_valid(inimiga), "a flecha do inimigo para na coluna")
	coluna.queue_free()
	await physics_frame
	# Plataforma: a flecha do inimigo e a bola de fogo do espírito param nela, indo para cima.
	var teto: Node3D = load("res://scenes/plataformas/plataforma_fixa.tscn").instantiate()
	jogo.add_child(teto)
	teto.global_position = lugar
	await physics_frame
	var na_plataforma: Node3D = load("res://scenes/inimigos/flecha_inimiga.tscn").instantiate()
	jogo.add_child(na_plataforma)
	na_plataforma.lancar(lugar + Vector3(-0.5, -1.5, 0.0), Vector3.UP)
	var bola: Node3D = load("res://scenes/inimigos/bola_de_fogo.tscn").instantiate()
	jogo.add_child(bola)
	bola.velocidade = Ajustes.VELOCIDADE_DA_BOLA_DE_FOGO
	bola.lancar(lugar + Vector3(0.5, -1.5, 0.0), Vector3.UP)
	await create_timer(0.5).timeout
	confere(not is_instance_valid(na_plataforma) and not is_instance_valid(bola), "a flecha do inimigo e a bola de fogo param na plataforma")
	teto.queue_free()
	await physics_frame
	# Torre: o guarda fica no alto; a flecha que bate no corpo dela para ali.
	lugar += Vector3(0.0, 10.0, 0.0)
	var na_torre := _guarda_em(jogo, lugar, "guarda_em_torre")
	var atras_da_torre := _guarda_em(jogo, lugar + Vector3(2.0, -3.0, 0.0))
	await physics_frame
	await physics_frame
	vida_cheia = atras_da_torre.vida.restante()
	var na_base := _flecha_de_icaro(jogo, lugar + Vector3(-3.0, -2.1, 0.0), Vector3.RIGHT)
	await create_timer(0.4).timeout
	confere(is_instance_valid(atras_da_torre) and atras_da_torre.vida.restante() == vida_cheia and not is_instance_valid(na_base), "a flecha de Ícaro para na torre")
	na_torre.queue_free()
	if is_instance_valid(atras_da_torre):
		atras_da_torre.queue_free()
	await physics_frame


## Ícaro parado à vista, com o guarda a 6 m: vê em até 0,2 s, acerta em uns 1 s. Só o que está
## no caminho tapa a visão; uma plataforma acima de Ícaro, perto ou longe, não (G-030: não há
## sombra na subida).
func _guarda_ve_e_acerta(jogo: Node, icaro: Node3D, partida: Node) -> void:
	_tirar_inimigos_sorteados(jogo)
	icaro.set_physics_process(false)
	icaro.velocity = Vector3.ZERO
	# Longe de tudo, para o lado: só a plataforma do teste fica por perto.
	var de_onde_veio: Vector3 = icaro.global_position
	var lugar := de_onde_veio + Vector3(70.0, 0.0, 0.0)
	icaro.global_position = lugar
	var centro: Vector3 = lugar + Vector3(0.0, 0.8, 0.0)
	var longe: Node3D = load("res://scenes/plataformas/plataforma_fixa.tscn").instantiate()
	jogo.add_child(longe)
	longe.global_position = centro + Vector3(0.0, 2.5, 0.0)
	var guarda := _guarda_em(jogo, lugar + Vector3(6.0, 0.0, 0.0))
	await physics_frame
	await physics_frame
	confere(guarda.enxerga(), "uma plataforma logo acima de Ícaro não o esconde do guarda (não há sombra na subida)")
	longe.queue_free()
	await physics_frame
	var perto: Node3D = load("res://scenes/plataformas/plataforma_fixa.tscn").instantiate()
	jogo.add_child(perto)
	perto.global_position = lugar + Vector3(3.0, 1.4, 0.0)
	await physics_frame
	await physics_frame
	confere(not guarda.enxerga(), "uma plataforma entre os dois tapa a visão do guarda")
	guarda.queue_free()
	perto.queue_free()
	await physics_frame
	while partida.repor_pena():
		pass
	var penas: int = partida.penas.atual()
	var outro := _guarda_em(jogo, lugar + Vector3(6.0, 0.0, 0.0))
	# Conta quadros de física, não o relógio: o resultado não depende da carga da máquina.
	var agora := 0.0
	var viu := -1.0
	var acertou := -1.0
	while agora < 2.5 and acertou < 0.0:
		await physics_frame
		agora += 1.0 / Engine.physics_ticks_per_second
		if viu < 0.0 and outro.estado == outro.Estado.MIRANDO:
			viu = agora
		if partida.penas.atual() < penas:
			acertou = agora
	confere(viu >= 0.0 and viu <= 0.25, "à vista, o guarda vê Ícaro em até 0,2 s (%.2f s)" % viu)
	confere(acertou >= 0.6 and acertou <= 1.3, "parado à vista, Ícaro leva a flechada em uns 1 s (%.2f s)" % acertou)
	outro.queue_free()
	icaro.global_position = de_onde_veio
	icaro.velocity = Vector3.ZERO
	icaro.set_physics_process(true)
	await _esperar(func() -> bool: return not icaro.contato.invulneravel(), Ajustes.TEMPO_INVULNERAVEL + 0.5)
	while partida.repor_pena():
		pass


## Compra tudo, seguido, apertando o botão de cada item (G-029): a lista é refeita a cada compra, e
## apagar o botão que ainda emite o sinal abortava a compra e deixava a lista pela metade.
func _comprar_pelos_botoes(tela: Node, partida: Node) -> void:
	var bencaos: Bencaos = partida.bencaos
	var engenhocas: Engenhocas = partida.engenhocas
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 7
	partida.ganhar_dracmas(500)
	tela.abrir(LojaDeHermes.new(sorteio, Bencaos.new(), Engenhocas.new(Ajustes.RECARGA_DAS_ENGENHOCAS)))
	await process_frame
	var itens: int = tela.loja.oferta.size()
	var compradas := 0
	for i in itens:
		var dracmas: int = partida.dracmas
		var botoes := _botoes_vivos(tela._itens)
		if botoes.size() == itens and not botoes[i].disabled:
			botoes[i].pressed.emit()
		await process_frame
		botoes = _botoes_vivos(tela._itens)
		if botoes.size() == itens and botoes[i].disabled and partida.dracmas < dracmas:
			compradas += 1
	confere(compradas == itens and tela.aberta(), "comprar %d vezes seguidas pelos botões refaz a lista a cada compra (%d de %d)" % [itens, compradas, itens])
	partida.bencaos = bencaos
	partida.engenhocas = engenhocas


func _botoes_vivos(onde: Node) -> Array:
	return onde.get_children().filter(func(no: Node) -> bool: return not no.is_queued_for_deletion())


func confere(condicao: bool, descricao: String) -> void:
	print(("ok      " if condicao else "FALHOU  ") + descricao)
	if not condicao:
		_falhas += 1


func _tirar_inimigos_sorteados(jogo: Node) -> void:
	for no in jogo.get_node("Plataformas").get_children():
		var script: Script = no.get_script()
		if script != null and (script.resource_path in ["res://scripts/inimigos/inimigo.gd", "res://scripts/inimigos/guarda.gd"] or no.has_method("renascendo")):
			no.free()


func _novo_inimigo(jogo: Node, posicao: Vector3) -> Node3D:
	var inimigo: Node3D = load("res://scenes/inimigos/inimigo.tscn").instantiate()
	inimigo.velocidade = 0.0
	jogo.add_child(inimigo)
	inimigo.global_position = posicao
	return inimigo


## O Ícaro novo com as animações antigas (2026-11-27, G-083): o modelo icaro_novo.glb com os 5 clipes de d4bf62e, Parado no chão e
## Subindo no pulo, e o ritmo do arco com o clique segurado (uma flecha a cada
## INTERVALO_ENTRE_FLECHAS: 4 em 0,9 s, como em d4bf62e).
func _icaro_de_d4bf62e(jogo: Node, icaro: Node3D) -> void:
	var visual: Node3D = icaro.get_node("Visual")
	var animacoes: AnimationPlayer = visual.get_node("Modelo/AnimationPlayer")
	confere(visual.get_node("Modelo").scene_file_path == "res://assets/models/icaro_novo.glb" and animacoes.has_animation("Planar"),
		"o Ícaro do jogador é o modelo novo (icaro_novo.glb, com os clipes Parado, Andar, Subindo, Caindo e Planar)")
	await _esperar(func() -> bool: return icaro.is_on_floor(), 3.0)
	await create_timer(0.4).timeout
	confere(String(animacoes.current_animation) == "Parado", "parado no chão toca Parado (%s)" % animacoes.current_animation)
	icaro._saltar()
	await create_timer(0.1).timeout
	confere(String(animacoes.current_animation) == "Subindo", "no pulo toca Subindo (%s)" % animacoes.current_animation)
	await _esperar(func() -> bool: return icaro.is_on_floor(), 3.0)
	var flechas := [0]   # contadas ao nascer (a que bate no sólido some logo)
	var contar := func(no: Node) -> void:
		if no.scene_file_path == "res://scenes/flecha/flecha.tscn":
			flechas[0] += 1
	node_added.connect(contar)
	# 2,9 s segurando: flechas em 0, 0,25, ..., 2,75 s = 12 (4,00 por segundo); a próxima viria em 3,0 s.
	# A folga de 0,15 s nas duas pontas não deixa passar 11 nem 13 (antes, 4 em 0,9 s aceitava de 3,3 a 4,4/s).
	Input.action_press("atirar")
	await create_timer(2.9).timeout
	Input.action_release("atirar")
	node_added.disconnect(contar)
	confere(flechas[0] == 12, "segurando o clique saem 4,00 flechas por segundo, uma a cada 0,25 s, como em d4bf62e (12 em 2,9 s; saíram %d)" % flechas[0])


func _contar(jogo: Node, caminho_do_script: String) -> int:
	var quantos := 0
	for no in jogo.get_children():
		var script: Script = no.get_script()
		if script != null and script.resource_path == caminho_do_script:
			quantos += 1
	return quantos


## Aperta e solta uma tecla de verdade (evento), com quadros no meio.
func _tecla(codigo: Key) -> void:
	var tecla := InputEventKey.new()
	tecla.physical_keycode = codigo
	tecla.pressed = true
	Input.parse_input_event(tecla)
	await process_frame
	await process_frame
	tecla = tecla.duplicate()
	tecla.pressed = false
	Input.parse_input_event(tecla)
	await process_frame


## Pula do chão segurando o Espaço por `segurar` segundos e devolve quanto Ícaro subiu.
func _medir_pulo(icaro: Node3D, segurar: float) -> float:
	await _esperar(func() -> bool: return icaro.is_on_floor(), 3.0)
	await physics_frame
	var base: float = icaro.position.y
	var topo := base
	Input.action_press("asas")
	var soltar := Time.get_ticks_msec() + int(segurar * 1000.0)
	var fim := Time.get_ticks_msec() + 3000
	var saiu := false
	while Time.get_ticks_msec() < fim:
		await physics_frame
		if Time.get_ticks_msec() >= soltar:
			Input.action_release("asas")
		topo = maxf(topo, icaro.position.y)
		saiu = saiu or not icaro.is_on_floor()
		if saiu and icaro.is_on_floor() and Time.get_ticks_msec() >= soltar:
			break
	Input.action_release("asas")
	return topo - base


## Aperta e solta uma ação, com um quadro de física no meio (para o just_pressed valer).
func _apertar(acao: String) -> void:
	Input.action_press(acao)
	await physics_frame
	await physics_frame
	Input.action_release(acao)
	await physics_frame
	await physics_frame


## Espera a condição ficar verdadeira, por no máximo `limite` segundos.
func _esperar(condicao: Callable, limite := 1.0) -> void:
	var fim := Time.get_ticks_msec() + int(limite * 1000.0)
	while Time.get_ticks_msec() < fim and not condicao.call():
		await physics_frame


func _esperar_cena(nome: String, limite := 3.0) -> bool:
	var fim := Time.get_ticks_msec() + int(limite * 1000.0)
	while Time.get_ticks_msec() < fim:
		await process_frame
		if current_scene != null and current_scene.name == nome and not telas.trocando():
			return true
	return false

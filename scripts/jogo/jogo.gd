extends Node3D
## Cena principal do jogo: junta Ícaro, câmera, plataformas, fundo e HUD, e decide o fim:
## cair é tela preta e reinício (G-020); chegar ao céu leva à cutscene final (G-006, G-019).
## Também cuida da apresentação provisória que depende da partida inteira: clima da subida,
## marcas de altura, faixa de cenário, aviso de recorde e frase perto do sol.

const CENA_DA_MARCA := preload("res://scenes/efeitos/marca_de_altura.tscn")
const COR_DA_MARCA_DO_RECORDE := Color(Paleta.DOURADO, 0.8)
const COR_DA_MARCA_ANTERIOR := Color(Paleta.EGEU_CLARO, 0.7)

## Com false, cair não reinicia a partida. Serve ao teste de fumaça, que confere as
## mecânicas sem depender de Ícaro acertar as plataformas sorteadas.
var reiniciar_ao_cair := true
var _acabou := false
var _cenario := -1
var _marcas: Marcas
var _nos_das_marcas := {}
var _recorde_de_score: Marcas
var _perto_do_sol_avisado := false
var _cenario_de_fundo := CenarioDeFundo.new()

@onready var _icaro: Icaro = $Icaro
@onready var _camera: Camera3D = $Camera
@onready var _plataformas: Node3D = $Plataformas
@onready var _fundo: CanvasLayer = $Fundo
@onready var _ambiente: WorldEnvironment = $Ambiente
@onready var _hud: CanvasLayer = $Hud
@onready var _escolha_de_bencao: EscolhaDeBencao = $EscolhaDeBencao


func _ready() -> void:
	Partida.nova_partida()
	Sons.tocar_musica()
	_cenario_de_fundo.name = "CenarioDeFundo"
	add_child(_cenario_de_fundo)
	if Partida.fase_inicial > 0:
		# Menu de teste: começa na entrada da fase pedida.
		var base := Partida.fase_inicial * Ajustes.PEDACOS_POR_FASE * Pedacos.ALTURA
		Partida.fase_inicial = 0
		_icaro.position = Vector3(0.0, base + 0.3, 0.0)
		_camera.position.y = base + Ajustes.CAMERA_ACIMA_DE_ICARO
	_escolha_de_bencao.escolhida.connect(aplicar_bencao)
	add_child(LojaNaTela.new())
	Partida.reliquia_achada.connect(func(id: String) -> void:
		if id != "":
			_hud.avisar(Textos.RELIQUIA_ACHADA % Textos.NOMES_DAS_RELIQUIAS[id]))
	Partida.desafio_comecou.connect(func() -> void: _hud.avisar(Textos.DESAFIO_COMECOU))
	Partida.desafio_perdido.connect(func() -> void: _hud.avisar(Textos.DESAFIO_PERDIDO))
	var recorde := Partida.recorde
	_recorde_de_score = Marcas.new({"score": float(recorde.melhor_score)})
	var alturas := {}
	if Ajustes.RECORDE and Ajustes.MARCAS_DE_ALTURA:
		alturas["recorde"] = recorde.melhor_altura
		if absf(recorde.altura_anterior - recorde.melhor_altura) > Ajustes.DISTANCIA_MINIMA_ENTRE_MARCAS:
			alturas["anterior"] = recorde.altura_anterior
	_marcas = Marcas.new(alturas)
	for nome in alturas:
		if alturas[nome] <= 0.0:
			continue
		var marca := CENA_DA_MARCA.instantiate()
		add_child(marca)
		marca.position = Vector3(0.0, alturas[nome], 0.0)
		if nome == "recorde":
			marca.configurar(Textos.MARCA_DO_RECORDE, COR_DA_MARCA_DO_RECORDE)
		else:
			marca.configurar(Textos.MARCA_DA_ANTERIOR, COR_DA_MARCA_ANTERIOR)
		_nos_das_marcas[nome] = marca


func _physics_process(_delta: float) -> void:
	var borda_de_baixo: float = _camera.borda_de_baixo()
	_plataformas.atualizar(_camera.position.y, borda_de_baixo)
	_cenario_de_fundo.atualizar(_camera.position.y, borda_de_baixo)
	var altura := Partida.placar.altura_maxima()
	var cenario := Cenarios.indice(altura, Ajustes.ALTURA_DO_CEU)
	_fundo.acompanhar(_camera.position.y - Ajustes.CAMERA_ACIMA_DE_ICARO)
	_ambiente.atualizar(altura)
	if cenario != _cenario:
		_cenario = cenario
		_hud.mostrar_cenario(Cenarios.NOMES[cenario], Textos.sortear([Textos.CENARIOS[cenario]]))
	if _acabou:
		return
	_apresentar_marcas(altura)
	if altura >= Ajustes.ALTURA_DO_CEU:
		_acabou = true
		Partida.encerrar()
		Telas.trocar_para(Telas.CUTSCENE_FINAL)
	elif reiniciar_ao_cair and not _icaro.sendo_puxado and _icaro.position.y < borda_de_baixo - Ajustes.MARGEM_DA_QUEDA:
		if not _icaro.caido and _salvar_pelo_fio(borda_de_baixo):
			return
		if Partida.invencivel and not _icaro.caido:
			var destino: Plataforma = _plataformas.plataforma_segura_acima(borda_de_baixo + 0.5)
			if destino != null:
				_icaro.puxar_pelo_fio(destino)   # menu de teste: invencível não morre na queda
				return
		_acabou = true
		Partida.encerrar()
		var texto := Textos.tela_preta(altura, Partida.recorde.melhor_altura, Partida.ultima_altura_foi_recorde)
		Telas.reiniciar_partida(texto)


## Ícaro ganha a bênção (no altar ou pelo menu de teste). A maioria vale pela consulta a
## Partida.bencaos; Atena guarda um bloqueio para o olhar do Sol do chefe (G-030, G-038).
func aplicar_bencao(deus: Bencaos.Deus) -> void:
	if Partida.bencaos.tem(deus):
		return
	Partida.bencaos.escolher(deus)
	if deus == Bencaos.Deus.ATENA:
		Partida.bloqueios_de_atena += Ajustes.OLHARES_BLOQUEADOS_POR_ATENA
		var luz := LuzESombra.da_cena(self)
		if luz != null:
			luz.olhar.bloqueios_de_atena = Partida.bloqueios_de_atena
	elif deus == Bencaos.Deus.PENA_DE_ATENA:
		Partida.penas.aumentar_maximo(Ajustes.PENAS_A_MAIS_DE_ATENA)
		Partida.pena_reposta.emit()
	elif deus == Bencaos.Deus.MARE_DE_POSEIDON:
		Partida.fio.ganhar(Ajustes.CARRETEIS_DA_MARE)
	Partida.bencao_escolhida.emit(deus)
	_hud.avisar(Textos.BENCAO_GANHA % Textos.DEUSES[deus])


## Queda para fora da tela: com carretel, o fio de Ariadne puxa Ícaro de volta para a última
## plataforma segura (ou, se ela ficou abaixo da tela, para a mais baixa ainda à vista).
func _salvar_pelo_fio(borda_de_baixo: float) -> bool:
	var a_vista := borda_de_baixo + 0.5
	var destino := _icaro.ultima_plataforma_segura(a_vista)
	if destino == null:
		destino = _plataformas.plataforma_segura_acima(a_vista)
	if destino == null or Partida.invencivel or not Partida.fio.salvar_da_queda():
		return false
	_icaro.puxar_pelo_fio(destino)
	Partida.fio_usado.emit()
	return true


func _apresentar_marcas(altura: float) -> void:
	for nome in _marcas.verificar(altura):
		if _nos_das_marcas.has(nome):
			_nos_das_marcas[nome].brilhar()
	if Ajustes.AVISO_DE_NOVO_RECORDE and not _recorde_de_score.verificar(Partida.placar.score()).is_empty():
		_hud.avisar(Textos.NOVO_RECORDE)
	if not _perto_do_sol_avisado and altura >= Ajustes.ALTURA_DO_CEU * Ajustes.FRACAO_PERTO_DO_SOL:
		_perto_do_sol_avisado = true
		_hud.avisar(Textos.sortear(Textos.PERTO_DO_SOL))

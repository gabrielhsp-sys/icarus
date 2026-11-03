class_name LuzESombra
extends Node3D
## A mecânica central (docs/REWORK.md, G-026): o Sol no topo do mundo, a sombra das coisas e o
## olhar do Sol. Guarda a luz do Sol (com sombra em tempo real), o fundo que mostra luz e sombra
## e o aviso na tela; a cada quadro passa o tempo do olhar e, na explosão, testa se Ícaro está na
## luz direta. Os guardas usam o mesmo teste (na_sombra).

signal olhar_comecou      ## começou o aviso (o tutorial ensina a sombra)
signal olhar_terminou(acertou: bool)   ## acertou: a luz deu um golpe em Ícaro neste olhar

const GRUPO := "luz_e_sombra"

@export var icaro: Icaro
@export var camera: Camera3D
@export var ambiente: WorldEnvironment

var olhar := OlharDoSol.new(Ajustes.INTERVALO_DO_OLHAR_POR_FASE[0], Ajustes.TEMPO_DO_AVISO_DO_OLHAR,
	Ajustes.TEMPO_DA_EXPLOSAO_DO_OLHAR)
var _estado := OlharDoSol.Estado.CALMO
var _explosao := 0.0
var _acertou_neste_olhar := false

@onready var _sol: DirectionalLight3D = $Sol
@onready var _fundo: MeshInstance3D = $FundoDeSombra
@onready var _material_do_fundo: ShaderMaterial = _fundo.material_override
@onready var _material_do_aviso: ShaderMaterial = $Aviso/Tela.material


## O nó da cena atual (os guardas e o Ícaro perguntam a ele).
static func da_cena(no: Node) -> LuzESombra:
	return no.get_tree().get_first_node_in_group(GRUPO) as LuzESombra


func _ready() -> void:
	add_to_group(GRUPO)
	olhar.bloqueios_de_atena = 0
	var angulo := deg_to_rad(Ajustes.ANGULO_DO_SOL)
	var direcao_da_luz := Vector3(-Ajustes.LADO_DO_SOL * sin(angulo), -cos(angulo), 0.0)
	_sol.look_at_from_position(Vector3.ZERO, direcao_da_luz, Vector3.BACK)
	var rumo := rumo_ao_sol()
	_material_do_fundo.set_shader_parameter("rumo_ao_sol", Vector2(rumo.x, rumo.y))
	_material_do_fundo.set_shader_parameter("forca_dos_raios", Ajustes.FORCA_DOS_RAIOS_DE_LUZ if Ajustes.RAIOS_DE_LUZ else 0.0)
	_material_do_fundo.set_shader_parameter("opacidade", Ajustes.OPACIDADE_DA_LUZ_E_SOMBRA)
	_fundo.position.z = Ajustes.PROFUNDIDADE_DO_FUNDO_DE_SOMBRA


## Direção de um ponto até o Sol (o contrário da direção da luz).
func rumo_ao_sol() -> Vector3:
	return _sol.global_basis.z.normalized()


## O teste de sombra, contra tudo o que faz sombra agora (FazSombra).
func na_sombra(ponto: Vector3) -> bool:
	return Sombra.na_sombra(ponto, rumo_ao_sol(), FazSombra.caixas(get_tree()))


## O que esconde um ponto dos inimigos (G-029): a sombra de algo perto. A de uma plataforma lá em
## cima, às vezes fora da tela, não: com as plataformas empilhadas, quase tudo perto de um guarda
## estaria na sombra, e ele ficaria cego com Ícaro bem na frente.
func esconde_dos_inimigos(ponto: Vector3) -> bool:
	return Sombra.escondido(ponto, rumo_ao_sol(), FazSombra.caixas(get_tree()), Ajustes.ALCANCE_DA_SOMBRA_CONTRA_INIMIGOS)


func icaro_na_sombra() -> bool:
	return icaro != null and na_sombra(icaro.centro())


## O olhar fica mais frequente a cada fase.
func definir_fase(fase: int) -> void:
	olhar.intervalo = Ajustes.INTERVALO_DO_OLHAR_POR_FASE[fase]


## Menu de teste: o fundo mostra só luz (branco) e sombra (preto).
func depurar(ligado: bool) -> void:
	_material_do_fundo.set_shader_parameter("depurar", ligado)


func _physics_process(delta: float) -> void:
	if camera != null:
		_fundo.global_position = Vector3(camera.global_position.x, camera.global_position.y, Ajustes.PROFUNDIDADE_DO_FUNDO_DE_SOMBRA)
	if not Partida.em_andamento or icaro == null or icaro.caido:
		return
	olhar.avancar(delta)
	var estado := olhar.estado()
	if estado != _estado:
		_mudou(estado)
	var exposto := not icaro_na_sombra()
	if estado == OlharDoSol.Estado.EXPLOSAO:
		match olhar.exposto(exposto):
			OlharDoSol.Efeito.GOLPE:
				_acertou_neste_olhar = true
				icaro.luz_acertou()
			OlharDoSol.Efeito.BLOQUEADO_POR_ATENA:
				Sons.tocar("luz_bloqueada")
				Efeitos.anel(icaro.centro(), Color(0.75, 0.85, 1.0, 0.9), 3.0)
	icaro.mostrar_exposicao(exposto and estado != OlharDoSol.Estado.CALMO)


func _process(delta: float) -> void:
	var aviso := olhar.fracao() if _estado == OlharDoSol.Estado.AVISO else 0.0
	if _estado == OlharDoSol.Estado.EXPLOSAO:
		aviso = 1.0
	_explosao = maxf(0.0, _explosao - delta / Ajustes.TEMPO_DA_EXPLOSAO_DO_OLHAR)
	_material_do_aviso.set_shader_parameter("aviso", aviso if Ajustes.AVISO_DOURADO else 0.0)
	_material_do_aviso.set_shader_parameter("explosao", Efeitos.forca_do_flash(_explosao) if Ajustes.CLARAO_DA_EXPLOSAO else 0.0)
	var no_fundo := aviso * 0.4 + _explosao * Ajustes.BRILHO_DA_LUZ_NA_EXPLOSAO
	_material_do_fundo.set_shader_parameter("olhar", no_fundo)
	if ambiente != null and Ajustes.BLOOM_NA_EXPLOSAO:
		ambiente.brilho_extra = _explosao * Ajustes.BLOOM_DA_EXPLOSAO


func _mudou(estado: OlharDoSol.Estado) -> void:
	_estado = estado
	match estado:
		OlharDoSol.Estado.AVISO:
			_acertou_neste_olhar = false
			Sons.tocar("aviso_do_sol")
			olhar_comecou.emit()
		OlharDoSol.Estado.EXPLOSAO:
			_explosao = 1.0
			Sons.tocar("explosao_do_sol")
			Efeitos.tremer(Ajustes.TRAUMA_NA_EXPLOSAO)
		OlharDoSol.Estado.CALMO:
			olhar_terminou.emit(_acertou_neste_olhar)

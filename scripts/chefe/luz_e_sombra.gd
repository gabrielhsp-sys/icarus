class_name LuzESombra
extends Node3D
## Luz e Sombra (G-026), desde G-030 só na batalha do chefe Sol: o Sol no alto, a sombra das
## coberturas e o olhar do Sol. Guarda a luz do Sol (com sombra em tempo real), o fundo que
## mostra luz e sombra e o aviso na tela. O olhar não se repete sozinho: é um ataque do chefe,
## que chama olhar_agora(). Na explosão, testa se Ícaro está na luz direta; só o que faz sombra a
## até ALCANCE_DA_SOMBRA_CONTRA_INIMIGOS protege (G-035). Na subida este nó não existe: nada lá
## depende dele.

signal olhar_comecou      ## começou o aviso (o tutorial ensina a sombra)
signal olhar_terminou(acertou: bool)   ## acertou: a luz deu um golpe em Ícaro neste olhar

const GRUPO := "luz_e_sombra"

@export var icaro: Icaro
@export var camera: Camera3D
@export var ambiente: WorldEnvironment

var olhar := OlharDoSol.new(INF, Ajustes.TEMPO_DO_AVISO_DO_OLHAR, Ajustes.TEMPO_DA_EXPLOSAO_DO_OLHAR)
var _estado := OlharDoSol.Estado.CALMO
var _explosao := 0.0
var _acertou_neste_olhar := false

@onready var _sol: DirectionalLight3D = $Sol
@onready var _fundo: MeshInstance3D = $FundoDeSombra
@onready var _material_do_fundo: ShaderMaterial = _fundo.material_override
@onready var _material_do_aviso: ShaderMaterial = $Aviso/Tela.material


## O nó da cena atual, ou null (na subida não há).
static func da_cena(no: Node) -> LuzESombra:
	return no.get_tree().get_first_node_in_group(GRUPO) as LuzESombra


## O eclipse (decisão E): o fundo de luz e sombra do Sol do dia some e a luz dele baixa; a sombra
## que vale na luta é a das coberturas contra o raio da morte (SombrasDoRaio).
func definir_eclipse(quanto: float) -> void:
	_material_do_fundo.set_shader_parameter("opacidade", Ajustes.OPACIDADE_DA_LUZ_E_SOMBRA * (1.0 - clampf(quanto, 0.0, 1.0)))
	_fundo.visible = quanto < 0.99
	var luz := get_node_or_null("Sol") as DirectionalLight3D
	if luz != null:
		if not has_meta("energia_do_dia"):
			set_meta("energia_do_dia", luz.light_energy)
		luz.light_energy = float(get_meta("energia_do_dia")) * (1.0 - 0.6 * quanto)


func _ready() -> void:
	add_to_group(GRUPO)
	olhar.bloqueios_de_atena = Partida.bloqueios_de_atena
	var angulo := deg_to_rad(Ajustes.ANGULO_DO_SOL)
	var direcao_da_luz := Vector3(-Ajustes.LADO_DO_SOL * sin(angulo), -cos(angulo), 0.0)
	_sol.look_at_from_position(Vector3.ZERO, direcao_da_luz, Vector3.BACK)
	var rumo := rumo_ao_sol()
	_material_do_fundo.set_shader_parameter("rumo_ao_sol", Vector2(rumo.x, rumo.y))
	_material_do_fundo.set_shader_parameter("forca_dos_raios", Ajustes.FORCA_DOS_RAIOS_DE_LUZ if Ajustes.RAIOS_DE_LUZ else 0.0)
	_material_do_fundo.set_shader_parameter("opacidade", Ajustes.OPACIDADE_DA_LUZ_E_SOMBRA)
	_fundo.position.z = Ajustes.PROFUNDIDADE_DO_FUNDO_DE_SOMBRA
	# Cada cobertura da arena passa a projetar sombra: as que já existem e as que entrarem depois.
	for cobertura in get_tree().get_nodes_in_group(Cobertura.GRUPO):
		FazSombra.para(cobertura)
	get_tree().node_added.connect(_ao_entrar_um_no)


func _exit_tree() -> void:
	if get_tree().node_added.is_connected(_ao_entrar_um_no):
		get_tree().node_added.disconnect(_ao_entrar_um_no)


func _ao_entrar_um_no(no: Node) -> void:
	if no is Cobertura:
		FazSombra.para.call_deferred(no)


## Direção de um ponto até o Sol (o contrário da direção da luz).
func rumo_ao_sol() -> Vector3:
	return _sol.global_basis.z.normalized()


## O teste de sombra, contra as coberturas de agora: só a sombra de algo perto protege (G-035).
func na_sombra(ponto: Vector3) -> bool:
	return Sombra.na_sombra(ponto, rumo_ao_sol(), Cobertura.caixas(get_tree()), Ajustes.ALCANCE_DA_SOMBRA_CONTRA_INIMIGOS)


func icaro_na_sombra() -> bool:
	return icaro != null and na_sombra(icaro.centro())


## O chefe olha agora: começa o aviso.
func olhar_agora() -> void:
	olhar.forcar()


## Um olhar está acontecendo (aviso ou explosão).
func olhando() -> bool:
	return olhar.estado() != OlharDoSol.Estado.CALMO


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
				Partida.bloqueios_de_atena = olhar.bloqueios_de_atena
				Sons.tocar("luz_bloqueada")
				Efeitos.anel(icaro.centro(), Color(Paleta.EGEU_CLARO, 0.9), 3.0)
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
		ambiente.brilho_extra = Efeitos.brilho_do_ambiente(_explosao * Ajustes.BLOOM_DA_EXPLOSAO)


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

class_name Tempestade
extends Node3D
## Tempestade de Zeus (evento do Céu, G-028): enquanto Ícaro está na faixa de altura dela, de
## tempos em tempos um raio é marcado num ponto perto dele (coluna piscando e o som de carga,
## TEMPO_DO_AVISO_DO_RAIO) e depois cai ali. Ícaro dentro da coluna, sem cobertura em cima
## (plataforma, nuvem de Poseidon, escudo de bronze), leva um golpe: o raio vem do céu (G-039).

var altura := 30.0
var _proximo := 1.0
var _marcas: Array = []   ## [{"x", "y", "falta"}]
var _icaro: Icaro


func _ready() -> void:
	add_to_group(GeradorDePlataformas.GRUPO_QUE_SE_APAGA_SOZINHO)


func _physics_process(delta: float) -> void:
	if _icaro == null:
		_icaro = get_tree().get_first_node_in_group("icaro") as Icaro
		if _icaro == null:
			return
	var y := _icaro.global_position.y - global_position.y
	if y > altura + 15.0 and _marcas.is_empty():
		queue_free()   # Ícaro já passou da tempestade
		return
	if y >= 0.0 and y <= altura and Partida.em_andamento:
		_proximo -= delta
		if _proximo <= 0.0:
			_proximo = Ajustes.INTERVALO_DOS_RAIOS
			marcar(_icaro.global_position.x + randf_range(-Ajustes.ESPALHAMENTO_DOS_RAIOS, Ajustes.ESPALHAMENTO_DOS_RAIOS))
	for marca in _marcas.duplicate():
		marca["falta"] -= delta
		var coluna: MeshInstance3D = marca["coluna"]
		coluna.global_position = Vector3(marca["x"], _icaro.global_position.y + 4.0, -0.3)
		(coluna.material_override as StandardMaterial3D).albedo_color.a = 0.15 + 0.35 * (0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03))
		if marca["falta"] <= 0.0:
			_cair(marca)


## Marca um raio no x dado (o menu de teste e a fumaça chamam direto). Devolve a marca.
func marcar(x: float) -> Dictionary:
	var coluna := MeshInstance3D.new()
	var malha := BoxMesh.new()
	malha.size = Vector3(Ajustes.LARGURA_DO_RAIO, 16.0, 0.05)
	coluna.mesh = malha
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(Paleta.DOURADO_CLARO, 0.3)
	coluna.material_override = material
	coluna.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	coluna.top_level = true
	add_child(coluna)
	var marca := {"x": x, "falta": Ajustes.TEMPO_DO_AVISO_DO_RAIO, "coluna": coluna}
	_marcas.append(marca)
	Sons.tocar("raio_aviso")
	return marca


func marcas() -> int:
	return _marcas.size()


func _cair(marca: Dictionary) -> void:
	_marcas.erase(marca)
	(marca["coluna"] as Node).queue_free()
	var x: float = marca["x"]
	var chao := _icaro.global_position.y - 2.0
	var ceu := _icaro.global_position.y + 14.0
	Efeitos.raio(Vector3(x, ceu, 0.3), Vector3(x, chao, 0.3))
	Efeitos.tremer(Ajustes.TRAUMA_NA_EXPLOSAO)
	Sons.tocar("trovao")
	if absf(_icaro.global_position.x - x) <= Ajustes.LARGURA_DO_RAIO / 2.0 + 0.3:
		var de := Vector3(x, ceu, 0.0)
		if not Cobertura.no_caminho(de, _icaro.centro(), Cobertura.caixas(get_tree())):
			_icaro.luz_acertou()

class_name SombrasDoRaio
extends MeshInstance3D
## As sombras contra o raio da morte (decisão E, Luz e Sombra só no chefe): de cada coisa que faz
## sombra (Cobertura: colunas e plataformas), uma cunha escura que sai do olho da máscara e desce
## até o chão. É onde o raio não acerta: a mesma conta de ChefeSol.raio_da_morte_acerta. Aparece
## aos poucos durante o aviso e some no fim.

var _material: StandardMaterial3D
var _forca := 0.0


func _init() -> void:
	mesh = ImmediateMesh.new()
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material.albedo_color = Color(Paleta.FIGURA_NEGRA, 0.0)
	_material.render_priority = 1
	material_override = _material


## Desenha as cunhas vistas do `olho` até `chao_y` (menos um pouco). `forca` de 0 a 1.
func desenhar(olho: Vector3, chao_y: float, caixas: Array, forca: float) -> void:
	_forca = forca
	_material.albedo_color = Color(Paleta.FIGURA_NEGRA, 0.42 * clampf(forca, 0.0, 1.0))
	var malha := mesh as ImmediateMesh
	malha.clear_surfaces()
	var fundo := chao_y - 1.5
	var algum := false
	for caixa: AABB in caixas:
		if caixa.position.y + caixa.size.y >= olho.y or caixa.size.x > 6.0:
			continue
		var cantos := [Vector2(caixa.position.x, caixa.position.y), Vector2(caixa.end.x, caixa.position.y),
			Vector2(caixa.position.x, caixa.end.y), Vector2(caixa.end.x, caixa.end.y)]
		var de := Vector2(olho.x, olho.y)
		var menor: Vector2 = cantos[0]
		var maior: Vector2 = cantos[0]
		for canto: Vector2 in cantos:
			if (canto - de).angle() < (menor - de).angle():
				menor = canto
			if (canto - de).angle() > (maior - de).angle():
				maior = canto
		var longe_menor := _ate_o_fundo(de, menor, fundo)
		var longe_maior := _ate_o_fundo(de, maior, fundo)
		if not algum:
			malha.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
			algum = true
		for ponto: Vector2 in [menor, longe_menor, longe_maior, menor, longe_maior, maior]:
			malha.surface_add_vertex(Vector3(ponto.x, ponto.y, -0.4))
	if algum:
		malha.surface_end()


func _ate_o_fundo(de: Vector2, por: Vector2, fundo: float) -> Vector2:
	var rumo := por - de
	if rumo.y >= -0.001:
		return por + rumo.normalized() * 30.0
	return de + rumo * ((fundo - de.y) / rumo.y)


func apagar() -> void:
	var some := create_tween()
	some.tween_method(func(v: float) -> void: _material.albedo_color.a = v, _material.albedo_color.a, 0.0, 0.4)
	some.tween_callback(queue_free)

class_name FormaDePena
extends RefCounted
## A forma de uma pena, desenhada por pontos: a mesma no HUD (2D) e no mundo (malha 3D plana).
## Provisória: comprimento 1, da base (0, 0) até a ponta (0, 1).

const CONTORNO := [
	Vector2(0.02, 0.04), Vector2(0.12, 0.2), Vector2(0.18, 0.45), Vector2(0.16, 0.7),
	Vector2(0.08, 0.9), Vector2(0.0, 1.0), Vector2(-0.06, 0.88), Vector2(-0.13, 0.68),
	Vector2(-0.15, 0.46), Vector2(-0.1, 0.33), Vector2(-0.14, 0.26), Vector2(-0.07, 0.12),
	Vector2(-0.02, 0.04),
]
const COR_DA_PENA := Color(1.0, 0.96, 0.86)
const COR_DA_HASTE := Color(0.78, 0.55, 0.25)

static var _malhas := {}


## O contorno em pixels: `tamanho` de comprimento, girado `angulo` radianos, com a base em `base`.
static func contorno(base: Vector2, tamanho: float, angulo: float) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	for p: Vector2 in CONTORNO:
		pontos.append(base + (Vector2(p.x, -p.y) * tamanho).rotated(angulo))
	return pontos


## Malha 3D plana (dos dois lados), com a haste no meio; uma por cor, compartilhada.
static func malha(cor := COR_DA_PENA, brilho := 0.0) -> ArrayMesh:
	var chave := cor.to_html() + str(brilho)
	if _malhas.has(chave):
		return _malhas[chave]
	var pontos := PackedVector2Array(CONTORNO)
	var triangulos := Geometry2D.triangulate_polygon(pontos)
	var ferramenta := SurfaceTool.new()
	ferramenta.begin(Mesh.PRIMITIVE_TRIANGLES)
	ferramenta.set_normal(Vector3.BACK)
	for i in triangulos:
		ferramenta.add_vertex(Vector3(pontos[i].x, pontos[i].y, 0.0))
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.emission_enabled = brilho > 0.0
	material.emission = cor * brilho
	ferramenta.set_material(material)
	var resultado := ferramenta.commit()
	# A haste: uma tira fina do pé até perto da ponta.
	var haste := SurfaceTool.new()
	haste.begin(Mesh.PRIMITIVE_TRIANGLES)
	haste.set_normal(Vector3.BACK)
	for v in [Vector3(-0.015, -0.15, 0.005), Vector3(0.015, -0.15, 0.005), Vector3(0.0, 0.95, 0.005)]:
		haste.add_vertex(v)
	var cor_da_haste := StandardMaterial3D.new()
	cor_da_haste.albedo_color = COR_DA_HASTE
	cor_da_haste.cull_mode = BaseMaterial3D.CULL_DISABLED
	haste.set_material(cor_da_haste)
	haste.commit(resultado)
	_malhas[chave] = resultado
	return resultado

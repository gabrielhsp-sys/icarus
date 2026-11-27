extends CasoDeTeste
## Os dois olhos do modelo de Ícaro (malha Olhos do icaro_novo.glb) têm as faces viradas para fora.
## Um olho virado para dentro some pela frente e deixa ver a casca do contorno da cabeça.

const CENA := preload("res://assets/models/icaro_novo.glb")


func teste_os_dois_olhos_tem_as_normais_para_fora() -> void:
	var modelo := CENA.instantiate()
	var olhos: MeshInstance3D = modelo.find_child("Olhos", true, false)
	var pontos := PackedVector3Array()
	var normais := PackedVector3Array()
	for s in olhos.mesh.get_surface_count():
		var arrays := olhos.mesh.surface_get_arrays(s)
		pontos.append_array(arrays[Mesh.ARRAY_VERTEX])
		normais.append_array(arrays[Mesh.ARRAY_NORMAL])
	var meio := 0.0
	for p in pontos:
		meio += p.x
	meio /= pontos.size()
	for lado in [true, false]:
		var centro := Vector3.ZERO
		var n := 0
		for p in pontos:
			if (p.x < meio) == lado:
				centro += p
				n += 1
		centro /= n
		var para_fora := 0
		for i in pontos.size():
			if (pontos[i].x < meio) == lado and (pontos[i] - centro).dot(normais[i]) > 0.0:
				para_fora += 1
		verdadeiro(float(para_fora) / n > 0.9, "olho %s: %d de %d normais para fora" % ["x < meio" if lado else "x > meio", para_fora, n])
	modelo.free()

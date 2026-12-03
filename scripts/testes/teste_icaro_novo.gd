extends CasoDeTeste
## O Ícaro novo (assets/models/icaro_novo.glb, do Icaro.blend de 2026-11-27) com as animações antigas
## (decisão 1 de Gabriel, 2026-11-27): nenhuma malha com as faces viradas para dentro (as partes
## pretas do modelo novo) e os 5 clipes com o mesmo movimento dos clipes do icaro.glb, o oráculo:
## a mesma rotação, a mesma escala (o sinal sai junto com o espelho aplicado) e a translação antiga
## mais um deslocamento constante por peça (o pivô levado para a peça nova). Nenhuma pose nova.

const MODELO := "res://assets/models/icaro_novo.glb"
const ORACULO := "res://assets/models/icaro.glb"
const PECAS := ["Corpo", "Cabeça", "Asa_Dir", "Asa_Esq", "Braço_Dir", "Braço_Esq", "Perna_Dir", "Perna_Esq"]
const CLIPES := ["Parado", "Andar", "Subindo", "Caindo", "Planar"]
## Parte da malha com a ordem dos vértices de acordo com as normais. Caixas finas com sombreado
## suave (a sola, a fivela) ficam perto de 90% só pela média das normais nos cantos; a malha
## espelhada sem recálculo fica em 0%, e a de faces misturadas, perto de 50%.
const ORDEM_MINIMA := 0.85
const AMOSTRAS_POR_SEGUNDO := 120.0
const LIMITE_DO_GIRO := 0.5   ## graus entre a peça antiga e a nova no mesmo instante
const LIMITE_DO_RESTO := 0.5  ## escala: % da escala; translação: centésimos da unidade do pai


func teste_nenhuma_malha_tem_as_faces_viradas_para_dentro() -> void:
	var modelo := (load(MODELO) as PackedScene).instantiate()
	var malhas := modelo.find_children("*", "MeshInstance3D", true, false)
	verdadeiro(malhas.size() >= PECAS.size(), "o modelo tem %d malhas" % malhas.size())
	for malha: MeshInstance3D in malhas:
		var fracao := fracao_na_ordem_das_normais(malha.mesh)
		verdadeiro(fracao >= ORDEM_MINIMA, "%s: %.0f%% dos triângulos na ordem das normais" % [malha.name, 100.0 * fracao])
	modelo.free()


func teste_os_clipes_sao_os_antigos_sobre_o_repouso_novo() -> void:
	var novo := (load(MODELO) as PackedScene).instantiate()
	var antigo := (load(ORACULO) as PackedScene).instantiate()
	var tocador_novo: AnimationPlayer = novo.get_node("AnimationPlayer")
	var tocador_antigo: AnimationPlayer = antigo.get_node("AnimationPlayer")
	for clipe: String in CLIPES:
		verdadeiro(tocador_novo.has_animation(clipe), "o modelo novo tem o clipe %s" % clipe)
		if not tocador_novo.has_animation(clipe):
			continue
		var a := tocador_antigo.get_animation(clipe)
		var n := tocador_novo.get_animation(clipe)
		igual(n.get_track_count(), a.get_track_count(), "%s: mesmo número de trilhas" % clipe)
		quase_igual(n.length, a.length, "%s: mesma duração" % clipe)
		for t in a.get_track_count():
			var caminho := a.track_get_path(t)
			var tipo := a.track_get_type(t)
			var u := n.find_track(caminho, tipo)
			verdadeiro(u >= 0, "%s: trilha %s no modelo novo" % [clipe, caminho])
			if u < 0:
				continue
			# o importador do Godot enxuga as chaves de cada arquivo; compara o movimento amostrado
			var pior := 0.0
			var deslocamento := Vector3.ZERO
			var passos := int(ceil(a.length * AMOSTRAS_POR_SEGUNDO))
			for k in passos + 1:
				var tempo := minf(a.length, k / AMOSTRAS_POR_SEGUNDO)
				match tipo:
					Animation.TYPE_ROTATION_3D:
						var qa := a.rotation_track_interpolate(t, tempo)
						var qn := n.rotation_track_interpolate(u, tempo)
						pior = maxf(pior, rad_to_deg(qa.angle_to(qn)))
					Animation.TYPE_SCALE_3D:
						var sa := a.scale_track_interpolate(t, tempo).abs()
						var sn := n.scale_track_interpolate(u, tempo).abs()
						pior = maxf(pior, (sn - sa).length() / sa.length() * 100.0)
					Animation.TYPE_POSITION_3D:
						var d := n.position_track_interpolate(u, tempo) - a.position_track_interpolate(t, tempo)
						if k == 0:
							deslocamento = d
						pior = maxf(pior, (d - deslocamento).length() * 100.0)
			var limite := LIMITE_DO_GIRO if tipo == Animation.TYPE_ROTATION_3D else LIMITE_DO_RESTO
			verdadeiro(pior < limite, "%s %s (%s): o mesmo movimento (diferença %.4f)" % [clipe, caminho, tipo, pior])
	novo.free()
	antigo.free()


## Godot desenha a face da frente com os vértices no sentido horário: o produto vetorial das arestas
## aponta contra a normal do vértice.
static func fracao_na_ordem_das_normais(malha: Mesh) -> float:
	var na_ordem := 0
	var total := 0
	for s in malha.get_surface_count():
		var arrays := malha.surface_get_arrays(s)
		var pontos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normais: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for i in range(0, indices.size(), 3):
			var a := pontos[indices[i]]
			var face := (pontos[indices[i + 1]] - a).cross(pontos[indices[i + 2]] - a)
			var n := normais[indices[i]] + normais[indices[i + 1]] + normais[indices[i + 2]]
			total += 1
			if face.dot(n) < 0.0:
				na_ordem += 1
	return float(na_ordem) / maxi(1, total)

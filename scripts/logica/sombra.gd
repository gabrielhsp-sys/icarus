class_name Sombra
extends RefCounted
## O teste de sombra da batalha do chefe (docs/REWORK.md, G-030): um raio do ponto em direção ao
## Sol; se bater numa cobertura a até `alcance` metros, o ponto está protegido da luz. As
## coberturas são caixas (AABB) no mundo: as mesmas que desenham a sombra na tela
## (scripts/chefe/faz_sombra.gd). Na subida não há sombra.


## rumo_ao_sol: direção do ponto até o Sol (o contrário da direção da luz). `alcance`: só o que
## faz sombra a até isto protege (G-029 e G-035: a de uma plataforma lá em cima, às vezes fora da
## tela, não); INF = qualquer distância.
static func na_sombra(ponto: Vector3, rumo_ao_sol: Vector3, caixas: Array, alcance := INF) -> bool:
	for caixa: AABB in caixas:
		if is_inf(alcance):
			if caixa.intersects_ray(ponto, rumo_ao_sol) != null:
				return true
		elif caixa.intersects_segment(ponto, ponto + rumo_ao_sol * alcance) != null:
			return true
	return false

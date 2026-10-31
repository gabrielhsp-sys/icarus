class_name Sombra
extends RefCounted
## O teste de sombra (docs/REWORK.md, mecânica central): um raio do ponto em direção ao Sol; se
## bater em alguma coisa que faz sombra, o ponto está protegido. As coisas são caixas (AABB) no
## mundo: as mesmas que, no jogo, desenham a sombra na tela (scripts/efeitos/faz_sombra.gd).


## rumo_ao_sol: direção do ponto até o Sol (o contrário da direção da luz).
static func na_sombra(ponto: Vector3, rumo_ao_sol: Vector3, caixas: Array) -> bool:
	for caixa: AABB in caixas:
		if caixa.intersects_ray(ponto, rumo_ao_sol) != null:
			return true
	return false


## Linha de visão (guardas): alguma caixa corta o segmento entre os dois pontos?
static func visao_bloqueada(de: Vector3, ate: Vector3, caixas: Array) -> bool:
	for caixa: AABB in caixas:
		if caixa.intersects_segment(de, ate) != null:
			return true
	return false

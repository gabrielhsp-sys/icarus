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


## Linha de visão (guardas): alguma caixa corta o segmento entre os dois pontos? `folga` engrossa
## as caixas no plano do jogo (x e y): a flecha do guarda tem espessura, e um raio fino passava
## raspando a quina de uma plataforma em que a flecha batia (G-027).
static func visao_bloqueada(de: Vector3, ate: Vector3, caixas: Array, folga := 0.0) -> bool:
	for caixa: AABB in caixas:
		var grossa := AABB(caixa.position - Vector3(folga, folga, 0.0), caixa.size + Vector3(2.0 * folga, 2.0 * folga, 0.0))
		if grossa.intersects_segment(de, ate) != null:
			return true
	return false

class_name TiposDeInimigo
extends RefCounted
## Os inimigos de cada fase (G-028, tabela em docs/REWORK.md): quantas flechas de Ícaro cada um
## aguenta, quantas dracmas dá e a elite (borda dourada, mais resistente, mais dracmas, a partir
## da Cidade). Os números ficam em Ajustes.


static func flechas(tipo: String, elite: bool) -> int:
	var base: int = Ajustes.FLECHAS_POR_INIMIGO[tipo]
	return base + (maxi(1, roundi(base * (Ajustes.VIDA_DA_ELITE - 1.0))) if elite else 0)


static func dracmas(tipo: String, elite: bool) -> int:
	var base: int = Ajustes.DRACMAS_POR_INIMIGO[tipo]
	return base * Ajustes.DRACMAS_DA_ELITE if elite else base


## A vida de um inimigo novo do tipo: o guarda com escudo bloqueia de frente; a fênix renasce
## uma vez (com RENASCIMENTO_DA_FENIX flechas).
static func vida(tipo: String, elite: bool) -> VidaDoInimigo:
	var renasce: int = Ajustes.RENASCIMENTO_DA_FENIX if tipo == "fenix" else 0
	return VidaDoInimigo.new(flechas(tipo, elite), tipo == "guarda_com_escudo", renasce)


static func chance_de_elite(fase: int) -> float:
	return Ajustes.CHANCE_DE_ELITE_POR_FASE[fase]

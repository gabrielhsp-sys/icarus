class_name Finais
extends RefCounted
## Os dois finais (docs/REWORK.md, "Chefe Sol"). O que decide é quantas relíquias de Dédalo
## estão guardadas quando a supernova do Sol vem: sem as 3, Ícaro cai a um golpe da vitória (o
## final verdadeiro, o mito); com as 3, ele aguenta, vence e ganha as asas de ouro (o final
## secreto). NENHUM é a partida que acabou antes (Ícaro caiu ou ficou sem penas).

enum Final { NENHUM, VERDADEIRO, SECRETO }

const RELIQUIAS_PARA_O_SECRETO := 3
const CENAS := {
	Final.VERDADEIRO: "res://scenes/cutscene/cutscene_final.tscn",
	Final.SECRETO: "res://scenes/cutscene/voo_livre.tscn",
}


## As relíquias protegem as penas na supernova?
static func aguenta_a_supernova(reliquias: int) -> bool:
	return reliquias >= RELIQUIAS_PARA_O_SECRETO


## O final de quem chega à supernova com estas relíquias.
static func qual(reliquias: int) -> Final:
	return Final.SECRETO if aguenta_a_supernova(reliquias) else Final.VERDADEIRO


## A cena de cada final.
static func cena(final: Final) -> String:
	return CENAS.get(final, "")

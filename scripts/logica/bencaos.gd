class_name Bencaos
extends RefCounted
## As bênçãos do Olimpo da partida (docs/REWORK.md): o altar oferece algumas, sem repetir e sem
## as que Ícaro já tem; a escolhida dura até o fim da partida. Desde G-028, 10 bênçãos: as 5 da
## etapa 1, Éolo e uma variação de Hermes, Ártemis, Atena e Poseidon. A raridade pesa no sorteio
## (Ajustes.PESO_DA_RARIDADE): a comum sai mais que a rara, que sai mais que a épica. O enum se
## chama Deus por história; cada valor é uma bênção (o deus que a dá está em Textos.DEUSES).

enum Deus { HERMES, ZEUS, ARTEMIS, ATENA, POSEIDON, EOLO, SANDALIAS_DE_HERMES, FLECHA_DE_ARTEMIS,
	PENA_DE_ATENA, MARE_DE_POSEIDON }
enum Raridade { COMUM, RARA, EPICA }

const RARIDADE := {
	Deus.HERMES: Raridade.COMUM,
	Deus.ARTEMIS: Raridade.COMUM,
	Deus.SANDALIAS_DE_HERMES: Raridade.COMUM,
	Deus.MARE_DE_POSEIDON: Raridade.COMUM,
	Deus.POSEIDON: Raridade.RARA,
	Deus.ZEUS: Raridade.RARA,
	Deus.EOLO: Raridade.RARA,
	Deus.FLECHA_DE_ARTEMIS: Raridade.RARA,
	Deus.ATENA: Raridade.EPICA,
	Deus.PENA_DE_ATENA: Raridade.EPICA,
}

## Sorte (Oficina de Dédalo): multiplica o peso das raras e das épicas no sorteio; 1 = sem sorte a mais.
var sorte := 1.0
var _escolhidas: Array = []


## Sorteia `quantas` bênçãos diferentes entre as que Ícaro ainda não tem.
func sortear_oferta(sorteio: RandomNumberGenerator, quantas: int) -> Array:
	var livres := []
	for deus in Deus.values():
		if not deus in _escolhidas:
			livres.append(deus)
	var oferta := []
	while oferta.size() < quantas and not livres.is_empty():
		oferta.append(livres.pop_at(_sortear_com_peso(sorteio, livres, sorte)))
	return oferta


## Índice de uma bênção da lista, com o peso da raridade.
static func _sortear_com_peso(sorteio: RandomNumberGenerator, lista: Array, sorte_ := 1.0) -> int:
	var total := 0.0
	for deus in lista:
		total += _peso(deus, sorte_)
	var x := sorteio.randf() * total
	for i in lista.size():
		x -= _peso(lista[i], sorte_)
		if x <= 0.0:
			return i
	return lista.size() - 1


static func _peso(deus: Deus, sorte_: float) -> float:
	var peso: float = Ajustes.PESO_DA_RARIDADE[RARIDADE[deus]]
	return peso if RARIDADE[deus] == Raridade.COMUM else peso * sorte_


func escolher(deus: Deus) -> void:
	if not deus in _escolhidas:
		_escolhidas.append(deus)


func tem(deus: Deus) -> bool:
	return deus in _escolhidas


func escolhidas() -> Array:
	return _escolhidas.duplicate()

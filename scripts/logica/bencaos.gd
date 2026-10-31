class_name Bencaos
extends RefCounted
## As bênçãos do Olimpo da partida (docs/REWORK.md): o altar oferece algumas, sem repetir e sem
## as que Ícaro já tem; a escolhida dura até o fim da partida.

enum Deus { HERMES, ZEUS, ARTEMIS, ATENA, POSEIDON }
enum Raridade { COMUM, RARA, EPICA }

## Raridade de cada bênção: por enquanto só um dado, sem efeito diferente.
const RARIDADE := {
	Deus.HERMES: Raridade.COMUM,
	Deus.ARTEMIS: Raridade.COMUM,
	Deus.POSEIDON: Raridade.RARA,
	Deus.ZEUS: Raridade.RARA,
	Deus.ATENA: Raridade.EPICA,
}

var _escolhidas: Array = []


## Sorteia `quantas` bênçãos diferentes entre as que Ícaro ainda não tem.
func sortear_oferta(sorteio: RandomNumberGenerator, quantas: int) -> Array:
	var livres := []
	for deus in Deus.values():
		if not deus in _escolhidas:
			livres.append(deus)
	var oferta := []
	while oferta.size() < quantas and not livres.is_empty():
		oferta.append(livres.pop_at(sorteio.randi_range(0, livres.size() - 1)))
	return oferta


func escolher(deus: Deus) -> void:
	if not deus in _escolhidas:
		_escolhidas.append(deus)


func tem(deus: Deus) -> bool:
	return deus in _escolhidas


func escolhidas() -> Array:
	return _escolhidas.duplicate()

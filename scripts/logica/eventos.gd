class_name Eventos
extends RefCounted
## Eventos sorteados a cada partida (G-028, docs/REWORK.md): um altar de bênção por fase, lojas de
## Hermes, baús de Dédalo, ventania e tempestade de Zeus (só no Céu). Cada evento fica num pedaço
## (na entrada dele), um evento por pedaço, nunca no primeiro pedaço da fase. O altar de Creta
## fica no pedaço do meio (o tutorial ensina o altar ali). Probabilidades em Ajustes.


## Devolve [{"tipo", "fase", "pedaco"}, ...]: tipo "altar", "loja", "bau", "ventania" ou
## "tempestade"; pedaço = índice dentro da fase (0 a pedacos_por_fase - 1).
static func sortear(sorteio: RandomNumberGenerator, pedacos_por_fase: int) -> Array:
	var eventos := []
	var livres := []   ## por fase, os pedaços ainda sem evento
	for fase in 5:
		livres.append(range(1, pedacos_por_fase))
	# Altar: o de Creta no meio; os outros num pedaço sorteado.
	for fase in 5:
		var pedaco := floori(pedacos_por_fase / 2.0) if fase == 0 else _pegar(sorteio, livres[fase])
		livres[fase].erase(pedaco)
		eventos.append({"tipo": "altar", "fase": fase, "pedaco": pedaco})
	# Lojas: em fases diferentes, fora de Creta.
	var fases_da_loja := [1, 2, 3, 4]
	for i in mini(Ajustes.LOJAS_POR_PARTIDA, fases_da_loja.size()):
		var fase: int = fases_da_loja.pop_at(sorteio.randi_range(0, fases_da_loja.size() - 1))
		eventos.append({"tipo": "loja", "fase": fase, "pedaco": _pegar(sorteio, livres[fase])})
	for fase in range(1, 5):
		if sorteio.randf() < Ajustes.CHANCE_DE_BAU_POR_FASE:
			_por(sorteio, eventos, livres, "bau", fase)
		if fase < 4 and sorteio.randf() < Ajustes.CHANCE_DE_VENTANIA_POR_FASE:
			_por(sorteio, eventos, livres, "ventania", fase)
	if sorteio.randf() < Ajustes.CHANCE_DE_TEMPESTADE:
		_por(sorteio, eventos, livres, "tempestade", 4)
	return eventos


static func _por(sorteio: RandomNumberGenerator, eventos: Array, livres: Array, tipo: String, fase: int) -> void:
	if livres[fase].is_empty():
		return
	eventos.append({"tipo": tipo, "fase": fase, "pedaco": _pegar(sorteio, livres[fase])})


## Tira e devolve um pedaço livre sorteado.
static func _pegar(sorteio: RandomNumberGenerator, livres: Array) -> int:
	return livres.pop_at(sorteio.randi_range(0, livres.size() - 1))

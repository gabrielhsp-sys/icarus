class_name LojaDeHermes
extends RefCounted
## A loja de Hermes (G-028, glossário de REWORK.md): vende, por dracmas, uma bênção, uma engenhoca
## e penas. Não oferece o que Ícaro já tem. Cada item se vende uma vez. Preços em Ajustes.

enum Resultado { COMPRADO, SEM_DRACMAS, VENDIDO }

## [{"tipo": "bencao" | "engenhoca" | "penas", "deus" | "engenhoca" | "quantas", "preco", "vendido"}]
var oferta: Array = []


func _init(sorteio: RandomNumberGenerator, bencaos: Bencaos, engenhocas: Engenhocas) -> void:
	var deuses := bencaos.sortear_oferta(sorteio, 1)
	if not deuses.is_empty():
		oferta.append({"tipo": "bencao", "deus": deuses[0], "preco": preco_da_bencao(Bencaos.RARIDADE[deuses[0]]), "vendido": false})
	var faltando := engenhocas.faltando()
	if not faltando.is_empty():
		var tipo: Engenhocas.Tipo = faltando[sorteio.randi_range(0, faltando.size() - 1)]
		oferta.append({"tipo": "engenhoca", "engenhoca": tipo, "preco": Ajustes.PRECO_DA_ENGENHOCA, "vendido": false})
	oferta.append({"tipo": "penas", "quantas": Ajustes.PENAS_NA_LOJA, "preco": Ajustes.PRECO_DAS_PENAS, "vendido": false})


static func preco_da_bencao(raridade: Bencaos.Raridade) -> int:
	return Ajustes.PRECO_DA_BENCAO[raridade]


## Compra o item `indice` com `dracmas` na mão. Quem chama desconta e entrega o item.
func comprar(indice: int, dracmas: int) -> Resultado:
	var item: Dictionary = oferta[indice]
	if item["vendido"]:
		return Resultado.VENDIDO
	if dracmas < item["preco"]:
		return Resultado.SEM_DRACMAS
	item["vendido"] = true
	return Resultado.COMPRADO

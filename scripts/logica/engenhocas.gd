class_name Engenhocas
extends RefCounted
## As engenhocas de Dédalo da partida (docs/REWORK.md): dois espaços, Q e E. A achada num baú
## vai para o primeiro espaço livre; usar uma começa o tempo de recarga dela.

enum Tipo { NENHUMA, GANCHO, ESCUDO_DE_BRONZE, MOLA, BONECO_DE_CERA }   ## mola e boneco: G-028

const Q := 0
const E := 1

var _recargas: Dictionary
var _espacos: Array = [Tipo.NENHUMA, Tipo.NENHUMA]
var _restante: Array = [0.0, 0.0]


## recargas: segundos de recarga de cada tipo (Ajustes.RECARGA_DAS_ENGENHOCAS).
func _init(recargas: Dictionary) -> void:
	_recargas = recargas


## Põe a engenhoca no primeiro espaço livre e devolve qual (Q ou E).
func receber(tipo: Tipo) -> int:
	if tipo in _espacos:
		return -1
	for espaco in _espacos.size():
		if _espacos[espaco] == Tipo.NENHUMA:
			_espacos[espaco] = tipo
			return espaco
	return -1


func no_espaco(espaco: int) -> Tipo:
	return _espacos[espaco]


## As engenhocas que Ícaro ainda não tem e que cabem (o baú e a loja sorteiam uma delas).
func faltando() -> Array:
	var lista := []
	if not Tipo.NENHUMA in _espacos:
		return lista   # G-028: com Q e E ocupados, não cabe outra (o baú e a loja não dão)
	for tipo in _recargas:
		if not tipo in _espacos:
			lista.append(tipo)
	return lista


## Usa a engenhoca do espaço, se ela estiver pronta: devolve o tipo usado (quem chama faz o
## efeito) e começa a recarga. Vazia ou recarregando, devolve NENHUMA.
func usar(espaco: int) -> Tipo:
	var tipo: Tipo = _espacos[espaco]
	if tipo == Tipo.NENHUMA or _restante[espaco] > 0.0:
		return Tipo.NENHUMA
	_restante[espaco] = _recargas[tipo]
	return tipo


func avancar(delta: float) -> void:
	for espaco in _restante.size():
		_restante[espaco] = maxf(0.0, _restante[espaco] - delta)


func recarga_restante(espaco: int) -> float:
	return _restante[espaco]


## 0 = pronta, 1 = acabou de ser usada (o HUD desenha isto).
func fracao_da_recarga(espaco: int) -> float:
	var tipo: Tipo = _espacos[espaco]
	if tipo == Tipo.NENHUMA:
		return 0.0
	return _restante[espaco] / _recargas[tipo]


## Tem engenhoca no espaço e ela não está recarregando.
func pronta(espaco: int) -> bool:
	return _espacos[espaco] != Tipo.NENHUMA and _restante[espaco] <= 0.0

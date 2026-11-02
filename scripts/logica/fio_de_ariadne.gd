class_name FioDeAriadne
extends RefCounted
## Fio de Ariadne (docs/REWORK.md): numa queda para fora da tela, puxa Ícaro de volta para a
## última plataforma segura e gasta um carretel. A partida começa com 1; a Oficina pode dar mais.

var _carreteis: int


func _init(carreteis_: int) -> void:
	_carreteis = carreteis_


func carreteis() -> int:
	return _carreteis


## Ícaro caiu para fora da tela: se houver carretel, gasta um e devolve true (o fio puxa).
## Maré de Poseidon (G-028): carretéis a mais.
func ganhar(quantos: int) -> void:
	_carreteis += quantos


func salvar_da_queda() -> bool:
	if _carreteis <= 0:
		return false
	_carreteis -= 1
	return true

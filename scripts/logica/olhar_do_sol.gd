class_name OlharDoSol
extends RefCounted
## O olhar do Sol, um ataque do chefe (docs/REWORK.md, G-030): calmo, depois o aviso (tela dourada
## e som crescente), depois a explosão de luz. O relógio é um CicloAnunciado; aqui fica o que é
## só do olhar: na explosão, a primeira vez na luz é um golpe (ou Atena bloqueia). Quem chama
## passa o tempo (avancar) e, durante a explosão, se Ícaro está na luz (exposto). Com intervalo
## INF o olhar só vem quando alguém o chama (forcar): é assim que o chefe usa.

enum Estado { CALMO, AVISO, EXPLOSAO }   ## a mesma ordem de CicloAnunciado.Estado
enum Efeito { NADA, GOLPE, BLOQUEADO_POR_ATENA }

## Quantos olhares a bênção de Atena ainda bloqueia.
var bloqueios_de_atena := 0
var _ciclo: CicloAnunciado
var _olhar_ja_resolvido := -1   ## a volta do relógio em que já houve golpe ou bloqueio


func _init(intervalo: float, aviso: float, explosao: float) -> void:
	_ciclo = CicloAnunciado.new(intervalo, aviso, explosao)


func estado() -> Estado:
	return _ciclo.estado() as Estado


func avancar(delta: float) -> void:
	_ciclo.avancar(delta)


## Começa o aviso agora.
func forcar() -> void:
	_ciclo.forcar()


## Fração do estado atual que já passou (0 a 1), para o aviso crescer na tela.
func fracao() -> float:
	return _ciclo.fracao()


## Chamado a cada quadro com "Ícaro está na luz direta?". Na explosão, a primeira vez na luz é
## um golpe (ou Atena bloqueia); o resto do mesmo olhar não acerta de novo.
func exposto(na_luz: bool) -> Efeito:
	if estado() != Estado.EXPLOSAO or not na_luz or _olhar_ja_resolvido == _ciclo.voltas():
		return Efeito.NADA
	_olhar_ja_resolvido = _ciclo.voltas()
	if bloqueios_de_atena > 0:
		bloqueios_de_atena -= 1
		return Efeito.BLOQUEADO_POR_ATENA
	return Efeito.GOLPE

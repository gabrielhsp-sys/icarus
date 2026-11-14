class_name Conquistas
extends RefCounted
## Conquistas (docs/REWORK.md, "Fora da partida"): cada uma dá penas douradas uma vez só e fica
## guardada entre partidas em user://conquistas.cfg. Quem diz que uma partida cumpriu uma
## conquista é Feitos. A lista e as penas de cada uma são proposta (G-048).

const CAMINHO_PADRAO := "user://conquistas.cfg"
const SECAO := "conquistas"
const LISTA := [
	{"id": "primeiro_voo", "nome": "Primeiro voo", "descricao": "Chegue à Cidade.", "penas": 5},
	{"id": "acima_das_nuvens", "nome": "Acima das nuvens", "descricao": "Chegue às Nuvens.", "penas": 10},
	{"id": "perto_do_sol", "nome": "Perto do Sol", "descricao": "Chegue ao Céu.", "penas": 15},
	{"id": "cara_a_cara", "nome": "Cara a cara", "descricao": "Chegue ao Sol.", "penas": 20},
	{"id": "o_mito", "nome": "O mito", "descricao": "Veja como a história termina.", "penas": 30},
	{"id": "asas_de_ouro", "nome": "Asas de ouro", "descricao": "Mude o fim da história.", "penas": 50},
	{"id": "herdeiro_de_dedalo", "nome": "Herdeiro de Dédalo", "descricao": "Guarde as 3 relíquias de Dédalo.", "penas": 25},
	{"id": "mira_de_artemis", "nome": "Mira de Ártemis", "descricao": "Derrube 25 inimigos numa partida.", "penas": 10},
	{"id": "intocado", "nome": "Intocado", "descricao": "Passe uma fase inteira sem levar golpe.", "penas": 15},
	{"id": "fio_da_meada", "nome": "Fio da meada", "descricao": "Seja salvo pelo fio de Ariadne.", "penas": 5},
	{"id": "bom_fregues", "nome": "Bom freguês", "descricao": "Compre na loja de Hermes.", "penas": 5},
	{"id": "abencoado", "nome": "Abençoado", "descricao": "Tenha 4 bênçãos numa partida.", "penas": 10},
]

var _ganhas: Array = []


## A conquista da lista, ou {} se o id não existe.
static func de(id: String) -> Dictionary:
	for conquista: Dictionary in LISTA:
		if conquista["id"] == id:
			return conquista
	return {}


## Ganha a conquista; devolve true só na primeira vez (é quando ela dá as penas douradas).
func ganhar(id: String) -> bool:
	if de(id).is_empty() or id in _ganhas:
		return false
	_ganhas.append(id)
	return true


func tem(id: String) -> bool:
	return id in _ganhas


func quantas() -> int:
	return _ganhas.size()


func salvar(caminho := CAMINHO_PADRAO) -> Error:
	var arquivo := ConfigFile.new()
	for conquista: Dictionary in LISTA:
		arquivo.set_value(SECAO, conquista["id"], conquista["id"] in _ganhas)
	return arquivo.save(caminho)


static func ler(caminho := CAMINHO_PADRAO) -> Conquistas:
	var conquistas := Conquistas.new()
	var arquivo := ConfigFile.new()
	if arquivo.load(caminho) != OK:
		return conquistas
	for conquista: Dictionary in LISTA:
		if arquivo.get_value(SECAO, conquista["id"], false):
			conquistas.ganhar(conquista["id"])
	return conquistas

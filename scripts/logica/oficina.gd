class_name Oficina
extends RefCounted
## Oficina de Dédalo (docs/REWORK.md, "Fora da partida"): melhorias permanentes compradas com
## penas douradas (a moeda permanente, ganha nas partidas e nas conquistas). Fica guardada entre
## partidas em user://oficina.cfg. Sem nenhuma melhoria, o jogo é exatamente o de antes: cada
## efeito no nível 0 é neutro. A lista, os preços e o quanto cada nível vale são proposta (G-047).

enum Resultado { COMPRADA, FALTAM_PENAS, NO_MAXIMO }

const CAMINHO_PADRAO := "user://oficina.cfg"
const SECAO := "oficina"
const SECAO_DAS_MELHORIAS := "melhorias"
## id → preço de cada nível (o tamanho da lista é o nível máximo) e quanto cada nível vale.
const MELHORIAS := {
	"pulo": {"precos": [10, 20, 35], "por_nivel": 0.04},          ## salto 4% mais forte por nível
	"velocidade": {"precos": [10, 20, 35], "por_nivel": 0.05},    ## 5% mais rápido para os lados
	"flechas": {"precos": [10, 20, 35], "por_nivel": 0.08},       ## 8% menos tempo entre flechas
	"vida": {"precos": [20, 45], "por_nivel": 1.0},               ## uma pena a mais no começo
	"carretel": {"precos": [25], "por_nivel": 1.0},               ## um carretel a mais no começo
	"bencao_inicial": {"precos": [30], "por_nivel": 1.0},         ## começa com uma bênção comum sorteada
	"sorte": {"precos": [15, 30], "por_nivel": 0.25},             ## bênçãos raras e épicas saem 25% mais
}
## Penas douradas de uma partida.
const METROS_POR_PENA := 50.0
const PENAS_POR_CHEGAR_AO_CHEFE := 5
const PENAS_POR_FINAL := {Finais.Final.NENHUM: 0, Finais.Final.VERDADEIRO: 20, Finais.Final.SECRETO: 40}

var penas_douradas := 0
var _niveis := {}


func nivel(id: String) -> int:
	return _niveis.get(id, 0)


func nivel_maximo(id: String) -> int:
	return (MELHORIAS[id]["precos"] as Array).size() if MELHORIAS.has(id) else 0


## O preço do próximo nível; -1 se já está no máximo (ou a melhoria não existe).
func preco(id: String) -> int:
	if not MELHORIAS.has(id) or nivel(id) >= nivel_maximo(id):
		return -1
	return MELHORIAS[id]["precos"][nivel(id)]


func ganhar(penas: int) -> void:
	penas_douradas += maxi(0, penas)


func comprar(id: String) -> Resultado:
	var quanto := preco(id)
	if quanto < 0:
		return Resultado.NO_MAXIMO
	if penas_douradas < quanto:
		return Resultado.FALTAM_PENAS
	penas_douradas -= quanto
	_niveis[id] = nivel(id) + 1
	return Resultado.COMPRADA


# --- o que cada melhoria faz na partida (neutro no nível 0) -----------------------------------

func multiplicador_do_pulo() -> float:
	return 1.0 + nivel("pulo") * MELHORIAS["pulo"]["por_nivel"]


func multiplicador_da_velocidade() -> float:
	return 1.0 + nivel("velocidade") * MELHORIAS["velocidade"]["por_nivel"]


func multiplicador_do_intervalo_das_flechas() -> float:
	return 1.0 - nivel("flechas") * MELHORIAS["flechas"]["por_nivel"]


func penas_a_mais() -> int:
	return nivel("vida")


func carreteis_a_mais() -> int:
	return nivel("carretel")


func comeca_com_bencao() -> bool:
	return nivel("bencao_inicial") > 0


## Multiplica o peso das bênçãos raras e épicas no sorteio (1 = sem sorte a mais).
func sorte() -> float:
	return 1.0 + nivel("sorte") * MELHORIAS["sorte"]["por_nivel"]


## Quantas penas douradas uma partida dá: pela altura, por chegar ao chefe e pelo final.
static func penas_da_partida(altura: float, chegou_ao_chefe: bool, final: Finais.Final) -> int:
	return floori(maxf(0.0, altura) / METROS_POR_PENA) + (PENAS_POR_CHEGAR_AO_CHEFE if chegou_ao_chefe else 0) + PENAS_POR_FINAL[final]


func salvar(caminho := CAMINHO_PADRAO) -> Error:
	var arquivo := ConfigFile.new()
	arquivo.set_value(SECAO, "penas_douradas", penas_douradas)
	for id in MELHORIAS:
		arquivo.set_value(SECAO_DAS_MELHORIAS, id, nivel(id))
	return arquivo.save(caminho)


## Lê o arquivo; sem ele, ou com valores estragados, começa do zero sem quebrar.
static func ler(caminho := CAMINHO_PADRAO) -> Oficina:
	var oficina := Oficina.new()
	var arquivo := ConfigFile.new()
	if arquivo.load(caminho) != OK:
		return oficina
	oficina.penas_douradas = maxi(0, int(arquivo.get_value(SECAO, "penas_douradas", 0)))
	for id in MELHORIAS:
		oficina._niveis[id] = clampi(int(arquivo.get_value(SECAO_DAS_MELHORIAS, id, 0)), 0, oficina.nivel_maximo(id))
	return oficina

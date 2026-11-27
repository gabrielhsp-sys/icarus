class_name IconesDeEntrada
extends RefCounted
## Os ícones das teclas e do mouse (decisão I de 2026-11-16): Kenney, Input Prompts 1.5A, CC0
## (assets/interface/teclas/, créditos em docs/CREDITOS.md) para A, D, Q, E e o mouse; Espaço,
## Shift e Esc são teclas de cerâmica com a palavra (TeclaDeCeramica). Quem nunca jogou entende o
## comando pelo desenho da tecla. Os ícones vêm brancos; quem desenha (IconeDeTecla) pinta na paleta.

const PASTA := "res://assets/interface/teclas/"
## A ação do jogo -> os ícones que a mostram (na ordem em que aparecem).
const DAS_ACOES := {
	"andar": ["tecla_a", "tecla_d"],
	"pular": ["Espaço"],
	"asas": ["Espaço"],
	"planar": ["Espaço"],
	"atirar": ["mouse_esquerdo"],
	"dash": ["Shift"],
	"engenhoca": ["tecla_q", "tecla_e"],
	"engenhoca_q": ["tecla_q"],
	"engenhoca_e": ["tecla_e"],
	"pausar": ["Esc"],
	"voar": ["W", "A", "S", "D"],   # voo de ouro (2026-11-26): teclas de cerâmica com a letra (sem ícone Kenney de W e S aqui)
}
## Ações em que a tecla fica apertada (o desenho mostra a barra enchendo) e em que se aperta de novo.
const SEGURAR := ["planar", "pular"]
const DOBRAR := ["asas"]


static func textura(nome: String) -> Texture2D:
	var caminho := PASTA + nome + ".png"
	return load(caminho) if ResourceLoader.exists(caminho) else null


static func da_acao(acao: String) -> Array:
	return DAS_ACOES.get(acao, [])

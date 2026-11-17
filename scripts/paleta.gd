class_name Paleta
extends RefCounted
## A fonte única das cores do jogo (G-031, Grécia estilizada): terracota, mármore, azul do Egeu
## e dourado, mais os tons de apoio. O mundo 3D (materiais, luz, névoa), o céu (shader do fundo) e
## a interface (tema, painéis, HUD) leem daqui; nenhum outro script define cor de identidade.
## Os detalhes (céu em degradê por altura, névoa, contorno) são PROPOSTA (G-043).
##
## Regras: nada é branco puro nem preto puro (a luz mediterrânea não estoura e a sombra é azulada);
## vermelhão é só perigo; dourado é o Sol, a recompensa e o que é dos deuses.

# --- as quatro famílias ------------------------------------------------------------------
const TERRACOTA := Color("c8643c")
const TERRACOTA_ESCURA := Color("8f3d24")
const TERRACOTA_CLARA := Color("e39a6b")
const MARMORE := Color("efe6d2")
const MARMORE_VELHO := Color("d6c8a8")
const MARMORE_NA_SOMBRA := Color("a9a6c4")      ## sombra azulada, nunca cinza
const EGEU := Color("1f6f9c")
const EGEU_FUNDO := Color("12406b")
const EGEU_CLARO := Color("5fb4d0")
const DOURADO := Color("f0b232")
const DOURADO_CLARO := Color("ffdd8a")
const DOURADO_ESCURO := Color("b07a1e")

# --- apoio ---------------------------------------------------------------------------------
const FIGURA_NEGRA := Color("1d1311")           ## o preto quente da cerâmica de figuras negras
const CREME := Color("f6e9c9")                  ## texto claro e engobe
const TINTA_DO_ECLIPSE := Color("9e8c9e")       ## no eclipse, a luz sobre o contorno e o bronze do Senhor do Sol (G-064)
const BRONZE := Color("b3742b")
const BRONZE_ESCURO := Color("6f4418")
const OLIVA := Color("6d7c3a")
const OLIVA_ESCURA := Color("3f4f2a")
const VINHO := Color("6b2a47")                  ## púrpura: épico, real
const VERMELHAO := Color("d8371f")              ## perigo: avisos de ataque, dano
const BRASA := Color("f0752a")                  ## fogo
const PELE_DE_PEDRA := Color("8d8296")          ## rocha dos penhascos
const NUVEM := Color("f1ece3")
const NUVEM_NA_SOMBRA := Color("b9b6d6")
const CONTORNO := Color("24130f")               ## traço de nanquim dos personagens e do cenário
const SOMBRA_DO_TOON := Color(0.6, 0.57, 0.78)  ## multiplica a cor na faixa escura: sombra azulada
const LUZ_DO_AVISO := Color("fffcf4")           ## o branco da telegrafia (decisão F/G/E, estilo Radiance): "vai sair agora"

# --- interface ------------------------------------------------------------------------------
const TEXTO := CREME
const TEXTO_ESCURO := FIGURA_NEGRA
const TEXTO_APAGADO := Color("b9a98a")
const PAINEL := TERRACOTA
const PAINEL_ESCURO := FIGURA_NEGRA
const DESTAQUE := DOURADO
const RARIDADE := [Color("f6e9c9"), Color("5fb4d0"), Color("f0b232")]   ## comum, rara, épica

## Materiais dos modelos por nome: um .glb com o material "marmore" recebe MARMORE (EstiloToon).
## É assim que os modelos seguem a paleta sem a cor ficar gravada no arquivo.
const MATERIAIS := {
	"marmore": MARMORE, "marmore_velho": MARMORE_VELHO, "marmore_na_sombra": MARMORE_NA_SOMBRA,
	"terracota": TERRACOTA, "terracota_escura": TERRACOTA_ESCURA, "terracota_clara": TERRACOTA_CLARA,
	"egeu": EGEU, "egeu_fundo": EGEU_FUNDO, "egeu_claro": EGEU_CLARO,
	"dourado": DOURADO, "dourado_claro": DOURADO_CLARO, "dourado_escuro": DOURADO_ESCURO,
	"figura_negra": FIGURA_NEGRA, "creme": CREME, "bronze": BRONZE, "bronze_escuro": BRONZE_ESCURO,
	"oliva": OLIVA, "oliva_escura": OLIVA_ESCURA, "vinho": VINHO, "vermelhao": VERMELHAO,
	"brasa": BRASA, "pedra": PELE_DE_PEDRA, "nuvem": NUVEM, "nuvem_na_sombra": NUVEM_NA_SOMBRA,
}

# --- o céu por altura (0 = chão de Creta … 1 = o Céu, perto do Sol) ---------------------------
## Cinco paradas, uma no MEIO de cada fase; entre elas a cor muda aos poucos (não há corte de
## fase). Do amanhecer de terracota sobre o Egeu, pelo azul do dia, ao dourado perto do Sol.
## Nenhuma chega perto do branco: é o que acaba com o estouro das fases altas.
const CEU_NO_ALTO := [Color("2b3f7e"), Color("2a6aae"), Color("1c5ca8"), Color("2458a6"), Color("e0a23a")]
const CEU_NO_MEIO := [Color("e9967a"), Color("7fb6d8"), Color("4e9bd2"), Color("5d9fd6"), Color("eaa04a")]
const CEU_NO_HORIZONTE := [Color("f6cf8e"), Color("ecdcb8"), Color("b6dbe6"), Color("c4d8ea"), Color("6f8fc4")]
const LUZ := [Color("ffe9c9"), Color("fff1dc"), Color("fff6e6"), Color("fff3de"), Color("ffe0a6")]
const LUZ_AMBIENTE := [Color("c9a7b4"), Color("b9c2d8"), Color("b4c6de"), Color("c2c8dc"), Color("d9bd9a")]
const NEVOA := [Color("f1c48f"), Color("dcd6c2"), Color("b9d6e2"), Color("dcd8d0"), Color("e3a85a")]
const PARTICULAS := [Color("f6e9c9", 0.45), Color("f6e9c9", 0.4), Color("ffffff", 0.4), Color("ffffff", 0.55), Color("ffdd8a", 0.6)]


## Mistura contínua entre as cinco paradas: `altura` de 0 a 1 da subida inteira.
static func por_altura(paradas: Array, altura: float) -> Color:
	var n := paradas.size()
	var x := clampf(altura, 0.0, 1.0) * n - 0.5     # parada i no meio da fase i
	var i := clampi(floori(x), 0, n - 1)
	var proxima := mini(i + 1, n - 1)
	return (paradas[i] as Color).lerp(paradas[proxima], smoothstep(0.0, 1.0, clampf(x - i, 0.0, 1.0)))


## A cor do material de um modelo pelo nome (ou `padrao`, se o nome não for da paleta). Aceita
## sufixos do Blender: "marmore.001" é "marmore".
static func do_material(nome: String, padrao: Color) -> Color:
	var chave := nome.get_slice(".", 0).to_lower()
	return MATERIAIS.get(chave, padrao)

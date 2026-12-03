class_name LinhaDeAviso
extends RefCounted
## A linha do aviso de ataque (G-032): do inimigo até onde o golpe vai. Regra pura, sem cena: a
## transformação de uma malha de 1 × 1 (x ao longo da linha, y na largura, de frente para a
## câmera) e a aparência conforme o aviso avança e a mira trava. Guardas, voadores e o chefe
## desenham com AvisoDeAtaque, que só aplica o que sai daqui.
##
## O defeito antigo: `Basis(giro).scaled(...)` escala nos eixos do MUNDO, não nos da malha já
## girada; a linha só ficava certa na vertical. Aqui os eixos da base são montados direto: a
## coluna x é a direção vezes o comprimento, a coluna y é a perpendicular vezes a largura.

const COMPRIMENTO_MINIMO := 0.01
## Decisão F (2026-11-16): uma linha fina e contínua, sem setas, tracejado nem segmentos. Seguindo:
## dourada, translúcida no começo e mais forte até o ataque. Travada: branca ("vai sair agora"),
## um pouco mais grossa. O shader põe um halo suave e um fio de nanquim para ler sobre o céu claro.
const COR_SEGUINDO := Paleta.DOURADO
const BORDA_SEGUINDO := Paleta.CONTORNO
const LARGURA_SEGUINDO := 0.07
const ALFA_NO_COMECO := 0.55
const ALFA_NO_FIM := 0.95
const COR_TRAVADA := Paleta.LUZ_DO_AVISO
const BORDA_TRAVADA := Paleta.CONTORNO
const LARGURA_TRAVADA := 0.1


class Aparencia:
	var cor := Color.WHITE
	var cor_da_borda := Color.BLACK
	var largura := 0.0
	var travada := false


## A transformação da malha de 1 × 1 para ela ir de `de` até `ate` com `largura` metros.
static func transformacao(de: Vector3, ate: Vector3, largura: float) -> Transform3D:
	var caminho := ate - de
	var comprimento := caminho.length()
	var direcao := caminho / comprimento if comprimento > COMPRIMENTO_MINIMO else Vector3.RIGHT
	comprimento = maxf(comprimento, COMPRIMENTO_MINIMO)
	var frente := Vector3.BACK                      # +z: para a câmera
	var de_lado := frente.cross(direcao)
	if de_lado.length_squared() < 0.000001:         # caminho apontado para a câmera: qualquer lado serve
		de_lado = Vector3.UP
	de_lado = de_lado.normalized()
	frente = direcao.cross(de_lado).normalized()
	return Transform3D(Basis(direcao * comprimento, de_lado * largura, frente), (de + ate) / 2.0)


## Como a linha aparece: `progresso` de 0 (o aviso começou) a 1 (o ataque sai); `travada` quando
## a mira parou de seguir o alvo.
static func aparencia(progresso: float, travada: bool) -> Aparencia:
	var a := Aparencia.new()
	a.travada = travada
	if travada:
		a.cor = COR_TRAVADA
		a.cor_da_borda = BORDA_TRAVADA
		a.largura = LARGURA_TRAVADA
	else:
		a.cor = Color(COR_SEGUINDO, lerpf(ALFA_NO_COMECO, ALFA_NO_FIM, clampf(progresso, 0.0, 1.0)))
		a.cor_da_borda = BORDA_SEGUINDO
		a.largura = LARGURA_SEGUINDO
	return a

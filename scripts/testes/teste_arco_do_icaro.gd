extends CasoDeTeste
## O arco de Ícaro (2026-11-26): o clique puxa o arco (o clipe Icaro_Arco) e a flecha sai na soltura
## do clipe, uma por puxada; segurar o clique puxa de novo depois do intervalo entre flechas.
## ArcoDoIcaro.new(soltura): pedir(intervalo) começa a puxada; avancar(delta) diz se soltou agora.

const SOLTURA := 0.55
const INTERVALO := 0.25
const QUADRO := 1.0 / 60.0


## Quantas solturas em `segundos`, avançando quadro a quadro e pedindo tiro a cada quadro em que
## `pede` (o clique segurado) devolve verdadeiro.
func _solturas(arco: ArcoDoIcaro, segundos: float, pede: Callable) -> int:
	var soltou := 0
	var t := 0.0
	while t < segundos - 0.0001:
		if pede.call(t):
			arco.pedir(INTERVALO)
		if arco.avancar(QUADRO):
			soltou += 1
		t += QUADRO
	return soltou


func teste_a_flecha_so_sai_na_soltura_do_clipe() -> void:
	var arco := ArcoDoIcaro.new(SOLTURA)
	verdadeiro(arco.pedir(INTERVALO), "o primeiro clique puxa")
	igual(_solturas(arco, SOLTURA - 0.05, func(_t: float) -> bool: return false), 0, "antes da soltura, nenhuma flecha")
	igual(_solturas(arco, 0.1, func(_t: float) -> bool: return false), 1, "na soltura, exatamente uma")
	igual(_solturas(arco, 2.0, func(_t: float) -> bool: return false), 0, "e nenhuma depois, sem outro clique")


func teste_um_clique_no_meio_da_puxada_nao_vira_segunda_flecha() -> void:
	var arco := ArcoDoIcaro.new(SOLTURA)
	arco.pedir(INTERVALO)
	igual(_solturas(arco, 0.2, func(_t: float) -> bool: return false), 0, "puxando")
	verdadeiro(not arco.pedir(INTERVALO), "o clique durante a puxada é ignorado")
	igual(_solturas(arco, 1.0, func(_t: float) -> bool: return false), 1, "uma flecha só")


func teste_segurar_o_clique_puxa_de_novo_depois_do_intervalo() -> void:
	var arco := ArcoDoIcaro.new(SOLTURA)
	# 0 a 0,55 s puxando, 0,55 a 0,8 s de intervalo, 0,8 a 1,35 s a segunda puxada, 1,6 a 2,15 s a terceira
	igual(_solturas(arco, 2.2, func(_t: float) -> bool: return true), 3, "três flechas em 2,2 s segurando")
	verdadeiro(not arco.puxando(), "aos 2,2 s espera o intervalo depois da terceira (2,15 s)")
	igual(_solturas(arco, 0.3, func(_t: float) -> bool: return true), 0, "a quarta puxada começa aos 2,4 s")
	verdadeiro(arco.puxando(), "e já puxa a quarta")


func teste_o_intervalo_curto_da_oficina_ainda_vale() -> void:
	var sem := ArcoDoIcaro.new(SOLTURA)
	var com := ArcoDoIcaro.new(SOLTURA)
	var flechas_sem := 0
	var flechas_com := 0
	var t := 0.0
	while t < 6.0:
		sem.pedir(INTERVALO)
		com.pedir(INTERVALO * 0.5)
		flechas_sem += 1 if sem.avancar(QUADRO) else 0
		flechas_com += 1 if com.avancar(QUADRO) else 0
		t += QUADRO
	verdadeiro(flechas_com > flechas_sem, "intervalo menor atira mais (%d contra %d)" % [flechas_com, flechas_sem])

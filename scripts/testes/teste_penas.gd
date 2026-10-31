extends CasoDeTeste
## Penas: a vida de Ícaro (docs/REWORK.md, glossário). Começa com 5; cada golpe arranca uma;
## uma pena solta repõe uma; sem nenhuma, a partida acaba.


func teste_comeca_com_cinco_e_cada_golpe_arranca_uma() -> void:
	var penas := Penas.new(5)
	igual(penas.atual(), 5, "no começo")
	penas.arrancar()
	igual(penas.atual(), 4, "depois de um golpe")


func teste_sem_penas_a_partida_acaba_e_nao_fica_negativo() -> void:
	var penas := Penas.new(2)
	penas.arrancar()
	verdadeiro(not penas.acabaram(), "com 1 pena ainda voa")
	penas.arrancar()
	verdadeiro(penas.acabaram(), "com 0 penas acabou")
	penas.arrancar()
	igual(penas.atual(), 0, "golpe sem penas")


func teste_pena_solta_repoe_uma_ate_o_maximo() -> void:
	var penas := Penas.new(5)
	penas.arrancar()
	penas.arrancar()
	verdadeiro(penas.repor(), "repôs com 3")
	igual(penas.atual(), 4, "3 + 1")
	penas.repor()
	verdadeiro(not penas.repor(), "cheio não repõe")
	igual(penas.atual(), 5, "não passa do máximo")


func teste_sem_penas_a_pena_solta_nao_levanta_icaro() -> void:
	var penas := Penas.new(1)
	penas.arrancar()
	verdadeiro(not penas.repor(), "já caiu")
	igual(penas.atual(), 0, "continua sem penas")

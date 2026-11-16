extends CasoDeTeste
## O aviso de conquista no topo da tela (PROPOSTA G-053, como o aviso do Minecraft): desce,
## fica, sobe sozinho; se vierem várias juntas, uma de cada vez, na ordem. Números fixos
## nestes testes: 0,4 s para entrar, 3 s parado, 0,4 s para sair.

const ENTRAR := 0.4
const PARADO := 3.0
const SAIR := 0.4


func _nova() -> FilaDeConquistas:
	return FilaDeConquistas.new(ENTRAR, PARADO, SAIR)


func teste_sem_conquista_nada_aparece() -> void:
	var fila := _nova()
	fila.avancar(1.0)
	igual(fila.mostrando(), "", "nada na tela")
	quase_igual(fila.descida(), 0.0, "o aviso fica escondido em cima")


func teste_a_conquista_desce_fica_e_sobe_sozinha() -> void:
	var fila := _nova()
	fila.entrar("primeiro_voo")
	igual(fila.mostrando(), "primeiro_voo", "aparece na hora")
	fila.avancar(0.2)
	quase_igual(fila.descida(), 0.5, "no meio da entrada, desceu metade")
	fila.avancar(0.2 + 1.0)
	quase_igual(fila.descida(), 1.0, "parado, todo à vista")
	fila.avancar(2.0 + 0.2)
	quase_igual(fila.descida(), 0.5, "no meio da saída, metade")
	fila.avancar(0.25)
	igual(fila.mostrando(), "", "foi embora sozinho em 3,8 s")


func teste_varias_juntas_uma_de_cada_vez_na_ordem() -> void:
	var fila := _nova()
	fila.entrar("primeiro_voo")
	fila.entrar("fio_da_meada")
	fila.entrar("bom_fregues")
	igual(fila.mostrando(), "primeiro_voo", "a primeira")
	igual(fila.esperando(), 2, "duas na fila")
	fila.avancar(ENTRAR + PARADO + SAIR + 0.01)
	igual(fila.mostrando(), "fio_da_meada", "depois a segunda")
	fila.avancar(ENTRAR + PARADO + SAIR + 0.01)
	igual(fila.mostrando(), "bom_fregues", "depois a terceira")
	fila.avancar(ENTRAR + PARADO + SAIR + 0.01)
	igual(fila.mostrando(), "", "e acabou")


func teste_a_mesma_conquista_nao_aparece_duas_vezes_seguidas() -> void:
	var fila := _nova()
	fila.entrar("primeiro_voo")
	fila.entrar("primeiro_voo")
	igual(fila.esperando(), 0, "repetida não entra na fila")


func teste_um_quadro_longo_nao_pula_a_proxima() -> void:
	# Um tropeço de 10 s (troca de cena) não some com as que esperavam: cada uma ainda aparece.
	var fila := _nova()
	fila.entrar("primeiro_voo")
	fila.entrar("o_mito")
	fila.avancar(10.0)
	igual(fila.mostrando(), "o_mito", "a segunda aparece depois do tropeço")


func teste_com_o_titulo_da_fase_na_tela_a_conquista_espera_para_descer() -> void:
	# Bloco 8 do polimento: o aviso não cobre o título da fase. Conquista que chega com a faixa da
	# fase na tela (chegar à Cidade, por exemplo) só desce quando a faixa some.
	var fila := _nova()
	fila.entrar("primeiro_voo")
	fila.avancar(1.0, true)
	quase_igual(fila.descida(), 0.0, "segurada, fica escondida")
	igual(fila.mostrando(), "primeiro_voo", "mas continua a próxima da fila")
	fila.avancar(ENTRAR, false)
	quase_igual(fila.descida(), 1.0, "a faixa saiu: desce inteira no tempo de entrar")


func teste_a_que_ja_desceu_nao_e_segurada() -> void:
	var fila := _nova()
	fila.entrar("primeiro_voo")
	fila.avancar(ENTRAR)
	fila.avancar(PARADO + SAIR + 0.01, true)
	igual(fila.mostrando(), "", "a que já estava na tela termina normalmente")

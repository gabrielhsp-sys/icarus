extends CasoDeTeste
## Regra de alcance: de uma plataforma, Ícaro chega à próxima com o salto automático e o
## controle no ar? Física fixa nestes testes (conta feita à mão): salto 9 m/s, gravidade
## 12 m/s² (altura máxima 3,375 m), 5 m/s para o lado com aceleração 25 m/s², a câmera deixa
## cair até 4,8 m abaixo do topo do salto, pula-pula multiplica o salto por 1,7.

var alcance := Alcance.new(9.0, 12.0, 5.0, 25.0, 4.8, 1.7)


func _p(tipo: String, x: float, y: float) -> Dictionary:
	return {"tipo": tipo, "x": x, "y": y}


func teste_sobe_dois_metros_em_linha_reta() -> void:
	verdadeiro(alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 0, 2)), "2 m acima")


func teste_nao_sobe_alem_da_altura_do_salto_com_folga_para_pousar() -> void:
	# altura máxima 3,375 m; com 0,4 m de folga, até 2,975 m
	verdadeiro(alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 0, 2.9)), "2,9 m acima")
	verdadeiro(not alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 0, 3.2)), "3,2 m acima")


func teste_alcance_lateral_depende_do_tempo_de_voo() -> void:
	# 2,5 m acima: voo de 1,132 s; parado no começo, anda 5,16 m (90% = 4,64 m); o pouso vale a
	# 1,0 m do centro da plataforma de destino (meia largura 1,5 m, 0,5 m para dentro): |dx| ≤ 5,64 m
	verdadeiro(alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 5.4, 2.5)), "5,4 m para o lado")
	verdadeiro(not alcance.alcanca(_p("fixa", 0, 0), _p("fixa", -6.0, 2.5)), "6 m para o lado")


func teste_pula_pula_alcanca_mais_alto() -> void:
	# 9 × 1,7 = 15,3 m/s: altura máxima 9,75 m
	verdadeiro(alcance.alcanca(_p("pula_pula", 0, 0), _p("fixa", 2, 7)), "7 m acima do pula-pula")
	verdadeiro(not alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 2, 7)), "7 m acima da fixa")


func teste_a_camera_nao_deixa_cair_muito_abaixo_do_topo_do_salto() -> void:
	# pula-pula: topo a 9,75 m; a câmera deixa cair até 4,8 m abaixo dele, então só a partir de 4,95 m
	verdadeiro(not alcance.alcanca(_p("pula_pula", 0, 0), _p("fixa", 1, 1)), "1 m acima do pula-pula")
	verdadeiro(alcance.alcanca(_p("pula_pula", 0, 0), _p("fixa", 1, 5.5)), "5,5 m acima do pula-pula")
	# salto normal: topo a 3,375 m; até 1,425 m abaixo da origem
	verdadeiro(alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 3, -1)), "1 m abaixo")
	verdadeiro(not alcance.alcanca(_p("fixa", 0, 0), _p("fixa", 3, -2)), "2 m abaixo")

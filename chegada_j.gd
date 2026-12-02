extends "res://campus.gd"
func _ready() -> void:
	_ambiente(true)
	_solido(Vector3(0,-0.5,0),Vector3(14,1,18),Color(0.32,0.44,0.54))
	_solido(Vector3(0,4,-10),Vector3(16,8,2),Color(0.35,0.4,0.5))
	_texto3d(self,"J",Vector3(0,5,-8.8),160,Color(0.4,0.9,1.0))
	_texto3d(self,"COMPUTAÇÃO",Vector3(0,3,-8.7),64,Color.WHITE)
	for x in [-6,6]:
		_poste(Vector3(x,0,-3))
		_solido(Vector3(x*1.2,1,0),Vector3(0.3,2,18),Color(0.3,0.4,0.5))
	_solido(Vector3(0,1,8.5),Vector3(14,2,0.3),Color(0.3,0.4,0.5))
	var jogador = preload("res://jogador.gd").new()
	jogador.position=Vector3(0,0.2,4)
	jogador.ponto_inicial=jogador.position
	jogador.caiu.connect(func(): get_node("/root/Viagem").registrar())
	add_child(jogador)
	var hud=preload("res://hud.gd").new()
	add_child(hud)
	hud._lbl_roupas.text = "BLOCO J — COMPUTAÇÃO"
	hud.toast("Você chegou ao bloco J! A aventura continua na próxima etapa.",3600)

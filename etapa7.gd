extends "res://campus.gd"
# Etapa 1 (storyboard cenas 13 a 17), monta o cenário por código:
#  13 Encontro com a professora (E) ........ NPC + balão "E"
#  14 Conversa no cenário 3D .............. caixa de diálogo (Espaço avança)
#  15 Checkpoint ........................... cristal; cair = voltar ao checkpoint
#  16 Saída liberada ....................... contador de plantas + portão abre
#  17 Encontro com o professor (bloco C) ... 2º NPC e saída ainda bloqueada

const Jogador = preload("res://jogador.gd")
const Pessoa = preload("res://pessoa.gd")
const Hud = preload("res://hud.gd")

const TOTAL_PLANTAS := 5
const PLANTAS_PARA_LIBERAR := 3  # a cena 16 mostra a saída liberada com 3/5

var jogador
var hud
var plantas := 0
var mortes := 0
var conversou_professora := false
var saida_liberada := false
var npc_perto := ""
var portao_t := {}
var transicao_c_exibida := false
var concluindo := false
var guarda
var recuperando := false
var rotulo_checkpoint: Label3D
var colecao_completa := false


func _ready() -> void:
	_ambiente(true)
	_cenario()
	_itens()
	_personagens()
	_criar_passagem_j()


	hud = Hud.new()
	add_child(hud)
	hud.set_contagem_com_arte(preload("res://arte/planta.svg"), 0, TOTAL_PLANTAS)
	hud.dialogo_fechado.connect(_ao_fechar_dialogo)

	jogador = Jogador.new()
	jogador.ponto_inicial = Vector3(0, 0.2, 5)
	jogador.position = jogador.ponto_inicial
	jogador.caiu.connect(_ao_cair)
	add_child(jogador)
	guarda = preload("res://seguranca_c.gd").new()
	guarda.alvo = jogador
	guarda.capturou.connect(_ao_capturado)
	add_child(guarda)

	hud.toast("Bloco C: Arquitetura. Colete plantas e cuidado com o segurança!", 5.0)


	plantas = get_node("/root/Viagem").restaurar("C", "planta")
	hud.set_contagem_com_arte(preload("res://arte/planta.svg"), plantas, 5)


func _process(delta: float) -> void:
	for r in get_tree().get_nodes_in_group("planta"):
		r.rotate_y(2.0 * delta)
	for c in get_tree().get_nodes_in_group("cristal"):
		c.rotate_y(1.5 * delta)

	if npc_perto != "" and not hud.ativo and Input.is_action_just_pressed("interagir"):
		_conversar(npc_perto)

	if conversou_professora and plantas >= PLANTAS_PARA_LIBERAR and not saida_liberada:
		_liberar_saida()


# ---------------------------------------------------------------- ambiente
func _cenario() -> void:
	_solido(Vector3(0,-0.5,-25),Vector3(14,1,70),Color(0.49,0.54,0.54))
	for x in [-7,7]:
		_solido(Vector3(x,1.5,-25),Vector3(0.4,3,70),Color(0.37,0.44,0.49))
	_solido(Vector3(0,1.5,10),Vector3(14,3,0.4),Color(0.37,0.44,0.49))
	# Paredes alternadas: caminho terrestre de exploração e fuga.
	for i in range(4):
		var lado := -1.0 if i%2==0 else 1.0
		var z := -12.0-i*10.0
		_solido(Vector3(lado*2.5,1.5,z),Vector3(9,3,0.6),Color(0.55,0.59,0.61))
		_texto3d(self,"PROJETOS  →" if lado<0 else "←  ATELIÊ",Vector3(-lado*4.6,2.2,z+0.5),38,Color(0.5,0.9,1.0))
		_poste(Vector3(-lado*6,0,z+3))
		# Maquetes sobre bancadas, fora do corredor obrigatório.
		_malha(self,Vector3(2,0.15,1),Vector3(lado*4,0.9,z+3),Color(0.6,0.43,0.27))
		_malha(self,Vector3(0.7,0.7,0.6),Vector3(lado*4,1.3,z+3),Color(0.85,0.87,0.82))
	_texto3d(self,"C · ARQUITETURA",Vector3(0,3,-3),64,Color(0.5,0.85,1.0))
	portao_t = _portao(Vector3(0,0,-55))
	_solido(Vector3(0,1.5,-60),Vector3(14,3,0.4),Color(0.3,0.4,0.5))


func _itens() -> void:
	for pos in [Vector3(-3,1.2,2),Vector3(5,1.2,-15),Vector3(-5,1.2,-25),Vector3(5,1.2,-35),Vector3(-5,1.2,-47)]:
		_planta(pos)
	_checkpoint(Vector3(0,0,-27),Vector3(0,0.2,-27))


func _planta(pos: Vector3) -> void:
	var a := Area3D.new()
	a.position = pos
	a.add_to_group("planta")
	var rosa := Color(0.18, 0.56, 0.94)
	_malha(a, Vector3(0.70, 0.52, 0.04), Vector3.ZERO, rosa, true)
	for x in [-0.22, 0.0, 0.22]:
		_malha(a, Vector3(0.018, 0.40, 0.015), Vector3(x, 0, -0.03), Color.WHITE)
	for y in [-0.16, 0.04, 0.16]:
		_malha(a, Vector3(0.55, 0.015, 0.015), Vector3(0, y, -0.03), Color.WHITE)
	var col := CollisionShape3D.new()
	var forma := SphereShape3D.new()
	forma.radius = 0.7
	col.shape = forma
	a.add_child(col)
	a.body_entered.connect(_pegar_planta.bind(a))
	add_child(a)


func _pegar_planta(corpo, planta: Area3D) -> void:
	if not corpo.is_in_group("jogador") or planta.is_queued_for_deletion():
		return
	get_node("/root/Viagem").coletar("C", planta.position)
	plantas += 1
	hud.set_contagem_com_arte(preload("res://arte/planta.svg"), plantas, TOTAL_PLANTAS)
	hud.toast("Primeira planta! 1/5" if plantas == 1 else "Planta coletada! %d/5" % plantas, 2.0)
	planta.queue_free()
	if plantas == TOTAL_PLANTAS and not colecao_completa:
		colecao_completa = true
		hud.comemorar_plantas()


func _checkpoint(pos: Vector3, reaparecer: Vector3) -> void:
	var a := Area3D.new()
	a.position = pos
	add_child(a)
	_malha(a, Vector3(1.4, 0.4, 1.4), Vector3(0, 0.2, 0), Color(0.35, 0.35, 0.42))
	var cristal := Node3D.new()
	cristal.position = Vector3(0, 1.4, 0)
	cristal.add_to_group("cristal")
	a.add_child(cristal)
	var gema := _malha(cristal, Vector3(0.6, 0.6, 0.6), Vector3.ZERO, Color(0.2, 0.55, 1.0, 0.85), true)
	gema.rotation_degrees = Vector3(45, 0, 45)
	rotulo_checkpoint = _texto3d(a, "CHECKPOINT", Vector3(0, 2.6, 0), 56, Color.WHITE)
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(1.6, 2.5, 1.6)
	col.shape = forma
	col.position = Vector3(0, 1.2, 0)
	a.add_child(col)
	a.body_entered.connect(_ao_checkpoint.bind(reaparecer))


func _ao_checkpoint(corpo, reaparecer: Vector3) -> void:
	if corpo.is_in_group("jogador") and corpo.ponto_inicial != reaparecer:
		corpo.ponto_inicial = reaparecer
		rotulo_checkpoint.text = "CHECKPOINT ATIVO"
		rotulo_checkpoint.modulate = Color(0.3, 1.0, 0.8)
		hud.toast("CHECKPOINT ATIVO")


# ------------------------------------------------------------------- NPCs
func _personagens() -> void:
	var professor := Pessoa.criar(Color(0.55, 0.35, 0.2), Color(0.3, 0.3, 0.25), Color(0.25, 0.15, 0.1), false, true)
	_npc("professor", Vector3(3, 0, -2), 160.0, professor)


func _npc(id: String, pos: Vector3, giro: float, modelo: Node3D) -> void:
	modelo.position = pos
	modelo.rotation_degrees.y = giro
	add_child(modelo)

	var area := Area3D.new()
	area.position = pos + Vector3(0, 1.0, 0)
	var col := CollisionShape3D.new()
	var forma := SphereShape3D.new()
	forma.radius = 2.5
	col.shape = forma
	area.add_child(col)
	var bolha := _texto3d(area, "E", Vector3(0, 2.0, 0), 96, Color(1.0, 1.0, 0.7), true, 0.012, 14)
	bolha.visible = false
	area.body_entered.connect(_npc_perto.bind(id, bolha))
	area.body_exited.connect(_npc_longe.bind(id, bolha))
	add_child(area)


func _npc_perto(corpo, id: String, bolha: Label3D) -> void:
	if corpo.is_in_group("jogador"):
		npc_perto = id
		bolha.visible = true


func _npc_longe(corpo, id: String, bolha: Label3D) -> void:
	if corpo.is_in_group("jogador"):
		if npc_perto == id:
			npc_perto = ""
		bolha.visible = false


func _conversar(_id: String) -> void:
	conversou_professora = true
	jogador.travado = true
	guarda.set_physics_process(false)
	hud.abrir("Professor", ["Bem-vindo ao bloco C! Arquitetura combina criatividade, técnica e planejamento dos espaços.", "Estas plantas representam projetos arquitetônicos. Explore os corredores e reúna os cinco projetos!", "O bloco J, de Computação, é o próximo destino. Com pelo menos três plantas, libero o portão para você!"])


func _ao_fechar_dialogo() -> void:
	# Pequena pausa para o Espaço do diálogo não virar um pulo.
	await get_tree().create_timer(0.25).timeout
	jogador.travado = false
	if not recuperando:
		guarda.set_physics_process(true)


# ----------------------------------------------------------- regras do jogo
func _liberar_saida() -> void:
	saida_liberada = true
	portao_t["corpo"].collision_layer = 0
	portao_t["cerca"].visible = false
	(portao_t["placa"].material_override as StandardMaterial3D).albedo_color = Color(0.1, 0.5, 0.2)
	portao_t["rotulo"].text = "SAÍDA\nLIBERADA"
	portao_t["seta"].visible = true
	hud.toast("Saída liberada!", 3.0)


func _ao_cair() -> void:
	_ao_capturado()


func _ao_capturado() -> void:
	if recuperando or hud.ativo:
		return
	recuperando = true
	guarda.set_physics_process(false)
	if get_node("/root/Viagem").registrar():
		return
	mortes = get_node("/root/Viagem").mortes
	jogador.respawn()
	guarda.voltar_ao_inicio()
	hud.toast("%dª morte! De volta ao checkpoint." % mortes, 2.5)
	await get_tree().create_timer(1.5).timeout
	recuperando = false
	if not hud.ativo:
		guarda.set_physics_process(true)




static func percurso() -> Array:
	return [[Vector3(3,0.2,-12),Vector2(3.6,3.6)], [Vector3(-2,0.6,-18),Vector2(3.4,3.4)], [Vector3(2,1.0,-24),Vector2(4.6,4.6)], [Vector3(-2,1.1,-30),Vector2(3.2,3.2)], [Vector3(2,1.4,-36),Vector2(3.2,3.2)], [Vector3(-1,1.5,-42),Vector2(3.0,3.4)], [Vector3(0,1.5,-50),Vector2(12,10)]]

func _criar_passagem_j() -> void:
	var area := Area3D.new()
	area.position = Vector3(0,3,-55.6)
	area.collision_layer = 0
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(12,5,0.8)
	col.shape = box
	area.add_child(col)
	area.body_entered.connect(_entrar_no_j)
	add_child(area)

func _entrar_no_j(corpo: Node3D) -> void:
	if corpo != jogador or not saida_liberada or concluindo or recuperando:
		return
	concluindo = true
	var transicao = preload("res://transicao.gd").new()
	add_child(transicao)
	transicao.mostrar("res://arte/transicoes/c_para_j.png", "Bloco J · Computação")
	await transicao.terminou
	get_tree().change_scene_to_file("res://ChegadaJ.tscn")

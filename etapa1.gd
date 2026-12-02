extends "res://campus.gd"
# Etapa 1 (storyboard cenas 13 a 17), monta o cenário por código:
#  13 Encontro com a professora (E) ........ NPC + balão "E"
#  14 Conversa no cenário 3D .............. caixa de diálogo (Espaço avança)
#  15 Checkpoint ........................... cristal; cair = voltar ao checkpoint
#  16 Saída liberada ....................... contador de roupas + portão abre
#  17 Encontro com o professor (bloco C) ... 2º NPC e saída ainda bloqueada

const Jogador = preload("res://jogador.gd")
const Pessoa = preload("res://pessoa.gd")
const Hud = preload("res://hud.gd")

const TOTAL_ROUPAS := 5
const ROUPAS_PARA_LIBERAR := 3  # a cena 16 mostra a saída liberada com 3/5

var jogador
var hud
var roupas := 0
var mortes := 0
var conversou_professora := false
var saida_liberada := false
var npc_perto := ""
var portao_t := {}
var transicao_c_exibida := false
var guarda
var recuperando := false
var rotulo_checkpoint: Label3D
var colecao_completa := false


func _ready() -> void:
	_ambiente(true)
	_cenario()
	_itens()
	_personagens()
	_criar_transicao_c()

	hud = Hud.new()
	add_child(hud)
	hud.set_contagem_com_arte(preload("res://arte/camiseta.svg"), 0, TOTAL_ROUPAS)
	hud.dialogo_fechado.connect(_ao_fechar_dialogo)

	jogador = Jogador.new()
	jogador.ponto_inicial = Vector3(0, 0.2, 5)
	jogador.position = jogador.ponto_inicial
	jogador.caiu.connect(_ao_cair)
	add_child(jogador)
	guarda = preload("res://seguranca_t.gd").new()
	guarda.alvo = jogador
	guarda.capturou.connect(_ao_capturado)
	add_child(guarda)

	hud.toast("Bloco T: Moda. Colete roupas e cuidado com o segurança!", 5.0)


	roupas = get_node("/root/Viagem").restaurar("T", "roupa")
	hud.set_contagem_com_arte(preload("res://arte/camiseta.svg"), roupas, 5)


func _process(delta: float) -> void:
	for r in get_tree().get_nodes_in_group("roupa"):
		r.rotate_y(2.0 * delta)
	for c in get_tree().get_nodes_in_group("cristal"):
		c.rotate_y(1.5 * delta)

	if npc_perto != "" and not hud.ativo and Input.is_action_just_pressed("interagir"):
		_conversar(npc_perto)

	if not saida_liberada and conversou_professora and roupas >= ROUPAS_PARA_LIBERAR:
		_liberar_saida()


# ---------------------------------------------------------------- ambiente
func _cenario() -> void:
	var pedra := Color(0.5, 0.48, 0.55)
	# Praça do bloco T (topo em y=0) e plataformas (cada gap tem 2,5 a 3 m).
	_solido(Vector3(0, -0.5, 0), Vector3(14, 1, 16), Color(0.66, 0.63, 0.7))
	_solido(Vector3(0, -0.5, -12.5), Vector3(5, 1, 4.5), pedra)
	_solido(Vector3(3.5, 0, -19), Vector3(5, 1, 4.5), pedra)
	_solido(Vector3(0, 0.5, -26), Vector3(5, 1, 5), pedra)     # checkpoint
	_solido(Vector3(-3.5, 0.5, -33), Vector3(5, 1, 4.5), pedra)
	_solido(Vector3(0, 1, -40), Vector3(5, 1, 4.5), pedra)
	_solido(Vector3(0, 1, -50), Vector3(12, 1, 10), Color(0.66, 0.63, 0.7))  # saída do T
	_solido(Vector3(0, 1, -62.5), Vector3(12, 1, 15), Color(0.62, 0.66, 0.62))  # bloco C

	# Prédio T (esquerda) e prédio C
	var concreto := Color(0.62, 0.6, 0.68)
	_solido(Vector3(-9, 2, -25), Vector3(2, 16, 58), concreto)
	_texto3d(self, "T", Vector3(-7.9, 7, -3), 128, Color(0.08, 0.1, 0.35), false, 0.05, 0).rotation_degrees = Vector3(0, 90, 0)
	_texto3d(self, "T", Vector3(-7.9, 7, -47), 128, Color(0.08, 0.1, 0.35), false, 0.05, 0).rotation_degrees = Vector3(0, 90, 0)
	for z in [-3, -12, -21, -30, -39, -48]:
		_malha(self, Vector3(0.1, 1.6, 2.4), Vector3(-7.95, 2.5, z), Color(1.0, 0.82, 0.45), true)
		_malha(self, Vector3(0.1, 1.6, 2.4), Vector3(-7.95, 5.5, z), Color(1.0, 0.82, 0.45), true)
	_solido(Vector3(-9, 2, -63), Vector3(2, 16, 16), concreto)
	_texto3d(self, "C", Vector3(-7.9, 7, -63), 128, Color(0.08, 0.1, 0.35), false, 0.05, 0).rotation_degrees = Vector3(0, 90, 0)
	for z in [-58, -63, -68]:
		_malha(self, Vector3(0.1, 1.6, 2.4), Vector3(-7.95, 4.0, z), Color(1.0, 0.82, 0.45), true)

	# Postes de luz e arbustos
	for p in [Vector3(-6, 0, 3), Vector3(6, 0, -6), Vector3(5.5, 1.5, -47), Vector3(-5, 1.5, -58), Vector3(5.5, 1.5, -66)]:
		_poste(p)
	for p in [Vector3(6, 0.4, 5), Vector3(-5.5, 0.4, -5), Vector3(5.5, 1.9, -53), Vector3(-5, 1.9, -53), Vector3(5, 1.9, -57)]:
		_arbusto(p)

	# Apresentação do curso e obstáculo contornado pelo grafo da patrulha.
	_solido(Vector3(0, 1.0, -2), Vector3(2.0, 2.0, 1.2), Color(0.16, 0.18, 0.3))
	_texto3d(self, "BLOCO T — MODA", Vector3(0, 2.65, -2), 52, Color(1.0, 0.7, 0.85))
	_texto3d(self, "Criação, estilo e expressão", Vector3(0, 2.15, -1.35), 28, Color.WHITE)

	# Portões: o do T abre; o do C continua bloqueado (fim da etapa 1).
	portao_t = _portao(Vector3(0, 1.5, -55))
	_portao(Vector3(0, 1.5, -69.8))


func _itens() -> void:
	for p in [Vector3(-2, 1.2, 2), Vector3(0, 1.2, -12.5), Vector3(3.5, 1.7, -19),
			Vector3(-3.5, 2.2, -33), Vector3(0, 2.7, -40)]:
		_roupa(p)
	_checkpoint(Vector3(0, 1.0, -26), Vector3(0, 1.2, -24.8))


func _roupa(pos: Vector3) -> void:
	var a := Area3D.new()
	a.position = pos
	a.add_to_group("roupa")
	var rosa := Color(0.95, 0.5, 0.7)
	_malha(a, Vector3(0.5, 0.5, 0.15), Vector3.ZERO, rosa, true)
	_malha(a, Vector3(0.25, 0.18, 0.15), Vector3(-0.35, 0.16, 0), rosa, true)
	_malha(a, Vector3(0.25, 0.18, 0.15), Vector3(0.35, 0.16, 0), rosa, true)
	var col := CollisionShape3D.new()
	var forma := SphereShape3D.new()
	forma.radius = 0.7
	col.shape = forma
	a.add_child(col)
	a.body_entered.connect(_pegar_roupa.bind(a))
	add_child(a)


func _pegar_roupa(corpo, roupa: Area3D) -> void:
	if not corpo.is_in_group("jogador") or roupa.is_queued_for_deletion():
		return
	get_node("/root/Viagem").coletar("T", roupa.position)
	roupas += 1
	hud.set_contagem_com_arte(preload("res://arte/camiseta.svg"), roupas, TOTAL_ROUPAS)
	hud.toast("Primeira roupa! 1/5" if roupas == 1 else "Roupa coletada! %d/5" % roupas, 2.0)
	roupa.queue_free()
	if roupas == TOTAL_ROUPAS and not colecao_completa:
		colecao_completa = true
		hud.comemorar_roupas()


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
	var prof := Pessoa.criar(Color(0.97, 0.97, 0.97), Color(0.08, 0.08, 0.1), Color(0.55, 0.25, 0.12))
	_npc("professora", Vector3(3, 0, -2), 160.0, prof)
	var engenheiro := Pessoa.criar(Color(0.55, 0.35, 0.2), Color(0.3, 0.3, 0.25), Color(0.25, 0.15, 0.1), false, true)
	_npc("professor", Vector3(3, 1.5, -60), 180.0, engenheiro)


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


func _conversar(id: String) -> void:
	jogador.travado = true
	guarda.set_physics_process(false)
	if id == "professora":
		if not conversou_professora:
			hud.abrir("Professora", [
				"Aqui estudamos Moda. O bloco J fica depois do C!",
				"Junte pelo menos %d roupas e eu libero a saída." % ROUPAS_PARA_LIBERAR])
		elif roupas < ROUPAS_PARA_LIBERAR:
			hud.abrir("Professora", ["Ainda faltam %d roupas para liberar a saída." % (ROUPAS_PARA_LIBERAR - roupas)])
		else:
			hud.abrir("Professora", ["Muito bem! A saída está liberada. Siga para o bloco C!"])
		conversou_professora = true
	else:
		hud.abrir("Professor", [
			"Este é o bloco C, de Arquitetura.",
			"A saída ainda está bloqueada. Por enquanto você vai ficando por aqui!"])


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


func _criar_transicao_c() -> void:
	var passagem := Area3D.new()
	passagem.name = "PassagemC"
	passagem.position = Vector3(0, 3, -55.6)
	passagem.collision_layer = 0
	var volume := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(12, 5, 0.8)
	volume.shape = caixa
	passagem.add_child(volume)
	passagem.body_entered.connect(_entrar_no_c)
	add_child(passagem)


func _entrar_no_c(corpo: Node3D) -> void:
	if corpo != jogador or not saida_liberada or transicao_c_exibida:
		return
	transicao_c_exibida = true
	var transicao = preload("res://transicao.gd").new()
	add_child(transicao)
	transicao.mostrar("res://arte/transicoes/t_para_c.png", "Bloco C · Arquitetura")

	await transicao.terminou
	get_tree().change_scene_to_file("res://Etapa7.tscn")

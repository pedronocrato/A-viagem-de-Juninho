extends "res://campus.gd"

const Jogador = preload("res://jogador.gd")
const Hud = preload("res://hud.gd")
const Seguranca = preload("res://seguranca.gd")
const ICONE_PERGAMINHO = preload("res://arte/pergaminho.svg")

const INICIO := Vector3(0, 0.2, 8)
const CHECKPOINT := Vector3(4, 3.05, -18)
const LIMITE_MORTES := 3
const PERGAMINHOS: Array[Vector3] = [
	Vector3(0.55, 1.5, 4), Vector3(4, 1.65, -3),
	Vector3(4, 2.95, -5.5), Vector3(4, 3.5, -13), Vector3(4, 3.95, -16.5),
]

var jogador: Jogador
var hud: Hud
var guarda: Seguranca
var coletados := 0
var reiniciando := false
var mortes := 0
var checkpoint_ativo := false
var cristal: MeshInstance3D
var rotulo_checkpoint: Label3D
var portao_k := {}  # usado pela Etapa 4 (saída do bloco)


func _ready() -> void:
	_ambiente(true)
	_montar_bloco()
	_criar_pergaminhos()
	_criar_checkpoint()

	jogador = Jogador.new()
	jogador.ponto_inicial = INICIO
	jogador.position = INICIO
	jogador.yaw = 0.22
	jogador.pitch = -0.20
	jogador.ombro_camera = 0.8
	add_child(jogador)
	jogador.caiu.connect(_reaparecer)

	guarda = Seguranca.new()
	guarda.alvo = jogador
	guarda.position = Seguranca.INICIO
	add_child(guarda)
	guarda.capturou.connect(_reaparecer)

	hud = Hud.new()
	add_child(hud)
	hud.set_contagem_com_arte(ICONE_PERGAMINHO, 0, PERGAMINHOS.size())
	hud.toast("Juninho: Onde fica minha sala?\nWASD para mover · Espaço para pular", 5.0)


	coletados = get_node("/root/Viagem").restaurar("K", "pergaminho")
	hud.set_contagem_com_arte(ICONE_PERGAMINHO, coletados, 5)


func _montar_bloco() -> void:
	var pedra := Color(0.42, 0.43, 0.52)
	_solido(Vector3(0, -0.5, -8), Vector3(14, 1, 36), pedra)
	_malha(self, Vector3(88, 0.4, 94), Vector3(0, -1.65, -14), Color(0.16, 0.22, 0.22))
	for pos in [Vector3(8.8, 0, 5), Vector3(9.8, 0, -3), Vector3(8.5, 0, -10),
			Vector3(11, 0, -17), Vector3(7.4, 0, -28), Vector3(1, 0, -30), Vector3(-5, 0, -29)]:
		_arvore(pos)
	_fachada()
	_placa_direito()
	_cartaz_do_campus()
	for z in [6, -4, -14, -22]:
		_poste(Vector3(-4.8, 0, z))
		for lado in [-1, 1]:
			_arbusto(Vector3(lado * 6, 0.52, z - 2))
			_arbusto(Vector3(lado * 6.4, 0.34, z - 0.85))
	for z in range(-24, 11, 2):
		for x in range(-6, 7, 2):
			var piso := pedra.lightened(0.035) if (x + z) % 4 == 0 else pedra
			_malha(self, Vector3(1.98, 0.018, 1.98), Vector3(x, 0.005, z - 0.99), piso)
	_plataforma(Vector3(0, 0.3, 4), Vector3(4, 0.6, 2.8), pedra)
	_plataforma(Vector3(4, 0.375, -3), Vector3(4.3, 0.75, 3), pedra)
	_solido(Vector3(-1, 1.2, -11), Vector3(2.2, 2.4, 3.5), pedra.darkened(0.2))
	for i in range(3):
		var altura := 2.15 + i * 0.45
		_plataforma(Vector3(4, altura / 2, -8 - i * 5), Vector3(4.3, altura, 3.3), pedra)
	portao_k = _portao(Vector3(0, 0, -25))
	portao_k["placa"].hide()
	portao_k["rotulo"].hide()
	# O portão reaproveitado tem 12 m. Feche as laterais da praça de 14 m.
	for x in [-6.5, 6.5]:
		_solido(Vector3(x, 1.5, -25), Vector3(1, 3, 0.2), pedra)


func _fachada() -> void:
	var concreto := Color(0.63, 0.60, 0.66)
	var marinho := Color(0.095, 0.13, 0.24)
	var janela := Color(1.0, 0.67, 0.29)
	_solido(Vector3(-8, 3, -8), Vector3(2, 8, 32), concreto)
	_solido(Vector3(-6.1, 2.6, -1.5), Vector3(1.8, 5.2, 2.1), concreto.lightened(0.12))
	_malha(self, Vector3(1.65, 2.5, 0.07), Vector3(-6.1, 3.62, -0.41), marinho)
	_texto3d(self, "BLOCO", Vector3(-6.1, 4.48, -0.36), 48, Color.WHITE, false, 0.01, 0)
	_texto3d(self, "K", Vector3(-6.1, 3.49, -0.36), 144, Color(1.0, 0.88, 0.57), false, 0.015, 0)
	for z in [4, 1, -5, -8, -11, -14, -17, -20]:
		for y in [2.05, 4.15]:
			_malha(self, Vector3(0.08, 1.47, 2.52), Vector3(-6.95, y, z), marinho)
			for painel in [-0.75, 0.0, 0.75]:
				_malha(self, Vector3(0.08, 1.22, 0.68), Vector3(-6.89, y, z + painel), janela, true)
	for y in [1.12, 3.1, 5.12, 6.8]:
		_malha(self, Vector3(0.38, 0.16, 31.8), Vector3(-6.91, y, -8), concreto.lightened(0.15))


func _arvore(pos: Vector3) -> void:
	_malha(self, Vector3(0.48, 4.7, 0.48), pos + Vector3(0, 0.9, 0), Color(0.27, 0.17, 0.15))
	_arbusto(pos + Vector3(0, 3.55, 0), 2.5, Color(0.23, 0.36, 0.18))
	_arbusto(pos + Vector3(-1.1, 2.95, 0.55), 1.9, Color(0.29, 0.39, 0.18))
	_arbusto(pos + Vector3(1.3, 3.05, -0.35), 1.8, Color(0.17, 0.31, 0.19))


func _placa_direito() -> void:
	var placa := Node3D.new()
	placa.name = "PlacaDireito"
	placa.position = Vector3(-3.0, 0, 5.5)
	add_child(placa)
	var marinho := Color(0.065, 0.105, 0.22)
	var ouro := Color(1, 0.79, 0.41)
	for x in [-1.0, 1.0]:
		_malha(placa, Vector3(0.11, 1.6, 0.11), Vector3(x, 0.8, 0), marinho)
	_malha(placa, Vector3(2.85, 1.32, 0.14), Vector3(0, 1.82, 0), ouro)
	_malha(placa, Vector3(2.75, 1.22, 0.07), Vector3(0, 1.82, 0.07), marinho)
	_texto3d(placa, "BLOCO K · DIREITO", Vector3(0, 2.12, 0.12), 48, ouro, false, 0.005, 0)
	_texto3d(placa, "Leis, direitos e deveres\nColete diplomas de Direito", Vector3(0, 1.67, 0.12),
			36, Color.WHITE, false, 0.004, 0)


func _cartaz_do_campus() -> void:
	var centro := Vector3(3.4, 1.32, 4.4)
	var marinho := Color(0.085, 0.12, 0.24)
	_malha(self, Vector3(0.13, 1.85, 0.13), centro + Vector3(0, -0.4, 0), marinho)
	_malha(self, Vector3(1.8, 1.16, 0.12), centro, marinho)
	_malha(self, Vector3(1.67, 1.03, 0.04), centro + Vector3(0, 0, 0.07), Color(0.80, 0.82, 0.92))
	_texto3d(self, "K  Direito\nT  Moda\nC  Arquitetura\nJ  Computação", centro + Vector3(0, 0, 0.10),
			38, marinho, false, 0.0045, 0)


func _plataforma(pos: Vector3, tamanho: Vector3, pedra: Color) -> void:
	var corpo := _solido(pos, tamanho, pedra.darkened(0.24))
	_malha(corpo, Vector3(tamanho.x, 0.14, tamanho.z), Vector3(0, tamanho.y / 2 - 0.07, 0), pedra.lightened(0.18))
	_malha(corpo, Vector3(tamanho.x - 0.14, 0.055, 0.08),
			Vector3(0, tamanho.y / 2 - 0.06, tamanho.z / 2), Color(0.93, 0.66, 0.34), true)


func _criar_checkpoint() -> void:
	var area := Area3D.new()
	area.name = "CheckpointK"
	area.position = CHECKPOINT
	area.collision_layer = 0
	var volume := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(1.5, 2.0, 1.5)
	volume.shape = caixa
	volume.position.y = 1.0
	area.add_child(volume)
	_malha(area, Vector3(1.2, 0.16, 1.2), Vector3(0, 0.08, 0), Color(0.13, 0.19, 0.33))
	cristal = _malha(area, Vector3(0.65, 0.65, 0.65), Vector3(0, 1.12, 0), Color(0.16, 0.38, 0.75), true)
	cristal.rotation_degrees = Vector3(42, 20, 45)
	var icone := Node3D.new()
	icone.position = Vector3(0, 1.13, 0.57)
	area.add_child(icone)
	var branco := Color(0.89, 0.96, 1.0)
	var topo := _malha(icone, Vector3(0.31, 0.31, 0.04), Vector3(0, 0.09, 0), branco, true)
	topo.rotation_degrees.z = 45
	_malha(icone, Vector3(0.24, 0.11, 0.05), Vector3(0, -0.07, 0), branco, true)
	_malha(icone, Vector3(0.035, 0.17, 0.04), Vector3(0.19, -0.03, 0), branco, true)
	rotulo_checkpoint = _texto3d(area, "CHECKPOINT", Vector3(0, 2.22, 0), 48, Color.WHITE)
	area.body_entered.connect(_ativar_checkpoint)
	add_child(area)


func _ativar_checkpoint(corpo: Node3D) -> void:
	if corpo != jogador or checkpoint_ativo or reiniciando:
		return
	jogador.ponto_inicial = CHECKPOINT + Vector3(0, 0.08, -0.9)
	_atualizar_checkpoint(true)
	hud.toast("Checkpoint ativado · 1ª e 2ª mortes", 2.5)


func _atualizar_checkpoint(ativo: bool) -> void:
	checkpoint_ativo = ativo
	var material := cristal.material_override as StandardMaterial3D
	material.emission = Color(0.27, 0.78, 1.0) if ativo else Color(0.16, 0.38, 0.75)
	material.albedo_color = material.emission
	rotulo_checkpoint.text = "CHECKPOINT ATIVO" if ativo else "CHECKPOINT"


func _criar_pergaminhos() -> void:
	for pos in PERGAMINHOS:
		_pergaminho(pos)


func _pergaminho(pos: Vector3) -> void:
	var item := Area3D.new()
	item.position = pos
	item.collision_layer = 0
	item.add_to_group("pergaminho")
	var papel := Color(1, 0.84, 0.49)
	_malha(item, Vector3(0.55, 0.42, 0.07), Vector3.ZERO, papel, true)
	for x in [-0.28, 0.28]:
		var rolo := CylinderMesh.new()
		rolo.top_radius = 0.07
		rolo.bottom_radius = 0.07
		rolo.height = 0.52
		var ponta := _malha(item, Vector3.ONE, Vector3(x, 0, 0), papel.darkened(0.2), true)
		ponta.mesh = rolo
	for y in [-0.11, 0.0, 0.11]:
		_malha(item, Vector3(0.31, 0.018, 0.012), Vector3(0, y, 0.041), Color(0.43, 0.24, 0.11))
	var colisao := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = 0.65
	colisao.shape = esfera
	item.add_child(colisao)
	item.body_entered.connect(_coletar.bind(item))
	add_child(item)


func _coletar(corpo: Node3D, item: Area3D) -> void:
	if reiniciando or corpo != jogador or item.is_queued_for_deletion():
		return
	_faiscas.call_deferred(item.global_position)
	item.queue_free()
	get_node("/root/Viagem").coletar("K", item.position)
	coletados += 1
	hud.set_contagem_com_arte(ICONE_PERGAMINHO, coletados, PERGAMINHOS.size())
	hud.toast("Diploma coletado!", 1.2)


func _faiscas(pos: Vector3) -> void:
	var particulas := CPUParticles3D.new()
	particulas.position = pos
	particulas.emitting = false
	particulas.one_shot = true
	particulas.amount = 20
	particulas.lifetime = 0.55
	particulas.explosiveness = 1.0
	particulas.spread = 180.0
	particulas.initial_velocity_min = 1.0
	particulas.initial_velocity_max = 2.8
	particulas.gravity = Vector3(0, -3, 0)
	var gema := BoxMesh.new()
	gema.size = Vector3.ONE * 0.075
	var dourado := StandardMaterial3D.new()
	dourado.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dourado.albedo_color = Color(1.0, 0.78, 0.22)
	gema.material = dourado
	particulas.mesh = gema
	add_child(particulas)
	particulas.finished.connect(particulas.queue_free)
	particulas.emitting = true


func _process(delta: float) -> void:
	cristal.rotate_y(0.8 * delta)
	for item in get_tree().get_nodes_in_group("pergaminho"):
		item.rotate_y(2.0 * delta)


func _reaparecer() -> void:
	if reiniciando:
		return
	reiniciando = true
	_resolver_morte.call_deferred()


func _resolver_morte() -> void:
	if get_node("/root/Viagem").registrar():
		return
	mortes = get_node("/root/Viagem").mortes
	jogador.respawn()
	guarda.voltar_ao_inicio()
	hud.toast("%d/3 mortes na viagem. De volta ao checkpoint." % mortes, 2.5)
	reiniciando = false

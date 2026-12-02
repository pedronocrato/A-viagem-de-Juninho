extends CharacterBody3D
# Estudante em 3ª pessoa. Tudo é criado em _ready(), sem montar nós no editor.

signal caiu

const Pessoa = preload("res://pessoa.gd")

const VELOCIDADE = 6.0
const FORCA_PULO = 6.0
const SENSIBILIDADE = 0.003
const LIMITE_QUEDA = -10.0

var ponto_inicial := Vector3(0, 0.2, 5)
var travado := false  # true durante diálogos

var gravidade: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var yaw := 0.0
var pitch := -0.3
var ombro_camera := 0.0
var pivo: Node3D
var modelo: Node3D
var ciclo_passos := 0.0
var angulo_passos := 0.0


func _ready() -> void:
	add_to_group("jogador")
	_criar_acoes()
	_criar_corpo()
	_criar_camera()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _criar_acoes() -> void:
	var mapa := {
		"frente": [KEY_W, KEY_UP],
		"tras": [KEY_S, KEY_DOWN],
		"esquerda": [KEY_A, KEY_LEFT],
		"direita": [KEY_D, KEY_RIGHT],
		"pular": [KEY_SPACE],
		"interagir": [KEY_E],
		"reiniciar": [KEY_R],
	}
	for acao in mapa:
		if InputMap.has_action(acao):
			continue
		InputMap.add_action(acao)
		for tecla in mapa[acao]:
			var ev := InputEventKey.new()
			ev.physical_keycode = tecla
			InputMap.action_add_event(acao, ev)


func _criar_corpo() -> void:
	# Camisa verde, calça azul, mochila azul: igual ao storyboard.
	modelo = Pessoa.criar(Color(0.3, 0.75, 0.3), Color(0.2, 0.3, 0.7), Color(0.3, 0.18, 0.1), true, false)
	add_child(modelo)

	var colisao := CollisionShape3D.new()
	var forma := CapsuleShape3D.new()
	forma.radius = 0.35
	forma.height = 2.0
	colisao.shape = forma
	colisao.position = Vector3(0, 1.0, 0)
	add_child(colisao)


func _criar_camera() -> void:
	pivo = Node3D.new()
	pivo.position = Vector3(ombro_camera, 1.7, 0)
	pivo.rotation = Vector3(pitch, yaw, 0)
	add_child(pivo)

	var braco := SpringArm3D.new()
	braco.spring_length = 5.0
	braco.margin = 0.3
	braco.collision_mask = 1
	braco.add_excluded_object(get_rid())
	pivo.add_child(braco)

	var camera := Camera3D.new()
	braco.add_child(camera)


func respawn() -> void:
	global_position = ponto_inicial
	velocity = Vector3.ZERO


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * SENSIBILIDADE
		pitch = clampf(pitch - event.relative.y * SENSIBILIDADE, -1.2, 0.3)
		pivo.rotation = Vector3(pitch, yaw, 0)
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("reiniciar"):
		get_tree().reload_current_scene()
		return

	if not is_on_floor():
		velocity.y -= gravidade * delta
	elif not travado and Input.is_action_just_pressed("pular"):
		velocity.y = FORCA_PULO

	var entrada := Vector2.ZERO
	if not travado:
		entrada = Input.get_vector("esquerda", "direita", "frente", "tras")
	# Direção relativa à câmera (só a rotação horizontal).
	var direcao := Basis(Vector3.UP, yaw) * Vector3(entrada.x, 0, entrada.y)
	velocity.x = move_toward(velocity.x, direcao.x * VELOCIDADE, 32.0 * delta)
	velocity.z = move_toward(velocity.z, direcao.z * VELOCIDADE, 32.0 * delta)

	if direcao.length() > 0.1:
		var alvo := atan2(-direcao.x, -direcao.z)
		modelo.rotation.y = lerp_angle(modelo.rotation.y, alvo, 1.0 - exp(-12.0 * delta))

	move_and_slide()
	var velocidade_chao := Vector2(get_real_velocity().x, get_real_velocity().z).length()
	ciclo_passos += velocidade_chao * delta * 2.8
	var alvo_passos := sin(ciclo_passos) * 0.65 if is_on_floor() and velocidade_chao > 0.1 else 0.0
	angulo_passos = lerpf(angulo_passos, alvo_passos, 1.0 - exp(-18.0 * delta))
	Pessoa.animar_passos(modelo, angulo_passos)
	modelo.position.y = absf(sin(ciclo_passos)) * 0.035 if is_on_floor() and velocidade_chao > 0.1 else 0.0

	if global_position.y < LIMITE_QUEDA:
		caiu.emit()
		respawn()

extends CharacterBody3D

signal capturou

const Pessoa = preload("res://pessoa.gd")
const INICIO := Vector3(-4, 0.02, -5)

# O circuito contorna o obstáculo central da praça.
const PONTOS: Array[Vector3] = [
 INICIO, Vector3(4, 0.02, -5), Vector3(4, 0.02, 1),
 Vector3(-4, 0.02, 1),
]
const VIZINHOS := [[1, 3], [0, 2], [1, 3], [2, 0]]
const ALCANCE := 7.0
const TEMPO_SEM_VISAO := 0.9
const DURACAO_ALERTA_PERDIDO := 2.0
const VELOCIDADE_PATRULHA := 1.6
const VELOCIDADE_PERSEGUICAO := 3.6

var alvo: CharacterBody3D
var modelo: Node3D
var alerta: Label3D
var ponto_patrulha := 1
var perseguindo := false
var ultima_posicao_vista := Vector3.ZERO
var tempo_sem_visao := 0.0
var tempo_alerta_perdido := 0.0
var ciclo_passos := 0.0


func _ready() -> void:
	# Camada separada para o guarda. Ele ainda colide com o cenário.
	collision_layer = 2
	collision_mask = 1
	var colisao := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.36
	capsula.height = 2.0
	colisao.shape = capsula
	colisao.position.y = 1.0
	add_child(colisao)

	var marinho := Color(0.08, 0.14, 0.31)
	modelo = Pessoa.criar(Color(0.36, 0.66, 0.9), marinho, marinho, false, false, true)
	add_child(modelo)

	alerta = Label3D.new()
	alerta.position.y = 2.65
	alerta.font_size = 100
	alerta.outline_size = 16
	alerta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(alerta)
	voltar_ao_inicio()


func voltar_ao_inicio() -> void:
	global_position = INICIO
	velocity = Vector3.ZERO
	ponto_patrulha = 1
	modelo.rotation.y = -PI / 2.0
	perseguindo = false
	tempo_sem_visao = 0.0
	tempo_alerta_perdido = 0.0
	alerta.hide()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(alvo):
		return
	var ate_jogador := alvo.global_position - global_position
	if ate_jogador.length() < 0.65:
		capturou.emit()
		return

	if tempo_alerta_perdido <= 0.0 and _enxerga_jogador(ate_jogador):
		ultima_posicao_vista = Vector3(clampf(alvo.global_position.x, -5.5, 5.5), 0.02, clampf(alvo.global_position.z, -6.0, 5.0))
		tempo_sem_visao = TEMPO_SEM_VISAO
	else:
		tempo_sem_visao = maxf(0.0, tempo_sem_visao - delta)

	var estava_perseguindo := perseguindo
	perseguindo = tempo_sem_visao > 0.0

	if perseguindo:
		tempo_alerta_perdido = 0.0
		alerta.text = "!"
		alerta.modulate = Color(1.0, 0.17, 0.18)
		alerta.show()
	else:
		if estava_perseguindo:
			tempo_alerta_perdido = DURACAO_ALERTA_PERDIDO
		else:
			tempo_alerta_perdido = maxf(0.0, tempo_alerta_perdido - delta)

		alerta.text = "?"
		alerta.modulate = Color(1.0, 0.85, 0.2)
		alerta.visible = tempo_alerta_perdido > 0.0

	var destino := _destino_perseguicao() if perseguindo else _destino_patrulha()
	var direcao := destino - global_position
	direcao.y = 0.0
	direcao = direcao.normalized()
	var velocidade := VELOCIDADE_PERSEGUICAO if perseguindo else VELOCIDADE_PATRULHA
	velocity.x = direcao.x * velocidade
	velocity.z = direcao.z * velocidade

	if direcao.length_squared() > 0.0:
		modelo.rotation.y = atan2(-direcao.x, -direcao.z)
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

	var movendo := get_real_velocity().length() > 0.15
	ciclo_passos += delta * (15.0 if perseguindo else 7.0)
	var amplitude := 0.62 if perseguindo else 0.32
	var angulo := sin(ciclo_passos) * amplitude if movendo else 0.0
	Pessoa.animar_passos(modelo, angulo)

	if global_position.y < -3.0:
		voltar_ao_inicio()


func _destino_patrulha() -> Vector3:
	if _distancia_no_chao(global_position, PONTOS[ponto_patrulha]) < 0.2:
		ponto_patrulha = (ponto_patrulha + 1) % PONTOS.size()
	var inicio := _ponto_proximo(global_position)
	return _proximo_passo(inicio, ponto_patrulha)


func _destino_perseguicao() -> Vector3:
	var inicio := _ponto_proximo(global_position)
	var fim := _ponto_proximo(ultima_posicao_vista)
	if inicio == fim and _caminho_livre(global_position, ultima_posicao_vista):
		return ultima_posicao_vista
	return _proximo_passo(inicio, fim)


func _proximo_passo(inicio: int, fim: int) -> Vector3:
	var rota := buscar_rota(inicio, fim)
	if rota.is_empty():
		return global_position
	if rota.size() > 1 and _caminho_livre(global_position, PONTOS[rota[1]]):
		return PONTOS[rota[1]]
	return PONTOS[inicio]


static func buscar_rota(inicio: int, fim: int) -> Array[int]:
	var fila: Array[int] = [inicio]
	var anterior := {inicio: -1}
	var indice := 0

	while indice < fila.size() and not anterior.has(fim):
		var atual := fila[indice]
		indice += 1
		for vizinho: int in VIZINHOS[atual]:
			if anterior.has(vizinho):
				continue
			anterior[vizinho] = atual
			fila.append(vizinho)

	var rota: Array[int] = []
	if anterior.has(fim):
		var passo := fim
		while passo != -1:
			rota.push_front(passo)
			passo = anterior[passo]
	return rota


func _ponto_proximo(pos: Vector3) -> int:
	var melhor := 0
	var menor_distancia := INF
	for i in range(PONTOS.size()):
		var distancia := _distancia_no_chao(pos, PONTOS[i])
		if distancia < menor_distancia and _caminho_livre(pos, PONTOS[i]):
			melhor = i
			menor_distancia = distancia
	return melhor


func _caminho_livre(origem: Vector3, destino: Vector3) -> bool:
	origem.y = 0.45
	destino.y = 0.45
	if origem.is_equal_approx(destino):
		return true

	var lado := (destino - origem).normalized().cross(Vector3.UP) * 0.38
	for deslocamento in [Vector3.ZERO, lado, -lado]:
		var raio := PhysicsRayQueryParameters3D.create(
			origem + deslocamento, destino + deslocamento, 1, [alvo.get_rid()]
		)
		if not get_world_3d().direct_space_state.intersect_ray(raio).is_empty():
			return false
	return true


func _distancia_no_chao(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _enxerga_jogador(direcao: Vector3) -> bool:
	if alvo.global_position.z < -7.0 or alvo.global_position.z > 6.0:
		return false
	if direcao.length_squared() > ALCANCE * ALCANCE:
		return false

	var frente := -modelo.global_basis.z
	if not perseguindo and frente.dot(direcao.normalized()) < 0.38:
		return false

	var olhos := global_position + Vector3.UP * 1.65
	var centro_alvo := alvo.global_position + Vector3.UP
	var raio := PhysicsRayQueryParameters3D.create(olhos, centro_alvo, 1)
	return get_world_3d().direct_space_state.intersect_ray(raio).get("collider") == alvo

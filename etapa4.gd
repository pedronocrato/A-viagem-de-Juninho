extends "res://etapa2.gd"
# Etapa 4 (storyboard cenas 04, 05 e 27): professor e saída do Bloco K.
# Herda o Bloco K inteiro das Etapas 2 e 3 e acrescenta:
#  04 Encontro com professor ... professor ao lado do portão "SAÍDA BLOQUEADA", balão "E"
#  05 Conversa em anime ........ caixa de diálogo com a fala da cena (Espaço avança)
#  27 Saída liberada ........... com 3/5 diplomas o portão fica verde, ">>" acende,
#                                o professor acena e a passagem leva ao Bloco T

const Pessoa = preload("res://pessoa.gd")

const DIPLOMAS_PARA_LIBERAR := 3  # a cena 27 mostra a saída liberada com 3/5
const POSICAO_PROFESSOR := Vector3(-2.6, 0.0, -22.6)
const RAIO_CONVERSA := 2.5
const PROXIMA_CENA := "res://Etapa1.tscn"  # Bloco T; troque quando a Etapa 5 existir

var professor: Node3D
var bolha: Label3D
var ombro_aceno: Node3D
var faixas: Node3D
var npc_perto := false
var conversou := false
var saida_liberada := false
var concluindo := false
var tempo_aceno := 0.0


func _ready() -> void:
	super()
	_preparar_portao()
	_criar_professor()
	_bloco_t_ao_fundo()
	_criar_passagem()
	hud.dialogo_fechado.connect(_ao_fechar_dialogo)


func _process(delta: float) -> void:
	super(delta)
	if concluindo or hud.ativo:
		return
	if npc_perto and Input.is_action_just_pressed("interagir"):
		_conversar()
	elif conversou and not saida_liberada and coletados >= DIPLOMAS_PARA_LIBERAR:
		_liberar_saida()
	if saida_liberada and ombro_aceno != null:
		tempo_aceno += delta
		ombro_aceno.rotation.z = 2.6 + sin(tempo_aceno * 8.0) * 0.3


# ------------------------------------------------------------ cena 04: portão
func _preparar_portao() -> void:
	# A Etapa 2 esconde a placa do portão; aqui ela volta como "SAÍDA BLOQUEADA".
	portao_k["placa"].show()
	portao_k["rotulo"].show()
	faixas = Node3D.new()
	portao_k["corpo"].add_child(faixas)
	for i in range(12):
		var cor := Color(0.95, 0.75, 0.1) if i % 2 == 0 else Color(0.08, 0.08, 0.1)
		_malha(faixas, Vector3(1.0, 0.55, 0.06), Vector3(-5.5 + i, 0.5, 0.13), cor)


func _criar_professor() -> void:
	# Paletó marrom, camisa azul-clara, barba, óculos e livro azul, como no storyboard.
	var paleto := Color(0.42, 0.27, 0.16)
	var cabelo := Color(0.2, 0.12, 0.08)
	professor = Pessoa.criar(paleto, Color(0.11, 0.11, 0.15), cabelo)
	professor.position = POSICAO_PROFESSOR
	professor.rotation.y = PI  # de frente para quem chega pela praça
	add_child(professor)
	_malha(professor, Vector3(0.2, 0.62, 0.03), Vector3(0, 1.17, -0.18), Color(0.72, 0.82, 0.95))
	_malha(professor, Vector3(0.4, 0.15, 0.04), Vector3(0, 1.6, -0.23), cabelo)
	_malha(professor, Vector3(0.44, 0.08, 0.03), Vector3(0, 1.8, -0.235), Color(0.05, 0.05, 0.07))
	_malha(professor, Vector3(0.09, 0.32, 0.25), Vector3(-0.39, 0.82, -0.1), Color(0.1, 0.25, 0.65))
	_preparar_aceno()

	var area := Area3D.new()
	area.name = "ConversaProfessor"
	area.position = POSICAO_PROFESSOR + Vector3(0, 1.0, 0)
	area.collision_layer = 0
	var volume := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = RAIO_CONVERSA
	volume.shape = esfera
	area.add_child(volume)
	# "E" azul-marinho com contorno branco, como o balão do storyboard.
	bolha = _texto3d(area, "E", Vector3(0, 1.95, 0), 96, Color(0.05, 0.1, 0.28), true, 0.012, 28)
	bolha.outline_modulate = Color.WHITE
	bolha.hide()
	area.body_entered.connect(_perto_do_professor.bind(true))
	area.body_exited.connect(_perto_do_professor.bind(false))
	add_child(area)


func _preparar_aceno() -> void:
	# Pessoa.criar não dá nome aos braços: acha o direito pela posição e o
	# pendura num pivô no ombro para poder levantar e acenar (cena 27).
	for parte in professor.get_children():
		var braco := parte as MeshInstance3D
		if braco != null and braco.position.is_equal_approx(Vector3(0.39, 1.12, 0)):
			ombro_aceno = Node3D.new()
			ombro_aceno.position = Vector3(0.39, 1.42, 0)
			professor.add_child(ombro_aceno)
			professor.remove_child(braco)
			ombro_aceno.add_child(braco)
			braco.position = Vector3(0, -0.3, 0)
			return


func _perto_do_professor(corpo: Node3D, entrou: bool) -> void:
	if corpo != jogador:
		return
	npc_perto = entrou
	bolha.visible = entrou


# ---------------------------------------------------------- cena 05: conversa
func _conversar() -> void:
	jogador.travado = true
	guarda.set_physics_process(false)  # ninguém é capturado no meio da conversa
	var ate_professor := professor.global_position - jogador.global_position
	jogador.modelo.rotation.y = atan2(-ate_professor.x, -ate_professor.z)
	professor.rotation.y = atan2(ate_professor.x, ate_professor.z)

	var linhas: Array = []
	var faltam := DIPLOMAS_PARA_LIBERAR - coletados
	if not conversou:
		linhas.append("Aqui estudamos Direito. Procure o bloco J!")
		if faltam > 0:
			linhas.append("A saída está bloqueada. Traga %d diplomas e eu libero a passagem." % DIPLOMAS_PARA_LIBERAR)
		else:
			linhas.append("Você já tem os diplomas. A saída está liberada!")
	elif faltam > 0:
		linhas.append("Ainda falta%s %d diploma%s para liberar a saída." % [
				"m" if faltam > 1 else "", faltam, "s" if faltam > 1 else ""])
	else:
		linhas.append("A saída está liberada. O bloco T fica logo depois do portão. Boa aula!")
	conversou = true
	hud.abrir("Professor", linhas)


func _ao_fechar_dialogo() -> void:
	# Pequena pausa para o Espaço do diálogo não virar um pulo.
	await get_tree().create_timer(0.25).timeout
	if concluindo:
		return
	jogador.travado = false
	guarda.set_physics_process(true)


# ----------------------------------------------------- cena 27: saída liberada
func _liberar_saida() -> void:
	saida_liberada = true
	tempo_aceno = 0.0
	portao_k["corpo"].collision_layer = 0
	portao_k["cerca"].hide()
	faixas.hide()
	(portao_k["placa"].material_override as StandardMaterial3D).albedo_color = Color(0.1, 0.5, 0.2)
	portao_k["rotulo"].text = "SAÍDA\nLIBERADA"
	portao_k["seta"].show()
	hud.toast("Saída liberada!", 3.0)


func _bloquear_saida() -> void:
	saida_liberada = false
	portao_k["corpo"].collision_layer = 1
	portao_k["cerca"].show()
	faixas.show()
	(portao_k["placa"].material_override as StandardMaterial3D).albedo_color = Color(0.8, 0.1, 0.1)
	portao_k["rotulo"].text = "SAÍDA\nBLOQUEADA"
	portao_k["seta"].hide()
	if ombro_aceno != null:
		ombro_aceno.rotation.z = 0.0


func _resolver_morte() -> void:
	super()


func _bloco_t_ao_fundo() -> void:
	# Na cena 27 o Bloco T aparece ao longe, depois do portão.
	var concreto := Color(0.56, 0.53, 0.62)
	_malha(self, Vector3(16, 9, 8), Vector3(8, 3, -52), concreto)
	_malha(self, Vector3(4.5, 12, 5), Vector3(8, 4.5, -47.5), concreto.lightened(0.1))
	_texto3d(self, "T", Vector3(8, 7.5, -44.95), 160, Color(0.08, 0.1, 0.35), false, 0.03, 0)
	for x in [1.5, 4.0, 12.0, 14.5]:
		_malha(self, Vector3(1.8, 1.4, 0.1), Vector3(x, 3.2, -47.95), Color(1.0, 0.67, 0.29), true)


func _criar_passagem() -> void:
	# Faixa logo atrás do portão: atravessar com a saída liberada conclui o Bloco K.
	var area := Area3D.new()
	area.name = "PassagemK"
	area.position = Vector3(0, 1.5, -25.6)
	area.collision_layer = 0
	var volume := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(12, 3, 0.8)
	volume.shape = caixa
	area.add_child(volume)
	area.body_entered.connect(_atravessar)
	add_child(area)


func _atravessar(corpo: Node3D) -> void:
	if corpo != jogador or not saida_liberada or concluindo or reiniciando:
		return
	concluindo = true
	jogador.travado = true
	guarda.set_physics_process(false)
	var transicao = preload("res://transicao.gd").new()
	add_child(transicao)
	transicao.mostrar("res://arte/transicoes/k_para_t.png", "Bloco T · Moda")
	await transicao.terminou
	if ResourceLoader.exists(PROXIMA_CENA):
		get_tree().change_scene_to_file(PROXIMA_CENA)
	else:
		get_tree().change_scene_to_file("res://Menu.tscn")

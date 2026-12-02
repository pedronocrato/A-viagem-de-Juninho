extends "res://campus.gd"
const Jogador=preload("res://jogador.gd")
var jogador
var hud
var guarda
var perseguidor
var codigos:=0
var recuperando:=false
var corrida:=false
var tempo:=12.0
var finalizando:=false
var rotulo_checkpoint:Label3D
var cronometro:Label
static func percurso()->Array:
 return [[Vector3(0,0,0),Vector2(14,16)], [Vector3(4,0.5,-12),Vector2(4,4)], [Vector3(4,1,-18),Vector2(3.8,4)], [Vector3(-1,1.5,-24),Vector2(4,4)], [Vector3(-1,1.5,-31),Vector2(5,5)], [Vector3(0,1.5,-51),Vector2(8,32)]]
func _ready()->void:
 _ambiente(true)
 for trecho in percurso():
  _solido(trecho[0]-Vector3(0,0.5,0),Vector3(trecho[1].x,1,trecho[1].y),Color(0.19,0.32,0.40))
 _solido(Vector3(-8,4,-20),Vector3(1,12,52),Color(0.15,0.22,0.32))
 _texto3d(self,"J · COMPUTAÇÃO",Vector3(0,3,-4),65,Color(0.3,1,0.8))
 _texto3d(self,"Lógica, algoritmos e descobertas",Vector3(0,2.4,-4),32,Color.WHITE)
 # Torres de servidores na praça, com um circuito livre em volta.
 _solido(Vector3(0,1.3,-2),Vector3(2,2.6,1.2),Color(0.07,0.12,0.19))
 for y in [0.5,1.0,1.5,2.0]:
  _malha(self,Vector3(1.5,0.04,0.02),Vector3(0,y,-1.38),Color(0.15,1,0.7),true)
 for z in range(-40,-67,-6):
  for x in [-4,4]:
   _malha(self,Vector3(0.08,0.08,5),Vector3(x,1.6,z),Color(0.1,0.8,0.9),true)
 _solido(Vector3(0,3.5,-68),Vector3(10,4,1),Color(0.15,0.25,0.34))
 _texto3d(self,"SALA DE COMPUTAÇÃO",Vector3(0,4,-67.4),55,Color.WHITE)
 for i in range(5):
  var pos=[Vector3(-2,1.2,2),Vector3(4,1.7,-12),Vector3(4,2.2,-18),Vector3(-1,2.7,-24),Vector3(0,2.7,-31)][i]
  _codigo(pos,["IF","FOR","WHILE","ELSE","RETURN"][i])
 _checkpoint()
 hud=preload("res://hud.gd").new()
 add_child(hud)
 jogador=Jogador.new()
 jogador.position=Vector3(0,0.2,5)
 jogador.ponto_inicial=jogador.position
 jogador.caiu.connect(_morrer)
 add_child(jogador)
 guarda=preload("res://seguranca_t.gd").new()
 guarda.alvo=jogador
 guarda.capturou.connect(_morrer)
 add_child(guarda)
 perseguidor=preload("res://seguranca_final.gd").new()
 perseguidor.alvo=jogador
 perseguidor.capturou.connect(_morrer)
 add_child(perseguidor)
 perseguidor.set_physics_process(false)
 codigos=get_node("/root/Viagem").restaurar("J","codigo")
 hud.set_contagem_com_arte(preload("res://arte/codigo.svg"),codigos,5)
 hud.toast("Bloco J: colete os códigos e encontre sua sala!",5)
 cronometro=Label.new()
 cronometro.position=Vector2(20,135)
 cronometro.add_theme_font_size_override("font_size",24)
 cronometro.add_theme_constant_override("outline_size",5)
 hud.add_child(cronometro)
 _area(Vector3(0,3,-36),Vector3(8,5,0.8),_iniciar_corrida)
 _area(Vector3(0,3,-66),Vector3(8,5,0.8),_chegar)
func _area(pos:Vector3,tam:Vector3,acao:Callable)->void:
 var a:=Area3D.new()
 a.position=pos
 a.collision_layer=0
 var c:=CollisionShape3D.new()
 var b:=BoxShape3D.new()
 b.size=tam
 c.shape=b
 a.add_child(c)
 a.body_entered.connect(acao)
 add_child(a)
func _codigo(pos:Vector3,texto:String)->void:
 var a:=Area3D.new()
 a.position=pos
 a.add_to_group("codigo")
 _malha(a,Vector3(0.8,0.55,0.12),Vector3.ZERO,Color(0.04,0.25,0.2),true)
 _texto3d(a,texto,Vector3(0,0,-0.09),40,Color(0.3,1,0.7))
 var c:=CollisionShape3D.new()
 var sp:=SphereShape3D.new()
 sp.radius=0.75
 c.shape=sp
 a.add_child(c)
 a.body_entered.connect(_coletar.bind(a))
 add_child(a)
func _coletar(corpo:Node3D,item:Area3D)->void:
 if corpo!=jogador or item.is_queued_for_deletion():return
 get_node("/root/Viagem").coletar("J",item.position)
 item.queue_free()
 codigos+=1
 hud.set_contagem_com_arte(preload("res://arte/codigo.svg"),codigos,5)
 hud.toast("Todos os códigos! 5/5" if codigos==5 else "Código coletado! %d/5" % codigos,2.5)
func _checkpoint()->void:
 _malha(self,Vector3(1,0.3,1),Vector3(-2.3,1.65,-31),Color(0.2,0.5,0.7))
 var gema=_malha(self,Vector3(0.45,0.7,0.45),Vector3(-2.3,2.3,-31),Color(0.2,0.8,1),true)
 gema.rotation_degrees=Vector3(20,0,35)
 rotulo_checkpoint=_texto3d(self,"CHECKPOINT",Vector3(-2.3,3,-31),40,Color.WHITE)
 _area(Vector3(-1,2.5,-31),Vector3(4.5,3,4),_ativar_checkpoint)
func _ativar_checkpoint(corpo:Node3D)->void:
 if corpo!=jogador:return
 jogador.ponto_inicial=Vector3(-1,1.7,-31)
 rotulo_checkpoint.text="CHECKPOINT ATIVO"
 rotulo_checkpoint.modulate=Color(0.3,1,0.7)
func _iniciar_corrida(corpo:Node3D)->void:
 if corpo!=jogador or corrida or finalizando or recuperando:return
 corrida=true
 tempo=12
 perseguidor.voltar_ao_inicio()
 perseguidor.set_physics_process(true)
 hud.toast("O sinal vai tocar! Corra até a sala!",3)
func _process(delta:float)->void:
 for item in get_tree().get_nodes_in_group("codigo"):item.rotate_y(delta)
 if corrida and not finalizando:
  tempo=maxf(0,tempo-delta)
  cronometro.text="ÚLTIMA CORRIDA: %.1f s" % tempo
  if tempo<=0:_morrer()
 else:cronometro.text=""
func _morrer()->void:
 if recuperando or finalizando:return
 recuperando=true
 corrida=false
 guarda.set_physics_process(false)
 perseguidor.set_physics_process(false)
 if get_node("/root/Viagem").registrar():return
 jogador.respawn()
 guarda.voltar_ao_inicio()
 perseguidor.voltar_ao_inicio()
 hud.toast("%d/3 mortes. De volta ao checkpoint." % get_node("/root/Viagem").mortes,2)
 await get_tree().create_timer(1.5).timeout
 recuperando=false
 guarda.set_physics_process(true)
func _chegar(corpo:Node3D)->void:
 if corpo!=jogador or finalizando:return
 finalizando=true
 corrida=false
 get_tree().change_scene_to_file.call_deferred("res://Final.tscn")

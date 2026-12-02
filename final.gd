extends Control
var etapa:=0
var fundo:TextureRect
var titulo:Label
var texto:Label
var botoes:HBoxContainer
var pronto:=false
func _ready()->void:
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 fundo=TextureRect.new()
 fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 fundo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 fundo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
 add_child(fundo)
 var painel:=PanelContainer.new()
 painel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
 painel.offset_top=-240
 var estilo:=StyleBoxFlat.new()
 estilo.bg_color=Color(0.025,0.04,0.09,0.96)
 estilo.border_color=Color(0.8,0.67,0.35)
 estilo.border_width_top=2
 estilo.content_margin_left=32
 estilo.content_margin_right=32
 estilo.content_margin_top=16
 estilo.content_margin_bottom=16
 painel.add_theme_stylebox_override("panel",estilo)
 add_child(painel)
 var box:=VBoxContainer.new()
 painel.add_child(box)
 titulo=Label.new()
 titulo.add_theme_font_size_override("font_size",28)
 titulo.add_theme_color_override("font_color",Color(1,0.84,0.5))
 box.add_child(titulo)
 texto=Label.new()
 texto.add_theme_font_size_override("font_size",20)
 texto.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 texto.size_flags_vertical=Control.SIZE_EXPAND_FILL
 box.add_child(texto)
 botoes=HBoxContainer.new()
 box.add_child(botoes)
 _mostrar()
 await get_tree().create_timer(0.4).timeout
 pronto=true
func _botao(nome:String,acao:Callable)->void:
 var b:=Button.new()
 b.text=nome
 b.custom_minimum_size=Vector2(180,42)
 b.pressed.connect(acao)
 botoes.add_child(b)
func _mostrar()->void:
 for b in botoes.get_children():
  botoes.remove_child(b)
  b.queue_free()
 fundo.texture=load("res://arte/final/chegada.png" if etapa==0 else "res://arte/final/aula.png")
 if etapa==0:
  titulo.text="Finalmente, a sala certa!"
  texto.text="Juninho atravessou os blocos K, T e C e chegou ao J. Depois de tanta correria, encontrou sua turma a tempo da primeira aula."
 elif etapa==1:
  titulo.text="Professor · A primeira aula"
  texto.text="Bem-vindo, Juninho! Pode se sentar. Hoje vamos aprender IF: uma condição que decide se um trecho de código será executado."
 elif etapa==2:
  titulo.text="IF · Uma decisão de cada vez"
  texto.text="Se a condição for verdadeira, executamos o bloco do IF. Caso contrário, podemos executar o ELSE.
Exemplo: se você encontrou sua sala, entre e aprenda; senão, continue procurando!"
 elif etapa==3:
  titulo.text="Juninho"
  texto.text="Depois dessa viagem, acho que já pratiquei bastante esse tal de IF! Agora começa a verdadeira aventura: aprender Computação."
 else:
  var v=get_node("/root/Viagem")
  titulo.text="PLATINA CONQUISTADA!" if v.total()==20 else "VIAGEM CONCLUÍDA!"
  texto.text="K · Diplomas %d/5    T · Roupas %d/5    C · Plantas %d/5    J · Códigos %d/5
Total: %d/20. %s" % [v.colecoes.K.size(),v.colecoes.T.size(),v.colecoes.C.size(),v.colecoes.J.size(),v.total(),"Você encontrou todos os coletáveis!" if v.total()==20 else "Rejogue e encontre os 20 coletáveis para conquistar a platina."]
  _botao("Jogar novamente",_recomecar)
  _botao("Menu inicial",func():get_tree().change_scene_to_file("res://Menu.tscn"))
  _botao("Sair",func():get_tree().quit())
  return
 _botao("Continuar · Espaço",_avancar)
func _avancar()->void:
 if not pronto or etapa>=4:return
 etapa+=1
 _mostrar()
func _unhandled_input(event:InputEvent)->void:
 if event.is_action_pressed("ui_accept") and not event.is_echo():
  get_viewport().set_input_as_handled()
  _avancar()
func _recomecar()->void:
 get_node("/root/Viagem").nova_viagem()
 get_tree().change_scene_to_file("res://Etapa4.tscn")

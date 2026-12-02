extends Node
var mortes := 0
var colecoes := {"K":{},"T":{},"C":{},"J":{}}
var reinicios := 0
func nova_viagem() -> void:
 mortes=0
 colecoes={"K":{},"T":{},"C":{},"J":{}}
 reinicios=0
func registrar() -> bool:
 mortes += 1
 if mortes < 3: return false
 mortes=0
 colecoes={"K":{},"T":{},"C":{},"J":{}}
 reinicios+=1
 get_tree().change_scene_to_file.call_deferred("res://Etapa4.tscn")
 return true
func coletar(bloco:String,pos:Vector3)->void:
 colecoes[bloco][str(pos)]=true
func restaurar(bloco:String,grupo:String)->int:
 for item in get_tree().get_nodes_in_group(grupo):
  if colecoes[bloco].has(str(item.position)): item.queue_free()
 return colecoes[bloco].size()
func total()->int:
 var n:=0
 for bloco in colecoes: n+=colecoes[bloco].size()
 return n

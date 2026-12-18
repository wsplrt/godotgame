extends Node3D
var target=Vector2i.ZERO
var exposure=0.
var rest=0.
var next=Vector2i.ZERO
func hunt(dt,nav,player,noise,rooms):
 rest-=dt
 visible=rest<=0 and randf()>.13
 var dist=position.distance_to(player.position)
 if rest>0: return false
 if noise>.35 and dist<14: target=player.tile(player.position)
 var here=player.tile(position)
 if target==Vector2i.ZERO or target==here: target=rooms.pick_random()
 if next==Vector2i.ZERO or position.distance_to(Vector3(next.x*3,1,-next.y*3))<.05:
  var path=nav.get_id_path(here,target)
  next=path[1] if path.size()>1 else here
 position=position.move_toward(Vector3(next.x*3,1,-next.y*3),dt*(1.65 if noise>.35 else .84))
 exposure=clampf(exposure+dt*(1. if dist<4.8 else -2.),0,6)
 if exposure>=6:
  rest=22
  exposure=0
  return true
 return false

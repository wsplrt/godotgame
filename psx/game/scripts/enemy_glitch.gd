extends Node3D
var exposure=0.
var target=-3.
var alert=0.
func spawn(w):
 w.add_child(self)
 for i in range(15):
  var body=w.box(0,0,0,.42 if i<12 else .25,.1,.17,w.G,Vector3(.5,.64,.57),-.55)
  body.reparent(self)
  body.position=Vector3(0,.38+i*.1,0)
 position=Vector3(0,0,-21)
func hunt(player,dt,noisy):
 if noisy:alert=3.
 alert-=dt
 if abs(position.z-target)<.3:target=-37. if target>-10 else -3.
 var dest=player.position if alert>0 else Vector3(.45,0,target)
 dest.y=0
 position=position.move_toward(dest,dt*(1.54 if alert>0 else .85))
 for child in get_children():child.position.x=randf_range(-.13,.13)
 var d=Vector2(position.x,position.z).distance_to(Vector2(player.position.x,player.position.z))
 exposure=clamp(exposure+dt*(1. if d<3. else -1.4),0.,6.)
 if exposure>=6.:
  position.z=-38 if player.position.z>-20 else 2
  alert=0
  exposure=0
  return -1.
 return d

extends Camera3D
var yaw=0.0
var pitch=0.0
var lag=0.0
var pace=0.0
var step=0.0
var sensitivity=1.0
func look(delta_mouse):
 yaw-=delta_mouse.x*.003*sensitivity
 pitch=clamp(pitch-delta_mouse.y*.003*sensitivity,-1.35,1.35)
 if abs(yaw-rotation.y)>2.3: lag=.5
func tile(p): return Vector2i(round(p.x/3),round(-p.z/3))
func walk(dt,tiles):
 lag=max(0.,lag-dt)
 rotation.x=pitch
 rotation.y=lerp(rotation.y,yaw,min(1.,dt*(5. if lag>0 else 32.)))
 var move=Input.get_vector('left','right','forward','back')
 var v=Vector3(move.x,0,move.y).rotated(Vector3.UP,rotation.y)
 pace=move.length()*(.26 if Input.is_key_pressed(KEY_SHIFT) else 1.)
 for axis in [0,2]:
  var p=position
  p[axis]+=v[axis]*dt*2.6*pace
  var ok=true
  for dx in [-.32,.32]:
   for dz in [-.32,.32]:
    if not tiles.has(tile(p+Vector3(dx,0,dz))): ok=false
  if ok: position=p
 step+=pace*dt*2.1
 position.y=1.52+sin(step*TAU)*.038
 if step>=1:
  step-=1
  return true
 return false

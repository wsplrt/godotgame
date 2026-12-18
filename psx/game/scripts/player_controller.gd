extends Camera3D
var yaw=0.
var pitch=0.
var moving=false
var quiet=false
var stride=0.
var delay=0.
var turn=0.
func look(delta,sensitivity):
 yaw-=delta.x*sensitivity*.002
 pitch=clamp(pitch-delta.y*sensitivity*.002,-1.3,1.3)
 turn+=delta.x*sensitivity*.002
 if abs(turn)>2.5:
  delay=.5
  turn=0.
func walk(dt,w,limit):
 turn=move_toward(turn,0.,dt*2.)
 delay=max(0.,delay-dt)
 if delay<=0:rotation=Vector3(pitch,yaw,0.)
 var input=Input.get_vector('left','right','forward','backward')
 quiet=Input.is_key_pressed(KEY_SHIFT)
 var dir=Vector3(input.x,0,input.y).rotated(Vector3.UP,yaw)
 var speed=.74 if quiet else 2.45
 moving=input.length()>.1
 if moving:stride+=dt*speed*4.
 for axis in [0,2]:
  var next=position
  next[axis]+=dir[axis]*speed*min(dt,.08)
  var inside=next.x<1.57
  for center in w.rooms:
   if abs(next.z-center)<.67 and next.x<2.52:inside=true
   if abs(next.z-center)<1.77 and next.x>=2.52 and next.x<7.65:inside=true
  var legal=next.x>-1.43 and inside and next.z<limit and next.z>-40.99
  for rect in w.blocks:
   if rect.has_point(Vector2(next.x,next.z)):legal=false
  if legal:position=next
 position.y=1.54+.032*sin(stride)

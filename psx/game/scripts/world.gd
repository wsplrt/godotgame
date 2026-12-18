extends Node3D
var shader=Shader.new()
var mats={}
var blocks=[]
var fans=[]
var rooms=[]
const C='concrete_wall_004'
const M='metal_plate'
const R='rusty_metal'
const G='metal_grate_rusty'
const W=Vector3.ONE
const RED=Vector3(2,.035,.008)
func prepare():
 var modules=''
 for key in ['vertex_snap','affine_uv']:
  modules+=load('res://shaders/psx_'+key+'.gdshader').code.replace('shader_type spatial;','')+'\n'
 var body=load('res://shaders/psx_dither_fog.gdshader').code
 shader.code=body.left(body.find('uniform float distortion'))+modules+body.substr(body.find('uniform sampler'))
func part(mesh,pos,size,tex,tint,glow,tiles):
 var n=MeshInstance3D.new()
 add_child(n)
 n.mesh=mesh
 n.position=pos
 n.scale=size
 var key=str([tex,tint,glow,tiles])
 if !mats.has(key):
  var mat=ShaderMaterial.new()
  mat.shader=shader
  mat.set_shader_parameter('photo',load('res://textures/'+tex+'.png'))
  mat.set_shader_parameter('tint',tint)
  mat.set_shader_parameter('tiles',tiles)
  mat.set_shader_parameter('glow',abs(glow))
  mat.set_shader_parameter('anomaly',glow<0)
  mats[key]=mat
 n.material_override=mats[key]
 return n
func box(x,y,z,w,h,l,t=C,col=W,g=0.,tile=Vector2.ONE):
 return part(BoxMesh.new(),Vector3(x,y,z),Vector3(w,h,l),t,col,g,tile)
func pipe(x,y,z,d,h,axis=0,t=R,col=W,g=0.):
 var m=CylinderMesh.new()
 m.radial_segments=10
 m.height=1
 var n=part(m,Vector3(x,y,z),Vector3(d,h,d),t,col,g,Vector2(2,2))
 if axis==1:n.rotation.x=PI/2
 if axis==2:n.rotation.z=PI/2
 return n
func sign_at(text,pos,s,angle=0.,color=Color('d1d9c9')):
 var n=Label3D.new()
 n.font=load('res://title.ttf')
 n.font_size=64
 n.outline_size=0
 n.pixel_size=s/64.
 n.text=text
 n.modulate=color
 n.position=pos
 n.rotation.y=angle
 add_child(n)
 return n
func obstruction(x,z,w,l):
 blocks.append(Rect2(x-w/2.-.23,z-l/2.-.23,w+.46,l+.46))
func build(level):
 for j in range(24):
  var z=5.-j*2
  for a in range(4):
   var x=a-1.5
   box(x,-.06,z,1,.12,2,G if a in [0,3] else 'concrete_floor_damaged_01',W*2.35)
   box(x,3.38,z,1,.12,2,C)
  for side in [-1,1]:
   if level>0 and side==1 and j in [4,8,12,16,20]:
    chamber(z,level,j/4)
    continue
   for i in range(3):
    box(side*2.1,.56+1.12*i,z,.2,1.12,2,'long_white_tiles' if level==4 else ('dark_brick_wall' if level==3 else C),W*1.35)
   box(side*1.99,.78,z,.03,.09,2,R,RED)
   box(side*1.96,.13,z,.1,.24,2,M,W*.48)
   for a in range(3):
    xpipe(side*(1.75-.255*a),2.92+.09*a,z,.32-.065*a)
   if side==-1:
    for a in range(4):xpipe(-1.84,.44+.27*a,z,.21)
   if j%2==0:
    box(side*1.86,1.6,z+1,.26,3.2,.22,M,W*.43)
    box(side*1.85,1.6,z+1,.32,3.2,.07,R,W*.7)
    box(side*1.56,2.72,z+1,.9,.12,.2,R)
    for k in range(3):box(side*1.86,.4+k*.19,z+1,.33,.09,.09,M,Vector3(2,1.4,.1),.22)
  if j%2==0:
   box(0,3.17,z+1,4,.19,.25,R)
   for a in range(5):xpipe(-.87+a*.15,3.11,z,.095)
  else:
   for a in range(5):xpipe(-.87+a*.15,3.11,z,.095)
  if j%4==3:
   box(0,3,z-1,1.68,.16,.52,M)
   for a in [-.1,.1]:box(0,2.895,z-1,1.45,.06,.085,C,W,5.)
  if j%4==0 and (level==0 or j==0):
   box(1.9,2.3,z+1,.24,.38,.6,M)
   box(1.74,2.3,z+1,.14,.18,.48,C,RED,4.)
   for a in range(5):box(1.65,2.3,z+.8+a*.1,.04,.23,.018,M,W*.4)
   box(1.975,1.51,z+.21,.08,1.04,1.42,M,W*.38)
   sign_at('07',Vector3(1.89,1.55,z+.21),.94,-PI/2,Color('e66551'))
  if j%4==2:
   for a in range(10):
    var s=float(a)/9.
    box(-1.8+s*3.6,2.95-sin(s*PI)*.63,z,.43,.044,.054,R,W*.16).rotation.z=-.52*cos(s*PI)
  if level==2:box(0,.015,z,3.5,.02,2,'water',Vector3(.48,.88,1.4))
 for z in [6,-42]:box(0,1.6,z,4,3.4,.15,M)
 if level==0:
  box(1.55,1.55,-1.97,.82,3.1,.34,C,W*.58)
  sign_at("07",Vector3(1.55,1.6,-1.78),.77,0.,Color("ff8066"))
  for a in range(6):box(1.55,.44+a*.13,-1.78,.81,.05,.04,M,W*.1)
  box(1.55,2.35,-1.77,.65,.12,.1,C,RED,6.)
  return
 for z in [-6,-14,-22,-30]:
  var side=1 if z in [-6,-22] else -1
  box(side*1.23,1.57,z,1.55,3.14,.55,'dark_brick_wall')
  obstruction(side*1.23,z,1.55,.55)
  box(side*1.23,1.6,z+.32,1.27,1.3,.1,G)
  if level==1:
   var fan=pipe(side*1.23,1.6,z+.43,.23,.16,1)
   for a in range(3):
    var blade=box(0,0,0,1.14,.16,.06,M,W*1.7)
    blade.reparent(fan)
    blade.position=Vector3.ZERO
    blade.rotation=Vector3(0,a*PI/3,0)
   fans.append(fan)
  if level==2:pipe(side*1.24,1,z+.6,1.,2.,0,'green_metal_rust')
  if level==3:
   for a in range(7):
    box(side*1.23,.3+a*.34,z+.48,1.42,.08,.42,'wood_planks')
    for b in range(9):box(side*1.23-.56+b*.14,.46+a*.34,z+.48,.115,.24,.27,M,W*(.5+b%3))
  if level==4:
   box(side*1.26,.55,z+1.4,1.1,.3,2,'denim_fabric',W*2.)
   box(side*1.26,.76,z+.65,.85,.18,.42,'denim_fabric',W*3.)
   for a in [-1,1]:pipe(side*1.26+a*.44,.35,z+2.3,.08,.7)
   obstruction(side*1.26,z+1.4,1.1,2.)
  if level==5:pipe(side*1.24,1.5,z+.49,1.1,3.,0,M,RED,.35)
 if level>0:
  box(0,1.3,-41.7,2,2.6,.28,'green_metal_rust')
  sign_at('CORE' if level==5 else 'DESCENT',Vector3(0,2.1,-41.51),.36)
func xpipe(x,y,z,d):
 pipe(x,y,z,d,2,1)
 pipe(x,y,z+.91,d*1.23,.14,1,M)
func lighting(eye,lev,warp):
 for mat in mats.values():
  mat.set_shader_parameter('eye',eye)
  mat.set_shader_parameter('darkness',1.-.105*lev)
  mat.set_shader_parameter('distortion',warp)
func chamber(z,level,index):
 rooms.append(z)
 var t=[C,'green_metal_rust',C,'dark_brick_wall','long_white_tiles',M][level]
 for a in [-1,1]:
  box(2.05,1.55,z+a*1.59,.18,3.1,1.14,t)
  box(5,1.55,z+a*2.15,6,3.1,.2,t,W,0.,Vector2(3,2))
  box(1.92,1.44,z+a*.99,.22,3,.15,M)
  box(1.8,1.72,z+a*.99,.06,.68,.1,C,RED,1.5)
 box(8,1.55,z,.2,3.1,4.3,t,W,0.,Vector2(2,2))
 for x in [3,5,7]:
  box(x,3.18,z,2,.18,4.25,G)
  box(x,-.07,z,2,.14,4.25,'water' if level==2 else ('brown_mud_02' if level==1 else t),W*1.6,0.,Vector2(1,2))
  box(x,2.96,z,1.4,.06,.1,C,W,3.)
 sign_at('0'+str(index)+'  →',Vector3(1.37,2.26,z+.95),.21)
 for i in range(5):
  if level==3:
   box(7.12,.44+i*.48,z,.98,.1,3.5,'wood_planks')
   for k in range(14):box(7.1,.65+i*.48,z-1.5+k*.23,.72,.32,.18,M,W*(.8+k%4))
  elif level==4:
   box(7.5,1.,z-1.52+i*.76,.72,2.,.72,'green_metal_rust')
   box(7.11,1.35,z-1.52+i*.76,.04,.13,.33,C,RED,.52)
  else:
   pipe(7.44,1.6,z-1.52+i*.76,.61,3.2,0,t)
   for y in [.5,2.3]:pipe(7.44,y,z-1.52+i*.76,.67,.18,0,M,RED,.57)
 obstruction(7.36,z,1.45,4.)
 if level==2:
  pipe(4.,.7,z+1.,.93,1.4,0,'green_metal_rust')
  pipe(4.,1.85,z+1.,.34,2.3)
  obstruction(4.,z+1.,.92,.92)
 if level==4:
  box(4.,.59,z+1.,2.4,.35,.95,'denim_fabric',W*2.)
  box(4.8,.82,z+1.,.61,.15,.84,'denim_fabric',W*3.)
  obstruction(4.,z+1.,2.4,.95)
 if level==5:
  for i in range(5):pipe(5.,.05,z+.65+i*.16,.12,6.,2,M)

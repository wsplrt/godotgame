extends Node3D
var shader=Shader.new()
var grain=[]
var mats={}
var tiles={}
var dead=[]
var nav=AStarGrid2D.new()
var stage=0
var distorted=false
var flicker=[]
const DIR=[Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]
func _ready():
 for name_part in ['vertex_snap','affine_uv','dither_fog']:
  var source=load('res://shaders/psx_'+name_part+'.gdshader').code
  shader.code+=source if shader.code.is_empty() else source.replace('shader_type spatial;','')
 shader.code+='void fragment(){ALBEDO=finish_pixel(surface(affine,light_level),depth,FRAGCOORD.xy);}'
 for k in 4:
  var im=Image.create(64,64,false,Image.FORMAT_RGB8)
  for y in 64:
   for x in 64:
    var c=randf_range(.5,1.)
    if k==0 and (x<2 or y<2): c*=.33
    if k==1 and (y%16==0 or (x+16*int(y/16))%32==0): c*=.36
    if k==2 and x%8==0: c*=.54
    if k==3: c*=.62+sin(y*.6+x*.25)*.29
    im.set_pixel(x,y,Color(c,c,c))
  grain.append(ImageTexture.create_from_image(im))
func box(p,size,col,kind=0,glow=0.,parent=null):
 var m=MeshInstance3D.new()
 var mesh=BoxMesh.new()
 mesh.size=size
 m.mesh=mesh
 var key=str([size,col,kind,glow])
 if not mats.has(key):
  var mat=ShaderMaterial.new()
  mat.shader=shader
  mat.set_shader_parameter('tint',Vector3(Color(col).r,Color(col).g,Color(col).b))
  mat.set_shader_parameter('grain',grain[kind])
  mat.set_shader_parameter('tiling',Vector2(max(size.x,size.z),max(size.y,min(size.x,size.z)))*.8)
  mat.set_shader_parameter('density',.086+stage*.008)
  mat.set_shader_parameter('glow',max(0.,glow))
  mat.set_shader_parameter('glitch',1. if glow<0 else .33 if distorted else 0.)
  mats[key]=mat
  if glow==1.: flicker.append(mat)
 m.material_override=mats[key]
 if parent==null: add_child(m)
 else: parent.add_child(m)
 m.position=p
 return m
func at(c): return Vector3(c.x*3,0,-c.y*3)
func maze(level,removed):
 stage=level
 seed(893+level)
 var n=31+level*2
 var stack=[Vector2i(1,1)]
 tiles[stack[0]]=true
 while stack:
  var c=stack.back()
  var opts=[]
  for d in DIR:
   var t=c+d*2
   if t.x>0 and t.y>0 and t.x<n-1 and t.y<n-1 and not tiles.has(t): opts.append(d)
  if opts.is_empty(): stack.pop_back()
  else:
   var step=opts.pick_random()
   tiles[c+step]=true
   tiles[c+step*2]=true
   stack.append(c+step*2)
 nav.region=Rect2i(0,0,n,n)
 nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
 nav.update()
 nav.fill_solid_region(nav.region)
 for c in tiles:
  nav.set_point_solid(c,false)
  var count=0
  for d in DIR:
   if tiles.has(c+d): count+=1
  if count==1 and c!=Vector2i(1,1): dead.append(c)
 dead.shuffle()
 for c in removed:
  tiles.erase(c)
  nav.set_point_solid(c)
 for c in tiles: room(c)
func room(c):
 var p=at(c)
 var wet=stage==1
 box(p-Vector3.UP*.06,Vector3(3,.12,3),'50818a' if wet else '53635e',3 if wet else 0)
 box(p+Vector3.UP*3,Vector3(3,.12,3),'384846',2)
 for d in DIR:
  if not tiles.has(c+d):
   var a=at(d)/3
   var w=box(p+a*1.5+Vector3.UP*1.5,Vector3(3,3,.12),['687c73','546864','796854','91a29b','583e3c'][stage],1)
   w.rotation.y=PI*.5 if d.x else 0.
   var stripe=box(p+a*1.42+Vector3.UP,Vector3(3,.26,.08),'843f2e' if stage==4 else '234b48',2)
   stripe.rotation.y=w.rotation.y
 if (c.x+c.y)%3==0:
  box(p+Vector3.UP*2.88,Vector3(1.4,.08,.24),'d4fff2' if stage!=4 else 'ff4929',0,1.)
 var side=1 if not tiles.has(c+Vector2i.RIGHT) else -1
 if tiles.has(c+Vector2i(side,0)): return
 var a=p+Vector3.RIGHT*side*1.29
 match stage:
  0:
   for h in [2.25,2.61]: box(a+Vector3.UP*h,Vector3(.28,.28,3),'925740',2)
  1:
   box(a+Vector3.UP*.7,Vector3(.42,1.4,1.3),'527879',2)
   box(a+Vector3.UP*1.8,Vector3(.33,.93,.38),'9b542e')
  2:
   box(a+Vector3.UP*1.25,Vector3(.38,2.5,2.8),'af9470',2)
   for h in [1.,1.7,2.4]: box(a+Vector3.UP*h,Vector3(.45,.12,2.8),'322e26')
  3:
   box(a+Vector3.UP*.54,Vector3(.69,.19,2.),'cccac2')
   for z in [-.94,.94]: box(a+Vector3(0,.5,z),Vector3(.65,1,.09),'66716d',2)
  4:
   box(a+Vector3.UP*1.5,Vector3(.33,3,.54),'762c28',2)
   box(a+Vector3.UP*1.6,Vector3(.36,1.1,.23),'ff4523',0,.8)

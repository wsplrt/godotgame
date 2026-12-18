extends Node
const Worlds=['','01_ventilation','02_pump','03_archive','04_medblock','05_core']
const Recordings=['','still_here','pressure_falling','repeat','let_me_out','']
var world
var cam
var ui=CanvasLayer.new()
var mode='menu'
var level=0
var clock=preload('res://scripts/countdown.gd').new()
var save=preload('res://scripts/save_system.gd').new()
var audio=preload('res://scripts/radio.gd').new()
var end=preload('res://scripts/ending_manager.gd').new()
var puzzle=preload('res://scripts/pressure_system.gd').new()
var enemy
var actions=[]
var target
var time=0.
var notice=0.
var warp=0.
var limit=5.
var sens=1.
var volume=.75
var hud
var msg
var shade
var rim=[]
var stay=false
var restore=[]
var last_beat=-1
var last_voice=-1
var paused=false
func _ready():
 add_child(ui)
 add_child(audio)
 AudioServer.set_bus_volume_db(0,linear_to_db(volume))
 menu()
func clear(state):
 mode=state
 time=0.
 for child in ui.get_children():
  ui.remove_child(child)
  child.queue_free()
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if state=='play' else Input.MOUSE_MODE_VISIBLE
func rect(x,y,w,h,c):
 var r=ColorRect.new()
 r.position=Vector2(x,y)
 r.size=Vector2(w,h)
 r.color=c
 r.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui.add_child(r)
 return r
func text(s,x,y,size=10,wide=0):
 var n=Label.new()
 ui.add_child(n)
 n.position=Vector2(x,y)
 n.add_theme_font_override('font',load('res://pixel.ttf'))
 n.add_theme_font_size_override('font_size',size)
 n.add_theme_constant_override('outline_size',2)
 n.add_theme_color_override('font_outline_color',Color.BLACK)
 n.text=s
 if wide:
  n.custom_minimum_size.x=wide
  n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 return n
func button(s,y,fn):
 var n=Button.new()
 n.text=s
 n.flat=true
 n.alignment=HORIZONTAL_ALIGNMENT_LEFT
 n.position=Vector2(26,y)
 n.size=Vector2(216,19)
 n.add_theme_font_override('font',load('res://pixel.ttf'))
 n.add_theme_font_size_override('font_size',12)
 n.add_theme_color_override('font_hover_color',Color.TOMATO)
 n.add_theme_color_override('font_focus_color',Color.TOMATO)
 n.add_theme_stylebox_override('focus',StyleBoxEmpty.new())
 n.pressed.connect(fn)
 n.mouse_entered.connect(n.grab_focus)
 ui.add_child(n)
 return n
func menu():
 clear('menu')
 paused=false
 audio.stop_all()
 if world:world.queue_free()
 world=preload('res://scripts/world.gd').new()
 add_child(world)
 world.prepare()
 world.build(0)
 cam=Camera3D.new()
 world.add_child(cam)
 cam.position=Vector3(-.45,1.16,3.64)
 cam.rotation.y=.26
 cam.fov=74
 world.lighting(Vector3(0,0,20),0,0.)
 text('COUNT',26,42,29)
 text('DOWN',26,70,29).modulate=Color('ff4938')
 button('NEW GAME',123,new_game).grab_focus()
 if save.exists():button('CONTINUE',144,resume_game)
 button('SETTINGS',165,settings)
 button('QUIT',186,get_tree().quit)
 text('B-07   /   LINK ESTABLISHED',27,221,8)
func new_game():
 save.reset()
 clock.seconds=259198.
 clock.elapsed=0.
 load_level(1)
func resume_game():
 var data=save.read()
 save.stock=data[0]
 restore=data[1]
 load_level(restore[0])
func settings():
 clear('settings')
 rect(0,0,320,240,Color(0,0,0,.8))
 text('SETTINGS',30,28,18)
 for i in range(2):
  text(['Volume','Mouse sensitivity'][i],30,71+i*51,12)
  var slider=HSlider.new()
  slider.position=Vector2(32,91+i*51)
  slider.size=Vector2(225,15)
  slider.max_value=1 if i==0 else 3
  slider.min_value=0 if i==0 else .1
  slider.step=.05
  slider.value=volume if i==0 else sens
  slider.value_changed.connect(change.bind(i))
  ui.add_child(slider)
 button('BACK',192,back).grab_focus()
func change(v,i):
 if i:sens=v
 else:
  volume=v
  AudioServer.set_bus_volume_db(0,linear_to_db(v))
func back():
 if paused:pause()
 else:menu()
func pause():
 paused=true
 clear('pause')
 audio.stop_all()
 rect(0,0,320,240,Color(0,0,0,.86))
 text('PAUSED',30,16,18)
 text('WASD — move   Shift — quiet walk\nE — interact   Tab — radio',30,48)
 button('RESUME',85,play).grab_focus()
 var b=button('SAVE   /   TAPES: '+str(save.stock),108,record)
 b.disabled=cam.position.x>1.3 or save.stock==0 or !puzzle.found or cam.position.z>-2 or cam.position.z>=limit-2
 text('Saving seals the area behind you.\nRead the document and continue first.',30,131,9)
 button('SETTINGS',164,settings)
 button('MAIN MENU',186,menu)
func record():
 for item in actions:
  if item.id>=0 and item.id not in puzzle.done and item.pos.z+2.2>cam.position.z+1.:
   play()
   tell('First complete the tasks behind you')
   return
 save.stock-=1
 limit=cam.position.z+1.
 save.store([level,cam.position,cam.yaw,puzzle.done,puzzle.found,clock.seconds,limit])
 seal()
 play()
 tell('Saved. Passage sealed.')
func seal():world.box(0,1.5,limit+.2,4,3,.2,world.M)
func load_level(l):
 clear('loading')
 level=l
 audio.stop_all()
 audio.enabled=false
 warp=0.
 rect(0,0,320,240,Color.BLACK)
 text('0'+str(l)+'   /   '+puzzle.NAMES[l],10,50,16,300)
 text(['','You operate Bunker No. 7. The city is evacuated. Forty people depend on you. Hold out for 72 hours.','The water is rising. Listen to the pumps.','The voices know your name.','Your heartbeat gives you away.','They hear every step.'][l]+'\n\n'+puzzle.GOALS[l]+'\nFind the tape at the entrance and reach the airlock.',28,89,10,264)
 text('Do not press keys until loading is complete.',8,210,9,304)
func start():
 world.queue_free()
 world=load('res://scenes/level_'+Worlds[level]+'.tscn').instantiate()
 add_child(world)
 world.prepare()
 world.build(level)
 puzzle=preload('res://scripts/pressure_system.gd').new()
 enemy=preload('res://scripts/enemy_glitch.gd').new()
 enemy.spawn(world)
 cam=preload('res://scenes/player.tscn').instantiate()
 world.add_child(cam)
 cam.current=true
 cam.position=Vector3(0,1.54,4)
 limit=5.
 if restore:
  cam.position=restore[1]
  cam.yaw=restore[2]
  puzzle.done=restore[3]
  puzzle.found=restore[4]
  clock.seconds=restore[5]
  limit=restore[6]
  seal()
  restore=[]
 actions=[]
 station(-1,1.,1.,'RECORD')
 for i in range(puzzle.total(level)):
  station(i,4.85,-4.48-[0,1,3,4][i]*8. if puzzle.total(level)==4 else -4.48-i*16.,[ '', 'VALVE','PUMP',puzzle.VOICES[i],'INJECTOR','CIRCUIT'][level])
 if level==5:
  station(-3,-.85,-40.,'OFF')
  station(-4,.85,-40.,'STAY')
 else:station(-2,0,-41.,'AIRLOCK')
 last_voice=-1
 play()
 tell(puzzle.GOALS[level])
func station(id,x,z,title):
 var pos=Vector3(x,1.4,z)
 world.box(x,1.,z-.16,.67,2.,.35,world.M,world.W*.8)
 world.obstruction(x,z-.16,.67,.35)
 var lamp=world.box(x,1.84,z+.04,.46,.065,.1,world.C,world.RED,3.)
 world.sign_at(title,Vector3(x,1.63,z+.06),.143)
 if level==1 and id>=0:
  for j in range(8):
   var a=j*PI/4
   world.box(x+.22*sin(a),1.17+.22*cos(a),z+.13,.19,.046,.05,world.R,world.RED,1.5).rotation.z=-a
  for j in range(3):world.box(x,1.17,z+.13,.42,.04,.05,world.R,world.RED,1.5).rotation.z=j*PI/3
 else:
  world.box(x,1.19,z+.06,.39,.32,.07,'wood_planks' if id==-1 else world.G,world.W,1.)
  world.pipe(x,1.19,z+.13,.17,.1,1,world.M,world.RED,2.)
 actions.append({'id':id,'pos':pos,'title':title,'lamp':lamp})
func play():
 clear('play')
 paused=false
 notice=0.
 rim=[]
 for i in range(10):
  for r in [[i*2,0,2,240],[318-i*2,0,2,240],[0,i*2,320,2],[0,238-i*2,320,2]]:
   rim.append(rect(r[0],r[1],r[2],r[3],Color.TRANSPARENT))
 shade=rect(0,0,320,240,Color.TRANSPARENT)
 hud=text('',262,6,10)
 msg=text('',10,208,10,300)
func tell(s):
 msg.text=s
 notice=2.3
func interact():
 if not target:return
 var i=target.id
 if i==-1:
  puzzle.found=true
  audio.stop_all()
  if level in [1,5]:audio.sound('log','briefing' if level==1 else 'truth',-4.,1.,false)
  clear('note')
  rect(0,0,320,240,Color(0,0,0,.93))
  text('ARCHIVE   /   0'+str(level),10,24,16,300)
  text(puzzle.NOTES[level],22,64,11,276)
  text('[E]   Close',10,210,11,300)
 elif i<0:
  if !puzzle.found:tell('Find the recording at the entrance')
  elif puzzle.done.size()<puzzle.total(level):tell(puzzle.GOALS[level])
  elif level<5:load_level(level+1)
  else:finish(i==-4)
 else:
  tell(puzzle.use(level,i))
  if level==3 and i in puzzle.done:audio.sound('name',puzzle.VOICES[i],-3.,1.,false)
func finish(choice):
 stay=choice
 clear('ending')
 audio.stop_all()
 save.reset()
 for i in range(4):audio.sound('last'+str(i),'voice_countdown',-14.,.65+i*.12)
 shade=rect(0,0,320,240,Color.TRANSPARENT)
 msg=text('',0,112,16,320)
func _input(e):
 if e is InputEventMouseMotion and mode=='play':cam.look(e.relative,sens)
 if !(e is InputEventKey or e is InputEventMouseButton) or !e.is_pressed() or e.is_echo():return
 match mode:
  'loading':
   warp=.028
   start()
  'pause':
   if e.is_action('pause'):play()
  'settings':
   if e.is_action('pause'):back()
  'note':
   if e.is_action('interact') or e.is_action('pause'):
    audio.sound('log','')
    play()
    if level==3:
     puzzle.replay=0.
     last_voice=-1
  'play':
   if e.is_action('pause'):pause()
   elif e.is_action('radio'):
    audio.enabled=!audio.enabled
    tell('Receiver on' if audio.enabled else 'Receiver off')
   elif e.is_action('interact'):interact()
func _process(dt):
 time+=dt
 match mode:
  'menu':
   audio.sound('hum','ventilation_hum',-9.)
   if fmod(time,14.)>13.7:audio.sound('noise','radio_static',-23.,1.)
   else:audio.sound('noise','')
  'loading':
   if time>7.:start()
  'play':update_game(dt)
  'ending':
   shade.color=Color(0,.45 if stay else 0.,.21 if stay else 0.,min(1.,time/4))
   for i in range(4):
    if time>1.+i and (!stay or i>0):audio.sound('last'+str(i),'')
    elif stay and i==0:audio.sound('last0','voice_countdown',-6.,.71)
   if time>4.:msg.text=end.title(stay)
   if time>9.:
    clear('credits')
    rect(0,0,320,240,Color.BLACK)
    msg=load('res://scenes/ending_credits.tscn').instantiate()
    ui.add_child(msg)
    msg.add_theme_font_override('font',load('res://pixel.ttf'))
    msg.add_theme_font_size_override('font_size',12)
    msg.size.x=320
    msg.text=end.CREDITS
  'credits':
   msg.position.y=240-time*17
   if time>=30:menu()
func update_game(dt):
 cam.walk(dt,world,limit)
 warp=move_toward(warp,0.,dt*.002)
 world.lighting(cam.position,level,warp)
 for fan in world.fans:fan.rotate_y(dt*3.)
 hud.text=clock.tick(dt)
 var loud=cam.moving and !cam.quiet
 var d=enemy.hunt(cam,dt,loud or audio.enabled)
 if d<0:
  save.lose()
  tell('Tape erased')
 puzzle.noise=clamp(puzzle.noise+dt*(2. if loud or audio.enabled else -.55),0.,1.)
 puzzle.pulse=clamp(puzzle.pulse+dt*(.18 if loud else -.22),0.,1.)
 var strain=max(enemy.exposure/6.,puzzle.pulse if level==4 else 0.)
 for j in range(rim.size()):rim[j].color=Color(.69,0,0,strain*(1.-floor(j/4.)*.1))
 shade.color=Color(0,0,0,1. if d<0 else enemy.exposure/6.)
 audio.tune(level,cam.position.z)
 audio.sound('hum','ventilation_hum' if d>5 else '',-6.-level*2.,.98-puzzle.done.size()*.08)
 audio.sound('feet','footsteps' if loud else '',-7.)
 audio.sound('heart','heartbeat',-30.+strain*26.,.91+strain*.85)
 audio.sound('enemy',Recordings[level] if d<5 else '',[-10.,-19.,-10.,-6.,-1.,-10.][level],.65+level*.12)
 target=null
 var best=2.45
 puzzle.beat=fmod(time,1.)
 for item in actions:
  var dist=item.pos.distance_to(cam.position)
  var done=item.id in puzzle.done or (item.id==-1 and puzzle.found)
  item.lamp.visible=!done and (level!=2 or item.id<0 or abs(puzzle.beat-.5)<.19)
  if dist<best and (item.pos-cam.position).normalized().dot(-cam.basis.z)>.54:
   target=item
   best=dist
 notice-=dt
 if notice<0:
  msg.text=''
  if target:
   var caption=target.title
   if target.id==-3:caption='Shut down the system'
   if target.id==-4:caption='Stay as operator'
   if level==2 and target.id>=0:caption+='   •   On the red light beat'
   msg.text='[E]  '+caption
 if level==2 and target and target.id>=0 and abs(puzzle.beat-.5)<.18 and last_beat!=int(time):
  audio.sound('beat','heartbeat',1.,1.6,false)
  last_beat=int(time)
 if puzzle.replay>=0:
  var k=int(puzzle.replay/1.6)
  if k>=4:
   puzzle.replay=-1.
   last_voice=-1
  else:
   if last_voice!=k:
    last_voice=k
    var name_on_tape=puzzle.VOICES[puzzle.ORDER[k]]
    audio.sound('name',name_on_tape,-2.,1.,false)
    tell(name_on_tape)
   puzzle.replay+=dt

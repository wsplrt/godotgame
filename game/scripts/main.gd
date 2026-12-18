extends Node
const LEVELS=['level_01_ventilation','level_02_pump','level_03_archive','level_04_medblock','level_05_core']
var clock=preload('res://scripts/countdown.gd').new()
var saves=preload('res://scripts/save_system.gd').new()
var radio=preload('res://scripts/radio.gd').new()
var ending=preload('res://scripts/ending_manager.gd').new()
var sys=preload('res://scripts/pressure_system.gd').new()
var world=preload('res://scripts/world.gd').new()
var player=preload('res://scenes/player.tscn').instantiate()
var enemy
var ui=CanvasLayer.new()
var mode=''
var stage=0
var elapsed=0.
var flash=0.
var noise=0.
var objects=[]
var taken=false
var removed=[]
var visited=[]
var state={}
var volume=7
var sens=5
var options=[]
var rows=[]
var cursor=0
var notice
var subtitle
var prompt
var time
var shade
var red=[]
var message=''
var path_timer=0.
var direction=''
var archive_target=-1
func _ready():
 get_tree().auto_accept_quit=false
 add_child(world)
 add_child(player)
 add_child(radio)
 add_child(ui)
 player.near=.06
 player.fov=76
 state=get_tree().get_meta('run',{})
 volume=get_tree().get_meta('volume',7)
 sens=get_tree().get_meta('sens',5)
 apply_settings()
 if name=='main_menu':
  for y in range(-1,9): world.tiles[Vector2i(0,y)]=true
  for c in world.tiles: world.room(c)
  for j in range(-1,8):
   for side in [-1,1]:
    for y in [.25,.46,2.65]:
     world.box(Vector3(1.31*side,y,-j*3),Vector3(.16,.16,3),'6c5142',2)
    world.box(Vector3(1.39*side,1.5,-j*3),Vector3(.22,3,.18),'38403d')
   world.box(Vector3(0,2.75,-j*3),Vector3(3,.2,.18),'38403d')
  world.box(Vector3(1.27,1.96,-2.5),Vector3(.24,.21,.4),'ff2115',0,2.)
  world.box(Vector3(1.33,1.16,-2.5),Vector3(.17,2.32,1.5),'473f39',2)
  player.position=Vector3(-.95,1.54,1)
  menu('menu')
 elif name=='ending_credits':
  mode='ending'
  ending.stay=state.get('stay',false)
  shade=rect(Color.BLACK)
  notice=label('',13,0,96,320,48)
  if not ending.stay:
   for k in ['echo','voices','voice_countdown']: radio.play(k,-7,randf_range(.67,1.1))
 else:
  stage=LEVELS.find(str(name))
  sys.stage=stage
  mode='loading'
  rect(Color.BLACK)
  label('0%d   /   %s'%[stage+1,sys.TITLES[stage]],14,0,51,320,24)
  label(['The city is empty. Forty people in the shelter.\nI must maintain pressure.\nThe shift will last three days.','The water is rising.\nThe pumps only hear their own rhythm.','Forty voices. One magnetic tape.\nTurn on the receiver near the terminal.','Your heart is beating too fast.\nStand still to calm down.','Even one loud step near a circuit\ncan reset the protection.'][stage],11,0,83,320,66)
  label('Do not press keys until loading is complete.',9,0,193,320,22)
func apply_settings():
 AudioServer.set_bus_volume_db(0,linear_to_db(volume*.1))
 player.sensitivity=sens*.2
 get_tree().set_meta('volume',volume)
 get_tree().set_meta('sens',sens)
func rect(col,x=0,y=0,w=320,h=240):
 var r=ColorRect.new()
 r.color=col
 r.position=Vector2(x,y)
 r.size=Vector2(w,h)
 r.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui.add_child(r)
 return r
func label(txt,font,x,y,w,h,left=false):
 var l=Label.new()
 l.text=txt
 l.add_theme_font_size_override('font_size',font)
 l.add_theme_constant_override('outline_size',2)
 l.position=Vector2(x,y)
 l.size=Vector2(w,h)
 l.horizontal_alignment=0 if left else 1
 l.vertical_alignment=1
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui.add_child(l)
 return l
func clear():
 for child in ui.get_children(): child.queue_free()
func menu(kind):
 clear()
 mode=kind
 cursor=0
 rows=[]
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 rect(Color(0,0,0,.52 if kind=='menu' else .84))
 if kind=='menu':
  label('///   B U N K E R   N O. 7',9,23,21,200,15,true).modulate=Color('ff5344')
  label('COUNT\nDOWN',26,21,36,260,70,true)
  label('71:59:58',11,245,15,63,20).modulate=Color('ff5045')
  options=['New game']
  if saves.read_save(): options.append('Continue')
  options.append_array(['Settings','Quit'])
 elif kind=='pause':
  label('PAUSED',22,22,30,250,50,true)
  options=['Resume','Save  /  tapes: '+str(saves.tapes),'Settings','Main menu']
  label('Saving erases a visited dead end.',10,0,212,320,18)
 elif kind=='choice':
  label('CONSOLE   /   07',18,0,38,320,38)
  options=['Shut down the system','Stay as operator']
 else:
  label('SETTINGS',20,22,30,250,50,true)
  options=['Volume','Mouse','Back']
  label('←   /   →     adjust',10,0,210,320,18)
 for i in options.size(): rows.append(label('',13,24,112+i*22,274,21,true))
 select()
func select():
 for i in rows.size():
  rows[i].text=('>  ' if cursor==i else '    ')+options[i]
  if mode=='settings' and i<2: rows[i].text+='    < '+str(volume if i==0 else sens)+' >'
  rows[i].modulate=Color('ff5443') if cursor==i else Color.WHITE
func activate(s=1):
 if mode=='choice': return travel(5,{'stay':cursor==1})
 var choice=options[cursor]
 if choice.begins_with('Save'):
  hud()
  save_game()
 match choice:
  'New game': travel(0,{})
  'Continue':
   var data=saves.read_save()
   travel(data.stage,data)
  'Quit': shutdown()
  'Settings': menu('settings')
  'Resume': hud()
  'Main menu': travel(-1,{})
  'Back': menu('menu' if name=='main_menu' else 'pause')
  'Volume','Mouse':
   if cursor==0: volume=clampi(volume+s,0,10)
   else: sens=clampi(sens+s,1,10)
   apply_settings()
   select()
func travel(level,data):
 mode='change'
 get_tree().set_meta('run',data)
 var scene='main_menu' if level<0 else 'ending_credits' if level==5 else LEVELS[level]
 get_tree().change_scene_to_file('res://scenes/'+scene+'.tscn')
func start(warp):
 world.distorted=warp
 removed=state.get('removed',[])
 world.maze(stage,removed)
 player.position=state.get('pos',Vector3(3,1.52,-3))
 if not world.tiles.has(Vector2i(1,2)): player.yaw=-PI/2
 player.rotation.y=player.yaw
 sys.done=state.get('done',[])
 sys.valves=state.get('valves',[0,0,0])
 taken=state.get('taken',false)
 clock.left=state.get('left',259198.)
 saves.tapes=state.get('tapes',3)
 for i in sys.total()+2:
  var cell=world.dead[i]
  objects.append(cell)
  var p=world.at(cell)
  var col='ff4429' if i<sys.total() else 'fce3a1' if i==sys.total() else '4affbf'
  world.box(p+Vector3.UP*.54,Vector3(.65,1.08,.65),'344641',2)
  world.box(p+Vector3.UP*1.2,Vector3(.52,.25,.52),col,0,1.5)
  if stage==0 and i<3:
   for a in 4: world.box(p+Vector3.UP*1.53,Vector3(.98,.08,.08),col).rotation.y=PI*a/4
  if i==sys.total()+1:
   for x in [-1,1]: world.box(p+Vector3(x,1.5,0),Vector3(.24,3,.48),col,2,.52)
 enemy=preload('res://scripts/enemy_glitch.gd').new()
 world.add_child(enemy)
 enemy.position=world.at(world.dead.back())+Vector3.UP
 for i in 16: world.box(Vector3(randf_range(-.1,.1),i*.11-.8,0),Vector3(.56 if i<13 else .28,.09,.27),'b7cec4',2,-1.,enemy)
 hud()
 say(sys.HINTS[stage]+'\nTab — receiver   /   Esc — pause',6.)
func hud():
 clear()
 mode='play'
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 red=[]
 for i in 10:
  for r in [rect(Color.RED,i,0,1,240),rect(Color.RED,319-i,0,1,240),rect(Color.RED,0,i,320,1),rect(Color.RED,0,239-i,320,1)]: red.append(r)
 shade=rect(Color.TRANSPARENT)
 time=label('',10,249,5,65,16)
 prompt=label('',10,0,203,320,34)
 notice=label('',10,0,25,320,46)
 subtitle=label('',10,0,174,320,28)
 subtitle.modulate=Color('c1eadb')
func say(txt,duration=3.):
 message=txt
 flash=duration
func save_game():
 if not saves.tapes: return say('No tapes')
 for c in visited:
  if c!=player.tile(player.position) and not removed.has(c) and c!=player.tile(enemy.position) and c!=enemy.next:
   removed.append(c)
   world.tiles.erase(c)
   world.nav.set_point_solid(c)
   world.box(world.at(c)+Vector3.UP*1.5,Vector3(3,3,3),'242522')
   saves.store({'stage':stage,'valves':sys.valves,'done':sys.done,'pos':player.position,'taken':taken,'removed':removed,'left':clock.left})
   return say('Save complete. Room erased.')
 say('First visit an empty dead end and leave.')
func nearby():
 for i in objects.size():
  if player.position.distance_to(world.at(objects[i])+Vector3.UP*1.5)<1.85: return i
 return -1
func interact():
 var i=nearby()
 if i<0: return
 if i==sys.total():
  taken=true
  mode='record'
  rect(Color(.01,.02,.02,.95))
  label(sys.RECORDS[stage]+'\n\n[E]   Close',11,0,49,320,145)
 elif i<sys.total():
  if stage==0 and i not in sys.done:
   radio.play('knock',-7,.72+sys.valves[i]*.16)
  say(sys.use(i,noise))
  if stage==2 and not sys.ready():
   radio.active=false
   archive_target=-1
 elif not sys.ready(): say(sys.HINTS[stage])
 elif not taken: say('Find the document with the yellow indicator.')
 elif stage<4: travel(stage+1,{'left':clock.left,'tapes':saves.tapes})
 else: menu('choice')
func _input(e):
 if mode in ['menu','pause','settings','choice']:
  if e is InputEventMouseMotion or e is InputEventMouseButton:
   for i in rows.size():
    if rows[i].get_rect().has_point(e.position):
     cursor=i
     select()
     if e is InputEventMouseButton and e.pressed: activate(-1 if e.position.x<130 else 1)
     return
  if not e is InputEventKey or not e.pressed: return
  match e.keycode:
   KEY_UP,KEY_DOWN:
    cursor=wrapi(cursor+(1 if e.keycode==KEY_DOWN else -1),0,rows.size())
    select()
   KEY_ENTER,KEY_SPACE: activate()
   KEY_RIGHT,KEY_LEFT:
    if mode=='settings' and cursor<2: activate(1 if e.keycode==KEY_RIGHT else -1)
   KEY_ESCAPE:
    if mode=='settings': menu('menu' if name=='main_menu' else 'pause')
    elif mode!='menu': hud()
  return
 if mode=='loading' and e is InputEventKey and e.pressed and not e.echo: start(true)
 elif mode=='record' and e.is_action_pressed('use'): hud()
 elif mode=='play':
  if e is InputEventMouseMotion: player.look(e.relative)
  if e.is_action_pressed('pause'): menu('pause')
  elif e.is_action_pressed('radio'):
   radio.active=not radio.active
   if stage==2 and radio.active and not sys.ready():
    archive_target=(archive_target+1)%4
    while archive_target in sys.done: archive_target=(archive_target+1)%4
    say('Tape frequency: '+str(archive_target+1)+'   /   Tab — change',2.)
  elif e.is_action_pressed('use'): interact()
func guide(cell):
 var best=[]
 for i in objects.size():
  if i<sys.total() and (sys.done.has(i) or (stage==2 and archive_target>=0 and archive_target!=i)): continue
  if i==sys.total() and taken: continue
  if i>sys.total() and not (taken and sys.ready()): continue
  var path=world.nav.get_id_path(cell,objects[i])
  if best.is_empty() or path.size()<best.size(): best=path
 if best.size()<2: return 'Signal here'
 var angle=wrapf((world.at(best[1])-player.position).signed_angle_to(-player.basis.z,Vector3.UP),-PI,PI)
 return 'Ahead' if abs(angle)<.78 else 'Back' if abs(angle)>2.36 else 'Right' if angle>0 else 'Left'
func _process(dt):
 elapsed+=dt
 for mat in world.flicker: mat.set_shader_parameter('glow',.06 if randf()<.05 else 1.)
 if mode=='menu':
  radio.loop('ventilation_hum',true)
  radio.loop('radio_static',fmod(elapsed,13.)>12.7,-21)
  player.rotation.y=-.16+sin(elapsed*.38)*.036
 if mode=='loading' and elapsed>6.: start(false)
 elif mode=='ending':
  ending.elapsed+=dt
  notice.text=ending.text()
  if ending.stay:
   shade.color=Color(0,.62*clampf(1.-abs(ending.elapsed-3.)/5.,0.,1.),.19 if ending.elapsed<8 else 0.)
   radio.loop('voice_countdown',ending.elapsed<9,-6,.73)
  else:
   for i in 3:
    if ending.elapsed>1+i: radio.sounds[['echo','voices','voice_countdown'][i]].stop()
  if ending.elapsed>=39: travel(-1,{})
 elif mode=='play': play_frame(min(dt,.06))
func play_frame(dt):
 time.text=clock.tick(dt)
 if clock.left<=0: return travel(5,{'stay':false})
 if player.walk(dt,world.tiles): radio.play('footsteps',-5 if player.pace>.5 else -22)
 var cell=player.tile(player.position)
 if cell in world.dead and cell not in objects and cell not in visited: visited.append(cell)
 noise=maxf(noise-dt,1. if player.pace>.4 or (radio.active and stage!=4) else 0.)
 if stage==4 and noise>.5 and sys.done and not sys.ready():
  sys.done.clear()
  say('Noise! Circuits reset.')
 if enemy.hunt(dt,world.nav,player,noise,world.tiles.keys()):
  saves.lose()
  say('Tape damaged.')
 var close=enemy.rest<0 and player.position.distance_to(enemy.position)<6.
 var prev=sys.beat
 sys.tick(dt,player.pace,close)
 if stage==1 and sys.beat<prev: radio.play('knock',-4)
 if sys.pulse>=.99 and stage==3:
  sys.done.clear()
  sys.pulse=.6
  say('Tachycardia. Doses lost.')
 var ok=false
 for c in objects:
  if player.position.distance_to(world.at(c))<16: ok=true
 radio.update(stage,close,ok,sys.pulse,sys.done.size())
 subtitle.text=''
 if radio.active and ok:
  if stage==2: subtitle.text='[Receiver]  Three. One. Four. Two.'
  elif stage!=4:
   var pos=radio.sounds.voice_countdown.get_playback_position()
   subtitle.text='[Receiver]  '+('71 hours remaining…' if pos<2.2 else '59 minutes…' if pos<4.3 else '58 seconds…' if pos<6.7 else '57…' if pos<8.2 else '56…')
 for j in red.size(): red[j].modulate.a=(1.-j/40.)*sys.pulse*.52
 shade.color=Color(0,0,0,enemy.exposure/6.)
 var i=nearby()
 prompt.text=''
 if i>=0:
  var txt='Document' if i==sys.total() else 'Console' if stage==4 else 'Airlock'
  if i<sys.total(): txt=['Valve','Pump','Tape','Sedative','Circuit'][stage]+' '+str(i+1)
  prompt.text='[E]   '+txt
 path_timer-=dt
 if radio.active and path_timer<=0:
  path_timer=.23
  direction=guide(cell)
  if stage==2 and archive_target>=0 and not sys.ready(): direction+='  /  №'+str(archive_target+1)
 flash-=dt
 notice.text=message if flash>0 else (('Signal: ' if ok else 'Interference: ')+direction+'\n'+sys.HINTS[stage] if radio.active else '')
func shutdown():
 mode='closing'
 radio.stop_all()
 await get_tree().create_timer(.2).timeout
 get_tree().quit()
func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST: shutdown()

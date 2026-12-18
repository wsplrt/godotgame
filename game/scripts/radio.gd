extends Node
var sounds={}
var active=false
func _ready():
 for key in ['heartbeat','footsteps','ventilation_hum','radio_static','voice_countdown','knock','echo','code','voices']:
  var a=AudioStreamPlayer.new()
  add_child(a)
  a.stream=load('res://audio/'+key+'.wav')
  sounds[key]=a
func play(key,db=-10.,speed=1.):
 var a=sounds[key]
 a.volume_db=db
 a.pitch_scale=speed
 a.play()
func loop(key,on,db=-10.,speed=1.):
 var a=sounds[key]
 if not on: a.stop()
 elif not a.playing: play(key,db,speed)
 else:
  a.volume_db=db
  a.pitch_scale=speed
func stop_all():
 active=false
 for a in sounds.values(): a.stop()
func update(stage,close,signal_ok,pulse,progress):
 loop('ventilation_hum',not close,-10-stage*3,1.-progress*.05-(get_parent().sys.valves.reduce(func(a,b):return a+b,0)*.025 if stage==0 else 0.))
 loop('heartbeat',true,-27+20*pulse,.72+pulse*1.55)
 loop('radio_static',active and stage!=4,-25 if signal_ok else -9)
 loop('voice_countdown',active and signal_ok and stage not in [2,4],-9,1. if stage<3 else .73)
 loop('code',active and signal_ok and stage==2,-6)
 loop('echo',close and stage<4,[-19,-12,-10,-4,-80][stage],[.67,.42,1.,1.72,1.][stage])

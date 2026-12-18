extends Node
var channels={}
var enabled=false
func sound(key,file,db=-10.,pitch=1.,looping=true):
 if not channels.has(key):
  var a=AudioStreamPlayer.new()
  add_child(a)
  channels[key]=a
 var a=channels[key]
 a.volume_db=db
 a.pitch_scale=pitch
 if file=='':
  a.stop()
  return
 var sample=load('res://audio/'+file+'.wav')
 if sample!=a.stream or !a.playing or !looping:
  a.stream=sample
  a.play()
func stop_all():
 for a in channels.values():a.stop()
func tune(lev,z):
 var dist=abs(z+19.)
 sound('voice','voice_countdown' if enabled and dist<18 else '',-3.-dist,.99-lev*.053)
 sound('noise','radio_static' if enabled else '',-35.+dist)

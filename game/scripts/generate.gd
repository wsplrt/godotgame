extends SceneTree
func _init():
 seed(77)
 for key in ['ventilation_hum','footsteps','heartbeat','radio_static','knock']:
  var samples=PackedByteArray()
  var size=22050*(4 if key=='ventilation_hum' else 1)
  samples.resize(size*2)
  var filtered=0.
  for i in size:
   var t=i/22050.
   var n=randf_range(-1,1)
   filtered=filtered*.93+n*.07
   var v=n*.26
   match key:
    'ventilation_hum': v=.21*sin(t*TAU*53)+.13*sin(t*TAU*54)+filtered*.65
    'footsteps': v=(filtered*2+n*.12)*exp(-12*t)
    'heartbeat': v=.6*sin(t*TAU*49)*(exp(-25*t)+exp(-30*abs(t-.17)))
    'knock': v=.7*sin(t*TAU*94)*exp(-10*t)
   samples.encode_s16(i*2,int(clampf(v,-1,1)*32760))
  var wav=AudioStreamWAV.new()
  wav.format=AudioStreamWAV.FORMAT_16_BITS
  wav.mix_rate=22050
  wav.data=samples
  wav.save_to_wav('res://audio/'+key+'.wav')
 var speech={'voice_countdown':'Seventy one hours remaining. Fifty nine minutes. Fifty eight seconds. Fifty seven. Fifty six.','echo':'Can you hear me? Do not turn it off. I am still here.','voices':'We are here. We are here. Can you hear us? We are here.','code':'Three. One. Four. Two.'}
 for key in speech:
  OS.execute('espeak',['-v','en','-s','120','-p','29','-w',ProjectSettings.globalize_path('res://audio/'+key+'.wav'),speech[key]])
 quit()

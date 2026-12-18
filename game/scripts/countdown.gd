extends RefCounted
var left=259198.0
var phase=0.0
func tick(dt):
 phase=fmod(phase+dt,48.)
 left-=dt*(1. if phase<29 else 8. if phase<37 else 0. if phase<43 else -2.)
 return '%02d:%02d:%02d'%[int(left/3600),int(left/60)%60,int(left)%60]

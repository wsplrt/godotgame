extends RefCounted
var seconds=259198.
var elapsed=0.
func tick(dt):
 elapsed+=dt
 seconds-=dt*[1.,1.,3.,0.,-1.,1.,6.][int(elapsed/11)%7]
 var s=int(max(0,seconds))
 return '%02d:%02d:%02d'%[s/3600,s/60%60,s%60]

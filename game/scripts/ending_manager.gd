extends RefCounted
var elapsed=0.
var stay=false
func text():
 if elapsed<4: return ''
 if elapsed<9: return 'OPERATOR ONLINE' if stay else 'SHUT DOWN'
 return ['COUNTDOWN','Developer\nGPT 6.3 Astra','Engine\nGodot 4','Sound\nProcedural','Thanks for playing'][min(4,int((elapsed-9)/6))]

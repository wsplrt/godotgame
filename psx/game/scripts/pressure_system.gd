extends RefCounted
const NAMES=['','VENTILATION','PUMP ROOM','ARCHIVE','MEDICAL','CORE']
const GOALS=['','Close the three red valves.','Press E on the beat at each of the four pumps.','Remember the names on the tape and select them in order.','Find three injectors. Stop if your pulse is high.','Hold Shift. Disable three circuits in silence.']
const NOTES=['','Briefing 07. The city is evacuated. You are the only operator for 72 hours. Preserve the air for 40 people above. Why do I hear my own voice at the end of the tape?','Pressure log. Oxygen used in the residential sector in the last 72 hours: zero. Voices on the channel: 40. Sensor check: functional.','Audio copy register:\nAnna Boris Vera Gleb Ira Egor Ada Yana Maya Kira Ilya Yura Nina Mark Roman Olya Pavel Lev Sonya Dina Inga Dasha Zoya Fyodor Eva Ivan Raya Lida Vadim Yulia Pyotr Yakov Rita Oleg Vika Nika Lena Dima Lyuba Igor','Patient record 07. Occupation: operator. Persons in the shelter: one. Clear memory after each shift. Next shutdown in 72 hours.','Countdown protocol. There was no evacuation. All forty voices are recordings. One test subject. The timer counts down to your death. You can restart the cycle, but you will remain here forever.']
const VOICES=['Anna','Boris','Vera','Gleb']
const ORDER=[2,0,3,1]
var done=[]
var found=false
var pulse=0.
var noise=0.
var beat=0.
var replay=-1.
func total(l):return 4 if l in [2,3] else 3
func use(l,i):
 if i in done:return 'Already disabled'
 if l==2 and abs(beat-.5)>.19:return 'Off beat. Try again.'
 if l==3:
  if !found:return 'First listen to the tape at the entrance'
  if i!=ORDER[done.size()]:
   done.clear()
   replay=0.
   return 'Wrong. Listen again.'
 if l==4 and pulse>.72:return 'Calm down. Stand still.'
 if l==5 and noise>.05:return 'Too loud. Stay still.'
 done.append(i)
 pulse=0.
 return ['','Valve closed','Pump running','Voice matched','Injection administered','Circuit disabled'][l]

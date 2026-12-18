extends RefCounted
const TITLES=['VENTILATION','PUMP ROOM','ARCHIVE','MEDICAL','CORE']
const HINTS=['Valves 1–3: set I, III, II.','Press E at the pump on the beat.','Listen to the radio code. Repeat it.','Administer three doses. Stop if your pulse is high.','Three circuits. Hold Shift to walk quietly.']
const RECORDS=['Order 07. The city is evacuated.\nI am alone below. 40 people in the shelter.\nWe must hold out for 72 hours.','The flow sensor works.\nForty people are behind the wall.\nYet no one is consuming oxygen.','Audio archive: tracks 01–40.\nVoices on tape, not people.\nThere was no evacuation.','Experiment 07. The only subject\nis the ventilation operator.\nThe timer will shut him down, not the reactor.','I hear my own voice. The next\nrecording. If I shut it down, I die.\nOtherwise, I stay here forever.']
var stage=0
var done=[]
var valves=[0,0,0]
var targets=[1,3,2]
var pulse=.16
var beat=0.
var code=[2,0,3,1]
func total(): return [3,4,4,3,3][stage]
func ready(): return done.size()==total()
func tick(dt,speed,near):
 beat=fmod(beat+dt,1.5)
 pulse=clampf(pulse+dt*((.23 if near else 0.)+(.065*speed if stage==3 else .025*speed)-(.26 if speed==0 else .035)),.12,1.)
func use(id,noise):
 if done.has(id): return 'Already connected'
 match stage:
  0:
   valves[id]+=1
   if valves[id]!=targets[id]: return 'Position '+['0','I','II','III'][valves[id]]+'  /  required '+['0','I','II','III'][targets[id]]
  1:
   if beat>.33 and beat<1.32: return 'Off beat'
  2:
   if code[done.size()]!=id:
    done.clear()
    return 'Wrong order. Start again.'
  3:
   if pulse>.54: return 'Pulse too high. Stand still.'
   pulse=.12
  4:
   if noise>.1:
    done.clear()
    return 'Noise! Protection reset the circuits.'
 done.append(id)
 return 'Circuit restored. Go to the exit.' if ready() else ['Pressure changed','Pump running','Recording accepted','Dose administered','Circuit disabled'][stage]

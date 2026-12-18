extends RefCounted
const FILE='user://bunker.dat'
var tapes=3
func read_save():
 if not FileAccess.file_exists(FILE): return {}
 return FileAccess.open(FILE,FileAccess.READ).get_var()
func store(data):
 tapes-=1
 data.tapes=tapes
 FileAccess.open(FILE,FileAccess.WRITE).store_var(data)
func lose():
 tapes=max(0,tapes-1)
 var data=read_save()
 if data:
  data.tapes=min(data.tapes,tapes)
  FileAccess.open(FILE,FileAccess.WRITE).store_var(data)

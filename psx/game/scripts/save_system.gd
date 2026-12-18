extends RefCounted
const PATH='user://cassette.save'
var stock=3
func exists():return FileAccess.file_exists(PATH)
func store(state):
 var f=FileAccess.open(PATH,FileAccess.WRITE)
 if f:f.store_var([stock,state])
func read():return FileAccess.open(PATH,FileAccess.READ).get_var()
func lose():
 stock=max(0,stock-1)
 if exists():store(read()[1])
func reset():
 stock=3
 if exists():DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))

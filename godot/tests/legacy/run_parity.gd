extends SceneTree
const Parity=preload("res://tests/legacy/parity.gd")
var failures=0
func _initialize():
	Parity.new().run(func(ok,label):
		if not ok: failures+=1; printerr(label))
	print("WEB / GODOT PARITY: ",failures," failures")
	quit(0 if failures==0 else 1)

extends SceneTree
func _initialize():
	call_deferred("begin")
func begin():
	var judge=load("res://tests/judge.gd").new()
	root.add_child(judge)
	judge.run()


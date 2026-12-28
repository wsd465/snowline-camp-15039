extends SceneTree
# In the assessment checkout the grader sits outside the student project.
func _initialize():call_deferred("begin")
func begin():
	var path=ProjectSettings.globalize_path("res://").path_join("../reference/tests/judge.gd").simplify_path()
	if not FileAccess.file_exists(path):
		print("The separate assessment kit is required.")
		quit(2)
		return
	var code=GDScript.new()
	code.source_code=FileAccess.get_file_as_string(path)
	if code.reload()!=OK:
		quit(2)
		return
	var judge=code.new()
	root.add_child(judge)
	judge.run()


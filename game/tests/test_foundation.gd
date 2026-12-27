extends SceneTree

func _initialize() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 12:
		await physics_frame
	var ok := true
	ok = ok and main.player != null
	ok = ok and main.form_nodes.size() == 3
	main.set_form(2, true)
	ok = ok and main.form == 2 and main.form_nodes[2].visible
	main._toggle_scent()
	ok = ok and main.scent_on and main.scent_points.size() == 34
	main.set_form(0, true)
	ok = ok and main.form_nodes[0].visible
	print("THE HOLLOW MOON foundation: ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)

extends SceneTree

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out := "res://../shots/fundacao.png"
	var form := 2
	for arg in args:
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
		if arg.begins_with("--form="):
			form = int(arg.trim_prefix("--form="))
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 20:
		await process_frame
	main.set_form(form, true)
	if "--quad" in args:
		main.set_physics_process(false)
		main.quadruped = true
	main.player.position = Vector3(0, 0.1, 12)
	main.visual_root.rotation.y = PI + 0.55
	main.cam_yaw = 0.55
	main.cam_pitch = -0.13
	main.camera_rig.global_position = main.player.position + Vector3(0, 2.0, 0)
	for i in 25:
		await process_frame
	var image := root.get_texture().get_image()
	var err := image.save_png(out)
	print("shot saved: ", out, " err=", err)
	quit(0 if err == OK else 1)

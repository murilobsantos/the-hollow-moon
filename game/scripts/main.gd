extends Node3D
## The Hollow Moon — fundação jogável v0.1
## Mundo low-poly noturno, três formas, transformação, quadrúpede e faro.
## Tudo construído por código para iterar sem depender de editor/assets externos.

enum Form { HUMAN, HYBRID, BEAST }

const FORM_NAMES := ["The Man", "The Hybrid", "The Beast"]
const FORM_SPEED := [5.2, 7.2, 6.8]
const FORM_HEIGHT := [1.75, 2.15, 3.45]

var form: int = Form.HUMAN
var quadruped := false
var instinct := 100.0
var exposure := 0.0
var scent_on := false
var prey_caught := false
var elapsed := 0.0
var transform_pulse := 0.0
var morph_from := 1.0
var attack_timer := 0.0
var was_on_floor := true
var fall_speed := 0.0
var squash := 0.0
var dust: GPUParticles3D

var player: CharacterBody3D
var visual_root: Node3D
var form_nodes: Array[Node3D] = []
var beast_body: Node3D
var arm_pivots: Array[Node3D] = []
var leg_pivots: Array[Node3D] = []
var tail: Node3D
var beast_anim: AnimationPlayer

var camera_rig: Node3D
var spring_arm: SpringArm3D
var camera: Camera3D
var cam_yaw := 0.55
var cam_pitch := -0.28

var fire_light: OmniLight3D
var fire_flames: Array[MeshInstance3D] = []
var scent_points: Array[MeshInstance3D] = []
var prey: Node3D
var prey_target := Vector3.ZERO
var prey_timer := 0.0
var hunter: Node3D
var hunter_light: OmniLight3D
var hunter_angle := 0.0

var hud_form: Label
var hud_objective: Label
var hud_instinct: ProgressBar
var hud_exposure: ProgressBar
var hud_message: Label
var message_timer := 0.0

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 12222026
	_build_environment()
	_build_world()
	_build_player()
	_build_actors()
	_build_scent_trail()
	_build_camera()
	_build_hud()
	set_form(Form.HUMAN, true)
	_show_message("A lua cheia chama. Pressione F para se transformar.")
	if "--beast" in OS.get_cmdline_user_args():
		set_form(Form.BEAST, true)
		cam_yaw = 0.9
		cam_pitch = -0.22
	if "--hybrid" in OS.get_cmdline_user_args():
		set_form(Form.HYBRID, true)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# ---------------------------------------------------------------- materiais
func _mat(color: Color, roughness := 0.9, emission := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	if color.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
		m.disable_fog = emission > 1.0
	return m

func _add_mesh(parent: Node, mesh: Mesh, pos: Vector3, color: Color,
		rot := Vector3.ZERO, scl := Vector3.ONE, emission := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.material_override = _mat(color, 0.92, emission)
	parent.add_child(mi)
	return mi

func _box(parent: Node, pos: Vector3, size: Vector3, color: Color,
		rot := Vector3.ZERO, emission := 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add_mesh(parent, mesh, pos, color, rot, Vector3.ONE, emission)

func _sphere(parent: Node, pos: Vector3, radius: float, color: Color,
		scl := Vector3.ONE, emission := 0.0) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 7
	mesh.rings = 4
	return _add_mesh(parent, mesh, pos, color, Vector3.ZERO, scl, emission)

func _cone(parent: Node, pos: Vector3, radius: float, height: float, color: Color,
		rot := Vector3.ZERO, emission := 0.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 7
	return _add_mesh(parent, mesh, pos, color, rot, Vector3.ONE, emission)

func _cylinder(parent: Node, pos: Vector3, radius: float, height: float, color: Color,
		rot := Vector3.ZERO, top_radius := -1.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 7
	return _add_mesh(parent, mesh, pos, color, rot)

func _static_box(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)

# ---------------------------------------------------------------- ambiente
func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.012, 0.025, 0.055)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.22, 0.32, 0.52)
	env.ambient_light_energy = 0.95
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.fog_enabled = true
	env.fog_light_color = Color(0.10, 0.16, 0.28)
	env.fog_light_energy = 0.7
	env.fog_density = 0.012
	env.fog_sky_affect = 0.35
	env.glow_enabled = true
	env.glow_intensity = 0.65
	env.glow_strength = 0.9
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var moon_light := DirectionalLight3D.new()
	moon_light.rotation_degrees = Vector3(-52.0, -38.0, 0.0)
	moon_light.light_color = Color(0.72, 0.82, 1.0)
	moon_light.light_energy = 1.65
	moon_light.shadow_enabled = true
	add_child(moon_light)

	# Lua facetada e estrelas.
	_sphere(self, Vector3(20, 23, -72), 8.5, Color(0.82, 0.90, 1.0), Vector3.ONE, 1.6)
	for i in 90:
		var p := Vector3(rng.randf_range(-90, 90), rng.randf_range(24, 58), rng.randf_range(-95, -55))
		_sphere(self, p, rng.randf_range(0.05, 0.13), Color(0.85, 0.9, 1.0), Vector3.ONE, 1.2)

func _build_world() -> void:
	# Chão e caminho.
	_box(self, Vector3(0, -0.25, 0), Vector3(150, 0.5, 150), Color(0.075, 0.115, 0.10))
	_static_box(Vector3(0, -0.25, 0), Vector3(150, 0.5, 150))
	for i in 26:
		var t := float(i) / 25.0
		var p := Vector3(lerpf(-4.0, 13.0, t) + sin(t * 9.0) * 1.4, 0.035, lerpf(16.0, -18.0, t))
		_cylinder(self, p, rng.randf_range(0.8, 1.35), 0.07, Color(0.16, 0.17, 0.19))

	_build_village()
	_build_forest()
	_build_forest_identity()
	_build_shrine()
	_build_campfire(Vector3(0, 0, 7))
	_build_0ad()
	# Pedras e troncos.
	for i in 42:
		var p := Vector3(rng.randf_range(-58, 58), 0.25, rng.randf_range(-58, 42))
		if p.length() < 10.0:
			continue
		_sphere(self, p, rng.randf_range(0.35, 1.15), Color(0.13, 0.15, 0.18),
			Vector3(1.2, rng.randf_range(0.45, 0.8), 1.0))

# Peças do 0 A.D. (Wildfire Games), arte CC BY-SA 3.0 — atribuição nos
# créditos; manifesto em assets/0ad/MANIFESTO.md. Escala RTS ~0,42.
func _add_0ad(path: String, pos: Vector3, model_scale: float, yaw := 0.0) -> void:
	if not ResourceLoader.exists(path):
		return
	var model := (load(path) as PackedScene).instantiate() as Node3D
	model.position = pos
	model.scale = Vector3.ONE * model_scale
	model.rotation.y = yaw
	add_child(model)
	var stack: Array[Node] = [model]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			for i in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(i)
				if mat is BaseMaterial3D:
					var tinted := (mat as BaseMaterial3D).duplicate() as BaseMaterial3D
					tinted.albedo_color = Color(0.42, 0.47, 0.60)
					mi.set_surface_override_material(i, tinted)
		for child in node.get_children():
			stack.append(child)

func _build_0ad() -> void:
	var b := "res://assets/0ad/"
	# Vila: casas de variação + cabana na borda.
	_add_0ad(b + "casa-gaulesa.glb", Vector3(26, 0, -16), 0.42, -0.5)
	_add_0ad(b + "casa-britona.glb", Vector3(4, 0, -30), 0.42, 0.4)
	_add_0ad(b + "cabana-celta.glb", Vector3(27, 0, -27), 0.45, 0.9)
	_static_box(Vector3(26, 2.2, -16), Vector3(5.2, 4.4, 5.2))
	_static_box(Vector3(4, 2.2, -30), Vector3(5.2, 4.4, 5.2))
	# Praça e rua: poço, carroça, barris, lenha, cerca de pedra.
	_add_0ad(b + "poco.glb", Vector3(13, 0, -13), 0.5, 0.3)
	_add_0ad(b + "carroca.glb", Vector3(9, 0, -6), 0.42, 1.1)
	_add_0ad(b + "barril.glb", Vector3(12.2, 0, -11.4), 0.42, 0.2)
	_add_0ad(b + "barril.glb", Vector3(12.9, 0, -11.9), 0.42, 1.4)
	_add_0ad(b + "barril.glb", Vector3(23, 0, -12), 0.42, 2.2)
	_add_0ad(b + "pilha-lenha.glb", Vector3(14.5, 0, -20), 0.42, -0.3)
	_add_0ad(b + "pilha-lenha.glb", Vector3(6, 0, -17), 0.42, 1.2)
	for i in 4:
		_add_0ad(b + "cerca-pedra.glb", Vector3(2.0 + i * 4.3, 0, -4.5), 0.42, 0.05)
	# Fogueira de pedra sobre a fogueira procedural da clareira.
	_add_0ad(b + "fogueira.glb", Vector3(0, 0, 7), 0.42, 0.7)
	# Santuário e floresta: coluna caída, rochas, árvores.
	_add_0ad(b + "coluna-caida.glb", Vector3(-19, 0, -25), 0.45, 0.8)
	_add_0ad(b + "coluna-caida.glb", Vector3(-28, 0, -34), 0.45, 2.4)
	_add_0ad(b + "carvalho.glb", Vector3(-15, 0, 19), 0.45, 0.6)
	_add_0ad(b + "carvalho.glb", Vector3(16, 0, -34), 0.4, 2.0)
	for i in 26:
		var angle := rng.randf_range(0, TAU)
		var radius := rng.randf_range(19.0, 60.0)
		var pos := Vector3(cos(angle) * radius, 0, sin(angle) * radius - 6.0)
		if pos.x > 0.0 and pos.x < 30.0 and pos.z > -38.0 and pos.z < -2.0:
			continue
		if i % 3 == 0:
			_add_0ad(b + "arvore-morta.glb", pos, rng.randf_range(0.26, 0.36), rng.randf_range(0, TAU))
		else:
			_add_0ad(b + "pinheiro.glb", pos, rng.randf_range(0.38, 0.55), rng.randf_range(0, TAU))
	for i in 18:
		var pos := Vector3(rng.randf_range(-55, 55), 0, rng.randf_range(-55, 40))
		if pos.length() < 11.0:
			continue
		_add_0ad(b + "rocha-highland.glb", pos, rng.randf_range(0.45, 0.95), rng.randf_range(0, TAU))

func _build_house(pos: Vector3, yaw: float, scale_factor := 1.0) -> void:
	var house := Node3D.new()
	house.position = pos
	house.rotation.y = yaw
	house.scale = Vector3.ONE * scale_factor
	add_child(house)
	if ResourceLoader.exists("res://assets/casa.glb"):
		var model := (load("res://assets/casa.glb") as PackedScene).instantiate() as Node3D
		model.scale = Vector3.ONE * 3.1
		model.position.y = 2.64
		house.add_child(model)
		var mat := _post_shader(Color(0.10, 0.08, 0.06), Color(0.24, 0.19, 0.14), Color(0.9, 0.55, 0.25))
		var stack: Array[Node] = [model]
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			if node is MeshInstance3D:
				(node as MeshInstance3D).material_override = mat
			for child in node.get_children():
				stack.append(child)
		var lamp2 := OmniLight3D.new()
		lamp2.position = Vector3(0.8, 1.9, 3.2)
		lamp2.light_color = Color(1.0, 0.55, 0.2)
		lamp2.light_energy = 0.65
		lamp2.omni_range = 8.0
		house.add_child(lamp2)
		_static_box(pos + Vector3(0, 1.8 * scale_factor, 0), Vector3(5.4, 3.6, 5.2) * scale_factor)
		return
	_box(house, Vector3(0, 1.55, 0), Vector3(4.6, 3.1, 3.8), Color(0.34, 0.25, 0.17))
	# Vigas aparentes.
	for x in [-2.15, -0.75, 0.75, 2.15]:
		_box(house, Vector3(x, 1.55, 1.93), Vector3(0.18, 3.1, 0.08), Color(0.08, 0.055, 0.04))
	_box(house, Vector3(0, 2.95, 1.94), Vector3(4.65, 0.2, 0.08), Color(0.08, 0.055, 0.04))
	# Telhado em prisma.
	var roof_mesh := PrismMesh.new()
	roof_mesh.size = Vector3(5.3, 1.9, 4.5)
	_add_mesh(house, roof_mesh, Vector3(0, 4.0, 0), Color(0.11, 0.16, 0.25), Vector3(0, PI / 2.0, 0))
	# Porta e janelas quentes.
	_box(house, Vector3(-1.15, 1.05, 1.94), Vector3(0.95, 2.1, 0.1), Color(0.07, 0.045, 0.03))
	for x in [0.75, 1.65]:
		_box(house, Vector3(x, 1.75, 1.96), Vector3(0.62, 0.78, 0.08),
			Color(1.0, 0.58, 0.18), Vector3.ZERO, 2.2)
	_box(house, Vector3(0, 3.35, 1.96), Vector3(0.55, 0.62, 0.08),
		Color(1.0, 0.62, 0.2), Vector3.ZERO, 1.8)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0.8, 1.9, 2.6)
	lamp.light_color = Color(1.0, 0.55, 0.2)
	lamp.light_energy = 0.65
	lamp.omni_range = 7.0
	house.add_child(lamp)
	_static_box(pos + Vector3(0, 1.6 * scale_factor, 0),
		Vector3(4.8, 3.2, 4.0) * scale_factor)

func _build_village() -> void:
	_build_house(Vector3(11, 0, -14), -0.25, 1.05)
	_build_house(Vector3(18, 0, -9), -0.75, 0.92)
	_build_house(Vector3(8, 0, -22), 0.18, 1.18)
	_build_house(Vector3(20, 0, -20), -0.35, 1.0)
	_build_house(Vector3(15, 0, -29), 0.05, 0.88)
	# Cerca e estandarte vermelho escuro.
	for i in 12:
		_box(self, Vector3(4.5 + i * 1.15, 0.55, -7.5 + sin(i) * 0.25),
			Vector3(0.14, 1.1, 0.14), Color(0.13, 0.09, 0.06), Vector3(0, 0, rng.randf_range(-0.06, 0.06)))
	_cylinder(self, Vector3(6.5, 2.2, -8.5), 0.07, 4.4, Color(0.1, 0.07, 0.05))
	_box(self, Vector3(6.5, 3.35, -8.45), Vector3(0.95, 1.65, 0.06), Color(0.34, 0.045, 0.055))

func _build_tree(pos: Vector3, s: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * s
	tree.rotation.y = rng.randf_range(0, TAU)
	add_child(tree)
	_cylinder(tree, Vector3(0, 1.5, 0), 0.28, 3.0, Color(0.10, 0.07, 0.05), Vector3.ZERO, 0.17)
	var greens := [Color(0.045, 0.16, 0.14), Color(0.06, 0.20, 0.17), Color(0.08, 0.24, 0.19)]
	for i in 3:
		_cone(tree, Vector3(0, 3.4 + i * 1.55, 0), 1.85 - i * 0.42, 3.4,
			greens[i % greens.size()])

func _build_forest() -> void:
	for i in 190:
		var angle := rng.randf_range(0, TAU)
		var radius := rng.randf_range(17.0, 68.0)
		var p := Vector3(cos(angle) * radius, 0, sin(angle) * radius - 6.0)
		# Mantém clareira da vila, caminho e fogueira.
		if p.x > 2.0 and p.x < 27.0 and p.z > -36.0 and p.z < -3.0:
			continue
		if absf(p.x) < 7.0 and p.z > -8.0 and p.z < 20.0:
			continue
		_build_tree(p, rng.randf_range(0.85, 1.75))
	# Árvores próximas para enquadramento.
	_build_tree(Vector3(-8.5, 0, 3), 1.55)
	_build_tree(Vector3(9.5, 0, 5), 1.35)
	_build_tree(Vector3(-11, 0, -10), 1.8)

func _build_dead_tree(pos: Vector3, s: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * s
	tree.rotation.y = rng.randf_range(0, TAU)
	add_child(tree)
	if _add_meshy(tree, "res://assets/arvore-morta.glb", 3.4,
			_post_shader(Color(0.035, 0.033, 0.03), Color(0.13, 0.12, 0.11), Color(0.45, 0.60, 0.90)), 0.0):
		return
	var bark := Color(0.16, 0.14, 0.13)
	_cylinder(tree, Vector3(0, 2.0, 0), 0.34, 4.0, bark, Vector3(0.06, 0, 0.10), 0.13)
	for i in 6:
		var a := rng.randf_range(0, TAU)
		var branch := _cylinder(tree, Vector3(cos(a) * 0.85, 3.1 + i * 0.34, sin(a) * 0.85),
			0.085, 2.1, bark, Vector3(sin(a) * 0.95, 0, cos(a) * 0.95), 0.025)
		branch.rotation.y = a
	_sphere(tree, Vector3(0, 0.25, 0), 0.62, bark.darkened(0.25), Vector3(1.25, 0.45, 1.25))

func _build_birch(pos: Vector3, s: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * s
	tree.rotation.z = rng.randf_range(-0.05, 0.05)
	add_child(tree)
	_cylinder(tree, Vector3(0, 2.6, 0), 0.17, 5.2, Color(0.62, 0.64, 0.66), Vector3.ZERO, 0.09)
	for i in 5:
		_box(tree, Vector3(0, 0.9 + i * 0.95, 0.16), Vector3(0.30, 0.10, 0.05), Color(0.10, 0.10, 0.11))
	for i in 4:
		_sphere(tree, Vector3(rng.randf_range(-0.8, 0.8), 5.0 + i * 0.55, rng.randf_range(-0.8, 0.8)),
			rng.randf_range(0.75, 1.15), Color(0.05, 0.15, 0.13), Vector3(1.15, 0.72, 1.15))

func _build_forest_identity() -> void:
	# Silhuetas variadas perto da área jogável.
	var dead_spots := [Vector3(-7, 0, -4), Vector3(13, 0, 14), Vector3(-14, 0, 6),
		Vector3(-19, 0, -13), Vector3(13, 0, 2), Vector3(-5, 0, -24)]
	for spot in dead_spots:
		_build_dead_tree(spot, rng.randf_range(0.95, 1.45))
	var birch_spots := [Vector3(-10, 0, 11), Vector3(8, 0, -3), Vector3(-16, 0, -4),
		Vector3(-6, 0, 21), Vector3(-22, 0, -22)]
	for spot in birch_spots:
		_build_birch(spot, rng.randf_range(0.9, 1.3))
	# Terreno irregular: elevações suaves fora do caminho.
	for i in 34:
		var p := Vector3(rng.randf_range(-52, 52), -0.32, rng.randf_range(-52, 38))
		if absf(p.x) < 6.0 and p.z > -10.0 and p.z < 20.0:
			continue
		_sphere(self, p, rng.randf_range(1.8, 4.6), Color(0.065, 0.10, 0.088),
			Vector3(1.25, rng.randf_range(0.16, 0.30), 1.0))
	# Ruína: arco quebrado e colunas caídas no caminho do santuário.
	var ruin := Node3D.new()
	ruin.position = Vector3(-13, 0, -21)
	ruin.rotation.y = 0.7
	add_child(ruin)
	var stone := Color(0.24, 0.25, 0.28)
	for x in [-2.3, 2.3]:
		_cylinder(ruin, Vector3(x, 2.1, 0), 0.42, 4.2, stone)
		_box(ruin, Vector3(x, 4.35, 0), Vector3(1.15, 0.4, 1.15), stone.darkened(0.12))
	_box(ruin, Vector3(-0.7, 4.85, 0), Vector3(3.6, 0.55, 1.0), stone, Vector3(0, 0, 0.045))
	_cylinder(ruin, Vector3(3.6, 0.42, 1.8), 0.42, 3.4, stone.darkened(0.15), Vector3(PI / 2.0, 0, 0.5))
	_cylinder(ruin, Vector3(-3.4, 0.42, 2.4), 0.42, 2.2, stone.darkened(0.2), Vector3(PI / 2.0, 0, -0.35))
	# Névoa de chão em camadas translúcidas.
	for i in 26:
		var p := Vector3(rng.randf_range(-42, 42), rng.randf_range(0.28, 0.75), rng.randf_range(-44, 30))
		_sphere(self, p, rng.randf_range(2.4, 5.2), Color(0.55, 0.68, 0.88, 0.10),
			Vector3(1.5, 0.16, 1.0))
	# Raios de luar entre as árvores.
	for spot in [Vector3(-9, 0, -7), Vector3(-18, 0, -17), Vector3(5, 0, -16)]:
		var ray := _cone(self, spot + Vector3(1.8, 6.5, 0), 2.6, 13.5,
			Color(0.62, 0.76, 1.0, 0.055), Vector3(0, 0, 0.28), 0.4)
		ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Grama e cogumelos luminosos.
	for i in 130:
		var p := Vector3(rng.randf_range(-40, 40), 0.22, rng.randf_range(-42, 32))
		_cone(self, p, 0.16, rng.randf_range(0.35, 0.7), Color(0.05, 0.16, 0.12),
			Vector3(rng.randf_range(-0.18, 0.18), 0, rng.randf_range(-0.18, 0.18)))
	for i in 22:
		var p := Vector3(rng.randf_range(-34, 26), 0.16, rng.randf_range(-38, 24))
		_cylinder(self, p, 0.045, 0.3, Color(0.55, 0.58, 0.60))
		_cone(self, p + Vector3(0, 0.22, 0), 0.17, 0.2, Color(0.35, 0.75, 0.95), Vector3.ZERO, 1.1)
	# Vaga-lumes frios.
	var flies := GPUParticles3D.new()
	flies.position = Vector3(-6, 1.4, -8)
	flies.amount = 70
	flies.lifetime = 7.0
	flies.preprocess = 7.0
	var flies_process := ParticleProcessMaterial.new()
	flies_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	flies_process.emission_box_extents = Vector3(26, 1.6, 24)
	flies_process.direction = Vector3(0, 1, 0)
	flies_process.spread = 180.0
	flies_process.initial_velocity_min = 0.12
	flies_process.initial_velocity_max = 0.42
	flies_process.gravity = Vector3.ZERO
	flies_process.scale_min = 0.02
	flies_process.scale_max = 0.05
	flies_process.color = Color(0.65, 0.88, 1.0, 0.8)
	flies.process_material = flies_process
	var flies_quad := QuadMesh.new()
	flies_quad.size = Vector2(0.07, 0.07)
	var flies_mat := StandardMaterial3D.new()
	flies_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flies_mat.albedo_color = Color(0.65, 0.88, 1.0, 0.85)
	flies_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	flies_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flies_quad.material = flies_mat
	flies.draw_pass_1 = flies_quad
	add_child(flies)

func _build_shrine() -> void:
	var shrine := Node3D.new()
	shrine.position = Vector3(-24, 0, -30)
	shrine.rotation.y = 0.65
	add_child(shrine)
	if ResourceLoader.exists("res://assets/santuario.glb"):
		var model := (load("res://assets/santuario.glb") as PackedScene).instantiate() as Node3D
		model.scale = Vector3.ONE * 5.2
		model.position.y = 3.3
		shrine.add_child(model)
		var mat := _post_shader(Color(0.10, 0.11, 0.14), Color(0.30, 0.32, 0.38), Color(0.45, 0.60, 0.90))
		var stack: Array[Node] = [model]
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			if node is MeshInstance3D:
				(node as MeshInstance3D).material_override = mat
			for child in node.get_children():
				stack.append(child)
		_sphere(shrine, Vector3(0, 2.6, 0), 0.42, Color(0.72, 0.82, 1.0), Vector3.ONE, 1.4)
		var light2 := OmniLight3D.new()
		light2.position = Vector3(0, 2.8, 0)
		light2.light_color = Color(0.55, 0.72, 1.0)
		light2.light_energy = 0.9
		light2.omni_range = 12.0
		shrine.add_child(light2)
		return
	_cylinder(shrine, Vector3(0, 0.22, 0), 4.6, 0.45, Color(0.16, 0.17, 0.20))
	for i in 7:
		var a := TAU * float(i) / 7.0
		var h := rng.randf_range(2.2, 4.6)
		_cylinder(shrine, Vector3(cos(a) * 3.7, h * 0.5, sin(a) * 3.7), 0.34, h,
			Color(0.20, 0.21, 0.24))
	_box(shrine, Vector3(0, 1.0, 0), Vector3(2.2, 1.1, 1.2), Color(0.18, 0.18, 0.21))
	_sphere(shrine, Vector3(0, 2.15, 0), 0.42, Color(0.72, 0.82, 1.0), Vector3.ONE, 1.4)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.4, 0)
	light.light_color = Color(0.55, 0.72, 1.0)
	light.light_energy = 0.9
	light.omni_range = 11.0
	shrine.add_child(light)

func _build_campfire(pos: Vector3) -> void:
	var fire := Node3D.new()
	fire.position = pos
	add_child(fire)
	for i in 9:
		var a := TAU * float(i) / 9.0
		_sphere(fire, Vector3(cos(a) * 0.85, 0.16, sin(a) * 0.85), 0.28,
			Color(0.15, 0.15, 0.17), Vector3(1.15, 0.65, 1.0))
	for i in 5:
		_cylinder(fire, Vector3(sin(i * 2.2) * 0.25, 0.22, cos(i * 2.2) * 0.25),
			0.11, 1.25, Color(0.16, 0.09, 0.05), Vector3(PI / 2.25, i * 1.25, 0))
	for i in 3:
		var flame := _cone(fire, Vector3((i - 1) * 0.18, 0.78 + i * 0.12, 0),
			0.34 - i * 0.07, 1.15 - i * 0.16,
			Color(1.0, 0.42 + i * 0.16, 0.08), Vector3.ZERO, 2.6)
		fire_flames.append(flame)
	fire_light = OmniLight3D.new()
	fire_light.position = Vector3(0, 1.25, 0)
	fire_light.light_color = Color(1.0, 0.5, 0.16)
	fire_light.light_energy = 1.8
	fire_light.omni_range = 13.0
	fire_light.shadow_enabled = true
	fire.add_child(fire_light)

# ---------------------------------------------------------------- jogador
func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0, 0.1, 12)
	player.floor_snap_length = 0.45
	add_child(player)
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.75
	shape.shape = capsule
	shape.position.y = 0.9
	player.add_child(shape)
	visual_root = Node3D.new()
	player.add_child(visual_root)
	var rim := OmniLight3D.new()
	rim.position = Vector3(0, 2.6, 2.8)
	rim.light_color = Color(0.55, 0.72, 1.0)
	rim.light_energy = 0.55
	rim.omni_range = 7.0
	player.add_child(rim)
	dust = GPUParticles3D.new()
	dust.position = Vector3(0, 0.18, 0.3)
	dust.amount = 36
	dust.lifetime = 0.7
	dust.emitting = false
	var dust_process := ParticleProcessMaterial.new()
	dust_process.direction = Vector3(0, 1, 1)
	dust_process.spread = 42.0
	dust_process.initial_velocity_min = 0.7
	dust_process.initial_velocity_max = 1.9
	dust_process.gravity = Vector3(0, 0.7, 0)
	dust_process.scale_min = 0.05
	dust_process.scale_max = 0.16
	dust_process.color = Color(0.55, 0.62, 0.72, 0.35)
	dust.process_material = dust_process
	var dust_quad := QuadMesh.new()
	dust_quad.size = Vector2(0.16, 0.16)
	var dust_mat := StandardMaterial3D.new()
	dust_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dust_mat.albedo_color = Color(0.55, 0.62, 0.72, 0.32)
	dust_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	dust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dust_quad.material = dust_mat
	dust.draw_pass_1 = dust_quad
	player.add_child(dust)
	form_nodes = [_build_human(), _build_hybrid(), _build_beast()]
	for node in form_nodes:
		visual_root.add_child(node)

func _limb(parent: Node, pos: Vector3, radius: float, length: float, color: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pos
	parent.add_child(pivot)
	_cylinder(pivot, Vector3(0, -length * 0.5, 0), radius, length, color, Vector3.ZERO, radius * 0.78)
	return pivot

func _build_human_procedural() -> Node3D:
	var root := Node3D.new()
	var cloak := Color(0.055, 0.075, 0.13)
	_cylinder(root, Vector3(0, 0.72, 0.05), 0.52, 1.45, cloak, Vector3.ZERO, 0.24)
	_sphere(root, Vector3(0, 1.28, 0), 0.34, Color(0.09, 0.11, 0.17), Vector3(1.05, 1.15, 0.82))
	_sphere(root, Vector3(0, 1.72, 0), 0.24, Color(0.62, 0.45, 0.34))
	_sphere(root, Vector3(0, 1.84, 0.035), 0.255, Color(0.08, 0.055, 0.04), Vector3(1.0, 0.72, 1.0))
	var arm_l := _limb(root, Vector3(-0.38, 1.42, 0), 0.105, 0.72, cloak)
	var arm_r := _limb(root, Vector3(0.38, 1.42, 0), 0.105, 0.72, cloak)
	arm_l.rotation.z = 0.16
	arm_r.rotation.z = -0.16
	arm_pivots.append_array([arm_l, arm_r])
	# Espada nas costas.
	_box(root, Vector3(0.18, 1.28, 0.34), Vector3(0.075, 1.05, 0.035),
		Color(0.55, 0.62, 0.72), Vector3(0, 0, 0.62))
	_box(root, Vector3(-0.13, 1.68, 0.35), Vector3(0.34, 0.06, 0.06),
		Color(0.30, 0.19, 0.08), Vector3(0, 0, 0.62))
	return root

func _wolf_head(parent: Node, pos: Vector3, s: float, fur: Color) -> Node3D:
	var head := Node3D.new()
	head.position = pos
	head.scale = Vector3.ONE * s
	parent.add_child(head)
	_sphere(head, Vector3.ZERO, 0.34, fur, Vector3(0.92, 0.88, 1.05))
	# Focinho alongado e mandíbula.
	_box(head, Vector3(0, -0.08, -0.42), Vector3(0.34, 0.26, 0.62), fur.darkened(0.12),
		Vector3(0.06, 0, 0))
	_box(head, Vector3(0, -0.27, -0.38), Vector3(0.28, 0.13, 0.55), fur.darkened(0.28),
		Vector3(-0.08, 0, 0))
	_sphere(head, Vector3(0, -0.015, -0.75), 0.105, Color(0.015, 0.015, 0.02), Vector3(1.15, 0.75, 0.7))
	# Presas.
	for x in [-0.13, 0.13]:
		_cone(head, Vector3(x, -0.28, -0.62), 0.045, 0.24, Color(0.88, 0.84, 0.72),
			Vector3(PI, 0, 0))
		_cone(head, Vector3(x * 0.72, -0.16, -0.58), 0.035, 0.17, Color(0.88, 0.84, 0.72))
	# Orelhas e olhos âmbar.
	for x in [-0.21, 0.21]:
		_cone(head, Vector3(x, 0.38, 0.05), 0.13, 0.42, fur, Vector3(-0.12, 0, -signf(x) * 0.18))
		_sphere(head, Vector3(x * 0.72, 0.07, -0.30), 0.045, Color(1.0, 0.55, 0.08),
			Vector3.ONE, 2.4)
	# Juba facetada.
	for i in 9:
		var a := -1.15 + i * 0.29
		_cone(head, Vector3(sin(a) * 0.34, cos(a) * 0.30, 0.18), 0.13, 0.55, fur.darkened(0.18),
			Vector3(1.05, 0, -a * 0.75))
	return head

func _claws(parent: Node, pos: Vector3, s := 1.0) -> void:
	for i in 3:
		_cone(parent, pos + Vector3((i - 1) * 0.11 * s, -0.10 * s, -0.05 * s),
			0.035 * s, 0.34 * s, Color(0.78, 0.76, 0.68), Vector3(PI * 0.82, 0, (i - 1) * 0.18))

func _build_hybrid_procedural() -> Node3D:
	var root := Node3D.new()
	var fur := Color(0.17, 0.145, 0.125)
	var cloth := Color(0.07, 0.09, 0.15)
	_sphere(root, Vector3(0, 1.22, 0), 0.46, fur, Vector3(1.22, 1.28, 0.88))
	_cylinder(root, Vector3(0, 0.62, 0.04), 0.42, 1.05, cloth, Vector3.ZERO, 0.28)
	_wolf_head(root, Vector3(0, 1.88, -0.05), 0.88, fur)
	var arm_l := _limb(root, Vector3(-0.56, 1.48, 0), 0.16, 1.02, fur)
	var arm_r := _limb(root, Vector3(0.56, 1.48, 0), 0.16, 1.02, fur)
	arm_l.rotation.z = 0.20
	arm_r.rotation.z = -0.20
	_claws(arm_l, Vector3(0, -1.04, 0), 0.9)
	_claws(arm_r, Vector3(0, -1.04, 0), 0.9)
	arm_pivots.append_array([arm_l, arm_r])
	var leg_l := _limb(root, Vector3(-0.24, 0.82, 0), 0.17, 0.82, fur.darkened(0.15))
	var leg_r := _limb(root, Vector3(0.24, 0.82, 0), 0.17, 0.82, fur.darkened(0.15))
	leg_pivots.append_array([leg_l, leg_r])
	return root

func _build_beast_procedural() -> Node3D:
	var root := Node3D.new()
	beast_body = Node3D.new()
	beast_body.position.y = 0.15
	root.add_child(beast_body)
	var fur := Color(0.24, 0.205, 0.175)
	var fur_dark := Color(0.13, 0.115, 0.10)
	var fur_light := Color(0.38, 0.32, 0.26)
	# Cintura estreita, peito profundo, ombros extremamente largos e altos.
	_sphere(beast_body, Vector3(0, 1.32, 0.22), 0.44, fur, Vector3(0.82, 1.05, 0.9))
	_sphere(beast_body, Vector3(0, 1.95, -0.02), 0.68, fur, Vector3(1.42, 1.22, 0.92))
	_sphere(beast_body, Vector3(0, 1.72, -0.42), 0.46, fur_light, Vector3(1.02, 1.25, 0.68))
	for x in [-0.92, 0.92]:
		_sphere(beast_body, Vector3(x, 2.22, -0.02), 0.46, fur, Vector3(1.05, 1.2, 1.05))
		# Trapézio ligando ombro ao pescoço.
		_cone(beast_body, Vector3(x * 0.55, 2.42, 0.10), 0.30, 0.85, fur_dark, Vector3(0.5, 0, -signf(x) * 0.85))
	_wolf_head(beast_body, Vector3(0, 2.72, -0.46), 1.42, fur)
	# Juba volumosa: camadas de cones facetados ao redor de cabeça, ombros e costas.
	for i in 26:
		var t := float(i) / 25.0
		var a := lerpf(-2.4, 2.4, t)
		var p := Vector3(sin(a) * 0.72, 2.62 + cos(a) * 0.42, 0.16 + absf(sin(a)) * 0.22)
		_cone(beast_body, p, 0.17, 0.78, fur_dark, Vector3(0.95, 0, -a * 0.72))
	for i in 16:
		var t := float(i) / 15.0
		var p := Vector3(sin(t * 11.0) * 0.42, lerpf(2.55, 1.30, t), lerpf(0.28, 0.66, t))
		_cone(beast_body, p, lerpf(0.22, 0.12, t), lerpf(0.95, 0.5, t), fur_dark,
			Vector3(0.78, 0, sin(t * 9.0) * 0.4))
	# Braços muito longos: ombro alto, antebraço pesado, garras perto do chão.
	var arm_l := _limb(beast_body, Vector3(-1.08, 2.22, -0.02), 0.235, 1.05, fur)
	var arm_r := _limb(beast_body, Vector3(1.08, 2.22, -0.02), 0.235, 1.05, fur)
	for arm in [arm_l, arm_r]:
		arm.rotation.z = 0.14 if arm == arm_l else -0.14
		_sphere(arm, Vector3(0, -0.52, 0), 0.30, fur, Vector3(0.95, 1.25, 0.95))
		var forearm := _limb(arm, Vector3(0, -1.05, 0), 0.20, 0.95, fur_dark)
		_sphere(forearm, Vector3(0, -0.45, 0), 0.26, fur_dark, Vector3(0.92, 1.3, 0.92))
		_sphere(forearm, Vector3(0, -0.98, -0.03), 0.25, fur_dark, Vector3(0.9, 1.18, 1.05))
		_claws(forearm, Vector3(0, -1.14, -0.06), 1.7)
		for i in 7:
			_cone(arm, Vector3(0, -0.18 - i * 0.14, 0.20), 0.11, 0.5, fur_dark, Vector3(0.9, 0, 0))
	arm_pivots.append_array([arm_l, arm_r])
	# Pernas digitígradas: coxa poderosa, canela invertida, pé longo com garras.
	var leg_l := _limb(beast_body, Vector3(-0.40, 1.38, 0.14), 0.30, 0.82, fur)
	var leg_r := _limb(beast_body, Vector3(0.40, 1.38, 0.14), 0.30, 0.82, fur)
	for leg in [leg_l, leg_r]:
		_sphere(leg, Vector3(0, -0.38, -0.05), 0.34, fur, Vector3(0.95, 1.3, 1.0))
		var shin := _limb(leg, Vector3(0, -0.82, 0.10), 0.17, 0.72, fur_dark)
		shin.rotation.x = -0.38
		_box(shin, Vector3(0, -0.78, -0.20), Vector3(0.30, 0.16, 0.68), fur_dark)
		_claws(shin, Vector3(0, -0.78, -0.56), 1.25)
	leg_pivots.append_array([leg_l, leg_r])
	# Cauda longa e espessa.
	tail = Node3D.new()
	tail.position = Vector3(0, 1.42, 0.60)
	beast_body.add_child(tail)
	for i in 5:
		_cone(tail, Vector3(0, -i * 0.17, 0.26 + i * 0.30), 0.22 - i * 0.028, 0.72,
			fur_dark, Vector3(PI / 2.1, 0, 0))
	return root

func _post_shader(dark: Color, light: Color, rim: Color) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform vec3 dark_c : source_color;
uniform vec3 light_c : source_color;
uniform vec3 rim_c : source_color;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
void fragment() {
	float n = hash(floor(wp * 16.0));
	vec3 base = mix(dark_c, light_c, n * 0.5);
	base = mix(base, light_c * 1.25, clamp(wp.y / 3.6, 0.0, 1.0) * 0.30);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	ALBEDO = base;
	EMISSION = rim_c * fres * 0.16;
	ROUGHNESS = 0.95;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("dark_c", dark)
	mat.set_shader_parameter("light_c", light)
	mat.set_shader_parameter("rim_c", rim)
	return mat

func _build_meshy_form(path: String, model_scale: float, mat: Material) -> Node3D:
	var root := Node3D.new()
	var packed := load(path) as PackedScene
	var model := packed.instantiate() as Node3D
	model.scale = Vector3.ONE * model_scale
	model.position.y = 0.95 * model_scale
	model.rotation.y = PI
	root.add_child(model)
	var stack: Array[Node] = [model]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is MeshInstance3D:
			(node as MeshInstance3D).material_override = mat
		for child in node.get_children():
			stack.append(child)
	return root

func _build_human() -> Node3D:
	if ResourceLoader.exists("res://assets/humano.glb"):
		return _build_meshy_form("res://assets/humano.glb", 0.96,
			_post_shader(Color(0.05, 0.07, 0.12), Color(0.20, 0.24, 0.34), Color(0.40, 0.55, 0.85)))
	return _build_human_procedural()

func _build_hybrid() -> Node3D:
	if ResourceLoader.exists("res://assets/hibrido.glb"):
		return _build_meshy_form("res://assets/hibrido.glb", 1.18,
			_post_shader(Color(0.09, 0.075, 0.06), Color(0.30, 0.24, 0.18), Color(0.85, 0.55, 0.20)))
	return _build_hybrid_procedural()

func _build_beast() -> Node3D:
	# Fera do Meshy (6 Lite, CC BY 4.0 — creditar nos créditos do jogo),
	# decimada para ~9 mil faces com sombreamento facetado.
	if ResourceLoader.exists("res://assets/fera-rigged.fbx") or ResourceLoader.exists("res://assets/fera.glb"):
		var root := Node3D.new()
		beast_body = Node3D.new()
		beast_body.position.y = 0.15
		root.add_child(beast_body)
		var rigged := ResourceLoader.exists("res://assets/fera-rigged.fbx")
		var packed := load("res://assets/fera-rigged.fbx" if rigged else "res://assets/fera.glb") as PackedScene
		var model := packed.instantiate() as Node3D
		model.scale = Vector3.ONE * 2.08
		model.position.y = 0.0 if rigged else 1.98
		model.rotation.y = PI
		beast_body.add_child(model)
		var fur_shader := Shader.new()
		fur_shader.code = """
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
void fragment() {
	float n = hash(floor(wp * 14.0));
	vec3 base = mix(vec3(0.07, 0.065, 0.06), vec3(0.17, 0.15, 0.13), n * 0.45);
	base = mix(base, vec3(0.22, 0.19, 0.16), clamp(wp.y / 4.2, 0.0, 1.0) * 0.35);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	ALBEDO = base;
	EMISSION = vec3(0.45, 0.60, 0.90) * fres * 0.35;
	ROUGHNESS = 0.95;
}
"""
		var fur_mat := ShaderMaterial.new()
		fur_mat.shader = fur_shader
		var stack: Array[Node] = [model]
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			if node is MeshInstance3D:
				(node as MeshInstance3D).material_override = fur_mat
			if node is AnimationPlayer:
				beast_anim = node as AnimationPlayer
			for child in node.get_children():
				stack.append(child)
		if beast_anim:
			for extra_path in ["res://assets/fera-alert.fbx", "res://assets/fera-attack.fbx"]:
				if ResourceLoader.exists(extra_path):
					var extra := (load(extra_path) as PackedScene).instantiate()
					var stack2: Array[Node] = [extra]
					while not stack2.is_empty():
						var n2: Node = stack2.pop_back()
						if n2 is AnimationPlayer:
							var ap := n2 as AnimationPlayer
							for anim_name in ap.get_animation_list():
								if not beast_anim.has_animation(anim_name):
									beast_anim.get_animation_library("").add_animation(anim_name, ap.get_animation(anim_name))
						for c2 in n2.get_children():
							stack2.append(c2)
					extra.queue_free()
		return root
	return _build_beast_procedural()

func set_form(new_form: int, instant := false) -> void:
	var previous_height: float = FORM_HEIGHT[form]
	form = clampi(new_form, 0, 2)
	morph_from = previous_height / FORM_HEIGHT[form]
	quadruped = false
	for i in form_nodes.size():
		form_nodes[i].visible = i == form
	if not instant:
		transform_pulse = 1.0
		_spawn_transform_burst()
		_show_message("Forma: " + FORM_NAMES[form])
	_update_hud()

func _spawn_transform_burst() -> void:
	var particles := GPUParticles3D.new()
	particles.position = player.position + Vector3(0, 1.2, 0)
	particles.amount = 42
	particles.lifetime = 0.75
	particles.one_shot = true
	particles.explosiveness = 0.92
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0, 1, 0)
	process.spread = 180.0
	process.initial_velocity_min = 1.2
	process.initial_velocity_max = 3.2
	process.gravity = Vector3(0, 1.8, 0)
	process.scale_min = 0.025
	process.scale_max = 0.075
	process.color = Color(0.72, 0.84, 1.0, 0.85)
	particles.process_material = process
	var quad := QuadMesh.new()
	quad.size = Vector2(0.09, 0.09)
	var qmat := StandardMaterial3D.new()
	qmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qmat.albedo_color = Color(0.75, 0.87, 1.0, 0.9)
	qmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	quad.material = qmat
	particles.draw_pass_1 = quad
	add_child(particles)
	particles.emitting = true
	get_tree().create_timer(1.1).timeout.connect(particles.queue_free)

# ---------------------------------------------------------------- atores
func _add_meshy(parent: Node, path: String, model_scale: float, mat: Material, yaw := PI) -> bool:
	if not ResourceLoader.exists(path):
		return false
	var model := (load(path) as PackedScene).instantiate() as Node3D
	model.scale = Vector3.ONE * model_scale
	model.position.y = 0.95 * model_scale
	model.rotation.y = yaw
	parent.add_child(model)
	var stack: Array[Node] = [model]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is MeshInstance3D:
			(node as MeshInstance3D).material_override = mat
		for child in node.get_children():
			stack.append(child)
	return true

func _build_actors() -> void:
	# Presa: cervo low-poly.
	prey = Node3D.new()
	prey.position = Vector3(-17, 0, -18)
	add_child(prey)
	if not _add_meshy(prey, "res://assets/cervo.glb", 1.28,
			_post_shader(Color(0.14, 0.08, 0.045), Color(0.38, 0.24, 0.14), Color(0.45, 0.60, 0.90))):
		_sphere(prey, Vector3(0, 1.05, 0), 0.52, Color(0.28, 0.18, 0.11), Vector3(0.78, 0.82, 1.35))
	prey_target = prey.position

	# Caçador patrulhando a vila com tocha.
	hunter = Node3D.new()
	hunter.position = Vector3(10, 0, -8)
	add_child(hunter)
	if not _add_meshy(hunter, "res://assets/cacador.glb", 0.98,
			_post_shader(Color(0.07, 0.03, 0.03), Color(0.30, 0.12, 0.10), Color(0.9, 0.5, 0.2))):
		_cylinder(hunter, Vector3(0, 0.78, 0), 0.42, 1.5, Color(0.13, 0.10, 0.075), Vector3.ZERO, 0.25)
	_cone(hunter, Vector3(0.58, 1.88, -0.30), 0.16, 0.48, Color(1.0, 0.48, 0.08), Vector3.ZERO, 2.6)
	hunter_light = OmniLight3D.new()
	hunter_light.position = Vector3(0.58, 1.95, -0.3)
	hunter_light.light_color = Color(1.0, 0.5, 0.16)
	hunter_light.light_energy = 1.25
	hunter_light.omni_range = 9.0
	hunter.add_child(hunter_light)
	# Lança de prata.
	_cylinder(hunter, Vector3(-0.48, 1.45, 0), 0.035, 2.5, Color(0.24, 0.16, 0.09))
	_cone(hunter, Vector3(-0.48, 2.88, 0), 0.09, 0.42, Color(0.78, 0.84, 0.92))

func _build_scent_trail() -> void:
	# Trilha de cheiro da vila até a presa: dado de gameplay, visível só com faro.
	var points: Array[Vector3] = []
	for i in 34:
		var t := float(i) / 33.0
		var p := Vector3(lerpf(9.0, -17.0, t), 0.42 + sin(t * 18.0) * 0.16,
			lerpf(-10.0, -18.0, t) + sin(t * 7.0) * 3.2)
		points.append(p)
		var mote := _sphere(self, p, 0.11, Color(0.45, 0.85, 1.0), Vector3.ONE, 2.0)
		mote.visible = false
		scent_points.append(mote)

func _build_camera() -> void:
	camera_rig = Node3D.new()
	add_child(camera_rig)
	spring_arm = SpringArm3D.new()
	spring_arm.spring_length = 7.5
	spring_arm.margin = 0.35
	camera_rig.add_child(spring_arm)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 62.0
	camera.far = 220.0
	spring_arm.add_child(camera)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.custom_minimum_size = Vector2(330, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.015, 0.025, 0.045, 0.78)
	style.border_color = Color(0.45, 0.55, 0.75, 0.55)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	panel.add_child(box)
	var title := Label.new()
	title.text = "THE HOLLOW MOON"
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(0.86, 0.91, 1.0))
	box.add_child(title)
	hud_form = Label.new()
	hud_form.add_theme_font_size_override("font_size", 16)
	hud_form.add_theme_color_override("font_color", Color(1.0, 0.72, 0.35))
	box.add_child(hud_form)
	hud_objective = Label.new()
	hud_objective.text = "Objetivo: siga o faro até a presa. Não seja visto pela vila."
	hud_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_objective.add_theme_color_override("font_color", Color(0.78, 0.84, 0.94))
	box.add_child(hud_objective)
	var instinct_label := Label.new()
	instinct_label.text = "Instinto"
	box.add_child(instinct_label)
	hud_instinct = ProgressBar.new()
	hud_instinct.min_value = 0
	hud_instinct.max_value = 100
	hud_instinct.value = 100
	hud_instinct.custom_minimum_size.y = 14
	box.add_child(hud_instinct)
	var exposure_label := Label.new()
	exposure_label.text = "Exposição"
	box.add_child(exposure_label)
	hud_exposure = ProgressBar.new()
	hud_exposure.min_value = 0
	hud_exposure.max_value = 100
	hud_exposure.value = 0
	hud_exposure.custom_minimum_size.y = 14
	box.add_child(hud_exposure)
	var controls := Label.new()
	controls.text = "WASD mover · Mouse câmera · Shift correr/quadrúpede\n1/2/3 ou F transformar · V faro · Espaço pular\nClique esquerdo atacar · Esc soltar mouse"
	controls.add_theme_font_size_override("font_size", 13)
	controls.add_theme_color_override("font_color", Color(0.62, 0.70, 0.84))
	box.add_child(controls)
	hud_message = Label.new()
	hud_message.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hud_message.position = Vector2(-320, -78)
	hud_message.size = Vector2(640, 42)
	hud_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_message.add_theme_font_size_override("font_size", 20)
	hud_message.add_theme_color_override("font_color", Color(0.90, 0.94, 1.0))
	hud_message.add_theme_color_override("font_shadow_color", Color.BLACK)
	layer.add_child(hud_message)

func _show_message(text: String) -> void:
	if hud_message:
		hud_message.text = text
	message_timer = 3.2

func _update_hud() -> void:
	if hud_form:
		hud_form.text = "Forma: " + FORM_NAMES[form] + (" · quadrúpede" if quadruped else "")
	if hud_instinct:
		hud_instinct.value = instinct
	if hud_exposure:
		hud_exposure.value = exposure

# ---------------------------------------------------------------- entrada
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam_yaw -= event.screen_relative.x * 0.0032
		cam_pitch = clampf(cam_pitch - event.screen_relative.y * 0.0032, -1.05, 0.55)
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif event.button_index == MOUSE_BUTTON_LEFT:
			_attack()
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1: set_form(Form.HUMAN)
			KEY_2: set_form(Form.HYBRID)
			KEY_3: set_form(Form.BEAST)
			KEY_F: set_form((form + 1) % 3)
			KEY_V: _toggle_scent()
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _toggle_scent() -> void:
	if form == Form.HUMAN:
		_show_message("O homem não fareja a trilha. Transforme-se.")
		return
	scent_on = not scent_on
	for mote in scent_points:
		mote.visible = scent_on
	_show_message("Faro " + ("ativado: siga os pontos azuis." if scent_on else "desativado."))

func _attack() -> void:
	if attack_timer > 0.0:
		return
	attack_timer = 0.55
	var forward := -visual_root.global_transform.basis.z
	player.velocity += forward * (5.5 if form == Form.BEAST else 3.2)
	if not prey_caught and player.position.distance_to(prey.position) < 3.4 and form != Form.HUMAN:
		prey_caught = true
		prey.rotation.z = PI / 2.15
		prey.position.y = 0.35
		instinct = minf(100.0, instinct + 35.0)
		hud_objective.text = "Objetivo cumprido: a fera comeu. Volte sem ser visto — ou assuma o que é."
		_show_message("A presa caiu. O instinto se aquieta.")
	elif player.position.distance_to(hunter.position) < 3.2:
		exposure = minf(100.0, exposure + 28.0)
		_show_message("O caçador viu você. Exposição subiu.")

# ---------------------------------------------------------------- simulação
func _physics_process(delta: float) -> void:
	var input_dir := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A): input_dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D): input_dir.x += 1.0
	if Input.is_physical_key_pressed(KEY_W): input_dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S): input_dir.y += 1.0
	input_dir = input_dir.normalized()
	var running := Input.is_physical_key_pressed(KEY_SHIFT)
	quadruped = form == Form.BEAST and running and input_dir.length() > 0.1
	var speed: float = FORM_SPEED[form]
	if quadruped:
		speed = 11.5
	elif running:
		speed *= 1.45
	var basis_yaw := Basis(Vector3.UP, cam_yaw)
	var direction := (basis_yaw * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var target_velocity := direction * speed
	# Peso: a fera acelera e freia devagar; o humano responde rápido.
	var weight: float = [10.0, 7.0, 4.2][form]
	if not player.is_on_floor():
		weight = 2.2
	elif direction.length() < 0.1:
		weight *= 0.72
	var blend := 1.0 - exp(-weight * delta)
	player.velocity.x = lerpf(player.velocity.x, target_velocity.x, blend)
	player.velocity.z = lerpf(player.velocity.z, target_velocity.z, blend)
	if player.is_on_floor():
		player.velocity.y = -0.5
		if Input.is_physical_key_pressed(KEY_SPACE):
			player.velocity.y = 6.8 if form == Form.BEAST else 5.6
	else:
		player.velocity.y -= 17.0 * delta
	fall_speed = player.velocity.y
	player.move_and_slide()
	if player.is_on_floor() and not was_on_floor and fall_speed < -4.0:
		squash = clampf(-fall_speed / 16.0, 0.15, 0.42)
	was_on_floor = player.is_on_floor()
	# Limites suaves da região.
	player.position.x = clampf(player.position.x, -62.0, 62.0)
	player.position.z = clampf(player.position.z, -62.0, 48.0)
	if direction.length() > 0.1:
		var target_yaw := atan2(direction.x, direction.z) + PI
		# Curva mais lenta quanto maior a velocidade: massa em movimento.
		var turn_rate := lerpf(11.0, 3.4, clampf(speed / 12.0, 0.0, 1.0))
		if form == Form.BEAST:
			turn_rate *= 0.72
		var yaw_before := visual_root.rotation.y
		visual_root.rotation.y = lerp_angle(yaw_before, target_yaw,
			1.0 - exp(-turn_rate * delta))
		# Inclinação lateral na curva.
		var yaw_delta := angle_difference(yaw_before, visual_root.rotation.y)
		var target_bank := clampf(-yaw_delta * 2.6, -0.30, 0.30) * clampf(speed / 8.0, 0.0, 1.0)
		visual_root.rotation.z = lerpf(visual_root.rotation.z, target_bank, 1.0 - exp(-6.0 * delta))
	else:
		visual_root.rotation.z = lerpf(visual_root.rotation.z, 0.0, 1.0 - exp(-6.0 * delta))

func _process(delta: float) -> void:
	elapsed += delta
	attack_timer = maxf(0.0, attack_timer - delta)
	message_timer = maxf(0.0, message_timer - delta)
	if message_timer == 0.0 and hud_message:
		hud_message.text = ""
	_update_instinct(delta)
	_animate_player(delta)
	_animate_world(delta)
	_update_actors(delta)
	_update_camera(delta)
	_update_hud()

func _update_instinct(delta: float) -> void:
	match form:
		Form.HUMAN:
			instinct = minf(100.0, instinct + 7.0 * delta)
			exposure = maxf(0.0, exposure - 2.2 * delta)
		Form.HYBRID:
			instinct = maxf(0.0, instinct - 1.7 * delta)
		Form.BEAST:
			instinct = maxf(0.0, instinct - (3.4 if quadruped else 2.5) * delta)
			if player.position.x > 2.0 and player.position.z < -3.0:
				exposure = minf(100.0, exposure + 5.0 * delta)
	if instinct <= 0.0 and form != Form.HUMAN:
		set_form(Form.HUMAN)
		_show_message("O instinto se esgotou. A forma humana retorna.")
		scent_on = false
		for mote in scent_points:
			mote.visible = false

func _animate_player(delta: float) -> void:
	var horizontal_speed := Vector2(player.velocity.x, player.velocity.z).length()
	var stride := clampf(horizontal_speed / 7.0, 0.0, 1.6)
	var swing := sin(elapsed * (7.0 + horizontal_speed * 0.85)) * 0.62 * stride
	# Braços/pernas do conjunto inteiro; só a forma visível importa visualmente.
	for i in arm_pivots.size():
		var base := 0.16 if i % 2 == 0 else -0.16
		var attack_swing := -1.5 * (attack_timer / 0.55) if attack_timer > 0.0 else 0.0
		arm_pivots[i].rotation.x = (swing if i % 2 == 0 else -swing) + attack_swing
		arm_pivots[i].rotation.z = base
	for i in leg_pivots.size():
		leg_pivots[i].rotation.x = -swing * 0.82 if i % 2 == 0 else swing * 0.82
	visual_root.position.y = absf(sin(elapsed * (7.0 + horizontal_speed * 0.85))) * 0.07 * stride
	squash = maxf(0.0, squash - delta * 2.8)
	if dust:
		dust.emitting = player.is_on_floor() and horizontal_speed > 7.5
	if transform_pulse > 0.0:
		transform_pulse = maxf(0.0, transform_pulse - delta * 2.4)
		var pulse := 1.0 + sin(transform_pulse * PI) * 0.16
		var morph := lerpf(1.0, morph_from, transform_pulse)
		visual_root.scale = Vector3(pulse * morph, pulse * morph * (1.0 - squash), pulse * morph)
	else:
		visual_root.scale = Vector3(1.0 + squash * 0.55, 1.0 - squash, 1.0 + squash * 0.55)
	# Postura quadrúpede: corpo inclina, braços viram patas dianteiras.
	var target_pitch := 0.84 if quadruped else 0.24
	beast_body.rotation.x = lerpf(beast_body.rotation.x, target_pitch, 1.0 - exp(-7.0 * delta))
	beast_body.position.y = lerpf(beast_body.position.y, -0.12 if quadruped else 0.15,
		1.0 - exp(-7.0 * delta))
	if tail:
		tail.rotation.y = sin(elapsed * 2.3) * 0.28
	if beast_anim and form == Form.BEAST:
		var desired := "Running"
		if attack_timer > 0.0 and beast_anim.has_animation("Attack"):
			desired = "Attack"
		elif horizontal_speed < 0.4 and beast_anim.has_animation("Alert"):
			desired = "Alert"
		if beast_anim.current_animation != desired:
			beast_anim.play(desired, 0.18)
		beast_anim.speed_scale = 1.35 if desired == "Attack" else (1.0 if desired == "Alert" else clampf(horizontal_speed / 6.5, 0.45, 1.85))

func _animate_world(_delta: float) -> void:
	var flicker := 0.88 + sin(elapsed * 11.0) * 0.07 + sin(elapsed * 23.7) * 0.05
	fire_light.light_energy = 1.8 * flicker
	for i in fire_flames.size():
		var flame := fire_flames[i]
		flame.scale = Vector3(1.0, flicker + sin(elapsed * 9.0 + i * 2.1) * 0.14, 1.0)
		flame.rotation.y += _delta * (1.4 + i * 0.5)
	if scent_on:
		for i in scent_points.size():
			var mote := scent_points[i]
			mote.position.y = 0.42 + sin(elapsed * 3.2 + i * 0.55) * 0.14
			var s := 0.85 + sin(elapsed * 4.0 + i * 0.7) * 0.3
			mote.scale = Vector3.ONE * s

func _update_actors(delta: float) -> void:
	# Presa vagueia e foge da fera.
	if not prey_caught:
		prey_timer -= delta
		var dist := prey.position.distance_to(player.position)
		if form == Form.BEAST and dist < 13.0:
			var away := (prey.position - player.position)
			away.y = 0
			prey_target = prey.position + away.normalized() * 16.0
			prey_timer = 0.6
		elif prey_timer <= 0.0:
			prey_timer = rng.randf_range(2.5, 5.0)
			prey_target = Vector3(rng.randf_range(-30, -8), 0, rng.randf_range(-34, -8))
		var to_target := prey_target - prey.position
		to_target.y = 0
		if to_target.length() > 0.6:
			var prey_speed := 6.4 if form == Form.BEAST and dist < 13.0 else 1.7
			prey.position += to_target.normalized() * prey_speed * delta
			prey.rotation.y = lerp_angle(prey.rotation.y,
				atan2(to_target.x, to_target.z) + PI, 1.0 - exp(-6.0 * delta))
			prey.position.y = absf(sin(elapsed * 9.0)) * 0.08
	# Caçador patrulha em círculo; encara a fera se ela estiver perto da vila.
	hunter_angle += delta * 0.16
	var patrol := Vector3(12.0 + cos(hunter_angle) * 6.5, 0, -13.0 + sin(hunter_angle) * 5.0)
	var hunter_dist := hunter.position.distance_to(player.position)
	if form != Form.HUMAN and hunter_dist < 15.0:
		var look := player.position - hunter.position
		hunter.rotation.y = lerp_angle(hunter.rotation.y, atan2(look.x, look.z) + PI,
			1.0 - exp(-5.0 * delta))
		if form == Form.BEAST:
			exposure = minf(100.0, exposure + 3.2 * delta)
	else:
		var move := patrol - hunter.position
		move.y = 0
		if move.length() > 0.4:
			hunter.position += move.normalized() * 1.65 * delta
			hunter.rotation.y = lerp_angle(hunter.rotation.y,
				atan2(move.x, move.z) + PI, 1.0 - exp(-5.0 * delta))
	hunter_light.light_energy = 1.2 + sin(elapsed * 13.0) * 0.14

func _update_camera(delta: float) -> void:
	var lead := player.velocity * (0.16 if quadruped else 0.07)
	lead.y = 0
	var focus := player.position + lead + Vector3(0, FORM_HEIGHT[form] * 0.78, 0)
	if quadruped:
		focus.y += sin(elapsed * 10.5) * 0.055
	var t := 1.0 - exp(-(6.0 if form == Form.BEAST else 10.0) * delta)
	camera_rig.global_position = camera_rig.global_position.lerp(focus, t)
	camera_rig.rotation = Vector3(cam_pitch, cam_yaw, 0)
	var target_length := 11.5 if form == Form.BEAST else 7.2
	spring_arm.spring_length = lerpf(spring_arm.spring_length, target_length, t)
	var target_fov := 70.0 if quadruped else 62.0
	camera.fov = lerpf(camera.fov, target_fov, 1.0 - exp(-5.0 * delta))

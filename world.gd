extends Node3D

var mats := {}
var noise := FastNoiseLite.new()
var lake := Vector2(43, 27)
var hiker = JSON.parse_string(FileAccess.get_file_as_string("res://art/hiker.json"))
var daylight := DirectionalLight3D.new()
var sky := Environment.new()
var trees := []
var ground_mesh := MeshInstance3D.new()
var ground := StaticBody3D.new()
var collider := CollisionShape3D.new()
var pits := []
const WATER = -0.75

func paint(hex: String) -> StandardMaterial3D:
	if not mats.has(hex):
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(hex)
		mat.roughness = 0.88
		mats[hex] = mat
	return mats[hex]

func box(parent: Node, p: Vector3, size: Vector3, color: String, solid=false):
	var node = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = paint(color)
	parent.add_child(node)
	node.position = p
	if solid:
		var shape = CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = size
		parent.add_child(shape)
		shape.position = p
	return node

func person(parent, coat):
	var model = Node3D.new()
	parent.add_child(model)
	for part in hiker:
		var pivot = Node3D.new()
		model.add_child(pivot)
		pivot.name = part
		pivot.position.y = 1.24 if part.begins_with("arm") else (0.67 if part.begins_with("leg") else 0.0)
		for color in hiker[part]:
			var data = hiker[part][color]
			var st = SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for idx in data[1]:
				var i = int(idx)*3
				st.add_vertex(Vector3(data[0][i],data[0][i+1],data[0][i+2]))
			st.generate_normals()
			st.index()
			var piece = MeshInstance3D.new()
			pivot.add_child(piece)
			piece.mesh = st.commit()
			piece.position.y = -pivot.position.y
			piece.material_override = paint(coat if color == "coat" else color)
	return model

func height(x: float, z: float) -> float:
	var point = Vector2(x,z)
	var r = point.length()
	var n = noise.get_noise_2d(x,z)
	var hills = smoothstep(52,180,r) * (18 + 31*n) + smoothstep(160,246,r)*38
	var river = abs(x - 43 - sin(z*0.056)*8)
	var water = maxf(1-smoothstep(8,18,point.distance_to(lake)), (1-smoothstep(3,8,river))*smoothstep(42,72,z))
	var h = lerpf(hills,-4.5,water)
	for pit in pits:
		h -= 2*(1-smoothstep(0,3.8,point.distance_to(pit)))
	return h

func at(x,z):
	return Vector3(x,height(x,z),z)

func terrain():
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(-250,251,2):
		for x in range(-250,251,2):
			var v = at(x,z)
			var color = Color("617f4d").lerp(Color("416848"),clampf(0.5+noise.get_noise_2d(x*4,z*4),0,1))
			if v.y < -0.1: color = Color("c3ab76")
			if v.y > 17: color = Color("65716a")
			if v.y > 49: color = Color("e5e8dc")
			st.set_color(color)
			st.add_vertex(v)
	for z in 250:
		for x in 250:
			var i = z*251+x
			for k in [0,1,251,1,252,251]: st.add_index(i+k)
	st.generate_normals()
	ground_mesh.mesh = st.commit()
	var m = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	ground_mesh.material_override = m
	collider.shape = ground_mesh.mesh.create_trimesh_shape()

func forest():
	for i in 2100:
		var p = at(randf_range(-238,238),randf_range(-238,238))
		if p.y < -0.1 or p.y > 46 or p.length()<9 or p.distance_to(Vector3(-29,0,32))<8: continue
		if absf(absf(p.x)-22)<9 and absf(absf(p.z)-22)<9: continue
		trees.append([p,randf_range(0.55,1.55)])
	for layer in 4:
		var mesh = CylinderMesh.new()
		mesh.radial_segments = 8
		mesh.top_radius = 0.16 if layer==0 else 0.04
		mesh.bottom_radius = [0.28,2.1,1.68,1.16][layer]
		mesh.height = [4.5,4.1,3.7,3.5][layer]
		mesh.material = paint(["573e30","183e35","205340","34684b"][layer])
		var batch = MultiMeshInstance3D.new()
		batch.multimesh = MultiMesh.new()
		batch.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		batch.multimesh.mesh = mesh
		batch.multimesh.instance_count = trees.size()
		for i in trees.size():
			var s = trees[i][1]
			batch.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*s), trees[i][0]+Vector3.UP*[1.6,3,4.6,6.2][layer]*s))
		add_child(batch)

func generate():
	noise.seed = randi()
	noise.frequency = 0.016
	add_child(ground_mesh)
	add_child(ground)
	ground.add_child(collider)
	terrain()
	var water = box(self,Vector3(0,WATER-0.1,0),Vector3(500,0.2,500),"359ba3")
	water.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.material_override.albedo_color = Color(0.12,0.56,0.65,0.65)
	forest()
	var env = WorldEnvironment.new()
	add_child(env)
	env.environment = sky
	sky.tonemap_mode = Environment.TONE_MAPPER_ACES
	sky.tonemap_exposure = 0.64
	sky.background_mode = Environment.BG_SKY
	sky.sky = Sky.new()
	sky.sky.sky_material = ProceduralSkyMaterial.new()
	sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color = Color("c8dfef")
	sky.fog_enabled = true
	sky.fog_density = 0.004
	sky.fog_light_color = Color("b6d2d4")
	add_child(daylight)
	daylight.rotation_degrees = Vector3(-48,-35,0)
	daylight.shadow_enabled = true
	daylight.directional_shadow_max_distance = 55
	light(false)

func light(night):
	daylight.light_energy = 0.46 if night else 0.84
	daylight.light_color = Color("8eaefc") if night else Color("ffe4bc")
	sky.ambient_light_energy = 0.55 if night else 0.6
	sky.background_energy_multiplier = 0.13 if night else 1.0
	sky.fog_light_energy = 0.12 if night else 0.9

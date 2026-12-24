extends Node3D

var mats := {}
var noise := FastNoiseLite.new()
const LAKES = [Vector2(64,0),Vector2(-86,-12)]
var wildlife=[]
var boats=[]
var boulders=[]
var rock_meshes=[]
var tree_batches=[]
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
	var hills = smoothstep(115,210,r) * (19 + 28*n) + smoothstep(165,246,r)*38
	var river = abs(x - 64 - sin(z*0.056)*8)
	var water = (1-smoothstep(3,8,river))*smoothstep(75,106,z)
	for center in LAKES:
		var d=point.distance_to(center)
		var irregular=sin(point.y*0.21+center.x)*minf(1,absf(point.y-center.y)/8)
		water=maxf(water,smoothstep(10,15,d+irregular)*(1-smoothstep(26,32,d+2.3*irregular)))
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
	for p in [Vector3(-29,0,23),Vector3(-15,0,27),Vector3(16,0,29),Vector3(29,0,-22),Vector3(-15,0,-25)]:
		trees.append([p,1.0,0])
	for i in 2800:
		var p = at(randf_range(-238,238),randf_range(-238,238))
		if p.y < -0.1 or p.y > 46 or p.length()<9 or p.distance_to(Vector3(-29,0,32))<8: continue
		if absf(absf(p.x)-22)<9 and absf(absf(p.z)-22)<9: continue
		if p.distance_to(Vector3(-78,0,62))<11: continue
		if p.distance_to(Vector3(-28,0,38))<10: continue
		if p.distance_to(Vector3(5,0,-36))<18: continue
		if absf(p.z)<2 and p.x>30: continue
		trees.append([p,randf_range(0.55,1.55),0])
	for layer in 4:
		var mesh = CylinderMesh.new()
		mesh.radial_segments = 14
		mesh.top_radius = 0.16 if layer==0 else 0.04
		mesh.bottom_radius = [0.28,2.1,1.68,1.16][layer]
		mesh.height = [4.5,4.1,3.7,3.5][layer]
		mesh.material = wind(["573e30","183e35","205340","34684b"][layer],layer)
		var batch = MultiMeshInstance3D.new()
		batch.multimesh = MultiMesh.new()
		batch.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		batch.multimesh.mesh = mesh
		batch.multimesh.instance_count = trees.size()
		for i in trees.size():
			var s = trees[i][1]
			batch.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*s), trees[i][0]+Vector3.UP*[1.6,3,4.6,6.2][layer]*s))
		tree_batches.append(batch)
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
	landscape()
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

func wind(color,layer):
	var mat=ShaderMaterial.new()
	var shader=Shader.new()
	shader.code="""shader_type spatial;
uniform vec3 tint : source_color;
uniform float bend;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz;
	float wave=sin(TIME*1.34+p.x*0.27+p.z*0.1)+0.36*sin(TIME*2.16+p.z);
	VERTEX.x += wave*bend*max(0.,1.+VERTEX.y*0.34);
}
void fragment(){ALBEDO=tint; ROUGHNESS=0.89;}"""
	mat.shader=shader
	mat.set_shader_parameter("tint",Color(color))
	mat.set_shader_parameter("bend",layer*0.046)
	return mat

func fell(i):
	for batch in tree_batches:
		batch.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3.DOWN*150))
	trees[i][2]=3

func ball(parent,p,size,color):
	var obj=MeshInstance3D.new()
	obj.mesh=SphereMesh.new()
	obj.mesh.radial_segments=20
	obj.mesh.rings=10
	obj.scale=size
	obj.material_override=paint(color)
	parent.add_child(obj)
	obj.position=p
	return obj

func rock_mesh():
	var sphere=SphereMesh.new()
	sphere.radial_segments=24
	sphere.rings=14
	var a=sphere.get_mesh_arrays()
	var v=a[Mesh.ARRAY_VERTEX]
	var offset=randf()*80
	for i in v.size():
		var p=v[i]
		p*=1.0+noise.get_noise_3d(p.x*140+offset,p.y*140,p.z*140)*0.22
		p.y=clampf(p.y,-0.38,0.42)
		v[i]=p
	a[Mesh.ARRAY_VERTEX]=v
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	var st=SurfaceTool.new()
	st.create_from(mesh,0)
	st.generate_normals()
	return st.commit()

func stone(p,size,solid=true):
	var obj=MeshInstance3D.new()
	obj.mesh=rock_meshes.pick_random()
	obj.material_override=paint(["69716b","858682","5b625f","7a7267"].pick_random())
	obj.scale=size
	obj.rotation.y=randf()*TAU
	obj.position=p
	add_child(obj)
	if solid:
		var body=StaticBody3D.new()
		add_child(body)
		body.position=p
		var col=CollisionShape3D.new()
		col.shape=SphereShape3D.new()
		col.shape.radius=minf(size.x,size.z)*0.43
		body.add_child(col)
		boulders.append(p)
	return obj

func meadow():
	var clusters=[]
	for i in 22500:
		var p=at(randf_range(-145,145),randf_range(-145,145))
		if p.y<0 or p.y>10 or (absf(absf(p.x)-22)<3.25 and absf(absf(p.z)-22)<3.25): continue
		clusters.append(p)
	for layer in 5:
		var batch=MultiMeshInstance3D.new()
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		var mesh=CylinderMesh.new()
		mesh.radial_segments=5
		var flower=layer>=3
		mesh.height=0.11 if flower else 0.46
		mesh.top_radius=0.135 if flower else 0.003
		mesh.bottom_radius=0.042 if flower else 0.052
		mesh.material=wind(["75933f","466e30","91a944","f4ae37","e9d9ea"][layer],0.46)
		mm.mesh=mesh
		mm.instance_count=clusters.size() if not flower else int(clusters.size()/12)
		for i in mm.instance_count:
			var s=randf_range(0.65,1.35)
			var p=clusters[i+((layer-3)*mm.instance_count if flower else 0)]
			var rot=Basis(Vector3.UP,i*1.7)*Basis(Vector3.FORWARD,0 if flower else (layer-1)*0.6)
			mm.set_instance_transform(i,Transform3D(rot.scaled(Vector3.ONE*s),p+Vector3.UP*(0.35 if flower else 0.14)*s))
		batch.multimesh=mm
		add_child(batch)

func animal(kind,p):
	var root=Node3D.new()
	add_child(root)
	root.position=p
	var limbs=[]
	if kind==0:
		for sign_x in [-1,1]:
			limbs.append(ball(root,Vector3(0.105*sign_x,0,0),Vector3(0.24,0.028,0.3),"ff9d3c"))
		ball(root,Vector3.ZERO,Vector3(0.045,0.045,0.26),"412a22")
	else:
		var deer=kind==2
		var fur="aa6739" if deer else "a49985"
		if not deer: root.scale=Vector3.ONE*0.41
		ball(root,Vector3(0,0.93,0),Vector3(0.64,0.72,1.38),fur)
		ball(root,Vector3(0,1.24,-0.58),Vector3(0.43,0.85,0.41),fur).rotation.x=-0.42
		ball(root,Vector3(0,1.64,-0.8),Vector3(0.46,0.45,0.63),fur)
		ball(root,Vector3(0,1.56,-1.12),Vector3(0.21,0.16,0.12),"33272a")
		ball(root,Vector3(0,1,0.68),Vector3.ONE*0.24,"f8eed9")
		for side in [-1,1]:
			ball(root,Vector3(side*0.19,1.71,-0.9),Vector3.ONE*0.087,"252222")
			ball(root,Vector3(side*0.18,1.95,-0.7),Vector3(0.14,0.39 if deer else 0.8,0.16),fur).rotation.z=-side*0.43
			for end in [-1,1]:
				limbs.append(ball(root,Vector3(side*0.19,0.45,end*0.42),Vector3(0.14,0.96,0.18),fur))
				ball(root,Vector3(side*0.19,0.09,end*0.42),Vector3(0.16,0.19,0.22),"42372e")
	wildlife.append({"node":root,"kind":kind,"start":p,"limbs":limbs,"phase":randf()*TAU})

func animate_wildlife(t):
	for a in wildlife:
		var f=t*[0.81,0.45,0.22][a.kind]+a.phase
		var p=a.start+Vector3(sin(f),0,cos(f))*[1.5,3,6][a.kind]
		p.y=height(p.x,p.z)
		a.node.visible=p.y>=0
		if a.kind==0: p.y+=1.1+0.4*sin(4*f)
		if a.kind==1: p.y+=absf(sin(f*9))*0.21
		a.node.position=p
		a.node.rotation.y=f-PI/2
		for i in a.limbs.size():
			if a.kind==0: a.limbs[i].rotation.z=sin(t*18)*(1 if i==0 else -1)
			else: a.limbs[i].rotation.x=0.4*sin(t*3+a.phase)*(1 if i==1 or i==2 else -1)
	for boat in boats: boat.position.y=WATER+0.24+sin(t*1.6)*0.055

func skiff(p):
	var boat=Node3D.new()
	add_child(boat)
	boat.position=p
	boat.rotation.y=-PI/2
	boats.append(boat)
	ball(boat,Vector3(0,-0.28,0),Vector3(1.85,0.75,4.1),"734226")
	for side in [-1,1]:
		box(boat,Vector3(side*0.78,0.07,0),Vector3(0.15,0.55,3.35),"914526").rotation.z=-side*0.18
		box(boat,Vector3(side*0.78,0.36,0),Vector3(0.17,0.07,3.38),"dfac65")
		box(boat,Vector3(0,0.24,side*0.86),Vector3(1.65,0.14,0.39),"d49e57")
		box(boat,Vector3(0,0.06,side*1.65),Vector3(1.6,0.5,0.14),"935830")

func landscape():
	for i in 7: rock_meshes.append(rock_mesh())
	for i in 345:
		var p=at(randf_range(-198,198),randf_range(-198,198))
		if p.y<0 or p.y>29 or absf(p.z)<5: continue
		if absf(absf(p.x)-22)<11 and absf(absf(p.z)-22)<11: continue
		if p.distance_to(Vector3(-78,0,62))<11 or p.distance_to(Vector3(5,0,-36))<17: continue
		var s=randf_range(1.2,4.1)
		stone(p+Vector3.UP*s*0.11,Vector3(s,s*0.78,s*0.89))
	stone(Vector3(-32,0.36,24),Vector3(3.8,2.6,3.1))
	meadow()
	for center in LAKES: skiff(Vector3(center.x-29,WATER,center.y))
	for i in 16:
		var p=at(randf_range(-112,112),randf_range(-112,112))
		while p.y<0 or absf(absf(p.x)-22)<9: p=at(randf_range(-112,112),randf_range(-112,112))
		animal(0 if i<8 else (1 if i<13 else 2),p)


var crash=false

func aircraft():
	crash=true
	var hull=StaticBody3D.new()
	add_child(hull)
	hull.position=Vector3(5,1.53,-36)
	hull.rotation=Vector3(-0.105,0.45,-0.14)
	var shape=CollisionShape3D.new()
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=1.62
	shape.shape.height=17
	shape.rotation.x=PI/2
	hull.add_child(shape)
	var shell="c9caca"
	var stripe="bb472c"
	var glass="1a3640"
	ball(hull,Vector3.ZERO,Vector3(3.8,3.9,20),shell)
	ball(hull,Vector3(0,0.34,-6.5),Vector3(3.25,2.7,5.9),shell)
	ball(hull,Vector3(0,0.98,-7.49),Vector3(3.04,1.19,3.3),glass)
	for side in [-1,1]:
		for i in 9:
			var z=i*1.14-4.95
			var x=sqrt(1-pow(z/10,2))*1.87
			ball(hull,Vector3(side*x,0.43,z),Vector3(0.16,0.48,0.54),glass)
			box(hull,Vector3(side*x,0.04,z),Vector3(0.08,0.21,1.17),stripe)
		var wing=Node3D.new()
		hull.add_child(wing)
		wing.rotation.z=side*0.08
		wing.rotation.y=-side*0.13
		box(wing,Vector3(side*6,0,0),Vector3(10,0.27,3.45),shell)
		var panel=CollisionShape3D.new()
		panel.shape=BoxShape3D.new()
		panel.shape.size=Vector3(10,0.3,3.45)
		hull.add_child(panel)
		panel.transform=wing.transform*Transform3D(Basis.IDENTITY,Vector3(side*6,0,0))
		box(wing,Vector3(side*10.6,0.06,0),Vector3(0.86,0.36,3.47),stripe)
		box(wing,Vector3(side*10.92,0.47,0),Vector3(0.14,0.95,3.45),stripe)
		for i in 5: box(wing,Vector3(side*(2+i*1.95),0.14,0),Vector3(0.036,0.04,3.44),"70808a")
		ball(wing,Vector3(5*side,-0.56,-0.99),Vector3(1.66,1.62,3.8),stripe)
		ball(wing,Vector3(5*side,-0.56,-2.56),Vector3(1.42,1.42,0.35),glass)
		for i in 3: box(wing,Vector3(5*side,-0.56,-2.86),Vector3(0.13,2.6,0.11),"3a4142").rotation.z=i*PI/3
		ball(wing,Vector3(5*side,-0.56,-2.94),Vector3.ONE*0.49,shell)
	box(hull,Vector3(0,1,8.4),Vector3(7.9,0.21,1.88),shell)
	box(hull,Vector3(0,2.03,8.39),Vector3(0.25,4.62,2.16),stripe).rotation.x=0.46
	box(hull,Vector3(0,3.65,9.24),Vector3(0.28,0.42,2.14),shell)
	for i in 13:
		var p=Vector3(randf_range(-9,9),0.23,randf_range(-29,-23))
		box(self,p,Vector3(randf_range(0.3,1.8),0.23,0.47),[stripe,shell,glass].pick_random()).rotation.y=randf()*PI

func flag(parent,color):
	var pole=Node3D.new()
	parent.add_child(pole)
	pole.position=Vector3(2.56,0,2.65)
	box(pole,Vector3(0,3,0),Vector3(0.08,6,0.08),"e7ded0")
	ball(pole,Vector3.UP*6,Vector3.ONE*0.2,"f6c755")
	box(pole,Vector3(0.86,5.39,0),Vector3(1.72,0.99,0.06),color)
	box(pole,Vector3(0.86,5.39,0),Vector3(0.47,0.47,0.09),"fff3d6").rotation.z=PI/4
	return pole

func extension(parent,style):
	var siding="d5d6c4" if style==2 else "84513a"
	box(parent,Vector3(0,-0.08,-6),Vector3(6,0.25,6),"674535",true)
	box(parent,Vector3(0,1.5,-9),Vector3(6,3,0.18),siding,true)
	for sign_x in [-1,1]:
		box(parent,Vector3(sign_x*3,1.5,-6),Vector3(0.18,3,6),siding,true)
		box(parent,Vector3(sign_x*3,1.6,-6),Vector3(0.24,1.37,3.4),"2e5661")
		for z in [-7.7,-6,-4.3]: box(parent,Vector3(sign_x*3,1.6,z),Vector3(0.31,1.46,0.09),"f6e4ba")
		if style==2:
			for z in [-4.6,-7.6]:
				ball(parent,Vector3(sign_x*3,0.32,z),Vector3(0.47,1.22,1.22),"242627")
				ball(parent,Vector3(sign_x*3.17,0.32,z),Vector3(0.24,0.7,0.7),"969692")
	box(parent,Vector3(0,3.1,-6),Vector3(6.5,0.22,6.5),"4c5a5b" if style==2 else "643829",true)
	box(parent,Vector3(-1.8,0.32,-7.5),Vector3(1.86,0.65,2.8),"8c6242",true)
	box(parent,Vector3(-1.8,0.74,-7.5),Vector3(1.9,0.18,2.83),"567974")
	box(parent,Vector3(-1.8,0.91,-8.41),Vector3(1.37,0.17,0.66),"e7ddbf")

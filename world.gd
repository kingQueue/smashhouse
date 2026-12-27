extends Node3D

var mats := {}
var noise := FastNoiseLite.new()
const LAKES = [Vector2(64,0),Vector2(-86,-12)]
var wildlife=[]
var boats=[]
var boulders=[]
var rock_meshes=[]
var tree_batches=[]
var daylight := DirectionalLight3D.new()
var sky := Environment.new()
const STARTS=[Vector3(-23,0,103),Vector3(24,0,-103),Vector3(-101,0,-46),Vector3(103,0,34)]
var trees := []
var shrub_mesh
var trunks=[]
var trunk_body=StaticBody3D.new()
var earth=preload("res://excavation.gd").new()
var deposits=[]
var plants={}
var stumps={}
var camps=[]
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

func height(x: float, z: float) -> float:
	var point = Vector2(x,z)
	var r = point.length()
	var n = noise.get_noise_2d(x,z)
	var hills = smoothstep(115,210,r) * (19 + 28*n) + smoothstep(165,246,r)*38
	if r>115 and r<132:
		for start in STARTS: hills*=smoothstep(16,21,point.distance_to(Vector2(start.x,start.z)))
	var river = abs(x - 64 - sin(z*0.056)*8)
	var water = (1-smoothstep(3,8,river))*smoothstep(75,106,z)
	for center in LAKES:
		var d=point.distance_to(center)
		var irregular=sin(point.y*0.21+center.x)*minf(1,absf(point.y-center.y)/8)
		water=maxf(water,smoothstep(10,15,d+irregular)*(1-smoothstep(26,32,d+2.3*irregular)))
	return lerpf(hills,-4.5,water)

var flood=0.0
func submerged(p):
	return p.y<WATER+flood and shore_height(p)<WATER

func at(x,z):
	return Vector3(x,height(x,z),z)

func tree_hits(tree):
	return clampi(roundi(tree[1]*3.2),2,5)

func rock_hits(size):
	return clampi(roundi(size.x*1.25),2,5)

func forest():
	for i in STARTS.size():
		trees.append([STARTS[i]+Vector3(-10,0,5.5),1.0,0])
	trunk_body.collision_layer=4
	trunk_body.collision_mask=0
	add_child(trunk_body)
	for i in 2800:
		var p = at(randf_range(-238,238),randf_range(-238,238))
		if p.distance_to(Vector3(-38,0,5))<10: continue
		if p.y < -0.1 or p.y > 46 or p.length()<9 or p.distance_to(Vector3(-29,0,32))<8: continue
		if absf(p.z)<10 and absf(p.x)<15: continue
		if lodge_site(p) or STARTS.any(func(h):return p.distance_to(h)<15): continue
		if p.distance_to(Vector3(-28,0,38))<10: continue
		if p.distance_to(Vector3(5,0,-36))<18: continue
		if absf(p.z)<2 and p.x>30: continue
		if p.z>30 and p.x>0 and p.x<50 and i%4: continue
		if preload("res://grove.gd").SITES.any(func(s):return s.distance_to(p)<8): continue
		trees.append([p,randf_range(0.55,1.55),0])
	tree_slots.resize(trees.size())
	for tree in trees:
		var trunk=CollisionShape3D.new()
		trunk.shape=CylinderShape3D.new()
		trunk.shape.radius=0.33*tree[1]
		trunk.shape.height=6.9*tree[1]
		trunk.position=tree[0]+Vector3.UP*trunk.shape.height/2
		trunk_body.add_child(trunk)
		trunks.append(trunk)
	for variant in 6:
		var ids=[]
		for i in trees.size():
			var p=trees[i][0]
			var family=5 if p.x< -50 and p.z>0 else (i%3*2 if p.z< -40 else (1 if i%2 else 3))
			if family==variant: ids.append(i)
		var batch=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=tree_mesh(variant)
		mm.instance_count=ids.size()
		for j in ids.size():
			var i=ids[j]
			tree_slots[i]=[variant,j]
			var scale_factor=trees[i][1]
			mm.set_instance_transform(j,Transform3D(Basis(Vector3.UP,i*1.77).scaled(Vector3(1.17,2.44,1.17)*scale_factor),trees[i][0]))
		batch.multimesh=mm
		add_child(batch)
		tree_batches.append(batch)

func generate():
	noise.seed = randi()
	noise.frequency = 0.016
	add_child(earth)
	earth.initialize(self)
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

var moon
const MOON_DIR=Vector3(.32,.57,-.76)

func moon_at(p):
	if moon and moon.visible: moon.position=p+MOON_DIR.normalized()*410

func light(night):
	if not moon:
		moon=ball(self,MOON_DIR*410,Vector3.ONE*56,"d5e9ff")
		moon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.disable_fog=true
		mat.albedo_color=Color("d9eaff")
		moon.material_override=mat
		for j in 6:
			var d=Vector3(.29*sin(j*2.4),.29*cos(j*2.4),.375)
			var spot=ball(moon,d,Vector3.ONE*(.09+.05*sin(j)),"abc4e8")
			spot.material_override=mat.duplicate()
			spot.material_override.albedo_color=Color("b6ceec")
			spot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	moon.visible=night
	if night: daylight.look_at(-MOON_DIR)
	else: daylight.rotation_degrees=Vector3(-48,-35,0)
	daylight.light_energy = 0.066 if night else 0.84
	daylight.light_color = Color("8eaefc") if night else Color("ffe4bc")
	sky.ambient_light_energy = 0.058 if night else 0.6
	sky.background_energy_multiplier = 0.009 if night else 1.0
	sky.fog_light_energy = 0.003 if night else 0.9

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
	var slot=tree_slots[i]
	tree_batches[slot[0]].multimesh.set_instance_transform(slot[1],Transform3D(Basis.IDENTITY,Vector3.DOWN*150))
	trees[i][2]=tree_hits(trees[i])
	trunks[i].disabled=true
	var stump=Node3D.new()
	add_child(stump)
	stump.position=trees[i][0]
	stumps[i]=stump
	beam(stump,Vector3.ZERO,Vector3.UP*0.45,0.37,"67422b")
	beam(stump,Vector3.UP*0.44,Vector3.UP*0.47,0.25,"e0ac6c")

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
	sphere.radial_segments=10
	sphere.rings=6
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
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var triangles=mesh.get_faces()
	for vtx in triangles: st.add_vertex(vtx)
	st.generate_normals()
	return st.commit()

func stone(p,size,solid=true,ore_override=-1):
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
		var ore=deposits.size()%4==1 if ore_override<0 else ore_override==1
		deposits.append({"node":body,"model":obj,"pos":p,"hp":rock_hits(size),"ore":ore,"size":size})
		boulders.append(p)
	return obj

func shrubs(clusters):
	# One shared mesh keeps the crouch disguise identical to natural cover.
	var leaf=SphereMesh.new()
	leaf.radial_segments=7
	leaf.rings=3
	var faces=leaf.get_faces()
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer in 3:
		var lobes=8-layer*3
		for j in lobes:
			var offset=Vector3(0,.33+layer*.36,.63-.25*layer).rotated(Vector3.UP,TAU*j/lobes+layer)
			for fringe in 2:
				var size=Vector3(.53,.44,.51) if fringe else Vector3(.99,.91,.92)
				var color=Color(["4c7435","659041","749d45"][layer] if fringe else ["365937","46723a","5c833e","719948"][(j*3+layer)%4])
				surface.set_color(color)
				for v in faces: surface.add_vertex(offset*(1.22 if fringe else 1.0)+v*size)
	surface.generate_normals()
	shrub_mesh=surface.commit()
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	shrub_mesh.surface_set_material(0,mat)
	var spots=[]
	for p in STARTS:
		spots.append(p+Vector3(6,0,8))
		spots.append(p+Vector3(-7,0,7))
	for i in range(0,clusters.size(),68):
		if not lodge_site(clusters[i]): spots.append(clusters[i])
	var batch=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=shrub_mesh
	mm.instance_count=spots.size()
	for i in spots.size():
		var p=spots[i]
		var cell=earth.tile(p)
		if not plants.has(cell): plants[cell]=[]
		plants[cell].append([mm,i,p])
		mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,i*1.8).scaled(Vector3.ONE*(.89+.14*sin(i))),p))
	batch.multimesh=mm
	add_child(batch)

func meadow():
	var clusters=[]
	for i in 22500:
		var p=at(randf_range(-145,145),randf_range(-145,145))
		if p.y<0 or p.y>10: continue
		clusters.append(p)
	shrubs(clusters)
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
			var cell=earth.tile(p)
			if not plants.has(cell): plants[cell]=[]
			plants[cell].append([mm,i,p])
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
		for side in [-1,1]:
			limbs.append(facet(root,Vector3(0.105*side,0,0),Vector3(0.25,0.035,0.31),"ed8c30"))
		facet(root,Vector3.ZERO,Vector3(0.046,0.05,0.25),"362723")
	else:
		var deer=kind==2
		var fur="a66034" if deer else "a89982"
		var cream="f7dec0"
		if not deer: root.scale=Vector3.ONE*0.53
		var y=1.17 if deer else 0.53
		var head=Vector3(0,y+0.85,-0.95) if deer else Vector3(0,0.91,-0.47)
		facet(root,Vector3(0,y,0),Vector3(0.77,0.84,1.84) if deer else Vector3(0.85,0.8,1.22),fur)
		facet(root,Vector3(0,y-0.17,-0.27),Vector3(0.62,0.57,1.02),cream)
		if deer:
			facet(root,Vector3(0,1.58,-0.72),Vector3(0.49,1.17,0.55),fur).rotation.x=-0.39
			facet(root,Vector3(0,1.54,-0.93),Vector3(0.31,0.68,0.17),cream).rotation.x=-0.39
		facet(root,head,Vector3(0.56,0.55,0.67),fur)
		facet(root,head+Vector3(0,-0.09,-0.27),Vector3(0.34,0.29,0.44),cream)
		facet(root,head+Vector3(0,-0.05,-0.48),Vector3(0.21,0.14,0.13),"35272b")
		facet(root,Vector3(0,y+0.01,0.85 if deer else 0.57),Vector3.ONE*0.3,cream)
		for side in [-1,1]:
			facet(root,head+Vector3(side*0.212,0.04,-0.17),Vector3.ONE*0.095,"271916")
			var ear=head+Vector3(0.23*side,0.28 if deer else 0.49,0.06)
			facet(root,ear,Vector3(0.2,0.46 if deer else 0.91,0.15),fur).rotation.z=-side*(0.93 if deer else 0.24)
			facet(root,ear-Vector3.BACK*0.06,Vector3(0.11,0.31 if deer else 0.72,0.07),"df9d78").rotation.z=-side*(0.93 if deer else 0.24)
			if deer:
				var branch=head+Vector3(side*0.38,0.63,0.12)
				beam(root,head+Vector3(side*0.09,0.14,0),branch,0.049,"60402a")
				for j in 3:
					var start=branch+Vector3(side*0.095*j,0.11*j,0.09*j)
					beam(root,start,start+Vector3(0,0.23,-0.12),0.032,"65462c")
					beam(root,start,start+Vector3(0.1*side,0.13,0.1),0.04,"65462c")
				for j in 4: facet(root,Vector3(side*0.336,1.28,0.15*j),Vector3.ONE*0.085,cream)
			for end in [-1,1]:
				var leg=Node3D.new()
				root.add_child(leg)
				leg.position=Vector3(0.19*side,y,end*(0.5 if deer else 0.3))
				limbs.append(leg)
				var knee=Vector3(0,-y*0.54,0.12*end)
				beam(leg,Vector3.ZERO,knee,0.14 if deer else 0.18,fur)
				beam(leg,knee,Vector3(0,-y+0.06,0),0.075 if deer else 0.11,fur)
				facet(leg,Vector3(0,-y+0.07,-0.05),Vector3(0.17,0.16,0.26),"392a25" if deer else cream)
	var contact=StaticBody3D.new()
	contact.collision_layer=4
	contact.collision_mask=0
	root.add_child(contact)
	var shape=CollisionShape3D.new()
	shape.shape=SphereShape3D.new()
	shape.shape.radius=[.16,.38,.69][kind]
	shape.position.y=[0,.32,.81][kind]
	contact.add_child(shape)
	wildlife.append({"contact":contact,"hp":[1,2,4][kind],"kick":Vector3.ZERO,"bumped":-5.0,"node":root,"kind":kind,"start":p,"limbs":limbs,"phase":randf()*TAU})

func animate_wildlife(t):
	for a in wildlife:
		var age=t-a.bumped
		if a.hp<=0 and age>.48:
			a.node.visible=false
			continue
		var f=t*[0.81,0.45,0.22][a.kind]+a.phase
		var p=a.start+Vector3(sin(f),0,cos(f))*[1.5,3,6][a.kind]
		p+=a.kick*minf(age*3,1)*clampf(1.5-age*.4,0,1)
		p.y=earth.surface_at(p)
		a.node.visible=p.y>=0
		if a.kind==0: p.y+=1.1+0.4*sin(4*f)
		if a.kind==1: p.y+=absf(sin(f*9))*0.21
		a.node.position=p+Vector3.UP*maxf(0,1-age*2)
		a.node.rotation.y=f-PI/2
		a.node.rotation.z=clampf(1-age*2,0,1)*0.84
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
	facet(boat,Vector3(0,-0.28,0),Vector3(2.5,.85,5.3),"568123")
	for side in [-1,1]:
		box(boat,Vector3(side*0.78,0.07,0),Vector3(0.15,0.55,3.35),"74a338").rotation.z=-side*0.18
		box(boat,Vector3(side*0.78,0.36,0),Vector3(0.17,0.07,3.38),"dfac65")
		box(boat,Vector3(0,0.24,side*0.86),Vector3(1.65,0.14,0.39),"d49e57")
		box(boat,Vector3(0,0.06,side*1.65),Vector3(1.6,0.5,0.14),"935830")

func landscape():
	scatter_cattails()
	for i in 7: rock_meshes.append(rock_mesh())
	stone(Vector3(-13,0.3,21),Vector3(2.5,2.1,2.2))
	stone(Vector3(-16,0.3,16),Vector3(2.3,2.2,2.4))
	for i in 345:
		var p=at(randf_range(-198,198),randf_range(-198,198))
		if p.y<0 or p.y>29 or absf(p.z)<5: continue
		if preload("res://grove.gd").SITES.any(func(s):return s.distance_to(p)<8): continue
		if p.distance_to(Vector3(-38,0,5))<10: continue
		if absf(p.z)<10 and absf(p.x)<15: continue
		if lodge_site(p) or p.distance_to(Vector3(5,0,-36))<17: continue
		var s=randf_range(1.2,4.1)
		stone(p+Vector3.UP*s*0.11,Vector3(s,s*0.78,s*0.89))
	stone(Vector3(-32,0.36,24),Vector3(3.8,2.6,3.1))
	meadow()
	for spot in [Vector3(-36,0,12),Vector3(11,0,41),Vector3(-58,0,-39),Vector3(86,0,-44)]:
		var base=StaticBody3D.new()
		add_child(base)
		base.position=spot
		camps.append(base)
		for i in 6:
			var pos=Vector3(1.2*sin(i),0,1.2*cos(i))
			beam(base,pos,pos+Vector3.UP*2.3,.065,"578733")
			for j in 5: facet(base,pos+Vector3(.31*sin(j*1.257),2.36,.31*cos(j*1.257)),Vector3(.57,.31,.57),"fff1db")
			facet(base,pos+Vector3.UP*2.44,Vector3(.49,.37,.49),"ed9a14")
		for i in 5:
			var p=Vector3(-2.2+0.31*i,0,0.93+0.42*sin(i*3.1))
			beam(base,p,p+Vector3.UP*0.21,0.045,"f0dcb8")
			facet(base,p+Vector3.UP*0.21,Vector3(0.2,0.16,0.2),"be3b2b")
	for center in LAKES: skiff(Vector3(center.x-29,WATER,center.y))
	for i in 16:
		var p=at(randf_range(-112,112),randf_range(-112,112))
		while p.y<0 or lodge_site(p): p=at(randf_range(-112,112),randf_range(-112,112))
		animal(0 if i<8 else (1 if i<13 else 2),p)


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
	var siding="a16c40" if style==2 else "84513a"
	box(parent,Vector3(0,-0.08,-6),Vector3(6,0.25,6),"674535",true)
	box(parent,Vector3(0,1.5,-9),Vector3(6,3,0.18),siding,true)
	for sign_x in [-1,1]:
		box(parent,Vector3(sign_x*3,1.5,-6),Vector3(0.18,3,6),siding,true)
		box(parent,Vector3(sign_x*3,1.6,-6),Vector3(0.24,1.37,3.4),"2e5661")
		for z in [-7.7,-6,-4.3]: box(parent,Vector3(sign_x*3,1.6,z),Vector3(0.31,1.46,0.09),"f6e4ba")
		for z in [-4.6,-6.3,-7.8]:
			beam(parent,Vector3(sign_x*3,1.36,z),Vector3(sign_x*4,0,z),.46,"724329")
			facet(parent,Vector3(sign_x*3,3.11,z),Vector3(2.4,.7,2.7),"688933")
	box(parent,Vector3(0,3.1,-6),Vector3(6.5,0.22,6.5),"4c5a5b" if style==2 else "643829",true)
	box(parent,Vector3(-1.8,0.32,-7.5),Vector3(1.86,0.65,2.8),"8c6242",true)
	box(parent,Vector3(-1.8,0.74,-7.5),Vector3(1.9,0.18,2.83),"567974")
	box(parent,Vector3(-1.8,0.91,-8.41),Vector3(1.37,0.17,0.66),"e7ddbf")

# Sample the same triangular surface used by terrain() and physics.
func shore_height(p):
	var x=floorf(p.x/2)*2
	var z=floorf(p.z/2)*2
	var u=(p.x-x)/2
	var v=(p.z-z)/2
	var a=height(x+2,z)
	var b=height(x,z+2)
	if u+v<=1: return height(x,z)*(1-u-v)+u*a+v*b
	return height(x+2,z+2)*(u+v-1)+(1-v)*a+(1-u)*b

func beam(parent,a,b,r,color):
	var n=MeshInstance3D.new()
	var mesh=CylinderMesh.new()
	mesh.radial_segments=6
	mesh.top_radius=r*0.86
	mesh.bottom_radius=r
	mesh.height=a.distance_to(b)
	n.mesh=mesh
	n.material_override=paint(color)
	parent.add_child(n)
	n.position=(a+b)*0.5
	n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return n

func bridge(body,length,surface,trim,style):
	var count=maxi(1,ceili(length/0.5))
	var step=length/count
	var axis=body.basis.z
	var ends=[]
	for side in [-1,1]:
		var edge=body.position+side*axis*length/2
		ends.append(absf(shore_height(edge)-WATER)<0.12 and shore_height(edge+axis*side*0.04)>=WATER)
	for i in count:
		var z=(i+0.5)*step-length/2
		var a=deck_height(z-step/2,length,ends)
		var b=deck_height(z+step/2,length,ends)
		var plank=box(body,Vector3(0,(a+b)/2-0.09,z),Vector3(2.6,0.18,sqrt(step*step+(b-a)*(b-a))*0.987),surface)
		plank.rotation.x=-atan((b-a)/step)
		var collider_piece=CollisionShape3D.new()
		collider_piece.shape=BoxShape3D.new()
		collider_piece.shape.size=Vector3(2.6,0.18,sqrt(step*step+(b-a)*(b-a))+0.025)
		body.add_child(collider_piece)
		collider_piece.transform=plank.transform
		if style!=0: box(body,Vector3(0,(a+b)/2-0.11,z),Vector3(2.62,0.1,step),trim)
	for x in [-1.21,1.21]:
		var half=maxf(0.03,length/2-0.11)
		for z in [-half,half]:
			var y=deck_height(z,length,ends)
			box(body,Vector3(x,y-0.24,z),Vector3(0.16,2.14,0.15),trim)
			box(body,Vector3(x,y+0.71,z),Vector3(0.175,0.09,0.16),"d6aa68")
		var prior=Vector3(x,deck_height(-half,length,ends)+0.7,-half)
		for i in range(1,9):
			var t=i/8.0
			var z=lerpf(-half,half,t)
			var point=Vector3(x,deck_height(z,length,ends)+0.7-sin(PI*t)*0.23,z)
			beam(body,prior,point,0.023,"c49860")
			prior=point

func deck_height(z,length,ends):
	var dist=minf(z+length/2 if ends[0] else 3.0,length/2-z if ends[1] else 3.0)
	return lerpf(WATER+0.045,0.075,clampf(dist/1.7,0,1))

func parapet(body,length,surface,trim,style):
	var rows=8 if style==1 else 5
	box(body,Vector3(0,0.77,0),Vector3(length,2.4,0.17),trim,true)
	for i in rows:
		box(body,Vector3(0,0.2+i*1.92/rows,0),Vector3(length,1.8/rows,0.2),surface)
	for side in [-1,1]: box(body,Vector3(side*(length/2-0.08),0.95,0),Vector3(0.15,2.4,0.27),trim)
	box(body,Vector3(0,2.07,0),Vector3(length,0.14,0.3),trim)

func decorate(body,kind):
	var brown="724629"
	match kind:
		"Lantern":
			box(body,Vector3(0,1.37,0),Vector3(0.18,2.74,0.18),brown,true)
			box(body,Vector3(0.45,2.66,0),Vector3(1.36,0.16,0.19),brown)
			beam(body,Vector3(0,2.1,0),Vector3(0.49,2.6,0),0.07,brown)
			beam(body,Vector3(0.9,2.6,0),Vector3(0.9,2.27,0),0.036,"302b27")
			box(body,Vector3(0.9,2.04,0),Vector3(0.31,0.46,0.31),"ffda78")
			for y in [1.79,2.29]: box(body,Vector3(0.9,y,0),Vector3(0.43,0.09,0.43),"403730")
			warm_light(body,Vector3(0.9,2.02,0))
		"Campfire":
			for i in 9:
				var p=Vector3(0.63,0.12,0).rotated(Vector3.UP,i*TAU/9)
				facet(body,p,Vector3(0.41,0.34,0.43),"80776d")
			for i in 5:
				var p=Vector3(0.25,0.4,0).rotated(Vector3.UP,i*TAU/5)
				facet(body,p,Vector3(0.34,0.8+i*0.07,0.34),"ffb032" if i%2 else "f26b29")
				beam(body,Vector3(p.x*2,0.19,p.z*2),Vector3.UP*0.68,0.1,brown)
			warm_light(body,Vector3.UP*0.77)
		"Planter":
			box(body,Vector3.UP*0.24,Vector3(1.48,0.48,0.63),brown,true)
			box(body,Vector3.UP*0.46,Vector3(1.56,0.09,0.68),"c39159")
			for i in 7:
				var p=Vector3(i*0.19-0.57,0.75+0.14*sin(i*2),0.1*cos(i))
				beam(body,p,p-Vector3.UP*0.4,0.028,"43734d")
				facet(body,p,Vector3.ONE*0.25,["ffc156","ff9179","f8eace"][i%3])
		"Sign":
			box(body,Vector3.UP*0.77,Vector3(0.19,1.54,0.19),brown,true)
			box(body,Vector3.UP*1.26,Vector3(1.6,0.59,0.23),"b77b45")
			box(body,Vector3(0,1.26,0),Vector3(0.92,0.085,0.25),"fff0c8")
			for s in [-1,1]:
				box(body,Vector3(0.34,1.26+s*0.1,0),Vector3(0.36,0.085,0.25),"fff0c8").rotation.z=-s*0.68

func warm_light(body,p):
	var light=OmniLight3D.new()
	body.add_child(light)
	light.position=p
	light.light_color=Color("ffbd60")
	light.omni_range=5
	light.light_energy=1.5

var tree_slots=[]
var facets
func facet(parent,p,size,color):
	if facets==null:
		var mesh=SphereMesh.new()
		mesh.radial_segments=8
		mesh.rings=4
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for vtx in mesh.get_faces(): st.add_vertex(vtx)
		st.generate_normals()
		facets=st.commit()
	var n=MeshInstance3D.new()
	n.mesh=facets
	parent.add_child(n)
	n.position=p
	n.scale=size
	n.material_override=paint(color)
	return n

func triangle(st,a,b,c,tint):
	st.set_color(tint)
	for p in [a,b,c]: st.add_vertex(p)

func rings(st,centers,radii,color,segments=8,notches=false):
	var prev=[]
	for i in centers.size():
		var ring=[]
		for j in segments:
			var phase=TAU*j/segments
			var radius=radii[i]*(1.0+0.09*sin(phase*3+i))
			var v=Vector3(cos(phase)*radius,0,sin(phase)*radius)
			if notches and i==1 and j%4==0: v.y+=0.33; v*=0.8
			ring.append(centers[i]+v)
		if i>0:
			for j in segments:
				var k=(j+1)%segments
				var tint=Color(color).darkened(0.04*(j%3))
				triangle(st,prev[j],prev[k],ring[j],tint)
				triangle(st,prev[k],ring[k],ring[j],tint)
		prev=ring

func tree_mesh(variant):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bark="684128"
	rings(st,[Vector3.DOWN*0.4,Vector3.UP*0.5,Vector3(0.12,2.1,0),Vector3(-0.12,4.35,0)],[0.55,0.35,0.27,0.13],bark)
	if variant in [0,2,4]:
		for j in 5:
			var y=1.2+1.03*j
			var width=2.18-j*0.32
			var tint=["265b48","306f56","39825f","52986b","6ba873"][j]
			rings(st,[Vector3.UP*y,Vector3.UP*(y+0.1),Vector3.UP*(y+0.97),Vector3.UP*(y+2.4)],[0.12,width,width*0.55,0.001],tint,12,true)
	else:
		for j in 5:
			var dir=Vector3.RIGHT.rotated(Vector3.UP,j*2.38)
			var stem=Vector3.UP*(1.8+j*0.4)
			var end=stem+dir*(1.68-j*0.27)+Vector3.UP*(1.6+j*0.24)
			rings(st,[stem,stem+dir*1.04+Vector3.UP*0.45,end],[0.21,0.16,0.075],bark,6)
			var half=1.72 if variant==3 else 1.33
			var w=1.05 if variant==3 else 1.56
			var tint=["90ae41","b0bf50","799a34","a3b340","c0c957"][j]
			if variant==5: tint=["ba5036","db7548","c36141","d98949","eca45a"][j]
			rings(st,[end-Vector3.UP*0.9,end-Vector3.UP*0.48,end+Vector3.UP*0.42,end+Vector3.UP*half,end+Vector3.UP*(half+0.42)],[0.02,w*0.73,w,w*0.72,0.01],tint)
	st.generate_normals()
	var mesh=st.commit()
	var mat=ShaderMaterial.new()
	var shader=Shader.new()
	shader.code="""shader_type spatial;
render_mode cull_disabled;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz;
	VERTEX.x += sin(TIME*1.13+p.x*0.27+p.z)*pow(max(VERTEX.y,0.0),2.0)*0.003;
}
void fragment(){ALBEDO=COLOR.rgb;ROUGHNESS=0.93;}"""
	mat.shader=shader
	mesh.surface_set_material(0,mat)
	return mesh

func clear_plants(p,radius):
	for patch in cattails.duplicate():
		if p.distance_to(patch.position)<radius: pull_cattails(patch)
	for x in range(floori((p.x-radius)/2),floori((p.x+radius)/2)+1):
		for z in range(floori((p.z-radius)/2),floori((p.z+radius)/2)+1):
			var cell=Vector2i(x,z)
			for plant in plants.get(cell,[]).duplicate():
				var d=(plant[2]-p).abs()
				if d.x>radius or d.z>radius or d.y>1: continue
				plant[0].set_instance_transform(plant[1],Transform3D(Basis.IDENTITY,Vector3.DOWN*150))
				plants[cell].erase(plant)

func clear_cut(cell):
	for patch in cattails.duplicate():
		if earth.tile(patch.position)==cell: pull_cattails(patch)
	for plant in plants.get(cell,[]):
		plant[0].set_instance_transform(plant[1],Transform3D(Basis.IDENTITY,Vector3.DOWN*150))
	plants.erase(cell)
	for i in trees.size():
		if earth.tile(trees[i][0])!=cell: continue
		var slot=tree_slots[i]
		tree_batches[slot[0]].multimesh.set_instance_transform(slot[1],Transform3D(Basis.IDENTITY,Vector3.DOWN*150))
		trees[i][2]=tree_hits(trees[i])
		trunks[i].disabled=true
		if stumps.has(i):
			stumps[i].queue_free()
			stumps.erase(i)
	for rock in deposits.duplicate():
		if earth.tile(rock.pos)!=cell: continue
		rock.node.queue_free()
		rock.model.queue_free()
		boulders.erase(rock.pos)
		deposits.erase(rock)
	for camp in camps.duplicate():
		if earth.tile(camp.position)==cell:
			camp.queue_free()
			camps.erase(camp)

func lodge_site(p):
	for site in preload("res://supplies.gd").LODGES+STARTS:
		if p.distance_to(site)<17.5: return true
	return false

var cattails=[]

func scatter_cattails():
	var rng=RandomNumberGenerator.new()
	for i in 1000:
		var p=Vector3.ZERO
		if i<350:
			p.z=rng.randf_range(99,195)
			p.x=64+sin(p.z*.056)*8+rng.randf_range(5.7,8.2)*(-1 if rng.randf()<.5 else 1)
		else:
			var lake=LAKES[i%2]
			var radius=rng.randf_range(9,13) if rng.randf()<.38 else rng.randf_range(28,34)
			p=Vector3(lake.x,0,lake.y)+Vector3.RIGHT.rotated(Vector3.UP,rng.randf_range(0,TAU))*radius
		p.y=shore_height(p)
		if p.y<WATER-.45 or p.y>WATER+.58: continue
		if LAKES.any(func(lake): return p.distance_to(Vector3(lake.x-29,WATER,lake.y))<6.8): continue
		if cattails.any(func(c): return c.position.distance_squared_to(p)<8): continue
		var patch=Node3D.new()
		add_child(patch)
		cattails.append(patch)
		patch.position=p
		for j in rng.randi_range(3,7):
			var base=p+Vector3.RIGHT.rotated(Vector3.UP,rng.randf_range(0,TAU))*rng.randf_range(.03,.66)
			base.y=shore_height(base)
			base-=p
			var tip=base+Vector3(rng.randf_range(-.18,.18),rng.randf_range(1.2,2.36),rng.randf_range(-.18,.18))
			beam(patch,base,tip,.04,"82983f")
			facet(patch,tip,Vector3(.17,.58,.17),"814522")
			beam(patch,tip,tip+Vector3.UP*.39,.022,"ecc78b")
			facet(patch,base+Vector3.UP*.46,Vector3(.16,1.17,.1),"729339").rotation.z=rng.randf_range(-.62,.62)

func pull_cattails(patch):
	cattails.erase(patch)
	patch.queue_free()

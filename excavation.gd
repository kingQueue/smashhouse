extends Node3D

# Untouched tiles share sampled heights. Only excavated columns store air cells.
const SIZE=2
const RISE=3
const CHUNK=25
const BORDER=125
var columns={}
var chunks={}
var heights={}
var ground_material=StandardMaterial3D.new()
var water_material=StandardMaterial3D.new()
var terrain
var vertex=[]
var colors=[]
var water=[]

func initialize(w):
	terrain=w
	ground_material.vertex_color_use_as_albedo=true
	ground_material.cull_mode=BaseMaterial3D.CULL_DISABLED
	water_material.albedo_color=Color(0.12,0.56,0.65,0.65)
	water_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	water_material.cull_mode=BaseMaterial3D.CULL_DISABLED
	for x in range(-BORDER,BORDER+1):
		for z in range(-BORDER,BORDER+1):
			heights[Vector2i(x,z)]=terrain.height(x*SIZE,z*SIZE)
	for x in range(-5,5):
		for z in range(-5,5):
			rebuild(Vector2i(x,z))

func tile(p):
	return Vector2i(floori(p.x/SIZE),floori(p.z/SIZE))

func chunk(cell):
	return Vector2i(floori(float(cell.x)/CHUNK),floori(float(cell.y)/CHUNK))

func corners(c):
	var points=[]
	for offset in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.ONE,Vector2i.DOWN]:
		var i=c+offset
		points.append(Vector3(i.x*SIZE,heights.get(i,0),i.y*SIZE))
	return points

func carve(c,base):
	if c.x<=-BORDER or c.y<=-BORDER or c.x>=BORDER-1 or c.y>=BORDER-1 or base < -60: return false
	var points=corners(c)
	var lower=minf(minf(points[0].y,points[1].y),minf(points[2].y,points[3].y))
	var upper=maxf(maxf(points[0].y,points[1].y),maxf(points[2].y,points[3].y))
	if base>=upper-0.02 or lower<terrain.WATER: return false
	var cells=columns.get(c,{}).duplicate()
	for y in cells:
		if base<cells[y] and base+RISE>y: return false
	cells[base]=INF if base+RISE>=lower-0.15 else base+RISE
	columns[c]=cells
	refresh_chunks(c)
	return true

func restore(c,base):
	if not columns.has(c) or not columns[c].has(base): return false
	columns[c].erase(base)
	if columns[c].is_empty(): columns.erase(c)
	refresh_chunks(c)
	return true

func refresh_chunks(c):
	var dirty={chunk(c):true}
	for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
		dirty[chunk(c+d)]=true
	for ch in dirty: rebuild(ch)

func floor_at(p):
	var c=tile(p)
	var cells=columns.get(c,{})
	for y in cells:
		if p.y>=y-0.25 and p.y<cells[y]-0.01:
			var bottom=y
			while cells.has(bottom-RISE): bottom-=RISE
			return float(bottom)
	return terrain.shore_height(p)

func surface_at(p):
	return floor_at(Vector3(p.x,500,p.z))

func quad(a,b,c,d,color):
	vertex.append_array([a,b,d,b,c,d])
	for i in 6: colors.append(color)

func horizontal(points,y,tint,ceiling=false):
	var p=points.duplicate()
	for i in 4: p[i].y=y
	if ceiling: p.reverse()
	quad(p[0],p[1],p[2],p[3],tint)

func side(a,b,low,high):
	var a0=Vector3(a.x,minf(low,a.y),a.z)
	var a1=Vector3(a.x,minf(high,a.y),a.z)
	var b0=Vector3(b.x,minf(low,b.y),b.z)
	var b1=Vector3(b.x,minf(high,b.y),b.z)
	if a0==a1 and b0==b1: return
	quad(a0,b0,b1,a1,Color("8b5940") if low>-6 else Color("635653"))

func cavity(c,points):
	var cells=columns[c]
	var open=false
	for y in cells:
		var top=cells[y]
		if is_inf(top): open=true
		if not cells.has(y-RISE): horizontal(points,y,Color("ad7650"))
		if not is_inf(top) and not cells.has(top): horizontal(points,top,Color("614637"),true)
		for i in 4:
			var next=c+[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT][i]
			var other=columns.get(next,{})
			var starts=other.keys()
			starts.sort()
			var low=y
			for start in starts:
				if start>=top: break
				if start>low: side(points[i],points[(i+1)%4],low,start)
				low=maxf(low,other[start])
			if top>low: side(points[i],points[(i+1)%4],low,top)
	return open

func mesh_from(verts,tints):
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=PackedVector3Array(verts)
	if tints.size()>0: data[Mesh.ARRAY_COLOR]=PackedColorArray(tints)
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var st=SurfaceTool.new()
	st.create_from(mesh,0)
	st.generate_normals()
	return st.commit()

func rebuild(id):
	vertex.clear()
	colors.clear()
	water.clear()
	for x in CHUNK:
		for z in CHUNK:
			var c=id*CHUNK+Vector2i(x,z)
			var p=corners(c)
			if columns.has(c) and cavity(c,p): continue
			var v=p[0]
			var tint=Color("617f4d").lerp(Color("416848"),clampf(0.5+terrain.noise.get_noise_2d(v.x*4,v.z*4),0,1))
			if v.y < -0.1: tint=Color("c3ab76")
			if v.y>17: tint=Color("65716a")
			if v.y>49: tint=Color("e5e8dc")
			quad(p[0],p[1],p[2],p[3],tint)
			if minf(minf(p[0].y,p[1].y),minf(p[2].y,p[3].y))<terrain.WATER:
				for k in [0,1,3,1,2,3]: water.append(Vector3(p[k].x,terrain.WATER,p[k].z))
	if not chunks.has(id):
		var body=StaticBody3D.new()
		body.collision_layer=3
		add_child(body)
		var model=MeshInstance3D.new()
		body.add_child(model)
		model.material_override=ground_material
		var col=CollisionShape3D.new()
		body.add_child(col)
		chunks[id]=[model,col]
		if water.size():
			var lake=MeshInstance3D.new()
			body.add_child(lake)
			lake.mesh=mesh_from(water,[])
			lake.material_override=water_material
	var model=chunks[id][0]
	model.mesh=mesh_from(vertex,colors)
	var shape=model.mesh.create_trimesh_shape()
	shape.backface_collision=true
	chunks[id][1].shape=shape

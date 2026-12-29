extends RefCounted

# A new prize is marked each dusk. Older prizes remain ordinary, bankable loot.
const NAME="Moon acorn"
const VALUE=1000
var site=Vector3.ZERO
var preview=false
var prize=null
var marker=null
var cycle=0
var bearer=-1
var last_claim=""
var banked_by=-1

func safe_spot(g,p):
	p.y=g.world.shore_height(p)
	if g.near_home(p,19) or p.y<0 or g.world.earth.columns.has(g.world.earth.tile(p)): return false
	for d in g.drops:
		if d.pos.distance_squared_to(p)<36: return false
	var query=PhysicsShapeQueryParameters3D.new()
	query.shape=SphereShape3D.new()
	query.shape.radius=1.35
	query.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*1.4)
	query.collision_mask=5
	return g.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func announce(g):
	preview=true
	last_claim=""
	cycle+=1
	for j in 80:
		var target=Vector3.BACK.rotated(Vector3.UP,cycle*2.4+j*.51)*(26+j%6*3)
		if safe_spot(g,target):
			site=target
			return
	site=Vector3.ZERO

func spawn(g):
	if not preview: announce(g)
	preview=false
	prize={"title":NAME,"value":VALUE}
	bearer=-1
	banked_by=-1
	g.drop(site,prize)


func mark(g,d):
	marker=d.node
	site=d.pos
	bearer=-1
	var ray=g.world.beam(marker,Vector3.UP*1.42,Vector3.UP*10,.067,"79ebff")
	ray.set_meta("beacon",true)
	ray.material_override=ray.material_override.duplicate()
	ray.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in 3:
		var dot=g.world.facet(marker,Vector3(.47*cos(i*2),1.65+.17*i,.47*sin(i*2)),Vector3.ONE*.14,"fff4aa")
		dot.set_meta("beacon",true)
		dot.material_override=ray.material_override

func collect(a,item):
	if is_same(item,prize):
		marker=null
		bearer=a.id
		last_claim=a.title+" took the moon acorn"

func bank(a):
	if bearer==a.id:
		last_claim=a.title+" banked $1,000"
		banked_by=a.id
		bearer=-1
		prize=null

func dawn(g):
	if is_instance_valid(marker):
		# Retire the beacon without removing the treasure.
		for child in marker.get_children():
			if child.has_meta("beacon"): child.queue_free()
	prize=null
	marker=null
	bearer=-1
	last_claim=""
	# Two fresh routes per competitor, with the same value at each starting hollow.
	for a in g.rules.players:
		for index in 2:
			for j in 28:
				var offset=Vector3.BACK.rotated(Vector3.UP,cycle*1.61+index*PI+j*2.4)*(30+index*19+j%6)
				var p=g.start_points[a.id]+offset
				p.y=g.world.shore_height(p)
				if not safe_spot(g,p): continue
				if g.drops.any(func(d):return d.item.value>0 and d.pos.distance_squared_to(p)<324): continue
				g.drop(p,g.treasure([4,5][index]))
				break

static func model(w,n):
	var shell=w.facet(n,Vector3.UP*.79,Vector3(.91,1.2,.91),"7ff0ff")
	shell.material_override=shell.material_override.duplicate()
	shell.material_override.emission_enabled=true
	shell.material_override.emission=Color(.15,.8,1.15)
	w.facet(n,Vector3.UP*1.13,Vector3(1.12,.57,1.12),"d69232")
	for i in 12:
		var a=i*TAU/12
		w.facet(n,Vector3(.45*sin(a),1.04,.45*cos(a)),Vector3(.22,.24,.22),"ffce56")
	w.beam(n,Vector3.UP*1.2,Vector3(.19,1.6,0),.09,"8b542c")
	w.facet(n,Vector3(-.1,1.49,0),Vector3(.52,.19,.26),"8bb738").rotation.z=-.52
	var light=OmniLight3D.new()
	n.add_child(light)
	light.position=Vector3.UP*.95
	light.light_color=Color("71eaff")
	light.light_energy=1.32
	light.omni_range=4.1

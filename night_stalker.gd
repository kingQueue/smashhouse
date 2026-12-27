extends RefCounted

const SPEED=4.6
const RANGE=22.0
var body
var model
var music
var danger=false
var blend=0.0
var rest=0.0
var route=[]
var plan_in=0.0
var stride=0.0
var legs=[]
var evade=0.0

func setup(g):
	music=AudioStreamPlayer.new()
	g.add_child(music)
	music.stream=AudioStreamOggVorbis.load_from_file("res://art/chase.ogg")
	music.stream.loop=true
	music.volume_db=-70

func sheltered(g,p):
	for h in g.rules.homes:
		var d=p-h.pos
		if d.y<-.35 or d.y>6.32: continue
		if h.get("hollow",false):
			if g.Hollow.inside(h,p): return true
		elif Vector2(d.x,d.z).length()<3.17: return true
	return false

func spawn(g):
	var w=g.world
	body=CharacterBody3D.new()
	body.name="Bramble"
	body.collision_layer=0
	body.collision_mask=5
	body.floor_snap_length=.6
	w.add_child(body)
	var shape=CollisionShape3D.new()
	body.add_child(shape)
	shape.shape=CapsuleShape3D.new()
	shape.shape.height=2.56
	shape.shape.radius=.41
	shape.position.y=1.28
	for j in 32:
		var p=g.me.body.position+Vector3.BACK.rotated(Vector3.UP,j*2.4)*29
		if maxf(absf(p.x),absf(p.z))>230 or w.shore_height(p)<0 or g.near_home(p,8)!=null: continue
		body.position=Vector3(p.x,w.shore_height(p)+.18,p.z)
		break
	model=Node3D.new()
	body.add_child(model)
	w.facet(model,Vector3(0,1.81,0),Vector3(.98,1.66,1.21),"13141e").rotation.x=-.66
	w.facet(model,Vector3(0,2.56,-.68),Vector3(.69,.87,.92),"302c34")
	w.facet(model,Vector3(0,2.31,-1.01),Vector3(.43,.57,.58),"24242a")
	for s in [-1,1]:
		w.facet(model,Vector3(s*.198,2.556,-1.036),Vector3(.11,.07,.13),"d8b47b")
		var antler=Vector3(s*.18,2.8,-.59)
		for j in 3:
			var tip=antler+Vector3(.25*s,.33,.16)
			w.beam(model,antler,tip,.109-j*.024,"302a26")
			w.beam(model,antler,antler+Vector3(-.04*s,.42,-.09),.064,"42342e").mesh.top_radius=.005
			antler=tip
		for z in [-1,1]:
			var limb=Node3D.new()
			model.add_child(limb)
			limb.position=Vector3(.39*s,1.6,z*.43)
			legs.append(limb)
			var knee=Vector3(s*.31,-.76,z*.32)
			w.beam(limb,Vector3.ZERO,knee,.17,"161420")
			w.beam(limb,knee,Vector3(.17*s,-1.65,-.17),.103,"181725")
			for j in 5: w.facet(model,Vector3(s*.381,2.06-j*.12,-.5+j*.21),Vector3(.35,1.36-j*.11,.35),"171621").rotation.x=-.33

func tick(g,dt):
	if not g.rules.night():
		if body:
			body.queue_free()
			body=null
			legs.clear()
			route.clear()
			plan_in=0
			rest=0
			danger=false
			blend=0
			music.stop()
		return
	if not body: spawn(g)
	var p=body.position
	var dist=p.distance_to(g.me.body.position)
	var safe=sheltered(g,g.me.body.position)
	danger=not safe and g.me.down<=0 and dist<(25 if danger else RANGE)
	var old=blend
	blend=move_toward(blend,1.0 if danger else 0.0,dt*(2.7 if danger else .85))
	if danger and not music.playing and DisplayServer.get_name()!="headless": music.play()
	if old>0 or blend>0:
		music.volume_db=linear_to_db(maxf(.0001,blend)) - 10
		g.supplies.music[1].volume_db=-16-34*blend
		if blend<=0: music.stop()
	rest=maxf(0,rest-dt)
	plan_in-=dt
	if plan_in<=0:
		plan_in=.67
		route.clear()
		var victim=null
		var nearest=INF
		for a in g.rules.players:
			if a.down>0 or sheltered(g,a.body.position): continue
			var d=p.distance_to(a.body.position)
			if d<nearest:
				nearest=d
				victim=a
		if victim:
			var target=victim.body.position
			var start=g.cell(p)
			var end=g.cell(target)
			if g.nav_dirty: g.update_grid()
			if nearest>4 and g.nav.is_in_boundsv(start) and g.nav.is_in_boundsv(end):
				for tile in g.nav.get_id_path(start,end,true):
					route.append(Vector3(tile.x,0,tile.y))
			route.append(target)
	while route and g.flat_dist(p,route[0])<.55: route.pop_front()
	var dir=Vector3.ZERO
	if route and rest<=0:
		dir=route[0]-p
		dir.y=0
		dir=dir.normalized()
		if sheltered(g,p+dir*.56): dir=dir.rotated(Vector3.UP,PI*.5)
		if body.is_on_wall(): evade=.37
		if evade>0: dir=dir.rotated(Vector3.UP,1.2)
		evade-=dt
		model.rotation.y=lerp_angle(model.rotation.y,atan2(-dir.x,-dir.z),dt*7)
		stride+=dt*8
	body.velocity.x=dir.x*SPEED
	body.velocity.z=dir.z*SPEED
	body.velocity.y=2 if g.world.submerged(p) else body.velocity.y-16*dt
	body.move_and_slide()
	if sheltered(g,body.position): body.position=p
	for j in 4: legs[j].rotation.x=sin(stride+PI*(1 if j in [0,3] else 0))*.43
	for a in g.rules.players:
		if rest>0 or a.down>0 or a.shield>0 or sheltered(g,a.body.position): continue
		if body.position.distance_to(a.body.position)>1.56: continue
		var ray=PhysicsRayQueryParameters3D.create(body.position+Vector3.UP,a.body.position+Vector3.UP,1,[a.body.get_rid()])
		if g.get_world_3d().direct_space_state.intersect_ray(ray): continue
		g.hurt(a,a.body.position-body.position,1)
		rest=1.45
		if a==g.me: g.say("Run! Get inside a hollow.")

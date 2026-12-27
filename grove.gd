extends RefCounted

const SITES=[Vector3(-38,0,93),Vector3(33,0,-88),Vector3(-82,0,-50),Vector3(96,0,49),Vector3(-32,0,-20),Vector3(20,0,31),Vector3(13,0,-43),Vector3(-65,0,43)]
const NAMES={"Dune buggy":"Oak kart","dune buggy":"oak kart","buggy":"kart","Cannon":"Acorn cannon","Guard tower":"Nest tower","Display":"Hoard chest","Timber":"Twigs","Metal":"Resin","Stone":"Pebbles","Shells":"Seeds","Rocket launcher":"Mushroom launcher","Shotgun":"Seed shotgun","Sword":"Thorn sword","Lockpick set":"Briar picks","Torch":"Firefly torch","skiff":"leaf boat","cabin":"hollow","Cabin":"Hollow","Turret":"Seed turret","Hands":"Paws","Floodlight":"Glowcap","Light post":"Firefly post"}
var elders=[]
var storm=0.0
var wind=0.0
var rain
var falling=[]
var birds
var sing=1.0

static func words(s):
	for key in NAMES: s=s.replace(key,NAMES[key])
	return s

static func crown(w,node,style):
	w.beam(node,Vector3.UP*3.91,Vector3.UP*13,2.13,"65402b")
	for i in 7:
		var d=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/7)
		var p=Vector3.UP*(10.5+i%3*1.8)+d*4.5
		w.beam(node,Vector3.UP*6.3,p,.85,"78492a")
		w.facet(node,p,Vector3(8,6.8,8),["668522","bf5927","517732","43754c","809729"][(style+i%2)%5])
	w.facet(node,Vector3.UP*15,Vector3(11,9,11),"87a235" if style!=1 else "df8734")

static func bark(w,node):
	for side in [-1,1]:
		for j in 4:
			var p=Vector3(side*(1.41+.48*j),0,.08)
			w.beam(node,p-Vector3.UP*.17,p+Vector3.UP*3.2,.365,["78482b","8a532b","673c27","754122"][j])
			w.beam(node,p+Vector3.UP*1.3,p+Vector3.BACK*(.56+j*.15),.28,"714029")
			w.facet(node,p+Vector3.UP*3,Vector3(1.3,.59,1.41),"749535" if j%2 else "91a33c")

static func access(w,node,rope):
	if rope:
		w.beam(node,Vector3.ZERO,Vector3.UP*6.17,.058,"eee4c8")
		for j in 13: w.facet(node,Vector3.UP*j*.49,Vector3.ONE*.21,"d5b989")
	else:
		for side in [-.49,.49]: w.beam(node,Vector3(side,0,0),Vector3(side,6.4,0),.079,"754320")
		for j in 15: w.beam(node,Vector3(-.61,.24+j*.4,0),Vector3(.61,.22+j*.4,0),.067,"c28a49")

func populate(g):
	var w=g.world
	for i in SITES.size():
		var p=SITES[i]
		var tree=StaticBody3D.new()
		w.add_child(tree)
		tree.position=p
		elders.append(tree)
		w.clear_plants(p,3.5)
		w.box(tree,Vector3.UP*4,Vector3(5.9,8,5.9),"653b23",true)
		for j in 4:
			var n=Node3D.new()
			tree.add_child(n)
			n.rotation.y=j*PI/2
			for k in 10:
				var a=Vector3(k*.63-2.85,-.26,3)
				w.beam(n,a,a+Vector3.UP*8,.46,"764523" if k%2 else "814e2d")
		crown(w,tree,i%5)
		w.box(tree,Vector3(0,5.82,3.9),Vector3(5,.33,2.4),"9a5931",true)
		g.drop(p+Vector3(0,6,4),g.treasure(5))
		g.drop(p+Vector3(0,0,5),g.supplies.item(g.supplies.EXTRA[6+i%5]))
	for j in 40:
		var center=g.drops[j].pos
		var at=center+Vector3(2.4,0,2.4)
		at.y=w.shore_height(at)
		if at.y>=0: g.drop(at,{"title":g.MATERIAL_NAMES[4+j%5],"count":4,"value":0})
	for j in 5: g.drop(Vector3(-27+2*j,0,89),g.supplies.item(g.supplies.EXTRA[6+j]))
	var c=w.earth.tile(g.cave)
	for x in range(-4,1):
		for z in range(-1,2):
			w.earth.carve(c+Vector2i(x,z),-6)
			if x==0:
				w.earth.carve(c+Vector2i(x,z),-3)
				w.clear_cut(c+Vector2i(x,z))
	var bottom=Vector3(c.x*2+1,-6,c.y*2+1)
	var support={"pos":bottom,"owner":-1,"style":0,"display":null,"door":null,"stash":[]}
	g.part(support,"Silk rope",bottom,3)
	for i in 8:
		var p=bottom+Vector3(-1-i,-.01,2.44 if i%2 else -2.44)
		w.facet(w,p,Vector3(.91,2.65,.94),"39eedc" if i%2 else "b293ff").rotation.z=.32
		if i%3==0:
			var light=OmniLight3D.new()
			w.add_child(light)
			light.position=p+Vector3.UP*1.47
			light.light_color=Color("48fee9" if i%2 else "bd6aff")
			light.light_energy=2.4
			light.omni_range=5
	g.drop(bottom+Vector3.LEFT*7,g.treasure(1))
	birds=AudioStreamPlayer.new()
	g.add_child(birds)
	birds.stream=chirp()
	birds.volume_db=-24

func near_tree(g):
	for n in elders:
		if n.position.distance_to(g.me.body.position)<4.8: return n
	return null

func hollow(g,n):
	if n not in elders: return
	if g.near_home(n.position,7)!=null: g.say("An existing hollow is too close"); return
	for h in g.rules.homes:
		if h.owner>0 and g.flat_dist(n.position,h.pos)<17: g.say("Too close to a rival hollow"); return
	var p=n.position
	elders.erase(n)
	n.queue_free()
	g.owns_new=true
	g.cabin(p,0)
	g.owns_new=false
	for d in g.drops:
		if d.pos.distance_to(p+Vector3(0,6,4))<.1:
			d.pos=p+Vector3(-1.5,.2,1)
			d.node.position=d.pos
	g.me.body.position=p+Vector3(0,.2,5)
	g.say("Elder oak hollowed! Stash treasure in the chest.")

func climb(g,b):
	var a=g.me
	var down=a.body.position.y>b.pos.y+3
	var top=b.pos+Vector3.UP*6.2
	var feet=b.pos+Vector3.UP*.15
	var forward= -b.node.global_basis.z
	var landing=top
	if not down:
		var ray=PhysicsRayQueryParameters3D.create(top+forward*1.45+Vector3.UP*.5,top+forward*1.45-Vector3.UP*.61,1,[a.body.get_rid()])
		var hit=g.get_world_3d().direct_space_state.intersect_ray(ray)
		if hit: landing=hit.position+Vector3.UP*.15
		else:
			g.say("Aim the ladder or rope toward a ledge")
			return
	var query=PhysicsRayQueryParameters3D.create(feet,top+Vector3.UP*1.65,1,[a.body.get_rid()])
	if g.get_world_3d().direct_space_state.intersect_ray(query) or a.body.test_move(Transform3D(Basis.IDENTITY,feet if down else landing),Vector3.UP*.05,null,.02,true):
		g.say("Leave a clear route above the climb")
		return
	a.body.position=feet if down else landing
	a.body.velocity=Vector3.ZERO

static func chirp():
	var clip=AudioStreamWAV.new()
	clip.mix_rate=22050
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	var data=PackedByteArray()
	data.resize(9600)
	for j in 4800:
		var t=(j%2400)/2400.0
		data.encode_s16(j*2,int(10200*sin(TAU*(124*t+52*t*t+j/2400*32*t))*pow(sin(PI*t),2)))
	clip.data=data
	return clip

func event(g,index):
	var w=g.world
	match index:
		0:
			for a in g.rules.players:
				for i in 7:
					var p=a.body.position+Vector3(randf_range(-5,5),14+i*2,randf_range(-5,5))
					if i==0: p=a.body.position+Vector3.UP*14
					var n=Node3D.new()
					w.add_child(n)
					n.position=p
					if i%2:
						w.beam(n,Vector3.LEFT*1.6,Vector3.RIGHT*1.6,.28,"774322")
						w.beam(n,Vector3.ZERO,Vector3(.7,.8,0),.14,"774322")
					else:
						w.facet(n,Vector3.ZERO,Vector3.ONE*1.14,"bf722a")
						w.facet(n,Vector3.UP*.36,Vector3(1.18,.58,1.18),"65361e")
					falling.append(n)
			g.say("Look out! Falling acorns and branches",5)
		1:
			wind=22
			g.say("High winds! Shelter in a hollow",5)
		2:
			storm=35
			rain=CPUParticles3D.new()
			w.add_child(rain)
			rain.amount=850
			rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
			rain.emission_box_extents=Vector3(12,1,12)
			rain.gravity=Vector3(2,-34,0)
			rain.mesh=BoxMesh.new()
			rain.mesh.size=Vector3(.018,.47,.018)
			rain.mesh.material=w.paint("9ac5d4")
			g.say("Rainstorm! The lakes are rising",5)
		3:
			for i in 4: g.drop(g.cave+Vector3(-2-i,-6.0,0),g.treasure())
			g.say("Moonstones bloom beneath the western arch",5)

func tick(g,dt):
	var w=g.world
	sing-=dt
	if sing<0 and not g.rules.night():
		sing=randf_range(4,12)
		birds.pitch_scale=randf_range(1.32,2.13)
		if DisplayServer.get_name()!="headless": birds.play()
	if storm>0:
		storm=maxf(0,storm-dt)
		rain.position=g.me.body.position+Vector3.UP*9
		w.flood=1.63*minf(1,minf(storm,35-storm)/6)
		for chunk in w.earth.chunks.values():
			if chunk[0].get_parent().get_child_count()>2:
				chunk[0].get_parent().get_child(2).position.y=w.flood
		for boat in w.boats: boat.position.y=w.WATER+w.flood
		if storm<=0: rain.queue_free()
	if wind>0:
		wind-=dt
		for a in g.rules.players:
			if a.down<=0 and a.body.position.y>=0 and g.near_home(a.body.position,4)==null:
				a.push+=Vector3(26,0,9*sin(g.elapsed))*dt
				a.push=a.push.limit_length(5)
	for n in falling.duplicate():
		var p=n.position
		n.position.y-=dt*10
		n.rotation.z+=dt*2
		var hit=g.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p,n.position))
		for a in g.rules.players:
			if (a.body.position+Vector3.UP).distance_to(n.position)<1.24: g.hurt(a,Vector3.RIGHT)
		if hit or n.position.y< -10:
			n.queue_free()
			falling.erase(n)

func tumble(g,a):
	var body=RigidBody3D.new()
	g.world.add_child(body)
	body.position=a.body.position+Vector3.UP
	body.collision_layer=0
	body.collision_mask=1
	body.add_collision_exception_with(a.body)
	var shape=CollisionShape3D.new()
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=.51
	shape.shape.height=1.84
	body.add_child(shape)
	a.model.reparent(body)
	body.linear_velocity=a.push*.6+Vector3.UP*4
	body.angular_velocity=Vector3(5,2,-6)
	a.doll=body

func recover(a):
	a.model.reparent(a.body,false)
	a.model.position=Vector3.ZERO
	a.model.rotation=Vector3.ZERO
	a.doll.queue_free()
	a.erase("doll")

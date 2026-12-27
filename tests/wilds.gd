extends SceneTree
func _initialize(): run.call_deferred()

func ram(g,car,pos):
	g.driving=car
	car.node.position=pos+Vector3.BACK*5
	car.pos=car.node.position
	g.me.body.position=car.pos+Vector3.UP*.77
	g.crash_time=0
	car.speed=13
	for i in 2: await physics_frame
	for i in 36:
		g.Gear.drive(g,1.0/60,Vector3.FORWARD)
		await physics_frame
		if g.crash_time>0: break
	print("Ram at ",pos," stopped ",car.pos)
	assert(g.crash_time>0)

func run():
	seed(210)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start(3)
	g.set_physics_process(false)
	await physics_frame
	var w=g.world
	var a=g.me
	var foe=g.rules.players[1]
	var h=g.rules.homes[0]
	for point in g.start_points:
		for other in g.start_points:
			if other!=point: assert(point.distance_to(other)>120)
		assert(w.shore_height(point)==0)
	assert(w.tree_hits([null,0.55])==2 and w.tree_hits([null,1.55])==5)
	assert(w.rock_hits(Vector3.ONE*1.2)==2 and w.rock_hits(Vector3.ONE*4)==5)
	var rolls={}
	for i in 20:
		g.yield_material(a,Vector3.ZERO,"Stone",5)
		var stack=g.supply(a,"Stone")
		assert(stack.count in range(12,16))
		rolls[stack.count]=true
		a.bag.clear()
	assert(rolls.size()>1)
	foe.bag.append(g.treasure(2))
	g.hurt(foe,Vector3.LEFT,3)
	var loot=g.drops.back()
	g.pickup(a,loot)
	assert(loot in g.drops and a.bag.is_empty())
	h.stash.append(g.treasure(3))
	g.destroy(h.display)
	var spill=g.drops.back()
	g.pickup(g.rules.players[2],spill)
	assert(spill in g.drops)
	g.rules.left=450
	g.pickup(a,loot)
	g.pickup(g.rules.players[2],spill)
	assert(a.bag.size()==1 and spill not in g.drops)
	g.sneak=true
	g.camera_update()
	assert(g.bush.visible and not a.model.visible)
	g.sneak=false
	g.camera_update()
	assert(not g.bush.visible and a.model.visible)
	var c=Vector2i(0,0)
	assert(g.excavate(c,-6))
	a.body.position=Vector3(1,-5.98,1)
	g.select_slot(2)
	var e=InputEventMouseMotion.new()
	e.relative=Vector2(0,-900)
	g._input(e)
	assert(g.pitch>1.5)
	await physics_frame
	await physics_frame
	g.use_tool()
	print("Overhead cut ",w.earth.columns[c])
	assert(w.earth.surface_at(Vector3.ONE)==-6)
	g.harvest("Clay",3)
	g.select_slot(6+a.bag.find(g.supply(a,"Clay")))
	e.relative=Vector2(0,1500)
	g._input(e)
	for i in 2:
		await physics_frame
		await physics_frame
		a.cool=0
		g.use_tool()
		print("Fill ",i," ",a.body.position," ",g.notice)
		assert(a.body.position.y>-3.0+3*i)
	assert(not w.earth.columns.has(c))
	var gun=g.part(h,"Cannon",Vector3(9,0,6),0)
	a.body.position=Vector3(9,0,-5)
	a.body.velocity=Vector3.ZERO
	for kind in ["Wall","Dune buggy"]:
		var target=g.part(h,kind,Vector3(9,0,0),0)
		await physics_frame
		await physics_frame
		gun.ammo=1
		g.fire(gun,a)
		for i in 23: g.advance_shots(1.0/60)
		print("Cannon vs ",kind," destroyed ",target not in g.pieces)
		if kind=="Dune buggy":
			assert(target.hp==2)
			g.destroy(target)
		else: assert(target not in g.pieces)
	var car=g.part(h,"Dune buggy",Vector3.ZERO,0)
	a.body.add_collision_exception_with(car.node)
	await ram(g,car,w.trees[0][0])
	assert(w.trees[0][2]>0)
	w.stone(Vector3(-6,.25,0),Vector3(2.6,2,2.6))
	var rock=w.deposits.back()
	await ram(g,car,Vector3(-6,0,0))
	assert(rock.hp<w.rock_hits(rock.size))
	var deer=w.wildlife.filter(func(an):return an.kind==2).front()
	deer.node.position=Vector3(-2,0,0)
	await ram(g,car,deer.node.position)
	assert(deer.hp<4)
	print("WILDS PASS")
	quit()

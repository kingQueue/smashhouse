extends SceneTree

func _initialize(): run.call_deferred()

func run():
	seed(317)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start(1)
	g.set_physics_process(false)
	await physics_frame
	await physics_frame
	var h=g.rules.homes[0]
	var a=g.me
	for cue in g.fx.CUES:
		assert(g.fx.samples[cue].get_length()>.09)
	for title in g.supplies.EXTRA:
		if title not in ["Shells","Sunken crown"]: assert(g.fx.WEAPONS[title] in g.fx.samples)
	for tab in 7:
		g.tab=tab
		for id in g.catalog_items(): assert(id in [4,5,6,9,12,14,15,16,20,22,24,25,26,27,28,29,30,31,32,33,34,35,36,37])
	for i in 32:
		a.body.position=g.world.trees[i][0]
		g.damage_tree(i,1,a)
		g.collect_nearby(a)
	assert(g.supply(a,"Metal").count>=32 and g.supply(a,"Pinecone").count>0)
	var gun=g.part(h,"Cannon",Vector3(-8,0,5),0)
	g.fire(gun,a)
	assert(g.shots.is_empty())
	g.harvest("Pinecone",3)
	var amount=g.supply(a,"Pinecone").count
	g.reload_launcher(gun)
	assert(gun.ammo==3 and g.supply(a,"Pinecone").count==amount-3)
	var car=g.part(h,"Dune buggy",Vector3(9,0,0),0)
	var stump=g.part(h,"Turret",Vector3(9,0,6),0)
	a.body.position=Vector3(9,0,-5)
	await physics_frame
	await physics_frame
	g.fire(stump,a)
	for i in 24: g.advance_shots(1.0/60)
	assert(car.hp==2 and not car.plates[0].visible)
	g.harvest("Timber",2)
	var wood=g.supply(a).count
	g.repair(car)
	assert(car.hp==3 and car.plates[0].visible and (g.supply(a)==null or g.supply(a).count==wood-2))
	for i in 3: g.damage_kart(car)
	assert(car not in g.pieces)
	var beast=g.stalker
	beast.tick(g,.02)
	assert(not beast.body)
	g.rules.left=410
	g.world.light(true)
	beast.tick(g,.02)
	assert(beast.body.collision_layer==0 and g.world.moon.visible)
	beast.body.position=a.body.position+Vector3.BACK*6
	beast.tick(g,.02)
	assert(beast.danger and beast.blend>0)
	a.body.position=h.pos+Vector3.UP*.15
	beast.body.position=h.pos+Vector3.BACK*(g.Hollow.R+1.1)
	for i in 90: beast.tick(g,.02)
	assert(not beast.danger and beast.blend==0 and not beast.sheltered(g,beast.body.position))
	assert(beast.sheltered(g,h.pos+Vector3.UP*3.5))
	print("AFTERDARK PASS")
	quit()

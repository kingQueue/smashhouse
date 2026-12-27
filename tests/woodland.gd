extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	seed(317)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	for i in 7:
		g.dress(0,1)
		g.dress(1,1)
		g.dress(3,1)
		g.Critters.pose(g.mascot,1,1)
		assert(g.mascot.get_node("armL").position.z<-.6)
	g.start(3)
	g.set_physics_process(false)
	await physics_frame
	await physics_frame
	var a=g.me
	assert(a.look==g.outfit and g.rules.left==900)
	assert(g.grove.elders.size()==8)
	var oak=g.grove.elders[0]
	var base=oak.position
	var ladder=g.part(g.rules.homes[0],"Ladder",base+Vector3.BACK*6,0)
	a.body.position=ladder.pos
	g.interact()
	assert(a.body.position.y>6)
	g.interact()
	assert(a.body.position.y<.3)
	# A ladder takes priority when both prompts are in reach.
	a.body.position=base+Vector3.BACK*4
	g.closest_action()
	assert(g.action.get("access")==ladder)
	a.body.position=base+Vector3.RIGHT*4
	g.interact()
	assert(g.grove.elders.size()==7 and g.rules.homes.back().owner==0)
	var rope=g.pieces.filter(func(b):return b.kind=="Silk rope")[0]
	a.body.position=rope.pos+Vector3.UP*6
	g.interact()
	print("Cave ",g.prompt," ",g.notice," ",a.body.position)
	assert(a.body.position.y< -5)
	g.interact()
	assert(a.body.position.y>0)
	a.body.position=Vector3.ZERO
	# Let the newly hollowed tree register at its final transform before clearance checks.
	await physics_frame
	await physics_frame
	g.state="build"
	g.tab=1
	for id in g.catalog_items():
		g.selection=id
		var name=g.resource_for(id)
		g.harvest(name,10)
		g.cursor=Vector3(9,0,(id-27)*3) if id!=25 else Vector3(-8,0,0)
		g.snap_build()
		assert(g.can_place())
		g.place()
		assert(g.supply(a,name).count<10)
	g.state="play"
	a.bag.clear()
	g.pitch=0
	var rival=g.rules.players[1]
	rival.body.position=Vector3(0,0,-4)
	await physics_frame
	await physics_frame
	for title in ["Slingshot","Thorn bow","Web sling","Stink pod","Pinecone"]:
		rival.hp=3
		rival.shield=0
		a.bag.clear()
		a.bag.append(g.supplies.item(title))
		g.select_slot(6)
		a.cool=0
		g.use_tool()
		if title=="Thorn bow":
			assert(g.drawing and g.shots.is_empty())
			g.ForestGear.animate(g,.5)
			assert(g.bow_model.get_node("Arrow").position.z>.5)
			g.ForestGear.animate(g,.5)
			var release=InputEventMouseButton.new()
			release.button_index=1
			release.pressed=false
			g._input(release)
			assert(not g.drawing and is_equal_approx(g.shots[0].v.length(),45))
		assert(g.shots.size()==1)
		for i in 100: g.advance_shots(1.0/60)
		assert(g.shots.is_empty())
		if title=="Web sling": assert(rival.web>0)
		if title=="Thorn bow": assert(rival.hp==1)
	g.event(2)
	g.grove.tick(g,7)
	assert(g.world.flood>1)
	g.grove.tick(g,30)
	assert(g.world.flood==0)
	a.shield=0
	g.hurt(a,Vector3.RIGHT,3)
	assert(a.has("doll"))
	g.respawn(a)
	a.down=0
	g.movement(a,.016)
	assert(a.model.get_parent()==a.body)
	print("WOODLAND PASS")
	quit()

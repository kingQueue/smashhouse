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
	var p=g.me.body
	var bot=g.rules.players[1]
	var chest=g.pieces.filter(func(b):return b.kind=="Material chest" and b.home.owner==0).front()
	p.position=chest.pos+Vector3.LEFT
	g.harvest("Timber",125)
	g.interact()
	assert(g.state=="materials")
	g.hud.storage_click(g.hud.storage_button(0,false).get_center(),false)
	assert(g.supply(g.me)==null and chest.stock.Timber==125 and g.rules.score(0)==0)
	g.transfer_material(0,true,true)
	assert(g.supply(g.me).count==1)
	g.transfer_material(0,true,false)
	g.close_catalog()
	for i in 10:
		g.rules.left=900-i*90
		assert(g.rules.night()==(i%2==1) and g.rules.phase_left()==90)
	g.rules.left=810
	g.stalker.tick(g,.01)
	g.rules.left=720
	g.stalker.tick(g,.01)
	assert(g.stalker.body==null)
	g.tab=6
	g.state="build"
	g.selection=34
	var seen=[]
	for i in 5:
		g.next_design()
		assert(g.design not in seen)
		seen.append(g.design)
	for floor_id in 2:
		for i in 4:
			var dir=Vector3.BACK.rotated(Vector3.UP,i*PI/2)
			p.position=h.pos+dir*4.65+Vector3.UP*(.13+floor_id*g.Hollow.LOFT)
			g.yaw=PI+i*PI/2
			if i==2 and floor_id==1: g.design=0
			g.snap_build()
			print("Socket ",floor_id," ",i," ",g.cursor," ",g.can_place()," ",g.design)
			assert(g.can_place())
			g.place()
			await physics_frame
			await physics_frame
	assert(h.branches.size()==8 and h.door.locked)
	var first=h.branches[6]
	var size=first.get_meta("size")
	p.position=first.to_global(Vector3(0,.1,size.y*.5))
	g.yaw=0
	g.design=0
	g.snap_build()
	print("Chain ",g.can_place())
	assert(g.can_place())
	g.place()
	await physics_frame
	await physics_frame
	var second=h.branches.back()
	assert(second!=first)
	for i in 62:
		p.velocity=Vector3(0,-1,-5)
		p.move_and_slide()
		await physics_frame
	assert(g.Hollow.branch_at(h,p.position)==second)
	g.event(2)
	g.grove.tick(g,.1)
	assert(not g.grove.rain.visible)
	p.position=Vector3(0,.1,8)
	g.camera_update()
	g.grove.tick(g,.1)
	assert(g.grove.rain.visible)
	g.grove.tick(g,36)
	var t=g.part(h,"Turret",Vector3(8,0,8),0)
	var wall=g.part(h,"Wall",Vector3(8,0,4),0)
	bot.body.position=Vector3(8,.12,1)
	await physics_frame
	await physics_frame
	g.defenses(.01)
	assert(g.shots.is_empty() and not t.has("reload"))
	g.destroy(wall)
	await physics_frame
	await physics_frame
	g.defenses(.01)
	assert(g.shots.size()==1)
	assert(g.excavate(Vector2i.ZERO,-3))
	bot.body.position=Vector3(1,-2.88,1)
	bot.body.velocity=Vector3.ZERO
	bot.path=[Vector2i(6,1)]
	bot.brain=10
	await physics_frame
	await physics_frame
	for i in 108:
		g.movement(bot,1.0/60)
		await physics_frame
	print("Ditch exit ",bot.body.position)
	assert(bot.body.position.x>2.5 and bot.body.position.y>-.1)
	print("CANOPY PASS")
	quit()

extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	seed(55)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start(1)
	await physics_frame
	var h=g.rules.homes[0]
	var rival=g.rules.homes[1]
	var p=g.me
	p.body.position=h.pos+Vector3.BACK*1.6
	p.bag.append(g.treasure(3))
	g.interact()
	assert(g.rules.score(0)==700)
	p.body.position=rival.door.pos+Vector3.BACK*.7
	g.interact()
	assert(g.state=="pick")
	g.angle=g.target_angle
	var e=InputEventKey.new()
	e.physical_keycode=KEY_E
	e.pressed=true
	g._input(e)
	assert(rival.door.open)
	rival.stash.append(g.treasure(1))
	p.body.position=rival.pos+Vector3.BACK*1.5
	g.interact()
	assert(g.rules.score(1)==450)
	g.rules.left=450
	g.interact()
	assert(g.rules.score(1)==0)
	assert(g.rules.score(0)==700)
	p.body.position=h.pos+Vector3.BACK*1.5
	g.interact()
	assert(g.rules.score(0)==1150)
	g.selection=4
	g.cursor=rival.pos+Vector3.RIGHT
	p.body.position=g.cursor
	assert(not g.can_place())
	p.body.position=h.pos+Vector3.BACK
	g.cursor=h.pos+Vector3.RIGHT
	assert(g.can_place())
	assert(g.supply(p)==null)
	g.harvest("Metal",8)
	g.place()
	assert(g.supply(p,"Metal").count==6)
	var thief=g.rules.players[1]
	thief.body.position=h.pos+Vector3.RIGHT*1.5
	g.defenses(0.1)
	assert(h.alarm)
	g.state="build"
	g.build_center=p.body.position
	g.camera_update()
	g.state="play"
	g.world.light(true)
	assert(g.excavate(Vector2i(5,5),-3))
	assert(g.world.earth.floor_at(Vector3(11,0,11))==-3)
	print("INTERACTIONS PASS")
	quit()

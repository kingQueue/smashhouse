extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	seed(1008)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start(3)
	await physics_frame
	g.set_physics_process(false)
	var a=g.me
	var scatter=g.drops.slice(0,58)
	assert(scatter.size()==58)
	for d in scatter:
		assert(d.item.value>0 and g.near_home(d.pos,19)==null)
		for other in scatter:
			if d!=other: assert(d.pos.distance_to(other.pos)>=26)
	assert(g.rules.homes.size()==8)
	assert(g.world.wildlife.size()==16)
	assert(g.supply(a)==null)
	for tree in [0,1,2]:
		a.body.position=g.world.trees[tree][0]
		for i in 3:
			a.cool=0
			g.chop(a)
			assert(g.world.trees[tree][2]==i+1)
	assert(g.supply(a).count in range(18,28))
	assert(g.supply(a,"Leaves")==null and g.supply(a,"Bark")==null)
	g.harvest("Timber",12)
	g.select_slot(1)
	g.use_tool()
	assert(g.lamp.visible)
	g.hands(0.12)
	assert(g.held.visible and g.draw_amount<1)
	g.select_slot(0)
	assert(not g.lamp.visible)
	g.hands(0.5)
	assert(not g.held.visible)
	assert(is_equal_approx(g.SPRINT,8*1.3) and g.JUMP>6.7 and g.GRAVITY<19)
	var boat=g.world.boats[0]
	a.body.position=Vector3(32,0,0)
	g.interact()
	assert(g.riding==boat)
	for i in 145: g.steer(1.0/60,Vector3.RIGHT)
	print("Boat at ",boat.position)
	assert(boat.position.x>51 and boat.position.x<55)
	g.leave_boat()
	assert(g.riding==null and a.body.position.x>53)
	g.harvest("Stone",10)
	g.finish_index=1
	g.cursor=Vector3(64,0,0)
	g.selection=0
	assert(g.can_place())
	g.place()
	assert(g.near_home(g.cursor,2).owner==0 and g.near_home(g.cursor,2).style==3)
	g.finish_index=0
	g.selection=9
	g.turn=1
	for x in [53,47,41,35]:
		g.cursor=Vector3(x,0,0)
		a.body.position=g.cursor+Vector3(1,0,0)
		g.snap_build()
		assert(g.can_place())
		g.place()
	var rival=g.rules.homes[1]
	g.cursor=rival.pos+Vector3(11,0,0)
	a.body.position=g.cursor
	assert(not g.can_place())
	g.cursor=Vector3(0,0,12)
	a.body.position=g.cursor+Vector3.BACK*3
	g.selection=10
	g.snap_build()
	assert(g.can_place())
	g.place()
	g.level=1
	g.cursor.y=3
	assert(g.can_place())
	g.place()
	g.selection=1
	g.snap_build()
	assert(g.can_place())
	g.place()
	g.selection=11
	g.cursor=Vector3(0,0,18)
	assert(g.can_place())
	g.place()
	await physics_frame
	await physics_frame
	for x in range(34,54):
		var ray=PhysicsRayQueryParameters3D.create(Vector3(x,2,0),Vector3(x,-0.8,0))
		assert(not g.get_world_3d().direct_space_state.intersect_ray(ray).is_empty())
	print("VALLEY PASS")
	quit()

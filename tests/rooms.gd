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
	print("Cattail patches ",g.world.cattails.size())
	assert(g.world.cattails.size()>15)
	for patch in g.world.cattails:
		for boat in g.world.boats: assert(patch.position.distance_to(boat.position)>6.6)
	var landing=g.world.boats[0].position
	g.world.boats[0].position=g.world.cattails.front().position
	p.position=g.world.boats[0].position
	g.closest_action()
	assert(g.action.has("boat"))
	g.world.boats[0].position=landing
	for j in 3:
		var patch=g.world.cattails.front()
		p.position=patch.position
		g.interact()
		assert(patch not in g.world.cattails)
	assert(g.supply(g.me,"Cattails").count>=6)
	g.harvest("Timber",40)
	g.harvest("Clay",10)
	g.tab=6
	p.position=h.pos+Vector3(0,.1,-1.6)
	g.yaw=0
	g.choose_piece(g.BRANCH)
	print("Branch ",g.cursor," available ",g.can_place())
	assert(g.can_place())
	var wall=g.branch_wall
	g.place()
	var room=g.pieces.back()
	assert(room.kind=="Branch room" and not wall.node.visible)
	assert(not g.can_place())
	await physics_frame
	await physics_frame
	for j in 98:
		p.velocity=Vector3(0,-1,-5)
		p.move_and_slide()
		await physics_frame
	print("Walked inside ",p.position-h.pos)
	assert(g.Hollow.branch_at(h,p.position)==room.node and p.position.z<h.pos.z-7)
	assert(g.stalker.sheltered(g,p.position))
	for id in [35,36,37,15,32]:
		g.selection=id
		g.cursor=room.node.to_global(Vector3(0,0,1.44))
		assert(g.can_place())
		g.place()
		assert(g.pieces.back().anchor==room.node)
		g.destroy(g.pieces.back())
	p.position=h.pos+Vector3(0,.1,2)
	g.destroy(room)
	assert(h.branches.is_empty() and wall.node.visible and wall.node.collision_layer==1)
	g.selection=34
	g.yaw=-PI/2
	g.snap_build()
	assert(g.can_place() and g.branch_wall.kind=="Window")
	g.place()
	assert(h.branches.size()==1)
	g.yaw=PI
	g.snap_build()
	assert(g.can_place() and g.branch_wall.kind=="Door")
	p.position=g.rules.homes[1].pos+Vector3(0,.1,2)
	g.yaw=0
	g.snap_build()
	assert(not g.can_place())
	p.position=h.pos+Vector3.BACK*11
	g.cursor=h.pos+Vector3.BACK*9
	for id in [15,32,35,36,37]:
		g.selection=id
		assert(g.can_place()==(id in [15,32]))
	for rot in 4:
		var turret=g.part(h,"Turret",g.cursor,rot)
		assert(turret.barrel.global_basis.z.dot(Vector3.FORWARD.rotated(Vector3.UP,rot*PI/2))>.99)
	print("ROOMS PASS")
	quit()

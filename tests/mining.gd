extends SceneTree

func _initialize(): run.call_deferred()

func click(g,button=1):
	var e=InputEventMouseButton.new()
	e.pressed=true
	e.button_index=button
	g._input(e)

func run():
	seed(777)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start(1)
	await physics_frame
	g.set_physics_process(false)
	var a=g.me
	var p=a.body
	g.yaw=0
	g.select_slot(4)
	for ore in [false,true]:
		for rock in g.world.deposits:
			if rock.ore!=ore: continue
			p.position=rock.pos+Vector3.BACK*2
			for i in g.world.rock_hits(rock.size):
				a.cool=0
				click(g)
			assert(rock not in g.world.deposits)
			break
	assert(g.supply(a,"Stone").count in range(12,19) and g.supply(a,"Metal")==null)
	g.harvest("Clay",1)
	p.position=Vector3(1,0,3)
	g.drop(p.position,g.treasure(3))
	g.collect_nearby(a)
	assert(a.bag.back().title=="Golden duck")
	g.select_slot(6+a.bag.size()-1)
	click(g,2)
	g.collect_nearby(a)
	assert(a.bag.size()==2)
	g.elapsed+=2
	g.collect_nearby(a)
	assert(a.bag.size()==2)
	p.position.x+=3
	g.collect_nearby(a)
	p.position.x-=3
	g.collect_nearby(a)
	assert(a.bag.size()==3)
	g.select_slot(2)
	g.pitch=-0.7
	a.cool=0
	click(g)
	assert(g.supply(a,"Clay").count-1 in [2,3])
	assert(g.world.earth.surface_at(Vector3.ONE)==-3)
	assert(g.excavate(Vector2i.ZERO,-6))
	assert(g.excavate(Vector2i.RIGHT,-6))
	await physics_frame
	await physics_frame
	var space=p.get_world_3d().direct_space_state
	for y in [-3,-6]:
		var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(3,-4,1),Vector3(3,y+sign(y+4),1),2))
		assert(hit and is_equal_approx(hit.position.y,y))
	assert(not g.world.submerged(Vector3(3,-5,1)))
	var h=g.rules.homes[0]
	var window=g.part(h,"Window",Vector3(-10,0,3),0)
	p.position=Vector3(-10,0,5)
	await physics_frame
	await physics_frame
	assert(p.test_move(p.transform.translated(Vector3.UP*0.75),Vector3.FORWARD*3))
	g.select_slot(3)
	a.cool=0
	click(g)
	assert(window.open and window.shape.disabled)
	g.state="build"
	p.velocity=Vector3.DOWN
	p.move_and_slide()
	var event=InputEventKey.new()
	event.physical_keycode=KEY_SPACE
	event.pressed=true
	g._input(event)
	assert(p.velocity.y==g.JUMP)
	for i in 75:
		p.velocity=Vector3(0,p.velocity.y-g.GRAVITY/60.0,-6)
		p.move_and_slide()
		await physics_frame
	print("Window exit ",p.position)
	assert(p.position.z<2)
	g.harvest("Timber",99)
	p.position=Vector3(-20,0,15)
	g.selection=0
	g.cursor=Vector3(-21,0,11)
	g.snap_build()
	assert(g.can_place())
	g.place()
	var foundation=g.pieces[-2]
	assert(foundation.feet.size()==4)
	g.selection=1
	g.cursor=Vector3(-18,0,10)
	g.snap_build()
	assert(g.can_place() and g.cursor==Vector3(-18,0,11))
	g.place()
	assert(g.pieces.back().rotation%2==1)
	g.level=1
	g.snap_build()
	assert(g.can_place() and g.cursor==Vector3(-18,3,11))
	g.place()
	g.selection=10
	g.cursor=Vector3(-15,3,11)
	g.snap_build()
	assert(g.anchored and g.can_place())
	g.place()
	g.selection=11
	g.level=0
	g.cursor=Vector3(-15,0,17)
	g.snap_build()
	assert(g.can_place())
	g.place()
	g.cursor=Vector3(-15,0,11)
	g.snap_build()
	assert(g.anchored and g.cursor==Vector3(-15,3,11))
	p.position=Vector3(-15,0,21)
	p.velocity=Vector3.ZERO
	for i in 115:
		p.velocity=Vector3(0,p.velocity.y-g.GRAVITY/60.0,-5)
		p.move_and_slide()
		await physics_frame
	print("Stair landing ",p.position)
	assert(p.position.z<14 and p.position.y>3)
	g.selection=17
	g.cursor=Vector3(-21,0,13)
	g.snap_build()
	assert(g.can_place())
	g.place()
	var hatch=g.pieces.back()
	assert(hatch.cover.shape.disabled)
	g.door(hatch,true)
	assert(hatch.shape.disabled)
	for i in 3:
		assert(g.excavate(g.world.earth.tile(foundation.feet[i].p),-3))
	assert(foundation not in g.pieces and hatch not in g.pieces)
	var turret=g.part(g.rules.homes[1],"Turret",Vector3(12,0,-7),0)
	p.position=Vector3(12,0,-1)
	p.velocity=Vector3.RIGHT*2
	await physics_frame
	await physics_frame
	g.fire(turret,a)
	assert(g.shots[0].kind_id=="acorn")
	assert(g.shots[0].v.x>0 and is_equal_approx(g.shots[0].v.length(),24))
	p.position.x-=4
	await physics_frame
	for i in 220: g.advance_shots(1.0/60)
	assert(g.shots.is_empty() and a.hp==3)
	p.position.x+=4
	p.velocity=Vector3.ZERO
	a.shield=0
	await physics_frame
	g.fire(turret,a)
	for i in 80: g.advance_shots(1.0/60)
	assert(a.hp==2)
	for x in range(8,11):
		for z in range(6,9):
			assert(g.excavate(Vector2i(x,z),-6))
	p.position=Vector3(19,-6,15)
	g.cursor=p.position
	g.base_height=-6
	g.selection=0
	g.snap_build()
	assert(g.can_place())
	g.place()
	assert(g.pieces.back().pos.y==-6)
	p.position=Vector3(-180,0,55)
	g.base_height=g.world.shore_height(p.position)
	g.cursor=p.position
	g.snap_build()
	assert(g.can_place())
	g.place()
	var feet=g.pieces[-2].feet
	assert(feet.any(func(f): return f.p.y-f.bottom>0.25))
	print("MINING PASS")
	quit()

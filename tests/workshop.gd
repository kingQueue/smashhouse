extends SceneTree

func _initialize(): run.call_deferred()

func press(g,k):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.pressed=true
	g._input(e)

func wheel(g,button):
	var e=InputEventMouseButton.new()
	e.button_index=button
	e.pressed=true
	g._input(e)

func run():
	seed(476)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start(1)
	await physics_frame
	g.set_physics_process(false)
	var a=g.me
	var body=a.body
	wheel(g,5)
	assert(g.slot==1 and g.held.visible)
	wheel(g,1)
	assert(g.lamp.visible)
	a.bag.append(g.wood(99))
	a.bag.append(g.treasure(3))
	g.select_slot(6)
	wheel(g,5)
	assert(g.selected_name=="Golden duck" and g.carried.get_child_count()==1 and not g.lamp.visible)
	wheel(g,5)
	assert(g.slot==0)
	wheel(g,4)
	assert(g.slot==7)
	g.swim(body,0.4,false)
	assert(body.velocity.y<0)
	g.swim(body,0.4,true)
	assert(body.velocity.z<0 and body.velocity.y>0)
	body.position=Vector3(30,0,0)
	g.yaw=-PI/2
	press(g,KEY_B)
	assert(g.state=="catalog")
	for i in g.TABS.size():
		g.hud.catalog_click(Vector2(208,169+i*54))
		assert(g.tab==i and not g.catalog_items().is_empty())
	g.tab=0
	g.hud.catalog_click(g.hud.card(0).get_center())
	assert(g.state=="build" and g.selection==9 and g.cam.position.y<7)
	g.turn=1
	var sections=[]
	for x in [35,41,47,53]:
		body.position.x=x-3
		g.cursor=Vector3(x,0,0)
		g.snap_build()
		assert(g.can_place())
		g.place()
		sections.append(g.pieces.back())
	for i in [0,3]:
		var b=sections[i]
		var end=b.pos+Vector3.RIGHT*b.length*0.5*(-1 if i==0 else 1)
		assert(absf(g.world.shore_height(end)-g.world.WATER)<0.001)
		assert(b.length<6)
	await physics_frame
	await physics_frame
	body.position=Vector3(31,0.1,0)
	var lowest=0.0
	for step in 300:
		body.velocity=Vector3(5,body.velocity.y-16.2/60,0)
		body.move_and_slide()
		lowest=minf(lowest,body.position.y)
		await physics_frame
	print("Walked to ",body.position," lowest ",lowest)
	assert(body.position.x>54 and lowest>g.world.WATER)
	g.selection=1
	for side in [-1,1]:
		g.cursor=sections.back().pos+Vector3.BACK*side
		g.snap_build()
		assert(g.edge==sections.back() and g.can_place())
		g.place()
		assert(g.pieces.back().anchor==sections.back().node)
		assert(is_equal_approx(g.pieces.back().length,sections.back().length))
	g.close_catalog()
	body.position=Vector3(51,0.12,0)
	await physics_frame
	await physics_frame
	g.cam.position=body.position+Vector3.UP*1.4
	g.cam.look_at(g.cam.position+Vector3.BACK)
	g.target_piece()
	assert(g.removable!=null and g.removable.kind=="Wall")
	var count=g.pieces.size()
	press(g,KEY_F)
	assert(g.pieces.size()==count-1)
	var rival=g.rules.homes[1]
	body.position=rival.pos+Vector3.BACK*5
	g.cam.position=body.position+Vector3.UP*1.3
	g.cam.look_at(rival.pos+Vector3.UP)
	press(g,KEY_F)
	assert(g.pieces.size()==count-1 and g.removable==null)
	print("WORKSHOP PASS")
	quit()

extends SceneTree
func _initialize(): run.call_deferred()

func run():
	seed(124)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start(1)
	for frame in 5: await physics_frame
	g.set_physics_process(false)
	var w=g.world
	var a=g.me
	var p=a.body
	var h=g.rules.homes[0]
	var rival=g.rules.homes[1]
	g.harvest("Metal",40)
	g.harvest("Timber",99)
	w.fell(0)
	assert(w.stumps.has(0))
	assert(g.excavate(w.earth.tile(w.trees[0][0]),-3))
	assert(not w.stumps.has(0))
	var flower
	for cell in w.plants:
		if w.plants[cell].size()>=4 and w.plants[cell][0][2].length()<60:
			flower=cell
			break
	assert(flower!=null)
	assert(g.excavate(flower,-6))
	assert(w.plants.has(flower))
	assert(g.excavate(flower,-3))
	assert(not w.plants.has(flower))
	var prop=w.deposits[0]
	assert(g.excavate(w.earth.tile(prop.pos),-3))
	assert(prop not in w.deposits)
	var center=Vector3(-6,0,-4)
	var cabin=g.cabin(center,0,false)
	for plant in w.plants.values():
		for blade in plant:
			var delta=(blade[2]-center).abs()
			assert(delta.x>3 or delta.z>3)
	var roof=g.part(cabin,"Gable roof",center,0)
	p.position=center+Vector3(0.55,6,0)
	for i in 60:
		p.velocity=Vector3(0,-6,0)
		p.move_and_slide()
		await physics_frame
	print("Standing on roof ",p.position)
	assert(p.is_on_floor() and p.position.y>3.8)
	g.selection=19
	g.cursor=center+Vector3.RIGHT*6
	g.snap_build()
	assert(g.anchored and g.can_place())
	g.place()
	assert(g.pieces.back().kind=="Flat roof")
	var hatch=g.part(h,"Trapdoor",Vector3(13,0,13),0)
	g.door(hatch,true)
	for i in 28: await physics_frame
	assert(hatch.panel.visible and hatch.hinge.rotation.x< -1.4 and hatch.shape.disabled)
	g.door(hatch,false)
	for i in 28: await physics_frame
	assert(absf(hatch.hinge.rotation.x)<0.02 and not hatch.shape.disabled)
	var cut=w.earth.tile(rival.pos+Vector3(7,0,1))
	var mid=Vector3(cut.x*2+1,0,cut.y*2+1)
	assert(g.excavate(cut,-3))
	p.position=mid+Vector3.BACK*4
	g.selection=9
	g.cursor=mid
	g.snap_build()
	print("Moat ",mid," span ",g.span)
	assert(absf(g.span-2)<0.01 and g.can_place())
	g.place()
	g.selection=1
	g.cursor=mid
	g.snap_build()
	assert(not g.can_place())
	g.selection=13
	p.position=Vector3(5,0,7)
	g.cursor=Vector3(3,0,5)
	g.snap_build()
	assert(g.can_place())
	g.place()
	var fence=g.pieces.back()
	assert(g.excavate(Vector2i(3,2),-3))
	g.cursor=Vector3(6,0,5)
	g.snap_build()
	assert(absf(g.cursor.x-g.span/2-(fence.pos.x+1.5))<0.01 and absf(g.cursor.x+g.span/2-6)<0.01)
	assert(g.can_place())
	g.place()
	assert(g.excavate(Vector2i(1,2),-3))
	assert(fence not in g.pieces)
	g.selection=21
	g.cursor=h.pos+Vector3(4,0,4)
	p.position=g.cursor+Vector3.BACK*4
	g.snap_build()
	assert(g.can_place())
	g.place()
	var tower=g.pieces.back()
	assert(tower.kind=="Guard tower" and tower.home==h)
	var cannon=g.part(h,"Cannon",tower.pos+Vector3.RIGHT*3,0)
	cannon.ammo=1
	var target=g.rules.players[1]
	target.body.position=tower.pos+Vector3.BACK*12
	target.body.velocity=Vector3.ZERO
	p.position=Vector3.ZERO
	for i in 2: await physics_frame
	g.defenses(0.1)
	assert(g.shots.size()==2 and cannon.has("reload") and tower.has("reload"))
	for i in 220: g.advance_shots(1.0/60)
	assert(target.hp<3)
	g.selection=22
	g.cursor=Vector3(10,0,6)
	p.position=Vector3(12,0,6)
	g.snap_build()
	assert(g.can_place())
	g.place()
	var buggy=g.pieces.back()
	assert(buggy.kind=="Dune buggy")
	g.interact()
	assert(g.driving==buggy)
	for i in 52:
		g.Gear.drive(g,1.0/60,Vector3.FORWARD)
		await physics_frame
	print("Buggy position ",buggy.pos)
	assert(buggy.pos.z<3 and buggy.speed>6 and absf(buggy.pos.y)<0.05)
	g.interact()
	assert(g.driving==null)
	var wall=g.part(h,"Wall",Vector3(4,0,12),0)
	p.position=Vector3(4,0,14)
	g.yaw=0
	g.pitch=-0.22
	for i in 2: await physics_frame
	for slot in [0,2,4]:
		a.cool=0
		g.select_slot(slot)
		g.use_tool()
		assert(g.impact>0)
	assert(wall not in g.pieces)
	g.yaw=PI
	a.cool=0
	g.use_tool()
	assert(g.swing_time>0)
	w.light(true)
	assert(w.moon.visible and w.daylight.light_energy<0.1 and g.footfalls[0].data.size()>9000)
	assert(target.step.get_parent()==target.body)
	print("FORTS PASS")
	quit()

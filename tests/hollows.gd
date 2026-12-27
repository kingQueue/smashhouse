extends SceneTree

func _initialize(): run.call_deferred()

func click(g,button,pressed):
	var e=InputEventMouseButton.new()
	e.button_index=button
	e.pressed=pressed
	g._input(e)

func run():
	seed(317)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start(1)
	g.set_physics_process(false)
	await physics_frame
	await physics_frame
	var a=g.me
	var h=g.rules.homes[0]
	assert(g.slot_name(0)=="Teeth")
	a.body.position=g.world.trees[0][0]+Vector3.BACK*1.1
	click(g,1,true)
	assert(a.bite>0 and g.world.trees[0][2]==1)
	click(g,1,false)
	assert(not g.chewing)
	for title in g.Rules.UNIQUE:
		g.drop(a.body.position,g.supplies.item(title))
		g.pickup(a,g.drops.back())
		g.drop(a.body.position,g.supplies.item(title))
		var dupe=g.drops.back()
		g.pickup(a,dupe)
		assert(dupe in g.drops and a.bag.filter(func(item):return item.title==title).size()==1)
	a.cool=0
	g.select_slot(11)
	assert(g.selected_name=="Thorn bow")
	click(g,1,true)
	g.ForestGear.animate(g,.2)
	g.select_slot(5)
	click(g,1,false)
	assert(g.shots.is_empty() and not g.drawing)
	a.body.position=h.pos+Vector3(0,.15,1.55)
	g.harvest("Timber",9)
	var key=InputEventKey.new()
	key.physical_keycode=KEY_TAB
	key.pressed=true
	g._input(key)
	assert(g.state=="pack")
	g.hud.pack_click(g.hud.pack_rect(6+g.Rules.UNIQUE.size()).get_center(),2,true)
	assert(g.supply(a).count==8)
	g.hud.pack_click(g.hud.pack_rect(6+g.Rules.UNIQUE.size()).get_center(),2,false)
	assert(g.supply(a)==null)
	g.hud.pack_click(g.hud.pack_rect(3).get_center(),2,false)
	assert("Hammer" in g.missing_tools)
	var tool=g.drops.back()
	g._input(key)
	g.elapsed+=3
	g.collect_nearby(a)
	assert(tool in g.drops and g.supply(a)==null)
	a.body.position+=Vector3.BACK*4
	g.collect_nearby(a)
	a.body.position-=Vector3.BACK*4
	g.collect_nearby(a)
	assert(tool not in g.drops and g.missing_tools.is_empty() and g.supply(a).count==9)
	a.body.position=h.pos+g.Hollow.LADDER+Vector3.UP*.15
	g.interact()
	assert(a.body.position.y>3)
	g.interact()
	assert(a.body.position.y<.4)
	g.tab=2
	g.harvest("Clay",14)
	assert(g.catalog_items()==g.BRICK)
	g.state="build"
	for id in g.BRICK:
		g.selection=id
		g.cursor=h.pos+Vector3(g.Hollow.R+.1,0,0)
		assert(not g.can_place())
		g.cursor=h.pos+Vector3(1.58,0,-.66)
		assert(g.can_place())
		g.place()
		assert(g.pieces.back().kind==g.BUILD[id])
		g.destroy(g.pieces.back())
	g.destroy(h.door)
	assert(not g.can_place())
	print("HOLLOWS PASS")
	quit()

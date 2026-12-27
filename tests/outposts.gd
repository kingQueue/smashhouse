extends SceneTree
func _initialize(): run.call_deferred()

func press(g,k):
	var e=InputEventKey.new()
	e.physical_keycode=k
	e.pressed=true
	g._input(e)

func give(g,name):
	var item=g.supplies.item(name)
	g.me.bag.append(item)
	g.select_slot(g.me.bag.size()+5)
	g.me.cool=0
	return item

func run():
	seed(6209)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.start(1)
	g.set_physics_process(false)
	await physics_frame
	var a=g.me
	var p=a.body
	var rival=g.rules.players[1]
	var w=g.world
	var s=g.supplies
	assert(s.music.size()==3)
	for track in s.music: assert(track.stream.loop and track.stream.get_length()>10)
	assert(s.rare(.001)=="Rocket launcher" and s.rare(.02)=="Shotgun" and s.rare(.07)=="Sword" and s.rare(.12)=="Lockpick set" and s.rare(.15)=="")
	var crowns=0
	for d in g.drops:
		if w.submerged(d.pos):
			assert(d.item.title=="Sunken crown")
			crowns+=1
			p.position=d.pos
			g.collect_nearby(a)
			break
	assert(crowns==1 and g.supply(a,"Sunken crown")!=null)
	for h in g.rules.homes:
		if h.owner<0: assert(h.stash.size()>0 and g.drops.any(func(d): return d.pos.distance_to(h.pos)<3))
	g.harvest("Timber",150)
	g.harvest("Metal",80)
	p.position=Vector3(0,0,4)
	for x in [0,12]:
		g.selection=21
		g.cursor=Vector3(x,0,0)
		g.snap_build()
		assert(g.can_place())
		g.place()
		assert(g.pieces.back().kind=="Guard tower")
	g.interact()
	print("Tower entry ",p.position)
	assert(p.position.y>3)
	g.selection=9
	g.turn=1
	g.cursor=Vector3(6,0,0)
	g.snap_build()
	assert(g.high_span and g.can_place() and g.cursor.y==3)
	g.place()
	g.selection=10
	g.cursor=Vector3(0,3,-6)
	g.snap_build()
	assert(g.cursor.y==3 and g.can_place())
	g.place()
	for i in 2: await physics_frame
	p.position=Vector3(0,3.1,0)
	for i in 145:
		p.velocity=Vector3(5,-2,0)
		p.move_and_slide()
		await physics_frame
		assert(p.position.y>2.87)
	print("Tower crossing ",p.position)
	assert(p.position.x>10)
	p.position=Vector3(12,3.1,1.9)
	g.interact()
	assert(p.position.y<1)
	for id in [23,24]:
		g.selection=id
		g.cursor=Vector3(13,0,6+(id-23)*3)
		g.snap_build()
		assert(g.can_place())
		g.place()
		assert(g.pieces.back().node.find_children("*","Light3D",true,false).size()==1)
	var home=g.rules.homes[0]
	var cannon=g.part(home,"Cannon",Vector3(8,0,21),0)
	cannon.ammo=1
	g.fire(cannon,rival)
	assert(is_equal_approx(g.shots.back().v.length(),30.0))
	for i in 220: g.advance_shots(1.0/60)
	var car=g.part(home,"Dune buggy",Vector3(-8,0,8),0)
	p.position=car.pos+Vector3.RIGHT*2
	rival.body.position=Vector3(-8,0,1)
	rival.shield=0
	rival.hp=3
	g.interact()
	assert(g.driving==car)
	press(g,KEY_H)
	assert(car.lamps[0][0].visible and car.lamps[1][0].visible)
	press(g,KEY_H)
	assert(not car.lamps[0][0].visible)
	for i in 78:
		g.Gear.drive(g,1.0/60,Vector3.FORWARD)
		await physics_frame
		if g.crash_time>0: break
	print("Car impact ",rival.hp," ",rival.push)
	assert(rival.hp<3 and rival.push.length()>8 and g.crash_time>0)
	g.exit_buggy()
	assert(g.driving==null)
	p.position=Vector3(-8,0,-11)
	g.yaw=0
	g.pitch=0
	rival.body.position=p.position+Vector3.FORWARD*2
	rival.hp=3
	rival.shield=0
	rival.bag=[g.treasure(2),g.wood(4)]
	await physics_frame
	await physics_frame
	give(g,"Sword")
	g.use_tool()
	assert(rival.hp==1)
	rival.shield=0
	var gun=give(g,"Shotgun")
	var amount=g.drops.size()
	g.use_tool()
	assert(gun.loaded==1 and rival.down>0 and rival.bag.is_empty() and g.drops.size()==amount+2)
	a.cool=0
	g.use_tool()
	assert(gun.loaded==0)
	a.bag.append(s.item("Shells"))
	press(g,KEY_R)
	assert(gun.loaded==2 and g.supply(a,"Shells")==null)
	var door=g.rules.homes[1].door
	p.position=door.pos+Vector3.BACK
	give(g,"Lockpick set")
	g.use_tool()
	assert(door.open and g.supply(a,"Lockpick set")==null)
	p.position=Vector3(0,0,14)
	var wall=g.part(home,"Wall",Vector3(0,0,8),0)
	await physics_frame
	await physics_frame
	give(g,"Rocket launcher")
	g.use_tool()
	assert(g.shots.back().rocket)
	for i in 25: g.advance_shots(1.0/60)
	assert(wall not in g.pieces and g.supply(a,"Rocket launcher")==null)
	p.position=w.trees[0][0]
	for i in 3:
		a.cool=0
		g.chop(a)
	var deposit=w.deposits[0]
	for i in 3: g.hit_rock(a,deposit)
	assert(w.stumps.has(0) and deposit not in w.deposits)
	p.position=Vector3.ZERO
	g.elapsed+=130
	s.replenish(g)
	assert(w.trees[0][2]==0 and w.deposits.any(func(d):return d.pos==deposit.pos and d.ore==deposit.ore))
	print("OUTPOSTS PASS")
	quit()

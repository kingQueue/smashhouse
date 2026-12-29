extends SceneTree
func _initialize(): run.call_deferred()
func run():
	seed(142)
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	assert(g.difficulty==1)
	g.dress(7,-1)
	assert(g.difficulty==0)
	g.dress(7,-1)
	assert(g.difficulty==2)
	g.dress(7,-1)
	g.start(1)
	g.set_physics_process(false)
	await physics_frame
	await physics_frame
	var h=g.rules.homes[0]
	var a=g.me
	var b=g.rules.players[1]
	var rival=g.rules.homes[1]
	g.rules.left=825.01
	g._physics_process(.02)
	assert(g.hunt.preview and g.hunt.prize==null)
	var pos=g.hunt.site
	g.rules.left=810.01
	g._physics_process(.02)
	assert(not g.hunt.preview and is_instance_valid(g.hunt.marker))
	var d=g.drops.filter(func(v):return v.item.title=="Moon acorn").front()
	assert(d.pos==pos)
	a.body.position=pos
	g.collect_nearby(a)
	assert(g.hunt.bearer==0 and g.rules.score(0)==0)
	g.discard(g.TOOLS.size()+a.bag.find(g.hunt.prize))
	assert(is_instance_valid(g.hunt.marker) and g.hunt.bearer==-1)
	g.pickup(b,g.drops.back())
	assert(g.hunt.bearer==1)
	g.bank(b,rival)
	assert(g.rules.score(1)==1000 and not g.hunt.prize)
	rival.stash.append(g.treasure(0))
	assert(g.raid(a,rival) and not g.raid(a,rival))
	g.elapsed+=g.RAID_DELAY
	assert(g.raid(a,rival))
	g.bank(a,h)
	assert(g.rules.score(0)==1250)
	assert(not g.raid(a,h))
	a.body.position=h.pos+Vector3.BACK*1.6
	g.hurt(a,Vector3.RIGHT,2)
	g.recover_at_home(a)
	assert(a.hp==1)
	g.elapsed+=7
	g.recover_at_home(a)
	assert(a.hp==2)
	g.respawn(a)
	assert(g.Hollow.inside(h,a.body.position) and a.shield>0)
	g.hurt(a,Vector3.RIGHT,2)
	assert(a.hp==2)
	var old=g.drops.size()
	g.rules.left=720.01
	g._physics_process(.02)
	assert(not g.rules.night() and g.drops.size()>old)
	g.hunt.announce(g)
	g.hunt.spawn(g)
	var remaining=g.hunt.marker
	g.hunt.dawn(g)
	await physics_frame
	await physics_frame
	assert(is_instance_valid(remaining) and not remaining.get_children().any(func(n):return n.has_meta("beacon")))
	print("BALANCE PASS")
	quit()

extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	seed(84)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var capture = "--capture" in OS.get_cmdline_user_args()
	if capture:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../work/menu.png")
	game.start(3)
	for i in 60: await physics_frame
	if capture:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../work/play.png")
	var me=game.me
	print("Spawn ",me.body.position," physics ",me.body.is_on_floor())
	assert(me.body.is_on_floor())
	var h=game.rules.homes[0]
	var rival=game.rules.players[1]
	me.bag.append(game.treasure(3))
	assert(game.rules.deposit(me,h))
	assert(game.rules.score(0)==700)
	assert(not game.rules.take(rival,h.stash))
	game.rules.left=450
	assert(game.rules.take(rival,h.stash))
	assert(game.rules.score(0)==0 and game.rules.score(1)==0)
	assert(game.rules.deposit(rival,game.rules.homes[1]))
	assert(game.rules.score(1)==700)
	var new_home=game.cabin(Vector3.ZERO,0,false)
	me.bag.append(game.treasure(1))
	game.rules.deposit(me,new_home)
	assert(game.rules.score(0)==450)
	var old=game.drops.size()
	for b in game.pieces:
		if b.home==new_home and b.kind=="Foundation":
			game.destroy(b)
			break
	assert(game.rules.score(0)==0 and game.drops.size()==old+1)
	assert(game.rules.respawn_home(me)==h)
	for i in 3:
		me.shield=0
		game.hurt(me,Vector3.LEFT)
	assert(me.down>0)
	for i in 320: await physics_frame
	assert(me.down==0 and me.hp==3)
	for i in 4: game.event(i)
	for i in 1000: await physics_frame
	for a in game.rules.players:
		print(a.title," position ",a.body.position," score ",game.rules.score(a.id))
	game.rules.left=0.01
	await physics_frame
	await physics_frame
	assert(game.state=="end")
	print("MATCH PASS")
	quit()

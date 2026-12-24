extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	seed(142)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.start(3)
	var frame = 0
	var begin = Time.get_ticks_msec()
	while game.state!="end" and frame<54100:
		await physics_frame
		frame+=1
		if frame%9000==0:
			print(frame," frames, clock ",game.rules.left," scores ",game.rules.players.map(func(a): return game.rules.score(a.id)))
	assert(game.state=="end")
	assert(game.event_index==4)
	assert(game.rules.left==0)
	assert(game.rules.score(1)+game.rules.score(2)+game.rules.score(3)>0)
	print("FULL PASS ",frame," frames, simulation runtime ms ",Time.get_ticks_msec()-begin," winner ",game.rules.winners())
	quit()

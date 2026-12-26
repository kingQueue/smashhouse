extends SceneTree
const Rules=preload("res://rules.gd")

func _initialize():
	var r=Rules.new()
	var a=r.add_player("A")
	var b=r.add_player("B")
	var h={"owner":0,"stash":[]}
	var j={"owner":1,"stash":[]}
	r.homes=[h,j]
	assert(r.winners()=="A + B")
	a.bag.append({"value":700})
	assert(not r.deposit(a,j))
	assert(r.deposit(a,h))
	assert(r.winners()=="A")
	for i in Rules.LIMIT: b.bag.append({"value":1})
	assert(not r.take(b,h.stash))
	assert(r.score(0)==700)
	b.bag.clear()
	assert(not r.take(b,h.stash))
	r.left=450
	assert(r.take(b,h.stash))
	assert(r.score(0)==0 and r.score(1)==0)
	assert(r.deposit(b,j))
	r.tick(900)
	assert(not r.take(a,j.stash))
	assert(r.winners()=="B")
	print("UNIT PASS")
	quit()

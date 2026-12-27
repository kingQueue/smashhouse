extends RefCounted

const DURATION = 900.0
const LIMIT = 20
const UNIQUE=["Slingshot","Sword","Shotgun","Rocket launcher","Lockpick set","Thorn bow","Web sling","Stink pod"]

func duplicate_tool(a,item):
	var title=item.get("title","")
	return title in UNIQUE and a.bag.any(func(obj):return obj.get("title","")==title)
var left := DURATION
var homes := []
var players := []

func add_player(title):
	var a = {"id":players.size(),"title":title,"bag":[],"down":0.0,"last":null,"hp":3,"cool":0.0}
	players.append(a)
	return a

func score(id):
	var sum = 0
	for h in homes:
		if h.owner == id:
			for item in h.stash: sum += item.value
	return sum

func deposit(a,h):
	if left <= 0 or h.owner != a.id or a.down > 0 or not h in homes: return false
	var moved = false
	for item in a.bag.duplicate():
		if item.value <= 0: continue
		a.bag.erase(item)
		h.stash.append(item)
		a.last = h
		moved = true
	return moved

const PHASE=90.0
func phase_left():
	return 0 if left<=0 else (ceili(left)-1)%int(PHASE)+1

func night():
	return left>0 and ceili(left/PHASE)%2==1

func may_take(a,owner):
	return owner<0 or owner==a.id or night()

func take(a,items):
	for h in homes:
		if is_same(h.stash,items) and not may_take(a,h.owner): return false
	for player in players:
		if is_same(player.bag,items) and not may_take(a,player.id): return false
	if left <= 0 or a.down > 0 or a.bag.size()>=LIMIT or items.is_empty(): return false
	if duplicate_tool(a,items.back()): return false
	a.bag.append(items.pop_back())
	return true

func winners():
	var best = -1
	var result = []
	for a in players:
		var s = score(a.id)
		if s>best:
			best = s
			result.clear()
		if best==s: result.append(a.title)
	return " + ".join(result)

func tick(dt):
	left = maxf(0,left-dt)
	for a in players:
		a.cool = maxf(0,a.cool-dt)
		if a.down > 0:
			a.down = maxf(0,a.down-dt)
			if a.down == 0: a.hp = 3

func respawn_home(a):
	if a.last in homes and a.last.owner == a.id: return a.last
	for i in range(homes.size()-1,-1,-1):
		if homes[i].owner == a.id: return homes[i]
	return null

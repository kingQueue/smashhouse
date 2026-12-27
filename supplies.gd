extends RefCounted

const EXTRA=["Sword","Lockpick set","Shotgun","Rocket launcher","Shells","Sunken crown","Slingshot","Pinecone","Thorn bow","Stink pod","Web sling"]
const LODGES=[Vector3(-81,0,63),Vector3(-43,0,-57),Vector3(38,0,70),Vector3(82,0,-55)]
var reserves={}
var cooldown=0.0
var trees=[]
var rocks=[]
var music=[]

func item(title):
	var result={"title":title,"value":0,"count":1}
	match title:
		"Shotgun": result.loaded=2
		"Shells": result.count=2
		"Sunken crown": result.value=1250
	return result

func rare(roll):
	if roll<0.005: return "Rocket launcher"
	if roll<0.045: return "Shotgun"
	if roll<0.095: return "Sword"
	if roll<0.15: return "Lockpick set"
	return ""

func populate(g):
	var w=g.world
	for h in g.rules.homes:
		if h.owner!=-1: continue
		var found=rare(randf())
		g.drop(h.pos+Vector3(1.44,.1,1.35),item(found) if found!="" else g.treasure())
		if randf()<.16: g.part(h,"Dune buggy",h.pos+Vector3(9.7,0,3.5),0)
	for center in w.LAKES:
		var angle=randf()*TAU
		for i in 2:
			var p=center+Vector2.RIGHT.rotated(angle+i*PI)*20
			var bottom=w.at(p.x,p.y)
			bottom.y=w.shore_height(bottom)
			if w.submerged(bottom): g.drop(bottom,item("Sunken crown"))
	for i in 12:
		var source=g.drops[2+i*4].pos
		for j in 8:
			var spot=source+Vector3.RIGHT.rotated(Vector3.UP,j*PI/4)*5
			spot.y=w.shore_height(spot)
			if spot.y>=0:
				g.drop(spot,item("Shells"))
				break
	reserves={"Timber":w.trees.size(),"Stone":w.deposits.size()}

func remember_tree(w,index,time):
	var slot=w.tree_slots[index]
	trees.append([index,w.tree_batches[slot[0]].multimesh.get_instance_transform(slot[1]),time])

func remember_rock(rock,time):
	rocks.append([rock.pos,rock.size,rock.ore,time])

func available(g,p):
	if g.world.earth.columns.has(g.world.earth.tile(p)): return false
	for a in g.rules.players:
		if g.flat_dist(p,a.body.position)<10: return false
	for b in g.pieces:
		if b.kind=="Branch room" and g.flat_dist(b.pos+b.node.basis.z*b.node.get_meta("size").y*.5,p)<6.2: return false
		var radius=5 if b.kind in ["Foundation","Guard tower","Deck","Roof","Gable roof","Flat roof"] else 3.6
		if g.flat_dist(b.pos,p)<radius: return false
	return true

func replenish(g):
	var w=g.world
	var left=w.deposits.size()
	var wood_left=0
	for tree in w.trees:
		if tree[2]<w.tree_hits(tree): wood_left+=1
	var budget=10
	for entry in trees.duplicate():
		if budget==0: break
		var i=entry[0]
		if g.elapsed-entry[2]<120 and wood_left>reserves.Timber*0.35: continue
		if not available(g,w.trees[i][0]): continue
		if w.stumps.has(i):
			w.stumps[i].queue_free()
			w.stumps.erase(i)
		var slot=w.tree_slots[i]
		w.tree_batches[slot[0]].multimesh.set_instance_transform(slot[1],entry[1])
		w.trees[i][2]=0
		w.trunks[i].disabled=false
		trees.erase(entry)
		budget-=1
	for entry in rocks.duplicate():
		if budget==0: break
		if g.elapsed-entry[3]<120 and left>reserves.Stone*0.35: continue
		if not available(g,entry[0]): continue
		w.stone(entry[0],entry[1],true,int(entry[2]))
		rocks.erase(entry)
		g.nav_dirty=true
		budget-=1

func tick(g,dt):
	cooldown-=dt
	if cooldown<=0:
		cooldown=8
		if trees or rocks: replenish(g)

func model(w,title):
	var n=Node3D.new()
	match title:
		"Thorn bow":
			var bow=preload("res://forest_gear.gd").bow(w)
			n.add_child(bow)
			bow.position.y=.86
		"Slingshot","Web sling":
			var center=Vector3.UP*.59
			w.beam(n,center,Vector3.UP*.14,.082,"965020")
			for side in [-1,1]:
				var end=center+Vector3(.375*side,.42,0)
				w.beam(n,center,end,.065,"965020")
				w.beam(n,end,center+Vector3.BACK*.56,.027,"fef0d1")
				w.facet(n,end,Vector3.ONE*.17,"80a135")
			w.facet(n,center+Vector3.BACK*.56,Vector3.ONE*.35,"f8f4ff" if title=="Web sling" else "bf7323")
		"Stink pod","Pinecone":
			for i in 21:
				var pos=Vector3(.19*sin(i*2.4),.21+i*.037,.19*cos(i*2.4))
				w.facet(n,pos,Vector3(.34,.39,.34),("ad742e" if i%2 else "855026") if title=="Pinecone" else "94b137")
			w.beam(n,Vector3.UP*.84,Vector3(.1,1.24,0),.064,"543820")
		"Sword":
			for j in 6: w.beam(n,Vector3.UP*(.58+j*.14),Vector3(.19 if j%2 else -.19,.74+j*.14,0),.047,"487730")
			w.box(n,Vector3.UP*.23,Vector3(.12,.42,.12),"774a2e")
			w.box(n,Vector3.UP*.43,Vector3(.6,.12,.18),"ebba56")
			w.box(n,Vector3.UP*1.02,Vector3(.19,1.1,.09),"84ab42")
			w.box(n,Vector3.UP*1.55,Vector3(.134,.134,.09),"84ab42").rotation.z=PI/4
		"Lockpick set":
			w.box(n,Vector3.UP*.25,Vector3(.78,.44,.18),"6b3923")
			for j in 3:
				w.box(n,Vector3((j-1)*.19,.6,0),Vector3(.06,.43,.07),"e0e5d6")
				w.box(n,Vector3((j-1)*.19+.04,.81,0),Vector3(.14,.06,.07),"e2b357")
		"Shotgun","Rocket launcher":
			if title=="Shotgun":
				w.box(n,Vector3(0,.38,.55),Vector3(.21,.33,.76),"9b5429")
				for x in [-.09,.09]: w.beam(n,Vector3(x,.5,.31),Vector3(x,.5,-1.09),.095,"789436")
				w.box(n,Vector3(0,.38,-.48),Vector3(.25,.15,.48),"e49a45")
			else:
				w.beam(n,Vector3(0,.5,.89),Vector3(0,.5,-1.13),.24,"59723f")
				for z in [-1.15,.8]: w.beam(n,Vector3(0,.5,z),Vector3(0,.5,z+.16),.29,"333b44")
				w.facet(n,Vector3(0,.5,-1.16),Vector3(.92,.92,.54),"d34935")
				for j in 6: w.facet(n,Vector3(.32*cos(j),.5+.32*sin(j),-1.29),Vector3.ONE*.155,"ffedd8")
			w.box(n,Vector3(0,.23,0),Vector3(.17,.36,.18),"333843")
		"Shells":
			for i in 3:
				var base=Vector3((i-1)*.22,.1,0)
				w.facet(n,base+Vector3.UP*.24,Vector3(.22,.55,.24),"d8a43b")
				w.beam(n,base,base+Vector3.UP*.12,.12,"f4c54a")
		"Sunken crown":
			w.beam(n,Vector3.UP*.28,Vector3.UP*.48,.53,"ffc840")
			for i in 8:
				var pos=Vector3(.43,.52,0).rotated(Vector3.UP,i*PI/4)
				w.box(n,pos,Vector3(.23,.35,.23),"ffd049").rotation.z=PI/4
				w.facet(n,pos+Vector3.UP*.24,Vector3.ONE*.18,"55fbf5")
	var marker=w.box(n,Vector3.UP*.12,Vector3(.15,.2,.15),"59dfff")
	marker.material_override.emission_enabled=true
	marker.material_override.emission=Color("45dfed")*2
	return n

func start_audio(g):
	for track in ["day","night","crickets"]:
		var player=AudioStreamPlayer.new()
		g.add_child(player)
		player.stream=AudioStreamOggVorbis.load_from_file("res://art/"+track+".ogg")
		player.stream.loop=true
		player.volume_db=-14 if track=="day" else -65
		music.append(player)
		if track=="day" and DisplayServer.get_name()!="headless": player.play()

func dusk(g,night=true):
	var fade=g.create_tween().set_parallel()
	for i in music.size():
		if (i>0)==night and not music[i].playing and DisplayServer.get_name()!="headless": music[i].play()
		fade.tween_property(music[i],"volume_db",([-65.0,-16.0,-23.0] if night else [-14.0,-65.0,-65.0])[i],2.5)
	for i in music.size():
		if (i>0)!=night: fade.chain().tween_callback(music[i].stop)

func reload_gun(g,gun):
	var ammo=g.supply(g.me,"Shells")
	if gun.loaded>=2: g.say("Both barrels loaded"); return
	if not ammo: g.say("Find shells to reload"); return
	var n=mini(2-gun.loaded,ammo.count)
	ammo.count-=n
	gun.loaded+=n
	g.fx.play("reload",g.me.body.position)
	if ammo.count<=0:
		g.me.bag.erase(ammo)
		g.select_slot(g.TOOLS.size()+g.me.bag.find(gun))
	g.say("Shotgun   /   %d of 2 loaded"%gun.loaded)

func use(g,tool,power=1.0):
	var a=g.me
	if a.cool>0: return
	var start=a.body.position+Vector3.UP*1.4
	if tool.title in g.fx.WEAPONS and (tool.title!="Shotgun" or tool.loaded>0): g.fx.play(g.fx.WEAPONS[tool.title],start)
	var aim=Vector3.FORWARD.rotated(Vector3.RIGHT,g.pitch).rotated(Vector3.UP,g.yaw)
	var query=PhysicsRayQueryParameters3D.create(start,start+aim*30,1,[a.body.get_rid()])
	var space=g.get_world_3d().direct_space_state
	var hit=space.intersect_ray(query)
	match tool.title:
		"Slingshot","Web sling","Thorn bow","Pinecone","Stink pod":
			var pod=tool.title in ["Pinecone","Stink pod"]
			var arrow=tool.title=="Thorn bow"
			if arrow:
				var path=g.bow_path()
				start=path[0]
				aim=path[1]
			var n=Node3D.new()
			g.world.add_child(n)
			n.position=start
			n.quaternion=Quaternion(Vector3.FORWARD,aim)
			if arrow:
				g.world.beam(n,Vector3.BACK*.46,Vector3.FORWARD*.45,.034,"8d522a")
				g.world.facet(n,Vector3.FORWARD*.45,Vector3(.13,.13,.35),"95c642")
			else:
				var tint="d89a47"
				if tool.title=="Web sling": tint="f4eeee"
				if tool.title=="Stink pod": tint="b3db3f"
				g.world.facet(n,Vector3.ZERO,Vector3.ONE*(.42 if pod else .23),tint)
			g.shots.append({"kind":tool.title,"body":n,"v":aim*(17 if pod else lerpf(18,45,power) if arrow else 31)+Vector3.UP*(4 if pod else 0),"life":1.45,"source":a.body.get_rid(),"owner":a.id,"pod":pod})
			a.cool=.72 if arrow or pod else .43
			if not arrow: g.swing_time=.32
			if pod:
				if tool.count>1: tool.count-=1
				else: consume(g,tool)
		"Lockpick set":
			g.closest_action()
			var b=g.action.get("b")
			if b and b.kind=="Door" and b.locked and not b.open:
				g.door(b,true)
				g.say("Lock bypassed")
				consume(g,tool)
			else: g.say("Stand beside a locked door")
		"Sword":
			a.cool=.46
			g.swing_time=.42
			if hit and start.distance_to(hit.position)<3.1:
				for rival in g.rules.players:
					if rival.body==hit.collider:
						g.hurt(rival,aim,2)
						g.impact=1
		"Shotgun":
			if not tool.loaded: reload_gun(g,tool); return
			tool.loaded-=1
			a.cool=.65
			g.impact=1
			var struck=[]
			for i in 7:
				var v=aim+Vector3.RIGHT.rotated(Vector3.UP,g.yaw)*(.026*(i-3))+Vector3.UP*.04*sin(i*2)
				query.to=start+v*23
				hit=space.intersect_ray(query)
				var end=hit.position if hit else query.to
				var tracer=g.world.beam(g.world,start,end,.014,"ffc265")
				g.get_tree().create_timer(.07).timeout.connect(tracer.queue_free)
				if not hit or hit.collider in struck: continue
				struck.append(hit.collider)
				for rival in g.rules.players:
					if rival.body==hit.collider: g.hurt(rival,aim,2 if start.distance_to(end)<12 else 1)
				for b in g.pieces:
					if b.node==hit.collider:
						if b.kind=="Dune buggy":
							g.damage_kart(b)
							break
						b.hp-=1
						if b.hp<=0: g.destroy(b)
						break
		"Rocket launcher":
			var round_node=g.world.ball(g.world,start,Vector3(.32,.32,.83),"db4832")
			round_node.quaternion=Quaternion(Vector3.FORWARD,aim)
			g.world.ball(round_node,Vector3.BACK*.32,Vector3(.78,.78,.42),"ffe4ae")
			g.shots.append({"body":round_node,"v":aim*36,"life":4.5,"source":a.body.get_rid(),"owner":a.id,"rocket":true})
			a.cool=.8
			g.impact=1
			consume(g,tool)
		"Shells":
			var gun=g.supply(a,"Shotgun")
			if gun: reload_gun(g,gun)
			else: g.say("Find a shotgun first")

func consume(g,tool):
	g.me.bag.remove_at(g.slot-g.TOOLS.size())
	g.select_slot(5)

func explode(g,hit):
	g.fx.play("blast",hit.position)
	var pos=hit.position
	var flash=g.world.ball(g.world,pos,Vector3.ONE*.25,"ff8631")
	flash.material_override=flash.material_override.duplicate()
	flash.material_override.emission_enabled=true
	flash.material_override.emission=Color(4,1.2,.1)
	var tween=g.create_tween()
	tween.tween_property(flash,"scale",Vector3.ONE*5,.13)
	tween.tween_property(flash,"scale",Vector3.ONE*.01,.23)
	tween.tween_callback(flash.queue_free)
	for b in g.pieces.duplicate():
		if b not in g.pieces: continue
		if b.kind=="Dune buggy":
			if b.node==hit.collider or b.pos.distance_to(pos)<3.1: g.damage_kart(b)
		elif b.node==hit.collider: g.destroy(b)
		elif b.pos.distance_to(pos)<3.1:
			b.hp-=2
			if b.hp<=0: g.destroy(b)
	for actor in g.rules.players:
		var away=actor.body.position+Vector3.UP-pos
		if away.length()<5:
			g.hurt(actor,away,3 if away.length()<2.1 else 1)
			if actor==g.me: g.impact=1
	for rock in g.world.deposits.duplicate():
		if hit.collider==rock.node or rock.pos.distance_to(pos)<2.8:
			remember_rock(rock,g.elapsed)
			g.world.deposits.erase(rock)
			g.world.boulders.erase(rock.pos)
			rock.node.queue_free()
			rock.model.queue_free()
			g.nav_dirty=true
	for i in g.world.trees.size():
		var tree=g.world.trees[i]
		if tree[2]<g.world.tree_hits(tree) and tree[0].distance_to(pos)<3:
			remember_tree(g.world,i,g.elapsed)
			g.world.fell(i)
	if hit.collider.collision_layer&2:
		var inside=pos-hit.normal*.06
		g.excavate(g.world.earth.tile(inside),floori(inside.y/3)*3)

func strike(g,shot,hit):
	var p=hit.position if hit else shot.body.position
	if shot.kind=="Stink pod": g.fx.play("stink",p)
	elif hit and shot.kind!="Pinecone": g.fx.play("punch",p,-6)
	if shot.kind=="Pinecone" and hit:
		explode(g,hit)
		return
	var cloud=shot.kind in ["Stink pod","Web sling","Pinecone"]
	if cloud:
		var tint="efefe8" if shot.kind=="Web sling" else "a5c83f" if shot.kind=="Stink pod" else "ed9e3d"
		for j in 10:
			var v=Vector3(cos(j*2.4),.2+sin(j),sin(j*2.4))
			var puff=g.world.facet(g.world,p,Vector3.ONE*.43,tint)
			var tween=g.create_tween()
			tween.tween_property(puff,"position",p+v*(1.6 if shot.kind=="Web sling" else 3.6),.38)
			tween.tween_property(puff,"scale",Vector3.ONE*.01,.48)
			tween.tween_callback(puff.queue_free)
	for a in g.rules.players:
		if a.id==shot.owner: continue
		var away=a.body.position+Vector3.UP-p
		if cloud and away.length()<(2.3 if shot.kind=="Web sling" else 4.5):
			if shot.kind=="Web sling": a.web=2.3
			elif shot.kind=="Stink pod": a.push=away.normalized()*17; a.web=.88
			else: g.hurt(a,away,2)
		elif hit and hit.collider==a.body: g.hurt(a,shot.v,2 if shot.kind=="Thorn bow" else 1)

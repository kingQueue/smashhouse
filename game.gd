extends Node3D

const World = preload("res://world.gd")
const Rules = preload("res://rules.gd")
const Hud = preload("res://hud.gd")
const COLORS = ["ed753a","39a8ae","ae5596","e3b43c"]
const ITEMS = ["Gold ingot","Emerald","Antique watch","Golden duck","Rare print","Ruby"]
const VALUES = [250,450,160,700,340,520]
const BUILD = ["Foundation","Wall","Window","Door","Alarm","Turret","Spring trap","Display","Roof"]
const COST = [4,2,2,3,2,4,2,2,3]
var world = World.new()
var warning_clip = AudioStreamWAV.load_from_file("res://art/alarm.wav")
var rules = Rules.new()
var cam = Camera3D.new()
var hud = Hud.new()
var state = "menu"
var me
var yaw = 0.0
var pitch = -0.31
var drops = []
var pieces = []
var prompt = ""
var notice = ""
var notice_time = 0.0
var action = {}
var sneak = false
var lock
var angle = 0.0
var target_angle = 0.0
var cursor = Vector3.ZERO
var preview
var selection = 0
var turn = 0
var build_center = Vector3.ZERO
var lamp = SpotLight3D.new()
var elapsed = 0.0
var event_index = 0
var events = [0,1,2,3]
var nav = AStarGrid2D.new()
var nav_dirty = true
var cave = Vector3(-38,0,5)
var bots = 3
var start_points = [Vector3(-22,0,22),Vector3(22,0,-22),Vector3(-22,0,-22),Vector3(22,0,22)]

func _ready():
	add_child(world)
	world.generate()
	add_child(cam)
	cam.current = true
	cam.far = 550
	cam.add_child(lamp)
	lamp.position.z = -3
	lamp.spot_range = 25
	lamp.spot_angle = 29
	lamp.light_energy = 5
	lamp.visible = false
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.game = self
	nav.region = Rect2i(-100,-100,201,201)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	events.shuffle()
	for p in start_points: cabin(p,-1)
	cabin(Vector3(0,0,-39),-1)
	cabin(Vector3(-4,0,39),-1)
	for i in 84:
		var p = world.at(randf_range(-76,76),randf_range(-76,76))
		if near_home(p,6)==null: drop(p,treasure() if i%3 else wood())
	for p in [Vector3(-21,0,29),Vector3(-18,0,27),Vector3(43,-4.5,27),Vector3(45,-4.5,25)]:
		drop(p,treasure())
	for i in 7:
		var rock = StaticBody3D.new()
		world.add_child(rock)
		rock.position = cave + Vector3(-sin(i*PI/6)*4,cos(i*PI/6)*4+1,0)
		world.box(rock,Vector3.ZERO,Vector3(2.4,2.5,7),"5b6664",true).rotation.z = i*0.2
	cam.position = Vector3(-31,6,35)
	cam.look_at(Vector3(-22,1.6,22))
	preview = world.box(self,Vector3.ZERO,Vector3.ONE,"72ffd0")
	preview.visible = false
	preview.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func start(count):
	if state!="menu": return
	for i in range(count+1):
		var a = rules.add_player(["You","Piper","Kit","Rowan"][i])
		var h = rules.homes[i]
		h.owner = i
		h.door.locked = true
		a.body = CharacterBody3D.new()
		add_child(a.body)
		a.body.position = h.pos + Vector3(0,0.2,5)
		a.body.floor_snap_length = 0.42
		var shape = CollisionShape3D.new()
		shape.shape = CapsuleShape3D.new()
		shape.shape.height = 1.85
		shape.shape.radius = 0.36
		shape.position.y = 0.93
		a.body.add_child(shape)
		a.model = world.person(a.body,COLORS[i])
		a.brain = 0.0
		a.path = []
		a.goal = {}
		a.push = Vector3.ZERO
		a.memory = []
		a.known = []
		a.walk = 0.0
		a.bag.append(wood(8))
		a.shield = 0.0
		for item in h.stash: drop(h.pos+Vector3(5,0,0),item)
		h.stash.clear()
		refresh(h)
	me = rules.players[0]
	state = "play"
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	say("Collect loot, then bring it through your teal door to the chest.",6)
	camera_update()

func say(s,t=2.6):
	notice = s
	notice_time = t

func treasure(i=-1):
	if i<0: i = randi()%6
	return {"title":ITEMS[i],"value":VALUES[i]}

func wood(amount=3):
	return {"title":"Timber","value":0,"count":amount}

func supply(a):
	for item in a.bag:
		if item.value==0: return item
	return null

func drop(p,item):
	var obj = Node3D.new()
	world.add_child(obj)
	obj.position = p
	if item.value:
		var base = Vector3(0,0.85,0)
		match item.title:
			"Golden duck":
				world.box(obj,base,Vector3(0.74,0.42,0.48),"ffbf33")
				world.box(obj,base+Vector3(0.24,0.33,0),Vector3.ONE*0.4,"ffe167")
				world.box(obj,base+Vector3(0.52,0.29,0),Vector3(0.2,0.1,0.31),"ed753a")
				world.box(obj,base+Vector3(0.31,0.38,0),Vector3(0.065,0.07,0.42),"233341")
			"Gold ingot":
				world.box(obj,base,Vector3(0.84,0.27,0.44),"ffbf33")
			"Rare print":
				world.box(obj,base,Vector3(0.8,0.9,0.1),"ffbf33")
				world.box(obj,base,Vector3(0.66,0.74,0.12),"275466")
				world.box(obj,base,Vector3(0.31,0.31,0.14),"ffbd5d").rotation.z=PI/4
			"Antique watch":
				world.box(obj,base,Vector3(0.25,0.89,0.16),"714432")
				world.box(obj,base,Vector3(0.47,0.47,0.19),"ffbf33")
				world.box(obj,base,Vector3(0.35,0.35,0.21),"fff3a6")
				world.box(obj,base+Vector3(0.04,0.05,0),Vector3(0.035,0.18,0.23),"233341").rotation.z=-0.6
			_:
				var gem=world.box(obj,base,Vector3.ONE*0.55,"18db9d" if item.title=="Emerald" else "dc325b")
				gem.rotation_degrees=Vector3(45,30,45)
		var beacon=world.box(obj,Vector3(0,0.18,0),Vector3(0.13,0.34,0.13),"ffd471")
		beacon.material_override.emission_enabled=true
		beacon.material_override.emission=Color("ffad10")
	else:
		for i in 3: world.box(obj,Vector3(0,0.16+i*0.24,0),Vector3(1.1,0.21,0.46),"ae6d43")
	drops.append({"pos":p,"item":item,"node":obj})

func pickup(a,d):
	if not d in drops: return
	if d.item.value==0 and supply(a)!=null: supply(a).count += d.item.count
	elif not rules.take(a,[d.item]):
		if a==me: say("Pack full")
		return
	drops.erase(d)
	d.node.queue_free()
	if a==me: say("Picked up "+d.item.title)

func near_home(p,r):
	for h in rules.homes:
		if Vector2(h.pos.x,h.pos.z).distance_to(Vector2(p.x,p.z))<r: return h
	return null

func cabin(p,id,starter=true):
	var h = {"pos":p,"owner":id,"stash":[],"door":null,"alarm":false,"disabled":false,"timer":0.0,"display":null}
	rules.homes.append(h)
	part(h,"Foundation",p,0)
	part(h,"Display",p,0)
	if starter:
		for side in 4:
			var dir = Vector3.BACK.rotated(Vector3.UP,side*PI/2)
			part(h,["Door","Window","Wall","Wall"][side],p+dir*3,side)
		part(h,"Roof",p,0)
	if id<0: h.stash.append(treasure())
	refresh(h)
	return h

func part(h,kind,p,rot):
	var body = StaticBody3D.new()
	world.add_child(body)
	body.position = p
	body.rotation.y = rot*PI/2
	var b = {"node":body,"home":h,"kind":kind,"pos":p,"hp":6 if kind=="Foundation" else 3,"locked":false,"open":false,"panel":null,"shape":null}
	pieces.append(b)
	nav_dirty = true
	match kind:
		"Foundation": world.box(body,Vector3(0,-0.095,0),Vector3(6.2,0.28,6.2),"754c35",true)
		"Wall","Window","Door":
			var gap = 0.0 if kind=="Wall" else 1.1
			for s in [-1,1]:
				world.box(body,Vector3(s*(3+gap)/2,1.5,0),Vector3(3-gap,3,0.22),"af643d",true)
				world.box(body,Vector3(s*2.92,1.5,0),Vector3(0.21,3.1,0.32),"52372b")
				for row in 7:
					world.box(body,Vector3(s*(3+gap)/2,0.31+row*0.4,0),Vector3(3-gap,0.035,0.24),"874629")
			world.box(body,Vector3(0,2.83,0),Vector3(6,0.36,0.32),"533626",true)
			if kind=="Window":
				world.box(body,Vector3(0,0.4,0),Vector3(2.2,0.8,0.3),"874629",true)
			if kind=="Door":
				h.door = b
				b.locked = h.owner>=0
				b.panel = world.box(body,Vector3(0,1.31,0),Vector3(2.15,2.62,0.16),"22696a",true)
				b.shape = body.get_child(-1)
				world.box(b.panel,Vector3(0.76,0,0),Vector3(0.16,0.16,0.29),"ffbf33")
		"Roof":
			for row in 6:
				world.box(body,Vector3(0,3.2+row*0.19,0),Vector3(5.9-row*1.02,0.195,6.03),"885037")
			world.box(body,Vector3(0,3.07,0),Vector3(6.8,0.14,6.8),"233943",true)
			for s in [-1,1]:
				world.box(body,Vector3(s*1.7,3.73,0),Vector3(3.73,0.22,6.9),"304956").rotation.z = -s*0.35
			world.box(body,Vector3(-1.95,4,1.4),Vector3(0.65,2.2,0.7),"755344")
		"Display":
			h.display = b
			world.box(body,Vector3(0,0.43,0),Vector3(1.6,0.8,0.9),"6b3720",true)
			world.box(body,Vector3(0,0.87,0),Vector3(1.68,0.11,0.96),"ffbf33")
			b.panel = world.box(body,Vector3(0,1.09,0),Vector3(0.8,0.32,0.56),"ffbf33")
		"Spring trap": world.box(body,Vector3(0,0.1,0),Vector3(1.4,0.15,1.4),"d99129")
		"Alarm","Turret":
			if kind=="Alarm" and warning_clip!=null:
				b.speaker=AudioStreamPlayer3D.new()
				b.speaker.stream=warning_clip
				b.speaker.unit_size=6
				b.speaker.max_distance=38
				b.speaker.volume_db=-9
				body.add_child(b.speaker)
			world.box(body,Vector3(0,0.72,0),Vector3(0.28,1.45,0.28),"324557",true)
			world.box(body,Vector3(0,1.53,0),Vector3(0.58,0.5,0.6),"df4933")
			if kind=="Turret": world.box(body,Vector3(0,1.5,0.54),Vector3(0.24,0.25,0.8),"263342")
	return b

func refresh(h):
	if h.display!=null: h.display.panel.visible = h.stash.size()>0

func door(b,opened):
	b.open = opened
	b.panel.visible = not opened
	b.shape.disabled = opened
	nav_dirty = true

func destroy(b):
	if not b in pieces: return
	var h = b.home
	pieces.erase(b)
	nav_dirty = true
	b.node.queue_free()
	for i in 4:
		var chip = RigidBody3D.new()
		world.add_child(chip)
		chip.position = b.pos + Vector3(randf_range(-1,1),1+i*0.5,randf_range(-1,1))
		world.box(chip,Vector3.ZERO,Vector3(0.75,0.25,0.4),"915637",true)
		chip.apply_central_impulse(Vector3(randf_range(-3,3),3,randf_range(-3,3)))
		get_tree().create_timer(3).timeout.connect(chip.queue_free)
	if b==h.door: h.door = null
	if b==h.display:
		h.display = null
		while h.stash.size()>0: drop(h.pos,h.stash.pop_back())
	if b.kind=="Foundation":
		for other in pieces.duplicate():
			if other.home==h: destroy(other)
		rules.homes.erase(h)
	elif b.kind in ["Wall","Window","Door"]:
		var walls = 0
		var roof
		for other in pieces:
			if other.home!=h: continue
			if other.kind in ["Wall","Window","Door"]: walls += 1
			if other.kind=="Roof": roof = other
		if walls<2 and roof!=null: destroy(roof)

func key(k):
	return Input.is_physical_key_pressed(k)

func _input(e):
	if state=="play" and e is InputEventMouseMotion:
		yaw -= e.relative.x*0.003
		pitch = clampf(pitch-e.relative.y*0.003,-1.12,0.16)
	if e is InputEventMouseButton and e.pressed:
		if state=="build":
			if e.button_index==1: place()
			if e.button_index==4: selection = posmod(selection-1,BUILD.size())
			if e.button_index==5: selection = (selection+1)%BUILD.size()
		elif state=="pack" and e.button_index==1:
			var slot = Vector2i((e.position-Vector2(255,190))/Vector2(154,83))
			var idx = slot.y*5+slot.x
			if Rect2(255,190,770,332).has_point(e.position) and idx<me.bag.size(): drop(me.body.position,me.bag.pop_at(idx))
		elif state=="play" and e.button_index==1: strike()
		elif state=="menu" and e.button_index==1:
			if e.position.y>=473 and e.position.y<=511 and e.position.x>=92 and e.position.x<476:
				bots=1+int((e.position.x-92)/128)
			else: start(bots)
	if not e is InputEventKey or not e.pressed or e.echo: return
	var k = e.physical_keycode
	if state=="menu":
		if k in [KEY_1,KEY_2,KEY_3]: bots = k-KEY_0
		if k in [KEY_ENTER,KEY_SPACE]: start(bots)
		return
	if state=="end":
		if k==KEY_ENTER: get_tree().reload_current_scene()
		return
	if k==KEY_ESCAPE:
		if state=="pause": state="play"
		elif state=="play": state="pause"
		else: state="play"
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if state=="pause" else Input.MOUSE_MODE_CAPTURED
		preview.visible = false
		return
	if state=="pause" or me.down>0: return
	if state=="pick":
		if k==KEY_E:
			if lock in pieces and absf(angle-target_angle)<0.2:
				door(lock,true)
				say("Lock opened")
				state="play"
			else: say("Pin slipped. Align the two marks.")
		return
	if k==KEY_I:
		state="play" if state=="pack" else "pack"
		preview.visible=false
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if state=="pack" else Input.MOUSE_MODE_CAPTURED
		return
	if state=="pack": return
	if k==KEY_B:
		state = "play" if state=="build" else "build"
		build_center = me.body.position
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if state=="build" else Input.MOUSE_MODE_CAPTURED
		preview.visible = state=="build"
		return
	if state=="build":
		if k==KEY_R: turn = (turn+1)%4
		if k>=KEY_1 and k<=KEY_9: selection = k-KEY_1
		return
	match k:
		KEY_E: interact()
		KEY_F: lamp.visible = not lamp.visible
		KEY_Q: strike(true)
		KEY_SPACE:
			if me.body.is_on_floor(): me.body.velocity.y = 6.7
		KEY_G:
			var p = me.body.position+Vector3.FORWARD.rotated(Vector3.UP,yaw)*2.5
			if near_home(p,7)==null and world.pits.size()<20:
				world.pits.append(Vector2(p.x,p.z))
				world.terrain()
				say("Dug a hollow")
		KEY_T:
			for tree in world.trees:
				if me.body.position.distance_to(tree[0])<3:
					if supply(me)!=null: supply(me).count+=2
					elif not rules.take(me,[wood(2)]): return
					tree[0].y -= 100
					for child in world.get_children():
						if child is MultiMeshInstance3D: child.multimesh.set_instance_transform(world.trees.find(tree),Transform3D(Basis.IDENTITY,tree[0]))
					say("Harvested 2 timber")
					return
			say("Stand beside a pine")

func camera_update():
	var p = me.body.position
	if state=="build":
		cam.position = build_center+Vector3(0,18,5)
		cam.look_at(build_center)
		var m = get_viewport().get_mouse_position()
		var hit = Plane(Vector3.UP,build_center.y).intersects_ray(cam.project_ray_origin(m),cam.project_ray_normal(m))
		if hit==null: return
		cursor = world.at(round(hit.x),round(hit.z))
		var h = near_home(cursor,5)
		var kind = BUILD[selection]
		if h!=null and kind in ["Door","Window","Wall"]: cursor = h.pos+Vector3.BACK.rotated(Vector3.UP,turn*PI/2)*3
		if h!=null and kind in ["Roof","Display"]: cursor = h.pos
		preview.position = cursor+Vector3.UP*0.4
		preview.rotation.y = turn*PI/2
		preview.mesh.size = Vector3(6,0.25,6) if selection==0 or selection==8 else (Vector3(6,1,0.32) if selection<=3 else Vector3.ONE)
		preview.material_override.albedo_color = Color(0.3,1,0.7,0.58) if can_place() else Color(1,0.3,0.15,0.55)
		return
	var focus = p + Vector3.UP*(1.04 if sneak else 1.56)
	var dest = focus + Vector3(0,0,4.7).rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
	var query = PhysicsRayQueryParameters3D.create(focus,dest,1,[me.body.get_rid()])
	var hit = get_world_3d().direct_space_state.intersect_ray(query)
	cam.position = dest if hit.is_empty() else hit.position.lerp(focus,0.09)
	if cam.position.distance_to(focus)>0.01: cam.look_at(focus)
	me.model.visible = cam.position.distance_to(focus)>0.78

func can_place():
	if cursor.distance_to(me.body.position)>16 or cursor.y< -0.2: return false
	if selection==0:
		if near_home(cursor,12)!=null: return false
		for x in [-3,3]:
			for z in [-3,3]:
				if absf(world.height(cursor.x+x,cursor.z+z)-cursor.y)>0.4: return false
		return true
	var h = near_home(cursor,5)
	if h==null or h.owner!=0: return false
	if selection==7 and h.display!=null: return false
	if selection==3 and h.door!=null: return false
	for b in pieces:
		if b.home!=h or b.kind=="Foundation": continue
		if selection==8:
			if b.kind=="Roof": return false
		elif b.kind!="Roof" and b.pos.distance_to(cursor)<0.8: return false
	return true

func place():
	if not can_place(): say("Use an empty spot on your claim or found a new home farther away"); return
	var stack = supply(me)
	if stack==null or stack.count<COST[selection]: say("Need more timber. Press T by a pine."); return
	stack.count -= COST[selection]
	if stack.count==0: me.bag.erase(stack)
	if selection==0: cabin(cursor,0,false)
	else:
		var h = near_home(cursor,5)
		part(h,BUILD[selection],cursor,turn)
		refresh(h)
	say("Built "+BUILD[selection])

func closest_action():
	var p = me.body.position
	var best = 2.65
	action = {}
	prompt = ""
	for d in drops:
		var dist = p.distance_to(d.pos)
		if dist<best:
			best = dist
			action = {"d":d}
			prompt = "E   Take "+d.item.title+("   $"+str(d.item.value) if d.item.value else "")
	for a in rules.players:
		if a.down>0 and a!=me and p.distance_to(a.body.position)<2:
			action = {"a":a}
			prompt = "E   Loot     Q   Revive"
			return
	for b in pieces:
		var dist = p.distance_to(b.pos)
		if b.kind=="Display" and dist<=2.0: dist*=0.5
		if b.kind=="Door" and b.open and dist>0.85: dist+=0.6
		if dist>best: continue
		var h = b.home
		var own = h.owner==0
		match b.kind:
			"Display":
				prompt = "E   Deposit valuables" if own else ("E   Claim cabin" if h.owner==-1 else "E   Steal   ·   %d items"%h.stash.size())
			"Door":
				prompt = "E   Close door" if b.open else ("E   Open" if own or not b.locked else "E   Pick lock     Q   Smash")
			"Alarm": prompt = "E   Reset alarm" if own else "E   Disable alarm"
			"Window": prompt = "E   Vault window"
			_: continue
		action = {"b":b}
		best = dist

func interact():
	closest_action()
	if action.has("d"): pickup(me,action.d)
	elif action.has("a"): rules.take(me,action.a.bag)
	elif action.has("b"):
		var b = action.b
		var h = b.home
		match b.kind:
			"Door":
				if b.open or not b.locked or h.owner==0: door(b,not b.open)
				else:
					state="pick"
					lock=b
					angle=0
					target_angle=randf_range(-2.7,2.7)
			"Display":
				if h.owner==-1:
					h.owner=0
					if h.door!=null: h.door.locked=true
					say("Cabin claimed")
				elif h.owner==0:
					say("Banked at home" if rules.deposit(me,h) else "Find gold to deposit")
				else: say("Stolen! Take it home." if rules.take(me,h.stash) else "Empty display or pack full")
				refresh(h)
			"Window":
				var dir = (b.pos-h.pos).normalized()
				me.body.position = b.pos+dir*(-1.25 if (me.body.position-b.pos).dot(dir)>0 else 1.25)+Vector3.UP*0.25
			"Alarm":
				h.disabled = h.owner!=0
				h.alarm = false
				say("Alarm disabled" if h.disabled else "Alarm armed")

func hurt(a,dir):
	if a.down>0 or a.shield>0: return
	a.hp -= 1
	a.shield=0.7
	a.push = dir.normalized()*8
	a.body.velocity.y = 3
	if a.hp<=0:
		a.down=5
		if a==me:
			state="play"
			preview.visible=false
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func strike(smash=false):
	if me.down>0 or me.cool>0: return
	var p = me.body.position
	var forward = Vector3.FORWARD.rotated(Vector3.UP,yaw)
	me.cool=0.46
	if smash:
		closest_action()
		if action.has("a"):
			action.a.down=0
			action.a.hp=3
			return
		var query = PhysicsRayQueryParameters3D.create(p+Vector3.UP,p+Vector3.UP+forward*3,1,[me.body.get_rid()])
		var hit = get_world_3d().direct_space_state.intersect_ray(query)
		for b in pieces:
			if hit.get("collider")==b.node:
				b.hp -= 1
				say("%s   ·   %d strength left"%[b.kind,b.hp])
				if b.hp<=0: destroy(b)
				return
		var h = near_home(p,4)
		if h!=null:
			for b in pieces:
				if b.home==h and b.kind=="Foundation":
					b.hp-=1
					say("Foundation   ·   %d strength left"%b.hp)
					if b.hp<=0: destroy(b)
					return
	else:
		if key(KEY_SHIFT): me.push=forward*10
		for a in rules.players:
			var delta = a.body.position-p
			if a!=me and delta.length()<2.6 and delta.normalized().dot(forward)>0.15: hurt(a,delta)

func cell(p):
	return Vector2i(roundi(p.x),roundi(p.z))

func update_grid():
	nav.fill_solid_region(nav.region,false)
	for b in pieces:
		if b.kind in ["Wall","Window","Door"]:
			for i in range(-3,4):
				if b.kind=="Door" and i==0: continue
				nav.set_point_solid(cell(b.pos+b.node.basis.x*i))
		if b.kind in ["Display","Alarm","Turret"]: nav.set_point_solid(cell(b.pos))
	nav_dirty=false

func decide(a):
	var p = a.body.position
	var best = -INF
	var goal = {}
	var cash = 0
	for item in a.bag: cash+=item.value
	for h in rules.homes:
		if h.owner==a.id or h.pos.distance_to(p)<24 or rules.left<=60:
			if not h in a.known: a.known.append(h)
	for h in a.known.duplicate():
		if not h in rules.homes: a.known.erase(h); continue
		var distance = p.distance_to(h.pos)
		var value = 0
		if h.owner==a.id:
			if cash==0: continue
			value = 2000-distance
		elif h.owner==-1: value = 480-distance
		elif rules.score(h.owner)>0 and h.display!=null:
			value = 300+minf(350,rules.score(h.owner)*0.3)-distance*4
			if h.door!=null and not h.door.open: value-=65
			if h.alarm: value-=150
			if h.pos.distance_to(p)<10 and h.disabled==false:
				for defense in pieces:
					if defense.home==h and defense.kind=="Turret": value-=100
			if h.pos in a.memory and distance>4: value-=650
		else: continue
		if value>best:
			best=value
			goal={"h":h,"pos":h.pos+Vector3.BACK}
	for d in drops:
		var dist = d.pos.distance_to(p)
		if dist>25 or d.item.value<=0 or a.bag.size()>=20: continue
		var value = d.item.value-dist*6
		if value>best:
			best=value
			goal={"d":d,"pos":d.pos}
	if goal.is_empty():
		if a.goal.has("roam") and p.distance_to(a.goal.pos)>2 and not a.path.is_empty(): return
		goal={"roam":true,"pos":Vector3(randi_range(-48,48),0,randi_range(-48,48))}
		a.memory.clear()
	if goal.has("h") and goal.h.door!=null:
		goal.pos = goal.h.pos+(goal.h.door.pos-goal.h.pos).normalized()
	if nav_dirty: update_grid()
	a.goal=goal
	var start_cell = cell(p).clamp(Vector2i(-100,-100),Vector2i(100,100))
	var dest = cell(goal.pos)
	if not nav.is_in_boundsv(dest): return
	a.path = Array(nav.get_id_path(start_cell,dest,true))
	if a.path.size()>1: a.path.pop_front()

func bot_move(a):
	var p = a.body.position
	if a.brain<=0:
		decide(a)
		a.brain=randf_range(0.65,1.1)
	if a.cool<=0:
		for other in rules.players:
			if a!=other and other.down>0 and p.distance_to(other.body.position)<1.6:
				if rules.take(a,other.bag): a.cool=0.8
				break
			if a!=other and other.down<=0 and p.distance_to(other.body.position)<1.85 and (other!=me or not sneak or p.distance_to(other.body.position)<1):
				hurt(other,other.body.position-p)
				a.cool=1.0
				break
	var goal = a.goal
	if goal.has("d") and goal.d in drops and p.distance_to(goal.pos)<1.9:
		pickup(a,goal.d)
		a.brain=0
	for base in rules.homes:
		if base.door!=null and not base.door.open and p.distance_to(base.door.pos)<1.65:
			var h = base
			if h.owner!=a.id and h.door.locked:
				if not a.has("picking"): a.picking=elapsed+2.2
				if elapsed<a.picking: return Vector3.ZERO
				a.erase("picking")
			door(h.door,true)
			a.brain=0
	if goal.has("h") and goal.h in rules.homes:
		var h = goal.h
		if p.distance_to(h.pos)<2.3:
			if h.owner==-1:
				h.owner=a.id
				if h.door!=null: h.door.locked=true
			elif h.owner==a.id:
				rules.deposit(a,h)
				if h.door!=null and h.door.open: door(h.door,false)
				fortify(a,h)
			else:
				if rules.take(a,h.stash) and h.owner==0: say(a.title+" stole from your home!")
				a.memory.append(h.pos)
			refresh(h)
			a.brain=0
	while not a.path.is_empty():
		var v = a.path[0]
		var dir = Vector3(v.x-p.x,0,v.y-p.z)
		if dir.length()>0.38: return dir.normalized()
		a.path.pop_front()
	return Vector3.ZERO

func movement(a,dt):
	var body = a.body
	var dir = Vector3.ZERO
	var speed = 5.0
	if a.down<=0:
		if a==me:
			if state=="play":
				dir = input_dir().rotated(Vector3.UP,yaw)
				speed = 2.3 if sneak else (8.0 if key(KEY_SHIFT) else 5.0)
		else: dir=bot_move(a)
	a.shield=maxf(0,a.shield-dt)
	a.brain-=dt
	a.push=a.push.move_toward(Vector3.ZERO,dt*19)
	body.velocity.x=dir.x*speed+a.push.x
	body.velocity.z=dir.z*speed+a.push.z
	if body.position.y<world.WATER:
		body.velocity.y = -3 if (a==me and key(KEY_CTRL)) or (a!=me and a.goal.has("d")) else 2
	else: body.velocity.y-=dt*19
	body.move_and_slide()
	body.position.x=clampf(body.position.x,-245,245)
	body.position.z=clampf(body.position.z,-245,245)
	if body.position.y< -18: respawn(a)
	if dir.length()>0.1:
		a.model.rotation.y=lerp_angle(a.model.rotation.y,atan2(-dir.x,-dir.z),0.25)
	a.walk+=dt*speed*2.2
	var stride = sin(a.walk)*0.56*dir.length()
	a.model.get_node("legL").rotation.x=stride
	a.model.get_node("legR").rotation.x=-stride
	a.model.get_node("armL").rotation.x=-stride
	a.model.get_node("armR").rotation.x=stride
	a.model.scale.y=0.66 if a==me and sneak else 1.0
	a.model.rotation.z=1.45 if a.down>0 else 0.0

func input_dir():
	return Vector3(int(key(KEY_D))-int(key(KEY_A)),0,int(key(KEY_S))-int(key(KEY_W))).normalized()

func respawn(a):
	var h=rules.respawn_home(a)
	a.body.position = h.pos+Vector3(0,0.3,5) if h!=null else Vector3(randf_range(-12,12),0.5,randf_range(-12,12))
	a.body.velocity=Vector3.ZERO
	a.brain=0

func defenses(dt):
	for h in rules.homes: h.timer-=dt
	for b in pieces:
		var h=b.home
		if not b.kind in ["Alarm","Turret","Spring trap"]: continue
		if b.has("speaker"):
			if h.alarm and not h.disabled:
				if not b.speaker.playing: b.speaker.play()
			elif b.speaker.playing: b.speaker.stop()
		for a in rules.players:
			if a.id==h.owner or a.down>0: continue
			var v=a.body.position-b.pos
			if b.kind=="Spring trap" and v.length()<1.15 and a.shield<=0:
				a.body.velocity.y=13
				a.shield=1
			if h.disabled: continue
			if b.kind=="Alarm" and v.length()<5:
				h.alarm=true
				if a==me: say("ALARM   /   E at the red sensor to disable",0.6)
			if b.kind=="Turret" and v.length()<8 and h.timer<=0 and (h.alarm or v.length()<4):
				h.timer=1.4
				hurt(a,v)

func event(index):
	match index:
		0:
			drop(Vector3.ZERO,treasure(3))
			say("Rare golden duck at the center of the valley",5)
		1:
			for b in pieces.duplicate():
				if b.kind in ["Wall","Window"] and randf()<0.35: destroy(b)
			say("Earthquake! Check your walls.",5)
		2:
			for i in 5: drop(Vector3(i-2,0,-10),treasure())
			world.box(world,Vector3(0,1,-13),Vector3(9,0.3,2),"c3d7d3").rotation.z=0.18
			world.box(world,Vector3(0,1,-13),Vector3(1.6,1.7,6),"b84e2f")
			say("Cargo crash just north of center",5)
		3:
			for i in 4: drop(cave+Vector3(0,0,i),treasure())
			say("Treasure exposed at the western rock arch",5)

func _physics_process(dt):
	if state in ["menu","pause","end"]: return
	if rules.left<=dt:
		rules.left=0
		state="end"
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		preview.visible=false
		return
	elapsed+=dt
	var before = rules.left
	for a in rules.players:
		if a.down>0 and a.down<=dt: respawn(a)
	rules.tick(dt)
	if before>450 and rules.left<=450:
		world.light(true)
		say("Nightfall    /    F for flashlight")
	if before>60 and rules.left<=60: say("Final minute! All properties revealed.",5)
	if event_index<4 and elapsed>=150*(event_index+1):
		event(events[event_index])
		event_index+=1
	notice_time-=dt
	sneak=state=="play" and key(KEY_CTRL)
	if state=="build":
		build_center+=input_dir()*dt*10
		build_center=me.body.position+(build_center-me.body.position).limit_length(14)
	if state=="pick":
		angle=clampf(angle+input_dir().x*dt*2.4,-PI,PI)
		if not lock in pieces or lock.pos.distance_to(me.body.position)>3: state="play"
	defenses(dt)
	for a in rules.players: movement(a,dt)
	camera_update()
	closest_action()
	for d in drops:
		if d.item.value: d.node.rotation.y+=dt*1.8


func fortify(a,h):
	var wood_stack=supply(a)
	if wood_stack==null: return
	for i in [4,5,6]:
		if wood_stack.count<COST[i]: continue
		var exists=false
		for b in pieces:
			if b.home==h and b.kind==BUILD[i]: exists=true
		if exists: continue
		var offset=[Vector3(2,0,2),Vector3(-2,0,2),Vector3(0,0,2)][i-4]
		part(h,BUILD[i],h.pos+offset,0)
		wood_stack.count-=COST[i]
		if wood_stack.count==0: a.bag.erase(wood_stack)
		return

func _exit_tree():
	for h in rules.homes:
		h.door=null
		h.display=null
	for a in rules.players:
		a.goal.clear()


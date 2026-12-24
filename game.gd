extends Node3D

const World = preload("res://world.gd")
const Rules = preload("res://rules.gd")
const Hud = preload("res://hud.gd")
const COLORS = ["ed753a","39a8ae","ae5596","e3b43c"]
const ITEMS = ["Gold ingot","Emerald","Antique watch","Golden duck","Rare print","Ruby"]
const VALUES = [250,450,160,700,340,520]
const BUILD = ["Foundation","Wall","Window","Door","Alarm","Turret","Spring trap","Display","Roof","Bridge","Deck","Stairs","Lantern","Fence","Campfire","Planter","Sign"]
const COST = [4,2,2,3,2,4,2,2,3,2,3,2,2,2,3,1,1]
const SPRINT=10.4
const JUMP=8.5
const GRAVITY=16.2
const KEEP_OUT=12.0
var held
var draw_amount=0.0
var swing_time=0.0
var riding
var level=0
var posts=[]
var next_style=0
var finish_index=0
const FINISHES=[0,1,3,4]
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
const TOOLS=["Axe","Torch","Shovel","Hammer"]
const TABS=["Wood","Stone","Brick","Traps","Decorations"]
const STRUCTURES=[0,1,2,3,8,9,10,11,7]
const MATERIALS=[0,3,1]
var tab=0
var slot=0
var selected_name=""
var carried
var removable
var glow=StandardMaterial3D.new()
var span=6.0
var edge=null
var edge_turn=0
var owns_new=false
var bridge_valid=false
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
	glow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color=Color(1,0.44,0.12,0.55)
	add_child(world)
	world.generate()
	add_child(cam)
	cam.current = true
	cam.far = 550
	lamp.position.z = -0.5
	lamp.spot_range = 25
	lamp.spot_angle = 29
	lamp.light_energy = 5
	lamp.visible = false
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.game = self
	nav.region = Rect2i(-200,-200,401,401)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	events.shuffle()
	cabin(start_points[0],-1)
	for i in 7:
		var rock_pos=cave + Vector3(-sin(i*PI/6)*4,cos(i*PI/6)*4+1,0)
		var arch=world.stone(rock_pos,Vector3(3.8,3.8,6),false)
		arch.rotation.y=0
		arch.create_trimesh_collision()
	cam.position = Vector3(-31,6,35)
	cam.look_at(Vector3(-22,1.6,22))
	preview = world.box(self,Vector3.ZERO,Vector3.ONE,"72ffd0")
	preview.visible = false
	preview.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func start(count):
	if state!="menu": return
	for i in range(1,count+1): cabin(start_points[i],-1)
	cabin(Vector3(-78,0,62),-1)
	distribute()
	for i in range(count+1):
		var a = rules.add_player(["You","Piper","Kit","Rowan"][i])
		var h = rules.homes[i]
		h.owner = i
		h.flag.get_child(2).material_override=world.paint(COLORS[i])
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
		a.checkpoint=a.body.position
		a.slow=0
		a.escape=Vector3.ZERO
		if i==0:
			me=a
			equip(a)
		a.shield = 0.0
		h.flag.visible=true
		h.stash.clear()
		refresh(h)
	me = rules.players[0]
	state = "play"
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	say("Wheel selects gear. E uses it. Right-click interacts. B builds.",6)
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
	var obj=item_model(item)
	world.add_child(obj)
	obj.position=p
	drops.append({"pos":p,"item":item,"node":obj})

func item_model(item):
	var obj=Node3D.new()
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
	return obj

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
	h.style=next_style%5 if starter else FINISHES[finish_index]
	h.has_wing=starter and h.style in [2,3]
	next_style+=1
	rules.homes.append(h)
	part(h,"Foundation",p,0)
	part(h,"Display",p,0)
	if starter:
		for side in 4:
			var dir = Vector3.BACK.rotated(Vector3.UP,side*PI/2)
			var design=["Door","Window","Wall","Wall"]
			if h.style in [2,3]: design[2]="Passage"
			if h.style==4: design[3]="Window"
			part(h,design[side],p+dir*3,side)
		part(h,"Roof",p,0)
	if id<0: h.stash.append(treasure())
	refresh(h)
	return h

func part(h,kind,p,rot,style_override=-1,length=6.0):
	var style=h.style if style_override<0 else style_override
	var body = StaticBody3D.new()
	world.add_child(body)
	body.position = p
	body.rotation.y = rot*PI/2
	var b = {"built":owns_new,"node":body,"home":h,"kind":kind,"pos":p,"hp":6 if kind=="Foundation" else 3,"locked":false,"open":false,"panel":null,"shape":null}
	b.length=length
	b.style=style
	b.rotation=rot
	b.anchor=null
	pieces.append(b)
	var surface=["b87a49","aa503d","dedbc3","797d86","548367"][style]
	var trim=["6f422e","753624","6f7373","454956","335345"][style]
	nav_dirty = true
	match kind:
		"Bridge":
			world.bridge(body,length,surface,trim,style)
		"Deck":
			world.box(body,Vector3(0,-0.065,0),Vector3(6,0.24,6),trim,true)
			for i in 12: world.box(body,Vector3(0,0.061,i*0.5-2.75),Vector3(6,0.04,0.474),surface)
			if p.y>1:
				for side in [-1,1]:
					for z in [-2.8,2.8]: world.box(body,Vector3(side*2.8,-1.5,z),Vector3(0.22,3,0.22),trim,true)
		"Lantern","Fence","Campfire","Planter","Sign":
			world.decorate(body,kind)
		"Stairs":
			for i in 15:
				world.box(body,Vector3(0,0.2*i+0.085,2.8-i*0.4),Vector3(2.5,0.17,0.41),surface)
			var slope=CollisionShape3D.new()
			slope.shape=BoxShape3D.new()
			slope.shape.size=Vector3(2.5,0.17,6.71)
			slope.position.y=1.52
			slope.rotation.x=atan(0.5)
			body.add_child(slope)
		"Foundation":
			h.flag=world.flag(body,COLORS[maxi(h.owner,0)])
			h.flag.visible=h.owner>=0
			if h.has_wing: world.extension(body,style)
			world.box(body,Vector3(0,-0.095,0),Vector3(6.2,0.28,6.2),surface,true)
			for i in 12: world.box(body,Vector3(0,0.052,i*0.5-2.75),Vector3(6,0.035,0.48),surface)
		"Wall","Window","Door","Passage":
			if length!=6.0 or (kind=="Wall" and edge!=null and owns_new):
				world.parapet(body,length,surface,trim,style)
				return b
			var gap = 0.0 if kind=="Wall" else 1.1
			var color=["a85b36","974b37","dfdccd","81796a","48645b"][style]
			for s in [-1,1]:
				world.box(body,Vector3(s*(3+gap)/2,1.5,0),Vector3(3-gap,3,0.22),color,true)
				world.box(body,Vector3(s*2.92,1.5,0),Vector3(0.21,3.1,0.32),"52372b")
				var rows=12 if style==1 else 7
				for row in rows:
					var rise=3.0/rows
					var seam="c5b8a4" if style in [1,3] else "59382d"
					world.box(body,Vector3(s*(3+gap)/2,0.18+row*rise,0),Vector3(3-gap,0.026,0.24),seam)
					if style in [1,3]:
						var block=0.65 if style==1 else 1.05
						var x=gap+block*(0.5 if row%2==0 else 1.0)
						while x<2.97:
							world.box(body,Vector3(s*x,0.18+(row+0.5)*rise,0),Vector3(0.029,rise,0.24),seam)
							x+=block
			world.box(body,Vector3(0,2.83,0),Vector3(6,0.36,0.32),"533626",true)
			if kind=="Window":
				world.box(body,Vector3(0,0.82,0),Vector3(2.5,0.12,0.52),trim)
				world.box(body,Vector3(0,0.4,0),Vector3(2.2,0.8,0.3),"874629",true)
			if kind=="Door":
				h.door = b
				b.locked = h.owner>=0
				b.panel = world.box(body,Vector3(0,1.31,0),Vector3(2.15,2.62,0.16),"22696a",true)
				b.shape = body.get_child(-1)
				world.box(b.panel,Vector3(0.76,0,0),Vector3(0.16,0.16,0.29),"ffbf33")
		"Roof":
			if style==2:
				world.box(body,Vector3(0,3.1,0),Vector3(6.5,0.22,6.5),"4c5a5b",true)
				for row in 10: world.box(body,Vector3(0,3.22,row*0.64-2.88),Vector3(6.49,0.036,0.06),"829092")
				return b
			for row in 6:
				world.box(body,Vector3(0,3.2+row*0.19,0),Vector3(5.9-row*1.02,0.195,6.03),"885037")
			world.box(body,Vector3(0,3.07,0),Vector3(6.8,0.14,6.8),"233943",true)
			for s in [-1,1]:
				world.box(body,Vector3(s*1.7,3.73,0),Vector3(3.73,0.22,6.9),["b74d32","5b6771","63695d","79533c","773e37"][style]).rotation.z = -s*0.35
				for ridge in 12:
					world.box(body,Vector3(s*1.7,3.86,-3.26+ridge*0.59),Vector3(3.71,0.047,0.055),"482c1e" if style==3 else "394248").rotation.z=-s*0.35
			for face in [-1,1]:
				for side in [-1,1]:
					world.box(body,Vector3(side*1.7,3.73,face*3.47),Vector3(3.83,0.26,0.16),"553324").rotation.z=-side*0.35
				world.box(body,Vector3(0,3.65,face*3.04),Vector3(0.17,1.23,0.17),"603b26")
			world.box(body,Vector3(-1.95,5.05,1.4),Vector3(0.88,0.23,0.92),"654439")
			world.box(body,Vector3(-1.95,4,1.4),Vector3(0.65,2.2,0.7),"755344")
		"Display":
			h.display = b
			world.box(body,Vector3(0,0.43,0),Vector3(1.6,0.8,0.9),trim,true)
			world.box(body,Vector3(0,0.87,0),Vector3(1.68,0.11,0.96),"ffbf33")
			b.panel = world.box(body,Vector3(0,1.09,0),Vector3(0.8,0.32,0.56),"ffbf33")
		"Spring trap": world.box(body,Vector3(0,0.08,0),Vector3(1.4,0.15,1.4),"d99129",true)
		"Alarm","Turret":
			if kind=="Alarm" and warning_clip!=null and DisplayServer.get_name()!="headless":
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
	if h.has("flag"): h.flag.visible=h.owner>=0
	if h.display!=null: h.display.panel.visible = h.stash.size()>0

func door(b,opened):
	b.open = opened
	b.panel.visible = not opened
	b.shape.disabled = opened
	nav_dirty = true

func destroy(b):
	if not b in pieces: return
	if removable==b: set_highlight(null)
	var h = b.home
	pieces.erase(b)
	if b.kind=="Bridge":
		for child in pieces.duplicate():
			if child.anchor==b.node: destroy(child)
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
	elif b.kind in ["Wall","Window","Door"] and b.anchor==null:
		var walls = 0
		var roof
		for other in pieces:
			if other.home!=h: continue
			if other.kind in ["Wall","Window","Door"]: walls += 1
			if other.kind=="Roof": roof = other
		if walls<2 and roof!=null: destroy(roof)
	if h in posts and not pieces.any(func(other): return other.home==h):
		posts.erase(h)

func key(k):
	return Input.is_physical_key_pressed(k)

func _input(e):
	if state in ["play","build"] and e is InputEventMouseMotion:
		yaw -= e.relative.x*0.003
		pitch = clampf(pitch-e.relative.y*0.003,-1.12,0.16)
	if e is InputEventMouseButton and e.pressed:
		if state=="catalog" and e.button_index==1:
			hud.catalog_click(e.position)
		elif state in ["play","build"] and me.down<=0:
			if e.button_index in [4,5]:
				select_slot(slot+(1 if e.button_index==5 else -1))
			elif state=="build":
				if e.button_index==1: place()
				if e.button_index==2: open_catalog()
			elif e.button_index==2: interact()
			elif e.button_index==1 and riding==null: strike()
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
	if riding!=null:
		if k==KEY_E and slot==1: use_tool()
		return
	if k==KEY_B:
		if state=="catalog": close_catalog()
		else: open_catalog()
		return
	if state=="catalog": return
	if k==KEY_F:
		remove_target()
		return
	if k>=KEY_1 and k<=KEY_9:
		select_slot(mini(k-KEY_1,TOOLS.size()+me.bag.size()-1))
		return
	if state=="build":
		if k==KEY_E: use_tool()
		if k==KEY_PAGEUP: level=mini(10,level+1)
		if k==KEY_PAGEDOWN: level=maxi(0,level-1)
		if k==KEY_R: turn=(turn+1)%4
		return
	match k:
		KEY_E: use_tool()
		KEY_G: drop_selected()
		KEY_Q: strike(true)
		KEY_SPACE:
			if me.body.is_on_floor() and me.body.position.y>=World.WATER: me.body.velocity.y=JUMP

func camera_update():
	var p = me.body.position
	var focus = p + Vector3.UP*(1.04 if sneak else 1.56) + Vector3.RIGHT.rotated(Vector3.UP,yaw)*draw_amount*0.92
	var dest = focus + Vector3(0,0,4.7).rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
	var query = PhysicsRayQueryParameters3D.create(focus,dest,1,[me.body.get_rid()])
	var hit = get_world_3d().direct_space_state.intersect_ray(query)
	cam.position = dest if hit.is_empty() else hit.position.lerp(focus,0.09)
	if cam.position.distance_to(focus)>0.01: cam.look_at(focus)
	me.model.visible = cam.position.distance_to(focus)>0.78
	if state=="build":
		var aim=-cam.global_basis.z
		var ahead=Vector3.FORWARD.rotated(Vector3.UP,yaw)
		var reach=clampf(1.6/maxf(-aim.y,0.1),2.2,15.0)
		var point=p+ahead*reach
		cursor=world.at(round(point.x),round(point.z))
		snap_build()
		var rot=edge_turn if edge!=null else turn
		preview.rotation.y=rot*PI/2
		preview.position=cursor+Vector3.UP*0.16
		var dims=Vector3.ONE
		match selection:
			0,8,10:
				dims=Vector3(6,0.24,6)
				if selection==8: preview.position.y+=3
			1,2,3:
				dims=Vector3(span,3,0.21)
				preview.position.y+=1.34
			9: dims=Vector3(2.6,0.22,maxf(span,0.08))
			11: dims=Vector3(2.5,0.4,6)
			13: dims=Vector3(3,1,0.2)
		preview.mesh.size=dims
		preview.material_override.albedo_color=Color(0.3,1,0.7,0.58) if can_place() else Color(1,0.3,0.15,0.55)
		preview.visible=true

func closest_action():
	var p = me.body.position
	if riding!=null:
		action.clear()
		prompt="RMB   Step ashore"
		return
	for boat in world.boats:
		if p.distance_to(boat.position)<4.3:
			prompt="RMB   Board skiff"
			action={"boat":boat}
			return
	var best = 2.65
	action = {}
	prompt = ""
	for d in drops:
		var dist = p.distance_to(d.pos)
		if dist<best:
			best = dist
			action = {"d":d}
			prompt = "RMB   Take "+d.item.title+("   $"+str(d.item.value) if d.item.value else "")
	for a in rules.players:
		if a.down>0 and a!=me and p.distance_to(a.body.position)<2:
			action = {"a":a}
			prompt = "RMB   Loot     Q   Revive"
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
				prompt = "RMB   Deposit valuables" if own else ("RMB   Claim cabin" if h.owner==-1 else "RMB   Steal   ·   %d items"%h.stash.size())
			"Door":
				prompt = "RMB   Close door" if b.open else ("RMB   Open" if own or not b.locked else "RMB   Pick lock     Q   Smash")
			"Alarm": prompt = "RMB   Reset alarm" if own else "RMB   Disable alarm"
			"Window": prompt = "RMB   Vault window"
			_: continue
		action = {"b":b}
		best = dist

func interact():
	closest_action()
	if riding!=null: leave_boat(); return
	if action.has("boat"): riding=action.boat
	elif action.has("d"): pickup(me,action.d)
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
			riding=null
			state="play"
			preview.visible=false
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func strike(smash=false):
	if me.down>0 or me.cool>0 or riding!=null: return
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
	for p in world.boulders:
		if nav.is_in_boundsv(cell(p)): nav.set_point_solid(cell(p))
	for b in pieces:
		if b.pos.y>1.0 or not nav.is_in_boundsv(cell(b.pos)): continue
		if b.kind in ["Wall","Window","Door"]:
			var steps=floori(b.length/2)
			for i in range(-steps,steps+1):
				if b.kind=="Door" and i==0: continue
				var tile=cell(b.pos+b.node.basis.x*i)
				if nav.is_in_boundsv(tile): nav.set_point_solid(tile)
		if b.kind in ["Display","Alarm","Turret"]: nav.set_point_solid(cell(b.pos))
	for h in rules.homes:
		if h.has_wing:
			nav.fill_solid_region(Rect2i(cell(h.pos)+Vector2i(-3,-9),Vector2i(7,7)),true)
	if world.crash:
		for x in range(-7,8):
			for z in range(-11,12):
				var p=Vector3(x,0,z).rotated(Vector3.UP,-0.45)
				if absf(p.x)<2.3 and absf(p.z)<9:
					nav.set_point_solid(Vector2i(5+x,-36+z))
	nav_dirty=false

func decide(a):
	var p = a.body.position
	var best = -INF
	var goal = {}
	var cash = 0
	for item in a.bag: cash+=item.value
	for h in rules.homes:
		if h.owner==a.id or h.pos.distance_to(p)<30 or rules.left<=60:
			if not h in a.known: a.known.append(h)
	for h in a.known.duplicate():
		if not h in rules.homes: a.known.erase(h); continue
		var distance = p.distance_to(h.pos)
		var value = 0
		if h.owner==a.id:
			if cash==0 or h.display==null: continue
			value = 2000-distance
		elif h.owner==-1: value = 480-distance
		elif rules.score(h.owner)>0 and h.display!=null:
			value = 300+minf(350,rules.score(h.owner)*0.3)-distance*4
			if h.door!=null and not h.door.open: value-=65
			if h.alarm: value-=150
			if h.pos.distance_to(p)<10 and h.disabled==false:
				for defense in pieces:
					if defense.home==h and defense.kind=="Turret": value-=100
			if h.pos in a.memory: continue
		else: continue
		if value>best and value>0:
			best=value
			goal={"h":h,"pos":h.pos+Vector3.BACK}
	for d in drops:
		var dist = d.pos.distance_to(p)
		if dist>43 or d.item.value<=0 or a.bag.size()>=20: continue
		var value = d.item.value-dist*6
		if value>best:
			best=value
			goal={"d":d,"pos":d.pos}
	if goal.is_empty():
		if a.goal.has("roam") and p.distance_to(a.goal.pos)>2 and not a.path.is_empty(): return
		goal={"roam":true,"pos":Vector3(randi_range(-130,130),0,randi_range(-130,130))}
		a.memory.clear()
	if goal.has("h") and goal.h.door!=null:
		goal.pos = goal.h.pos+(goal.h.door.pos-goal.h.pos).normalized()
	if nav_dirty: update_grid()
	a.goal=goal
	var start_cell = cell(p).clamp(Vector2i(-200,-200),Vector2i(200,200))
	var dest = cell(goal.pos)
	if not nav.is_in_boundsv(dest): return
	a.path = Array(nav.get_id_path(start_cell,dest,true))
	if a.path.size()>1: a.path.pop_front()

func bot_move(a):
	var p = a.body.position
	if a.brain<=0:
		if flat_dist(a.checkpoint,p)<0.9: a.slow+=1
		else: a.slow=0
		a.checkpoint=p
		if a.slow>=3:
			a.escape=Vector3.FORWARD.rotated(Vector3.UP,randf()*TAU)
			a.slow=0
			a.path.clear()
			a.brain=0.86
			return a.escape
		a.escape=Vector3.ZERO
		if supply(a)==null: chop(a)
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
	if a.escape!=Vector3.ZERO: return a.escape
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
		if dir.length()>0.38:
			if a.body.is_on_wall() and a.body.is_on_floor(): a.body.velocity.y=JUMP
			return dir.normalized()
		a.path.pop_front()
	return Vector3.ZERO

func movement(a,dt):
	var body = a.body
	var dir = Vector3.ZERO
	var speed = 5.0
	if a==me and riding!=null:
		steer(dt)
		return
	if a.down<=0:
		if a==me:
			if state in ["play","build"]:
				dir = input_dir().rotated(Vector3.UP,yaw)
				speed = 2.3 if sneak else (SPRINT if key(KEY_SHIFT) else 5.0)
		else:
			dir=bot_move(a)
			speed=SPRINT if a.path.size()>9 else 5.0
	a.shield=maxf(0,a.shield-dt)
	a.brain-=dt
	a.push=a.push.move_toward(Vector3.ZERO,dt*19)
	body.velocity.x=dir.x*speed+a.push.x
	body.velocity.z=dir.z*speed+a.push.z
	if a==me and body.position.y<World.WATER:
		swim(body,dt,key(KEY_SPACE))
	elif body.position.y<world.WATER:
		var dive=(a==me and key(KEY_CTRL)) or (a!=me and a.goal.has("d") and a.goal.pos.y<world.WATER and flat_dist(a.goal.pos,body.position)<2)
		body.velocity.y=-3.0 if dive else clampf((world.WATER-body.position.y)*6.0+1.0,1.0,6.0)
		if not dive and body.is_on_wall(): body.velocity.y=6.6
		body.velocity.x*=0.6
		body.velocity.z*=0.6
	else: body.velocity.y-=dt*GRAVITY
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
	if a==me: hands(dt)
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
	for h in rules.homes+posts: h.timer-=dt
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
				if a==me: say("ALARM   /   Right-click the red sensor to disable",0.6)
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
			world.aircraft()
			nav_dirty=true
			for i in 4: drop(Vector3(-7+i*8,0,-24-i%2*23),treasure())
			say("Cargo crash just north of center",5)
		3:
			for i in 4: drop(cave+Vector3(0,0,i),treasure())
			say("Treasure exposed at the western rock arch",5)

func _physics_process(dt):
	if state in ["menu","pause","end","catalog"]: return
	if rules.left<=dt:
		rules.left=0
		state="end"
		stop_alarms()
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		preview.visible=false
		return
	elapsed+=dt
	world.animate_wildlife(elapsed)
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
	if state=="pick":
		angle=clampf(angle+input_dir().x*dt*2.4,-PI,PI)
		if not lock in pieces or lock.pos.distance_to(me.body.position)>3: state="play"
	defenses(dt)
	for a in rules.players: movement(a,dt)
	camera_update()
	closest_action()
	if slot>=TOOLS.size()+me.bag.size() or selected_name!=slot_name(slot): select_slot(mini(slot,TOOLS.size()+me.bag.size()-1))
	target_piece()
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

func stop_alarms():
	for b in pieces:
		if b.has("speaker") and is_instance_valid(b.speaker):
			b.speaker.stop()
			b.speaker.stream=null

func _exit_tree():
	stop_alarms()
	for h in rules.homes+posts:
		h.door=null
		h.display=null
	for a in rules.players:
		a.goal.clear()


func distribute():
	# Sampling without replacement keeps the trip home significant.
	for center in World.LAKES:
		drop(world.at(center.x+6,center.y+4),treasure(3))
	for i in 1500:
		if drops.size()>=58: break
		var p=world.at(randf_range(-169,169),randf_range(-169,169))
		if p.y<0 or p.y>14 or near_home(p,19)!=null: continue
		var clear=true
		for d in drops:
			if d.pos.distance_to(p)<26: clear=false; break
		for rock in world.boulders:
			if rock.distance_to(p)<3: clear=false; break
		if clear: drop(p,treasure())

func equip(a):
	var hand=a.model.get_node("armR")
	held=Node3D.new()
	hand.add_child(held)
	held.position=Vector3(0.36,-0.5,0)
	for i in 3:
		var barrel=MeshInstance3D.new()
		barrel.mesh=CylinderMesh.new()
		barrel.mesh.height=[0.38,0.14,0.02][i]
		barrel.mesh.top_radius=[0.064,0.117,0.1][i]
		barrel.mesh.bottom_radius=[0.064,0.087,0.1][i]
		barrel.position.z=[-0.05,-0.3,-0.38][i]
		barrel.rotation.x=-PI/2
		barrel.material_override=world.paint(["18242e","df8a22","fffbd2"][i])
		held.add_child(barrel)
	held.add_child(lamp)
	held.visible=false
	carried=Node3D.new()
	hand.add_child(carried)
	carried.position=held.position
	select_slot(0)

func slot_name(index):
	if index<TOOLS.size(): return TOOLS[index]
	var i=index-TOOLS.size()
	return me.bag[i].title if i<me.bag.size() else ""

func select_slot(index):
	slot=posmod(index,TOOLS.size()+me.bag.size())
	selected_name=slot_name(slot)
	if slot!=1: lamp.visible=false
	for obj in carried.get_children():
		carried.remove_child(obj)
		obj.queue_free()
	swing_time=0
	held.visible=slot==1
	carried.visible=slot!=1
	if slot>=TOOLS.size():
		var prop=item_model(me.bag[slot-TOOLS.size()])
		if me.bag[slot-TOOLS.size()].value>0: prop.get_child(-1).visible=false
		carried.add_child(prop)
		prop.scale=Vector3.ONE*0.48
		prop.position=Vector3(0,-0.29,-0.13)
	elif slot!=1:
		world.box(carried,Vector3(0,0,-0.17),Vector3(0.067,0.075,0.82),"935831")
		world.box(carried,Vector3(0,0,0.13),Vector3(0.08,0.09,0.24),"443034")
		if slot==0:
			world.box(carried,Vector3(0,0,-0.49),Vector3(0.13,0.28,0.16),"65737a")
			world.box(carried,Vector3(0,-0.18,-0.49),Vector3(0.08,0.15,0.26),"d6e2de")
		elif slot==2:
			world.ball(carried,Vector3(0,0,-0.7),Vector3(0.33,0.085,0.5),"9caeb4")
		else:
			world.box(carried,Vector3(0,0,-0.47),Vector3(0.23,0.44,0.23),"46535e")
			for s in [-1,1]: world.box(carried,Vector3(0,0.21*s,-0.47),Vector3(0.25,0.052,0.25),"a1b6b7")

func drop_selected():
	if slot<TOOLS.size(): return
	drop(me.body.position,me.bag.pop_at(slot-TOOLS.size()))
	select_slot(mini(slot,TOOLS.size()+me.bag.size()-1))

func use_tool():
	if me.down>0: return
	match slot:
		0: chop(me)
		1: lamp.visible=not lamp.visible
		2:
			var p=me.body.position+Vector3.FORWARD.rotated(Vector3.UP,yaw)*2.5
			if near_home(p,7)==null and world.pits.size()<20 and p.y>=World.WATER:
				swing_time=0.42
				world.pits.append(Vector2(p.x,p.z))
				world.terrain()
				say("Dug a hollow")
			else: say("Cannot dig here")
		3:
			swing_time=0.42
			strike(true)
		_:
			if selected_name=="Timber": open_catalog()
			else:
				closest_action()
				if action.has("b") and action.b.kind=="Display" and action.b.home.owner==0: interact()
				else: say("Deposit at your display or press G to drop")

func hands(dt):
	draw_amount=move_toward(draw_amount,1.0 if slot==1 else 0.0,dt*3.8)
	held.visible=slot==1 or draw_amount>0.01
	held.scale=Vector3.ONE*maxf(draw_amount,0.01)
	var arm=me.model.get_node("armR")
	arm.position.x=0.1
	if lamp.visible or swing_time>0: me.model.rotation.y=lerp_angle(me.model.rotation.y,yaw,0.32)
	swing_time=maxf(0,swing_time-dt)
	var target=1.22 if slot>=TOOLS.size() else 0.64
	carried.rotation.z=-0.32 if slot<TOOLS.size() else 0.0
	target=lerpf(target,1.54+pitch,draw_amount)
	arm.rotation.x=target+sin(swing_time/0.42*PI)*1.1
	held.rotation.x=pitch-arm.rotation.x

func swim(body,dt,stroke):
	var dir=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	var thrust=5.2 if stroke else 0.0
	body.velocity.x=dir.x*thrust
	body.velocity.z=dir.z*thrust
	body.velocity.y=move_toward(body.velocity.y,3.8 if stroke else -1.65,dt*16)
	if stroke and body.is_on_wall(): body.velocity.y=6.2

func open_catalog():
	state="catalog"
	preview.visible=false
	set_highlight(null)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func close_catalog():
	state="play"
	preview.visible=false
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func catalog_items():
	if tab==3: return [4,5,6]
	if tab==4: return [12,13,14,15,16]
	return STRUCTURES

func choose_piece(id):
	selection=id
	if tab<3: finish_index=FINISHES.find(MATERIALS[tab])
	state="build"
	turn=0
	level=maxi(0,roundi((me.body.position.y-maxf(0,world.height(me.body.position.x,me.body.position.z)))/3))
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	camera_update()

func set_highlight(b):
	if removable==b: return
	if removable!=null and is_instance_valid(removable.node):
		for m in removable.node.find_children("*","MeshInstance3D",true,false): m.material_overlay=null
	removable=b
	if b!=null:
		for m in b.node.find_children("*","MeshInstance3D",true,false): m.material_overlay=glow

func target_piece():
	var result=null
	if state in ["play","build"] and me.down<=0 and riding==null:
		var origin=cam.global_position
		var query=PhysicsRayQueryParameters3D.create(origin,origin-cam.global_basis.z*11,1,[me.body.get_rid()])
		var hit=get_world_3d().direct_space_state.intersect_ray(query)
		if hit and hit.position.distance_to(me.body.position+Vector3.UP)<4.7:
			for b in pieces:
				if b.node==hit.collider and b.built and b.home.owner==0:
					result=b
					break
	set_highlight(result)

func remove_target():
	target_piece()
	var b=removable
	if b==null: return
	set_highlight(null)
	destroy(b)
	say("Removed "+b.kind)

func chop(a):
	if a.cool>0 or a.down>0: return
	var best=3.2
	var index=-1
	for i in world.trees.size():
		var tree=world.trees[i]
		var d=tree[0].distance_to(a.body.position)
		if tree[2]<3 and d<best:
			index=i
			best=d
	if index<0:
		if a==me: say("Stand within 3 m of a tree")
		return
	if supply(a)==null and a.bag.size()>=20:
		if a==me: say("Free a backpack slot first")
		return
	var tree=world.trees[index]
	a.cool=0.43
	if a==me:
		swing_time=0.42
		var v=tree[0]-a.body.position
		a.model.rotation.y=atan2(-v.x,-v.z)
	tree[2]+=1
	if tree[2]<3:
		if a==me: say("Tree   /   %d of 3 chops"%tree[2])
		return
	world.fell(index)
	if supply(a)!=null: supply(a).count+=8
	else: a.bag.append(wood(8))
	if a==me: say("Tree felled   +8 timber")

func steer(dt,direction=input_dir()):
	var move=direction.rotated(Vector3.UP,yaw)
	var dest=riding.position+move*dt*9
	if world.height(dest.x,dest.z)<World.WATER-0.18: riding.position=dest
	if move.length()>0: riding.rotation.y=atan2(-move.x,-move.z)
	me.body.position=riding.position+Vector3.UP*0.2
	me.body.velocity=Vector3.ZERO
	me.model.rotation.y=riding.rotation.y
	hands(dt)

func leave_boat():
	for dist in [1.5,2.5,3.5,4.5,5.5]:
		for i in 16:
			var p=riding.position+Vector3.FORWARD.rotated(Vector3.UP,i*PI/8)*dist
			p=world.at(p.x,p.z)
			if p.y>=-0.12:
				me.body.position=p+Vector3.UP*0.36
				riding=null
				return
	say("Move closer to a shore first")

func flat_dist(a,b):
	return Vector2(a.x-b.x,a.z-b.z).length()

func build_anchor(p):
	for h in rules.homes+posts:
		if absf(h.pos.y-p.y)<0.4 and flat_dist(h.pos,p)<=4.35: return h
	return null

func bridge_fit():
	bridge_valid=false
	var axis=Vector3.BACK.rotated(Vector3.UP,turn*PI/2)
	var linked=false
	for b in pieces:
		if b.kind!="Bridge" or b.rotation%2!=turn%2: continue
		for side in [-1,1]:
			var next=b.pos+axis*side*(3+b.length/2)
			if next.distance_to(cursor)<2.45:
				cursor=next
				linked=true
	if not linked and world.shore_height(cursor-axis*3)<World.WATER and world.shore_height(cursor+axis*3)<World.WATER:
		for side in [-1,1]:
			var test=cursor+axis*side*5
			if world.shore_height(test)>=World.WATER:
				cursor+=axis*side*2
				break
	var start=cursor-axis*3
	var wet_start=-1
	var wet_end=-1
	for i in 61:
		var p=start+axis*i*0.1
		if world.shore_height(p)<World.WATER:
			if wet_start<0: wet_start=i
			wet_end=i
		elif wet_start>=0: break
	if wet_start<0 or wet_end-wet_start<2: return
	var low=wet_start*0.1
	var high=wet_end*0.1
	for sign_z in [-1,1]:
		if sign_z<0 and wet_start==0: continue
		if sign_z>0 and wet_end==60: continue
		var wet=low if sign_z<0 else high
		var dry=wet+sign_z*0.1
		for i in 10:
			var mid=(wet+dry)*0.5
			if world.shore_height(start+axis*mid)<World.WATER: wet=mid
			else: dry=mid
		if sign_z<0: low=wet
		else: high=wet
	span=high-low
	cursor=start+axis*(low+high)/2
	bridge_valid=level==0 and (linked or low>0 or high<6 or world.shore_height(start)<-0.74 and world.shore_height(start)>-0.8)

func snap_build():
	edge=null
	span=6.0
	bridge_valid=false
	if selection==9:
		cursor.y=0
		bridge_fit()
		return
	if selection==1 and level==0:
		var closest=2.35
		var snap_point=cursor
		for b in pieces:
			if b.kind!="Bridge" or b.home.owner!=0: continue
			var local=b.node.to_local(cursor)
			if absf(local.z)>b.length/2+0.12: continue
			var sign_x=1 if local.x>0 else -1
			var d=absf(absf(local.x)-1.23)
			if d>=closest: continue
			closest=d
			edge=b
			edge_turn=(b.rotation+1)%4
			snap_point=b.node.to_global(Vector3(sign_x*1.23,0,0))
			span=b.length
		if edge!=null:
			cursor=snap_point
			return
	cursor.y=maxf(0,cursor.y)+3*level
	var h=build_anchor(cursor)
	if h!=null:
		if selection in [1,2,3]: cursor=h.pos+Vector3.BACK.rotated(Vector3.UP,turn*PI/2)*3
		if selection in [7,8]: cursor=h.pos
	if level>0:
		for b in pieces:
			if b.kind in ["Deck","Foundation","Roof","Wall","Window","Door"] and absf(b.pos.y+3-cursor.y)<0.2:
				if flat_dist(cursor,b.pos)<2.6 and selection==10: cursor=b.home.pos+Vector3.UP*3

func supported():
	if selection==9: return bridge_valid
	if edge!=null and selection==1: return edge in pieces
	var ground_y=world.height(cursor.x,cursor.z)
	if absf(ground_y-cursor.y)<0.45: return true
	for b in pieces:
		var dy=cursor.y-b.pos.y
		var dist=flat_dist(cursor,b.pos)
		if b.kind in ["Bridge","Deck","Foundation"] and absf(dy)<0.22:
			if dist<=3.15 or (selection in [9,10,11] and dist<=6.01): return true
		if absf(dy-3)<0.22:
			if b.kind in ["Wall","Window","Door","Roof","Deck","Stairs","Foundation"] and dist<=3.25: return true
			if b.kind=="Stairs" and dist<=6.01: return true
	return false

func can_place():
	if flat_dist(cursor,me.body.position)>17 or maxf(absf(cursor.x),absf(cursor.z))>241: return false
	for h in rules.homes:
		if h.owner<=0: continue
		var extents=Vector2(3,3) if selection in [0,8,10] else (Vector2(1.3,3) if selection>=9 else (Vector2(3,0.15) if selection in [1,2,3] else Vector2(0.5,0.5)))
		var rot=edge_turn if edge!=null else turn
		if selection==9: extents.y=span/2
		if edge!=null: extents.x=span/2
		var local=(h.pos-cursor).rotated(Vector3.UP,-rot*PI/2)
		if (Vector2(local.x,local.z).abs()-extents).max(Vector2.ZERO).length()<KEEP_OUT: return false
	if not supported(): return false
	if selection==0:
		if near_home(cursor,7)!=null: return false
		for x in [-3,3]:
			for z in [-3,3]:
				if absf(world.height(cursor.x+x,cursor.z+z)-cursor.y)>0.4: return false
		return true
	var h=build_anchor(cursor)
	if h!=null:
		if h.owner>0: return false
		if selection==7 and (h.owner!=0 or h.display!=null or not h in rules.homes): return false
		if selection==3 and h.door!=null: return false
	elif selection==7: return false
	for b in pieces:
		if absf(cursor.y-b.pos.y)>0.25: continue
		if b.kind in ["Foundation","Deck","Bridge"] and selection not in [9,10]: continue
		if b.kind=="Bridge" and selection==9:
			var apart=(cursor-b.pos).rotated(Vector3.UP,-turn*PI/2)
			var limit=Vector2(1.3,b.length/2) if b.rotation%2==turn%2 else Vector2(b.length/2,1.3)
			if absf(apart.x)<1.29+limit.x and absf(apart.z)<span/2+limit.y-0.01: return false
		if selection==8:
			if b.kind=="Roof" and b.pos.distance_to(cursor)<4: return false
		elif b.kind!="Roof" and b.pos.distance_to(cursor)<0.8: return false
	return true

func place():
	if not can_place(): say("Check support, clearance and the 12 m rival boundary"); return
	var stack=supply(me)
	if stack==null or stack.count<COST[selection]: say("Equip the axe and use E beside a tree"); return
	stack.count-=COST[selection]
	if stack.count==0: me.bag.erase(stack)
	owns_new=true
	if selection==0:
		cabin(cursor,0,false)
	else:
		var h=build_anchor(cursor)
		if selection==10 and level>0:
			for existing in pieces.duplicate():
				if existing.kind=="Roof" and (existing.pos+Vector3.UP*3).distance_to(cursor)<0.2:
					destroy(existing)
		if h==null or h.owner<0 or selection in [9,10,11] or edge!=null or selection>=12:
			h={"pos":cursor,"style":0,"owner":0,"display":null,"door":null,"disabled":false,"alarm":false,"timer":0.0,"stash":[]}
			posts.append(h)
		var rot=edge_turn if edge!=null else turn
		var style=FINISHES[finish_index] if selection in STRUCTURES else 0
		var piece=part(h,BUILD[selection],cursor,rot,style,span)
		if edge!=null: piece.anchor=edge.node
		if selection==9:
			for boat in world.boats:
				var local=piece.node.to_local(boat.position)
				if absf(local.x)<2.4 and absf(local.z)<span/2+2:
					for side in [1,-1]:
						var safe=piece.node.to_global(Vector3(4.2*side,local.y,local.z))
						if world.shore_height(safe)<World.WATER-0.45:
							boat.position=safe
							break
		refresh(h)
	owns_new=false
	say("Built "+BUILD[selection])

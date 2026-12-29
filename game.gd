extends Node3D

var fx=preload("res://forest_audio.gd").new()
var stalker=preload("res://night_stalker.gd").new()

const World = preload("res://world.gd")
const Rules = preload("res://rules.gd")
const Hud = preload("res://hud.gd")
const COLORS = ["ed753a","39a8ae","ae5596","e3b43c"]
const ITEMS = ["Honeycomb","Moonstone","Antique watch","Golden duck","Wild berry","Sun seed"]
const VALUES = [250,450,160,700,340,520]
const BUILD = ["Foundation","Wall","Window","Door","Alarm","Turret","Spring trap","Display","Roof","Bridge","Deck","Stairs","Lantern","Fence","Campfire","Planter","Sign","Trapdoor","Gable roof","Flat roof","Cannon","Guard tower","Dune buggy","Floodlight","Light post","Hollow oak","Ladder","Silk rope","Leaf awning","Moss cushion","Shell chime","Brick hearth","Brick planter","Brick lamp","Branch room","Chair","Table","Reed lamp"]
const COST = [4,2,2,3,2,4,2,2,3,2,3,2,2,2,3,1,1,3,3,2,6,8,8,3,2,6,3,2,3,2,2,4,2,3,8,2,3,3]
const SPRINT=10.4
const JUMP=8.5
const GRAVITY=16.2
const KEEP_OUT=12.0
var held
var draw_amount=0.0
var swing_time=0.0
const ForestGear=preload("res://forest_gear.gd")
var bow_model
var aim_blend=0.0
var drawing=false
var charge=0.0
var release_force=0.0
var recoil=0.0
var chewing=false
var riding
var level=0
var posts=[]
var next_style=0
var finish_index=0
const FINISHES=[0,3]
const BRANCH=34
const FURNISH=[15,31,32,33,35,36,37]
var branch_wall=null
var port_id=-1
var design=0
var design_bag=[]
var material_box=null
const BRICK=[31,32,33]
var missing_tools=[]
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
var bush=MeshInstance3D.new()
var lock
var angle = 0.0
var target_angle = 0.0
var cursor = Vector3.ZERO
var preview
var selection = 0
var turn = 0
var build_center = Vector3.ZERO
const TOOLS=["Teeth","Torch","Shovel","Hammer","Pickaxe","Hands"]
const MATERIAL_NAMES=["Timber","Stone","Clay","Metal","Bark","Leaves","Silk","Moss","Acorn shells","Cattails"]
const MATERIAL_COLORS=["ae6d43","808899","c96c43","efa835","7a4628","93bd48","eae1db","4e7f2f","c3833c","804122"]
const ROOFS=["Roof","Gable roof","Flat roof"]
const Gear=preload("res://gear.gd")
var driving=null
var impact=0.0
var footfalls=[]
var indicator=Node3D.new()
var shots=[]
var sprint_blend=0.0
var stair_guide=Node3D.new()
var snap_height=0.0
var wall_turn=-1
var anchored=false
var base_height=0.0
const TABS=["Trails","Grove","Brick decor","Defenses","Decorations","Karts","Rooms"]
const STRUCTURES=[0,1,2,3,8,9,10,11,7,18,19]
const MATERIALS=[0,3]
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
const DIFFICULTIES=["Relaxed","Standard","Fierce"]
var difficulty=1
var hunt=preload("res://moonhunt.gd").new()
const RAID_DELAY=8.0
const RADAR=34.0
var start_points = World.STARTS

const Hollow=preload("res://hollow.gd")
const Grove=preload("res://grove.gd")
var grove=Grove.new()
const Critters=preload("res://critters.gd")
var outfit=[0,0,0,0,0,0]
var podium=Node3D.new()
var mascot
var menu_time=0.0

func dress(row,step):
	if row==7:
		difficulty=posmod(difficulty+step,3)
		return
	if row==6:
		bots=1+posmod(bots-1+step,3)
		return
	if mascot: mascot.queue_free()
	outfit[row]=posmod(outfit[row]+step,Critters.OPTIONS[row].size())
	mascot=Critters.make(world,podium,outfit)
	mascot.rotation.y=PI-.37

func title_scene():
	add_child(podium)
	podium.position=Vector3(1.18,1.86,0)
	world.beam(podium,Vector3.DOWN*.71,Vector3.DOWN*.04,1.53,"784127")
	world.beam(podium,Vector3.DOWN*.06,Vector3.ZERO,1.39,"dea759")
	for i in 20:
		var v=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/20)
		world.facet(podium,v*1.52-Vector3.UP*.37,Vector3(.6,.85,.6),"63331e" if i%2 else "8d5026")
		world.facet(podium,v*1.46-Vector3.UP*.085,Vector3(.65,.25,.54),"769532" if i%2 else "97b642")
		if i%3==0:
			world.beam(podium,v*1.4,v*1.4+Vector3.UP*.18,.049,"ffedc5")
			world.facet(podium,v*1.4+Vector3.UP*.19,Vector3(.31,.18,.31),"d54c31")
	var key_light=OmniLight3D.new()
	podium.add_child(key_light)
	key_light.position=Vector3(-1.8,3.3,2.35)
	key_light.light_energy=4.2
	key_light.omni_range=6.5
	cam.fov=45
	cam.position=Vector3(0,3.72,4.33)
	cam.look_at(Vector3(0,2.9,0))
	dress(0,0)

func _ready():
	glow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color=Color(1,0.44,0.12,0.55)
	add_child(world)
	add_child(stair_guide)
	add_child(indicator)
	for side in [-1,1]:
		var tip=world.box(indicator,Vector3(side*0.32,0,-0.48),Vector3(0.94,0.07,0.16),"ffe166")
		tip.rotation.y=-side*0.78
		tip.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	world.box(indicator,Vector3.ZERO,Vector3(0.16,0.08,1.4),"ffe166")
	make_guide()
	world.generate()
	for i in 4: footfalls.append(step_sample(i))
	var listener=AudioListener3D.new()
	add_child(listener)
	listener.make_current()
	add_child(cam)
	cam.current = true
	cam.set_meta("ears",listener)
	cam.far = 550
	lamp.position.z = -0.5
	lamp.spot_range = 38
	lamp.light_energy = 18
	lamp.shadow_bias=0.16
	lamp.shadow_normal_bias=2.5
	lamp.spot_angle=48
	lamp.shadow_enabled=true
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
		var rock_pos=cave + Vector3(cos(i*PI/6)*5,sin(i*PI/6)*5+1,0)
		var arch=world.stone(rock_pos,Vector3(3.8,3.8,6),false)
		arch.rotation.y=0
		arch.create_trimesh_collision()
	title_scene()
	preview = world.box(self,Vector3.ZERO,Vector3.ONE,"72ffd0")
	preview.visible = false
	preview.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func start(count):
	if state!="menu": return
	podium.queue_free()
	cam.fov=75
	for i in range(1,count+1): cabin(start_points[i],-1)
	for site in supplies.LODGES: cabin(site,-1)
	distribute()
	for i in range(count+1):
		var a = rules.add_player(["You","Piper","Kit","Rowan"][i])
		var h = rules.homes[i]
		h.owner = i
		h.flag.get_child(2).material_override=world.paint(COLORS[i])
		h.door.locked = true
		a.body = CharacterBody3D.new()
		add_child(a.body)
		a.body.position = h.pos + Vector3(0,0.2,8.75)
		a.body.floor_snap_length = 0.42
		a.step=AudioStreamPlayer3D.new()
		a.step.unit_size=6
		a.step.max_distance=27
		a.step.position.y=0.2
		a.body.add_child(a.step)
		a.step_time=0.0
		a.step_index=i
		var shape = CollisionShape3D.new()
		shape.shape = CapsuleShape3D.new()
		shape.shape.height = 1.85
		shape.shape.radius = 0.36
		shape.position.y = 0.93
		a.body.add_child(shape)
		a.look=outfit.duplicate() if i==0 else [(outfit[0]+2*i)%7,0,i,i,i%3,i%2]
		a.model=Critters.make(world,a.body,a.look)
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
	me.body.add_child(bush)
	bush.visible=false
	bush.mesh=world.shrub_mesh
	supplies.populate(self)
	grove.populate(self)
	supplies.start_audio(self)
	fx.setup(self)
	stalker.setup(self)
	state = "play"
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	say("Follow gold dots for treasure. Bring it home and press E at the chest.",6)
	camera_update()

func say(s,t=2.6):
	notice = s
	notice_time = t

func treasure(i=-1):
	if i<0: i = randi()%6
	return {"title":ITEMS[i],"value":VALUES[i]}

func wood(amount=3):
	return {"title":"Timber","value":0,"count":amount}

func supply(a,resource="Timber"):
	for item in a.bag:
		if item.title==resource: return item
	return null

func drop(p,item,owner=-1,protected_owner=-1):
	var obj=item_model(item)
	world.add_child(obj)
	obj.position=p
	drops.append({"pos":p,"item":item,"node":obj,"owner":owner,"protected_owner":protected_owner,"until":elapsed+1.75})
	if is_same(item,hunt.prize): hunt.mark(self,drops.back())

func item_model(item):
	if item.title in supplies.EXTRA: return supplies.model(world,item.title)
	var obj=Node3D.new()
	if item.value:
		var base = Vector3(0,0.85,0)
		match item.title:
			"Moon acorn": hunt.model(world,obj)
			"Golden duck":
				world.box(obj,base,Vector3(0.74,0.42,0.48),"ffbf33")
				world.box(obj,base+Vector3(0.24,0.33,0),Vector3.ONE*0.4,"ffe167")
				world.box(obj,base+Vector3(0.52,0.29,0),Vector3(0.2,0.1,0.31),"ed753a")
				world.box(obj,base+Vector3(0.31,0.38,0),Vector3(0.065,0.07,0.42),"233341")
			"Honeycomb":
				for i in 6:
					var pos=base+Vector3.RIGHT.rotated(Vector3.BACK,i*PI/3)*.283
					world.beam(obj,pos,pos+Vector3.BACK*.22,.17,"ffae1d" if i%2 else "ffda43")
			"Wild berry":
				world.facet(obj,base,Vector3.ONE*.72,"cb2446")
				for i in [-1,1]: world.facet(obj,base+Vector3(.133*i,.329,0),Vector3(.51,.18,.22),"6a9522").rotation.z=i*.37
			"Antique watch":
				world.box(obj,base,Vector3(0.25,0.89,0.16),"714432")
				world.box(obj,base,Vector3(0.47,0.47,0.19),"ffbf33")
				world.box(obj,base,Vector3(0.35,0.35,0.21),"fff3a6")
				world.box(obj,base+Vector3(0.04,0.05,0),Vector3(0.035,0.18,0.23),"233341").rotation.z=-0.6
			_:
				var gem=world.box(obj,base,Vector3.ONE*0.55,"18db9d" if item.title=="Moonstone" else "dc325b")
				gem.rotation_degrees=Vector3(45,30,45)
		var beacon=world.box(obj,Vector3(0,0.18,0),Vector3(0.13,0.34,0.13),"ffd471")
		beacon.material_override.emission_enabled=true
		beacon.material_override.emission=Color("ffad10")
	else:
		if item.title=="Cattails":
			for i in 3:
				var p=Vector3((i-1)*.16,1+.12*sin(i*2),0)
				world.beam(obj,Vector3.ZERO,p,.039,"859a43")
				world.facet(obj,p,Vector3(.16,.41,.16),"904920")
		elif item.title=="Timber":
			for i in 3: world.box(obj,Vector3(0,0.16+i*0.24,0),Vector3(1.1,0.21,0.46),"ae6d43")
		else:
			for i in 3: world.facet(obj,Vector3((i-1)*0.24,0.31+0.23*(i%2),0),Vector3.ONE*0.62,MATERIAL_COLORS[MATERIAL_NAMES.find(item.title)])
	return obj

func pickup(a,d):
	if not d in drops or not rules.may_take(a,d.protected_owner): return
	if d.owner==a.id and (elapsed<d.until or d.get("left_here",false)): return
	if d.item.title in TOOLS:
		if a!=me or d.item.title not in missing_tools: return
		missing_tools.erase(d.item.title)
		drops.erase(d)
		d.node.queue_free()
		say("Recovered "+d.item.title)
		return
	if rules.duplicate_tool(a,d.item): return
	if a!=me and d.item.title in supplies.EXTRA and d.item.value==0: return
	if (d.item.title in MATERIAL_NAMES or d.item.title in ["Shells","Pinecone"]) and supply(a,d.item.title)!=null: supply(a,d.item.title).count += d.item.count
	elif not rules.take(a,[d.item]):
		if a==me: say("Pack full")
		return
	drops.erase(d)
	d.node.queue_free()
	hunt.collect(a,d.item)
	if a==me:
		if d.item.value>0: say("%s   +$%d carried   /   Bank at home"%[d.item.title,d.item.value],1.65)
		else: say("Picked up "+d.item.title,1.35)

func near_home(p,r):
	for h in rules.homes:
		if Vector2(h.pos.x,h.pos.z).distance_to(Vector2(p.x,p.z))<r: return h
	return null

func cabin(p,id,starter=true):
	var h = {"pos":p,"owner":id,"stash":[],"door":null,"alarm":false,"disabled":false,"timer":0.0,"display":null}
	h.style=next_style%5 if starter else FINISHES[finish_index]
	h.hollow=starter
	h.branches=[]
	h.forming=starter
	next_style+=1
	rules.homes.append(h)
	part(h,"Foundation",p,0)
	part(h,"Display",p,0)
	if starter:
		for side in 4:
			var dir=Vector3.BACK.rotated(Vector3.UP,side*PI/2)
			var kind=["Door","Window","Wall","Window" if h.style==4 else "Wall"][side]
			part(h,kind,p+dir*Hollow.R,side)
		var roof=part(h,"Roof",p,0)
		for side in 4:
			var dir=Vector3.BACK.rotated(Vector3.UP,side*PI/2)
			var upper=part(h,"Loft wall",p+dir*Hollow.R+Vector3.UP*Hollow.LOFT,side)
			upper.anchor=roof.node
		h.forming=false
		part(h,"Material chest",p+Vector3(3.62,0,-2.46),3)
	if id<0: h.stash.append(treasure())
	refresh(h)
	return h

func part(h,kind,p,rot,style_override=-1,length=6.0):
	var style=h.style if style_override<0 else style_override
	var body = CharacterBody3D.new() if kind=="Dune buggy" else StaticBody3D.new()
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
	if kind in ["Deck","Foundation"]:
		world.clear_plants(p,Hollow.R+.4 if h.get("forming",false) else 3.42)
	if h.get("forming",false):
		match kind:
			"Foundation": Hollow.floor_mesh(world,b)
			"Display": Hollow.chest(world,b)
			"Roof":
				b.loft=true
				Hollow.upper(world,body,style)
				Grove.crown(world,body,style,Hollow.R)
			_: Hollow.section(world,b)
		return b
	match kind:
		"Material chest":
			b.stock={}
			Hollow.storehouse(world,body)
		"Branch room":
			b.design=design
			var entry=branch_wall!=null and (branch_wall.kind=="Door" or (port_id==0 and branch_wall.node.get_meta("entry",false)))
			Hollow.branch(world,body,design,entry)
			if branch_wall!=null and port_id<0 and not entry: Hollow.portal(world,body,style)
			var size=Hollow.SIZES[design]
			if absf(h.pos.y-p.y)<.1: world.clear_plants(p+body.basis.z*size.y*.5,maxf(size.y*.5,size.x))
		"Chair","Table","Reed lamp": Hollow.furniture(world,body,kind)
		"Brick hearth","Brick planter","Brick lamp":
			Hollow.decor(world,body,kind)
			var collider=CollisionShape3D.new()
			collider.shape=BoxShape3D.new()
			collider.shape.size=Vector3(1.13,1.2,.54) if kind=="Brick hearth" else Vector3(.77,.54 if kind=="Brick planter" else .91,.77)
			collider.position.y=collider.shape.size.y*.5
			body.add_child(collider)
		"Ladder","Silk rope": Grove.access(world,body,kind=="Silk rope")
		"Hollow oak":
			Grove.crown(world,body,0)
			Grove.trunk(world,body,0)
		"Leaf awning":
			for side in [-1,1]: world.beam(body,Vector3(side,0,0),Vector3(side,2.55,0),.09,"634123")
			world.facet(body,Vector3.UP*2.55,Vector3(3,.45,2.8),"7eae43")
		"Moss cushion": world.facet(body,Vector3.UP*.18,Vector3(2,.54,1.6),"7daa30")
		"Shell chime":
			world.beam(body,Vector3.ZERO,Vector3.UP*2,.08,"77411e")
			for i in 4: world.facet(body,Vector3(.23*sin(i*1.57),1.6+.12*i,.23*cos(i*1.57)),Vector3.ONE*.37,"c4762a")
		"Cannon","Guard tower","Dune buggy": Gear.create(world,b)
		"Floodlight","Light post":
			world.box(body,Vector3.UP*1.5,Vector3(.17,3,.17),"384650",true)
			world.box(body,Vector3.UP*.17,Vector3(.52,.34,.52),"526674")
			var spot=kind=="Floodlight"
			var light=SpotLight3D.new() if spot else OmniLight3D.new()
			body.add_child(light)
			light.position=Vector3(0,3,-.4 if spot else 0)
			light.light_color=Color("d5eeff" if spot else "ffcc82")
			light.light_energy=8 if spot else 3.8
			if spot:
				light.spot_range=26
				light.spot_angle=36
				light.rotation.x=-0.37
				world.box(body,Vector3.UP*3,Vector3(1,.59,.36),"35454a")
			else: light.omni_range=12
			var bulb=world.box(body,Vector3(0,3,-.21 if spot else 0),Vector3(.85,.41,.09) if spot else Vector3(.5,.64,.5),"fff6cd")
			bulb.material_override=bulb.material_override.duplicate()
			bulb.material_override.emission_enabled=true
			bulb.material_override.emission=light.light_color*2
			world.box(body,Vector3.UP*3.37,Vector3(1.1,.12,.69),"344450")
		"Bridge":
			world.bridge(body,length,surface,trim,style)
		"Deck":
			world.box(body,Vector3(0,-0.065,0),Vector3(6,0.24,6),trim,true)
			for i in 12: world.box(body,Vector3(0,0.061,i*0.5-2.75),Vector3(6,0.04,0.474),surface)
			if p.y>1:
				for side in [-1,1]:
					for z in [-2.8,2.8]: world.box(body,Vector3(side*2.8,-1.5,z),Vector3(0.22,3,0.22),trim,true)
		"Fence":
			for side in [-1,1]: world.box(body,Vector3(side*(length/2-0.08),0.72,0),Vector3(0.16,1.44,0.16),"724629",true)
			for height in [0.42,1.05]: world.box(body,Vector3(0,height,0),Vector3(length,0.17,0.13),"a76a3b",true)
		"Lantern","Campfire","Planter","Sign":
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
			b.feet=[]
			for x in [-2.7,2.7]:
				for z in [-2.7,2.7]:
					var foot=p+Vector3(x,0,z)
					var bottom=world.earth.floor_at(foot)
					var depth=maxf(0.28,p.y-bottom+0.16)
					var post=world.box(body,Vector3(x,-depth/2,z),Vector3(0.34,depth,0.34),trim,true)
					b.feet.append({"p":foot,"post":post,"shape":body.get_child(-1),"bottom":bottom})
			b.panels=[]
			for x in [-2,0,2]:
				for z in [-2,0,2]:
					var offset=Vector3(x,0,z)
					var tile=world.box(body,offset-Vector3.UP*0.07,Vector3(2,0.24,2),surface,true)
					b.panels.append({"pos":p+offset,"node":tile,"shape":body.get_child(-1)})
					for i in 4: world.box(tile,Vector3(0,0.13,i*0.5-0.75),Vector3(1.98,0.035,0.477),surface)
		"Trapdoor":
			b.hinge=Node3D.new()
			body.add_child(b.hinge)
			b.hinge.position=Vector3(0,0.01,-1)
			b.panel=world.box(body,Vector3.UP*0.01,Vector3(1.99,0.12,1.99),surface,true)
			b.shape=body.get_child(-1)
			b.panel.reparent(b.hinge,false)
			b.panel.position=Vector3.BACK
			for i in 4: world.box(b.panel,Vector3(0,0.07,i*0.49-0.735),Vector3(1.97,0.04,0.46),surface)
			world.box(b.panel,Vector3(0.72,0.105,0),Vector3(0.07,0.055,0.3),"53452e")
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
			world.box(body,Vector3(0,2.93,0),Vector3(6,0.14,0.32),"533626",true)
			if kind=="Window":
				world.box(body,Vector3(0,0.29,0),Vector3(2.2,0.58,0.27),trim,true)
				world.box(body,Vector3(0,0.58,0),Vector3(2.35,0.07,0.35),trim)
				b.panel=world.box(body,Vector3(0,1.72,0),Vector3(2.18,2.27,0.07),"82dce7",true)
				b.shape=body.get_child(-1)
				b.panel.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
				b.panel.material_override.albedo_color=Color(0.45,0.86,1.0,0.46)
				for dx in [-0.55,0.55]:
					world.box(b.panel,Vector3(dx,0.15,0),Vector3(0.055,1.31,0.08),"c8f3fd").rotation.z=-0.46
			if kind=="Door":
				h.door = b
				b.locked = h.owner>=0
				b.panel = world.box(body,Vector3(0,1.31,0),Vector3(2.15,2.62,0.16),"22696a",true)
				b.shape = body.get_child(-1)
				for slat in 7:
					world.box(b.panel,Vector3((slat-3)*.305,0,.088),Vector3(.292,2.59,.04),"427465" if slat%2 else "477c65")
				world.beam(b.panel,Vector3(0,.49,.108),Vector3(0,.49,.16),.41,"c48541")
				world.beam(b.panel,Vector3(0,.49,.166),Vector3(0,.49,.169),.307,"ffda76")
				world.box(b.panel,Vector3(0,.49,.17),Vector3(.07,.62,.07),"90542b")
				world.box(b.panel,Vector3(0,.49,.17),Vector3(.62,.07,.07),"90542b")
				world.box(b.panel,Vector3(0.76,0,0),Vector3(0.16,0.16,0.29),"ffbf33")
		"Roof","Gable roof","Flat roof":
			if kind=="Flat roof" or (style==2 and kind=="Roof"):
				world.box(body,Vector3(0,3.1,0),Vector3(6.5,0.22,6.5),"4c5a5b",true)
				for row in 10: world.box(body,Vector3(0,3.22,row*0.64-2.88),Vector3(6.49,0.036,0.06),"829092")
				return b
			for row in 6:
				world.box(body,Vector3(0,3.2+row*0.19,0),Vector3(5.9-row*1.02,0.195,6.03),"885037")
			world.box(body,Vector3(0,3.07,0),Vector3(6.8,0.14,6.8),"233943",true)
			for s in [-1,1]:
				world.box(body,Vector3(s*1.7,3.73,0),Vector3(3.73,0.22,6.9),["658c32","c36b29","759541","937034","497537"][style],true).rotation.z = -s*0.35
				body.get_child(-1).rotation.z=-s*0.35
				for ridge in 12:
					world.box(body,Vector3(s*1.7,3.86,-3.26+ridge*0.59),Vector3(3.71,0.047,0.055),"482c1e" if style==3 else "394248").rotation.z=-s*0.35
			for face in [-1,1]:
				for side in [-1,1]:
					world.box(body,Vector3(side*1.7,3.73,face*3.47),Vector3(3.83,0.26,0.16),"553324").rotation.z=-side*0.35
				world.box(body,Vector3(0,3.65,face*3.04),Vector3(0.17,1.23,0.17),"603b26")
			if kind=="Gable roof": return b
		"Display":
			h.display = b
			world.facet(body,Vector3.UP*.82,Vector3(1.68,.68,1.01),"96562c")
			world.box(body,Vector3(0,.7,.492),Vector3(.24,.3,.076),"ffbf33")
			world.box(body,Vector3(0,0.43,0),Vector3(1.6,0.8,0.9),trim,true)
			world.box(body,Vector3(0,0.87,0),Vector3(1.68,0.11,0.96),"ffbf33")
			b.panel = world.box(body,Vector3(0,1.09,0),Vector3(0.8,0.32,0.56),"ffbf33")
		"Spring trap": world.box(body,Vector3(0,0.08,0),Vector3(1.4,0.15,1.4),"d99129",true)
		"Turret": ForestGear.stump(world,b)
		"Alarm":
			if warning_clip!=null and DisplayServer.get_name()!="headless":
				b.speaker=AudioStreamPlayer3D.new()
				b.speaker.stream=warning_clip
				b.speaker.unit_size=6
				b.speaker.max_distance=38
				b.speaker.volume_db=-9
				body.add_child(b.speaker)
			world.box(body,Vector3(0,0.72,0),Vector3(0.28,1.45,0.28),"324557",true)
			world.box(body,Vector3(0,1.53,0),Vector3(0.58,0.5,0.6),"df4933")
	return b

func refresh(h):
	if h.has("flag"): h.flag.visible=h.owner>=0
	if h.display!=null: h.display.panel.visible = h.stash.size()>0

func door(b,opened):
	b.open = opened
	if b.kind=="Trapdoor":
		if b.has("motion") and b.motion.is_valid(): b.motion.kill()
		b.motion=b.node.create_tween()
		b.motion.set_trans(Tween.TRANS_SINE)
		b.motion.tween_property(b.hinge,"rotation:x",-1.55 if opened else 0.0,0.32)
	else: b.panel.visible = not opened
	b.shape.disabled = opened
	nav_dirty = true

func destroy(b):
	if not b in pieces: return
	if removable==b: set_highlight(null)
	var h = b.home
	if driving==b: exit_buggy(true)
	pieces.erase(b)
	if b.kind=="Branch room":
		h.branches.erase(b.node)
		if b.anchor and not b.anchor.is_queued_for_deletion():
			if b.get("port",-1)>=0: Hollow.toggle_port(b.anchor,b.port,true)
			elif not b.anchor.visible:
				b.anchor.show()
				b.anchor.collision_layer=1
	if b.kind=="Material chest":
		for key_name in b.stock:
			if b.stock[key_name]>0: drop(b.pos,{"title":key_name,"value":0,"count":b.stock[key_name]},-1,h.owner)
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
	if b.has("cover") and is_instance_valid(b["cover"].node):
		b["cover"].shape.disabled=false
		b["cover"].node.visible=true
	if b==h.door: h.door = null
	if b==h.display:
		h.display = null
		while h.stash.size()>0: drop(h.pos,h.stash.pop_back(),-1,h.owner)
	if b.kind=="Foundation":
		for other in pieces.duplicate():
			var above=other.pos.y-b.pos.y
			if other.home==h or (other.home.owner==h.owner and above>0.1 and flat_dist(other.pos,b.pos)<=3.15):
				destroy(other)
		rules.homes.erase(h)
	elif b.kind in ["Wall","Window","Door"] and b.anchor==null:
		var walls = 0
		var roof
		for other in pieces:
			if other.home!=h: continue
			if other.kind in ["Wall","Window","Door"]: walls += 1
			if other.kind in ROOFS: roof = other
		if walls<2 and roof!=null: destroy(roof)
	if h in posts and not pieces.any(func(other): return other.home==h):
		posts.erase(h)

func key(k):
	return Input.is_physical_key_pressed(k)

func cancel_use():
	chewing=false
	if drawing and fx.draw_voice: fx.draw_voice.stop()
	drawing=false
	charge=0.0
	recoil=0.0
	if bow_model:
		bow_model.visible=false
		ForestGear.relax(me.model)

func release_bow():
	if not drawing: return
	fx.draw_voice.stop()
	drawing=false
	if state!="play" or selected_name!="Thorn bow" or me.down>0 or driving!=null or riding!=null or slot_name(slot)!="Thorn bow":
		cancel_use()
		return
	release_force=charge
	recoil=1.0
	supplies.use(self,me.bag[slot-TOOLS.size()],charge)
	charge=0

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and (drawing or chewing): cancel_use()

func transfer_material(id,withdraw,one):
	if material_box not in pieces or material_box.home.owner!=0: return
	var key_name=MATERIAL_NAMES[id]
	var stock=material_box.stock
	var stack=supply(me,key_name)
	var held_count=stack.count if stack else 0
	var stored=stock.get(key_name,0)
	var amount=stored if withdraw else held_count
	if amount<=0: return
	if one: amount=1
	if withdraw:
		if not stack and me.bag.size()>=Rules.LIMIT:
			say("Pack full")
			return
		stock[key_name]=stored-amount
		harvest(key_name,amount)
	else:
		stock[key_name]=stored+amount
		spend(stack,amount)
	fx.play("click",material_box.pos)

func _input(e):
	if state=="materials":
		if e is InputEventKey and e.pressed and e.physical_keycode in [KEY_E,KEY_ESCAPE,KEY_TAB]:
			material_box=null
			close_catalog()
		elif e is InputEventMouseButton and e.pressed and e.button_index==1: hud.storage_click(e.position,e.shift_pressed)
		return
	if e is InputEventMouseButton and e.button_index==1 and not e.pressed:
		chewing=false
		release_bow()
		return
	if state in ["play","build"] and e is InputEventMouseMotion:
		yaw -= e.relative.x*0.003
		pitch = clampf(pitch-e.relative.y*0.003,-1.53,1.53)
	if e is InputEventMouseButton and e.pressed:
		if state=="pack": hud.pack_click(e.position,e.button_index,e.shift_pressed); return
		if state=="catalog" and e.button_index==1:
			hud.catalog_click(e.position)
		elif state in ["play","build"] and me.down<=0:
			if driving!=null: return
			if e.button_index in [4,5]:
				scroll_slot(1 if e.button_index==5 else -1)
			elif state=="build":
				if e.button_index==1: place()
				if e.button_index==2: open_catalog()
			elif e.button_index==2: drop_selected(e.shift_pressed)
			elif e.button_index==1 and riding==null:
				chewing=slot==0
				use_tool()
		elif state=="menu" and e.button_index==1:
			if Rect2(76,573,409,65).has_point(e.position): start(bots)
			elif Rect2(76,182,409,384).has_point(e.position): dress(int((e.position.y-182)/48),-1 if e.position.x<267 else 1)
	if not e is InputEventKey or not e.pressed or e.echo: return
	var k = e.physical_keycode
	if state=="menu":
		if k in [KEY_LEFT,KEY_RIGHT]: dress(0,1 if k==KEY_RIGHT else -1)
		if k==KEY_D: dress(7,1)
		if k in [KEY_1,KEY_2,KEY_3]: bots = k-KEY_0
		if k in [KEY_ENTER,KEY_SPACE]: start(bots)
		return
	if state=="end":
		if k==KEY_ENTER: get_tree().reload_current_scene()
		return
	if state=="pack":
		if k in [KEY_TAB,KEY_I,KEY_ESCAPE]: close_catalog()
		return
	if k in [KEY_TAB,KEY_I] and state=="play" and driving==null and riding==null and me.down<=0:
		cancel_use()
		open_catalog()
		state="pack"
		return
	if k in [KEY_ESCAPE,KEY_B,KEY_E,KEY_CTRL]: cancel_use()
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
	if driving!=null:
		if k==KEY_H:
			for pair in driving.lamps:
				pair[0].visible=not pair[0].visible
				pair[1].material_override.emission_enabled=pair[0].visible
		if k==KEY_E: exit_buggy()
		return
	if riding!=null:
		if k==KEY_E: leave_boat()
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
	if k==KEY_SPACE and me.body.is_on_floor() and not world.submerged(me.body.position):
		var feet=me.body.position
		me.body.velocity.y=11.1 if feet.y<world.shore_height(feet)-2.5 else JUMP
		return
	if state=="build":
		if k==KEY_PAGEUP: level+=1
		if k==KEY_PAGEDOWN: level-=1
		if k==KEY_R:
			if selection==BRANCH:
				next_design()
				camera_update()
			else: turn=(turn+1)%4
		return
	match k:
		KEY_R:
			closest_action()
			var b=action.get("b")
			if b and b.kind=="Dune buggy" and b.hp<3: repair(b)
			elif b and b.kind=="Cannon": reload_launcher(b)
			elif selected_name=="Shotgun": supplies.reload_gun(self,me.bag[slot-TOOLS.size()])
		KEY_E: interact()
		KEY_Q:
			closest_action()
			if action.has("a"):
				action.a.down=0
				action.a.hp=3

func bow_path():
	var dir=Vector3.FORWARD.rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
	var center=me.body.position+Vector3.UP*1.4
	var ray=PhysicsRayQueryParameters3D.create(center,center+dir*35,7,[me.body.get_rid()])
	var space=get_world_3d().direct_space_state
	var target=space.intersect_ray(ray).get("position",ray.to)
	ray.to=center+Vector3.RIGHT.rotated(Vector3.UP,yaw)*.55-Vector3.UP*.08
	var start=center if space.intersect_ray(ray) else ray.to
	return [start,(target-start).normalized()]

func aim_pixel():
	if driving!=null or riding!=null: return Vector2(640,360)
	var dir=Vector3.FORWARD.rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
	var origin=me.body.position+Vector3.UP*1.4
	if selected_name=="Thorn bow":
		var shot=bow_path()
		origin=shot[0]
		dir=shot[1]
	var ray=PhysicsRayQueryParameters3D.create(origin,origin+dir*35,7,[me.body.get_rid()])
	var hit=get_world_3d().direct_space_state.intersect_ray(ray)
	var point=cursor if state=="build" else hit.get("position",origin+dir*35)
	return Vector2(640,360) if cam.is_position_behind(point) else cam.unproject_position(point)

func camera_update():
	var p = me.body.position
	var listener=cam.get_meta("ears")
	listener.position=p+Vector3.UP*1.45
	listener.rotation.y=yaw
	var shoulder=0.0 if driving!=null or riding!=null else .99+.17*aim_blend
	var focus = p + Vector3.UP*(1.04 if sneak else 1.56) + Vector3.RIGHT.rotated(Vector3.UP,yaw)*shoulder
	var dest = focus + Vector3(0,0,7.7 if driving!=null else 4.7-1.87*aim_blend).rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
	var query = PhysicsRayQueryParameters3D.create(focus,dest,5,[me.body.get_rid(),driving.node.get_rid()] if driving!=null else [me.body.get_rid()])
	var hit = get_world_3d().direct_space_state.intersect_ray(query)
	cam.position = dest if hit.is_empty() else hit.position.move_toward(focus,.4)
	world.moon_at(cam.position)
	if cam.position.distance_to(focus)>0.01: cam.look_at(focus)
	if crash_time>0:
		cam.translate_object_local(Vector3(sin(crash_time*94),cos(crash_time*78),0)*crash_time*0.48)
	if impact>0:
		cam.rotate_object_local(Vector3.RIGHT,impact*0.032*sin(impact*9))
		cam.translate_object_local(Vector3(0,0.035*impact,0.12*impact))
	indicator.visible=state=="build" and selection!=11
	var clear_view=cam.position.distance_to(focus)>0.78 and absf(pitch)<1.26
	bush.visible=sneak and clear_view
	me.model.visible=clear_view and not sneak
	stair_guide.visible=state=="build" and selection==11
	if state=="build":
		var aim=-cam.global_basis.z
		var ahead=Vector3.FORWARD.rotated(Vector3.UP,yaw)
		var reach=clampf(1.6/maxf(-aim.y,0.1),2.2,15.0)
		var point=p+ahead*reach
		if world.shore_height(p)>p.y+1.8:
			var dig_ray=PhysicsRayQueryParameters3D.create(focus,focus+aim*reach,2)
			var face=get_world_3d().direct_space_state.intersect_ray(dig_ray)
			if face: point=face.position-ahead*0.6
		cursor=world.at(round(point.x),round(point.z))
		snap_build()
		var rot=edge_turn if edge!=null else (wall_turn if wall_turn>=0 and selection in [1,2,3] else turn)
		preview.rotation=Vector3(0,rot*PI/2,0)
		preview.position=cursor+Vector3.UP*0.16
		var dims=Vector3.ONE
		match selection:
			0,25,8,10,18,19:
				dims=Vector3(2*Hollow.R,.24,2*Hollow.R) if selection==25 else Vector3(6,0.24,6)
				if selection in [8,18,19]: preview.position.y+=3
			1,2,3:
				dims=Vector3(span,3,0.21)
				preview.position.y+=1.34
			26,27:
				dims=Vector3(1,6,.16)
				preview.position.y+=2.85
			9: dims=Vector3(2.6,0.22,maxf(span,0.08))
			11:
				dims=Vector3(2.5,0.24,6.71)
				preview.position=cursor+Vector3.UP*1.5
				preview.rotation.x=atan(0.5)
				stair_guide.position=cursor
				stair_guide.rotation.y=rot*PI/2
			34:
				dims=Vector3(2.27,2.58,.14)
				preview.position+=Vector3.UP*1.21-preview.basis.z*.44
			35: dims=Vector3(.75,1.2,.72)
			36: dims=Vector3(1.64,.96,1.64)
			37: dims=Vector3(.69,1.73,.69)
			15: dims=Vector3(1.56,.87,.68)
			17: dims=Vector3(2,0.13,2)
			13: dims=Vector3(maxf(span,0.05),1.44,0.2)
			20: dims=Vector3(1.8,1.6,2.2)
			21: dims=Vector3(6,5.95,6)
			23,24: dims=Vector3(0.68,3.2,0.68)
			22: dims=Vector3(1.98,2.1,3.2)
		if selection in [13,20,21,22,23,24,15,35,36,37]: preview.position.y=cursor.y+dims.y/2
		indicator.rotation.y=rot*PI/2+(PI if selection in [BRANCH,31] else 0)
		indicator.position=preview.position+Vector3.UP*(dims.y/2+0.18)
		preview.mesh.size=dims
		preview.material_override.albedo_color=Color(0.3,1,0.7,0.58) if can_place() else Color(1,0.3,0.15,0.55)
		preview.visible=true

func closest_action():
	var p = me.body.position
	if driving!=null:
		action.clear()
		prompt="Kart %d/3   Space Brake   H Lights   E Exit"%driving.hp
		return
	if riding!=null:
		action.clear()
		prompt="E   Step ashore"
		return
	var oak=grove.near_tree(self) if slot==0 else null
	if oak and not pieces.any(func(b): return b.kind in ["Ladder","Silk rope"] and b.pos.distance_to(p)<2.2):
		prompt="E   Hollow this elder oak"
		action={"oak":oak}
		return
	for boat in world.boats:
		if p.distance_to(boat.position)<4.3:
			prompt="E   Board skiff"
			action={"boat":boat}
			return
	for patch in world.cattails:
		if p.distance_to(patch.position)<2.35:
			action={"reeds":patch}
			prompt="E   Gather cattails for chairs and lamps"
			return
	var best = 2.65
	action = {}
	prompt = ""
	for a in rules.players:
		if a.down>0 and a!=me and p.distance_to(a.body.position)<2:
			action = {"a":a}
			prompt = "Q   Revive"
			return
	for b in pieces:
		if not b.node.visible: continue
		var dist = p.distance_to(b.pos)
		if b.kind in ["Ladder","Silk rope"] and minf(dist,p.distance_to(b.pos+Vector3.UP*6))<2.2:
			action={"access":b}
			prompt="E   Climb down" if p.y>b.pos.y+3 else "E   Climb up"
			return
		if b.get("loft",false):
			var local=b.node.to_local(p)
			var up=local.y>2.7
			var target=Hollow.LADDER+Vector3(0,Hollow.LOFT,-.84) if up else Hollow.LADDER
			if local.distance_to(target)<1.18:
				prompt="E   Descend to the chest" if up else "E   Climb to the loft"
				action={"loft":b,"up":up}
				return
		if b.kind=="Guard tower":
			var local=b.node.to_local(p)
			if absf(local.x)<1.4 and absf(local.z-2.85)<1.9 and absf(local.y-1.5)<2.1:
				dist=0.1
			else: continue
		if b.kind=="Trapdoor" and flat_dist(b.pos,p)<1.15 and absf(p.y-b.pos.y)<3.5: dist*=0.16
		if b.kind=="Display" and dist<=2.0: dist*=0.5
		if b.kind=="Door" and b.open and dist>0.85: dist+=0.6
		if dist>best: continue
		var h = b.home
		var own = h.owner==0
		match b.kind:
			"Material chest":
				if not own: continue
				prompt="E   Open materials chest"
			"Display":
				if own: prompt="E   Bank treasure" if me.hp>=3 else "E   Bank   /   Stay nearby to heal"
				elif h.owner==-1: prompt="E   Claim hollow"
				elif not rules.night(): prompt="Theft opens at nightfall"
				elif elapsed<h.get("protected_until",0): prompt="Chest locked   /   %d s"%ceili(h.protected_until-elapsed)
				elif h.stash.is_empty(): prompt="Chest empty"
				else: prompt="E   Steal $%d   /   %d items"%[h.stash.back().value,h.stash.size()]
			"Door":
				prompt = "E   Close door" if b.open else ("E   Open" if own or not b.locked else "E   Pick lock   /   Hammer to break")
			"Alarm": prompt = "E   Reset alarm" if own else "E   Disable alarm"
			"Guard tower": prompt="E   Climb down" if p.y>b.pos.y+2 else "E   Climb tower"
			"Dune buggy":
				prompt="E   Drive kart   %d/3"%b.hp
				if b.hp<3: prompt+="     R   Repair • 2 Wood"
			"Cannon":
				if not own: continue
				prompt="E   Load pinecones     %d / 3"%b.ammo
			"Trapdoor": prompt="E   Close hatch" if b.open else "E   Open hatch"
			"Window":
				if b.open: prompt="Space   Jump through"
				else: prompt="Break glass with the hammer"

			_: continue
		action = {"b":b}
		best = dist

func bank(a,h):
	var before=rules.score(a.id)
	if rules.deposit(a,h):
		hunt.bank(a)
		if a==me:
			fx.play("reload",h.pos,-4)
			say("Banked $%d   /   Total $%d"%[rules.score(0)-before,rules.score(0)])
	elif a==me: say("Bring treasure to the chest")

func raid(a,h):
	if h.owner<0 or h.owner==a.id or not rules.night(): return false
	if elapsed<h.get("protected_until",0.0):
		if a==me: say("Chest locked for %d s"%ceili(h.protected_until-elapsed),.8)
		return false
	if not rules.take(a,h.stash):
		if a==me: say("Empty chest or pack full")
		return false
	h.protected_until=elapsed+RAID_DELAY
	var value=a.bag.back().value
	if a==me: say("Stole $%d   /   Get it home!"%value)
	elif h.owner==0: say("%s stole $%d from your hollow!"%[a.title,value])
	return true

func interact():
	closest_action()
	if driving!=null: exit_buggy(); return
	if riding!=null: leave_boat(); return
	if action.has("reeds"):
		fx.play("dig",action.reeds.position,-6)
		world.pull_cattails(action.reeds)
		harvest("Cattails",randi_range(2,4))
		action.clear()
		return
	if action.has("loft"):
		var dest=action.loft.pos+Hollow.LADDER+(Vector3(0,.18,.33) if action.up else Vector3(0,Hollow.LOFT+.12,-.84))
		if me.body.test_move(Transform3D(Basis.IDENTITY,dest),Vector3.UP*.05,null,.02,true):
			say("Ladder exit blocked")
			return
		me.body.position=dest
		me.body.velocity=Vector3.ZERO
		return
	if action.has("access"): grove.climb(self,action.access); return
	if action.has("oak"): grove.hollow(self,action.oak); return
	if action.has("boat"): riding=action.boat
	elif action.has("a"): say("Press Q to revive")
	elif action.has("b"):
		var b = action.b
		var h = b.home
		match b.kind:
			"Material chest":
				cancel_use()
				open_catalog()
				material_box=b
				state="materials"
			"Cannon": reload_launcher(b)
			"Door":
				if b.open or not b.locked or h.owner==0: door(b,not b.open)
				else:
					state="pick"
					fx.play("lock",b.pos)
					lock=b
					angle=0
					target_angle=randf_range(-2.7,2.7)
			"Display":
				if h.owner==-1:
					h.owner=0
					if h.door!=null: h.door.locked=true
					say("Cabin claimed")
				elif h.owner==0:
					bank(me,h)
				elif not rules.night(): say("Stealing unlocks at nightfall")
				else: raid(me,h)
				refresh(h)
			"Trapdoor": door(b,not b.open)
			"Guard tower":
				var upstairs=me.body.position.y>b.pos.y+2
				var dest=b.node.to_global(Vector3(0,0.18,3.72) if upstairs else Vector3(0,3.16,1.95))
				if upstairs: dest.y=world.earth.floor_at(dest)+0.15
				if absf(dest.y-b.pos.y)>3.5 or me.body.test_move(Transform3D(Basis.IDENTITY,dest),Vector3.UP*0.05,null,0.02,true):
					say("Ladder exit blocked")
					return
				me.body.position=dest
				me.body.velocity=Vector3.ZERO
			"Dune buggy":
				driving=b
				me.body.add_collision_exception_with(b.node)
				me.body.velocity=Vector3.ZERO
				select_slot(5)
				yaw=b.node.rotation.y
				pitch=-0.25
			"Alarm":
				h.disabled = h.owner!=0
				h.alarm = false
				say("Alarm disabled" if h.disabled else "Alarm armed")

func hurt(a,dir,damage=1):
	if a.down>0 or a.shield>0: return
	a.hp -= damage
	a.heal_at=elapsed+7.0
	if DisplayServer.get_name()!="headless":
		var voice=AudioStreamPlayer3D.new()
		a.body.add_child(voice)
		voice.stream=grove.birds.stream
		voice.pitch_scale=.83+a.look[0]*.086
		voice.finished.connect(voice.queue_free)
		voice.play()
	a.shield=0.7
	a.push = dir.normalized()*8
	a.body.velocity.y = 3
	if a.hp<=0:
		a.down=5
		grove.tumble(self,a)
		for i in a.bag.size():
			var offset=Vector3.BACK.rotated(Vector3.UP,i*2.4)*(0.25+0.03*i)
			drop(a.body.position+offset,a.bag[i],a.id,a.id)
		a.bag.clear()
		if a==me:
			select_slot(5)
			riding=null
			if driving!=null: exit_buggy(true)
			state="play"
			preview.visible=false
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func hit_structure():
	var origin=me.body.position+Vector3.UP*1.36
	var aim=Vector3.FORWARD.rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
	var query=PhysicsRayQueryParameters3D.create(origin,origin+aim*3.45,1,[me.body.get_rid()])
	var hit=get_world_3d().direct_space_state.intersect_ray(query)
	if pitch<=0.1 and slot in [0,3,4] and (not hit or hit.collider.collision_layer&2):
		query.to=origin+Vector3.FORWARD.rotated(Vector3.UP,yaw)*3.2
		hit=get_world_3d().direct_space_state.intersect_ray(query)
	if not hit: return false
	for b in pieces:
		if hit.collider!=b.node: continue
		me.cool=0.38
		impact=1
		if b.kind=="Dune buggy":
			damage_kart(b)
		elif b.kind=="Window" and not b.open:
			door(b,true)
			say("Glass broken   /   Jump through")
		else:
			b.hp-=1
			say("%s   /   %d strength left"%[b.kind,b.hp])
			if b.hp<=0: destroy(b)
		return true
	return false

func clear_hit(a,other):
	var ray=PhysicsRayQueryParameters3D.create(a.body.position+Vector3.UP,other.body.position+Vector3.UP,7,[a.body.get_rid(),other.body.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func punch():
	var forward=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	me.cool=0.46
	if key(KEY_SHIFT): me.push=forward*10
	for a in rules.players:
		var delta=a.body.position-me.body.position
		if a!=me and delta.length()<2.6 and delta.normalized().dot(forward)>0.15 and clear_hit(me,a):
			hurt(a,delta)
			impact=1

func cell(p):
	return Vector2i(roundi(p.x),roundi(p.z))

func update_grid():
	nav.fill_solid_region(nav.region,false)
	for p in world.boulders:
		if nav.is_in_boundsv(cell(p)): nav.set_point_solid(cell(p))
	for b in pieces:
		if b.pos.y>1.0 or not nav.is_in_boundsv(cell(b.pos)): continue
		if b.kind=="Branch room":
			var size=b.node.get_meta("size")
			for z in range(0,ceili(size.y)+1):
				for x in range(-ceili(size.x),ceili(size.x)+1):
					if b.node.get_meta("entry") and abs(x)<1: continue
					var tile=cell(b.node.to_global(Vector3(x,0,z)))
					if nav.is_in_boundsv(tile): nav.set_point_solid(tile)
		if b.kind in ["Wall","Window","Door"] and b.home.get("hollow",false) and absf(flat_dist(b.pos,b.home.pos)-Hollow.R)<.1:
			for j in range(-8,9):
				if b.kind=="Door" and abs(j)<2: continue
				var tile=cell(b.home.pos+b.node.basis.z.rotated(Vector3.UP,j*PI/32)*Hollow.R)
				if nav.is_in_boundsv(tile): nav.set_point_solid(tile)
		elif b.kind in ["Wall","Window","Door"]:
			var steps=floori(b.length/2)
			for i in range(-steps,steps+1):
				if b.kind=="Door" and i==0: continue
				var tile=cell(b.pos+b.node.basis.x*i)
				if nav.is_in_boundsv(tile): nav.set_point_solid(tile)
		if b.kind in ["Display","Alarm","Turret","Material chest"]: nav.set_point_solid(cell(b.pos))
	for oak in grove.elders: nav.fill_solid_region(Rect2i(cell(oak.position)-Vector2i(3,3),Vector2i(7,7)),true)
	nav_dirty=false

func decide(a):
	var p = a.body.position
	var best = -INF
	var goal = {}
	var cash = 0
	for item in a.bag: cash+=item.value
	for h in rules.homes:
		if h.owner==a.id or h.pos.distance_to(p)<[19,26,32][difficulty] or rules.left<=60:
			if not h in a.known: a.known.append(h)
	for h in a.known.duplicate():
		if not h in rules.homes: a.known.erase(h); continue
		var distance = p.distance_to(h.pos)
		var value = 0
		if h.owner==a.id:
			if cash==0 or h.display==null: continue
			value = 2000-distance
		elif h.owner==-1: value = 480-distance
		elif rules.night() and not h.stash.is_empty() and h.display!=null and elapsed>=h.get("protected_until",0):
			value = [220,350,460][difficulty]+minf(360,rules.score(h.owner)*0.07)-distance*3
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
		if not rules.may_take(a,d.protected_owner): continue
		var dist = d.pos.distance_to(p)
		var marked=is_same(d.item,hunt.prize)
		if d.item.value<=0 or a.bag.size()>=Rules.LIMIT: continue
		if not marked and dist>[22,32,43][difficulty]: continue
		if absf(d.pos.y-world.shore_height(d.pos))>3: continue
		var value = (1220-dist*4 if marked else d.item.value-dist*6)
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
	if nav.is_point_solid(dest):
		var candidates=[]
		for delta in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var point=dest+delta
			if nav.is_in_boundsv(point) and not nav.is_point_solid(point): candidates.append(point)
		if not candidates.is_empty():
			candidates.sort_custom(func(u,v): return u.distance_squared_to(start_cell)<v.distance_squared_to(start_cell))
			dest=candidates[0]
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
		if supply(a)==null or supply(a,"Metal")==null: chop(a)
		decide(a)
		a.brain=randf_range(0.65,1.1)
	if a.cool<=0:
		for other in rules.players:
			if a!=other and other.down>0 and p.distance_to(other.body.position)<1.6:
				if rules.take(a,other.bag): a.cool=0.8
				break
			if a!=other and other.down<=0 and p.distance_to(other.body.position)<1.85 and clear_hit(a,other) and (other!=me or not sneak or p.distance_to(other.body.position)<1):
				hurt(other,other.body.position-p)
				a.cool=[1.6,1.2,1.0][difficulty]
				break
	if a.escape!=Vector3.ZERO: return a.escape
	var goal = a.goal
	if goal.has("d") and goal.d not in drops: a.brain=0
	for base in rules.homes:
		if base.door!=null and not base.door.open and p.distance_to(base.door.pos)<1.65:
			var h = base
			if h.owner!=a.id and h.door.locked:
				if not a.has("picking"): a.picking=elapsed+[4.5,3.2,2.2][difficulty]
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
				bank(a,h)
				if h.door!=null and h.door.open: door(h.door,false)
				fortify(a,h)
			else:
				raid(a,h)
				a.memory.append(h.pos)
			refresh(h)
			a.brain=0
	while not a.path.is_empty():
		var v = a.path[0]
		var dir = Vector3(v.x-p.x,0,v.y-p.z)
		if dir.length()>0.38:
			return dir.normalized()
		a.path.pop_front()
	return Vector3.ZERO

func bot_jump(p):
	# A three-unit excavation needs more height than the normal hop.
	return 11.1 if world.shore_height(p)-p.y>2.45 else JUMP

func movement(a,dt):
	if a.has("doll"):
		if a.down>0:
			a.body.position=a.doll.position-Vector3.UP*.5
			for limb in ["armL","armR","legL","legR"]: a.model.get_node(limb).rotation.x=sin(a.down*12+limb.length()*3)*minf(1,maxf(0,a.down-3))
			return
		grove.recover(a)
	var body = a.body
	var dir = Vector3.ZERO
	var speed = 5.0
	a.shield=maxf(0,a.shield-dt)
	if a==me:
		ForestGear.relax(a.model)
	if a==me and driving!=null:
		Gear.drive(self,dt,input_dir())
		return
	if a==me and riding!=null:
		steer(dt)
		return
	if a.down<=0:
		if a==me:
			if state in ["play","build"]:
				dir = input_dir().rotated(Vector3.UP,yaw)
				speed = 2.3 if sneak or drawing or recoil>0 or chewing else (SPRINT if key(KEY_SHIFT) else 5.0)
		else:
			dir=bot_move(a)
			if body.is_on_floor() and body.is_on_wall() and dir.length_squared()>.01 and a.get("web",0)<=0: body.velocity.y=bot_jump(body.position)
			speed=SPRINT*[.68,.83,1.0][difficulty] if a.path.size()>9 else 5.0
	a.web=maxf(0,a.get("web",0)-dt)
	if a.web>0: speed=0
	a.brain-=dt
	a.push=a.push.move_toward(Vector3.ZERO,dt*19)
	body.velocity.x=dir.x*speed+a.push.x
	body.velocity.z=dir.z*speed+a.push.z
	if a==me and world.submerged(body.position):
		swim(body,dt,key(KEY_SPACE) and a.down<=0,dir)
	elif world.submerged(body.position):
		var dive=(a==me and key(KEY_CTRL)) or (a!=me and a.goal.has("d") and a.goal.pos.y<world.WATER and flat_dist(a.goal.pos,body.position)<2)
		body.velocity.y=-3.0 if dive else clampf((world.WATER+world.flood-body.position.y)*6.0+1.0,1.0,6.0)
		if not dive and body.is_on_wall(): body.velocity.y=6.6
		body.velocity.x*=0.6
		body.velocity.z*=0.6
	else: body.velocity.y-=dt*GRAVITY
	body.move_and_slide()
	body.position.x=clampf(body.position.x,-245,245)
	body.position.z=clampf(body.position.z,-245,245)
	if body.position.y< -66: respawn(a)
	if dir.length()>0.1:
		a.model.rotation.y=lerp_angle(a.model.rotation.y,atan2(-dir.x,-dir.z),0.25)
	var pace=Vector2(body.get_real_velocity().x,body.get_real_velocity().z).length()
	if body.is_on_floor() and not world.submerged(body.position) and pace>0.8 and a.down<=0:
		a.step_time-=dt
		if a.step_time<=0:
			a.step_index=(a.step_index+1)%4
			a.step.stream=footfalls[a.step_index]
			var quiet=a==me and sneak
			a.step_time=0.59 if quiet else (0.25 if pace>7 else 0.4)
			a.step.max_distance=5 if quiet else (32 if pace>7 else 20)
			a.step.volume_db=(-21 if quiet else (-8 if pace>7 else -9))-(16 if a==me else 0)
			if a!=me and me.body.position.distance_to(body.position)<32:
				var wall=PhysicsRayQueryParameters3D.create(me.body.position+Vector3.UP,body.position+Vector3.UP,1,[body.get_rid(),me.body.get_rid()])
				if get_world_3d().direct_space_state.intersect_ray(wall): a.step.volume_db-=9
			if DisplayServer.get_name()!="headless": a.step.play()
	else: a.step_time=0
	a.walk+=dt*speed*2.2
	var run=1.0 if speed>=SPRINT and dir.length()>0.1 and body.is_on_floor() else 0.0
	if a==me:
		sprint_blend=move_toward(sprint_blend,run,dt*4.5)
		aim_blend=move_toward(aim_blend,1 if drawing else 0,dt*5.6)
		cam.fov=75+6*sprint_blend-17*aim_blend
		run=sprint_blend
	Critters.pose(a.model,elapsed,run)
	if a==me: a.model.get_node("Tail").rotation.y*=-1
	var stride = sin(a.walk)*(0.56+0.39*run)*dir.length()
	a.model.get_node("legL").rotation.x=stride
	a.model.get_node("legR").rotation.x=-stride
	a.model.get_node("armL").rotation.x=-stride
	a.model.get_node("armR").rotation.x=stride
	if a==me:
		hands(dt)
		carried.visible=slot!=1 and run<.5
		held.visible=held.visible and run<.5
		if swing_time<=0: a.model.get_node("armR").rotation.x=lerpf(a.model.get_node("armR").rotation.x,stride,run)
		if selected_name=="Thorn bow": ForestGear.animate(self,dt)
	a.bite=maxf(0,a.get("bite",0)-dt)
	var bite=sin(PI*a.bite/.42)
	var head=a.model.get_node("Spine/Head")
	head.position=Vector3(-.14*aim_blend if a==me else 0.0,.74-.17*bite,-.07-.32*bite)
	head.rotation.x-=.49*bite
	head.get_node("Jaw").position.y=-.26-.105*bite*absf(sin(15*a.bite))
	if a.bite>0:
		a.model.get_node("armL").rotation.x=bite*1.34
		a.model.get_node("armR").rotation.x=bite*1.34
	a.model.scale.y=0.66 if a==me and sneak else 1.0
	a.model.rotation.z=1.45 if a.down>0 else 0.0

func input_dir():
	return Vector3(int(key(KEY_D))-int(key(KEY_A)),0,int(key(KEY_S))-int(key(KEY_W))).normalized()

func respawn(a):
	var h=rules.respawn_home(a)
	a.body.position=Vector3(0,.5,0)
	if h:
		for i in 16:
			var pos=h.pos+Vector3(0,.18,1.65+i/8).rotated(Vector3.UP,i*2.4)
			if not a.body.test_move(Transform3D(Basis.IDENTITY,pos),Vector3.UP*.04,null,.01,true):
				a.body.position=pos
				break
	a.shield=3.0
	a.push=Vector3.ZERO
	a.path.clear()
	a.escape=Vector3.ZERO
	if a==me: say("Back in play   /   3 seconds of protection")
	a.body.velocity=Vector3.ZERO
	a.brain=0

func recover_at_home(a):
	if a.down>0 or a.hp>=3 or elapsed<a.get("heal_at",0): return
	for h in rules.homes:
		if h.owner==a.id and h.display and a.body.position.distance_to(h.pos)<2.6:
			a.hp+=1
			a.heal_at=elapsed+3
			if a==me: say("Resting at home   /   +1 HP",1.2)
			return

func defenses(dt):
	for h in rules.homes+posts: h.timer-=dt
	for b in pieces:
		var h=b.home
		if not b.kind in ["Alarm","Turret","Spring trap","Cannon","Guard tower"]: continue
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
			if a==me and sneak and not h.alarm and v.length()>5: continue
			if b.kind=="Alarm" and v.length()<5:
				h.alarm=true
				if a==me: say("ALARM   /   Press E at the red sensor to disable",0.6)
			if b.kind=="Cannon" and b.ammo<=0: continue
			if b.kind not in ["Cannon","Guard tower","Turret"] or elapsed<b.get("reload",0): continue
			var reach=(15 if h.alarm else 10) if b.kind=="Turret" else 23
			if v.length()>=reach: continue
			var trace=PhysicsRayQueryParameters3D.create(b.pos+Vector3.UP*b.height,a.body.position+Vector3.UP,7,[b.node.get_rid()])
			trace.hit_from_inside=true
			var seen=get_world_3d().direct_space_state.intersect_ray(trace).get("collider")
			if seen!=a.body and not (a==me and driving!=null and seen==driving.node): continue
			fire(b,a)
			b.reload=elapsed+{"Turret":.92,"Cannon":2.1,"Guard tower":1.12}[b.kind]

func event(index):
	grove.event(self,index)

func _physics_process(dt):
	if state=="menu":
		menu_time+=dt
		Critters.pose(mascot,menu_time,0)
		mascot.rotation.y=PI+.22+.25*sin(menu_time)
		mascot.get_node("Spine").position.y=.76+.016*sin(3*menu_time)
	if state in ["menu","pause","end","catalog","pack","materials"]: return
	if state!="play" and (drawing or chewing): cancel_use()
	if chewing and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): chewing=false
	if rules.left<=dt:
		rules.left=0
		state="end"
		for track in supplies.music: track.stop()
		stalker.music.stop()
		if stalker.body: stalker.body.hide()
		stop_alarms()
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		preview.visible=false
		return
	elapsed+=dt
	crash_time=maxf(0,crash_time-dt)
	supplies.tick(self,dt)
	grove.tick(self,dt)
	world.animate_wildlife(elapsed)
	var before = rules.left
	var was_night=rules.night()
	for a in rules.players:
		if a.down>0 and a.down<=dt: respawn(a)
	rules.tick(dt)
	if chewing and slot==0 and me.cool<=0 and me.down<=0: chop(me)
	if rules.night()!=was_night:
		world.light(rules.night())
		supplies.dusk(self,rules.night())
	if not rules.night() and rules.phase_left()<=15 and not hunt.preview:
		hunt.announce(self)
		say("Moon acorn at dusk   /   Look for the blue star")
	if not was_night and rules.night():
		hunt.spawn(self)
		say("Raids open   /   Race for the $1,000 moon acorn!")
	stalker.tick(self,dt)
	if was_night and not rules.night():
		hunt.dawn(self)
		say("Sunrise   /   Fresh treasure in the forest")
	if before>60 and rules.left<=60: say("Final minute! All properties revealed.",5)
	if event_index<4 and elapsed>=150*(event_index+1):
		event(events[event_index])
		event_index+=1
	notice_time-=dt
	impact=maxf(0,impact-dt*6)
	sneak=state=="play" and me.down<=0 and driving==null and riding==null and not world.submerged(me.body.position) and key(KEY_CTRL)
	if state=="pick":
		angle=clampf(angle+input_dir().x*dt*2.4,-PI,PI)
		if not lock in pieces or lock.pos.distance_to(me.body.position)>3: state="play"
	advance_shots(dt)
	defenses(dt)
	for a in rules.players:
		movement(a,dt)
		recover_at_home(a)
		collect_nearby(a)
	camera_update()
	closest_action()
	if slot>=TOOLS.size()+me.bag.size() or selected_name!=slot_name(slot): select_slot(mini(slot,TOOLS.size()+me.bag.size()-1))
	target_piece()
	for d in drops:
		if d.item.value: d.node.rotation.y+=dt*1.8


func fortify(a,h):
	for i in [5,4,6]:
		var stock=supply(a,resource_for(i))
		if stock==null: continue
		if stock.count<COST[i]: continue
		var exists=false
		for b in pieces:
			if b.home==h and b.kind==BUILD[i]: exists=true
		if exists: continue
		var offset=[Vector3(1.52,0,1.48),Vector3(-2,0,8.7),Vector3(0,0,2)][i-4]
		part(h,BUILD[i],h.pos+offset,0)
		stock.count-=COST[i]
		if stock.count==0: a.bag.erase(stock)
		return

func stop_alarms():
	for b in pieces:
		if b.has("speaker") and is_instance_valid(b.speaker):
			b.speaker.stop()
			b.speaker.stream=null

func _exit_tree():
	if is_instance_valid(bush) and bush.get_parent()==null: bush.free()
	if not lamp.is_inside_tree() and lamp.get_parent()==null: lamp.free()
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
	bow_model=ForestGear.bow(world)
	a.model.add_child(bow_model)
	bow_model.visible=false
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
		barrel.material_override=world.paint(["744327","8ea138","fffbd2"][i])
		held.add_child(barrel)
	world.facet(held,Vector3(0,.092,-.25),Vector3(.19,.086,.27),"96aa47")
	add_child(lamp)
	held.visible=false
	carried=Node3D.new()
	hand.add_child(carried)
	carried.position=held.position
	select_slot(0)

func slot_name(index):
	if index>=0 and index<TOOLS.size(): return TOOLS[index]
	var i=index-TOOLS.size()
	return me.bag[i].title if i<me.bag.size() else ""

func scroll_slot(step):
	var index=posmod(slot+step,TOOLS.size()+me.bag.size())
	while slot_name(index) in missing_tools:
		index=posmod(index+step,TOOLS.size()+me.bag.size())
	select_slot(index)

func select_slot(index):
	if slot_name(posmod(index,TOOLS.size()+me.bag.size())) in missing_tools: return
	cancel_use()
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
		if me.bag[slot-TOOLS.size()].value>0 or selected_name in supplies.EXTRA: prop.get_child(-1).visible=false
		carried.add_child(prop)
		prop.scale=Vector3.ONE*0.48
		prop.position=Vector3(0,-0.29,-0.13)
	elif slot not in [0,1,5]:
		world.facet(carried,Vector3(.075,0,.036),Vector3(.14,.065,.32),"91ac3d").rotation.y=-.55
		world.box(carried,Vector3(0,0,-0.17),Vector3(0.067,0.075,0.82),"935831")
		world.box(carried,Vector3(0,0,0.13),Vector3(0.08,0.09,0.24),"443034")
		if slot==4:
			for side in [-1,1]:
				world.beam(carried,Vector3(0,0,-0.52),Vector3(0,side*0.30,-0.46),0.079,"839eaa")
				world.beam(carried,Vector3(0,side*0.30,-0.46),Vector3(0,side*0.46,-0.31),0.044,"c2dfe7")
		elif slot==2:
			world.ball(carried,Vector3(0,0,-0.7),Vector3(0.33,0.085,0.5),"9caeb4")
		else:
			world.box(carried,Vector3(0,0,-0.47),Vector3(0.23,0.44,0.23),"46535e")
			for s in [-1,1]: world.box(carried,Vector3(0,0.21*s,-0.47),Vector3(0.25,0.052,0.25),"a1b6b7")

func discard(index,one=false):
	if index<TOOLS.size():
		if index not in [1,2,3,4] or TOOLS[index] in missing_tools: return
		var old=slot
		select_slot(index)
		var model=(held if index==1 else carried).duplicate()
		world.add_child(model)
		model.visible=true
		model.scale=Vector3.ONE*1.18
		model.position=me.body.position+Vector3.UP*.61
		model.rotation.x=.86
		var item={"title":TOOLS[index],"value":0,"count":1}
		drops.append({"pos":me.body.position,"item":item,"owner":me.id,"node":model,"protected_owner":-1,"until":elapsed+1.75})
		missing_tools.append(item.title)
		select_slot(5 if old==index else old)
	else:
		var i=index-TOOLS.size()
		if i>=me.bag.size(): return
		var item=me.bag[i]
		if one and item.get("count",1)>1:
			item.count-=1
			item=item.duplicate()
			item.count=1
		else:
			me.bag.remove_at(i)
			if slot>index: slot-=1
		drop(me.body.position,item,me.id)
		select_slot(mini(slot,TOOLS.size()+me.bag.size()-1))
	drops.back().left_here=true
	say("Dropped "+drops.back().item.title)

func drop_selected(one=false):
	discard(slot,one)

func use_tool():
	if me.down>0: return
	if selected_name=="Thorn bow":
		if me.cool<=0 and not drawing:
			drawing=true
			fx.play("draw",me.body.position+Vector3.UP)
			charge=0
			recoil=0
		return
	if slot in [0,2,3,4,5]:
		swing_time=0.42
		if slot==0 and me.cool<=0: me.bite=.42
		if me.cool>0: return
		if slot!=0: fx.play(["chew","click","dig","hammer","mine","punch"][slot],me.body.position+Vector3.UP)
		if slot!=5 and hit_structure():
			if slot==0: fx.play("chew",me.body.position+Vector3.UP)
			if slot==0: chewing=false
			return
	match slot:
		0: chop(me)
		1:
			fx.play("click",me.body.position+Vector3.UP)
			lamp.visible=not lamp.visible
		2: dig()
		3: pass
		4: mine()
		5: punch()
		_:
			if selected_name in supplies.EXTRA and selected_name!="Sunken crown":
				supplies.use(self,me.bag[slot-TOOLS.size()])
			elif selected_name=="Clay": backfill()
			elif selected_name in MATERIAL_NAMES: open_catalog()
			else: interact()
	if slot in [0,2,4] and me.cool>0: impact=1

func hands(dt):
	draw_amount=move_toward(draw_amount,1.0 if slot==1 else 0.0,dt*3.8)
	held.visible=slot==1 or draw_amount>0.01
	held.scale=Vector3.ONE*maxf(draw_amount,0.01)
	var arm=me.model.get_node("armR")
	arm.position.x=0.1
	if lamp.visible or (swing_time>0 and slot!=0) or selected_name in ["Shotgun","Rocket launcher"]: me.model.rotation.y=lerp_angle(me.model.rotation.y,yaw,0.32)
	swing_time=maxf(0,swing_time-dt)
	var target=1.22 if slot>=TOOLS.size() else (0.0 if slot in [0,5] else 0.64)
	carried.rotation.z=-0.32 if slot<TOOLS.size() else 0.0
	carried.rotation.x=pitch-target if selected_name in ["Shotgun","Rocket launcher"] else 0.0
	target=lerpf(target,1.54+pitch,draw_amount)
	if slot!=0: arm.rotation.x=target+sin(swing_time/0.42*PI)*(1.1+pitch*0.79)
	held.rotation.x=pitch-arm.rotation.x
	lamp.global_position=held.to_global(Vector3.FORWARD*0.48)
	lamp.rotation=Vector3(pitch,yaw,0)

func swim(body,dt,stroke,steer_dir=Vector3.ZERO):
	var dir=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	var thrust=5.2 if stroke else 0.0
	var motion=dir*thrust if stroke else steer_dir*3.2
	body.velocity.x=motion.x
	body.velocity.z=motion.z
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
	return [[9,26,27],[25,28,29,30],BRICK,[4,5,6,20],[12,14,15,16,24],[22],[34,35,36,37]][tab]

func choose_piece(id):
	if id not in catalog_items(): return
	selection=id
	if id==BRANCH: next_design()
	finish_index=0
	state="build"
	turn=0
	base_height=roundf(me.body.position.y/3.0)*3
	level=0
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
	if state in ["play","build"] and me.down<=0 and riding==null and driving==null:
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
	if b.kind=="Branch room" and pieces.any(func(piece): return piece.kind=="Branch room" and piece.anchor==b.node):
		say("Remove the outermost room first")
		return
	if b.kind=="Branch room" and rules.players.any(func(a): return Hollow.branch_at(b.home,a.body.position)==b.node):
		say("Wait until the branch room is empty to remove it")
		return
	set_highlight(null)
	destroy(b)
	say("Removed "+b.kind)

func chop(a):
	if a.cool>0 or a.down>0: return
	var best=1.67
	var index=-1
	for i in world.trees.size():
		var tree=world.trees[i]
		var d=tree[0].distance_to(a.body.position)
		if tree[2]<world.tree_hits(tree) and d<best:
			index=i
			best=d
	if index<0:
		if a==me:
			chewing=false
			say("Move closer to a tree to chew")
		return
	if supply(a)==null and a.bag.size()>=20:
		if a==me: chewing=false; say("Free a backpack slot first")
		return
	var tree=world.trees[index]
	a.cool=0.43
	fx.play("chew",a.body.position+Vector3.UP)
	a.bite=.42
	if a==me:
		impact=.74
		for j in 5:
			var chip=world.facet(world,tree[0]+Vector3.UP*1.28,Vector3(.093,.061,.138),"e3ab67")
			var tween=create_tween()
			var target=tree[0]+Vector3(.83*cos(j*2.4),.45+.15*j,.83*sin(j*2.4))
			tween.tween_property(chip,"position",target,.19)
			tween.tween_property(chip,"scale",Vector3.ONE*.005,.12)
			tween.tween_callback(chip.queue_free)
		if tree[2]+1>=world.tree_hits(tree): chewing=false
		swing_time=0.42
		var v=tree[0]-a.body.position
		a.model.rotation.y=atan2(-v.x,-v.z)
	damage_tree(index,1,a)

func damage_tree(index,damage,a=null):
	var tree=world.trees[index]
	var hits=world.tree_hits(tree)
	if tree[2]>=hits: return
	tree[2]=mini(hits,tree[2]+damage)
	if a==null or a==me:
		drop(tree[0],{"title":"Metal","count":1,"value":0})
		if randf()<.22: drop(tree[0]+Vector3.RIGHT*.21,supplies.item("Pinecone"))
	else:
		var resin=supply(a,"Metal")
		if resin: resin.count+=1
		elif a.bag.size()<Rules.LIMIT: a.bag.append({"title":"Metal","count":1,"value":0})
	if tree[2]<hits:
		if a==me: say("Tree   /   %d of %d bites"%[tree[2],hits])
		return
	supplies.remember_tree(world,index,elapsed)
	world.fell(index)
	yield_material(a,tree[0],"Timber",hits)

func yield_material(a,p,resource,hits):
	var count=randi_range(3*hits-3,3*hits)
	if a==null: drop(p,{"title":resource,"count":count,"value":0})
	elif a==me: harvest(resource,count)
	elif supply(a,resource)!=null: supply(a,resource).count+=count
	else: a.bag.append({"title":resource,"count":count,"value":0})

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
	var moat=false
	for b in pieces:
		if b.kind!="Bridge" or b.get("high_span",false) or b.rotation%2!=turn%2: continue
		for side in [-1,1]:
			var next=b.pos+axis*side*(3+b.length/2)
			if flat_dist(next,cursor)<2.45:
				cursor=next
				linked=true
	for j in range(-30,31):
		var test=cursor+axis*j*0.1
		if open_cut(test):
			moat=true
			break
	if moat:
		var point=cursor+axis*0.001
		if not open_cut(point):
			var closest=INF
			for j in range(-30,31):
				if abs(j)<closest and open_cut(cursor+axis*j*0.1):
					point=cursor+axis*j*0.1
					closest=abs(j)
		var ends=[]
		var bank=[]
		for side in [-1,1]:
			var end=point
			for j in 64:
				if not open_cut(end): break
				end+=axis*side*0.1
			var at_bank=not open_cut(end)
			if at_bank:
				var dry=end
				var dug=end-axis*side*0.1
				for k in 12:
					var mid=(dry+dug)/2
					if open_cut(mid): dug=mid
					else: dry=mid
				end=(dry+dug)/2
				bank.append(world.shore_height(end))
			ends.append(end)
		if not linked and bank.is_empty(): return
		var lo=(ends[0]-cursor).dot(axis)
		var hi=(ends[1]-cursor).dot(axis)
		if linked:
			lo=maxf(-3,lo)
			hi=minf(3,hi)
		elif hi-lo>6:
			if not open_cut(ends[0]-axis*0.04) and (absf(lo)<hi or open_cut(ends[1]+axis*0.04)): hi=lo+6
			else: lo=hi-6
		span=hi-lo
		cursor+=axis*(hi+lo)/2
		if not linked: cursor.y=bank[0]
		bridge_valid=span>0.28 and level==0
		return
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
	tower_mount=null
	high_span=false
	anchored=false
	wall_turn=-1
	snap_height=base_height+level*3.0
	edge=null
	span=6.0
	bridge_valid=false
	branch_wall=null
	if selection==BRANCH:
		pick_branch_wall()
		return
	if selection in FURNISH:
		var p=me.body.position
		var target=p+Vector3.FORWARD.rotated(Vector3.UP,yaw)*clampf(1.24/maxf(.1,-sin(pitch)),1.1,3.5)
		cursor=target.snapped(Vector3(.125,1,.125))
		cursor.y=snap_height
		for h in rules.homes:
			if h.owner!=0 or not h.get("hollow",false): continue
			if Hollow.inside(h,p) or Hollow.inside(h,cursor):
				cursor.y=h.pos.y+(Hollow.LOFT if p.y-h.pos.y>2.8 else 0.0)
				if flat_dist(cursor,h.pos)<Hollow.R+.4 and not Hollow.branch_at(h,cursor):
					var v=cursor-h.pos
					var offset=Vector3(v.x,0,v.z).limit_length(Hollow.R-.39-furniture_radius(selection))
					cursor=h.pos+offset+Vector3.UP*v.y
				return
		if selection not in [15,32]: return
		cursor.y=world.earth.floor_at(cursor)
		return
	if selection==9:
		if elevated_bridge(): return
		cursor.y=0
		bridge_fit()
		return
	if selection==13:
		fit_fence()
		return
	if selection==1:
		var closest=2.35
		var snap_point=cursor
		for b in pieces:
			if b.kind!="Bridge" or b.home.owner!=0 or absf(b.pos.y-snap_height)>1.6: continue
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
	snap_structure()

func supported():
	if selection==9: return bridge_valid and (high_span or open_cut(cursor) or world.shore_height(cursor)<World.WATER)
	if selection==13: return span>=0.42
	if edge!=null and selection==1: return edge in pieces
	if anchored or selection in [0,25]: return true
	if selection==17 and world.earth.surface_at(cursor)<cursor.y-1:
		for direction in [Vector3.LEFT,Vector3.RIGHT,Vector3.BACK,Vector3.FORWARD]:
			if absf(world.earth.floor_at(cursor+direction*1.1)-cursor.y)<0.25: return true
	var ground_y=world.earth.floor_at(cursor)
	if absf(ground_y-cursor.y)<0.45: return true
	for b in pieces:
		var dy=cursor.y-b.pos.y
		var dist=flat_dist(cursor,b.pos)
		if b.kind in ["Bridge","Deck","Foundation"] and absf(dy)<0.22:
			if dist<=3.15 or (selection in [9,10,11] and dist<=6.01): return true
		if absf(dy-3)<0.22:
			if b.kind in ["Wall","Window","Door","Roof","Deck","Stairs","Foundation","Guard tower"] and dist<=3.25: return true
			if b.kind=="Stairs" and dist<=6.01: return true
	return false

func furniture_radius(id):
	return .84 if id in [15,36] else .65 if id==31 else .5 if id==35 else .43

func interior_at(p):
	for h in rules.homes:
		if h.owner!=0: continue
		var delta=p-h.pos
		var margin=furniture_radius(selection)
		if h.get("hollow",false):
			var branch=Hollow.branch_at(h,p)
			if branch:
				var local=branch.to_local(p)
				var size=branch.get_meta("size")
				if branch.get_meta("entry") and absf(local.x)<.64+margin: return null
				for child in h.branches:
					if child==branch: continue
					var near=child.to_local(p)
					if absf(near.y)<.25 and near.z> -1.31 and near.z<.02 and absf(near.x)<1.12: return null
				if absf(local.x)<=size.x-.12-margin and local.z>margin+.3 and local.z<size.y-.13-margin and absf(local.y)<.23: return h
				return null
			if flat_dist(p,h.pos)>Hollow.R-.32-margin or flat_dist(delta,Hollow.LADDER)<.52+margin: continue
			if absf(delta.y-Hollow.LOFT)<.23:
				if (absf(delta.x)<2.85+margin and delta.z>-.54-margin and delta.z<3.62+margin) or flat_dist(delta,Vector3.ZERO)>5.43-margin: continue
			elif absf(delta.y)>.23: continue
			elif delta.z< -4.68 or (delta.z>3.8 and absf(delta.x)<1.28): continue
			for limb in h.branches:
				var local=limb.to_local(p)
				if absf(local.y)<.25 and -1.7<local.z and local.z<.01 and absf(local.x)<1.25: return null
		elif absf(delta.y)>.23 or maxf(absf(delta.x),absf(delta.z))>2.23: continue
		var sides={}
		var covered=false
		for b in pieces:
			if not is_same(b.home,h): continue
			if b.kind in ROOFS and b.pos.distance_to(h.pos)<.28: covered=true
			if b.kind in ["Door","Window","Wall"] and b.pos.distance_to(h.pos+b.node.basis.z*(Hollow.R if h.get("hollow",false) else 3.0))<.21: sides[b.rotation%4]=true
		if covered and sides.size()==4: return h
	return null

func next_design():
	if design_bag.is_empty():
		design_bag=range(Hollow.SIZES.size())
		design_bag.shuffle()
	design=design_bag.pop_back()

func pick_branch_wall():
	var p=me.body.position
	cursor=p
	port_id=-1
	var dir=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	for h in rules.homes:
		if h.owner!=0 or not h.get("hollow",false): continue
		var upper=absf(p.y-h.pos.y-Hollow.LOFT)<1.16
		if not upper and absf(p.y-h.pos.y)>1.18: continue
		var limb=Hollow.branch_at(h,p)
		if limb:
			var size=limb.get_meta("size")
			var local=limb.to_local(p)
			var ray=limb.basis.inverse()*dir
			var nearest=INF
			for i in [0,1,3,2]:
				var normal=Vector3.BACK.rotated(Vector3.UP,i*PI/2)
				if ray.dot(normal)<.001: continue
				var point=Hollow.port(size,i) if i!=2 else Vector3.ZERO
				var distance=(point-local).dot(normal)/ray.dot(normal)
				if distance<nearest:
					nearest=distance
					port_id=i
			if port_id==2 or port_id<0: return
			cursor=limb.to_global(Hollow.port(size,port_id))
			for b in pieces:
				if b.node==limb:
					turn=(b.rotation+port_id)%4
					branch_wall=b
				if b.anchor==limb and b.get("port",-1)==port_id:
					branch_wall=null
					return
			return
		if flat_dist(h.pos,p)>Hollow.R: continue
		var v=p-h.pos
		v.y=0
		var along=v.dot(dir)
		var point=v+dir*(sqrt(maxf(0,along*along+Hollow.R*Hollow.R-v.length_squared()))-along)
		turn=posmod(roundi(atan2(point.x,point.z)/(PI*.5)),4)
		cursor=h.pos+Vector3.BACK.rotated(Vector3.UP,turn*PI/2)*Hollow.R+Vector3.UP*(Hollow.LOFT if upper else 0.0)
		for b in pieces:
			if not is_same(b.home,h) or not b.node.visible or b.pos.distance_to(cursor)>.1: continue
			if b.kind=="Branch room": branch_wall=null; return
			if b.kind in ["Wall","Window","Door","Loft wall"]: branch_wall=b
		return

func branch_clear():
	if branch_wall==null or branch_wall not in pieces or not branch_wall.node.visible: return false
	var h=branch_wall.home
	if h.owner!=0 or not Hollow.inside(h,me.body.position): return false
	var basis=Basis(Vector3.UP,turn*PI/2)
	var size=Hollow.SIZES[design]
	var center=cursor+basis.z*size.y*.5
	if maxf(absf(center.x),absf(center.z))>237: return false
	for other in rules.homes:
		if is_same(other,h): continue
		if flat_dist(center,other.pos)<(17 if other.owner>0 else 11): return false
	for b in pieces:
		if b==branch_wall: continue
		if is_same(h,b.home) and b.kind in ["Foundation","Roof","Door","Window","Wall","Loft wall","Display"]: continue
		var d=basis.inverse()*(b.pos-cursor)
		if absf(d.y)<2.91 and d.z> -1.44 and d.z<size.y+.3 and absf(d.x)<(1.32 if d.z<0 else size.x+.24): return false
	for x in [-size.x,0,size.x]:
		for z in [.4,size.y*.5,size.y]:
			if world.earth.floor_at(cursor+basis*Vector3(x,0,z))>cursor.y+.12: return false
	var query=PhysicsShapeQueryParameters3D.new()
	query.shape=BoxShape3D.new()
	query.shape.size=Vector3(2*size.x+.22,2.78,size.y-.22)
	query.transform=Transform3D(basis,center+basis.z*.29+Vector3.UP*1.56)
	query.collision_mask=5
	query.exclude=[branch_wall.node.get_rid(),me.body.get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func can_place():
	if selection==BRANCH: return branch_clear()
	if flat_dist(cursor,me.body.position)>17 or maxf(absf(cursor.x),absf(cursor.z))>241: return false
	for h in rules.homes:
		if h.owner<=0: continue
		var extents=Vector2.ONE*Hollow.R if selection==25 else Vector2(3,3) if selection in [0,8,10,18,19,21] else (Vector2(1.3,3) if selection>=9 else (Vector2(3,0.15) if selection in [1,2,3] else Vector2(0.5,0.5)))
		var rot=edge_turn if edge!=null else (wall_turn if wall_turn>=0 and selection in [1,2,3] else turn)
		if selection==9: extents.y=span/2
		if selection==13: extents=Vector2(span/2,0.1)
		if edge!=null: extents.x=span/2
		var local=(h.pos-cursor).rotated(Vector3.UP,-rot*PI/2)
		if (Vector2(local.x,local.z).abs()-extents).max(Vector2.ZERO).length()<(3.25 if selection==9 else KEEP_OUT): return false
	if selection in FURNISH:
		var home=interior_at(cursor)
		if home==null:
			if selection not in [15,32] or not supported() or world.submerged(cursor): return false
			for site in rules.homes:
				if flat_dist(site.pos,cursor)<Hollow.R+.95 or Hollow.branch_at(site,cursor): return false
		var radius=furniture_radius(selection)
		if flat_dist(me.body.position,cursor)<radius+.38: return false
		for b in pieces:
			if b.kind=="Branch room":
				var q=b.node.to_local(cursor)
				var size=b.node.get_meta("size")
				if home==null and absf(q.x)<size.x+.35+radius and q.z>-.5 and q.z<size.y+.22+radius: return false
				continue
			if b.kind in ["Foundation","Deck","Wall","Window"]+ROOFS: continue
			var clearance=furniture_radius(BUILD.find(b.kind)) if BUILD.find(b.kind) in FURNISH else .8
			if b.pos.distance_to(cursor)<radius+clearance: return false
		return true
	if selection==21:
		if world.shore_height(cursor)<World.WATER: return false
		for other in pieces:
			if other.kind in ["Guard tower","Deck","Foundation"] and absf(other.pos.y-cursor.y)<2.9:
				var diff=(other.pos-cursor).abs()
				if diff.x<5.99 and diff.z<5.99: return false
	if selection==22:
		if world.submerged(cursor) or flat_dist(cursor,me.body.position)<2: return false
		var q=PhysicsShapeQueryParameters3D.new()
		q.shape=BoxShape3D.new()
		q.shape.size=Vector3(1.96,1.76,3.15)
		q.transform=Transform3D(Basis(Vector3.UP,turn*PI/2),cursor+Vector3.UP*1.24)
		if get_world_3d().direct_space_state.intersect_shape(q,1): return false
	if not supported(): return false
	if not enough_room(): return false
	if selection in [0,25]:
		if selection==25:
			var volume=PhysicsShapeQueryParameters3D.new()
			volume.shape=CylinderShape3D.new()
			volume.shape.radius=Hollow.R+.38
			volume.shape.height=6.14
			volume.transform=Transform3D(Basis.IDENTITY,cursor+Vector3.UP*3.23)
			volume.collision_mask=5
			volume.exclude=[me.body.get_rid()]
			if get_world_3d().direct_space_state.intersect_shape(volume,1): return false
			if absf(flat_dist(cursor,me.body.position)-Hollow.R)<.8: return false
		for tree in grove.elders:
			if flat_dist(cursor,tree.position)<9: return false
		for other in rules.homes:
			if flat_dist(cursor,other.pos)<(14 if selection==25 or other.get("hollow",false) else 7) and absf(cursor.y-other.pos.y)<2.9: return false
		if world.shore_height(cursor)<World.WATER: return false
		return absf(cursor.y-foundation_height(cursor))<0.25
	var h=build_anchor(cursor)
	if h!=null:
		if h.owner>0 and selection!=9: return false
		if selection==7 and (h.owner!=0 or h.display!=null or not h in rules.homes): return false
		if selection==3 and h.door!=null and absf(h.door.pos.y-cursor.y)<0.2: return false
	elif selection==7: return false
	for b in pieces:
		if absf(cursor.y-b.pos.y)>0.25: continue
		if selection==17 and b.kind=="Deck" and maxf(absf(b.pos.x-cursor.x),absf(b.pos.z-cursor.z))<4: return false
		if b.kind in ["Foundation","Deck","Bridge"] and selection not in [9,10]: continue
		if selection in [1,2,3] and b.kind in ["Wall","Window","Door","Passage"] and b.rotation%2==(wall_turn if wall_turn>=0 else turn)%2 and edge==null:
			var offset=b.node.to_local(cursor)
			if absf(offset.z)<0.2 and absf(offset.x)<5.98: return false
		if selection==13 and b.kind=="Fence" and b.rotation%2==turn%2:
			var local=b.node.to_local(cursor)
			if absf(local.z)<0.18 and absf(local.x)<(span+b.length)*0.5-0.02: return false
		if selection in [9,10] and b.kind=="Guard tower" and flat_dist(cursor,b.pos)<3.05: return false
		if b.kind=="Bridge" and selection==9:
			var apart=(cursor-b.pos).rotated(Vector3.UP,-turn*PI/2)
			var limit=Vector2(1.3,b.length/2) if b.rotation%2==turn%2 else Vector2(b.length/2,1.3)
			if absf(apart.x)<1.29+limit.x and absf(apart.z)<span/2+limit.y-0.01: return false
		if selection in [8,18,19]:
			if b.kind in ROOFS and b.pos.distance_to(cursor)<5.95: return false
		elif b.kind not in ROOFS and b.pos.distance_to(cursor)<0.8: return false
	return true

func place():
	if not can_place():
		if selection==BRANCH: say("Aim at a clear wall or press R for another room size")
		elif selection in FURNISH: say("Choose a clear spot for the planter" if selection in [15,32] else "Find clear space inside your hollow")
		elif selection==9: say("Aim across open water or a dug moat, clear of cabin walls")
		elif selection==21: say("Find a clear 6 m square outside rival territory")
		else: say("Check support, clearance and the 12 m rival boundary")
		return
	var needed=resource_for(selection)
	var stack=supply(me,needed)
	if stack==null or stack.count<COST[selection]: say("Need %d %s"%[COST[selection],needed]); return
	spend(stack,COST[selection])
	owns_new=true
	if selection in [0,25]:
		cabin(cursor,0,selection==25)
	elif selection==BRANCH:
		var h=branch_wall.home
		var room=part(h,"Branch room",cursor,turn,h.style)
		room.anchor=branch_wall.node
		room.port=port_id
		if port_id>=0: Hollow.toggle_port(branch_wall.node,port_id,false)
		elif branch_wall.kind!="Door":
			branch_wall.node.hide()
			branch_wall.node.collision_layer=0
		next_design()
		h.branches.append(room.node)
		fx.play("hammer",cursor)
		branch_wall=null
	else:
		var h=interior_at(cursor) if selection in FURNISH else build_anchor(cursor)
		if selection==10:
			for existing in pieces.duplicate():
				if existing.kind in ROOFS and (existing.pos+Vector3.UP*3).distance_to(cursor)<0.2:
					destroy(existing)
		if selection==21 and tower_mount!=null: h=tower_mount.home
		elif h==null or h.owner<0 or selection in [9,10,11] or edge!=null or selection in [12,13,14,16,21,22,23,24]:
			h={"pos":cursor,"style":0,"owner":0,"display":null,"door":null,"disabled":false,"alarm":false,"timer":0.0,"stash":[]}
			posts.append(h)
		var rot=edge_turn if edge!=null else (wall_turn if wall_turn>=0 and selection in [1,2,3] else turn)
		var style=FINISHES[finish_index] if selection in STRUCTURES else 0
		var piece=part(h,BUILD[selection],cursor,rot,style,span)
		if selection in FURNISH:
			for roof in pieces:
				if roof.kind in ROOFS and is_same(roof.home,h) and roof.pos.distance_to(h.pos)<.28: piece.anchor=roof.node
			var limb=Hollow.branch_at(h,cursor)
			if limb: piece.anchor=limb
		if edge!=null: piece.anchor=edge.node
		if selection==21:
			if tower_mount!=null: piece.anchor=tower_mount.node
			say("Guard tower   /   Press E at the ladder to climb")
		if high_span: piece.high_span=true
		if selection==17:
			for foundation in pieces:
				if foundation.kind!="Foundation": continue
				for tile in foundation.panels:
					if tile.pos.distance_to(cursor)<0.1:
						tile.node.visible=false
						tile.shape.disabled=true
						piece.cover=tile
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
	if selection==20: say("Pinecone launcher empty • E to load nearby")
	elif selection!=21: say("Built "+BUILD[selection])

func collect_nearby(a):
	if a.down>0 or (a==me and (riding!=null or driving!=null)): return
	var p=a.body.position
	for d in drops.duplicate():
		if p.distance_squared_to(d.pos)>2.8:
			if d.owner==a.id: d.left_here=false
			continue
		if not rules.may_take(a,d.protected_owner): continue
		if d.item.title not in TOOLS and a.bag.size()>=Rules.LIMIT and (d.item.value>0 or supply(a,d.item.title)==null): continue
		var ray=PhysicsRayQueryParameters3D.create(p+Vector3.UP,d.pos+Vector3.UP*0.65,1,[a.body.get_rid()])
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty(): pickup(a,d)

func harvest(resource,amount):
	var stack=supply(me,resource)
	if stack!=null: stack.count+=amount
	elif me.bag.size()<Rules.LIMIT: me.bag.append({"title":resource,"count":amount,"value":0})
	else:
		drop(me.body.position,{"title":resource,"count":amount,"value":0})
		say("Pack full. Harvest left at your feet.")
		return
	say("+%d %s"%[amount,resource])

func mine():
	if me.cool>0: return
	var target
	var limit=4.4
	var forward=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	for rock in world.deposits:
		var delta=rock.pos-me.body.position
		if delta.length()<limit and forward.dot(delta.normalized())>0.35:
			target=rock
			limit=delta.length()
	if target==null: say("Face a boulder"); return
	swing_time=0.42
	hit_rock(me,target)

func hit_rock(a,target,damage=1):
	if a and a!=me: fx.play("mine",target.pos)
	if a!=null: a.cool=0.42
	target.hp-=damage
	if target.hp>0:
		target.model.scale*=0.93
		if a==me: say("%s   /   %d more strikes"%["Stone",target.hp])
		return
	yield_material(a,target.pos,"Stone",world.rock_hits(target.size))
	supplies.remember_rock(target,elapsed)
	world.deposits.erase(target)
	world.boulders.erase(target.pos)
	target.model.queue_free()
	target.node.queue_free()
	nav_dirty=true

func dig():
	if me.cool>0: return
	var origin=me.body.position+Vector3.UP*1.42
	var dir=Vector3.FORWARD.rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
	var ray=PhysicsRayQueryParameters3D.create(origin,origin+dir*(7.5 if pitch>0.7 else 5.6),1,[me.body.get_rid()])
	var hit=get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit or (hit.collider.collision_layer&2)==0:
		say("Aim at soil, a tunnel wall or the ceiling")
		return
	var point=hit.position+dir*0.055
	var base=floori(point.y/3.0)*3
	if absf(hit.normal.y)<0.6 and absf(pitch)<0.62: base=roundi(me.body.position.y/3)*3
	var thickness=clampf(world.shore_height(point)-base,0.1,3.0)
	if excavate(world.earth.tile(point),base):
		me.cool=0.3
		swing_time=0.42
		harvest("Clay",randi_range(maxi(1,ceili(thickness)-1),ceili(thickness)))
	else: say("Cannot dig here")

func backfill():
	var clay=supply(me,"Clay")
	if clay==null or me.cool>0: return
	fx.play("dig",me.body.position)
	var p=me.body.position
	var origin=p+Vector3.UP*1.4
	var aim=Vector3.FORWARD.rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
	var space=get_world_3d().direct_space_state
	var ray=PhysicsRayQueryParameters3D.create(origin,origin+aim*8,1,[me.body.get_rid()])
	var hit=space.intersect_ray(ray)
	if not hit or (hit.collider.collision_layer&2)==0:
		say("Aim at an excavated floor or wall")
		return
	var point=hit.position-aim*.05
	var id=world.earth.tile(point)
	var base=floori(point.y/3)*3
	var cells=world.earth.columns.get(id,{})
	if not cells.has(base):
		say("Aim inside a dug square")
		return
	var center=Vector3(id.x*2+1,base,id.y*2+1)
	var top=base+3.0
	if is_inf(cells[base]):
		top=-INF
		for corner in world.earth.corners(id): top=maxf(top,corner.y)
	var lift=world.earth.tile(p)==id and absf(p.y-base)<0.22 and pitch< -1.18
	var check=PhysicsShapeQueryParameters3D.new()
	check.shape=BoxShape3D.new()
	check.shape.size=Vector3(1.96,maxf(.03,top-base-.04),1.96)
	check.transform=Transform3D(Basis.IDENTITY,center+Vector3.UP*(top-base)/2)
	if lift: check.exclude=[me.body.get_rid()]
	if space.intersect_shape(check,1):
		say("Clear that square first")
		return
	var dest=Vector3(p.x,world.shore_height(p) if is_inf(cells[base]) else top,p.z)+Vector3.UP*.12
	if lift:
		if not is_inf(cells[base]) and not cells.has(base+3):
			say("Dig overhead before filling under your feet")
			return
		if me.body.test_move(me.body.global_transform,dest-p):
			say("No headroom above")
			return
	if not world.earth.restore(id,base): return
	if lift:
		me.body.position=dest
		me.body.velocity.y=0
	nav_dirty=true
	me.cool=.32
	impact=1
	swing_time=.42
	clay.count-=1
	if clay.count==0:
		me.bag.erase(clay)
		select_slot(2)
	say("Filled one square   /   %d clay left"%clay.count)

func excavate(cell_id,y):
	if not world.earth.carve(cell_id,y): return false
	if is_inf(world.earth.columns[cell_id][y]):
		world.clear_cut(cell_id)
		for prop in pieces.duplicate():
			if prop.kind=="Fence":
				trim_fence(prop,cell_id)
			elif prop.anchor==null and prop.kind in ["Lantern","Campfire","Planter","Brick planter","Sign","Alarm","Turret","Cannon","Spring trap"] and world.earth.tile(prop.pos)==cell_id and absf(prop.pos.y-world.shore_height(prop.pos))<0.4:
				var supported_prop=false
				for base in pieces:
					if base.kind not in ["Deck","Foundation","Bridge"]: continue
					var local=base.node.to_local(prop.pos).abs()
					if local.y<0.25 and local.x<=(1.3 if base.kind=="Bridge" else 3.0) and local.z<=base.length/2: supported_prop=true
				if not supported_prop: destroy(prop)
		nav_dirty=true
	for d in drops:
		if world.earth.tile(d.pos)==cell_id and (absf(d.pos.y-y-3)<0.5 or absf(d.pos.y-world.shore_height(d.pos))<0.5):
			d.pos.y=world.earth.floor_at(d.pos)
			d.node.position=d.pos
	for b in pieces.duplicate():
		if b.kind!="Foundation" or not b in pieces: continue
		var remaining=0
		for foot in b.feet:
			if not is_instance_valid(foot.post): continue
			if world.earth.floor_at(foot.p)<foot.bottom-0.2:
				foot.post.visible=false
				foot.shape.disabled=true
			else: remaining+=1
		if remaining<2:
			say("Foundation lost support!")
			destroy(b)
	return true

func spend(stack,count):
	stack.count-=count
	if stack.count==0:
		var index=me.bag.find(stack)+TOOLS.size()
		me.bag.erase(stack)
		select_slot(5 if index==slot else slot-1 if index<slot else slot)

func reload_launcher(b):
	if b.home.owner!=0: return
	var stack=supply(me,"Pinecone")
	if b.ammo==3: say("Already loaded"); return
	if not stack: say("Chew trees to collect pinecones"); return
	var amount=mini(3-b.ammo,stack.count)
	spend(stack,amount)
	b.ammo+=amount
	fx.play("reload",b.pos)
	for j in 3: b.magazine[j].visible=j<b.ammo
	say("Loaded %d / 3 pinecones"%b.ammo)

func repair(b):
	if b.hp>=3 or b not in pieces: return
	var wood_stack=supply(me)
	if not wood_stack or wood_stack.count<2: say("Need 2 Wood per repair"); return
	spend(wood_stack,2)
	fx.play("repair",b.pos)
	b.hp+=1
	b.plates[3-b.hp].visible=true
	say("Kart repaired   %d / 3"%b.hp)

func damage_kart(b):
	if b not in pieces: return
	fx.play("break",b.pos)
	b.hp-=1
	if b==driving:
		impact=1
		for device in Input.get_connected_joypads(): Input.start_joy_vibration(device,.6,.95,.26)
	if b.hp>0:
		ForestGear.shed(self,b.plates[2-b.hp])
		if driving==b: say("Kart hit!   %d / 3     Park and press R to repair"%b.hp)
	else:
		for wheel in b.wheels: ForestGear.shed(self,wheel)
		if driving==b: say("Kart wrecked!")
		destroy(b)

func fire(b,target):
	if b.kind=="Cannon":
		if b.ammo<=0: return
		b.ammo-=1
		b.magazine[b.ammo].visible=false
	var from=b.pos+Vector3.UP*b.get("height",1.5)
	fx.play("launch" if b.kind=="Cannon" else "seed" if b.kind=="Turret" else "arrow",from)
	var offset=target.body.position+Vector3.UP-from
	var lead=target.body.velocity
	lead.y=0
	var speed=32.0 if b.kind=="Guard tower" else (30.0 if b.kind=="Cannon" else 24.0)
	var estimate=offset.length()/speed
	for i in 3: estimate=clampf((offset+lead*estimate).length()/speed,0,1.35)
	var dir=(offset+lead*estimate).normalized()
	if dir.length()<0.1: dir=Vector3.FORWARD
	b.barrel.quaternion=Quaternion(Vector3.BACK,b.node.basis.inverse()*dir)
	if b.kind=="Turret":
		var nut=ForestGear.acorn(world,from,dir)
		shots.append({"body":nut,"kind_id":"acorn","v":dir*speed,"life":3.4,"source":b.node.get_rid(),"owner":b.home.owner})
		return
	if b.kind=="Guard tower":
		var arrow=Node3D.new()
		world.add_child(arrow)
		arrow.position=from
		arrow.quaternion=Quaternion(Vector3.BACK,dir)
		world.beam(arrow,Vector3.FORWARD*1.3,Vector3.ZERO,0.05,"f7d682")
		world.facet(arrow,Vector3.ZERO,Vector3(0.19,0.19,0.42),"c0e9e9")
		world.box(arrow,Vector3.FORWARD*1.14,Vector3(0.09,0.27,0.32),"ed5940")
		shots.append({"body":arrow,"v":dir*speed,"life":3.4,"source":b.node.get_rid(),"owner":b.home.owner})
		return
	var cone=ForestGear.cone(world,from,dir)
	shots.append({"body":cone,"heavy":true,"v":dir*speed,"life":3.4,"source":b.node.get_rid(),"owner":b.home.owner})

func advance_shots(dt):
	for shot in shots.duplicate():
		var p=shot.body.position
		if shot.get("pod",false): shot.v.y-=dt*14
		var dest=p+shot.v*dt
		var ray=PhysicsRayQueryParameters3D.create(p,dest,7,[shot.source])
		var hit=get_world_3d().direct_space_state.intersect_ray(ray)
		shot.life-=dt
		if shot.has("kind") and (hit or shot.life<=0): supplies.strike(self,shot,hit)
		elif hit and shot.get("rocket",false): supplies.explode(self,hit)
		elif hit:
			fx.play("blast" if shot.get("heavy",false) else "punch",hit.position,-5)
			var vehicle=driving if hit.collider==me.body else null
			for part_hit in pieces:
				if part_hit.node!=hit.collider: continue
				if part_hit.kind=="Dune buggy": vehicle=part_hit
				elif shot.get("heavy",false) and part_hit.kind in ["Wall","Window","Door","Passage"]: destroy(part_hit)
				break
			if vehicle:
				damage_kart(vehicle)
			else:
				for a in rules.players:
					if hit.collider==a.body and a.id!=shot.owner:
						hurt(a,shot.v)
						if shot.get("heavy",false): a.push*=2.1
		if hit or shot.life<=0:
			shot.body.queue_free()
			shots.erase(shot)
		else: shot.body.position=dest

func resource_for(id):
	if id in [35,37]: return "Cattails"
	if id in [34,36]: return "Timber"
	if id in BRICK: return "Clay"
	if id>=25: return ["Bark","Timber","Silk","Leaves","Moss","Acorn shells"][id-25]
	if id in [4,5,20,22,23]: return "Metal"
	if id==14: return "Stone"
	if id in STRUCTURES: return ["Timber","Stone"][finish_index]
	return "Timber"

func make_guide():
	for i in 3:
		var arrow=Node3D.new()
		stair_guide.add_child(arrow)
		arrow.position=Vector3(0,0.64+i,2-2*i)
		arrow.rotation.x=atan(0.5)
		for side in [-1,1]:
			var mark=world.box(arrow,Vector3(side*0.33,0,0),Vector3(0.95,0.07,0.17),"ffdf46")
			mark.rotation.y=-side*0.67
			mark.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	stair_guide.visible=false

func foundation_height(p):
	var top=-INF
	var reach=7 if selection==25 else 3
	for x in range(-reach,reach+1):
		for z in range(-reach,reach+1):
			if selection==25 and x*x+z*z>49: continue
			var at_point=Vector3(p.x+x*0.999,p.y,p.z+z*0.999)
			top=maxf(top,world.earth.floor_at(at_point))
	return ceilf(top*20)/20.0

func enough_room():
	if selection not in [0,25,1,2,3,8,10,11,18,19]: return true
	var width=3 if selection in [0,25,8,10,18,19] else 1
	var depth=3 if selection in [0,25,8,10,11,18,19] else 0
	for i in range(-width,width+1):
		for j in range(-depth,depth+1):
			var offset=Vector3(i,0,j)
			if selection in [1,2,3]: offset.x*=3.0
			if selection in [1,2,3,11]: offset=offset.rotated(Vector3.UP,(wall_turn if wall_turn>=0 else turn)*PI/2)
			var p=cursor+offset*0.985
			if world.shore_height(p)<p.y+0.3: continue
			var cells=world.earth.columns.get(world.earth.tile(p),{})
			var room=false
			for y in cells:
				if y<=p.y+0.1 and cells[y]>=p.y+2.85: room=true
			if not room: return false
	return true

func snap_structure():
	var wanted=Vector3(roundf(cursor.x),snap_height,roundf(cursor.z))
	if selection==17:
		var cell_id=world.earth.tile(wanted)
		if world.earth.columns.has(cell_id):
			wanted.x=cell_id.x*2+1
			wanted.z=cell_id.y*2+1
	var ground=world.earth.floor_at(wanted)
	cursor=wanted
	if selection in [0,25]:
		cursor.y=foundation_height(wanted)
		if level<0 and cursor.y>wanted.y+1.6: cursor.y=wanted.y
		return
	if level==0 and absf(ground-wanted.y)<2.8: cursor.y=ground
	var best=INF
	var result=cursor
	var forward=Vector3.FORWARD.rotated(Vector3.UP,turn*PI/2)
	for b in pieces:
		if b.home.owner!=0: continue
		var delta=flat_dist(b.pos,wanted)
		if delta>10: continue
		var sockets=[]
		if selection==21 and b.kind in ["Foundation","Deck"]:
			for i in 4: sockets.append(b.pos+Vector3.BACK.rotated(Vector3.UP,i*PI/2)*6)
			for side in [-1,1]:
				for end in [-1,1]: sockets.append(b.pos+Vector3(side,0,end)*6)
		elif selection==10 and b.kind=="Guard tower":
			for i in 4: sockets.append(b.pos+Vector3.UP*3+Vector3.BACK.rotated(Vector3.UP,i*PI/2)*6)
		elif selection in [1,2,3]:
			if b.kind in ["Foundation","Deck"]:
				for i in 4:
					sockets.append(b.pos+Vector3.BACK.rotated(Vector3.UP,i*PI/2)*3)
			elif b.kind in ["Wall","Window","Door"] and b.anchor==null:
				sockets.append(b.pos+Vector3.UP*3)
				for side in [-1,1]:
					var end=b.pos+b.node.basis.x*3*side
					if b.rotation%2==turn%2: sockets.append(end+b.node.basis.x*3*side)
					else:
						for d in [-1,1]: sockets.append(end+b.node.basis.z*3*d)
		elif selection in [23,24] and b.kind=="Guard tower":
			for x in [-2,2]:
				for z in [-2,2]: sockets.append(b.pos+Vector3(x,3,z))
		elif selection==10:
			if b.kind in ["Wall","Window","Door"] and b.anchor==null:
				for side in [-1,1]: sockets.append(b.pos+Vector3.UP*3+b.node.basis.z*side*3)
			elif b.kind in ["Foundation","Deck"]:
				sockets.append(b.pos+Vector3.UP*3)
				for i in 4: sockets.append(b.pos+Vector3.BACK.rotated(Vector3.UP,i*PI/2)*6)
			elif b.kind=="Stairs":
				sockets.append(b.pos-b.node.basis.z*6+Vector3.UP*3)
				sockets.append(b.pos+b.node.basis.z*6)
		elif selection==11:
			if b.kind in ["Deck","Foundation"]:
				sockets.append(b.pos+forward*6)
				sockets.append(b.pos-forward*6-Vector3.UP*3)
			if b.kind=="Stairs":
				var high=b.pos-b.node.basis.z*3+Vector3.UP*3
				var low=b.pos+b.node.basis.z*3
				sockets.append(high+forward*3)
				sockets.append(low-forward*3-Vector3.UP*3)
		elif selection==17 and b.kind=="Foundation":
			for tile in b.panels: sockets.append(tile.pos)
		elif selection in [8,18,19] and b.kind in ROOFS:
			for i in 4: sockets.append(b.pos+Vector3.BACK.rotated(Vector3.UP,i*PI/2)*6)
		elif selection in [7,8,18,19] and b.kind in ["Deck","Foundation"]:
			sockets.append(b.pos)
		for candidate in sockets:
			var vertical=absf(candidate.y-wanted.y)
			if vertical>1.55 and not (selection==10 and b.kind=="Guard tower" and vertical<=3.1) and not (selection==11 and b.kind=="Stairs" and vertical<=3.1): continue
			var score=flat_dist(wanted,candidate)
			if score>(1.2 if selection in [23,24] else 3.15): continue
			if selection in [1,2,3]:
				if b.kind in ["Deck","Foundation"]:
					if flat_dist(candidate,b.pos-forward*3)<0.1: score-=0.3
			score+=vertical*0.34
			if score<best:
				best=score
				result=candidate
				if selection==21: tower_mount=b
				if selection in [1,2,3]:
					wall_turn=turn
					if b.kind in ["Foundation","Deck"]:
						wall_turn=posmod(roundi((candidate-b.pos).signed_angle_to(Vector3.BACK,Vector3.DOWN)/(PI/2)),4)
					elif absf(candidate.y-b.pos.y)>2: wall_turn=b.rotation
				anchored=true
	cursor=result if selection==21 else Vector3(roundf(result.x),result.y,roundf(result.z))

func exit_buggy(force_exit=false):
	var car=driving.node
	for dir in [Vector3.RIGHT,Vector3.LEFT,Vector3.BACK,Vector3.FORWARD,Vector3.UP]:
		if dir==Vector3.UP and not force_exit: continue
		var pos=car.position+car.basis*dir*2.25+Vector3.UP*0.15
		if not force_exit:
			var floor_y=world.earth.floor_at(pos)
			if floor_y-pos.y>0.6: continue
			pos.y=maxf(pos.y,floor_y+0.1)
		if me.body.test_move(Transform3D(Basis.IDENTITY,pos),Vector3.UP*0.04,null,0.02,true) and not force_exit: continue
		me.body.remove_collision_exception_with(car)
		me.body.position=pos
		me.body.velocity=Vector3.ZERO
		me.model.scale.y=1
		driving.speed=0
		driving=null
		return
	say("Park somewhere with space to step out")

var tower_mount
var high_span=false
var crash_time=0.0
var supplies=preload("res://supplies.gd").new()

func open_cut(p):
	var c=world.earth.tile(p)
	return world.earth.columns.has(c) and world.earth.surface_at(p)<world.shore_height(p)-0.35

func fit_fence():
	var axis=Vector3.RIGHT.rotated(Vector3.UP,turn*PI/2)
	var start=cursor-axis*1.5
	var best=1.56
	var joined=false
	for b in pieces:
		if b.kind!="Fence" or b.home.owner!=0: continue
		for sign_end in [-1,1]:
			var joint=b.pos+b.node.basis.x*sign_end*b.length/2
			for side in [-1,1]:
				var score=flat_dist(joint+Vector3.RIGHT.rotated(Vector3.UP,turn*PI/2)*side*1.5,cursor)
				if score>=best or absf(joint.y-snap_height)>1.6: continue
				start=joint
				axis=Vector3.RIGHT.rotated(Vector3.UP,turn*PI/2)*side
				joined=true
				best=score
	if not joined:
		if open_cut(start) or world.shore_height(start)<World.WATER:
			start=cursor+axis*1.5
			axis=-axis
		start.y=world.earth.floor_at(Vector3(start.x,snap_height,start.z))
	span=0.0
	if absf(start.y-snap_height)>1.6 or world.shore_height(start)<World.WATER: return
	for j in 60:
		var sample=start+axis*(j+0.5)*0.05
		if world.shore_height(sample)<World.WATER or absf(world.earth.floor_at(sample)-start.y)>0.36: break
		span=(j+1)*0.05
	cursor=start+axis*span/2

# A heel thump and a delayed grit scrape, generated once per variation.
func step_sample(index):
	var rng=RandomNumberGenerator.new()
	rng.seed=912+index
	var wave=AudioStreamWAV.new()
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate=22050
	var data=PackedByteArray()
	data.resize(9600)
	var low=0.0
	for i in 4800:
		var t=i/22050.0
		var grain=rng.randf_range(-1,1)
		low=lerpf(low,grain,0.16)
		var heel=sin(TAU*(109+index*6-143*t)*t)*exp(-31*t)
		var crunch=exp(-25*absf(t-0.057))
		var sample=(heel*0.63+low*crunch*1.27+grain*crunch*0.12)*minf(1,t*300)
		data.encode_s16(i*2,clampi(roundi(sample*30000),-32767,32767))
	wave.data=data
	return wave

func trim_fence(piece,cell_id):
	var axis=piece.node.basis.x
	var first=piece.pos-axis*piece.length/2
	var step=piece.length/ceili(piece.length*20)
	var low=piece.length
	var high=0.0
	for i in ceili(piece.length*20):
		var sample=first+axis*(i+0.5)*step
		if world.earth.tile(sample)==cell_id and world.earth.floor_at(sample)<piece.pos.y-0.36:
			low=minf(low,i*step)
			high=maxf(high,(i+1)*step)
	if high<=low: return
	for interval in [Vector2(0,low),Vector2(high,piece.length)]:
		if interval.y-interval.x<0.42: continue
		var section=part(piece.home,"Fence",first+axis*(interval.x+interval.y)/2,piece.rotation,piece.style,interval.y-interval.x)
		section.built=piece.built
	destroy(piece)

func crash(collider,v,shape_index=-1):
	if crash_time>0: return
	crash_time=0.4
	impact=1.0
	if driving:
		var car=driving
		for b in pieces:
			if b.kind=="Dune buggy" and b.node==collider:
				damage_kart(b)
				break
		damage_kart(car)
	var damage=2 if v.length()>12 else 1
	if collider==world.trunk_body and shape_index>=0:
		damage_tree(shape_index,damage)
		return
	for rock in world.deposits:
		if rock.node==collider:
			hit_rock(null,rock,damage)
			return
	for animal in world.wildlife:
		if animal.contact==collider:
			animal.hp-=damage
			animal.bumped=elapsed
			animal.kick=v.normalized()*2.6
			if animal.hp<=0: animal.contact.collision_layer=0
			return
	for a in rules.players:
		if a==me or a.body!=collider or a.shield>0 or a.down>0: continue
		hurt(a,v,damage)
		a.push=v.normalized()*clampf(v.length()*1.6,10,27)
		a.body.velocity.y=5.5

func elevated_bridge():
	var axis=Vector3.BACK.rotated(Vector3.UP,turn*PI/2)
	var best=3.25
	for piece in pieces:
		if piece.home.owner!=0 or piece.kind not in ["Guard tower","Deck","Bridge"]: continue
		if piece.kind=="Bridge" and (not piece.get("high_span",false) or piece.rotation%2!=turn%2): continue
		var p=piece.pos+Vector3.UP*(3 if piece.kind=="Guard tower" else 0)
		if absf(p.y-snap_height)>1.6 and not (piece.kind=="Guard tower" and absf(p.y-snap_height)<=3.1): continue
		if piece.kind=="Deck" and p.y<world.earth.floor_at(p)+1: continue
		for side in [-1,1]:
			var along=axis*side
			var start=p+along*(piece.length/2 if piece.kind=="Bridge" else 3)
			var length=6.0
			for other in pieces:
				if other==piece or other.kind not in ["Guard tower","Deck"]: continue
				var diff=other.pos+Vector3.UP*(3 if other.kind=="Guard tower" else 0)-start
				var distance=diff.dot(along)-3
				if distance<=0.01 or distance>6 or (diff-along*diff.dot(along)).length()>0.12: continue
				length=minf(length,distance)
			var candidate=start+along*length/2
			var score=flat_dist(candidate,cursor)
			if score>=best: continue
			best=score
			span=length
			build_center=candidate
			high_span=true
	if high_span:
		cursor=build_center
		bridge_valid=true
	return high_span

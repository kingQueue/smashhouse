extends Control

var game
var atlas

func _ready():
	var img=Image.load_from_file("res://art/catalog.png")
	if img!=null:
		img.generate_mipmaps()
		atlas=ImageTexture.create_from_image(img)
const INK = Color("3b2118ed")
const GOLD = Color("ffcd63")
const WHITE = Color("f9f5e6")
const TEAL = Color("b9dc84")

func _process(_dt):
	queue_redraw()

func label(s,x,y,px=17,color=WHITE,width=-1):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),game.Grove.words(str(s)),HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,px,color)

func panel(x,y,w,h):
	rounded(Rect2(x,y,w,h),Color("985530"),12)
	rounded(Rect2(x+2,y+2,w-4,h-4),INK,10)

func _draw():
	var g=game
	if g==null: return
	if g.state=="menu":
		rounded(Rect2(47,39,466,637),Color("49251a"),28)
		rounded(Rect2(53,44,454,624),Color("97572f"),24)
		rounded(Rect2(60,50,440,610),Color("49281bf9"),19)
		label("NUT & RUN",64,125,65,GOLD,432)
		label("Build by day, raid by moonlight",60,164,20,WHITE,440)
		for i in 8:
			var y=182+i*48
			var r=Rect2(76,y,409,43)
			var hover=r.has_point(get_local_mouse_position())
			rounded(r,Color("97532c" if hover else "673b25"),10)
			label("Difficulty" if i==7 else g.Critters.LABELS[i],93,y+30,17,WHITE)
			var choice=g.DIFFICULTIES[g.difficulty] if i==7 else str(g.bots)+" AI" if i==6 else g.Critters.OPTIONS[i][g.outfit[i]]
			label(choice,233,y+31,19,GOLD,188)
			for side in [-1,1]:
				var x=327+side*121
				draw_polyline(PackedVector2Array([Vector2(x,y+16),Vector2(x+side*7,y+23),Vector2(x,y+30)]),GOLD,3,true)
		var play=Rect2(76,573,409,65)
		rounded(play,Color("ffcf63" if play.has_point(get_local_mouse_position()) else "f4ae49"),15)
		label("Start heist    •    15 min",76,614,24,INK,409)
		panel(665,620,520,53)
		label(["Slower rivals give you more time to build.","Bank treasure by day. Race for the moon acorn at night.","Fast rivals spot loot farther away and pick locks faster."][g.difficulty],665,654,16,WHITE,520)
		return
	var a=g.me
	var left=ceili(g.rules.left)
	var seconds=g.rules.phase_left()
	var next="FINISH" if left<=g.rules.PHASE else "DAWN" if g.rules.night() else "DUSK"
	panel(487,12,306,77)
	label("%s    /    MATCH  %02d:%02d"%["NIGHT" if g.rules.night() else "DAY",left/60,left%60],487,37,17,WHITE,306)
	label("%s IN  %02d:%02d"%[next,seconds/60,seconds%60],487,65,22,GOLD,306)
	draw_rect(Rect2(505,75,270,4),Color("68452e"))
	draw_rect(Rect2(505,75,270*seconds/g.rules.PHASE,4),TEAL if g.rules.night() else GOLD)
	var ranked=g.rules.players.duplicate()
	ranked.sort_custom(func(x,y):return g.rules.score(x.id)>g.rules.score(y.id))
	panel(24,20,225,54+ranked.size()*29)
	label("HOLLOW WEALTH",42,49,15,TEAL)
	for i in ranked.size():
		var r=ranked[i]
		label(r.title,43,82+i*29,19,Color(g.COLORS[r.id]).lightened(0.3))
		label("$%d"%g.rules.score(r.id),144,82+i*29,19)
	var center=Vector2(1150,127)
	draw_circle(center,94,INK)
	draw_circle(center,87,Color("324f42"))
	var origin=Vector2(a.body.position.x,a.body.position.z)
	for lake in g.world.LAKES:
		var point=center+(lake-origin)*0.54
		if point.distance_to(center)<72:
			draw_circle(point,16,Color("408da4"))
			draw_circle(point,6,Color("678e49"))
	for oak in g.grove.elders:
		var dot=center+(Vector2(oak.position.x,oak.position.z)-origin)*.54
		if dot.distance_to(center)<80:
			draw_line(dot,dot+Vector2.DOWN*5,GOLD,2)
			draw_circle(dot,3.4,TEAL)
	var cave=center+(Vector2(g.cave.x,g.cave.z)-origin)*.54
	if cave.distance_to(center)<80:
		draw_colored_polygon(PackedVector2Array([cave+Vector2.UP*6,cave+Vector2.RIGHT*4,cave+Vector2.DOWN*6,cave+Vector2.LEFT*4]),Color("ae94fa"))
	for d in g.drops:
		if d.item.value<=0 or not g.rules.may_take(a,d.protected_owner): continue
		var delta=Vector2(d.pos.x,d.pos.z)-origin
		if delta.length()>g.RADAR or is_same(d.item,g.hunt.prize): continue
		var pt=center+delta*.54
		draw_circle(pt,3.9,INK)
		draw_circle(pt,2.55,GOLD)
	for h in g.rules.homes:
		if h.owner==0 or (h.owner>0 and (left<=60 or (g.rules.night() and h.pos.distance_to(a.body.position)<55))):
			var point=center+((Vector2(h.pos.x,h.pos.z)-origin)*0.54).limit_length(77)
			if h.owner==0:
				if point.distance_to(center)<14: point=center+(point-center).normalized()*16 if point!=center else center+Vector2(0,-16)
				draw_rect(Rect2(point+Vector2(-6,-2),Vector2(12,10)),GOLD)
				draw_colored_polygon(PackedVector2Array([point+Vector2(-9,-2),point+Vector2(0,-10),point+Vector2(9,-2)]),WHITE)
				draw_rect(Rect2(point+Vector2(-2,2),Vector2(4,6)),INK)
			else: draw_rect(Rect2(point-Vector2.ONE*4,Vector2.ONE*8),Color("ef6858"))
	if g.hunt.preview or is_instance_valid(g.hunt.marker):
		var star=center+((Vector2(g.hunt.site.x,g.hunt.site.z)-origin)*.54).limit_length(77)
		spark(star,11)
	var pos=center
	draw_circle(pos,4,WHITE)
	draw_line(pos,pos+Vector2.UP.rotated(-g.yaw)*13,WHITE,2)
	label("N",1144,35,14)
	var cash=0
	for item in a.bag: cash+=item.value
	if g.state=="materials":
		storage()
		return
	if g.state=="pack":
		pack()
		return
	if g.state=="catalog":
		catalog()
		return
	hotbar(g,cash)
	if g.state=="play" and a.down<=0: trail(g,cash)
	if g.state in ["play","build"]:
		var target=g.aim_pixel()
		if g.drawing:
			draw_arc(target,16,0,TAU,36,INK,5,true)
			draw_arc(target,16,-PI*.5,TAU*g.charge-PI*.5,36,TEAL if g.charge>=1 else GOLD,3,true)
		draw_circle(target,4,INK)
		draw_circle(target,2.8,WHITE)
		if g.impact>0: draw_arc(target,10+14*(1-g.impact),0,TAU,32,Color(1.0,0.8,0.4,g.impact),3)
		if g.removable!=null:
			panel(512,395,256,36)
			label("F   Remove "+g.removable.kind,512,419,16,GOLD,256)
		if g.state=="play":
			if g.prompt:
				panel(423,522,434,37)
				label(g.prompt,423,547,16,WHITE,434)
			elif g.world.submerged(a.body.position):
				panel(410,522,460,37)
				label("Space to swim up. WASD to search the lake bed.",410,547,16,TEAL,460)
		else:
			panel(254,510,772,52)
			var valid=g.can_place()
			if g.selection==11:
				for tip in [-1,1]:
					var point=g.cursor+Vector3.FORWARD.rotated(Vector3.UP,g.turn*PI/2)*2.4*tip+Vector3.UP*(2.1+1.3*tip)
					if g.cam.is_position_behind(point): continue
					var at=g.cam.unproject_position(point)
					panel(at.x-34,at.y-15,68,30)
					label("UP" if tip>0 else "DOWN",at.x-34,at.y+5,14,GOLD if tip>0 else TEAL,68)
			label("%s   /   %s     %d %s     Floor %d     %s"%[g.TABS[g.tab],g.BUILD[g.selection],g.COST[g.selection],g.resource_for(g.selection),(1 if g.branch_wall and g.cursor.y-g.branch_wall.home.pos.y>2 else 0) if g.selection==g.BRANCH else g.level,"Click to build" if valid else "Cannot place here"],254,532,16,TEAL if valid else GOLD,772)
			var rot=g.edge_turn if g.edge!=null else (g.wall_turn if g.wall_turn>=0 else g.turn)
			if g.selection==31: rot+=2
			if g.selection==g.BRANCH: label("Aim at a free wall.    R   Reroll     /     %s    /    %.1f x %.1f m"%[g.Hollow.DESIGNS[g.design],2*g.Hollow.SIZES[g.design].x,g.Hollow.SIZES[g.design].y],254,552,14,WHITE,772)
			else: label("Facing %s    /    R   Rotate      PgUp / PgDn   Floor      RMB   Catalog      Esc   Exit"%["North","West","South","East"][rot%4],254,552,14,WHITE,772)
	if g.state=="pick":
		panel(441,181,398,355)
		var c=Vector2(640,340)
		draw_arc(c,90,0,TAU,80,WHITE,4)
		draw_arc(c,90,g.target_angle-0.2,g.target_angle+0.2,10,GOLD,15)
		draw_line(c,c+Vector2.RIGHT.rotated(g.angle)*94,TEAL,6)
		label("A / D   Rotate      E   Try lock",441,493,19,WHITE,398)
	if g.notice_time>0:
		panel(316,96,648,43)
		label(g.notice,316,124,17,GOLD,648)
	if a.down>0:
		panel(472,319,336,70)
		label("Down   /   %.1f s"%a.down,472,365,25,GOLD,336)
	if g.state=="pause":
		panel(315,100,650,520)
		label("FIELD GUIDE",361,165,34,GOLD)
		var lines=["WASD    Move       Shift    Sprint       Ctrl    Bush disguise","Water    Space to rise, WASD to search below","Wheel    Equip       Left click    Use tool or fill with clay","E    Interact, deposit or board       Right click    Drop","Hands    Punch       Sprint + punch    Tackle","Q    Revive     H    Lights     R    Repair kart or reload","B    Build catalog       R    Rotate       Click    Place","F    Remove highlighted piece       PgUp/Dn    Floor","Map    Green trees are elder oaks, purple marks the cave","ESC    Resume"]
		for i in lines.size(): label(lines[i],361,215+39*i,18,TEAL if i==8 else WHITE)
	if g.state=="end":
		panel(300,218,680,268)
		label("FINAL HOLLOW WEALTH",300,281,20,TEAL,680)
		label(g.rules.winners(),300,353,38,GOLD,680)
		label("ENTER    /    New wilderness",300,440,21,WHITE,680)

func rounded(rect,color,radius=10):
	var style=StyleBoxFlat.new()
	style.bg_color=color
	style.set_corner_radius_all(radius)
	draw_style_box(style,rect)

func thumb(row,col,rect):
	if atlas!=null and col>=0:
		draw_texture_rect_region(atlas,rect,Rect2(col*192,row*144,192,144))

func hotbar(g,cash):
	rounded(Rect2(28,580,1224,118),Color("3b2118ef"),16)
	label("HP  %d / 3"%g.me.hp,48,609,16,TEAL)
	label("CARRIED   $%d"%cash,160,609,16,GOLD)
	var verb="Use"
	match g.slot:
		0: verb="Hold to chew"
		1: verb="Switch off" if g.lamp.visible else "Switch on"
		2: verb="Dig"
		3: verb="Smash"
		4: verb="Mine"
		5: verb="Punch"
		_: verb="Build" if g.selected_name in g.MATERIAL_NAMES else "Deposit"
	var hint="LMB   "+verb if g.slot<6 else ("B   Build" if verb=="Build" else "E   Deposit")+"     RMB   Drop"
	if g.selected_name=="Clay": hint="LMB   Fill dirt     RMB   Drop"
	if g.selected_name in g.supplies.EXTRA and g.slot-6<g.me.bag.size():
		match g.selected_name:
			"Shotgun": hint="%d / 2   LMB Fire   R Reload"%g.me.bag[g.slot-6].loaded
			"Sword": hint="LMB   Slash"
			"Rocket launcher": hint="LMB   Fire once"
			"Lockpick set": hint="LMB   Bypass lock"
			"Thorn bow": hint="Release to shoot   %d%%"%roundi(g.charge*100) if g.drawing else "Hold LMB to draw"
			"Slingshot","Web sling","Stink pod","Pinecone": hint="LMB   Launch"
			"Shells": hint="LMB   Reload"
	if g.sneak: hint="Bush    /    "+hint
	if g.driving!=null: hint="Kart %d/3    /    %d km/h    Lights %s"%[g.driving.hp,roundi(absf(g.driving.speed)*3.6),"ON" if g.driving.lamps[0][0].visible else "OFF"]
	if g.state=="build": hint="Space   Jump     F   Remove"
	label(hint if g.driving!=null else g.selected_name+"    /    "+hint,370,609,17,WHITE,525)
	if g.driving==null: label("Wheel   Equip      B   Catalog      Esc   Exit" if g.state=="build" else "Tab   Pack     B   Build     Esc   Help",910,609,15,TEAL)
	for i in 26:
		var x=44+45*i+(14 if i>=6 else 0)
		var active=i==g.slot
		rounded(Rect2(x,625,42,59),GOLD if active else Color("684129"),7)
		if active: rounded(Rect2(x+2,627,38,55),Color("594936"),6)
		if i<6 and g.TOOLS[i] in g.missing_tools: continue
		if i<6:
			thumb(5,i,Rect2(x,640,45,35))
		elif i-6<g.me.bag.size():
			var item=g.me.bag[i-6]
			if item.title==g.hunt.NAME: spark(Vector2(x+22,653),13)
			elif item.title in g.supplies.EXTRA: thumb(8,g.supplies.EXTRA.find(item.title),Rect2(x,636,45,34))
			else: thumb(6,6+g.MATERIAL_NAMES.find(item.title) if not item.value else g.ITEMS.find(item.title),Rect2(x,636,45,34))
			label(str(item.loaded)+"/2" if item.title=="Shotgun" else (str(item.count) if not item.value else "$"+str(item.value)),x,681,11,GOLD,45)
		if i<9: label(i+1,x+6,639,10,TEAL)

func card(i):
	return Rect2(395+(i%3)*238,147+floori(i/3.0)*152,225,141)

func catalog_click(p):
	if Rect2(1051,77,47,44).has_point(p):
		game.close_catalog()
		return
	for t in game.TABS.size():
		if Rect2(187,146+t*54,184,52).has_point(p):
			game.tab=t
			return
	var ids=game.catalog_items()
	for i in ids.size():
		if card(i).has_point(p):
			game.choose_piece(ids[i])
			return

func catalog():
	var g=game
	var stock=[]
	for resource in g.MATERIAL_NAMES:
		var stack=g.supply(g.me,resource)
		stock.append("%s  %d"%[resource,stack.count if stack!=null else 0])
	var mouse=get_local_mouse_position()
	draw_rect(Rect2(Vector2.ZERO,size),Color("04121685"))
	rounded(Rect2(158,54,964,612),Color("402419f9"),22)
	label("Workshop",191,109,32)
	label("BUILD   /   "+g.TABS[g.tab].to_upper(),397,107,16,TEAL)
	label("   ".join(stock.slice(0,5)),635,91,13,GOLD)
	label("   ".join(stock.slice(5)),635,114,13,GOLD)
	rounded(Rect2(1051,77,47,44),Color("824828"),10)
	label("×",1051,108,25,WHITE,47)
	draw_line(Vector2(188,131),Vector2(1090,131),Color("c18048"))
	for i in g.TABS.size():
		var r=Rect2(187,146+i*54,184,52)
		var selected=i==g.tab
		rounded(r,TEAL if selected else (Color("925931") if r.has_point(mouse) else Color("62351e")),9)
		label(g.TABS[i],207,r.position.y+33,18,INK if selected else WHITE)

	if g.tab==2: label("Planters also grow outdoors. Hearths and lamps stay inside.",398,348,17,GOLD)
	if g.tab==6:
		label("Add rooms from any floor or an existing branch.",398,493,17,GOLD)
		label("Gather cattails with E along lakes and rivers.",398,523,16,TEAL)
	if g.tab==3: label("Load up to 3 pinecones at a launcher with E.",398,490,16,GOLD)
	label("R   Rotate",191,538,15)
	label("PgUp / Dn   Floor",191,565,15)
	label("Click   Build",191,592,15)
	var ids=g.catalog_items()
	for i in ids.size():
		var id=ids[i]
		var rect=card(i)
		var hover=rect.has_point(mouse)
		var p=rect.position
		if hover: rounded(rect.grow(2),GOLD)
		rounded(rect,Color("85502b") if hover else Color("59331e"),12)
		thumb(9 if g.tab==6 else 7 if g.tab==5 else g.tab,i,Rect2(p.x+44,p.y+1,137,103))
		label(g.BUILD[id],p.x+10,rect.end.y-14,13 if id==20 else 16)
		var resource=g.resource_for(id)
		var stack=g.supply(g.me,resource)
		label("%d %s"%[g.COST[id],resource],p.x+141,rect.end.y-14,12,GOLD if stack!=null and stack.count>=g.COST[id] else Color("ffae8c"))
	label("Your view stays in third person while placing.    •    Right-click to change pieces.",191,637,15,TEAL)

func pack_rect(i):
	if i<6: return Rect2(146+i*166,141,155,71)
	var j=i-6
	return Rect2(146+(j%5)*199,244+floori(j/5.0)*86,189,79)

func pack_click(p,button,one):
	if button not in [1,2]: return
	if Rect2(1052,66,75,55).has_point(p) or not Rect2(112,51,1056,615).has_point(p):
		game.close_catalog()
		return
	for i in 6+game.me.bag.size():
		if not pack_rect(i).has_point(p): continue
		if i<6 and game.TOOLS[i] in game.missing_tools: return
		if button==2: game.discard(i,one)
		else:
			game.select_slot(i)
			game.close_catalog()
		return

func pack():
	var g=game
	var mouse=get_local_mouse_position()
	draw_rect(Rect2(Vector2.ZERO,size),Color("19120fad"))
	panel(112,51,1056,615)
	label("Trail pack",146,105,31,GOLD)
	label("%d / 20 slots"%g.me.bag.size(),350,103,18,TEAL)
	label("Close   ×",1034,102,18)
	for i in 26:
		var r=pack_rect(i)
		var p=r.position
		var empty=i>=6+g.me.bag.size() or (i<6 and g.TOOLS[i] in g.missing_tools)
		var hover=r.has_point(mouse) and not empty
		if i==g.slot: rounded(r.grow(2),GOLD,11)
		rounded(r,Color("48291e" if empty else "97522c" if hover else "693d27"),10)
		if empty: continue
		var name=g.slot_name(i)
		var amount="Fixed" if i in [0,5] else "Tool"
		var col=i
		var row=5
		if i>=6:
			var item=g.me.bag[i-6]
			if item.value: amount="$"+str(item.value)
			elif name=="Shotgun": amount="%d / 2 seeds"%item.loaded
			elif name not in g.Rules.UNIQUE: amount="× "+str(item.count)
			if name in g.supplies.EXTRA:
				row=8
				col=g.supplies.EXTRA.find(name)
			else:
				row=6
				col=g.ITEMS.find(name) if item.value else 6+g.MATERIAL_NAMES.find(name)
		if name==g.hunt.NAME: spark(p+Vector2(32,38),18)
		else: thumb(row,col,Rect2(p.x+2,p.y+14,61,46))
		label(name,p.x+60,p.y+31,12 if g.Grove.words(name).length()>13 else 14)
		label(amount,p.x+60,p.y+54,13,TEAL)
	label("Click to equip     •     Right-click to drop     •     Shift + right-click to drop one from a stack",146,626,18,GOLD)

func storage_button(i,out):
	return Rect2(758 if out else 592,154+43*i,146,34)

func storage_click(p,one):
	for i in game.MATERIAL_NAMES.size():
		for out in [false,true]:
			if storage_button(i,out).has_point(p):
				game.transfer_material(i,out,one)
				return

func storage():
	var g=game
	draw_rect(Rect2(Vector2.ZERO,size),Color("0918109e"))
	rounded(Rect2(290,52,700,607),Color("392319fa"),21)
	label("Materials chest",321,103,32,GOLD)
	label("E   Close",859,99,17,TEAL)
	label("MATERIAL",330,143,14,WHITE)
	label("PACK",496,143,14,WHITE)
	label("CHEST",915,143,14,WHITE)
	for i in g.MATERIAL_NAMES.size():
		var key_name=g.MATERIAL_NAMES[i]
		var stack=g.supply(g.me,key_name)
		var count=stack.count if stack else 0
		var stored=g.material_box.stock.get(key_name,0)
		var y=178+43*i
		thumb(6,6+i,Rect2(305,y-25,46,35))
		label(key_name,355,y,16,WHITE)
		label(str(count),490,y,18,GOLD,53)
		label(str(stored),914,y,18,GOLD,53)
		for out in [false,true]:
			var rect=storage_button(i,out)
			var active=stored>0 if out else count>0
			rounded(rect,Color("39745c") if active else Color("553b2e"),7)
			label("Withdraw" if out else "Store",rect.position.x,y,16,WHITE if active else Color("ac9480"),146)
	label("Click to move a stack. Hold Shift to move one.",312,617,17,TEAL,655)
	if g.me.bag.size()>=g.Rules.LIMIT: label("Pack full. Only matching stacks can be withdrawn.",312,643,15,GOLD,655)

const ICE=Color("7beaff")
func spark(point,radius):
	var points=PackedVector2Array()
	for i in 8:
		points.append(point+Vector2.UP.rotated(i*PI/4)*radius*(.39 if i%2 else 1.0))
	draw_circle(point,radius,Color("122b3bcc"))
	draw_colored_polygon(points,ICE)
	draw_circle(point,radius*.23,WHITE)

func trail(g,cash):
	var a=g.me
	var hunt=g.hunt
	var p=a.body.position
	var goal=null
	var title=""
	var detail=""
	var tint=ICE
	if cash>0:
		for h in g.rules.homes:
			if h.owner==0 and h.display and (goal==null or h.pos.distance_to(p)<goal.distance_to(p)): goal=h.pos
		title="BANK  $%d"%cash
		detail="E at the center chest" if goal!=null else "Claim a hollow to score"
		tint=GOLD
	elif hunt.preview or is_instance_valid(hunt.marker):
		goal=hunt.site
		title="MOON ACORN"
		detail="Arrives at dusk" if hunt.preview else "$1,000 if banked"
	elif g.rules.night() and hunt.last_claim:
		title="MOON ACORN"
		detail=hunt.last_claim
	elif g.elapsed<24:
		title="FIRST HAUL"
		detail="Gold dots mark nearby loot"
		tint=GOLD
		for d in g.drops:
			if d.item.value>0 and d.pos.y>=0 and (goal==null or d.pos.distance_to(p)<goal.distance_to(p)): goal=d.pos
	else: return
	panel(989,235,267,70)
	label(title,1005,263,16,tint)
	label(detail,1005,288,15,WHITE)
	if goal!=null:
		var delta=Vector2(goal.x-p.x,goal.z-p.z)
		label("%d m"%roundi(delta.length()),1146,263,15,WHITE,65)
		var arrow=Vector2(1226,267)
		var dir=delta.normalized().rotated(g.yaw)
		draw_circle(arrow,17,Color("241811"))
		if delta.length()<2.6: draw_circle(arrow,6,tint)
		else:
			var side=dir.orthogonal()*8
			draw_colored_polygon(PackedVector2Array([arrow+dir*12,arrow-dir*8+side,arrow-dir*4,arrow-dir*8-side]),tint)

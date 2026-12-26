extends Control

var game
var atlas

func _ready():
	var img=Image.load_from_file("res://art/catalog.png")
	if img!=null:
		img.generate_mipmaps()
		atlas=ImageTexture.create_from_image(img)
const INK = Color("102429ed")
const GOLD = Color("ffcd63")
const WHITE = Color("f9f5e6")
const TEAL = Color("73dbc3")

func _process(_dt):
	queue_redraw()

func label(s,x,y,px=17,color=WHITE,width=-1):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,px,color)

func panel(x,y,w,h):
	draw_rect(Rect2(x,y,w,h),INK)
	draw_rect(Rect2(x,y,4,h),TEAL)

func _draw():
	var g=game
	if g==null: return
	if g.state=="menu":
		draw_rect(Rect2(0,0,1280,720),Color(0.04,0.13,0.16,0.22))
		panel(55,86,471,539)
		label("P I N E   V A L L E Y     /     S O L O",92,143,16,TEAL)
		label("SMASH",86,234,80)
		label("HOUSE",86,307,80,GOLD)
		label("Build by day. Steal by night.",92,365,21)
		label("Most wealth stored at 15:00 wins.",92,395,21)
		label("PRESS   1   /   2   /   3      TO SET RIVALS",92,453,15,TEAL)
		for i in 3:
			draw_rect(Rect2(92+i*128,473,115,38),GOLD if g.bots==i+1 else Color("29454a"))
			label("%d AI"%(i+1),92+i*128,499,18,INK if g.bots==i+1 else WHITE,115)
		label("ENTER    /    Start match",92,575,24)
		label("ESC    Controls & pause",1000,675,17)
		return
	var a=g.me
	var left=ceili(g.rules.left)
	panel(532,20,216,53)
	label("%s   %02d:%02d"%["DAY" if left>450 else "NIGHT",left/60,left%60],532,55,24,GOLD,216)
	var ranked=g.rules.players.duplicate()
	ranked.sort_custom(func(x,y):return g.rules.score(x.id)>g.rules.score(y.id))
	panel(24,20,225,54+ranked.size()*29)
	label("HOUSE WEALTH",42,49,15,TEAL)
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
	for h in g.rules.homes:
		if h.owner==0 or (left<=60 and h.owner>=0):
			var point=center+((Vector2(h.pos.x,h.pos.z)-origin)*0.54).limit_length(77)
			if h.owner==0:
				if point.distance_to(center)<14: point=center+Vector2(0,-16)
				draw_rect(Rect2(point+Vector2(-6,-2),Vector2(12,10)),GOLD)
				draw_colored_polygon(PackedVector2Array([point+Vector2(-9,-2),point+Vector2(0,-10),point+Vector2(9,-2)]),WHITE)
				draw_rect(Rect2(point+Vector2(-2,2),Vector2(4,6)),INK)
			else: draw_rect(Rect2(point-Vector2.ONE*4,Vector2.ONE*8),Color("ef6858"))
	var pos=center
	draw_circle(pos,4,WHITE)
	draw_line(pos,pos+Vector2.UP.rotated(-g.yaw)*13,WHITE,2)
	label("N",1144,35,14)
	var cash=0
	for item in a.bag: cash+=item.value
	if g.state=="catalog":
		catalog()
		return
	hotbar(g,cash)
	if g.state in ["play","build"]:
		draw_circle(Vector2(640,360),3,WHITE)
		if g.impact>0: draw_arc(Vector2(640,360),10+14*(1-g.impact),0,TAU,32,Color(1.0,0.8,0.4,g.impact),3)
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
			label("%s   /   %s     %d %s     Floor %d     %s"%[g.TABS[g.tab],g.BUILD[g.selection],g.COST[g.selection],g.resource_for(g.selection),g.level,"Click to build" if valid else "Cannot place here"],254,532,16,TEAL if valid else GOLD,772)
			var rot=g.edge_turn if g.edge!=null else (g.wall_turn if g.wall_turn>=0 else g.turn)
			label("Facing %s    /    R   Rotate      PgUp / PgDn   Floor      RMB   Catalog      Esc   Exit"%["North","West","South","East"][rot%4],254,552,14,WHITE,772)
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
		var lines=["WASD    Move       Shift    Sprint       Ctrl    Bush disguise","Water    Space to rise, WASD to search below","Wheel    Equip       Left click    Use tool or fill with clay","E    Interact, deposit or board       Right click    Drop","Hands    Punch       Sprint + punch    Tackle","Q    Revive       H    Headlights       R    Reload","B    Build catalog       R    Rotate       Click    Place","F    Remove highlighted piece       PgUp/Dn    Floor","ESC    Resume"]
		for i in lines.size(): label(lines[i],361,219+42*i,18,TEAL if i==8 else WHITE)
	if g.state=="end":
		panel(300,218,680,268)
		label("FINAL HOUSE WEALTH",300,281,20,TEAL,680)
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
	rounded(Rect2(28,580,1224,118),Color("102429ef"),16)
	label("HP  %d / 3"%g.me.hp,48,609,16,TEAL)
	label("CARRIED   $%d"%cash,160,609,16,GOLD)
	var verb="Use"
	match g.slot:
		0: verb="Chop"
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
			"Shells": hint="LMB   Reload"
	if g.sneak: hint="Bush    /    "+hint
	if g.driving!=null: hint="Driving   /   %d km/h    Lights %s"%[roundi(absf(g.driving.speed)*3.6),"ON" if g.driving.lamps[0][0].visible else "OFF"]
	if g.state=="build": hint="Space   Jump     F   Remove"
	label(hint if g.driving!=null else g.selected_name+"    /    "+hint,370,609,17,WHITE,525)
	if g.driving==null: label("Wheel   Equip      B   Catalog      Esc   Exit" if g.state=="build" else "Wheel   Equip      B   Build      Esc   Help",910,609,15,TEAL)
	for i in 26:
		var x=44+45*i+(14 if i>=6 else 0)
		var active=i==g.slot
		rounded(Rect2(x,625,42,59),GOLD if active else Color("243b3d"),7)
		if active: rounded(Rect2(x+2,627,38,55),Color("594936"),6)
		if i<6:
			thumb(5,i,Rect2(x,640,45,35))
		elif i-6<g.me.bag.size():
			var item=g.me.bag[i-6]
			if item.title in g.supplies.EXTRA: thumb(8,g.supplies.EXTRA.find(item.title),Rect2(x,636,45,34))
			else: thumb(6,6+g.MATERIAL_NAMES.find(item.title) if not item.value else g.ITEMS.find(item.title),Rect2(x,636,45,34))
			label(str(item.loaded)+"/2" if item.title=="Shotgun" else (str(item.count) if not item.value else "$"+str(item.value)),x,681,11,GOLD,45)
		if i<9: label(i+1,x+6,639,10,TEAL)

func card(i):
	if game.tab<3: return Rect2(395+(i%3)*238,145+floori(i/3.0)*117,225,110)
	return Rect2(395+(i%3)*238,147+floori(i/3.0)*152,225,141)

func catalog_click(p):
	if Rect2(1051,77,47,44).has_point(p):
		game.close_catalog()
		return
	for t in game.TABS.size():
		if Rect2(187,154+t*62,184,52).has_point(p):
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
	rounded(Rect2(158,54,964,612),Color("11272bf9"),22)
	label("Workshop",191,109,32)
	label("BUILD   /   "+g.TABS[g.tab].to_upper(),397,107,16,TEAL)
	label("     ".join(stock),668,106,15,GOLD)
	rounded(Rect2(1051,77,47,44),Color("284346"),10)
	label("×",1051,108,25,WHITE,47)
	draw_line(Vector2(188,131),Vector2(1090,131),Color("426060"))
	for i in g.TABS.size():
		var r=Rect2(187,154+i*62,184,52)
		var selected=i==g.tab
		rounded(r,TEAL if selected else (Color("355255") if r.has_point(mouse) else Color("20393c")),9)
		label(g.TABS[i],207,r.position.y+33,18,INK if selected else WHITE)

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
		rounded(rect,Color("385657") if hover else Color("254145"),12)
		thumb(7 if g.tab==5 else g.tab,i,Rect2(p.x+58,p.y+1,109,82) if g.tab<3 else Rect2(p.x+44,p.y+1,137,103))
		label(g.BUILD[id],p.x+13,rect.end.y-14,16)
		var resource=g.resource_for(id)
		var stack=g.supply(g.me,resource)
		label("%d %s"%[g.COST[id],resource],p.x+149,rect.end.y-14,13,GOLD if stack!=null and stack.count>=g.COST[id] else Color("ffae8c"))
	label("Your view stays in third person while placing.    •    Right-click to change pieces.",191,637,15,TEAL)

extends Control

var game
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
		label("Build a hideout. Rob your rivals.",92,365,21)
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
	var stack=g.supply(a)
	panel(25,639,426,58)
	label("HP %d/3    Pack %d/20    $%d    Wood %d"%[a.hp,a.bag.size(),cash,stack.count if stack!=null else 0],44,675,18)
	panel(893,639,360,58)
	label("B  Build    I  Pack    F  Light    ESC  Help",913,675,17)
	if g.state=="play":
		draw_circle(Vector2(640,360),2,WHITE)
		if g.prompt:
			panel(446,534,388,42)
			label(g.prompt,446,562,17,WHITE,388)
	if g.state=="build":
		panel(246,565,788,65)
		if g.selection==0: label("C   Change finish     /     "+g.FINISH_NAMES[g.finish_index],246,624,14,TEAL,788)
		label("%d   %s    /    %d timber      •      Wheel   Select    R   Turn    PgUp/Dn   Floor %d"%[g.selection+1,g.BUILD[g.selection],g.COST[g.selection],g.level],246,604,18,GOLD,788)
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
	if g.state=="pack":
		panel(224,102,832,492)
		label("BACKPACK     /     %d OF 20"%a.bag.size(),260,159,22,GOLD)
		for i in 20:
			var x=255+(i%5)*154
			var y=190+floori(i/5.0)*83
			draw_rect(Rect2(x,y,147,76),Color("274049"))
			if i<a.bag.size():
				var item=a.bag[i]
				label(item.title,x,y+30,16,WHITE,147)
				label("$%d"%item.value if item.value else "x%d"%item.count,x,y+56,15,TEAL,147)
		label("Click an item to drop it.   I   Close pack",260,559,18)
	if g.state=="pause":
		panel(315,100,650,520)
		label("FIELD GUIDE",361,165,34,GOLD)
		var lines=["WASD    Move       Shift    Sprint       Space    Jump","Ctrl    Sneak / dive       Mouse    Look       F    Light","E    Pick up, open, vault, claim, steal or deposit","Left click    Punch       Sprint + click    Tackle","Q    Smash ahead / hit foundation / revive nearby","T x3    Chop pine       G    Dig       B    Build mode","Build    Wheel selects, PgUp/Dn floor, R rotate, click","Home icons show your claims. E boards a skiff.","ESC    Resume"]
		for i in lines.size(): label(lines[i],361,219+42*i,18,TEAL if i==8 else WHITE)
	if g.state=="end":
		panel(300,218,680,268)
		label("FINAL HOUSE WEALTH",300,281,20,TEAL,680)
		label(g.rules.winners(),300,353,38,GOLD,680)
		label("ENTER    /    New wilderness",300,440,21,WHITE,680)

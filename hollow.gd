extends RefCounted

# Quarter trunks remain independently breakable. Coordinates are relative to the
# tree axis, with each section's local +Z pointing out through the bark.
const BARK=["673b26","784528","885031","6d3924","82452b","784126"]
const CORE=["b57644","b97642","c3844e","b57039"]
const R=6.75
const STEP=PI/24
const LOFT=3.18
const LADDER=Vector3(-1.54,0,-.32)

static func disk(w,n,p,r,h,tint,solid=false):
	var m=w.beam(n,p-Vector3.UP*h*.5,p+Vector3.UP*h*.5,r,tint)
	m.mesh.radial_segments=40
	m.mesh.top_radius=r
	if solid:
		var col=CollisionShape3D.new()
		col.shape=CylinderShape3D.new()
		col.shape.radius=r
		col.shape.height=h
		col.position=p
		n.add_child(col)
	return m

static func floor_mesh(w,b):
	var n=b.node
	b.panels=[]
	b.feet=[]
	disk(w,n,Vector3.DOWN*.085,R+.13,.3,"754128",true)
	for j in 8:
		disk(w,n,Vector3.UP*(.066+j*.001),R-.14-j*.69,.011,["ac6939","b37342","be8049"][j%3])
	for i in 6:
		disk(w,n,Vector3.UP*(.084+i*.003),1.41-i*.096,.014,["733626","cc6e3e","efc177","8a452e","d6a554","507155"][i])
	for i in 4:
		var dir=Vector3.BACK.rotated(Vector3.UP,PI*.25+i*PI*.5)
		var p=dir*(R-.42)
		var bottom=w.earth.floor_at(n.position+p)
		var depth=maxf(.32,n.position.y-bottom+.18)
		var foot=disk(w,n,p-Vector3.UP*depth*.5,.53,depth,"63371e",true)
		b.feet.append({"post":foot,"shape":n.get_child(-1),"p":n.position+p,"bottom":bottom})
	b.home.flag=w.flag(n,"ed753a")
	b.home.flag.position=Vector3(6.18,0,3.67)
	b.home.flag.visible=b.home.owner>=0

static func plank(w,n,offset,angle,r,y,width,height,depth,color,solid=false):
	var node=w.box(n,offset+Vector3(0,y,r).rotated(Vector3.UP,angle),Vector3(width,height,depth),color,solid)
	node.rotation.y=angle
	if solid: n.get_child(-1).rotation.y=angle
	return node

static func bark_strip(w,n,offset,i,bottom,top,style,solid,radius=R):
	var t=(i+.5)*STEP
	var angle=roundi(t/STEP)
	var tint=BARK[posmod(i+style*7,BARK.size())]
	var h=top-bottom
	var y=(top+bottom)*.5
	plank(w,n,offset,t,radius+.02,y,radius*.145,h,.48,tint,solid)
	plank(w,n,offset,t,radius-.207,y,radius*.129,h,.068,CORE[posmod(i+style,4)])
	var outward=Vector3.BACK.rotated(Vector3.UP,t)
	var p=offset+outward*(radius+.21+.045*sin(i*7.0))
	var stem=w.beam(n,p+Vector3.UP*bottom,p+Vector3.UP*top,minf(.36,radius*.079),tint)
	stem.mesh.top_radius=minf(.321,radius*.056)+.038*sin(angle*1.77)
	if i%2==0:
		w.beam(n,p+outward*.19+Vector3.UP*(bottom+.04*h),p+outward*.14+Vector3.UP*(bottom+.72*h),.028,"4c291a")
	if radius<5 and bottom<=0 and i in [-6,-5,4,5]:
		var a=p+Vector3.UP*(1.58+.31*sin(i))
		var mid=p+outward*.57+Vector3.UP*.49
		var end=p+outward*(1.77+.47*cos(i))-Vector3.UP*.1
		w.beam(n,a,mid,.42,tint)
		w.beam(n,mid,end,.37,tint).mesh.top_radius=.086
		w.facet(n,mid+Vector3.UP*.27,Vector3(.72,.32,.78),"648338")
		if i==4:
			for j in 3:
				var q=end.lerp(mid,.23+j*.18)+Vector3(.17,.18,0)
				w.beam(n,q,q+Vector3.UP*.29,.056,"ffe4c2")
				w.facet(n,q+Vector3.UP*.32,Vector3(.44,.23,.44),"dd4d2c")

static func arch(w,n,center,rx,ry,tint,start=0.0,arc=TAU):
	for j in 20:
		var a=start+j*arc/20
		var b=start+(j+1)*arc/20
		var p=center+Vector3(rx*cos(a),ry*sin(a),0)
		var q=center+Vector3(rx*cos(b),ry*sin(b),0)
		w.beam(n,p.lerp(q,-.09),q.lerp(p,-.09),.115,tint).mesh.top_radius=.115

static func section(w,b):
	var n=b.node
	var door=b.kind=="Door"
	var window=b.kind=="Window"
	var offset=Vector3.FORWARD*R
	for i in range(-6,6):
		var gap=absf(i+.5)<2 and (door or window)
		var top=2.84-.14*pow(i+.5,2)
		bark_strip(w,n,offset,i,top if gap else -.17,3.12,b.style,true)
		if gap and window: bark_strip(w,n,offset,i,-.12,.53,b.style,true)
	if door or window:
		for s in [-1,1]: w.box(n,Vector3(1.45*s,1.28,-.14),Vector3(.67,2.86,.49),"965731",true)
		b.panel=Node3D.new()
		n.add_child(b.panel)
		b.shape=CollisionShape3D.new()
		b.shape.shape=BoxShape3D.new()
		b.shape.shape.size=Vector3(2.28,2.19 if window else 2.68,.16)
		b.shape.position=Vector3(0,1.6 if window else 1.34,.01)
		n.add_child(b.shape)
	if door:
		b.home.door=b
		b.locked=b.home.owner>=0
		for side in [-1,1]:
			for z in [-.39,.18]:
				w.beam(n,Vector3(side*1.18,0,z),Vector3(side*1.09,1.68,z),.177,"9e5f35")
				arch(w,n,Vector3(0,1.65,z),1.13,1.09,"a86b3b",0,PI)
		for i in range(-5,6):
			var h=1.61+sqrt(1.0-pow(i/5.65,2))*1.02
			w.box(b.panel,Vector3(i*.204,h*.5,.013),Vector3(.201,h,.17),["325950","39685b","467661"][posmod(i+b.style,3)])
		for y in [.39,1.36]: w.box(b.panel,Vector3(0,y,.121),Vector3(2.17,.095,.097),"6c3922")
		w.ball(b.panel,Vector3(.76,1,.15),Vector3.ONE*.23,"eeb34d")
		var glass=disk(w,b.panel,Vector3(0,1.91,.096),.32,.087,"ffcc74")
		glass.rotation.x=PI/2
		arch(w,b.panel,Vector3(0,1.91,.151),.34,.34,"784523")
		for i in 2: w.box(b.panel,Vector3(0,1.91,.159),Vector3(.045,.62,.036),"61371f").rotation.z=i*PI/2
		lantern(w,n,Vector3(-1.53,1.99,.32))
		for i in 3: disk(w,n,Vector3(.09*sin(i*3.6),.044-i*.015,.5+i*.64),.59-i*.055,.095,"b77d47")
	elif window:
		var pane=w.facet(b.panel,Vector3(0,1.62,0),Vector3(2.49,2.38,.135),"96d9e5")
		pane.material_override=pane.material_override.duplicate()
		pane.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		pane.material_override.albedo_color.a=.38
		for z in [-.36,.165]: arch(w,n,Vector3(0,1.63,z),1.15,1.09,"91552d")
		for i in 2: w.box(b.panel,Vector3(0,1.62,0),Vector3(.073,2.19,.16),"965731").rotation.z=i*PI/2

static func lantern(w,n,p):
	var bulb=w.facet(n,p,Vector3(.295,.45,.295),"ffba40")
	bulb.material_override=bulb.material_override.duplicate()
	bulb.material_override.emission_enabled=true
	bulb.material_override.emission=Color(2.0,.79,.18)
	for side in [-1,1]: disk(w,n,p+Vector3.UP*side*.201,.161,.075,"5a311c")
	w.beam(n,p+Vector3.UP*.23,p+Vector3.UP*.52,.026,"70452d")
	var light=OmniLight3D.new()
	n.add_child(light)
	light.position=p+Vector3.BACK*.16
	light.light_color=Color("ffb869")
	light.light_energy=1.95
	light.omni_range=3.76
	light.distance_fade_enabled=true
	light.distance_fade_begin=17
	light.distance_fade_length=10

static func chest(w,b):
	var n=b.node
	b.home.display=b
	disk(w,n,Vector3.UP*.43,.715,.79,"63341f",true)
	for j in 18:
		plank(w,n,Vector3.ZERO,j*TAU/18,.708,.435,.247,.69,.094,CORE[j%4])
	for y in [.19,.738]: disk(w,n,Vector3.UP*y,.777,.091,"53321e")
	disk(w,n,Vector3.UP*.876,.746,.115,"d09553")
	w.box(n,Vector3(0,.68,.765),Vector3(.213,.29,.099),"f4b93c")
	b.panel=w.facet(n,Vector3.UP*.97,Vector3(1.1,.41,1.1),"f5af24")
	for j in 7: w.facet(b.panel,Vector3(.32*sin(j),.34,.32*cos(j)),Vector3(.23,.55,.23),"ffd247" if j%2 else "e65f35")

static func furnish(w,n,style):
	# Shelves and a reading bench follow the inner curve of the living wood.
	for row in 3:
		for j in range(-6,7):
			if abs(j)<3: continue
			var angle=PI+j*.132
			var y=.51+row*.59
			plank(w,n,Vector3.ZERO,angle,6.16,y,.85,.099,.58,"71381c")
			if j%3!=0:
				for k in 3:
					var h=.219+.17*absf(sin(j+k*3.5+row))
					plank(w,n,Vector3.ZERO,angle+(k-1)*.037,6.12,y+.053+h/2,.105,h,.245,["833432","e3aa55","42705c","764131"][posmod(j+k+row+style,4)])
			else:
				var p=Vector3(0,y+.192,6.15).rotated(Vector3.UP,angle)
				w.facet(n,p,Vector3(.284,.344,.284),"91a253" if row%2 else "d47945")
				disk(w,n,p+Vector3.UP*.173,.083,.067,"58341d")
	for side in [-1,1]:
		for j in range(-3,4):
			var angle=side*(PI*.746+j*.152)
			var p=Vector3(0,0,5.97).rotated(Vector3.UP,angle)
			plank(w,n,Vector3.ZERO,angle,5.97,LOFT+.28,.94,.36,.813,"8d5029")
			w.facet(n,p+Vector3.UP*(LOFT+.538),Vector3(.68,.291,.96),"b45838" if side==1 else "719145").rotation.y=angle
		w.facet(n,Vector3(3.12*side,LOFT+.736,-5.02),Vector3(.75,.42,.62),"ffe2a1")
	lantern(w,n,Vector3(3.53,2.45,-4.39))
	lantern(w,n,Vector3(-3.53,5.35,-4.39))
	for side in [-1,1]:
		var frame=Node3D.new()
		n.add_child(frame)
		frame.rotation.y=-side*.52
		frame.position=Vector3.FORWARD.rotated(Vector3.UP,frame.rotation.y)*3.74
		w.box(frame,Vector3(0,4.82,-2.59),Vector3(.94,1.18,.093),"67341b")
		w.box(frame,Vector3(0,4.82,-2.533),Vector3(.81,1.06,.04),"f4d9a5")
		w.facet(frame,Vector3(0,4.73,-2.477),Vector3(.44,.52,.061),"b4612d")
		w.facet(frame,Vector3(0,4.94,-2.466),Vector3(.53,.267,.063),"6e4325")
		w.beam(frame,Vector3(0,4.98,-2.46),Vector3(.09,5.17,-2.46),.032,"507540")
		for i in 13:
			var p=Vector3(side*(5.28+.09*sin(i)),5.88-i*.163,-3.46)
			w.facet(n,p,Vector3(.313,.157,.177),"6e9734" if i%2 else "4c702b").rotation.z=.51 if i%2 else -.51
		for i in 5:
			var p=Vector3(side*(3.08+.336*i),LOFT+.644,-5.03+.314*i)
			w.facet(n,p,Vector3(.39,.18,.71),"e8bd69" if i%2 else "d68a43").rotation.y=side*.79

static func upper(w,n,style):
	# A perimeter gallery connects all four loft exits around an open atrium.
	for j in 64:
		var z=(j-31.5)*.204
		var edge=sqrt(maxf(.01,6.63*6.63-z*z))
		var gap=2.84 if z>-.52 and z<3.61 else 0.0
		for s in [-1,1]:
			w.box(n,Vector3(s*(edge+gap)/2,LOFT-.115,z),Vector3(edge-gap,.23,.205),CORE[j%4],true)
	for side in [-1,1]:
		w.beam(n,LADDER+Vector3.RIGHT*.42*side,LADDER+Vector3(.42*side,3.56,0),.067,"734328")
	for j in 9:
		var p=LADDER+Vector3.UP*(.28+j*.343)
		w.beam(n,p-Vector3.RIGHT*.48,p+Vector3.RIGHT*.48,.06,"d39755")
	disk(w,n,Vector3.UP*6.43,R+.21,.29,"643b24",true)
	furnish(w,n,style)
	for s in [-1,1]:
		lantern(w,n,Vector3(s*3.96,5.47,3.86))
		lantern(w,n,Vector3(s*3.96,2.37,3.86))

# Freestanding decorations use fired clay and never support another build.
static func decor(w,n,kind):
	var colors=["af502e","bd6036","964029","b84d2d"]
	if kind=="Brick hearth":
		for row in 7:
			for i in 5:
				if row in [1,2,3,4] and i in [1,2,3]: continue
				w.box(n,Vector3((i-2)*.22,.16+.162*row,0),Vector3(.214,.155,.51),colors[(i+row*3)%4])
		w.box(n,Vector3(0,.54,-.23),Vector3(.72,.69,.053),"371a14")
		w.box(n,Vector3(0,1.235,0),Vector3(1.17,.098,.58),"e4a66d")
		for j in 5:
			var flame=w.facet(n,Vector3((j-2)*.116,.412,.055),Vector3(.219,.55-.136*abs(j-2),.31),"ff8516")
			flame.material_override=flame.material_override.duplicate()
			flame.material_override.emission_enabled=true
			flame.material_override.emission=Color(2.7,.61,.044)
		var glow=OmniLight3D.new()
		n.add_child(glow)
		glow.position=Vector3(0,.57,.41)
		glow.light_color=Color("ff9a51")
		glow.light_energy=1.96
		glow.omni_range=3.4
		return
	var planter=kind=="Brick planter"
	for row in (3 if planter else 5):
		for i in 10:
			var angle=(i+.5*(row%2))*TAU/10
			plank(w,n,Vector3.ZERO,angle,.35,.161+row*.154,.241,.148,.127,colors[(row+i)%4])
	if planter:
		disk(w,n,Vector3.UP*.49,.34,.061,"553123")
		for j in 7:
			var a=TAU*j/7
			var p=Vector3(.291*sin(a),.85+.12*cos(4*a),.291*cos(a))
			w.beam(n,Vector3.UP*.48,p,.029,"629328")
			w.facet(n,p,Vector3(.235,.16,.235),"ffce49" if j%2 else "f9eaca")
	else:
		disk(w,n,Vector3.UP*.86,.462,.076,"ecbc89")
		lantern(w,n,Vector3(0,1.11,0))

static func furniture(w,n,kind):
	if kind=="Table":
		disk(w,n,Vector3.UP*.87,.82,.15,"713b21",true)
		for i in 5: disk(w,n,Vector3.UP*(.95+i*.004),.78-i*.15,.014,["c8884b","d89854"][i%2])
		disk(w,n,Vector3.UP*.41,.215,.81,"864623",true)
		for j in 4: w.beam(n,Vector3.UP*.33,Vector3(.56,.09,0).rotated(Vector3.UP,j*PI/2),.106,"814626")
	elif kind=="Chair":
		for side in [-1,1]:
			for z in [-1,1]:
				w.beam(n,Vector3(.35*side,.05,.31*z),Vector3(.29*side,1.24 if z==1 else .56,.27*z),.066,"814623")
		w.box(n,Vector3(0,.5,0),Vector3(.76,.12,.7),"90552a",true)
		for j in 8:
			w.box(n,Vector3((j-3.5)*.087,.58,0),Vector3(.082,.082,.635),"e6b355" if j%2 else "c99543")
		for y in [.87,1.12]: w.box(n,Vector3(0,y,.28),Vector3(.71,.161,.118),"b36f39")
	else:
		disk(w,n,Vector3.UP*.13,.32,.18,"73381a",true)
		w.beam(n,Vector3.UP*.14,Vector3.UP*1.33,.074,"835027")
		lantern(w,n,Vector3.UP*1.41)
		for i in 14:
			var v=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/14)
			w.beam(n,v*.36+Vector3.UP*1.18,v*.19+Vector3.UP*1.67,.05,"edb948" if i%2 else "d69747")
		disk(w,n,Vector3.UP*1.68,.22,.065,"91562e")

const DESIGNS=["Hazel nook","Willow gallery","Honey hall","Fern den","Royal oak"]
# Half width and length. All use the same two-unit doorway.
const SIZES=[Vector2(1.94,4.1),Vector2(2.25,7.8),Vector2(3.55,6.35),Vector2(2.77,5.25),Vector2(3.84,8.4)]
const TRIM=["af6235","467369","d39b3a","798844","854239"]

static func storehouse(w,n):
	disk(w,n,Vector3.UP*.51,.78,.91,"704124",true)
	for j in 16: plank(w,n,Vector3.ZERO,j*TAU/16,.751,.51,.28,.81,.09,"426b55" if j%2 else "527d57")
	for y in [.19,.91]: disk(w,n,Vector3.UP*y,.839,.106,"cd985e")
	for i in 4:
		w.beam(n,Vector3(-.57,1.06,.288*i-.43),Vector3(.57,1.06,.288*i-.43),.159,BARK[i])
		w.facet(n,Vector3(.574,1.06,.288*i-.43),Vector3(.038,.24,.24),"deb27a")
	for side in [-1,1]:
		w.facet(n,Vector3(.116*side,.54,.81),Vector3(.27,.42,.084),"ebd779").rotation.z=-side*.78

static func portal(w,n,style):
	for i in range(-6,6):
		bark_strip(w,n,Vector3.FORWARD*R,i,2.69 if absf(i+.5)<2 else -.05,3.12,style,true)
	for side in [-1,1]:
		w.box(n,Vector3(side*1.47,1.32,-.15),Vector3(.7,2.76,.46),"87502e",true)
		w.beam(n,Vector3(side*1.17,0,-.39),Vector3(side*1.17,1.75,-.39),.13,"b67236")
	arch(w,n,Vector3(0,1.75,-.39),1.17,.95,"b67236",0,PI)

static func port(size,i):
	if i==0: return Vector3.BACK*size.y
	return Vector3(size.x*(1 if i==1 else -1),0,size.y*.5)

static func panel(w,n,base,angle,p,dims,tint,solid=true):
	var obj=w.box(n,base+p.rotated(Vector3.UP,angle),dims,tint,solid)
	obj.rotation.y=angle
	if solid: n.get_child(-1).rotation.y=angle
	return obj

static func branch(w,n,design,entry=false):
	var size=SIZES[design]
	var width=size.x
	var depth=size.y
	var trim=TRIM[design]
	n.set_meta("size",size)
	n.set_meta("entry",entry)
	n.set_meta("ports",{})
	w.box(n,Vector3(0,-.045,depth*.5),Vector3(width*2,.18,depth+.18),"774324",true)
	var count=ceili(width*5)
	for j in count:
		var step=width*2/count
		w.box(n,Vector3(-width+(j+.5)*step,.048,depth*.5),Vector3(step-.008,.02,depth),CORE[(j+design)%4])
	w.box(n,Vector3(0,3.01,depth*.5),Vector3(width*2+.22,.25,depth+.24),BARK[design],true)
	for s in [-1,1]:
		panel(w,n,Vector3.ZERO,0,Vector3(s*(width+1.11)*.5,1.44,.02),Vector3(width-1.11,2.92,.21),CORE[design%4])
		for j in 7:
			var x=(width+.23+.045*sin(j*2))*s
			var log_start=Vector3(x,.19+j*.425,.01)
			for tip in [0.0,depth*.5+1.17]:
				var start=log_start+Vector3.BACK*tip
				var end=start+Vector3.BACK*(depth*.5-1.17)
				w.beam(n,start,end,.238,BARK[(design+j)%6]).mesh.top_radius=.211
		var fork=Vector3((width+.42)*s,1.42,.91*depth)
		var tip=fork+Vector3(.71*s,1.08,.11)
		w.beam(n,fork,tip,.27,BARK[design]).mesh.top_radius=.11
		w.facet(n,tip,Vector3(1.53,.92,1.12),["749437","5b8332","bb7622","487d38","ad5425"][design])
		for j in 3:
			w.box(n,Vector3(s*(width-.17*j),2.22+.28*j,depth*.5),Vector3(.37,.32,depth),CORE[(design+j)%4])
	w.box(n,Vector3(0,2.79,0),Vector3(2.28,.38,.23),trim,true)
	for i in [0,1,3]:
		var base=port(size,i)
		var angle=i*PI*.5
		var half=width if i==0 else depth*.5
		for s in [-1,1]:
			var x=s*(half+1.1)*.5
			panel(w,n,base,angle,Vector3(x,1.46,0),Vector3(half-1.1,3,.23),CORE[(design+i)%4])
			for j in 7:
				panel(w,n,base,angle,Vector3(x,.21+j*.42,.14),Vector3(half-1.08,.398,.18),BARK[(design+j)%6],false)
			panel(w,n,base,angle,Vector3(s*1.13,1.32,-.13),Vector3(.16,2.69,.19),trim,false)
		panel(w,n,base,angle,Vector3(0,2.78,0),Vector3(2.23,.48,.28),trim)
		var first=n.get_child_count()
		if i==0 and entry: continue
		if i==0:
			for y in [.45,2.27]:
				panel(w,n,base,angle,Vector3(0,y,0),Vector3(2.22,.93 if y<1 else .56,.26),CORE[design%4])
			for s in [-1,1]:
				panel(w,n,base,angle,Vector3(s*.87,1.44,0),Vector3(.48,1.18,.26),CORE[design%4])
			arch(w,n,base+Vector3(0,1.45,-.15),.64,.59,trim)
			panel(w,n,base,angle,Vector3(0,1.45,0),Vector3(.08,1.2,.19),trim)
			panel(w,n,base,angle,Vector3(0,1.45,0),Vector3(1.42,.08,.19),trim)
		else:
			panel(w,n,base,angle,Vector3(0,1.24,0),Vector3(2.21,2.64,.29),BARK[design])
			for j in 8:
				panel(w,n,base,angle,Vector3((j-3.5)*.27,1.25,-.15),Vector3(.252,2.5,.074),CORE[(j+design)%4],false)
			panel(w,n,base,angle,Vector3(0,1.21,-.22),Vector3(2.09,.123,.08),trim,false)
		n.get_meta("ports")[i]=n.get_children().slice(first)
	var lights=[1,3,2,1,4][design]
	for j in lights:
		var x=0 if design<2 or design==3 else (1 if j%2 else -1)*width*.52
		var z=depth*(.5 if lights==1 or design==2 else (j+.5)/lights)
		lantern(w,n,Vector3(x,2.46,z))
	if design in [2,3,4]:
		for j in 5:
			disk(w,n,Vector3(0,.066+j*.003,depth*.5),width*.65-j*.16,.011,trim if j%2==0 else "f3c888")
	for s in [-1,1]:
		w.beam(n,Vector3(s*(width+.12),.26,.02),Vector3(s*(width+.12),.28,depth),.31,BARK[design])
		w.beam(n,Vector3(s*(width+.12),2.81,.02),Vector3(s*(width+.12),2.79,depth),.31,BARK[design])
	for j in range(1,design+3):
		var z=depth*j/(design+3)
		w.box(n,Vector3(0,2.82,z),Vector3(width*2,.15,.14),trim)
		for s in [-1,1]:
			if design in [1,4]:
				w.beam(n,Vector3(s*(width-.19),2.07,z),Vector3(s*(width-1.02),2.83,z),.092,trim)
			if design==3:
				for k in 5:
					var leaf=Vector3(s*(width-.46-.11*sin(2*k)),2.72-k*.13,z)
					w.facet(n,leaf,Vector3(.23,.19,.28),"659a45" if k%2 else "90ab35")
	if design==2:
		for j in 6:
			var a=j*PI/3
			w.facet(n,Vector3(1.39*cos(a),2.72,depth*.5+1.39*sin(a)),Vector3(.65,.31,.65),"ffb93f")
	if design==0:
		for z in [.19,depth-.24]:
			arch(w,n,Vector3(0,1.63,z),1.71,1.13,"98512d",0,PI)

static func toggle_port(n,i,closed):
	for obj in n.get_meta("ports").get(i,[]):
		if obj is CollisionShape3D: obj.disabled=not closed
		else: obj.visible=closed

static func branch_at(h,p):
	for limb in h.get("branches",[]):
		var q=limb.to_local(p)
		var size=limb.get_meta("size")
		if absf(q.x)<size.x+.12 and q.z>=-.15 and q.z<size.y+.11 and q.y>=-.15 and q.y<3.03: return limb
	return null

static func inside(h,p):
	var v=p-h.pos
	if v.y<-.35 or v.y>6.32: return false
	return Vector2(v.x,v.z).length()<R or (not h.get("branches",[]).is_empty() and branch_at(h,p)!=null)

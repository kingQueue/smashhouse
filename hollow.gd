extends RefCounted

# Quarter trunks remain independently breakable. Coordinates are relative to the
# tree axis, with each section's local +Z pointing out through the bark.
const BARK=["673b26","784528","885031","6d3924","82452b","784126"]
const CORE=["b57644","b97642","c3844e","b57039"]
const R=4.5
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
		disk(w,n,Vector3.UP*(.066+j*.001),R-.14-j*.47,.011,["ac6939","b37342","be8049"][j%3])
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
	b.home.flag.position=Vector3(4.23,0,2.56)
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
	var stem=w.beam(n,p+Vector3.UP*bottom,p+Vector3.UP*top,radius*.079,tint)
	stem.mesh.top_radius=radius*.056+.038*sin(angle*1.77)
	if i%2==0:
		w.beam(n,p+outward*.19+Vector3.UP*(bottom+.04*h),p+outward*.14+Vector3.UP*(bottom+.72*h),.028,"4c291a")
	if bottom<=0 and i in [-6,-5,4,5]:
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
		bark_strip(w,n,offset,i,top if gap else -.17,3.2,b.style,true)
		if gap and window: bark_strip(w,n,offset,i,-.12,.53,b.style,true)
	if door or window:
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
			plank(w,n,Vector3.ZERO,angle,3.96,y,.565,.099,.58,"71381c")
			if j%3!=0:
				for k in 3:
					var h=.219+.17*absf(sin(j+k*3.5+row))
					plank(w,n,Vector3.ZERO,angle+(k-1)*.037,3.92,y+.053+h/2,.105,h,.245,["833432","e3aa55","42705c","764131"][posmod(j+k+row+style,4)])
			else:
				var p=Vector3(0,y+.192,3.95).rotated(Vector3.UP,angle)
				w.facet(n,p,Vector3(.284,.344,.284),"91a253" if row%2 else "d47945")
				disk(w,n,p+Vector3.UP*.173,.083,.067,"58341d")
	for side in [-1,1]:
		for j in range(-3,4):
			var angle=side*(PI*.746+j*.152)
			var p=Vector3(0,0,3.77).rotated(Vector3.UP,angle)
			plank(w,n,Vector3.ZERO,angle,3.77,LOFT+.28,.63,.36,.813,"8d5029")
			w.facet(n,p+Vector3.UP*(LOFT+.538),Vector3(.68,.291,.96),"b45838" if side==1 else "719145").rotation.y=angle
		w.facet(n,Vector3(1.99*side,LOFT+.736,-3.24),Vector3(.75,.42,.62),"ffe2a1")
	lantern(w,n,Vector3(2.31,2.45,-3.08))
	lantern(w,n,Vector3(0,5.35,-3.36))
	for side in [-1,1]:
		var frame=Node3D.new()
		n.add_child(frame)
		frame.rotation.y=-side*.52
		frame.position=Vector3.FORWARD.rotated(Vector3.UP,frame.rotation.y)*1.5
		w.box(frame,Vector3(0,4.82,-2.59),Vector3(.94,1.18,.093),"67341b")
		w.box(frame,Vector3(0,4.82,-2.533),Vector3(.81,1.06,.04),"f4d9a5")
		w.facet(frame,Vector3(0,4.73,-2.477),Vector3(.44,.52,.061),"b4612d")
		w.facet(frame,Vector3(0,4.94,-2.466),Vector3(.53,.267,.063),"6e4325")
		w.beam(frame,Vector3(0,4.98,-2.46),Vector3(.09,5.17,-2.46),.032,"507540")
		for i in 13:
			var p=Vector3(side*(3.28+.09*sin(i)),5.88-i*.163,-2.32)
			w.facet(n,p,Vector3(.313,.157,.177),"6e9734" if i%2 else "4c702b").rotation.z=.51 if i%2 else -.51
		for i in 5:
			var p=Vector3(side*(2.0+.244*i),LOFT+.644,-3.18+.232*i)
			w.facet(n,p,Vector3(.39,.18,.71),"e8bd69" if i%2 else "d68a43").rotation.y=side*.79

static func upper(w,n,style):
	for i in range(-24,24):
		var gap=absf(i+.5)<2
		if gap: bark_strip(w,n,Vector3.ZERO,i,3.2,4.15,style,true)
		bark_strip(w,n,Vector3.ZERO,i,5.57 if gap else 3.2,6.36,style,true)
	for z in [4.235,4.87]:
		arch(w,n,Vector3(0,4.86,z),1.19,.74,"94532a")
		for i in 2: w.box(n,Vector3(0,4.86,z),Vector3(.076,1.49,.087),"744126").rotation.z=i*PI/2
	# The loft covers the rear half only, leaving the entrance open to the canopy.
	for j in 30:
		var z=-.59-j*.128
		var width=2*sqrt(maxf(.01,4.35*4.35-z*z))
		w.box(n,Vector3(0,LOFT-.115,z),Vector3(width,.23,.133),CORE[j%4],true)
	for side in [-1,1]:
		w.beam(n,LADDER+Vector3.RIGHT*.42*side,LADDER+Vector3(.42*side,3.56,0),.067,"734328")
	for j in 9:
		var p=LADDER+Vector3.UP*(.28+j*.343)
		w.beam(n,p-Vector3.RIGHT*.48,p+Vector3.RIGHT*.48,.06,"d39755")
	disk(w,n,Vector3.UP*6.43,4.71,.29,"643b24",true)
	furnish(w,n,style)
	for j in 9:
		var a=(j-4)*.133
		var p=Vector3(0,3.78+.085*cos(3*j),4.88).rotated(Vector3.UP,a)
		w.facet(n,p,Vector3(.66,.34,.64),"60813c" if j%2 else "809334")
		if j%3==1: w.facet(n,p+Vector3.UP*.16,Vector3.ONE*.22,"ffbc51")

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

# The near end replaces a quarter of the trunk. Local +Z runs out along the limb.
static func branch(w,n,style):
	for i in range(-6,6):
		bark_strip(w,n,Vector3.FORWARD*R,i,2.81-.13*pow(i+.5,2) if absf(i+.5)<2 else -.17,3.2,style,true)
	for side in [-1,1]:
		w.beam(n,Vector3(side*1.2,0,-.33),Vector3(side*1.14,1.88,-.33),.14,"91532a")
	arch(w,n,Vector3(0,1.78,-.33),1.14,1,"b57239",0,PI)
	w.box(n,Vector3(0,-.09,2.69),Vector3(4.52,.31,5.8),"704123",true)
	for j in 12:
		w.box(n,Vector3((j-5.5)*.365,.065,2.74),Vector3(.358,.021,5.51),CORE[j%4])
	for side in [-1,1]:
		w.box(n,Vector3(2.26*side,.84,2.48),Vector3(.28,1.89,6.11),"834828",true)
		for j in 5:
			w.beam(n,Vector3(2.36*side,j*.38,-.34),Vector3(2.36*side,j*.38,5.67),.246,BARK[j])
		var fork=Vector3(2.53*side,1.4,4)
		var tip=fork+Vector3(1.37*side,2.63,1)
		w.beam(n,fork,tip,.41,"653920").mesh.top_radius=.14
		w.facet(n,tip,Vector3(2.8,1.98,2.32),"6a923c")
	for i in 16:
		var a=(i+.5)*PI/16
		var p=Vector3(2.24*cos(a),1.7+2.24*sin(a),2.55)
		w.box(n,p,Vector3(.29,.47,6.3),CORE[i%4],true).rotation.z=a
		n.get_child(-1).rotation.z=a
		w.beam(n,p+Vector3(0,.14,-3.09),p+Vector3(0,.14,3.21),.31,BARK[i%6]).mesh.top_radius=.27
	# A round sawn end with a recessed porthole.
	for j in 20:
		var y=.1+j*.2
		var half=sqrt(maxf(.05,2.37*2.37-pow(y-1.68,2)))
		var hole=sqrt(maxf(0,.77*.77-pow(y-1.8,2)))
		for side in [-1,1]:
			w.box(n,Vector3(side*(half+hole)*.5,y,5.56),Vector3(half-hole,.207,.28),CORE[j%4],true)
	w.box(n,Vector3(0,1.8,5.55),Vector3(.073,1.61,.14),"63331c",true)
	w.box(n,Vector3(0,1.8,5.55),Vector3(1.61,.073,.14),"63331c",true)
	for z in [5.38,5.73]: arch(w,n,Vector3(0,1.8,z),.79,.79,"69351d")
	lantern(w,n,Vector3(0,3.27,2.97))

static func branch_at(h,p):
	for limb in h.get("branches",[]):
		var q=limb.to_local(p)
		if absf(q.x)<2.23 and q.z>=-.28 and q.z<5.59 and q.y>=-.35 and q.y<3.95: return limb
	return null

static func inside(h,p):
	var v=p-h.pos
	if v.y<-.35 or v.y>6.32: return false
	return Vector2(v.x,v.z).length()<R or branch_at(h,p)!=null

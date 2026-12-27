extends RefCounted

const OPTIONS=[
	["Squirrel","Chipmunk","Rabbit","Raccoon","Fox","Mouse","Beaver"],
	["Wild","Cinnamon","Silver","Honey","Snow","Midnight"],
	["Classic","Freckles","Blaze","Socks"],
	["Bare ears","Acorn cap","Flower","Sprout"],
	["Berry scarf","Fern vest","Lake scarf","No outfit"],
	["Satchel","Bedroll","No pack"]]
const LABELS=["Animal","Coat","Markings","Headwear","Outfit","Pack","Rivals"]

static func pivot(parent,id,p):
	var n=Node3D.new()
	parent.add_child(n)
	n.name=id
	n.position=p
	return n

static func make(w,parent,opts):
	var k=opts[0]
	var fur=["c6632c","a95d34","b8a193","797e84","dc5524","948486","875134"][k] if opts[1]==0 else ["","ae4830","8b98ab","e9a544","f8eee0","3f3a4b"][opts[1]]
	var dark=Color(fur).darkened(.38).to_html(false)
	var cream="ffdfb1" if k in [0,1,6] else "fff0d8"
	var ink="281b23"
	var m=pivot(parent,"Critter",Vector3.ZERO)
	var spine=pivot(m,"Spine",Vector3.UP*.76)
	var head=pivot(spine,"Head",Vector3(0,.74,-.07))
	var tail=pivot(m,"Tail",Vector3(0,.63,.24))
	w.facet(spine,Vector3.UP*.09,Vector3(.84,.99,.71),fur)
	w.facet(spine,Vector3(0,.05,-.18),Vector3(.65,.78,.44),cream)
	w.facet(head,Vector3.ZERO,Vector3(1.16,1.02,.97),fur)
	var snout=.51 if k==4 else .425
	var jaw=pivot(head,"Jaw",Vector3(0,-.26,-snout))
	w.facet(jaw,Vector3.ZERO,Vector3(.34,.137,.23),cream)
	for side in [-1,1]:
		var id="L" if side<0 else "R"
		var leg=pivot(m,"leg"+id,Vector3.UP*.59)
		var arm=pivot(m,"arm"+id,Vector3.UP*1.14)
		var paw=cream if opts[2]==3 else dark
		w.facet(leg,Vector3(.22*side,-.19,0),Vector3(.34,.56,.38),fur)
		w.facet(leg,Vector3(.22*side,-.465,-.089),Vector3(.3,.26,.51 if k==2 else .4),paw)
		w.facet(arm,Vector3(.36*side,-.21,0),Vector3(.26,.58,.31),fur)
		w.facet(arm,Vector3(.36*side,-.47,0),Vector3(.265,.28,.29),paw)
		var ear=pivot(head,"Ear"+id,Vector3(side*.31,.32,0))
		var length=[.43,.34,.98,.33,.62,.56,.25][k]
		var width=.55 if k==5 else (.31 if k==2 else .36)
		ear.rotation.z=-side*.31
		for j in 2:
			var p=Vector3(0,length*.31,-.075*j)
			w.facet(ear,p,Vector3(width,length,.265)*(1-.31*j),"f49679" if j else dark)
			if k==4 and j==0:
				var tip=w.beam(ear,p,p+Vector3.UP*.46,.188,dark)
				tip.mesh.top_radius=.009
		w.facet(head,Vector3(side*.286,-.174,-.241),Vector3(.57,.43,.46),cream)
		if k==3: w.facet(head,Vector3(.28*side,0,-.355),Vector3(.57,.355,.235),"372d33").rotation.z=side*.27
		if k==1:
			for j in 2: w.facet(head,Vector3(.31*side,.17+j*.067,-.265),Vector3(.245,.109,.22),dark if j else cream).rotation.z=-side*.42
		w.ball(head,Vector3(.25*side,.026,-.43),Vector3(.173,.224,.151),ink)
		w.ball(head,Vector3(.25*side-.021,.07,-.498),Vector3.ONE*.058,"ffffff")
		w.facet(head,Vector3(.096*side,-.15,-snout),Vector3(.306,.246,.28),cream)
		if opts[2]==1:
			for j in 3: w.ball(head,Vector3(side*(.28+.047*j),-.135+.029*(j%2),-.47+j*.008),Vector3.ONE*.032,dark)
		w.box(head,Vector3(side*.048,-.298,-snout-.065),Vector3(.085,.14,.06),"fffdf2")
		if k in [3,5,2]:
			for j in 2: w.beam(head,Vector3(.246*side,-.17,-.47),Vector3(.67*side,-.205+j*.116,-.49),.009,ink)
	w.facet(head,Vector3(0,-.089,-snout-.124),Vector3(.183,.121,.12),"df7770" if k in [2,5] else ink)
	if opts[2]==2: w.facet(head,Vector3(0,.17,-.415),Vector3(.165,.53,.167),cream)
	if k==1:
		for i in [-1,0,1]: w.facet(spine,Vector3(.12*i,.09,.31),Vector3(.106,.72,.128),dark if i==0 else cream)
	if k in [0,1]:
		for j in 8:
			var t=j*.36
			w.facet(tail,Vector3(0,.49-.54*cos(t),.24+.48*sin(t)),Vector3(.59,.59,.61)*(.63+.48*sin(t)),cream if j==7 else fur)
		if k==1: tail.scale=Vector3.ONE*.72
	elif k==2: w.facet(tail,Vector3.BACK*.21,Vector3.ONE*.47,cream)
	elif k==6: w.facet(tail,Vector3(0,-.25,.61),Vector3(.68,.21,1.48),dark).rotation.x=.38
	else:
		for j in 9:
			var d=.1 if k==5 else (.38 if k==3 else .32+.24*sin(j*.36))
			var color="e49484" if k==5 else ((dark if j%4<2 else "aea9a0") if k==3 else (cream if j>5 else fur))
			w.facet(tail,Vector3(.26*sin(j*.56),.038*j,.166*j),Vector3(d,d,d+.18),color)
	if opts[3]==1:
		w.facet(head,Vector3.UP*.45,Vector3(.79,.32,.76),"7b4824")
		w.beam(head,Vector3.UP*.52,Vector3(.063,.72,0),.054,"533326")
	elif opts[3]==2:
		for i in 6: w.facet(head,Vector3(.36+.124*cos(i*PI/3),.358+.124*sin(i*PI/3),-.26),Vector3.ONE*.17,"fff4df")
		w.ball(head,Vector3(.36,.358,-.33),Vector3.ONE*.15,"ffac24")
	elif opts[3]==3:
		for side in [-1,1]: w.facet(head,Vector3(.138*side,.555,0),Vector3(.41,.17,.21),"82b749").rotation.z=side*.55
	if opts[4]!=3:
		var c=["c83233","508048","247fa9"][opts[4]]
		w.facet(spine,Vector3(0,.36,0),Vector3(.97,.276,.85),c)
		if opts[4]==1: w.facet(spine,Vector3(0,.161,0),Vector3(.89,.59,.81),c)
		else: w.facet(spine,Vector3(.21,.192,-.35),Vector3(.217,.48,.146),c).rotation.z=.41
		w.ball(spine,Vector3(0,.331,-.413),Vector3.ONE*.119,"ffbb34")
	if opts[5]<2:
		w.beam(spine,Vector3(-.32,.345,.39),Vector3(.32,.345,.39),.123,"d9aa65")
		if opts[5]==0:
			w.box(spine,Vector3(0,.118,.385),Vector3(.55,.431,.25),"75422b")
			w.box(spine,Vector3(0,.203,.517),Vector3(.563,.207,.061),"ad6838")
			w.box(spine,Vector3(0,.128,.551),Vector3(.104,.102,.032),"edb14a")
	return m

static func pose(m,t,run):
	m.get_node("Spine").rotation.x=-1.39*run
	m.get_node("Spine/Head").rotation.x=1.31*run+.033*sin(t*3)
	m.get_node("Tail").rotation=Vector3(.09*sin(4*t)+.3*run,.36+.29*sin(3*t),0)
	for side in ["L","R"]:
		m.get_node("arm"+side).position.y=1.14-.54*run
		m.get_node("arm"+side).position.z=-.69*run
		m.get_node("Spine/Head/Ear"+side).rotation.x=.095*sin(5*t)+.64*run

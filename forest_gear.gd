extends RefCounted

const DRAW_TIME=.88

static func stump(w,b):
	var n=b.node
	var timber=preload("res://hollow.gd")
	b.height=1.21
	timber.disk(w,n,Vector3.UP*.741,.623,1.49,"62381f",true)
	for j in 14:
		var d=Vector3.BACK.rotated(Vector3.UP,j*TAU/14)
		var tint=["693822","814924","94552d"][j%3]
		w.beam(n,d*.61-Vector3.UP*.08,d*.58+Vector3.UP*(1.49+.051*sin(j*3.7)),.158,tint)
		if j%2==0: w.beam(n,d*.51+Vector3.UP*.66,d*1.06,.23,tint).mesh.top_radius=.06
		if j%4==1: w.facet(n,d*.54+Vector3.UP*1.529,Vector3(.47,.19,.54),"7a9b31")
	for j in 6:
		timber.disk(w,n,Vector3.UP*(1.492+.004*j),.588-.092*j,.026,"d28d4c" if j%2 else "edb86d")
	for j in 3:
		var p=Vector3(.75,.15+j*.127,.17-j*.16)
		w.beam(n,p,p+Vector3.UP*.17,.04,"fff1c8")
		w.facet(n,p+Vector3.UP*.18,Vector3(.24,.149,.24),"d6502d")
	b.barrel=Node3D.new()
	n.add_child(b.barrel)
	b.barrel.position=Vector3.UP*b.height
	b.barrel.rotation.y=PI
	w.beam(b.barrel,Vector3.BACK*.48,Vector3.BACK*1.02,.295,"754023")
	w.beam(b.barrel,Vector3.BACK*.94,Vector3.BACK*1.056,.289,"e0a15d")
	w.beam(b.barrel,Vector3.BACK*1.05,Vector3.BACK*1.065,.191,"291915")

static func acorn(w,p,dir):
	var n=Node3D.new()
	w.add_child(n)
	n.name="Acorn"
	n.position=p
	n.quaternion=Quaternion(Vector3.BACK,dir)
	var nut=w.facet(n,Vector3.ZERO,Vector3(.43,.43,.624),"e69737")
	nut.material_override=nut.material_override.duplicate()
	nut.material_override.emission_enabled=true
	nut.material_override.emission=Color(.62,.267,.035)
	w.facet(n,Vector3.FORWARD*.167,Vector3(.522,.522,.325),"794122")
	w.beam(n,Vector3.FORWARD*.27,Vector3(.045,.058,-.445),.052,"5c371d")
	var trail=w.beam(n,Vector3.FORWARD*.425,Vector3.FORWARD*1.25,.041,"ffd371")
	trail.mesh.top_radius=.008
	trail.material_override=nut.material_override
	return n

static func bite_icon(w,n):
	w.facet(n,Vector3.UP*.14,Vector3(.79,.25,.36),"9f5039")
	for side in [-1,1]:
		w.box(n,Vector3(.151*side,-.076,0),Vector3(.279,.434,.229),"fff8d6").rotation.z=.06*side

static func bow(w):
	var n=Node3D.new()
	for side in [-1,1]:
		var limb=Node3D.new()
		limb.name="Bottom" if side<0 else "Top"
		n.add_child(limb)
		var a=Vector3.ZERO
		for j in 5:
			var t=(j+1)*.2
			var b=Vector3(0,side*.82*t,.27*t*t)
			w.beam(limb,a,b,.061-.006*j,"77421f" if j<4 else "a36a30")
			if j in [1,3]: w.beam(limb,a,a+Vector3(0,side*.069,-.153),.05,"66842e").mesh.top_radius=.004
			a=b
		var string=w.beam(n,a,Vector3.BACK*.27,.012,"ffe3aa")
		string.mesh.top_radius=.012
		string.name="LowerString" if side<0 else "UpperString"
	w.beam(n,Vector3.DOWN*.159,Vector3.UP*.159,.071,"bd7836")
	var arrow=Node3D.new()
	n.add_child(arrow)
	arrow.name="Arrow"
	w.beam(arrow,Vector3.ZERO,Vector3.FORWARD*1.24,.024,"e8b565")
	w.beam(arrow,Vector3.FORWARD*1.16,Vector3.FORWARD*1.43,.084,"8ebd39").mesh.top_radius=.003
	for side in [-1,1]:
		w.facet(arrow,Vector3(0,.037*side,-.094),Vector3(.04,.097,.247),"ed5933")
	bend(n,0)
	return n

static func bend(n,charge):
	var pull=Vector3.BACK*(.27+.61*charge)
	n.get_node("Arrow").position=pull
	for side in [-1,1]:
		var limb=n.get_node("Bottom" if side<0 else "Top")
		limb.rotation.x=side*.21*charge
		var tip=limb.basis*Vector3(0,side*.82,.27)
		var string=n.get_node("LowerString" if side<0 else "UpperString")
		string.position=(tip+pull)*.5
		string.quaternion=Quaternion(Vector3.UP,(tip-pull).normalized())
		string.scale.y=tip.distance_to(pull)/string.mesh.height

static func reach(arm,side,target):
	var shoulder=Vector3(.36*side,1.14,0)
	var v=target-shoulder
	arm.quaternion=Quaternion(Vector3.DOWN,v.normalized())
	arm.scale.y=v.length()/.47
	arm.position=shoulder-arm.basis*Vector3.RIGHT*.36*side

static func animate(g,dt):
	var m=g.me.model
	var rig=g.bow_model
	if g.drawing: g.charge=minf(1,g.charge+dt/DRAW_TIME)
	g.recoil=move_toward(g.recoil,0,dt*6)
	var shown=g.drawing or g.recoil>0
	rig.visible=shown
	if not shown: return
	g.carried.visible=false
	m.rotation.y=g.yaw
	var tension=g.charge if g.drawing else g.release_force*pow(g.recoil,6)
	var path=g.bow_path()
	var dir=path[1].rotated(Vector3.UP,-g.yaw)
	rig.position=(path[0]-g.me.body.position).rotated(Vector3.UP,-g.yaw)+dir*(.577+.34*tension)
	rig.quaternion=Quaternion(Vector3.FORWARD,dir)*Quaternion(Vector3.FORWARD,.41)*Quaternion(Vector3.RIGHT,.085*sin(g.recoil*PI))
	bend(rig,tension)
	rig.get_node("Arrow").visible=g.drawing
	reach(m.get_node("armR"),1,rig.position)
	reach(m.get_node("armL"),-1,rig.position-dir*(.27+.61*tension)-Vector3.RIGHT*(.07+g.recoil*.15))

static func relax(m):
	for id in ["armL","armR"]:
		var arm=m.get_node(id)
		arm.transform=Transform3D(Basis.IDENTITY,Vector3.UP*1.14)

static func launcher(w,b):
	b.ammo=0
	b.magazine=[]
	var n=b.barrel
	w.beam(n,Vector3.FORWARD*.82,Vector3.BACK*1.21,.615,"385922")
	for i in 16:
		var d=Vector3.UP.rotated(Vector3.BACK,i*TAU/16)
		w.beam(n,d*.52-Vector3.BACK*.88,d*.58+Vector3.BACK*1.29,.126,"724420" if i%2 else "926235")
		for ring in 3:
			var leaf=w.facet(n,d*(.61+.023*ring)+Vector3.BACK*(-.56+.645*ring),Vector3(.55,.229,1.09),["416c27","58822d","779839"][(i+ring)%3])
			leaf.rotation.z=i*TAU/16
	for z in [-.79,.07,1.08]:
		w.beam(n,Vector3.BACK*z,Vector3.BACK*(z+.096),.724,"91a83c")
	w.beam(n,Vector3.BACK*1.16,Vector3.BACK*1.32,.655,"427022")
	w.beam(n,Vector3.BACK*1.319,Vector3.BACK*1.341,.464,"192313")
	for i in 3:
		var p=Vector3((i-1)*.39,.84,-.34)
		var ammo=w.facet(b.node,p,Vector3(.31,.49,.34),"ca7732")
		ammo.position.y+=1.15
		ammo.visible=false
		b.magazine.append(ammo)

static func cone(w,p,dir):
	var n=Node3D.new()
	w.add_child(n)
	n.position=p
	n.quaternion=Quaternion(Vector3.BACK,dir)
	for j in 21:
		var t=j/20.0
		var d=Vector3(sin(j*2.4),cos(j*2.4),0)
		w.facet(n,d*(.22-.12*t)+Vector3.BACK*(t-.5),Vector3(.36,.36,.41),"b96824" if j%2 else "804020")
	var trail=w.beam(n,Vector3.FORWARD*.46,Vector3.FORWARD*1.66,.111,"ffc43b")
	trail.mesh.top_radius=.007
	trail.material_override=trail.material_override.duplicate()
	trail.material_override.emission_enabled=true
	trail.material_override.emission=Color(1,.39,.05)
	return n

static func shed(g,part):
	var fragment=RigidBody3D.new()
	fragment.collision_layer=0
	fragment.collision_mask=2
	g.world.add_child(fragment)
	fragment.global_transform=part.global_transform
	var copy=part.duplicate()
	fragment.add_child(copy)
	copy.transform=Transform3D.IDENTITY
	part.visible=false
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=part.mesh.size if part is MeshInstance3D else Vector3(.5,.93,.93)
	fragment.add_child(shape)
	fragment.linear_velocity=Vector3(randf_range(-4,4),4,randf_range(-4,4))
	fragment.angular_velocity=Vector3(6,3,4)
	g.get_tree().create_timer(3).timeout.connect(fragment.queue_free)

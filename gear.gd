extends RefCounted

static func create(w,b):
	var n=b.node
	if b.kind=="Dune buggy":
		b.lamps=[]
		b.speed=0.0
		b.wheels=[]
		n.floor_snap_length=0.55
		n.collision_mask|=4
		var cage=CollisionShape3D.new()
		cage.shape=BoxShape3D.new()
		cage.shape.size=Vector3(1.52,1.18,1.53)
		cage.position=Vector3.UP*1.43
		n.add_child(cage)
		w.box(n,Vector3(0,0.58,0),Vector3(1.54,0.54,2.93),"713f26",true)
		w.box(n,Vector3(0,0.89,-0.94),Vector3(1.56,0.36,1.17),"ba7e39",true)
		w.box(n,Vector3(0,0.8,1.14),Vector3(1.48,0.54,0.6),"965025",true)
		w.box(n,Vector3(0,0.97,0.48),Vector3(0.85,0.8,0.15),"49362a")
		for x in [-0.74,0.74]:
			for z in [-0.99,0.99]:
				var wheel=Node3D.new()
				n.add_child(wheel)
				wheel.position=Vector3(x,0.48,z)
				b.wheels.append(wheel)
				var axis=Vector3.RIGHT*signf(x)
				w.facet(wheel,axis*.244,Vector3(.31,.78,.78),"7e4a24")
				w.beam(wheel,axis*.33,axis*.5,.077,"503323")
				var contact=CollisionShape3D.new()
				contact.shape=SphereShape3D.new()
				contact.shape.radius=0.48
				contact.position=wheel.position
				n.add_child(contact)
				w.beam(wheel,Vector3.LEFT*0.24,Vector3.RIGHT*0.24,0.48,"b27338")
				w.beam(wheel,Vector3.LEFT*0.255,Vector3.RIGHT*0.255,0.26,"e7ad60")
				for i in 12:
					var tread=w.box(wheel,Vector3.UP.rotated(Vector3.RIGHT,i*PI/6)*0.434,Vector3(0.47,0.095,0.15),"653a22")
					tread.rotation.x=i*PI/6
				w.beam(n,Vector3(x,0.85,z),Vector3(x,2.04,z*0.53),0.064,"905324")
			w.beam(n,Vector3(x,2.04,-0.53),Vector3(x,2.04,0.53),0.065,"764529")
			var lens=w.box(n,Vector3(x*0.7,0.9,-1.54),Vector3(0.34,0.18,0.07),"ffeb94")
			lens.material_override=lens.material_override.duplicate()
			lens.material_override.emission=Color("fff8ba")
			var lamp=SpotLight3D.new()
			n.add_child(lamp)
			lamp.position=lens.position+Vector3.FORWARD*0.12
			lamp.rotation=Vector3(-0.1,-x*0.13,0)
			lamp.spot_range=34
			lamp.spot_angle=24
			lamp.light_energy=9
			lamp.light_color=Color("fff4d7")
			lamp.visible=false
			b.lamps.append([lamp,lens])
			w.box(n,Vector3(x*0.7,0.93,1.45),Vector3(0.29,0.13,0.06),"ff342a")
		for z in [-0.53,0.53]: w.beam(n,Vector3(-0.74,2.04,z),Vector3(0.74,2.04,z),0.06,"5e3922")
		w.box(n,Vector3(0,0.53,-1.53),Vector3(1.85,0.14,0.17),"b27339")
		return
	var tower=b.kind=="Guard tower"
	b.height=6.38 if tower else 1.17
	if tower:
		for x in [-2.76,2.76]:
			for z in [-2.76,2.76]:
				w.box(n,Vector3(x,2.72,z),Vector3(0.27,5.64,0.27),"66422c",true)
				w.beam(n,Vector3(x,1.78,z),Vector3(x*0.6,2.92,z),0.13,"985731")
				w.beam(n,Vector3(x,1.78,z),Vector3(x,2.92,z*0.6),0.13,"ba753c")
		w.box(n,Vector3(0,2.92,0),Vector3(6,0.26,6),"7b412b",true)
		for i in 15: w.box(n,Vector3(0,3.06,i*0.4-2.8),Vector3(6,0.05,0.38),"bc8248")
		for i in 4:
			var frame=Basis(Vector3.UP,i*PI/2)
			for side in [-1,1]:
				var rail=w.box(n,frame*Vector3(side*2.07,3.56,2.8),Vector3(1.65,0.93,0.14),"ab6839",true)
				rail.rotation.y=i*PI/2
				n.get_child(-1).rotation.y=i*PI/2
		for x in [-0.53,0.53]: w.box(n,Vector3(x,1.5,2.94),Vector3(.1,3,.12),"533828")
		for i in 9: w.box(n,Vector3(0,0.28+i*.31,2.95),Vector3(1.1,.1,.15),"f4bb62")
		for i in 4: w.box(n,Vector3.UP*(5.55+0.15*i),Vector3(6.3-i*1.54,0.17,6.3-i*1.54),"42747b",i==0)
		w.box(n,Vector3.UP*6.13,Vector3(0.3,0.43,0.3),"513c36")
	else:
		w.box(n,Vector3.UP*0.44,Vector3(1.45,0.68,1.65),"99572b",true)
		for x in [-0.76,0.76]:
			w.beam(n,Vector3(x-0.12,0.5,0),Vector3(x+0.12,0.5,0),0.53,"403632")
			w.beam(n,Vector3(x-0.14,0.5,0),Vector3(x+0.14,0.5,0),0.25,"cca24b")
	b.barrel=Node3D.new()
	n.add_child(b.barrel)
	b.barrel.position=Vector3.UP*b.height
	b.barrel.rotation.y=PI
	if tower:
		w.box(b.barrel,Vector3.ZERO,Vector3(0.16,0.16,1.56),"b07745")
		for sign_x in [-1,1]:
			w.beam(b.barrel,Vector3.BACK*0.51,Vector3.RIGHT*sign_x*0.79,0.065,"4f2922")
			w.beam(b.barrel,Vector3.RIGHT*sign_x*0.79,Vector3.FORWARD*0.44,0.018,"f7e190")
	else:
		w.beam(b.barrel,Vector3.FORWARD*0.58,Vector3.BACK*1.32,0.39,"714324")
		for z in [-0.48,0.13,1.2]: w.beam(b.barrel,Vector3.BACK*z,Vector3.BACK*(z+0.13),0.41,"e4a542")
		w.beam(b.barrel,Vector3.BACK*1.33,Vector3.BACK*1.35,0.27,"151824")

static func drive(g,dt,input):
	var b=g.driving
	var car=b.node
	var target=-input.z*(19 if input.z<0 else 8)
	if g.key(KEY_SPACE): b.speed=move_toward(b.speed,0,dt*36)
	else: b.speed=move_toward(b.speed,target,dt*(14 if target else 9))
	var steering=-input.x*dt*1.95*clampf(b.speed/4,-1,1)
	car.rotate_y(steering)
	var f=-car.basis.z
	var v=f*b.speed
	car.velocity=Vector3(v.x,car.velocity.y-22*dt,v.z)
	car.move_and_slide()
	for i in car.get_slide_collision_count():
		var contact=car.get_slide_collision(i)
		if absf(b.speed)>4 and (absf(contact.get_normal().y)<0.7 or contact.get_collider().collision_layer&4):
			g.crash(contact.get_collider(),v,contact.get_collider_shape_index())
	if car.is_on_wall(): b.speed*=0.5
	car.position.x=clampf(car.position.x,-244,244)
	car.position.z=clampf(car.position.z,-244,244)
	b.pos=car.position
	for wheel in b.wheels: wheel.rotate_x(-b.speed*dt/0.48)
	g.me.body.position=b.pos+Vector3.UP*0.77
	g.me.body.velocity=car.velocity
	g.me.model.rotation.y=car.rotation.y
	g.me.model.scale.y=0.69
	g.yaw+=steering
	if g.world.submerged(b.pos): g.exit_buggy(true)

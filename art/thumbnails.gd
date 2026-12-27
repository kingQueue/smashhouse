extends SceneTree
# Rebuild the construction and equipment sprite sheet with a graphical Godot session.
func _initialize():
	run.call_deferred()

func run():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.start(1)
	game.set_physics_process(false)
	var stage=SubViewport.new()
	stage.size=Vector2i(192,144)
	stage.own_world_3d=true
	stage.transparent_bg=true
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	stage.msaa_3d=Viewport.MSAA_4X
	root.add_child(stage)
	var sun=DirectionalLight3D.new()
	stage.add_child(sun)
	sun.rotation_degrees=Vector3(-54,-38,0)
	sun.light_energy=0.99
	var cam=Camera3D.new()
	stage.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.environment=Environment.new()
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color=Color.WHITE
	cam.environment.ambient_light_energy=0.47
	var atlas=Image.create(192*16,144*10,false,Image.FORMAT_RGBA8)
	for row in 10:
		game.tab=6 if row==9 else 5 if row==7 else mini(row,4)
		var ids=game.catalog_items() if row<5 or row in [7,9] else (range(6) if row==5 else range(game.supplies.EXTRA.size()) if row==8 else range(16))
		var style=0
		for col in ids.size():
			var obj
			if row==1 and col==0:
				obj=Node3D.new()
				stage.add_child(obj)
				for piece in game.pieces:
					if is_same(piece.home,game.rules.homes[0]):
						var copy=piece.node.duplicate()
						obj.add_child(copy)
						copy.position-=piece.home.pos
			elif row<5 or row in [7,9]:
				var h={"pos":Vector3.ZERO,"owner":0,"style":style,"has_wing":false,"stash":[],"display":null,"door":null}
				var b=game.part(h,game.BUILD[ids[col]],Vector3.ZERO,0)
				obj=b.node
				obj.reparent(stage)
				if b.kind=="Foundation": h.flag.visible=false
			elif row==5:
				game.select_slot(col)
				obj=(game.held if col==1 else game.carried).duplicate()
				stage.add_child(obj)
				obj.position=Vector3.ZERO
				obj.rotation=Vector3(0.78,-0.7,0)
				obj.scale=Vector3.ONE
				obj.visible=true
				if col==0:
					obj.rotation=Vector3(0,.48,0)
					game.ForestGear.bite_icon(game.world,obj)
				if col==5:
					game.world.box(obj,Vector3.ZERO,Vector3(.38,.36,.32),"bb774d")
					for j in 4: game.world.box(obj,Vector3((j-1.5)*.115,.14,.08),Vector3(.104,.21,.29),"f5b277")
					game.world.box(obj,Vector3(-.13,-.04,.22),Vector3(.24,.14,.12),"e49b68")
			else:
				obj=game.item_model(game.supplies.item(game.supplies.EXTRA[col])) if row==8 else game.item_model(game.treasure(col) if col<6 else {"title":game.MATERIAL_NAMES[col-6],"value":0,"count":1})
				stage.add_child(obj)
			var bounds=AABB()
			for n in obj.find_children("*","MeshInstance3D",true,false):
				if not n.is_visible_in_tree(): continue
				var box=n.global_transform*n.get_aabb()
				bounds=bounds.merge(box) if bounds.size!=Vector3.ZERO else box
			var center=bounds.get_center()
			cam.position=center+Vector3(6,5,-10 if row==3 and ids[col]==5 else 10)
			cam.look_at(center)
			var frame=cam.global_transform.affine_inverse()*bounds
			cam.size=maxf(frame.size.x,frame.size.y*4.0/3.0)*1.06
			await RenderingServer.frame_post_draw
			var img=stage.get_texture().get_image()
			atlas.blit_rect(img,Rect2i(0,0,192,144),Vector2i(col*192,row*144))
			obj.visible=false
	atlas.save_png("res://art/catalog.png")
	print("ATLAS PASS")
	quit()

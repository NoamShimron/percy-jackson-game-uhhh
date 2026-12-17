extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g=load("res://Asterion.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.checkpoint="user://visual-test.json"
	g.begin(1)
	g.intro=0
	for size in [Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=size
		g.hero.position=g.world.place(Vector3.BACK*12)
		g._physics_process(.016)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/port"+str(size.x)+".png")
	g.save.step=5
	g.hero.position=g.objective()+Vector3.BACK*3
	g.narrative()
	g._physics_process(.016)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/boss.png")
	g.choose_destiny()
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/creation.png")
	quit()

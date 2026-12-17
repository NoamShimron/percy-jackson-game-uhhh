extends SceneTree
var g
func _initialize():
	call_deferred("run")
func run():
	g=load("res://Asterion.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.checkpoint="user://journey-test.json"
	g.begin(-1)
	seed(401)
	g.equip(2)
	g.resume()
	# Recruit Mira through her bond after the opening dialogue.
	for step in 17:
		if step==1 and g.bond(0)>0: g.recruit(0)
		var remaining=1800
		while g.save.step==step and remaining>0:
			var v=g.objective()-g.hero.position
			if step==9 and g.hero.position.x<57: v=Vector3.RIGHT*60
			v.y=0
			var enemy=g.nearest(g.hero.position,26)
			if enemy:
				var dir=enemy.body.position-g.hero.position
				g.yaw=atan2(-dir.x,-dir.z)
				g.facing=dir.normalized()
				g.pressed[KEY_F]=true
				if g.mana>=70 and g.save.parent>=0: g.pressed[KEY_6]=true
				else: g.pressed[KEY_1]=true
				if g.foes.any(func(f): return f.wind>0 and f.wind<.16) and g.stamina>=18 and g.safe<=0: g.pressed[KEY_CTRL]=true
			elif v.length()>1.85:
				g.yaw=atan2(-v.x,-v.z)
				Input.action_press("ui_up")
			else: g.pressed[KEY_E]=true
			if g.page=="story": g.pressed[KEY_ENTER]=true
			g._physics_process(1./30)
			Input.action_release("ui_up")
			if g.note.begins_with("The river returns"):
				print("Fell at ",step)
				quit(1)
				return
			remaining-=1
			if remaining%30==0: await process_frame
		print("Step ",step," ticks ",1800-remaining," pos ",g.hero.position," health ",g.hp)
		if remaining==0:
			print(g.page,g.nearby,g.note,g.objective())
			quit(1)
			return
	g.queue_free()
	await process_frame
	await create_timer(.2).timeout
	quit()

extends SceneTree
var g
var errors=0
func check(cond,label):
	if not cond:
		push_error(label)
		errors+=1
func _initialize():
	call_deferred("run")
func run():
	g=load("res://Asterion.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.checkpoint="user://test-only.json"
	g.begin(-1)
	var start=g.hero.position
	Input.action_press("ui_up")
	for i in 24: g._physics_process(.016)
	Input.action_release("ui_up")
	check(g.hero.position.z<start.z-1,"walk")
	check(g.cam.position.z>g.hero.position.z,"camera")
	var enemy=g.spawn(g.hero.position+Vector3.FORWARD*2)
	for i in 125: g.enemies(.016)
	check(g.hp<120,"incoming damage")
	g.charge=1
	g.strike(false)
	check(enemy.hp<enemy.total,"swing")
	if g.foes.has(enemy): g.remove_foe(enemy)
	g.start_trial("Stillness")
	g.speed=Vector3.ZERO
	g.clock+=7
	g.trial_tick()
	check(g.save.skill[4]==6,"meditation")
	g.save.votes[1]=100
	for step in g.D.story.size():
		check(g.save.step==step,"step "+str(step))
		g.hero.position=g.objective()
		g.region=g.row()[1]
		g.narrative()
		if g.page=="story":
			if step==6: check(g.save.parent==1,"hidden parent")
			g.choice(0)
		else:
			var ticks=0
			g.save.weapon=6
			while g.encounter and ticks<2400:
				g.stamina=100
				g.recovery-=.05
				g.safe-=.05
				g.guard=.14 if ticks%4==0 else 0.
				g.enemies(.05)
				var f=g.nearest(g.hero.position,80)
				if f and g.recovery<=0:
					g.facing=g.hero.position.direction_to(f.body.position)
					g.charge=1.
					g.strike(false)
				if ticks%30==0: await process_frame
				ticks+=1
			check(g.hp>0 and ticks<2400,"boss "+str(step))
			if ticks>=2400: break
		await process_frame
	check(g.save.ending!="","ending")
	g.write()
	g.save.step=0
	g.restore()
	check(g.save.step==17 and g.save.parent==1,"save restore")
	for god in 8:
		g.save.parent=god
		g.save.seed_id=god
		for i in 6:
			g.mana=100
			g.cd[i]=0
			g.spawn(g.hero.position+g.facing*2)
			g.cast(i)
			g.magic_tick(.1)
			check(g.cd[i]>0,"cast")
			for f in g.foes.duplicate(): g.remove_foe(f)
			await process_frame
	for q in 12:
		g.track(q)
		g.verdict()
		g.resolve(q%2)
		check(g.save.quests[str(q)]>=2,"quest")
	for screen in [g.pause_menu,g.journal,g.creation,g.settings,g.atlas,g.skills,g.codex,g.gear,g.relationships]:
		screen.call()
		g.hud.queue_redraw()
		await process_frame
	print("Campaign and systems checks: ",errors," failures")
	g.queue_free()
	await process_frame
	await create_timer(.2).timeout
	quit(min(1,errors))

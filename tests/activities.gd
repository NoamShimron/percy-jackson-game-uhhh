extends SceneTree
var g
var failures=0
func expect(ok,where):
	if not ok:
		failures+=1
		push_error(where)
func _initialize():
	call_deferred("run")
func run():
	g=load("res://Asterion.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.checkpoint="user://activities-test.json"
	g.begin(6)
	g.notice=0
	for q in 12:
		g.meet(q+3)
		g.actions[0].call()
		g.actions[0].call()
		expect(g.save.mentor==q,"accept petition")
		g.region=g.D.quests[q][1]
		g.hero.position=g.side_pos()
		match g.D.quests[q][2]:
			"seal":
				g.hero.position=g.seals[g.region].position
				g.mana=100
				g.glyph_game()
				for rune in g.pattern: g.choose_rune(rune)
				g.hero.position=g.side_pos()
			"air": g.hero.position.y+=1.
		g.investigate()
		match g.D.quests[q][2]:
			"fight":
				for foe in g.foes.duplicate():
					if foe.tag=="case": g.hit(foe,200,4)
			"focus":
				g.clock+=7
				g.games_tick(.01)
			"run":
				for p in g.route.duplicate():
					g.hero.position=p
					g.games_tick(.01)
		expect(g.page=="talk","verdict "+str(q))
		if g.page=="talk": g.actions[q%2].call()
		expect(g.save.quests[str(q)]>1,"completion "+str(q))
		await process_frame
	for s in ["Flags","Wind race","Precision","Ward fires"]:
		g.launch_games(s)
		for i in 40:
			g.games_tick(.02)
		if s=="Flags":
			for j in 2:
				for side in [1,0]:
					g.hero.position=g.base(side)
					g.games_tick(.01)
		elif s=="Wind race":
			for p in g.route.duplicate():
				g.hero.position=p
				g.games_tick(.01)
		else:
			for foe in g.foes.duplicate(): g.hit(foe,500,1)
			g.games_tick(.02)
		expect(g.challenge=="","festival "+s)
		await process_frame
	for i in 3:
		g.save.step=16
		g.narrative()
		expect(g.options.size()==3,"shared ending")
		g.actions[i].call()
		expect(g.save.ending==g.D.endings[i],"ending")
	print("Activity failures: ",failures)
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit(min(failures,1))

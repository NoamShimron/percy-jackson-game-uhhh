extends "res://scripts/games.gd"
var ready_to_play=false
var initial={}
func _ready():
	initial=save.duplicate(true)
	world=preload("res://scripts/world.gd").new()
	add_child(world)
	world.build()
	audio=preload("res://scripts/audio.gd").new()
	add_child(audio)
	add_child(cam)
	hero=Art.figure(self,Color("29668b"),Color("bc7354"))
	Art.equip(hero,0)
	hero.position=world.place(world.center(1)+Z*10)
	create_people()
	hud=preload("res://scripts/hud.gd").new()
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.game=self
	preferences(true)
	main_menu()
func main_menu():
	menu("title","Ichor","The Forgotten Oath")
	if FileAccess.file_exists(checkpoint): option("Continue",load_run)
	option("New journey",creation)
	option("How to play",guidebook)
	option("Settings",settings)
	option("Quit",get_tree().quit)
func load_run():
	restore()
	if page: return
	ready_to_play=true
func creation():
	if FileAccess.file_exists(checkpoint):
		menu("replace","New journey","Starting a new journey will replace your saved chronicle.")
		option("Keep current save",main_menu)
		option("Start over",choose_destiny)
		return
	choose_destiny()
func choose_destiny():
	menu("creation","A name in the water","Seventeen years old. Sole survivor of the Selene crash.\nChoose how your divine parent will be revealed.")
	option("Hidden   /   shaped by play",begin.bind(-1))
	option("Random   /   cast lots",begin.bind(-2))
	for i in 8: option(D.gods[i],begin.bind(i))
func begin(i):
	save=initial.duplicate(true)
	save.seed_id=randi()%8 if i==-2 else i
	save.prophecy=["When the empty seat is filled, a god will stand.","A name carried by many weighs less than a coin.","What the tide gives back, the book will take."][randi()%3]
	hero.position=world.place(Z*16)
	yaw=0
	intro=6.
	ready_to_play=true
	resume()
	write()
	say("PORT SELENE    /    00:17\nThe last bus went through the rail. You wake up breathing.",6)
func pause_menu():
	menu("pause","The archive",D.chapters[row()[0]]+"    •    "+str(save.gold)+" obols")
	for entry in [["Journal",journal],["World map",atlas],["Equipment",gear],["Mastery",skills],["Relationships",relationships],["Mythology",codex],["Settings",settings],["How to play",guidebook],["Save game",manual_save],["Return",resume],["Quit",get_tree().quit]]:
		option(entry[0],entry[1])
func manual_save():
	write()
	resume()
	say("Chronicle saved")
func journal():
	var copy=row()[3]+"   /   "+D.regions[row()[1]]+"\n"+save.prophecy
	if save.step==16: copy+="\nA shared oath needs four acts of mercy and trust from two people."
	if save.step==9: copy+="\nTake the east causeway from camp, then head north to the lake."
	if save.ending: copy+="\n"+save.ending
	menu("journal","Journal",copy)
	for k in save.quests:
		var q=int(k)
		var state=save.quests[k]
		if state==1: option(D.quests[q][0]+"   /   "+D.regions[D.quests[q][1]],track.bind(q))
		else: option("Done   "+D.quests[q][0],record.bind(q,state))
	option("Back",pause_menu)
func record(q,s):
	menu("record",D.quests[q][0],D.quests[q][s+3])
	option("Journal",journal)
func atlas():
	menu("map","The straits","Travel to a discovered island outside combat.")
	for i in save.visited: option(D.regions[i],travel.bind(i))
	option("Back",pause_menu)
func travel(i):
	if challenge or (nearest(hero.position,15) and save.equip!=3):
		body="Finish the encounter or trial first."
		return
	if save.equip==3: save.gold=max(0,save.gold-2)
	hero.position=world.place(world.center(i)+Z*8)
	locked=null
	yaw=0
	resume()
func gear():
	menu("gear","Armory",arms[save.weapon]+"    /    "+(D.relics[save.equip] if save.equip>=0 else "No relic equipped"))
	for i in arms.size(): option(("Equipped   " if i==save.weapon else "     ")+arms[i],equip.bind(i))
	for i in 4:
		if save.items.has(i): option(D.relics[i].split(" •")[0],relic.bind(i))
	option("Back",pause_menu)
func equip(i):
	save.weapon=i
	Art.equip(hero,i)
	gear()
func relic(i):
	save.equip=-1 if save.equip==i else i
	gear()
func skills():
	var copy="Hubris  "+str(save.hubris)+"     /     "+("Oath broken" if save.oath<0 else "Bound" if save.oath else "Unbound")
	for i in 9: copy+="\n"+D.mastery[i]+"    "+str(save.skill[i])
	if save.parent>=0: copy+="\n"+boons[save.parent]
	copy+="\nSecret art   /   "+("awakened" if advanced() else "Control 4 • Environment 4 • ancestral seal")
	menu("info",D.gods[lineage()] if save.parent>=0 else "Unclaimed",copy)
	option("Back",pause_menu)
func relationships():
	menu("people","The sanctuary","Speak to the camp circle to earn trust and recruit allies.")
	for i in folk.size(): option(D.people[i][0]+"   /   "+D.people[i][1]+"   •   "+str(bond(i)),profile.bind(i))
	option("Back",pause_menu)
func profile(i):
	menu("profile",D.people[i][0],D.people[i][2])
	option("Back",relationships)
func codex():
	var copy=""
	for i in 8: copy+=D.gods[i]+"   "+str(save.favor[i])+"      "
	for i in save.visited: copy+="\n"+D.lore[i]
	menu("info","Favor & fragments",copy)
	option("Back",pause_menu)
func settings():
	menu("settings","Settings","Changes apply immediately.")
	option("Shadows   /   "+("On" if quality else "Off"),toggle.bind(0))
	option("Volume   /   "+str(volume)+"%",toggle.bind(1))
	option("Camera motion   /   "+("On" if motion else "Reduced"),toggle.bind(2))
	option("Fullscreen   /   "+("Off" if DisplayServer.window_get_mode()==0 else "On"),toggle.bind(3))
	option("Back",pause_menu if ready_to_play else main_menu)
func toggle(i):
	match i:
		0:
			quality=1-quality
			world.sun.shadow_enabled=bool(quality)
			get_viewport().msaa_3d=quality
		1:
			volume=(volume+10)%110
			AudioServer.set_bus_volume_db(0,linear_to_db(volume*.01))
		2: motion=not motion
		3: DisplayServer.window_set_mode(3 if DisplayServer.window_get_mode()==0 else 0)
	settings()
	cursor=i
	preferences()
func _input(e):
	if not hud: return
	if e is InputEventMouseMotion:
		if page:
			var index=hud.pick(e.position)
			if index>=0: cursor=index
		else:
			yaw-=e.relative.x*.003
			pitch+=e.relative.y*.003
	if e is InputEventKey and e.pressed and not e.echo: pressed[e.keycode]=true
	if e is InputEventJoypadButton and e.pressed: pressed[-e.button_index-1]=true
	if page and e is InputEventMouseButton and e.pressed and e.button_index==1:
		var i=hud.pick(e.position)
		if i>=0:
			cursor=i
			pressed[KEY_ENTER]=true
func menus():
	if tap(KEY_ESCAPE,1) or tap(KEY_TAB,6):
		if page in ["story","ending","title"]: return
		if not ready_to_play: main_menu()
		else: resume()
	elif tap(KEY_ENTER,0) or tap(KEY_SPACE):
		audio.play(660,.16)
		actions[cursor].call()
	else:
		var d=int(tap(KEY_DOWN,12) or tap(KEY_S))-int(tap(KEY_UP,11) or tap(KEY_W))
		if d:
			cursor=posmod(cursor+d,options.size())
			audio.play(480,.09)
func _physics_process(dt):
	hud.queue_redraw()
	if page:
		if not ready_to_play:
			clock+=dt
			cam.position=world.center(1)+Vector3(7*sin(clock*.12),4.4,16)
			cam.look_at(world.center(1)+U*3-Z*6)
			world.update(hero.position,clock,0)
		elif page in ["talk","story"] and motion:
			cam.position=cam.position.lerp(hero.position-facing*3+X*.8+U*1.65,dt*2)
			cam.look_at(hero.position+U*1.3)
		audio.music(dt,region,0)
		menus()
		pressed.clear()
		return
	if tap(KEY_ESCAPE,6) or tap(KEY_TAB): pause_menu()
	elif tap(KEY_J): journal()
	elif tap(KEY_M): atlas()
	elif tap(KEY_I): gear()
	if page:
		pressed.clear()
		return
	if freeze>0:
		freeze-=dt
		return
	clock+=dt
	intro=max(0,intro-dt)
	if not motion: shake=0
	rush=challenge=="Wind race"
	player_tick(dt)
	if intro and motion: cam.position+=U*intro*.6+cam.basis.z*intro
	var p=hero.position
	region=world.zone(p)
	if last_region!=region:
		last_region=region
		if save.friend_id>=0 and not encounter and not intro: say(D.people[save.friend_id][0]+"   /   "+D.lore[region])
	if not save.visited.has(region):
		save.visited.append(region)
		save.votes[region%8]+=3
		if not encounter: say(D.regions[region]+"\n"+D.lore[region])
		if region>1 and region!=row()[1]: spawn(p-Z*11,-1,region%3)
	weather=int(clock/75)%3 if not save.marks.has("boss0") or region!=2 else 0
	world.update(p,clock,weather)
	if save.marks.has("boss3"):
		for gate in world.gates: gate.visible=false
	if region==6 and not save.marks.has("boss2") and abs(abs(p.x-58)-5)<.8 and abs(p.z+174)<11 and p.y<1.85: hurt(6)
	guide.visible=save.step<D.story.size() and not encounter
	guide.position=objective()+U*.25*sin(clock*2)
	guide.rotation.y=clock
	for i in 10:
		treasures[i].visible=not save.marks.has("chest"+str(i))
		seals[i].get_child(1).rotation.y=clock
	event_timer-=dt
	if event_timer<=0 and not encounter and not challenge:
		event_timer=randf_range(32,62)
		if region!=1 or save.ending:
			spawn(p+X*11,-1,randi()%3,"secret" if save.hubris>=40 else "wild")
	if save.equip==2:
		mana=min(100,mana+dt*6)
		stamina=max(0,stamina-dt*8)
	if save.parent<0 and int(clock*2)%17==0 and int((clock-dt)*2)%17!=0: Art.burst(self,p+U,Color(D.colors[lineage()]),.72,7)
	magic_tick(dt)
	enemies(dt)
	life(dt)
	games_tick(dt)
	if not page: prompt()
	audio.music(dt,region,2 if encounter else 1 if nearest(p,14) else 0)
	if hp<=0:
		cleanup()
		for f in foes.duplicate(): remove_foe(f)
		hero.position=world.place(world.center(region)+Z*14)
		hp=120
		mana=100
		encounter=false
		challenge=""
		save.gold=max(0,save.gold-2)
		say("The river returns you • two obols lost")
	pressed.clear()

func guidebook():
	menu("help","Wayfarer's notes","WASD / left stick   Move      Mouse / right stick   Look\nShift / L3   Sprint      Space / A   Jump or climb      C   Dive\nCtrl / B   Dodge      Q / R3   Lock      E / X   Interact\nLMB / RT   Attack      Hold R / Y then release   Charge\nRMB / LT   Guard just before impact to deflect\n1–4 / D-pad up, right, down, left   Invoke\n5 / LB   Burst      6 / Back   Ultimate\n\nGold marks the oath. Cyan tracks a petition. Read the eastern\nseals and search the western shores for relics. Talk to the\ncamp circle for trials. Gather at the fire for team games.\n\nAlternate powers within three seconds to weave them together.\nBreaking posture opens an enemy to heavier damage.")
	option("Back",pause_menu if ready_to_play else main_menu)
func divine_task():
	var i=save.parent
	menu("talk",D.gods[i]+"   /   "+D.names[i][5],"ORSA    Your blood is an invitation. Find the obelisk east of "+D.regions[i]+" and let the seal hear your voice. Practice control and shape the weather until both disciplines reach four. Then return to me.\n\n"+D.claims[i])
	if advanced() and not save.marks.has("blessing"):
		option("Claim the ancestral blessing",bless)
	option("Leave",resume)
func bless():
	save.marks.append("blessing")
	save.favor[save.parent]+=4
	save.gold+=12
	train(5,9)
	write()
	resume()
	say(D.gods[save.parent]+" answers • efficiency tempered",4)
func preferences(load_file=false):
	var cfg=ConfigFile.new()
	if load_file:
		if cfg.load("user://preferences.cfg")==OK:
			quality=cfg.get_value("play","quality",quality)
			volume=cfg.get_value("play","volume",volume)
			motion=cfg.get_value("play","motion",motion)
		world.sun.shadow_enabled=bool(quality)
		get_viewport().msaa_3d=quality
		AudioServer.set_bus_volume_db(0,linear_to_db(volume*.01))
	else:
		cfg.set_value("play","quality",quality)
		cfg.set_value("play","volume",volume)
		cfg.set_value("play","motion",motion)
		cfg.save("user://preferences.cfg")


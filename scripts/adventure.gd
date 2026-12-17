extends "res://scripts/encounters.gd"
const Z=Vector3.BACK
const X=Vector3.RIGHT
var page="title"
var title=""
var body=""
var last_region=-1
var options=[]
var actions=[]
var cursor=0
var hud
var folk=[]
var guide
var encounter=false
var checkpoint="user://oath.json"
var challenge=""
var deadline=0.
var score=0
var ally_timer=0.
var event_timer=32.
var quality=1
var volume=70
var motion=true
var intro=0.
var nearby=""
var interact:Callable
var seals=[]
var treasures=[]
var route=[]
func row():
	return D.story[save.step] if save.step<D.story.size() else [5,1,-1,"The watch continues • revisit the sanctuary"]
func objective():
	return world.place(world.center(row()[1])+Z*2)
func menu(key,heading,copy=""):
	page=key
	title=heading
	body=copy
	options=[]
	actions=[]
	cursor=0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
func option(label,cb):
	options.append(label)
	actions.append(cb)
func resume():
	page=""
	pressed.clear()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func write():
	save.revision=1
	save.pos=[hero.position.x,hero.position.z]
	save.time=clock
	var file=FileAccess.open(checkpoint,FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(save))
func integers(value):
	if value is float and value==floor(value): return int(value)
	if value is Array:
		for i in value.size(): value[i]=integers(value[i])
	if value is Dictionary:
		for key in value: value[key]=integers(value[key])
	return value
func restore():
	var data=JSON.parse_string(FileAccess.get_file_as_string(checkpoint))
	if not data is Dictionary or not data.has("pos") or not data.has("step"): return
	save=integers(data)
	clock=save.time
	hero.position=world.place(X*save.pos[0]+Z*save.pos[1])
	Art.equip(hero,save.weapon)
	resume()
func create_people():
	for i in D.people.size():
		var person=Art.figure(self,Color.from_hsv(i*.063,.73,.76),Color("e1a67a").darkened((i%5)*.12))
		person.scale*=.87+(i%4)*.07
		folk.append(person)
		person.position=home(i)
	for i in 10:
		var p=world.place(world.center(i)+X*14+Z*2)
		var seal=Art.node(self,p)
		Art.part(seal,U*.55,Vector3(1,1.5,1),Art.INK,2)
		Art.part(seal,U*1.6,Vector3.ONE*.63,Color(D.colors[i%8]),5,true)
		seals.append(seal)
		var chest=Art.node(self,world.place(world.center(i)-X*16+Z*3))
		Art.part(chest,U*.39,Vector3(1.1,.78,.71),Color("853a23"))
		for j in [-1,1]: Art.part(chest,U*.39+X*j*.34,Vector3(.1,.81,.75),Art.GOLD)
		treasures.append(chest)
	guide=Art.node(self)
	Art.part(guide,U*2.7,Vector3.ONE*.69,Art.GOLD,5,true).rotation.x=PI
	Art.part(guide,U*2.7,Vector3.ONE*1.09,Art.GOLD,6,true).rotation.x=PI/2
func home(i):
	var angle=i*TAU/15.+clock*.001
	var r=8+sin(clock*.02+i)*1.35
	return world.place(world.center(1)+Vector3(cos(angle)*r,0,sin(angle)*r))
func life(dt):
	ally_timer-=dt
	for i in folk.size():
		var a=folk[i]
		a.visible=region==1 or i==save.friend_id
		if not a.visible: continue
		var dest=home(i)
		if i==save.friend_id:
			dest=world.place(hero.position-facing*2+X*1.6)
			if dest.distance_to(a.position)>22: a.position=dest
			if ally_timer<=0:
				ally_timer=3.
				var target=nearest(a.position,15)
				if target:
					Art.beam(self,a.position+U,target.body.position+U,Color("65fcff"),.08)
					hit(target,10+i%4*3,1)
					if i%3==0: hp=min(120,hp+4)
					if i%3==1: target.slow=2.
					if i%3==2: mana=min(100,mana+5)
		var v=dest-a.position
		a.position=a.position.move_toward(dest,dt*6)
		if v.length()<.14: v=hero.position-a.position
		a.rotation.y=atan2(-v.x,-v.z)
		Art.animate(a,clock,6 if a.position.distance_to(dest)>.25 else 0)
func bond(i):
	return save.bonds.get(str(i),0)
func meet(i):
	var who=D.people[i]
	var copy=who[2]
	if save.parent>=0: copy+="\nEven here, I can sense "+D.gods[save.parent]+" in you."
	if bond(i): copy+="\nI remember what you did for us."
	if i==1 and save.marks.has("exile"): copy="You sent me away. I'm here for the others."
	menu("talk",who[0]+"   /   "+who[1],copy)
	if not challenge and not encounter and i<3:
		option("Train together",training)
		if not save.marks.has("lesson"+str(i)): option("Study the old ways",lesson.bind(i))
	elif i<3: pass
	elif not save.quests.has(str(i-3)): option("Hear the petition • "+D.quests[i-3][0],petition.bind(i-3))
	elif save.quests[str(i-3)]==1: option("Track petition",track.bind(i-3))
	else: body+="\n"+D.quests[i-3][save.quests[str(i-3)]+3]
	if bond(i)>0: option("Part ways" if save.friend_id==i else "Travel together",recruit.bind(i))
	if i in [7,10]: option("Temper a discipline • 6 obols",trade)
	if i==2 and save.parent>=0: option("Ancestral trial",Callable(self,"divine_task"))
	if i==2 and not save.oath: option("Swear to take no wound • +20% impact",oath)
	option("Leave",resume)
func lesson(i):
	save.bonds[str(i)]=1
	save.marks.append("lesson"+str(i))
	train([3,7,2][i],3)
	resume()
	say(["Measure the distance by the sound of the sea.","Run before your shadow catches up.","A steady hand can bend a river."][i])
func trade():
	if save.gold>=6:
		save.gold-=6
		train(save.skill.find(save.skill.min()),5)
		save.bonds["7"]=1
		write()
		say("The weakest strand is reforged")
	else: say("Six obols required")
	resume()
func oath():
	save.oath=1
	write()
	resume()
func recruit(i):
	save.friend_id=-1 if save.friend_id==i else i
	resume()
func petition(q):
	menu("talk",D.quests[q][0],D.people[q+3][2]+"\nTravel to "+D.regions[D.quests[q][1]]+" and find the blue memory to the east.")
	option("Take the case",track.bind(q))
	option("Later",resume)
func track(q):
	save.quests[str(q)]=1
	save.mentor=q
	resume()
func side_pos():
	return world.place(world.center(D.quests[save.mentor][1])+X*6+Z*4)
func investigate():
	var q=D.quests[save.mentor]
	match q[2]:
		"fight":
			if not tagged("case"): spawn(side_pos()+X*3,-1,2,"case")
			say("Defeat the keeper of the memory")
		"seal":
			if not save.marks.has("seal"+str(region)):
				say("Awaken the eastern obelisk first")
			else: verdict()
		"air":
			if hero.position.y-world.height(hero.position)>.45: verdict()
			else: say("Jump, then touch the memory in midair")
		"focus": start_trial("Stillness")
		"run": start_trial("Race")
		_: verdict()
func verdict():
	var q=D.quests[save.mentor]
	menu("talk",q[0],D.lore[q[1]]+"\n"+D.people[save.mentor+3][2])
	for i in 2: option(q[3+i],resolve.bind(i))
func resolve(i):
	var q=save.mentor
	save.quests[str(q)]=2+i
	save.bonds[str(q+3)]=2
	save.favor[(q+i)%8]+=2
	save.favor[(q+1-i)%8]-=1
	save.votes[(q+i)%8]+=5
	save.mercy+=1-i
	save.gold+=6
	save.mentor=-1
	resume()
	write()
	say(D.quests[q][5+i],5)
func narrative():
	var r=row()
	if r[2]>=0 or r[2]==-3:
		if encounter: return
		encounter=true
		if r[2]==-3:
			say("The doors are open • defend Asterion!")
			for i in 8: spawn(objective()+X.rotated(U,i*PI/4)*10,-1,i%3,"main")
		else: spawn(objective()-Z*5,r[2],0,"main")
		return
	if r[2]==-2:
		save.parent=lineage()
		Art.burst(self,hero.position,Color(D.colors[save.parent]),6,72)
		Art.beam(self,hero.position,hero.position+U*32,Color(D.colors[save.parent]),2.)
	menu("story",D.chapters[r[0]],r[4])
	if r[2]==-2:
		title="Child of "+D.gods[save.parent]
		body+="\n"+D.claims[save.parent]
	if save.step==0: body+="\n"+save.prophecy
	for i in 2: option(r[5+i],choice.bind(i))
	if r[2]==-4 and save.mercy>=4 and save.bonds.size()>=2: option("Pass the stylus around.",choice.bind(2))
func choice(i):
	if row()[2]==-4:
		save.ending=D.endings[i]
		advance()
		menu("ending",save.ending,D.epilogues[i]+"\n\n"+save.prophecy)
		option("Return to the islands",resume)
		return
	save.mercy+=1-i
	save.votes[(save.step+4*i)%8]+=6
	save.favor[(save.step+i)%8]+=1
	if save.step==0: save.bonds["0"]=1
	if save.step==8:
		if i: save.marks.append("exile")
		else: save.bonds["1"]=2
	if save.step==6:
		save.favor[save.parent]+=3 if not i else -1
		save.items.append(save.parent%4)
	resume()
	advance()
func advance():
	for a in hazards: a.ring.queue_free()
	hazards.clear()
	encounter=false
	save.step+=1
	hp=120
	mana=100
	write()
	say(row()[3],4)
func tagged(tag):
	for f in foes:
		if f.tag==tag: return true
	return false
func defeated(f):
	train(0)
	if f.tag=="wild" and save.parent>=0: save.favor[save.parent]+=1
	if f.tag=="main" and not tagged("main"):
		if f.id>=0:
			save.marks.append("boss"+str(f.id))
			save.gold+=10
			if not save.items.has(f.id%4): save.items.append(f.id%4)
		advance()
	elif f.tag=="case" and save.mentor>=0: verdict()
	elif f.tag=="trial" or f.tag=="target": score+=1
	elif f.tag=="secret":
		save.items.append(region%4)
		save.hubris=0
func training():
	menu("train","Games of Asterion","Each discipline grows through use. Trials can be repeated.")
	for s in ["Moving marks","Sparring","Stillness","Race","Endurance","Tournament"]: option(s,start_trial.bind(s))
	option("Leave",resume)
func start_trial(s):
	if challenge or encounter:
		resume()
		return
	resume()
	challenge=s
	deadline=clock+32.
	score=0
	var p=hero.position
	match s:
		"Moving marks":
			for i in 3: spawn(p-Z*(6+i*3),-1,0,"target")
			say("Destroy three moving targets • use a bow or cast")
		"Sparring","Tournament","Endurance":
			for i in (1 if s=="Sparring" else 4): spawn(p+X.rotated(U,i*1.57)*7,-1,i%3,"trial")
		"Stillness":
			deadline=clock+6
			say("Stay still for six seconds")
		"Race":
			deadline=clock+14
			route=[world.place(p+Z*12),world.place(p+X*10),world.place(p-Z*13),p]
			say("Sprint through four gold rings before the bell")
func trial_tick():
	if not challenge: return
	var done=false
	match challenge:
		"Stillness":
			if speed.length()>.2:
				challenge=""
				say("Concentration lost")
				return
			done=clock>=deadline
		"Race":
			if hero.position.distance_to(route.front())<2: route.pop_front()
			done=route.is_empty()
		"Moving marks","Precision": done=score>=3
		_: done=not tagged("trial")
	if done:
		var typ=challenge
		train({"Stillness":4,"Race":7,"Precision":1,"Ward fires":6,"Moving marks":1,"Sparring":0,"Tournament":2,"Endurance":5}[typ],6)
		save.gold+=4
		say("Trial won • four obols")
		challenge=""
		if save.mentor>=0 and ((save.mentor==7 and typ=="Stillness") or (save.mentor==10 and typ=="Race")) and hero.position.distance_to(side_pos())<5: verdict()
	elif clock>deadline:
		challenge=""
		say("The bell sounds • trial lost")
		for f in foes.duplicate():
			if f.tag in ["trial","target"]: remove_foe(f)
func remove_foe(f):
	if locked==f: locked=null
	f.body.queue_free()
	foes.erase(f)
func seal():
	resume()
	var k="seal"+str(region)
	if save.marks.has(k): return
	if mana<20:
		say("Gather 20 energy")
		return
	mana-=20
	save.marks.append(k)
	save.votes[region%8]+=4
	save.favor[region%8]+=1
	train(8,4)
	train(2,2)
	Art.burst(self,hero.position,Color(D.colors[region%8]),3,27)
	say(D.lore[region],5)
	if region in [4,8] or save.hubris>45: spawn(hero.position-X*4,-1,2,"secret")
func loot():
	save.marks.append("chest"+str(region))
	save.gold+=5
	save.votes[7]+=3
	save.items.append(region%4)
	say(D.relics[region%4])
func prompt():
	var p=hero.position
	nearby=""
	if save.step<D.story.size() and p.distance_to(objective())<3.4 and not encounter and not challenge:
		nearby=row()[3]
		interact=narrative
	elif not challenge and save.mentor>=0 and p.distance_to(side_pos())<2.9:
		nearby=D.quests[save.mentor][0]
		interact=investigate
	elif p.distance_to(seals[region].position)<3 and not save.marks.has("seal"+str(region)):
		nearby="Channel into the obelisk"
		interact=Callable(self,"glyph_game")
	elif p.distance_to(treasures[region].position)<3 and treasures[region].visible:
		nearby="Open reliquary"
		interact=loot
	elif region==1:
		if p.distance_to(world.place(world.center(1)))<2.7 and not challenge:
			nearby="Gather by the fire"
			interact=Callable(self,"camp")
		var best=2.9
		for i in folk.size():
			var d=p.distance_to(folk[i].position)
			if d<best:
				best=d
				nearby=D.people[i][0]
				interact=meet.bind(i)
	if nearby and tap(KEY_E,2): interact.call()

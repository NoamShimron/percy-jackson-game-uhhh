extends "res://scripts/adventure.gd"
var teams=[]
var standards=[]
var flag_owner=[-1,-1]
var tally=[0,0]
var pattern=[]
var solved=0
var rival
var lap=[]
func festival():
	menu("train","Festival of the torch","Face the violet team or ride the wind against Xanthe. No entry fee.")
	option("Capture the flag",launch_games.bind("Flags"))
	option("Race the wind",launch_games.bind("Wind race"))
	option("Precision • three clean shots",launch_games.bind("Precision"))
	option("Light the ward fires",launch_games.bind("Ward fires"))
	option("Leave",resume)
func launch_games(s):
	if challenge or encounter:
		resume()
		say("Finish the current trial first")
		return
	resume()
	var o=world.center(1)
	hero.position=world.place(o+Z*10)
	challenge=s
	deadline=clock+50.
	score=0
	tally=[0,0]
	flag_owner=[-1,-1]
	match s:
		"Flags":
			teams=[hero]
			for i in 3:
				var a=Art.figure(self,Color("299bfa") if not i else Color("be3bd4"),Color("c58957"))
				a.position=world.place(o+Z*(9 if not i else -9)+X*(i*3-4))
				teams.append(a)
			for team in 2:
				var a=Art.node(self,base(team))
				Art.part(a,U*1.64,Vector3(.09,3.4,.09),Art.GOLD)
				Art.part(a,U*2.97+X*.66,Vector3(1.35,.75,.1),Color("2b9edf") if not team else Color("b542e4"),0,true)
				standards.append(a)
			say("Steal violet • return to blue. Tag carriers by touching them. First to two.",5)
		"Wind race":
			rival=Art.figure(self,Color.ORANGE,Color("754030"))
			rival.position=hero.position+X
			for v in [X*14+Z*6,X*17-Z*4,-Z*9,-X*17-Z*4,-X*14+Z*6,Z*10]:
				route.append(world.place(o+v))
			lap=route.duplicate()
			say("Hermes lends you speed • pass six gold gates before Xanthe")
		"Precision":
			for i in 3: spawn(world.place(o+X*(i-1)*4-Z*3),-1,0,"target").hp=1
			say("Three targets in twelve seconds • bow or divine aim")
			deadline=clock+12.
		"Ward fires":
			for i in 6: spawn(o+X.rotated(U,i*TAU/6)*15,-1,i%3,"trial")
			say("Protect the circle • clear six intruders")
func base(team):
	return world.place(world.center(1)+Z*(11 if not team else -11))
func cleanup():
	for a in teams:
		if a!=hero: a.queue_free()
	for a in standards: a.queue_free()
	if is_instance_valid(rival): rival.queue_free()
	standards.clear()
	teams.clear()
	lap.clear()
	route.clear()
func finish_match(won):
	cleanup()
	challenge=""
	if won:
		train(7,5)
		save.gold+=8
		save.favor[6]+=2
		say("The blue wreath • eight obols")
	else: say("The violet team takes the wreath")
func games_tick(dt):
	if challenge=="Flags":
		if clock>=deadline:
			finish_match(tally[0]>tally[1])
			return
		for i in 4:
			var a=teams[i]
			var side=int(i>=2)
			var enemy=1-side
			if i:
				var dest=standards[enemy].position
				if flag_owner[enemy]==i: dest=base(side)
				elif flag_owner[side]>=0: dest=teams[flag_owner[side]].position
				elif i==3: dest=base(side)+Z*4
				if a.position.distance_to(dest)>.18:
					var v=a.position.direction_to(dest)
					a.position=world.place(a.position+v*dt*(5.2 if i==1 else 5.8))
					a.rotation.y=atan2(-v.x,-v.z)
					Art.animate(a,clock,6)
			if flag_owner[side]>=0 and a.position.distance_to(teams[flag_owner[side]].position)<1.28:
				teams[flag_owner[side]].position=base(enemy)
				flag_owner[side]=-1
				standards[side].position=base(side)
			if flag_owner[enemy]<0 and a.position.distance_to(base(enemy))<1.65:
				flag_owner[enemy]=i
				audio.play(610,.35)
			if flag_owner[enemy]==i:
				standards[enemy].position=a.position+U
				if a.position.distance_to(base(side))<2:
					tally[side]+=1
					flag_owner[enemy]=-1
					standards[enemy].position=base(enemy)
					say("Blue  "+str(tally[0])+"     /     Violet  "+str(tally[1]))
					if tally[side]>=2:
						finish_match(side==0)
						return
	elif challenge=="Wind race":
		var dir=rival.position.direction_to(lap.front())
		rival.rotation.y=atan2(-dir.x,-dir.z)
		rival.position=rival.position.move_toward(lap.front(),dt*7.4)
		Art.animate(rival,clock,8)
		if rival.position.distance_to(lap.front())<1: lap.pop_front()
		if hero.position.distance_to(route.front())<3: route.pop_front()
		if route.is_empty() or lap.is_empty(): finish_match(route.is_empty())
	else: trial_tick()
func glyph_game():
	solved=0
	pattern=[]
	for i in 3: pattern.append((region*2+i*i+int(i/2))%3)
	rune_menu()
func rune_menu():
	var labels=["Tide","Ember","Wind"]
	var copy="Echo the carving from right to left.\n"
	for i in range(2,-1,-1): copy+=labels[pattern[i]]+"   •   "
	copy+="\n"+str(solved)+" / 3"
	menu("rune","The eastern seal",copy)
	for i in 3: option(labels[i],choose_rune.bind(i))
	if save.parent==region%8 or save.skill[8]>=12: option("Reshape the seal directly",seal)
	option("Leave",resume)
func choose_rune(i):
	if pattern[solved]!=i:
		solved=0
		audio.play(95,.22)
		rune_menu()
		return
	solved+=1
	if solved>=3: seal()
	else: rune_menu()
func camp():
	menu("talk","Coals of Asterion","MIRA    Eleni used to call these the stars we could touch. Tell me one thing you want to keep when the world changes again.")
	option("My promise to the lost",fireside.bind(0))
	option("A place for the ones who came back",fireside.bind(1))
	option("Games of the torch",festival)
	option("Rest until the sky turns",rest)
	option("Leave",resume)
func fireside(i):
	if not save.marks.has("fire"):
		save.marks.append("fire")
		save.bonds[str(i)]=bond(i)+1
		save.votes[2+i]+=4
	resume()
	say(["Mira writes your words on the inside of her wrist.","Ion brings another chair to the fire."][i])
func rest():
	clock+=PI/.016
	hp=120
	mana=100
	resume()

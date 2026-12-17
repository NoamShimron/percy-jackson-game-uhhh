extends "res://scripts/powers.gd"
const bosses=["The Lernaean","Chimera","Talos of Etna","The Horned Architect","Judge of the Fare","Aporos • the Forgotten"]
const entrances=["Cut one name away and two are born.","Three throats speak in your mother's voice.","Bronze remembers every footstep.","In the dark, even a heartbeat is a bell.","Who paid the fare for your survival?","I was the god of what came after."]
var attack_gap=0.
func spawn(p,id=-1,kind=0,tag="wild"):
	var boss=id>=0
	var n=Art.figure(self,Color("822846") if not boss else Color(D.colors[id]).darkened(.52),Color("60405a"),kind)
	n.position=world.place(p)
	n.scale=Vector3.ONE*(2.05 if boss else 1.14)
	if boss:
		say(bosses[id]+"\n"+entrances[id],4)
		if id in [0,1]: Art.beast(n,id)
		for i in [-1,1]:
			var a=Art.node(n,Vector3(i*.4,1.38,.22))
			if id in [0,1]: continue
			elif id in [2,3]:
				Art.part(a,Vector3(i*.18,.42,0),Vector3(.37,1.1,.38),Art.GOLD,3).rotation.z=-i*.86
			else:
				Art.part(a,Vector3(i*.42,.3,.24),Vector3(.85,2.1,.22),Color("523467"),5).rotation.z=-i*.8
		Art.part(n,U*2.16,Vector3.ONE*1.52,Color(D.colors[id]),6,true)
	elif kind==1: Art.equip(n,5)
	var life=260+id*57 if boss else 135 if tag=="secret" else 57+kind*11
	var f={body=n,id=id,kind=kind,hp=life,total=life,poise=9 if boss else 4,posture=8 if boss else 3,phase=1,wait=1.,stun=0.,wind=0.,flash=0.,slow=0.,wet=0.,burn=0.,tag=tag,goal=p,ring=null,count=0,home=p}
	foes.append(f)
	return f
func enemies(dt):
	danger_tick(dt)
	attack_gap-=dt
	for f in foes.duplicate():
		var n=f.body
		var boss=f.id>=0
		var mark=decoy.position if is_instance_valid(decoy) and not boss else hero.position
		var v=mark-n.position
		var dist=v.length()
		n.visible=dist<53
		if f.tag=="target":
			n.position=world.place(f.home+Vector3.RIGHT*sin(clock*2)*5)
			continue
		if f.burn>0:
			f.burn-=dt
			f.hp-=dt*4
			if f.hp<=0:
				hit(f,1,0)
				continue
		f.flash-=dt
		f.stun-=dt
		f.slow-=dt
		f.wet-=dt
		n.rotation.z=.14 if f.flash>0 else 0.
		if f.wind<=0 and is_instance_valid(f.ring): f.ring.queue_free()
		if f.stun>0 or dist>36: continue
		if boss and f.hp<f.total*(.66 if f.phase==1 else .3) and f.phase<3:
			f.phase+=1
			Art.burst(self,n.position+U,Color.ORANGE,4,40)
			say(bosses[f.id]+"   •   Phase "+str(f.phase))
			match f.id:
				0:
					if f.burn<=0 and f.stun<=0: f.hp+=35
				1: n.position.y+=2
				2: spawn(n.position+Vector3.RIGHT*3,-1,1,"guard")
				3:
					for gate in world.gates: gate.position.z+=4
				4:
					if save.mercy<2: spawn(n.position+Vector3.LEFT*2,-1,2,"remorse")
					else: hp=min(120,hp+18)
				5:
					mana*=.4
					cd[(lineage()+f.phase)%6]=7
					weather=2
		if f.wind>0:
			f.wind-=dt
			f.ring.scale=Vector3.ONE*(f.radius*2)*(1.+.09*sin(clock*16))
			if f.wind<=0:
				f.ring.queue_free()
				var origin=n.position
				if f.id in [3,5] or f.kind==2: n.position=world.place(f.goal)
				Art.beam(self,origin+U,f.goal+U,Color("fe4936"),.21)
				Art.burst(self,f.goal,Color("ff6530"),f.radius*.65,15)
				audio.play(89,.36,.46,f.goal)
				if hero.position.distance_to(f.goal)<f.radius:
					hurt(17+f.phase*3 if boss else 11,f)
				f.wait=(1.75-f.phase*.28) if boss else 1.45
			continue
		f.wait-=dt
		n.rotation.y=atan2(-v.x,-v.z)
		var reach=18 if boss and f.count%2 or f.kind==1 else 8 if f.kind==2 else 3.5
		var dir=v.normalized()
		if dist<6 and f.kind==1 or f.hp<14 and not boss and f.wait>0: dir=-dir
		elif dist<reach: dir=Vector3.ZERO
		var pace=(3.5+f.phase*.63)*(.42 if f.slow>0 else 1.)
		var dest=n.position+dir*dt*pace
		if world.blocked(dest,.38): dest=n.position+dir.rotated(U,PI/2)*dt*pace
		n.position=world.place(dest)
		if f.id==1 and f.phase==2: n.position.y+=1.85
		if f.id in [0,1]: Art.gait(n,clock,dir.length())
		else: Art.animate(n,clock,dir.length()*5)
		if dist<=reach and f.wait<=0 and attack_gap<=0:
			attack_gap=.32
			f.count+=1
			if boss and f.count%2: signature(f)
			f.wind=(.95-f.phase*.095 if boss else .67)+(.4 if foresight>0 else 0.)
			f.radius=(2.5+.45*f.phase if boss else 1.95)
			f.goal=mark
			if f.id==2 or boss and f.count%3==0:
				f.goal=n.position
				f.radius=5.7
			f.ring=Art.part(n,f.goal-n.position,Vector3.ONE,Color.RED,6,true)
			f.ring.top_level=true
			f.ring.position=f.goal+U*.19
			Art.animate(n,clock,0,0,1)
			audio.play(472,.26,.22,n.position)

var hazards=[]
func warning(p,r,delay,tint,life=0.):
	var ring=Art.part(self,p+U*.24,Vector3.ONE*2*r,tint,6,true)
	hazards.append({ring=ring,delay=delay,life=life,tint=tint,r=r,active=false})
func danger_tick(dt):
	for a in hazards.duplicate():
		var p=a.ring.position
		a.delay-=dt
		if a.delay>0:
			a.ring.rotation.y+=dt
			a.ring.position.y=world.height(p)+.22+sin(a.delay*13)*.09
			continue
		if not a.active:
			Art.burst(self,p,a.tint,a.r,12)
			Art.beam(self,p,p+U*4,a.tint,.37)
			a.active=true
		if p.distance_to(hero.position)<a.r: hurt(12)
		a.life-=dt
		if a.life<=0:
			hazards.erase(a)
			a.ring.queue_free()
func signature(f):
	var p=f.body.position
	var target=hero.position
	match f.id:
		0:
			for j in [-1,1]:
				var a=target+Vector3.RIGHT*j*2
				warning(a,1.9,1.15+j*.31,Color.YELLOW_GREEN,1.1)
		1:
			for i in 3:
				warning(target+Vector3.BACK*(i-1)*3,2.1,.9+i*.3,Color.ORANGE_RED,1.55)
		2:
			for j in 8:
				var q=p+Vector3.RIGHT.rotated(U,j*PI/4)*6.
				warning(q,2.,1.+j*.09,Color.ORANGE)
		3:
			var direction=p.direction_to(target)
			for j in 5: warning(world.place(p+direction*(2+j*2)),1.53,.6+.08*j,Color.RED)
			for gate in world.gates:
				if gate.position.distance_to(f.goal)<5: gate.visible=false
		4:
			for i in range(clampi(5-save.mercy,1,5)):
				warning(target+Vector3.RIGHT.rotated(U,i*TAU/5)*1.7,2.2,1.15+i*.19,Color.MEDIUM_PURPLE)
		5:
			for j in 6:
				warning(world.place(target+Vector3.RIGHT.rotated(U,j*TAU/6)*3.8),2.,1.4+j*.09,Color(D.colors[lineage()]),.65)
			if save.oath<0: warning(target,2.,1.1,Color.RED,1.)


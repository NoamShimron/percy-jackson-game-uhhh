extends "res://scripts/combat.gd"
var last_spell=-1
var last_time=-10.
func rank_of(i):
	return sqrt(float(save.skill[i]))/4.
func train(i,n=1):
	save.skill[i]+=n
	if save.skill[i] in [4,16,36]: say(D.mastery[i]+" • new resonance")
func advanced():
	return save.marks.has("seal"+str(lineage())) and save.skill[2]>=4 and save.skill[8]>=4
func cast(i):
	var god=int(lineage())
	if save.parent<0 and i!=0:
		say("The other seals are silent. Find the Hours.")
		return
	var cost=([12,24,16,26,28,68][i]+min(8.,rank_of(0)*3))/(1.+rank_of(5)*.23)
	if cd[i]>0 or mana<cost: return
	mana-=cost
	var c=Color(D.colors[god])
	var p=hero.position
	var reach=16+rank_of(3)*5
	var radius=(3.7+rank_of(6)*1.25)*(1.8 if i==5 else 1.)
	var duration=3.+rank_of(4)*1.6
	var combo=clock-last_time<3. and last_spell!=i
	var empowered=god==0 and weather==2 or god==1 and weather or god==2 and cos(clock*.016)<0 or god==4 and cos(clock*.016)>0
	var power=(1.+rank_of(0)*.38)*(1.4 if empowered else 1.)*(1.4 if combo else 1.)*(1.15 if save.favor[god]>=3 else 1.)
	if save.parent<0: power*=.65
	var target=nearest(p,reach,-.05 if not locked else -2.)
	var point=target.body.position if target else p+facing*8
	last_time=clock
	last_spell=i
	recovery=.32/(1+rank_of(7))
	cd[i]=[.68,5.,3.,9.,6.,17.][i]/(1.+rank_of(7)*.26)
	save.hubris+=1 if i<5 else 10
	audio.play(230+god*46+i*32+int(rank_of(0)*4)*4,.48)
	Art.burst(self,p+U,c,1.+.25*rank_of(0),12+mini(20,save.skill[0]))
	train([1,4,5,2,6,0][i])
	if combo: train(7)
	if p.distance_to(point)>12: train(3)
	if weather or world.height(p)<0: train(8)
	if i==0:
		Art.beam(self,p+U,point+U,c,.145/(1.+rank_of(1)))
		if target:
			var amount=(23.+rank_of(1)*6)*power
			if god==4 and p.distance_to(point)>9: amount*=1.45
			if god==2: hp=min(120,hp+4)
			if god==3: target.stun=.55
			if god==1: target.wet=6.
			if god==5: stamina=min(100,stamina+18)
			if god==7: target.burn=3.
			hit(target,amount,2)
			var jumps=int(rank_of(2))+(1 if god in [0,6] else 0)
			for other in foes.duplicate():
				if jumps>0 and other!=target and other.body.position.distance_to(point)<radius*2:
					Art.beam(self,point+U,other.body.position+U,c,.068)
					hit(other,amount*.65,1)
					jumps-=1
	elif i==2:
		safe=.48+(.56 if god in [2,6] else 0.)
		if god in [2,6,3]:
			var dest=p+facing*(12 if god==6 else 7)
			if not world.blocked(dest,.4): hero.position=world.place(dest)
			if god==3: locked=nearest(hero.position,24)
		else:
			vy=[14,4,0,0,11,5,0,9][god]
			speed=facing*(29 if god in [5,1] else 17)
			roll=.36
		if god in [5,7] or combo: field(p,radius,duration*.6,10*power,god)
	elif i==3:
		safe=duration*(1.3 if god==3 else .72)
		if god==4: hp=min(120,hp+48)
		if god==5: stamina=100
		field(p,radius,duration,7*power,god,true)
	elif i==1:
		field(point,radius,duration,11*power,god)
	elif i in [4,5]:
		var origin=p if i==4 else point
		Art.beam(self,origin,origin+U*18,c,1.2)
		for f in foes.duplicate():
			if origin.distance_to(f.body.position)<=radius+2:
				if god==0 and f.wet>0: f.stun=3.
				if god in [1,5]: f.body.position=world.place(f.body.position+origin.direction_to(f.body.position)*3)
				hit(f,(75 if i==5 else 39)*power,5)
		if i==5 or advanced(): field(origin,radius,duration,16*power,god)
	resonance(god,i,p,point,radius,duration,power,combo)
	if advanced() and combo:
		field(p,radius,duration,14*power,god,true)
		say("Secret art • "+D.gods[god]+" walks beside you")
func field(p,r,duration,dmg,god,follow=false):
	var ring=Art.part(self,p+U*.25,Vector3.ONE*r*2,Color(D.colors[god]),6,true)
	fields.append(dict_field(ring,r,duration,dmg,god,follow))
func dict_field(ring,r,duration,dmg,god,follow):
	return {ring=ring,r=r,time=duration,dmg=dmg,god=god,follow=follow,tick=0.}
func magic_tick(dt):
	constructs(dt)
	for a in fields.duplicate():
		a.time-=dt
		a.tick-=dt
		if a.follow: a.ring.position=hero.position+U*.25
		if a.time<=0:
			a.ring.queue_free()
			fields.erase(a)
		elif a.tick<=0:
			a.tick=.55
			var p=a.ring.position
			Art.burst(self,p,Color(D.colors[a.god]),a.r*.7,10)
			for f in foes.duplicate():
				var v=p-f.body.position
				if v.length()>a.r*(2 if a.god==7 else 1): continue
				match int(a.god):
					1:
						f.body.position+=v*.24
						f.wet=5.
					2,6: f.slow=1.5
					3: f.posture-=1
					4: hp=min(120,hp+2)
					5: recovery=0
					7: Art.beam(self,p,f.body.position+U,Color.ORANGE,.08)
				hit(f,a.dmg*(1.5 if a.god==0 and f.wet>0 else 1.),1)
	if save.parent>=0:
		match int(save.parent):
			0: vy=max(vy,-7.)
			1:
				if weather: mana=min(100,mana+5*dt)
			2:
				if cos(clock*.016)<0: hp=min(120,hp+dt*2)
			3:
				if locked: mana=min(100,mana+dt*4)
			4:
				if cos(clock*.016)>0: hp=min(120,hp+dt*1.6)
			5:
				if hp<48: stamina=min(100,stamina+dt*12)
			6: cd[2]=max(0,cd[2]-dt)
			7:
				if region==6: hp=min(120,hp+dt*5)

# Secondary techniques are triggered by the element, spacing and sequence.
var prism=[]
var foresight=0.
var decoy=null
var decoy_time=0.
var boons=[
	"Slow fall • storm amplification • static blade",
	"Water stride • rain recovery • tide armor",
	"Lifedrain • night renewal • shade step",
	"Braced armor • focus recovery • perfect counter",
	"Solar renewal • daylight resonance • longshot",
	"Blood tempo • last stand • momentum",
	"Wind stride • quick relay • afterimage",
	"Core recovery • forge repair • salvage"]
func resonance(god,i,p,point,radius,duration,power,combo):
	var c=Color(D.colors[god])
	var effect=Vector3.ZERO
	match god:
		0:
			if i==2 or combo: charge_melee=4.
			if i in [1,5]:
				effect=point+U*5
				for j in 5:
					Art.beam(self,effect+Vector3(randf_range(-3,3),3,randf_range(-3,3)),point,c,.12)
			if i==4: vy=9
		1:
			if i==2: field(p,2.4,2.,7.,god,true)
			if i==5 or i==4:
				for f in foes:
					if f.body.position.distance_to(point)<11: f.wet=9.
				for j in 10:
					var v=Vector3.RIGHT.rotated(U,j*TAU/10)
					var crest=Art.part(self,point,Vector3(1.6,2.6,.8),c,3,true)
					var tw=crest.create_tween()
					tw.tween_property(crest,"position",point+v*radius-U,.6)
					tw.tween_callback(crest.queue_free)
		2:
			if i==1 or i==3:
				decoy_at(point if i==1 else p,c,duration)
			if i==5: hp=min(120,hp+foes.size()*5)
		3:
			foresight=duration
			if i in [1,4,5]:
				for j in 5:
					var tip=point+Vector3.RIGHT.rotated(U,yaw)*(j-2)
					Art.beam(self,tip,tip+U*3,c,.19)
				for f in foes:
					if point.distance_to(f.body.position)<radius: f.stun=1.3
		4:
			if i in [1,2,4]: hp=min(120,hp+12)
			if i==5: foresight=duration*2
		5:
			charge_melee=duration
			if i in [2,4]: field(p,2.,.7,19*power,god,true)
		6:
			if i in [1,2,3,5]: decoy_at(p,c,duration)
			if i==4:
				for f in foes:
					if p.distance_to(f.body.position)<radius+2: f.slow=duration
				cd[2]=0
		7:
			if i in [1,3,5]:
				var turret=Art.node(self,p if i==3 else point)
				Art.part(turret,U*1.1,Vector3(.72,2,.72),Art.INK,2)
				Art.part(turret,U*2.18,Vector3.ONE*.72,c,5,true)
				prism.append({node=turret,life=duration,tick=0.})
			if i==4:
				for f in foes:
					if p.distance_to(f.body.position)<8: f.burn=5.
	if save.skill[1]>=4 and i==0 and locked:
		Art.beam(self,p+U,point+U*1.5,c,.049)
		if foes.has(locked): hit(locked,8*power,1)
	if save.skill[6]>=4 and combo:
		for f in foes.duplicate():
			if f.body.position.distance_to(point)<radius: hit(f,9*power,1)
	if save.skill[8]>=4 and (weather or world.height(p)<0):
		mana=min(100,mana+4)
func decoy_at(p,c,duration):
	if is_instance_valid(decoy): decoy.queue_free()
	decoy=Art.figure(self,c,c.darkened(.25))
	decoy.position=p
	decoy_time=duration
func constructs(dt):
	charge_melee-=dt
	foresight-=dt
	decoy_time-=dt
	if decoy_time<=0 and is_instance_valid(decoy): decoy.queue_free()
	for a in prism.duplicate():
		a.life-=dt
		a.tick-=dt
		if a.life<0:
			a.node.queue_free()
			prism.erase(a)
		elif a.tick<=0:
			a.tick=.78
			var f=nearest(a.node.position,13)
			if f:
				Art.beam(self,a.node.position+U*2,f.body.position+U,Color.ORANGE,.12)
				hit(f,11,1)


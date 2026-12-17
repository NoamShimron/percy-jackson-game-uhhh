extends Node3D
const Art = preload("res://scripts/art.gd")
const D = preload("res://scripts/chronicle.gd")
const U = Vector3.UP
const arms = ["Xiphos","Ash spear","Yew bow","Twins","Aegis","Thyrsus","Labrys"]
# reach, recovery, impact, arc cosine
const stats = [[3,.36,16,-.2],[5,.52,22,.68],[26,.62,19,.93],[2.5,.21,10,.2],[3,.54,18,-.55],[18,.73,24,.8],[4,.84,39,-.6]]
var hero
var cam = Camera3D.new()
var yaw = 0.
var pitch = .29
var facing = Vector3.FORWARD
var speed = Vector3.ZERO
var vy = 0.
var hp = 120.
var stamina = 100.
var mana = 100.
var guard = 0.
var safe = 0.
var roll = 0.
var recovery = 0.
var charge_melee=0.
var chain = 0
var charge = 0.
var freeze = 0.
var shake = 0.
var locked
var foes = []
var cd = [0.,0.,0.,0.,0.,0.]
var fields = []
var rush=false
var clock = 0.
var weather = 0
var region = 0
var world
var audio
var pressed = {}
var save = {step=0,parent=-1,seed_id=-1,votes=[0,0,0,0,0,0,0,0],skill=[0,0,0,0,0,0,0,0,0],favor=[0,0,0,0,0,0,0,0],weapon=0,visited=[0],items=[],equip=-1,bonds={},quests={},gold=0,hubris=0,oath=0,mercy=0,friend_id=-1,ending="",mentor=-1,marks=[],prophecy="",tone=0}
var note = ""
var notice = 0.
func say(s,t=3.):
	note=s
	notice=t
func lineage():
	if save.parent>=0: return int(save.parent)
	return int(save.seed_id) if save.seed_id>=0 else save.votes.find(save.votes.max())
func axis(i):
	return Input.get_joy_axis(0,i)
func down(k,b):
	return Input.is_key_pressed(k) or Input.is_joy_button_pressed(0,b)
func tap(k,b=-1):
	return pressed.has(k) or (b>=0 and pressed.has(-b-1))
func nearest(p,max_d,aim=-2.):
	var best
	for f in foes:
		var v=f.body.position-p
		if v.length()<max_d and facing.dot(v.normalized())>=aim:
			best=f
			max_d=v.length()
	return best
func camera_tick(dt):
	var stick=Vector2(axis(2),axis(3))
	if stick.length()>.17:
		yaw-=stick.x*dt*2.7
		pitch+=stick.y*dt*1.7
	if locked:
		var v=locked.body.position-hero.position
		if v.length()>34:
			locked=null
		else:
			yaw=lerp_angle(yaw,atan2(-v.x,-v.z),dt*10)
	pitch=clamp(pitch,-.12,1.12)
	cam.rotation=Vector3(-pitch,yaw,0)
	var focus=hero.position+U*1.55
	var length=6.2
	for i in range(2,13):
		var p=focus+cam.basis.z*i*.51
		if world.blocked(p,.12) or p.y<world.height(p)+.24:
			length=(i-1)*.51
			break
	cam.position=focus+cam.basis.z*length+U*shake*sin(clock*197)
	shake=move_toward(shake,0,dt)
func player_tick(dt):
	for i in 6: cd[i]=max(0,cd[i]-dt)
	safe-=dt
	recovery-=dt
	roll-=dt
	notice-=dt
	if tap(KEY_Q,8): locked=null if locked else nearest(hero.position,28)
	camera_tick(dt)
	var move=Input.get_vector("ui_left","ui_right","ui_up","ui_down")+Vector2(axis(0),axis(1))+Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	var dir=Vector3(move.x,0,move.y).rotated(U,yaw).limit_length()
	if dir.length()<.18: dir=Vector3.ZERO
	var ground=world.height(hero.position)
	var air=hero.position.y>ground+.04
	var wet=ground<-.5
	var run=down(KEY_SHIFT,7) and stamina>2 and dir.length()>.1
	guard=guard+dt if (Input.is_mouse_button_pressed(2) or axis(4)>.4) and stamina>0 and roll<=0 else 0.
	if tap(KEY_CTRL,1) and (stamina>=18 or save.equip==1):
		roll=.27
		safe=.39
		stamina-=0 if save.equip==1 else 18
		save.votes[6]+=1
		speed=(dir.normalized() if dir.length() else facing)*17
		audio.play(180,.16)
	if roll<=0:
		speed=speed.move_toward(dir*(15. if rush else 9.8 if run else 6.)*(.45 if guard else 1.)*(1.25 if save.parent==6 else 1.)*(.6 if wet and save.parent!=1 else 1.),dt*50)
		if locked: facing=hero.position.direction_to(locked.body.position)
		elif dir.length(): facing=dir.normalized()
	if tap(KEY_SPACE,0) and (not air or wet):
		vy=8.
		save.votes[0]+=1
	vy-=dt*21
	var p=hero.position+speed*dt
	if world.blocked(p,.36):
		if down(KEY_SPACE,0) and stamina>1:
			vy=4
			stamina-=dt*22
		p=hero.position
	if wet and not down(KEY_C,5) and hero.position.y<-.48: vy=2.6
	hero.position=world.place(p,hero.position.y+vy*dt)
	if hero.position.y<=world.height(p): vy=0
	hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-facing.x,-facing.z),dt*17)
	stamina=clampf(stamina+dt*(-9 if run else (4 if guard else 19)),0,100)
	mana=min(100.,mana+dt*(10 if save.parent==7 else 6))
	if save.equip!=1 and not nearest(p,19): hp=min(120.,hp+dt*6)
	if recovery<=0 and roll<=0:
		if down(KEY_R,3):
			charge=min(1.,charge+dt)
		elif charge or Input.is_mouse_button_pressed(1) or axis(5)>.35 or tap(KEY_F,10):
			strike(air)
			charge=0.
		for i in 6:
			if tap(KEY_1+i) or (i<4 and tap(0,[11,14,12,13][i])) or (i>=4 and tap(0,[9,4][i-4])): cast(i)
	Art.animate(hero,clock,speed.length(),recovery,charge,guard,roll)
	if speed.length()>2 and not air and int(clock*3)!=int((clock-dt)*3): audio.play(95+region*11,.065,.08)
func strike(air):
	var a=stats[save.weapon]
	var cost=13+charge*14 if charge else 4
	if stamina<cost: return
	stamina-=cost
	chain=(chain+1)%3 if recovery>-.5 else 1
	recovery=a[1]*(1.35 if charge else 1.)*(.76 if save.parent==5 else 1.)
	var p=hero.position
	var target=nearest(p,a[0]+1,.12)
	if target: facing=p.direction_to(target.body.position)
	var ranged=a[0]>10
	save.votes[4 if ranged else 5]+=1
	audio.play(310-chain*45,.19)
	Art.arc(self,p+U,facing,min(4,a[0]),Color("ffd38c"),.19)
	for f in foes.duplicate():
		var v=f.body.position-p
		if v.length()>a[0]+.8 or (v.normalized().dot(facing)<a[3] and not air): continue
		if ranged: Art.beam(self,p+U,p+v+U,Color.GOLD,.06)
		hit(f,a[2]*(1.+charge*1.55+float(air)*.6+float(chain==0)*.55)*(1.4 if save.equip==0 else 1.)*(1.45 if charge_melee>0 else 1.),2 if charge or save.weapon==4 else 1)
		if ranged and save.weapon==2: break
	if save.weapon==4: safe=.27
func hurt(dmg,source=null):
	if safe>0: return
	if guard and stamina>6:
		stamina-=7
		if guard<(.45 if save.parent==3 else .28) and source:
			save.votes[3]+=2
			mana=min(100,mana+21)
			hit(source,27,6)
			say("Deflection",1)
			return
		dmg*=.18
	if save.parent==1 and world.height(hero.position)<0: dmg*=.6
	hp-=dmg*(1.35 if save.equip==0 else .8 if save.parent==3 else 1.)
	safe=.53
	shake=.14
	audio.play(74,.3)
	if save.oath==1:
		save.oath=-1
		save.hubris+=35
		say("Oath broken • the Erinyes have your scent")
func hit(f,dmg,force):
	if not foes.has(f): return
	f.hp-=dmg*(1.6 if f.stun>0 else 1.)*(1.2 if save.oath==1 else 1.)
	f.posture-=force
	if f.posture<=0:
		f.stun=1.55
		f.posture=f.poise
		f.wind=0
	f.flash=.14
	freeze=.043
	shake=max(shake,.045)
	Art.burst(self,f.body.position+U,Color("ffb854"),.55,7)
	if f.hp<=0:
		if locked==f: locked=null
		foes.erase(f)
		f.body.queue_free()
		save.gold+=3 if save.parent==7 else 2
		mana=min(100,mana+11)
		if save.parent==2: hp=min(120,hp+9)
		defeated(f)
func defeated(_f): pass
func cast(_i): pass

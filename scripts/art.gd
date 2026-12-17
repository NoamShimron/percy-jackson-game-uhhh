extends RefCounted
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const GOLD=Color("f6b955")
const INK=Color("202038")
static var mats={}
static var shapes={}
static func node(parent,p=Vector3.ZERO):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=p
	return n
static func mat(c,glow=false):
	var k=str(c)+str(glow)
	if not mats.has(k):
		var m=StandardMaterial3D.new()
		m.albedo_color=c
		m.roughness=.76
		if glow:
			m.emission_enabled=true
			m.emission=c
			m.emission_energy_multiplier=1.65
		mats[k]=m
	return mats[k]
static func part(root,p,s,c,kind=0,glow=false):
	if not shapes.has(kind):
		var mesh
		match kind:
			0: mesh=BoxMesh.new()
			1,2,3,5:
				mesh=CylinderMesh.new()
				mesh.height=1
				mesh.radial_segments=4 if kind==5 else 10
				mesh.top_radius=[0,.5,.32,0,0,0][kind]
			4:
				mesh=SphereMesh.new()
				mesh.radial_segments=10
				mesh.rings=5
			6:
				mesh=TorusMesh.new()
				mesh.outer_radius=.5
				mesh.inner_radius=.47
				mesh.rings=48
				mesh.ring_segments=5
		shapes[kind]=mesh
	var n=MeshInstance3D.new()
	root.add_child(n)
	n.mesh=shapes[kind]
	n.material_override=mat(c,glow)
	n.position=p
	n.scale=s
	return n
static func figure(root,cloth,skin,monster=-1):
	var n=node(root)
	var pelvis=node(n,Y*.89)
	var chest=node(pelvis)
	var hair=INK.lightened(.04*int(cloth.r*5))
	part(chest,Y*.27,Vector3(.56,.65,.36),cloth,2).rotation.z=PI
	part(chest,Y*.5,Vector3(.58,.16,.39),GOLD,2)
	part(chest,Y*.47,Vector3(.61,.17,.42),cloth.darkened(.3),4)
	part(chest,Y*.16,Vector3(.48,.1,.36),INK,1)
	part(chest,Y*.16-Z*.19,Vector3.ONE*.1,GOLD,5)
	part(chest,Y*.015,Vector3(.56,.26,.42),cloth,2)
	part(chest,Y*.74,Vector3(.38,.44,.38),skin,4)
	part(chest,Y*.86+Z*.04,Vector3(.46,.33,.47),hair,4)
	part(chest,Y*.83,Vector3(.45,.057,.46),GOLD,1)
	for j in 7:
		var angle=j*.76-.6
		part(chest,Y*(.81+.04*sin(j*7))+Vector3(cos(angle),0,sin(angle))*.17,Vector3(.17,.24,.19),hair,4)
	part(chest,Y*.24+Z*.22,Vector3(.53,.79,.08),cloth.darkened(.34)).rotation.x=-.21
	part(chest,Y*.32+Z*.27,Vector3(.16,.16,.026),GOLD).rotation.z=PI/4
	for i in [-1,1]:
		part(chest,Y*.74+X*.084*i-Z*.18,Vector3(.055,.03,.024),INK if monster<0 else Color.ORANGE_RED,0,monster>=0)
		var arm=node(chest,X*i*.322+Y*.45)
		arm.name="arm"+str(i)
		part(arm,-Y*.06,Vector3(.223,.23,.23),GOLD,4)
		part(arm,-Y*.23,Vector3(.15,.36,.15),skin,1)
		part(arm,-Y*.425-Z*.055,Vector3(.17,.23,.17),INK,2).rotation.x=.38
		part(arm,-Y*.556-Z*.115,Vector3.ONE*.158,skin,4)
		var leg=node(pelvis,X*i*.136)
		leg.name="leg"+str(i)
		part(leg,-Y*.26,Vector3(.18,.44,.2),skin,1)
		part(leg,-Y*.61,Vector3(.19,.45,.21),INK,1)
		part(leg,-Y*.46,Vector3(.2,.06,.22),GOLD,1)
		part(leg,-Y*.81-Z*.045,Vector3(.2,.16,.32),INK,4)
		if monster>=0:
			part(chest,Y*.98+X*i*.24,Vector3(.17,.61,.16),GOLD,3).rotation.z=-i*.55
			part(chest,Y*.52+X*i*.38,Vector3(.28,.32,.32),INK,5)
	if monster>=0:
		part(chest,Y*.73-Z*.15,Vector3(.35,.39,.21),INK,5).rotation.x=PI
		for i in [-1,1]: part(chest,Y*.76+X*i*.07-Z*.23,Vector3(.106,.03,.05),Color.RED,0,true)
	return n
static func equip(n,id):
	var arm=n.get_child(0).get_child(0).get_node("arm1")
	if arm.has_node("gear"): arm.get_node("gear").free()
	var a=node(arm,-Y*.54-Z*.13)
	a.name="gear"
	a.rotation.x=-.95
	var h=[.74,1.8,1.15,.45,.74,1.55,1.1][id]
	if id in [2,4]:
		part(a,Vector3.ZERO,Vector3(.82 if id==4 else .28,.08,h),GOLD,6 if id==2 else 1).rotation.z=PI/2
		if id==4: part(a,X*.05,Vector3(.64,.09,.64),INK,1).rotation.z=PI/2
		return
	part(a,Y*(h*.33-.12),Vector3(.065,h,.065),GOLD,1)
	if id==6: part(a,Y*.72,Vector3(.14,.32,.58),GOLD,2)
	elif id==5: part(a,Y*1.15,Vector3.ONE*.26,Color.CYAN,5,true)
	else:
		part(a,Y*.13,Vector3(.08,.06,.34),GOLD)
		part(a,Y*h*.68,Vector3(.1,h,.22),Color("c2edff"),5)
static func animate(n,t,v,attack=0.,charge=0.,guard=0.,roll=0.):
	var hips=n.get_child(0)
	var top=hips.get_child(0)
	var cycle=sin(t*12)*min(1.,v*.15)
	hips.position.y=.89+abs(cycle)*.075
	hips.rotation.x=-TAU*max(0.,roll)/.27
	top.rotation.y=-sin(min(1.,max(0.,attack)*3)*PI)*1.45
	for i in [-1,1]:
		hips.get_node("leg"+str(i)).rotation.x=cycle*i*.68
		var arm=top.get_node("arm"+str(i))
		arm.rotation.x=1.32 if guard else (-cycle*i*.52 if i<0 or (attack<=0 and not charge) else .9+min(1.,attack*4)*1.9+charge)
static func beam(root,a,b,c,w):
	if a.distance_to(b)<.01: return
	var mesh=part(root,(a+b)/2,Vector3(w,w,a.distance_to(b)),c,0,true)
	mesh.look_at(b,X if abs(a.direction_to(b).y)>.99 else Y)
	var tween=mesh.create_tween()
	tween.tween_property(mesh,"scale:x",.001,.15)
	tween.tween_callback(mesh.queue_free)
static func arc(root,p,dir,r,c,time):
	var a=node(root,p)
	a.rotation.y=atan2(-dir.x,-dir.z)-1.15
	part(a,-Z*r*.5,Vector3(.055,.066,r),c,0,true)
	var tw=a.create_tween()
	tw.tween_property(a,"rotation:y",a.rotation.y+2.3,time)
	tw.tween_callback(a.queue_free)
static func burst(root,p,c,r,count):
	var a=node(root,p)
	var tw=a.create_tween().set_parallel()
	for i in count:
		var m=part(a,Vector3.ZERO,Vector3(.06,.19,.06)*sqrt(r),c,5,true)
		var v=Vector3(randf_range(-1,1),randf_range(-.35,1.6),randf_range(-1,1))
		m.rotation.z=v.x
		tw.tween_property(m,"position",v*r,.37).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(m,"scale",Vector3.ONE*.001,.42)
	tw.chain().tween_callback(a.queue_free)
static func batch(root):
	var groups={}
	for m in root.get_children():
		if not m is MeshInstance3D or not m.material_override: continue
		var key=str(m.mesh.get_instance_id())+"_"+str(m.material_override.get_instance_id())
		if not groups.has(key): groups[key]=[]
		groups[key].append(m)
	for list in groups.values():
		if list.size()<3: continue
		var b=MultiMeshInstance3D.new()
		b.multimesh=MultiMesh.new()
		b.multimesh.transform_format=MultiMesh.TRANSFORM_3D
		b.multimesh.mesh=list[0].mesh
		b.material_override=list[0].material_override
		b.multimesh.instance_count=list.size()
		root.add_child(b)
		for i in list.size():
			b.multimesh.set_instance_transform(i,list[i].transform)
			list[i].free()

static func beast(n,id):
	var mane=Color("984434") if id==1 else Color("235652")
	var hide=Color("c67a37") if id==1 else Color("438e82")
	n.get_child(0).visible=false
	part(n,Y*.84,Vector3(1.36,1.18,2.22),hide,4)
	part(n,Y*1.03-Z*.58,Vector3(1.54,1.45,1.23),mane,4)
	for side in [-1,1]:
		for end in [-1,1]:
			var paw=node(n,X*side*.52+Z*end*.64+Y*.73)
			paw.name="paw"+str(side)+str(end)
			part(paw,-Y*.31,Vector3(.37,.77,.42),hide,2)
			part(paw,-Y*.6-Z*.11,Vector3(.46,.31,.68),mane,4)
			for j in [-1,0,1]:
				part(paw,-Y*.62-Z*.41+X*.12*j,Vector3(.11,.29,.13),GOLD,3).rotation.x=-PI/2
		if id==1:
			var wing=node(n,X*side*.38+Y*1.28+Z*.24)
			wing.name="wing"+str(side)
			for j in 7:
				var feather=Vector3(side*(.61+j*.087),.34+.09*j,.14+j*.15)
				part(wing,feather,Vector3(.31,1.65+j*.05,.52),mane.lightened(.05*j),5).rotation.z=-side*(1.38-j*.076)
	for k in [-1,0,1]:
		var head=node(n,Vector3(k*.61,1.51+float(k==0)*.36,-.71))
		head.name="throat"+str(k)
		var skin=hide if not id or not k else Color("51605c") if k<0 else Color("e7cda3")
		head.rotation.y=-k*.34
		part(head,-Y*.28+Z*.21,Vector3(.49,1.08,.51),skin,1).rotation.x=-.44
		if k==0 and id:
			for j in 12:
				part(head,X.rotated(Z,j*PI/6)*.42,Vector3(.32,.54,.43),mane,5).rotation.z=j*PI/6-PI/2
		part(head,Vector3.ZERO,Vector3(.89,.81,.83),skin,4)
		part(head,-Z*.39-Y*.12,Vector3(.59,.35,.51),skin.lightened(.1),4)
		part(head,-Z*.56-Y*.1,Vector3(.24,.21,.18),INK,4)
		part(head,-Z*.36-Y*.34,Vector3(.46,.11,.45),INK,4)
		for side in [-1,1]:
			part(head,X*side*.26+Y*.4,Vector3(.18,.58,.21),GOLD,3).rotation.z=-side*.48
			part(head,X*side*.19+Y*.061-Z*.387,Vector3(.19,.073,.092),Color.ORANGE_RED,4,true).rotation.z=.22*side
			part(head,X*side*.18-Y*.31-Z*.47,Vector3(.093,.26,.11),Color.WHITE,3).rotation.z=PI
static func gait(n,t,pace):
	for k in [-1,0,1]:
		var head=n.get_node("throat"+str(k))
		head.rotation.x=sin(t*3+k)*.14
		head.rotation.y=-k*.34+cos(t*2+k)*.24
	for side in [-1,1]:
		var wing=n.get_node_or_null("wing"+str(side))
		if wing: wing.rotation.z=side*sin(t*5)*.29
		for end in [-1,1]:
			n.get_node("paw"+str(side)+str(end)).rotation.x=sin(t*10)*.42*end*side*pace


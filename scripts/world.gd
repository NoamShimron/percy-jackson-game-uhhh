extends Node3D
const A=preload("res://scripts/art.gd")
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const palette=["dfab75","89b566","397a68","d3b879","87aabb","53bea9","a0544e","aa846b","695687","efcd82"]
var obstacles=[]
var isles=[]
var sun=DirectionalLight3D.new()
var env=Environment.new()
var rng=RandomNumberGenerator.new()
var gates=[]
var rain=CPUParticles3D.new()
func center(i):
	return -Z*58*(i if i<5 else 9-i)+X*(58 if i>=5 else 0)
func zone(p):
	var row=clampi(roundi(-p.z/58),0,4)
	return row if p.x<29 else 9-row
func height(p):
	var i=zone(p)
	var q=p-center(i)
	var r=Vector2(q.x,q.z).length()
	var h=1.2+min(1.,r*.074)*(.54*sin(q.x*.33)+.37*cos(q.z*.4))
	if i==4: h+=max(0.,17-r)*.53
	if i==5 and r<12: h-=min(3.,(12.-r)*.55)
	if min(abs(q.x),abs(q.z))<3 and r>19: return lerp(h,1.1,smoothstep(19.,23.,r))
	return max(-2.,h-max(0.,r-22)*.56)
func place(p,y=-50.):
	p.x=clamp(p.x,-28,86)
	p.z=clamp(p.z,-260,28)
	p.y=max(height(p),y)
	return p
func blocked(p,r):
	for b in gates:
		if b.visible and abs(p.x-b.position.x)<1.5+r and abs(p.z-b.position.z)<.5+r and p.y<5.5: return true
	for b in obstacles:
		if p.y<b.w and abs(p.x-b.x)<b.z+r and abs(p.z-b.y)<b.z+r: return true
	return false
func build():
	rng.seed=733
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky=ShaderMaterial.new()
	sky.shader=preload("res://art/firmament.gdshader")
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("abbde8")
	env.ambient_light_energy=.43
	env.fog_enabled=true
	env.fog_density=.009
	env.fog_light_color=Color("98bad5")
	var we=WorldEnvironment.new()
	we.environment=env
	add_child(we)
	sun.rotation=Vector3(-.85,-.55,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=53
	add_child(sun)
	var ocean=MeshInstance3D.new()
	ocean.mesh=PlaneMesh.new()
	ocean.mesh.size=Vector2(600,600)
	ocean.mesh.subdivide_depth=240
	ocean.mesh.subdivide_width=240
	ocean.material_override=ShaderMaterial.new()
	ocean.material_override.shader=preload("res://art/sea.gdshader")
	ocean.position=Vector3(30,0,-116)
	add_child(ocean)
	for i in 10: island(i)
	for j in 45:
		var p=Vector3([-1,1][j%2]*rng.randf_range(60,121)+29,-9,-j*7)
		A.part(self,p,Vector3(47,rng.randf_range(31,83),50),Color("657595"),5)
	add_child(rain)
	rain.amount=420
	rain.mesh=BoxMesh.new()
	rain.mesh.size=Vector3(.014,.39,.014)
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(10,1,10)
	rain.gravity=Vector3(2,-34,0)
	rain.emitting=false
func island(i):
	var o=center(i)
	var root=A.node(self)
	isles.append(root)
	var turf=Color(palette[i])
	var surface=SurfaceTool.new()
	var blades=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	blades.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(-29,29):
		for z in range(-29,29):
			var p=o+X*x+Z*z
			for d in [Vector3.ZERO,Z,X,X,Z,Z+X]:
				var v=p+d
				v.y=height(v)
				var path=min(abs(v.x-o.x),abs(v.z-o.z))
				var col=turf.lerp(Color("efcd93"),.69*(1.-smoothstep(1.3,3.,path)))
				surface.set_color(col.darkened(rng.randf()*.075))
				surface.add_vertex(v)
			if height(p)<.2 or min(abs(x),abs(z))<3 or i in [0,6,7]: continue
			for k in 3:
				var v=p+X*rng.randf()+Z*rng.randf()
				v.y=height(v)-.07
				for d in [-X*.09,Y*rng.randf_range(.26,.66)+Z*.12,X*.09]:
					blades.set_uv(Vector2(0,1 if d.y else 0))
					blades.set_color(turf)
					blades.add_vertex(v+d)
	for st in [surface,blades]:
		if st==blades and i in [0,6,7]: continue
		st.generate_normals()
		var m=MeshInstance3D.new()
		m.mesh=st.commit()
		m.material_override=ShaderMaterial.new()
		m.material_override.shader=preload("res://art/meadow.gdshader")
		m.material_override.set_shader_parameter("grass",st==blades)
		root.add_child(m)
	var stone=Color("ffebcd") if i<6 or i==9 else Color("443757")
	for j in 32:
		var q=Vector3(rng.randf_range(8,23)*[-1,1][j%2],0,rng.randf_range(-22,22))
		if abs(q.z)<4: continue
		if i==0 and q.x<0 and q.x>-14 and q.z>4 and q.z<15: continue
		var p=o+q
		p.y=height(p)
		var h=rng.randf_range(3,7)
		if i==0 and j<16:
			A.part(root,p+Y*h*.4,Vector3(5,h,4),stone)
			A.part(root,p+Y*h*.93,Vector3(5.4,.34,4.45),Color("3266ab"))
			for k in [-1,1]:
				A.part(root,p+Y*h*.62+X*2.51*sign(-q.x)+Z*k,Vector3(.08,1,.8),Color("24436a"))
			obstacles.append(Vector4(p.x,p.z,2.35,p.y+h))
		elif i in [4,6,7,8]:
			A.part(root,p,Vector3(h,h*1.58,h),stone.lerp(turf,.44),5).rotation.z=.27
			A.part(root,p+Y,Vector3(.4,h,.4),A.GOLD,5,true)
		else:
			A.part(root,p+Y*h*.33,Vector3(.58,h*.85,.58),Color("714334"),2)
			var leaf=Color("194e53") if j%3 else Color("ec8544") if i!=9 else Color("ef91bb")
			for k in 4:
				A.part(root,p+Y*h*(.68+k*.105)+X*sin(k*3.7)*.55,Vector3(3.4-k*.47,h*.63,3.35-k*.5),leaf.lightened(k*.052),2 if j%3 else 4)
		for k in 4:
			A.part(root,p+X*k*.48,Vector3(.85,.67,.97),stone.darkened(.2),4)
	var temple=o-Z*13
	temple.y=height(temple)
	for side in [-1,1]:
		for k in 5:
			var p=temple+X*side*(3.5+k*2.25)
			var h=6. if i!=3 else rng.randf_range(1,7)
			obstacles.append(Vector4(p.x,p.z,.54,p.y+h))
			A.part(root,p+Y*(h*.5-.48),Vector3(1.15,h+1,1.15),stone,1)
			for y in [0,h-.38,h]:
				A.part(root,p+Y*y,Vector3(1.56,.28,1.56),A.GOLD if y==h-.38 else stone)
			if k==1:
				A.part(root,p+Y*3.97+Z*.75,Vector3(1.45,3.57,.09),Color("ac3140"))
				A.part(root,p+Y*4+Z*.84,Vector3(.66,.66,.08),A.GOLD).rotation.z=PI/4
	if i!=3:
		A.part(root,temple+Y*6.51,Vector3(28,1,3),stone)
		A.part(root,temple+Y*7,Vector3(28.5,.19,3.3),A.GOLD)
		for tier in 17:
			A.part(root,temple+Y*(7.2+tier*.18),Vector3(28.5-tier*1.63,.2,3.4),Color("ac493b") if tier%4 else Color("ed9959"))
	for j in 2:
		A.part(root,temple+Y*3.1,Vector3.ONE*(4.6+j*.55),A.GOLD,6,true).rotation.x=PI/2
	if i==7:
		for k in 4:
			var gate=A.part(self,o+Y*3+X*(-6+k*4)+Z*(6 if k%2 else -6),Vector3(3,5,1),stone)
			gates.append(gate)
	landmark(root,i,o)
	A.batch(root)
func update(p,t,w):
	for i in 10: isles[i].visible=center(i).distance_to(p)<96
	rain.position=p+Y*10
	rain.emitting=w>0
	var day=clampf(.55+cos(t*.016)*.72,.13,1.)
	sun.rotation.x=-.22-day*.76
	sun.light_energy=day*(.86 if not w else .83)
	sun.light_color=Color("ff9460").lerp(Color("fff2db"),day)
	env.background_energy_multiplier=day
	env.fog_density=.005+w*.003
	env.fog_light_color=Color("30305a").lerp(Color("79a7ca"),day) if zone(p)!=8 else Color("734773")
	for j in gates.size(): gates[j].position.x=52+4*j+sin(t*.65+j)*1.65

func landmark(root,i,o):
	var gold=A.GOLD
	var ink=A.INK
	var stone=Color("f7d398")
	var p=o+X*5-Z*5
	p.y=height(p)
	match i:
		0:
			# Bent roadside clock and the empty bus
			A.part(root,p+Y*2,Vector3(.19,4,.19),ink,1)
			for k in 2:
				A.part(root,p+Y*4+Z*.1*k,Vector3.ONE*(2.1-k*.2)*Vector3(1,1,.14),gold if k else ink,4)
			for k in 12:
				A.part(root,p+Y*4+Z*.2+Y.rotated(Z,k*PI/6)*.8,Vector3(.05,.16,.04),ink).rotation.z=k*PI/6
			for angle in [.15,1.78]:
				A.part(root,p+Y*4+Z*.22+Y.rotated(Z,-angle)*.33,Vector3(.06,.69,.055),ink).rotation.z=-angle
			p=o-X*7+Z*8
			p.y=height(p)
			A.part(root,p+Y*1.52,Vector3(2.6,2.43,7.6),Color("af3934"))
			A.part(root,p+Y*2.81,Vector3(2.7,.22,7.7),stone)
			A.part(root,p+Y*1.94+Z*3.81,Vector3(2.18,1.18,.09),ink)
			for s in [-1,1]:
				A.part(root,p+X*s*.84+Y*.85+Z*3.85,Vector3(.42,.26,.12),gold,4,true)
				for j in [-1,1]:
					A.part(root,p+X*1.21*s+Z*2.6*j+Y*.5,Vector3(1.16,.46,1.16),ink,1).rotation.z=PI/2
				for j in 5: A.part(root,p+X*1.3*s+Z*(j-2)*1.4+Y*1.94,Vector3(.11,1.16,1.19),ink)
			for j in 4: obstacles.append(Vector4(p.x,p.z-2.8+j*1.85,1.19,p.y+2.9))
		1:
			for j in 2:
				var a=o+X*(j*2-1)*12+Z*8
				a.y=height(a)
				for k in 3: A.part(root,a+Y*.31*k,Vector3.ONE*(6-k)*Vector3(1,.061,1),stone,1)
				A.part(root,a+Y*2.6,Vector3(6.8,2.6,6.8),Color("a93442"),3)
				for k in 6: A.part(root,a+X.rotated(Y,k*PI/3)*2.4+Y*1.3,Vector3(.14,2.65,.14),gold,1)
			for j in 9:
				var q=o+X.rotated(Y,j*TAU/9)*1.1
				A.part(root,q+Y*1.74,Vector3(.79,.48,.57),ink,4)
			for j in 6:
				A.part(root,o+Y*2+X.rotated(Y,j)*.34,Vector3(.46,1.28,.51),gold,3,true)
		2,4:
			var c=o-X*14-Z*8
			c.y=height(c)
			for k in 13:
				var a=k*PI/12
				A.part(root,c+X*cos(a)*4+Y*sin(a)*5,Vector3(2.35,3.,6),Color("41536c"),4)
			A.part(root,c+Y*.2,Vector3.ONE*2,gold,6,true)
		3,5,9:
			for k in 12:
				var v=X.rotated(Y,(k+.5)*PI/6)*10
				var a=o+v
				a.y=height(a)
				var h=3+cos(k*1.3)*1.65
				A.part(root,a+Y*h*.45,Vector3(1.2,h,1.2),stone,2)
				A.part(root,a+Y*h,Vector3(.77,1.67,.77),gold,5,true)
				obstacles.append(Vector4(a.x,a.z,.48,a.y+h))
		6:
			for k in 6:
				var a=o+X*(8+2.7*k)+Z*7
				A.part(root,a+Y*3,Vector3(3.2,8.,3.2),ink,2)
				for h in [4,6,7]: A.part(root,a+Y*h,Vector3(2.74,.23,2.74),Color.ORANGE_RED,1,true)
			for j in [-1,1]:
				A.part(root,o+X*5*j+Y*1.51,Vector3(1.6,.22,23),Color.ORANGE_RED,0,true)
		7:
			for j in 4:
				for side in [-1,1]:
					var a=o+X*(6+3*j)*side+Z*(4 if j%2 else -4)
					A.part(root,a+Y*3,Vector3(1.4,6,12),ink)
					for k in 6: obstacles.append(Vector4(a.x,a.z-5+2*k,.73,6.))
		8:
			for j in 24:
				var a=o+X.rotated(Y,j*TAU/24)*16
				a.y=height(a)
				A.part(root,a+Y*.92,Vector3(.86,2,.42),ink)
				A.part(root,a+Y*2,Vector3.ONE*.37,Color("60e5da"),4,true)


extends Control
const font=preload("res://art/Cinzel.ttf")
const gold=Color("f5cb80")
const pale=Color("fff1d5")
const navy=Color("101727eb")
var game
var boxes=[]
func pick(p):
	for i in boxes.size():
		if boxes[i].has_point(p): return i
	return -1
func text(s,x,y,pt=26,c=pale,align=0,width=-1,fancy=false):
	var f=font if fancy else ThemeDB.fallback_font
	draw_string_outline(f,Vector2(x,y),str(s),align,width,pt,4,Color("090814aa"))
	draw_string(f,Vector2(x,y),str(s),align,width,pt,c)
func panel(x,y,w,h):
	draw_rect(Rect2(x,y,w,h),navy)
	draw_rect(Rect2(x+5,y+5,w-10,h-10),Color("ae854b"),false,1.4)
func line(x,y,w):
	draw_line(Vector2(x,y),Vector2(x+w,y),gold,1.5)
	for a in [x,x+w]:
		draw_polyline(PackedVector2Array([Vector2(a,y-6),Vector2(a+6,y),Vector2(a,y+6),Vector2(a-6,y),Vector2(a,y-6)]),gold,2.)
func _draw():
	var g=game
	if not g: return
	var mid=size.x*.5
	boxes.clear()
	if g.page:
		var start=g.page=="title"
		var wide=g.page=="map"
		var w=680 if start else 1040
		var x=117 if start else mid-w*.5-(200 if wide else 0)
		var y=size.y*.5-461
		draw_rect(Rect2(Vector2.ZERO,size),Color("0a102244") if start else Color("080e2199"))
		panel(x,y,w,922)
		var radius=66+sin(g.clock)*4
		if start:
			for i in 3: draw_arc(Vector2(x+w*.5,y+165),radius+i*10,0,TAU,90,gold,1.7,true)
			for i in 12:
				var p=Vector2(x+w*.5,y+165)+Vector2.RIGHT.rotated(i*PI/6+g.clock*.2)*76
				draw_circle(p,4,gold)
			text("I",x,y+195,89,gold,1,w,true)
		text(g.title,x,y+(370 if start else 103),105 if start else 46,gold,1,w,true)
		line(x+60,y+(398 if start else 132),w-120)
		if start: text(g.body,x,y+458,37,pale,1,w,true)
		else:
			draw_multiline_string(ThemeDB.fallback_font,Vector2(x+64,y+194),g.body,HORIZONTAL_ALIGNMENT_LEFT,w-128,26,18,pale)
		var h=min(58.,570./g.options.size())
		var top=y+862-g.options.size()*h
		for i in g.options.size():
			var r=Rect2(x+50,top+i*h,w-100,h-3)
			boxes.append(r)
			if i==g.cursor:
				draw_rect(r,Color("84402e"))
				draw_rect(r,gold,false,1.3)
			text(g.options[i],r.position.x,r.position.y+h*.66,24,gold if i==g.cursor else pale,1,r.size.x)
		if wide:
			panel(x+w+25,y,395,922)
			for i in 10:
				var p=g.world.center(i)
				var a=Vector2(x+w+116+3.4*p.x,y+804+2.94*p.z)
				draw_circle(a,27,gold if i in g.save.visited else Color.SLATE_GRAY)
				if i==g.region: draw_arc(a,37,0,TAU,40,pale,3)
				text(str(i+1),a.x-22,a.y+8,23,navy,1,44)
				text(g.D.regions[i].split(" ")[0],a.x-94,a.y+67,18,pale,1,188)
		text("W  S    Select       /       Enter   Confirm       /       Esc   Back",x,y+902,18,gold,1,w)
		return
	panel(42,38,406,156)
	text(g.D.regions[g.region],67,83,27,gold,0,365,true)
	for i in 3:
		var pct=[g.hp/120,g.stamina/100,g.mana/100][i]
		draw_rect(Rect2(70,100+i*24,350,13),Color("44394a"))
		draw_rect(Rect2(70,100+i*24,max(0,pct)*350,13),[Color("eb604a"),Color("9ed38a"),Color("6bddeb")][i])
	panel(size.x-570,38,526,121)
	text(g.D.chapters[g.row()[0]],size.x-545,84,24,gold)
	text(g.row()[3],size.x-545,127,23,pale,0,485)
	if g.save.step<g.D.story.size() and not g.encounter: waypoint(g.objective(),"◆",gold)
	if g.save.mentor>=0: waypoint(g.side_pos(),"◆",Color.CYAN)
	if g.challenge in ["Race","Wind race"]: waypoint(g.route.front(),"◎",Color.YELLOW)
	if g.encounter:
		for foe in g.foes:
			if foe.tag=="main" and foe.body.position.distance_to(g.hero.position)>14: waypoint(foe.body.position,"◇",Color.SALMON)
	if g.challenge: text(g.challenge+"   "+str(ceili(g.deadline-g.clock)),0,216,29,gold,1,size.x)
	for f in g.foes:
		var p=f.body.position+Vector3.UP*(2.4 if f.id<0 else 4.8)
		if g.cam.is_position_behind(p) or g.hero.position.distance_to(p)>35: continue
		var pos=g.cam.unproject_position(p)
		var w=124 if f.id<0 else 380
		if f.id>=0 and g.encounter:
			pos=Vector2(mid,122)
			text(g.bosses[f.id],mid-300,103,28,gold,1,600,true)
		var rect=Rect2(pos.x-w*.5,pos.y,w,12)
		draw_rect(rect,navy)
		rect.size.x*=max(0.,float(f.hp)/f.total)
		draw_rect(rect,Color("e64a4e"))
		draw_rect(Rect2(pos.x-w*.5,pos.y+14,w*float(f.posture)/f.poise,4),gold)
		if f==g.locked: marker(pos+Vector2(0,40),"◇",gold)
	if g.notice>0:
		panel(mid-540,size.y-407,1080,124)
		draw_multiline_string(ThemeDB.fallback_font,Vector2(mid-520,size.y-360),g.note,HORIZONTAL_ALIGNMENT_CENTER,1040,30,3,pale)
	if g.nearby:
		panel(mid-300,size.y-251,600,66)
		text("[ E ]    "+g.nearby,mid-285,size.y-208,25,gold,1,570)
	for i in 6:
		var x=mid-492+i*164
		var y=size.y-128
		panel(x,y,159,92)
		var unlocked=g.save.parent>=0 or i==0
		text(str(i+1)+"   "+("%.1f"%g.cd[i] if g.cd[i] else ""),x,y+35,23,gold,1,159)
		text((g.D.names[g.lineage()][i] if g.save.parent>=0 else "Spark") if unlocked else "Sealed",x,y+70,20,pale,1,159)
	text("Tab   Archive    /    M   Map",47,size.y-55,22)
	text("Q   Lock    /    R   Charge",size.x-354,size.y-55,22)
func waypoint(p,s,c):
	var cam=game.cam
	var v=p-game.hero.position
	var loc=cam.unproject_position(p+Vector3.UP*3.8)
	if cam.is_position_behind(p): loc=Vector2(80 if v.dot(cam.basis.x)<0 else size.x-80,size.y*.55)
	loc=loc.clamp(Vector2(80,255),size-Vector2(80,260))
	marker(loc, s, c)
	text(str(roundi(v.length()))+"m",loc.x-80,loc.y+38,25,c,1,160)

# Render navigation symbols even when the platform font lacks those characters.
func marker(pos,s,c):
	if s=="◎":
		draw_arc(pos,13,0,TAU,32,c,3,true)
		draw_circle(pos,5,c)
		return
	var corners=PackedVector2Array()
	for offset in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
		corners.append(pos+offset*13)
	draw_polyline(corners,navy,6,true)
	if s=="◆": draw_colored_polygon(corners.slice(0,4),c)
	draw_polyline(corners,c,2,true)

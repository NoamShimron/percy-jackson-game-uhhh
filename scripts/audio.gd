extends Node
var sounds={}
var beat=0
var timer=0.
func play(freq,duration,volume=.24,pos=null):
	var key=Vector2i(freq,duration*100)
	if not sounds.has(key):
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=22050
		var bytes=PackedByteArray()
		bytes.resize(int(duration*22050)*2)
		for i in int(duration*22050):
			var t=i/22050.
			var a=TAU*freq*t
			bytes.encode_s16(i*2,int(19500*(sin(a)+.32*sin(2.01*a)+.12*sin(3*a))*exp(-4*t/duration)*min(1.,t*130)))
		wav.data=bytes
		sounds[key]=wav
	var player=AudioStreamPlayer.new() if pos==null else AudioStreamPlayer3D.new()
	add_child(player)
	if pos!=null: player.global_position=pos
	player.volume_db=linear_to_db(volume)
	player.stream=sounds[key]
	player.finished.connect(player.queue_free)
	player.play()
func music(dt,i,danger):
	timer-=dt
	if timer>0: return
	timer=[.49,.29,.19][danger]
	var root=[147,165,131,196,175,220,110,123,98,247][i]
	var steps=[0,7,12,15,14,7,5,3,0,7,10,14,17,15,7,5]
	play(int(root*pow(2.,steps[beat%16]/12.)),1.34,.16)
	if beat%4==0: play(root/2,2.,.27)
	if danger: play(55+danger*12,.25,.38)
	beat+=1

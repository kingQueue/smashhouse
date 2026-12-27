extends RefCounted

const CUES=["launch","seed","chew","dig","hammer","mine","click","punch","slash","sling","draw","arrow","shotgun","rocket","blast","lock","web","stink","reload","break","throw","repair"]
const START=[0,27396,31879,38755,55715,64522,76806,79780,85300,94724,103240,123726,143193,169593,199515,233885,247930,259450,282170,298970,318100,325719,342039]
const WEAPONS={"Sword":"slash","Shotgun":"shotgun","Rocket launcher":"rocket","Thorn bow":"arrow","Slingshot":"sling","Web sling":"web","Stink pod":"throw","Pinecone":"throw","Lockpick set":"lock"}
var samples={}
var pool=[]
var draw_voice
var rng=RandomNumberGenerator.new()
var index=0

func setup(g):
	var data=AudioStreamWAV.load_from_file("res://art/forest_fx.wav").data
	for i in CUES.size():
		var sample=AudioStreamWAV.new()
		sample.mix_rate=24000
		sample.format=AudioStreamWAV.FORMAT_16_BITS
		sample.data=data.slice(START[i]*2,START[i+1]*2)
		samples[CUES[i]]=sample
	for i in 17:
		var player=AudioStreamPlayer3D.new()
		g.world.add_child(player)
		player.unit_size=4
		if i==16: draw_voice=player
		else: pool.append(player)

func play(key,pos,gain=0.0):
	if DisplayServer.get_name()=="headless": return
	var player=draw_voice if key=="draw" else pool[index]
	index=(index+1)%pool.size()
	player.stop()
	player.stream=samples[key]
	player.position=pos
	player.pitch_scale=rng.randf_range(.945,1.055)
	player.max_distance=62 if key in ["launch","blast","shotgun","rocket"] else 26
	player.volume_db=-9.0+gain
	player.play()

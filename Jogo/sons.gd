extends Node
var samples={}
var players=[]
var rng=RandomNumberGenerator.new()
func _ready():
 for i in 5:
  var p=AudioStreamPlayer.new()
  add_child(p)
  players.append(p)
 var ambience=load("res://audio/insetos.ogg")
 ambience.loop=true
 players[4].stream=ambience
 players[4].volume_db=-10
 for id in [6,87,139,247,281]:songs.append(load("res://audio/tucano%d.ogg" % id))
 add_child(bird)
 bird.max_distance=37.
 bird.unit_size=8.
 bird.volume_db=-8.
 bird.position=trees[0]
 players[4].play()
 for terrain in ["dirt","wood","sand","grass","water"]:
  samples[terrain]=[]
  for i in (2 if terrain in ["dirt","wood"] else 3):
   samples[terrain].append(load("res://audio/default_%s_footstep.%d.ogg" % [terrain,i+1]))
 for i in 3: calls.append(load("res://audio/capivara%d.ogg" % (i+1)))
 for key in ["shot","load"]:
  var sound=AudioStreamWAV.new()
  sound.format=AudioStreamWAV.FORMAT_16_BITS
  sound.mix_rate=22050
  var count=int({"shot":1.5,"load":.65}[key]*22050)
  var bytes=PackedByteArray()
  bytes.resize(count*2)
  var low=0.
  for i in count:
   var t=i/22050.
   var n=rng.randf_range(-1.,1.)
   low=lerpf(low,n,.19)
   var s=0.
   match key:
    "shot":s=(low*3+n*.42+sin(t*441)*.39)*exp(-t*9)+low*.47*exp(-t*2.4)+low*.51*exp(-absf(t-.22)*30)
    "load":s=n*.26*(exp(-absf(t-.1)*82)+exp(-absf(t-.5)*74))
   bytes.encode_s16(i*2,int(clampf(s,-.94,.94)*32767))
  sound.data=bytes
  samples[key]=sound

var calls=[]
var foot=0
var last_step={}
func walk(terrain,soft,fast):
 foot=1-foot
 var p=players[foot+1]
 var clips=samples[terrain]
 var index=(last_step.get(terrain,0)+rng.randi_range(1,clips.size()-1))%clips.size()
 last_step[terrain]=index
 p.stream=clips[index]
 p.pitch_scale=rng.randf_range(.87,1.04)
 p.volume_db=-9+(-7 if soft else (2 if fast else 0))
 p.play()
func call_animal(animal):
 var p=AudioStreamPlayer3D.new()
 animal.add_child(p)
 p.stream=calls.pick_random()
 p.pitch_scale=rng.randf_range(.93,1.05)
 p.volume_db=-3
 p.unit_size=6
 p.max_distance=44
 p.finished.connect(p.queue_free)
 p.play()
func play_fx(id):
 var player=players[0 if id=="shot" else 3]
 player.stream=samples[id]
 player.volume_db=-6.
 player.pitch_scale=rng.randf_range(.91,1.12)
 player.play()
var trees=[Vector3(-7,7,-7),Vector3(33,6,-12),Vector3(-36,7,-43),Vector3(-20,8,37),Vector3(11,9,45)]
var bird=AudioStreamPlayer3D.new()
var songs=[]
var delay=13.
var previous=-1
var birds=true
func soundscape(dt):
 if not birds or bird.playing:return
 delay-=dt
 if delay>0:return
 var id=rng.randi_range(0,songs.size()-1)
 if id==previous:id=(id+1)%songs.size()
 previous=id
 bird.position=trees[rng.randi_range(0,trees.size()-1)]
 bird.stream=songs[id]
 bird.pitch_scale=rng.randf_range(.93,1.06)
 bird.play()
 delay=rng.randf_range(42.,109.)

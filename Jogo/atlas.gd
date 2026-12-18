extends RefCounted
# A malha e o atlas usam o mesmo referencial X/Z em metros. Norte = -Z.
const NAMES=["Central","Serra das Araras","Mata Fechada","Seringal","Lago do Silêncio","Várzea","Rio Verde"]
const SITES=[Vector2(0,6.9),Vector2(-32,-48),Vector2(-31,-7),Vector2(-33,44),Vector2(41,-44),Vector2(42,9),Vector2(9,46)]
const SIZE=Vector2(104,134)
const GRID=Vector2i(52,67)
var game
var sites=[]
var opened=[0]
var visited={}
var last_cell=-1
var target=Vector2.INF
var dirty=false
var unsaved=false
var texture
var terrain
var veil
var nearest=[]
var auto_save=0.
var flags=[]
var focus=Vector2.ZERO
var zoom=1.
func _init(g):
 game=g

func pos():
 return Vector2(game.cam.position.x,game.cam.position.z)

func locate(p):
 var index=0
 for j in sites.size():
  if p.distance_squared_to(sites[j])<p.distance_squared_to(sites[index]):index=j
 return index

func empty(p):
 for i in 320:
  var q=p+Vector2.from_angle(i*2.4)*sqrt(i)*.5
  if game.land(q.x,q.y)>.35 and not game.blocked(q.x,q.y,.96):return q
 return p

func build():
 for i in SITES.size():
  var point=SITES[i] if i==0 else empty(SITES[i])
  sites.append(point)
  if i==0:continue
  var camp=Node3D.new()
  game.add_child(camp)
  camp.position=Vector3(point.x,game.land(point.x,point.y),point.y)
  var cover=game.mat("626441","denim_fabric",.48)
  var post=game.mat("524733")
  var marker=game.mat("fbb541")
  marker.emission_enabled=true
  marker.emission=Color("f29319")
  for side in [-1,1]:
   game.box(camp,Vector3(.62*side,.86,-2.15),Vector3(2.17,.048,2.82),cover).rotation.z=-side*.93
   game.rod(camp,Vector3(side*1.3,.04,-.76),Vector3(0,1.79,-.76),.034,post)
  game.box(camp,Vector3(0,.01,-2.15),Vector3(2.45,.14,2.73),post)
  game.obstacles.append(Vector4(point.x,point.y-2.15,1.16,1.28))
  game.rod(camp,Vector3(1.35,-.1,0),Vector3(1.35,3.55,0),.04,post)
  game.box(camp,Vector3(1.85,3.19,0),Vector3(1.04,.6,.044),marker)
  var tag=Label3D.new()
  camp.add_child(tag)
  tag.position=Vector3(0,2.3,0)
  tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  tag.pixel_size=.006
  tag.font_size=38
  tag.visibility_range_end=17
  tag.text=NAMES[i]
  flags.append(tag)
 for j in GRID.y:
  for i in GRID.x:
   nearest.append(locate(Vector2(i*2+1,j*2+1)-SIZE/2))
 terrain=Image.create(416,536,false,Image.FORMAT_RGBA8)
 var noise=FastNoiseLite.new()
 noise.seed=178
 noise.frequency=.29
 var a=Color("193d30")
 var b=Color("77934c")
 for j in 536:
  for i in 416:
   var x=i*.25-52
   var z=j*.25-67
   var h=game.land(x,z)
   var n=noise.get_noise_2d(i,j)*.23+noise.get_noise_2d(x,z)*.36
   var c=a.lerp(b,clampf(.42+n+h*.05,0.,1.))
   if h<.02:c=Color("156674").lerp(Color("54aa98"),clampf(1.+h*.59+n*.27,0.,1.))
   elif h<.44:c=Color("c7ad76").darkened(n*.3)
   elif absf(fposmod(h,.55))<.035 and h>.6:c=c.lightened(.16)
   if game.dock(x,z):c=Color("bd8854")
   if absf(x+sin(z*.24)*1.8+1)<.38 and h>.4:c=c.lightened(.23)
   if i%40==0 or j%40==0:c=c.lightened(.085)
   terrain.set_pixel(i,j,c)
 veil=Image.create(416,536,false,Image.FORMAT_RGBA8)
 dirty=true

func tick(dt):
 var p=pos()
 var cell=Vector2i((p+SIZE*.5)/2.)
 var id=cell.x+cell.y*GRID.x
 if last_cell!=id:
  last_cell=id
  for j in range(maxi(0,cell.y-5),mini(GRID.y,cell.y+6)):
   for i in range(maxi(0,cell.x-5),mini(GRID.x,cell.x+6)):
    var key=i+j*GRID.x
    if Vector2(i-cell.x,j-cell.y).length()<4.9 and not visited.has(key):
     visited[key]=true
     unsaved=true
     dirty=true
 var idx=locate(p)
 if not opened.has(idx) and p.distance_to(sites[idx])<=4.:
  opened.append(idx)
  dirty=true
  game.inform("Acampamento descoberto   •   "+NAMES[idx]+"    /    Viagem liberada",4)
  game.save_progress()
 if target!=Vector2.INF and p.distance_to(target)<2.:
  target=Vector2.INF
  game.inform("Destino alcançado")
 auto_save+=dt
 if auto_save>10:
  auto_save=0.
  if unsaved and game.save_progress():unsaved=false

func update_map():
 if not dirty:return
 var mist=Image.create(GRID.x,GRID.y,false,Image.FORMAT_L8)
 for j in GRID.y:
  for i in GRID.x:
   var id=i+j*GRID.x
   mist.set_pixel(i,j,Color.WHITE if opened.has(nearest[id]) or visited.has(id) else Color.BLACK)
 mist.resize(416,536,Image.INTERPOLATE_CUBIC)
 for y in 536:
  for x in 416:
   var k=mist.get_pixel(x,y).r
   var c=terrain.get_pixel(x,y)
   veil.set_pixel(x,y,Color("172728").lerp(c,.16+.84*k))
 if texture:texture.update(veil)
 else:texture=ImageTexture.create_from_image(veil)
 dirty=false

func explored(i):
 if opened.has(i):return 100
 var n=0
 var total=0
 for k in nearest.size():
  if nearest[k]==i:
   total+=1
   if visited.has(k):n+=1
 return mini(99,int(n*100./maxi(1,total)))

func travel(i):
 if not opened.has(i):
  target=sites[i]
  game.inform("Destino marcado. Chegue a pé para liberar a viagem.")
  return
 var p=sites[i]
 game.cam.position=Vector3(p.x,game.floor_at(p.x,p.y)+1.63,p.y)
 game.cam.rotation=Vector3(-.1,0,0)
 game.swim=false
 game.jump_height=0.
 game.vertical=0.
 game.aim=false
 target=Vector2.INF
 game.panel("")
 game.reflect_water(game.cam,true)
 game.inform("Acampamento   •   "+NAMES[i])

extends RefCounted
const DEER="Veado-mateiro"
const CAIMAN="Jacaré-açu"
var g
var meshes={}
var markers=[]
var enabled=true
var cooldown=0.
var health=100.
var danger=0.
var last_damage=-10.
var splash
func _init(game):
 g=game

func model(parent,species,physical):
 var aquatic=species==CAIMAN
 if not meshes.has(species):
  var res=load("res://fauna/jacare.glb" if aquatic else "res://fauna/veado.glb").instantiate()
  var mesh=res.find_children("*","MeshInstance3D",true,false)[0].mesh
  var mat=mesh.surface_get_material(0)
  var a=mesh.surface_get_arrays(0)
  var v=a[Mesh.ARRAY_VERTEX]
  var normals=a[Mesh.ARRAY_NORMAL]
  var tangents=a[Mesh.ARRAY_TANGENT]
  for i in v.size():
   var p=v[i]
   var q=Vector3(-p.x,p.y,-p.z)
   if aquatic:
    q.x-=.064
    q.x*=1.18
    q.z+=.12
    q=q*Vector3(1.45,1.13,1.56)
   else:q=(q+Vector3.UP*.954)*Vector3(.77,.72,.85)
   v[i]=q
   normals[i]*=Vector3(-1,1,-1)
   if tangents:
    tangents[4*i]*=-1
    tangents[4*i+2]*=-1
  a[Mesh.ARRAY_VERTEX]=v
  a[Mesh.ARRAY_NORMAL]=normals
  a[Mesh.ARRAY_TANGENT]=tangents
  var normalized=ArrayMesh.new()
  normalized.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
  var skin=ShaderMaterial.new()
  skin.shader=load("res://fauna.gdshader")
  skin.set_shader_parameter("aquatic",aquatic)
  skin.set_shader_parameter("skin",mat.albedo_texture)
  skin.set_shader_parameter("detail",mat.normal_texture)
  meshes[species]=[normalized,skin,normalized.create_trimesh_shape()]
  res.free()
 var assets=meshes[species]
 var obj=g.item(parent,assets[0],Vector3.ZERO,assets[1].duplicate())
 if physical:g.collider(obj,assets[2])
 return obj.material_override

func populate():
 for animal in g.herd:
  animal.species="Capivara"
  prepare(animal)
 for pos in [Vector2(-10,-16),Vector2(-21,18),Vector2(-33,-43),Vector2(40,21),Vector2(35,-31),Vector2(-5,32),Vector2(13,-16),Vector2(23,7),Vector2(16,30)]:
  var n=Node3D.new()
  g.add_child(n)
  var water=g.land(pos.x,pos.y)<0
  var species=CAIMAN if water else DEER
  if not water:pos=g.atlas.empty(pos)
  n.position=Vector3(pos.x,-.16 if water else g.land(pos.x,pos.y),pos.y)
  n.rotation.y=g.rng.randf()*TAU
  var weight=g.rng.randi_range(105,223) if water else g.rng.randi_range(24,46)
  n.scale=Vector3.ONE*pow(weight/(160. if water else 35.),.333)
  var anim=model(n,species,true)
  var a={"node":n,"species":species,"skin":anim,"legs":[],"down":false,"alert":0.,"turn":g.rng.randf_range(2.,6.),"stride":0.,"walk":water,
   "weight":weight,"sex":"Macho" if g.rng.randf()<.5 else "Fêmea","age":"Adulto","tone":"875738","fur":"Escamas escuras" if water else "Castanha"}
  prepare(a)
  g.herd.append(a)

func prepare(a):
 a.wound=0.
 a.shock=0.
 a.blood=0.
 a.lunge=0.
 a.near=false
 a.heading=a.node.rotation.y
 a.pulse=g.rng.randf()*TAU
 a.gait=0.
 a.shots=0

func impact(a):
 a.shots+=1
 a.record.shots=a.shots
 a.shock=.38
 var critical=false
 for key in ["Coração","Pulmão","Encéfalo"]:
  if a.record.organs.contains(key):critical=true
 if critical or a.shots>=2:
  finish(a)
 else:
  a.wound=g.rng.randf_range(4.2,7.)
  flee(a)
  trace(a)
  g.inform("Animal ferido   •   Siga os vestígios",2.4)

func finish(a):
 a.down=true
 a.fall=0.
 a.lunge=0.
 a.wound=0.
 if a.has("skin"):
  a.skin.set_shader_parameter("speed",0.)
  a.skin.set_shader_parameter("reaction",0.)
  a.skin.set_shader_parameter("cycle",0.)
 g.inform("Aproxime-se e pressione E para examinar")

func flee(a):
 var d=g.cam.position-a.node.position
 a.heading=atan2(d.x,d.z)
 a.alert=6.
 a.lunge=0.

func trace(a):
 var p=a.node.position
 p.y=maxf(.018,g.land(p.x,p.z)+.027)
 var marker=Node3D.new()
 g.add_child(marker)
 marker.rotation.y=a.node.rotation.y
 marker.position=p
 var mat=g.mat("851f14")
 mat.emission_enabled=true
 mat.emission=Color("941e0d")
 for j in 4:
  var blot=g.orb(marker,Vector3(j*.036,0,j*j*.02),Vector3(.127-j*.026,.018,.17-j*.035),mat)
  blot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 markers.append({"node":marker,"time":g.clock,"mat":mat,"water":a.species==CAIMAN})

func hints(hud):
 if not enabled or g.aim:return
 var closest=4.2
 var label=""
 for m in markers:
  var p=m.node.position+Vector3.UP*.22
  var d=p.distance_to(g.cam.position)
  if d>12. or g.cam.is_position_behind(p):continue
  var xy=g.cam.unproject_position(p)
  var age=g.clock-m.time
  var col=Color("ffd382") if age<45 else Color("bd9573")
  xy.y+=3*sin(g.clock*3.-m.time)
  hud.line(xy+Vector2(-5,-4),xy,col)
  hud.line(xy+Vector2(5,-4),xy,col)
  if d<closest:
   closest=d
   label=("Sangue fresco" if age<45 else "Sangue antigo")+"  •  %d s" % int(age)
 if label:hud.txt(hud.get_viewport_rect().size.x*.5,hud.get_viewport_rect().size.y-164,label,18,Color("ffd382"),true)

func tick(dt):
 cooldown=maxf(0.,cooldown-dt)
 danger=maxf(0.,danger-dt)
 if g.clock-last_damage>12:health=minf(100.,health+dt*4)
 for m in markers.duplicate():
  var age=g.clock-m.time
  if age>180. or (m.water and age>85):
   m.node.queue_free()
   markers.erase(m)
  elif age>45:m.mat.emission_enabled=false
  elif enabled:m.mat.emission_energy_multiplier=.5+.36*sin(g.clock*3.)
  else:m.mat.emission_energy_multiplier=0.
 for a in g.herd:
  var n=a.node
  var aqua=a.species==CAIMAN
  var deer=a.species==DEER
  if a.down:
   if a.fall<1.:
    a.fall=minf(1.,a.fall+dt*1.85)
    var side=signf(a.record.point.x+.0001)
    n.rotation.z=-side*smoothstep(.08,.94,a.fall)*(1.5 if not aqua else .19)
    n.position.y=(-.117 if aqua else g.land(n.position.x,n.position.z)+n.scale.y*((.17 if deer else .238)*a.fall-.085*sin(a.fall*PI)))
    for j in a.legs.size():
     if j!=a.record.leg:a.legs[j].rotation.x=lerpf(a.legs[j].rotation.x,.6,dt*9)
   continue
  var delta=g.cam.position-n.position
  var d=delta.length()
  a.shock=maxf(0.,a.shock-dt)
  var jerk=sin(a.shock/.38*PI)
  a.pulse+=dt*2.1
  if a.wound>0:
   a.wound-=dt
   a.blood-=dt
   if a.blood<=0:
    trace(a)
    a.blood=.48
   if a.wound<=0:
    finish(a)
    continue
  elif aqua:
   # Uma única tentativa por aproximação. Afastar-se rearma o encontro.
   if d>7:a.near=false
   if d<2.75 and not a.near:
    a.near=true
    if cooldown<=0 and g.rng.randf()<.045:
     a.lunge=1.15
     cooldown=38.
     g.inform("Jacaré-açu em alerta!",1.)
    else:flee(a)
   if a.lunge>0:
    a.lunge-=dt
    a.heading=atan2(-delta.x,-delta.z)
    if d<1.65:
     health=maxf(0.,health-32)
     danger=.66
     last_damage=g.clock
     g.fx.walk("water",false,true)
     g.inform("Mordida   •   Afaste-se do jacaré-açu")
     flee(a)
  else:
   if not deer:
    a.voice-=dt
    if a.voice<=0 and d<32:
     g.fx.call_animal(n)
     a.voice=g.rng.randf_range(40.,85.)
   var noise=(17 if g.sprint else (3 if g.low else 8))*(.56 if g.quiet else 1.)
   var sight=(15 if not g.low else 7)*(.55 if g.equipped else 1.)
   var seen=d<sight and delta.normalized().dot(-n.basis.z)>.12
   if seen:
    var ray=PhysicsRayQueryParameters3D.create(n.position+Vector3.UP*(1.45 if deer else .97),g.cam.position)
    seen=g.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
   if seen or (g.moving and d<noise) or d<2.35:
    if a.alert<=0:flee(a)
    a.alert=maxf(4.,a.alert)
  a.alert-=dt
  a.turn-=dt
  if a.turn<0:
   a.turn=g.rng.randf_range(2.,6.)
   a.walk=aqua or not a.walk
   if a.alert<=0:a.heading+=g.rng.randf_range(-1.17,1.17)
  var speed=4.6 if a.lunge>0 else ((2.8 if aqua else (5.6 if deer else 3.65)) if a.alert>0 or a.wound>0 else (.53 if a.walk else 0.))
  speed*=1.-jerk*.86
  n.rotation.y=lerp_angle(n.rotation.y,a.heading,minf(1.,dt*(9 if not aqua or a.lunge>0 else 3)))
  var p=n.position-n.basis.z*speed*dt
  var ground=g.land(p.x,p.z)
  if g.blocked(p.x,p.z) or (ground>-.53 if aqua else ground<.09):
   a.heading=n.rotation.y+1.51
   n.rotation.y+=dt*3.
  else:n.position=p
  a.stride+=dt*(1.42+speed*(2.6 if deer else 3.9))
  a.gait=lerpf(a.gait,minf(speed*.56,1.),minf(1.,dt*7))
  n.position.y=(-.116+.021*sin(a.pulse) if aqua else g.land(n.position.x,n.position.z)+.015*a.gait*abs(sin(a.stride)))+jerk*.082
  n.rotation.z=.132*jerk
  if a.has("skin"):
   a.skin.set_shader_parameter("speed",a.gait)
   a.skin.set_shader_parameter("cycle",a.stride)
   a.skin.set_shader_parameter("pulse",a.pulse)
   a.skin.set_shader_parameter("reaction",jerk+a.lunge)
  else:
   n.rotation.x=.017*sin(a.pulse)+jerk*.115
   for i in 4:
    var phase=a.stride+(PI if i in [1,2] else 0.)
    a.legs[i].rotation.x=sin(phase)*.53*a.gait
    a.legs[i].position.y=.398+maxf(0.,cos(phase))*.071*a.gait

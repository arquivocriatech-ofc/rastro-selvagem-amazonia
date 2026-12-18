extends Node3D

var rng=RandomNumberGenerator.new()
var obstacles=[]
var wood
var wall
var iron
var metal
var bark
var boats=[]
var ground_noise=FastNoiseLite.new()
var foliage={}

var env=Environment.new()

func bank(z):
 return 4.6+smoothstep(30.,69.,absf(z))*32.+sin(z*.092)*2.1+sin(z*.255)*.54
func shore(x,z):
 return maxf(bank(z)-x,x-29.0-4.0*sin(z*.124))
func land(x,z):
 var d=shore(x,z)
 var forest=smoothstep(0.,14.,maxf(absf(x)-5,absf(z)-13))
 return .54+clampf(d-2.,-8.,0.)*.35+forest*(1.55+ground_noise.get_noise_2d(x,z)*3.2)*smoothstep(2.,10.,d)
func dock(x,z):
 return x>1.4 and x<10.1 and absf(z+3)<1
func floor_at(x,z):
 return maxf(land(x,z),.68 if dock(x,z) else -10.)
func blocked(x,z,r=.28):
 if absf(z)>67 or x< -52 or x>52: return true
 for a in obstacles:
  if absf(a.x-x)<a.z+r and absf(a.y-z)<a.w+r: return true
 return false
func mat(c,texture_name="",tiling=1.):
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 if texture_name:
  var folder="res://arte/"+texture_name+"/"
  m.albedo_texture=load(folder+"color.jpg")
  m.normal_enabled=true
  m.normal_texture=load(folder+"normal.jpg")
  m.uv1_scale=Vector3.ONE*tiling
  m.uv1_triplanar=true
  m.uv1_world_triplanar=true
  m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 return m
func item(parent,mesh,p,m=null):
 var node=MeshInstance3D.new()
 parent.add_child(node)
 node.mesh=mesh
 node.position=p
 if m: node.material_override=m
 return node
func box(parent,p,size,m):
 var b=BoxMesh.new()
 b.size=size
 var obj=item(parent,b,p,m)
 if size.length()>.2:
  var base=BoxShape3D.new()
  base.size=size
  collider(obj,base)
 return obj
func collider(parent,shape):
 var s=StaticBody3D.new()
 var c=CollisionShape3D.new()
 c.shape=shape
 s.add_child(c)
 parent.add_child(s)
func orb(parent,p,size,m):
 var b=SphereMesh.new()
 b.radial_segments=16
 b.rings=9
 var obj=item(parent,b,p,m)
 obj.scale=size
 return obj
func rod(parent,a,b,r,m,top=-1.):
 var mesh=CylinderMesh.new()
 mesh.radial_segments=32 if parent!=self else 10
 mesh.height=a.distance_to(b)
 mesh.top_radius=top if top>=0 else r
 mesh.bottom_radius=r
 var o=item(parent,mesh,(a+b)*.5,m)
 o.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
 return o

func build():
 rng.seed=230945
 ground_noise.frequency=.044
 ground_noise.seed=1451
 wood=mat("beaa91","wood_plank_wall",.55)
 wall=mat("d0b392","wood_plank_wall",.37)
 bark=mat("beb29a","bark_brown_02",.37)
 iron=mat("bda799","worn_corrugated_iron",.33)
 metal=mat("303539")
 metal.metallic=.75
 metal.roughness=.32
 await progress(14,"Preparando a iluminação")
 lighting()
 await progress(23,"Modelando o terreno e o rio")
 terrain()
 reflection_setup()
 await progress(36,"Montando o acampamento")
 hut(Vector3(-4.35,.54,-2.6),true)
 hut(Vector3(-4.8,.54,-12.2),false)
 pier()
 await progress(46,"Distribuindo a vegetação")
 await plant()
 await progress(74,"Formando as copas das palmeiras")
 canopy()

func lighting():
 var we=WorldEnvironment.new()
 add_child(we)
 we.environment=env
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 var sky=ProceduralSkyMaterial.new()
 sky.sky_top_color=Color("5792bc")
 sky.sky_horizon_color=Color("bad2db")
 sky.ground_horizon_color=Color("748c80")
 sky.ground_bottom_color=Color("465043")
 env.sky.sky_material=sky
 env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
 env.ambient_light_energy=.64
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.tonemap_exposure=1.05
 env.ssao_enabled=true
 env.ssr_enabled=false
 env.adjustment_enabled=true
 env.adjustment_contrast=1.025
 env.adjustment_saturation=1.01
 env.fog_enabled=true
 env.fog_density=.0038
 env.fog_light_color=Color("729586")
 env.fog_sun_scatter=.055
 env.volumetric_fog_enabled=true
 env.volumetric_fog_density=.0026
 env.volumetric_fog_length=65
 env.volumetric_fog_albedo=Color("bfc5ad")
 env.volumetric_fog_anisotropy=.35
 var sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-38,113,0)
 sun.light_color=Color("ffdfaa")
 sun.light_energy=3.4
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=78
 sun.light_angular_distance=.55
 sun.light_volumetric_fog_energy=.55

func terrain():
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in range(321):
  for i in range(281):
   var x=(i-140)*.5
   var z=(j-160)*.5
   var width=absf(x+sin(z*.24)*1.8+1)
   var w=1.-smoothstep(1.,3.,width+ground_noise.get_noise_2d(x*5,z*5))
   var clearing=1.-smoothstep(5.,9.,Vector2(x,z).length())
   s.set_color(Color(maxf(w,clearing),0,0))
   s.set_uv(Vector2(x,z))
   s.add_vertex(Vector3(x,land(x,z),z))
   if i*j>0:
    var k=i+j*281
    for h in [k-282,k-281,k,k-282,k,k-1]:s.add_index(h)
 s.generate_normals()
 s.generate_tangents()
 var soil=ShaderMaterial.new()
 soil.shader=load("res://solo.gdshader")
 for pair in [["mata","forest_ground_04/color"],["trilha","mud_forest/color"],["pedras","damp_beach_sand/color"],["barro","mud_forest/normal"],["relevo","forest_ground_04/normal"]]:
  soil.set_shader_parameter(pair[0],load("res://arte/"+pair[1]+".jpg"))
 var g=item(self,s.commit(),Vector3.ZERO,soil)
 g.create_trimesh_collision()
 var water=PlaneMesh.new()
 water.size=Vector2(45,160)
 water.subdivide_depth=180
 water.subdivide_width=65
 var wet=ShaderMaterial.new()
 wet.shader=load("res://agua2.gdshader")
 wet.set_shader_parameter("ondas",load("res://arte/river_small_rocks/normal.jpg"))
 river_material=wet
 item(self,water,Vector3(14,0,0),wet).layers=2

func hut(pos,shop):
 var h=Node3D.new()
 add_child(h)
 h.position=pos
 h.rotation.y=.62
 obstacles.append(Vector4(pos.x,pos.z,2.5,2.55))
 box(h,Vector3(0,.21,0),Vector3(5,.4,4),wood)
 box(h,Vector3(0,1.73,-1.9),Vector3(5,2.8,.14),wall)
 for x in [-2.37,2.37]:
  box(h,Vector3(x,1.7,1.87),Vector3(.16,3.4,.16),wood)
  box(h,Vector3(x,1.6,-.55),Vector3(.14,2.45,2.72),wall)
  box(h,Vector3(x*.62,3.51,0),Vector3(3.18,.15,5.1),iron).rotation.z=-sign(x)*.32
  box(h,Vector3(x*.62,3.4,2.4),Vector3(3.18,.24,.18),wood).rotation.z=-sign(x)*.32
 box(h,Vector3(0,.12,2.2),Vector3(2.5,.22,.55),wood)
 box(h,Vector3(0,.85,.77),Vector3(4.6,.9,.22),wall)
 box(h,Vector3(0,1.33,.77),Vector3(4.8,.11,.7),wood)
 box(h,Vector3(0,2.87,1.93),Vector3(4.72,.66,.13),wood)
 var label=Label3D.new()
 h.add_child(label)
 label.text="LOJA DE ARMAS" if shop else "ALOJAMENTO"
 label.font_size=88
 label.pixel_size=.0047
 label.modulate=Color("ecdaaf")
 label.shaded=true
 label.outline_size=5
 label.position=Vector3(0,2.87,2.004)
 var lamp=mat("ffc66d")
 lamp.emission_enabled=true
 lamp.emission=Color("ffad46")
 lamp.emission_energy_multiplier=4.
 for x in [-1.84,1.84]:
  rod(h,Vector3(x,2.32,1.45),Vector3(x,2.59,1.45),.098,lamp)
  rod(h,Vector3(x,2.58,1.45),Vector3(x,2.75,1.45),.17,metal,.045)
  var l=OmniLight3D.new()
  h.add_child(l)
  l.position=Vector3(x,2.29,1.49)
  l.light_energy=4.
  l.light_color=Color("ffb45b")
  l.omni_range=4
 if shop:
  var lamp2=OmniLight3D.new()
  h.add_child(lamp2)
  lamp2.position=Vector3(.24,2.31,-.44)
  lamp2.light_color=Color("ffaf61")
  lamp2.light_energy=4.2
  lamp2.omni_range=3.6
  for i in range(3):
   var y=1.58+.35*i
   box(h,Vector3(-.42,y,-1.74),Vector3(.75,.15,.09),wood).rotation.z=.12
   rod(h,Vector3(-.12,y+.06,-1.74),Vector3(.94,y+.06,-1.74),.038,metal)
   rod(h,Vector3(-.19,y+.16,-1.74),Vector3(.22,y+.16,-1.74),.055,metal)
   box(h,Vector3(1.34,1.43+.22*i,.78),Vector3(.56,.21,.34),mat("595c40"))
func pier():
 var planks=mat("ae9681","wood_planks",.32)
 planks.normal_scale=.5
 for i in 30:
  box(self,Vector3(1.52+i*.29,.6+sin(i*5.2)*.009,-3),Vector3(.276,.15,2),planks)
 for z in [-4,-2]:
  for x in [3.,6.1,9.8]:
   rod(self,Vector3(x,-2.5,z),Vector3(x,1.17,z),.11,planks)
 for i in 2:
  var boat=Node3D.new()
  add_child(boat)
  boat.position=Vector3(7.35,0,-1.16-i*3.68)
  boats.append(boat)
  obstacles.append(Vector4(boat.position.x,boat.position.z,2.5,.48))
  var hull=mat("338c8c" if i==0 else "b87038","wood_planks",.5)
  for j in 16:
   var a=(j-7.5)/8.
   var width=.53*(1.-pow(a,4))
   var y=.24*pow(a,4)
   box(boat,Vector3(a*2.55,y,0),Vector3(.33,.11,width*1.85),wood)
   for side in [-1,1]:
    box(boat,Vector3(a*2.55,.14+y,width*side),Vector3(.39,.44,.075),hull).rotation.y=side*atan(.83*a*a*a)
   if j in [4,8,11]:box(boat,Vector3(a*2.55,.29,0),Vector3(.23,.06,width*2),wood)

func template(id):
 var root=load("res://arte/"+id+"/"+id+".gltf").instantiate()
 var m=root.find_children("*","MeshInstance3D",true,false)[0].mesh
 root.free()
 return m

func plant():
 var ids=["fern_02","shrub_02","grass_medium_02","calathea_orbifolia_01","anthurium_botany_01"]
 var shapes=[]
 for id in ids:shapes.append(template(id))
 for i in 8900:
  if i%1800==0:await progress(48+int(i/500.),"Plantando a floresta")
  var x=rng.randf_range(-61,61)
  var z=rng.randf_range(-74,74)
  if shore(x,z)<1.4 or (x> -8 and x<4 and z> -16 and z<9) or absf(x+sin(z*.24)*1.8+1)<1.3: continue
  var p=Vector3(x,land(x,z)-.045,z)
  var b=Basis(Vector3.UP,rng.randf()*TAU)
  var k=rng.randi_range(0,4)
  if i<630:
   var sz=rng.randf_range(.6,1.55)
   var r=.26*sz
   obstacles.append(Vector4(x,z,r,r))
   var t=rod(self,p-Vector3.UP*.5,p+Vector3(.52,9,0)*sz,r,bark,.12*sz)
   collider(t,t.mesh.create_convex_shape())
   for j in 4:
    var a=b.rotated(Vector3.UP,1.57*j)
    var end=p+a*Vector3(2.1,7+j*.58,.5)*sz
    rod(self,p+Vector3(.3,4+j*.63,0)*sz,end,.136*sz,bark,.05)
    scatter(1,end-Vector3.UP*sz,a,sz*5.1)
    if i<200: rod(self,p+Vector3.UP*1.4*sz,p+a*Vector3(1,-.27,0)*sz,r*.62,bark,.055)
  else:
   scatter(k,p,b,rng.randf_range(.85,2.45))
 for i in 270:
  var z=rng.randf_range(-18,15)
  var x=rng.randf_range(-11,bank(z))
  if (x> -7.8 and x<1.65 and z<8) or dock(x,z) or shore(x,z)<1.15:continue
  scatter([0,2,3,4][i%4],Vector3(x,land(x,z)-.025,z),Basis(Vector3.UP,i),rng.randf_range(.7,1.8))
 # Vegetação ciliar, moitas e árvores que enquadram o caminho.
 for i in 510:
  var z=rng.randf_range(-55,42)
  var x=30.8+4*sin(z*.124)+rng.randf_range(0,10)
  scatter(1,Vector3(x,land(x,z)-.2,z),Basis(Vector3.UP,i),rng.randf_range(2.,6.9))
 for i in 120:
  var x=rng.randf_range(-6.5,-1.12)
  var z=rng.randf_range(1.85,5.8)
  if x> -1.9 and z<4.4:continue
  scatter([2,2,0,3,0][i%5],Vector3(x,land(x,z)-.04,z),Basis(Vector3.UP,i),rng.randf_range(.9,1.82))
 for i in 200:
  var z=rng.randf_range(-36,-6.5)
  var x=bank(z)-rng.randf_range(.96,2.2)
  if z< -18 or z> -10:scatter([0,1,2,3][i%4],Vector3(x,land(x,z)-.035,z),Basis(Vector3.UP,i),rng.randf_range(.95,1.65))
 for point in [Vector3(-3.65,.54,3.9),Vector3(3.6,.54,4.3),Vector3(-1.65,.54,-8.2)]:
  var tr=rod(self,point-Vector3.UP*.25,point+Vector3.UP*12,.47,bark,.24)
  collider(tr,tr.mesh.create_convex_shape())
  obstacles.append(Vector4(point.x,point.z,.42,.42))
  for j in 7:
   var vec=Vector3.FORWARD.rotated(Vector3.UP,j*.897)
   rod(self,point+Vector3.UP*1.6,point+vec*1.6-Vector3.UP*.09,.33,bark,.07)
   var end=point+vec*3.3+Vector3.UP*(6+j*.67)
   rod(self,point+Vector3.UP*(4+j*.59),end,.17,bark,.065)
   scatter(1,end-Vector3.UP*1.45,Basis(Vector3.UP,j),4.)
 for key in foliage:
  var list=foliage[key]
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=shapes[key.z]
  mm.instance_count=list.size()
  for j in list.size(): mm.set_instance_transform(j,list[j])
  var inst=MultiMeshInstance3D.new()
  add_child(inst)
  inst.multimesh=mm
  if key.z==1:
   inst.lod_bias=.45
   inst.set_meta("canopy",true)
  if key.z!=1:
   inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   inst.layers=4
  inst.visibility_range_end=85 if key.z==1 else 26
  inst.visibility_range_end_margin=4
 await progress(68,"Preparando as árvores das margens")
 for v in [Vector3(-8,3.1,4),Vector3(-9,3.2,-8),Vector3(1.6,2.2,-15),Vector3(2,3.4,9),Vector3(-5,3.8,6)]:
  var t=item(self,template("island_tree_02"),Vector3(v.x,land(v.x,v.z),v.z))
  t.scale=Vector3.ONE*v.y
  t.layers=4
  t.lod_bias=.38
  obstacles.append(Vector4(v.x,v.z,.55,.55))
func scatter(k,p,b,sz):
 var key=Vector3i(floori(p.x/17),floori(p.z/17),k)
 if not foliage.has(key):foliage[key]=[]
 foliage[key].append(Transform3D(b.scaled(Vector3.ONE*sz),p))
var mirror=SubViewport.new()
var reflected=Camera3D.new()
var river_material
func progress(amount,label):
 var game=get_tree().current_scene
 game.percent=amount
 game.stage=label
 game.hud.queue_redraw()
 await RenderingServer.frame_post_draw
 await get_tree().process_frame

func reflection_setup():
 mirror.size=Vector2i(576,324)
 mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
 add_child(mirror)
 mirror.add_child(reflected)
 reflected.cull_mask=1
 reflected.far=78
 mirror.mesh_lod_threshold=6.
 reflected.near=.12
 river_material.set_shader_parameter("reflexo",mirror.get_texture())

func reflect_water(camera,force=false):
 if not force:
  if shore(camera.position.x,camera.position.z)>25 or Engine.get_process_frames()%3!=0:return
 reflected.position=camera.position*Vector3(1,-1,1)
 reflected.rotation=Vector3(-camera.rotation.x,camera.rotation.y,0)
 reflected.fov=camera.fov
 mirror.render_target_update_mode=SubViewport.UPDATE_ONCE

# Folhas pinadas, com nervura curva e folíolos independentes.
func fronds():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 15:
  var dir=Vector3.FORWARD.rotated(Vector3.UP,j*2.39996)
  var side=dir.cross(Vector3.UP)
  var len=rng.randf_range(2.15,3.65)*(1.-.04*j)
  var height=.65+j*.136
  var color=Color("4b7724").lerp(Color("a1b443"),rng.randf()*.67)
  for i in 36:
   var t=i/36.
   var next=t+.028
   var p=dir*len*t+Vector3.UP*(height*t*2.2-t*t*2.63)
   var q=dir*len*next+Vector3.UP*(height*next*2.2-next*next*2.63)
   for sign1 in [-1,1]:
    var w=(.075+.38*sin(PI*t))*rng.randf_range(.88,1.12)
    var tip=p+dir*.34+side*w*sign1-Vector3.UP*w*.76
    var mid=(p+tip)*.5+Vector3.UP*.1
    var b=mid+dir*.063
    for v in [p,q,mid,mid,q,b,mid,b,tip,p,q,p+side*.026*sign1,q,q+side*.026*sign1,p+side*.026*sign1]:
     st.set_color(color.darkened(.15) if v==p else color)
     st.add_vertex(v)
 st.generate_normals()
 var mesh=st.commit()
 var leaves=StandardMaterial3D.new()
 leaves.cull_mode=BaseMaterial3D.CULL_DISABLED
 leaves.vertex_color_use_as_albedo=true
 leaves.vertex_color_is_srgb=true
 leaves.roughness=.56
 leaves.backlight_enabled=true
 leaves.backlight=Color("47532b")
 mesh.surface_set_material(0,leaves)
 return mesh

func canopy():
 var canopy_mesh=fronds()
 var trunk=mat("aeac88","palm_tree_bark",.67)
 var spots=[Vector2(-4.45,3.58),Vector2(2.9,4.1),Vector2(1.3,-6.8),Vector2(-1.8,-9.3),Vector2(-7,-2.8),Vector2(2.5,8.2)]
 for i in 230:
  var z=rng.randf_range(-60,60)
  var x=rng.randf_range(-48.,47.)
  if i<58:x=bank(z)-rng.randf_range(1.3,4.) if i%2 else 30.8+sin(z*.124)*4
  if shore(x,z)<1.1 or (x> -9 and x<5 and absf(z)<16):continue
  spots.append(Vector2(x,z))
 for s in spots:
  var base=Vector3(s.x,land(s.x,s.y)-.12,s.y)
  var length=rng.randf_range(4,10) if absf(s.x)>5 or absf(s.y)>12 else rng.randf_range(3.9,5.5)
  var top=base+Vector3(rng.randf_range(-1.3,1.3),length,rng.randf_range(-.8,.8))
  var bole=rod(self,base,top,.126,trunk,.069)
  collider(bole,bole.mesh.create_convex_shape())
  obstacles.append(Vector4(s.x,s.y,.11,.11))
  var leaves=item(self,canopy_mesh,top)
  leaves.rotation.y=rng.randf()*TAU
  leaves.scale=Vector3.ONE*rng.randf_range(.73,1.23)
  leaves.visibility_range_end=68
 var leafmat=mat("977347","forest_leaves_03",2.5)
 leafmat.cull_mode=BaseMaterial3D.CULL_DISABLED
 var leaf=SphereMesh.new()
 leaf.radial_segments=6
 leaf.rings=3
 leaf.material=leafmat
 var pebbles=SphereMesh.new()
 pebbles.radial_segments=7
 pebbles.rings=4
 pebbles.material=mat("a69a89","river_small_rocks",1.6)
 for j in 2:
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.use_colors=true
  mm.mesh=leaf if j==0 else pebbles
  mm.instance_count=1050
  for i in 1050:
   var z=rng.randf_range(-22,15)
   var x=rng.randf_range(-9,bank(z)) if not j else bank(z)+rng.randf_range(-1.3,1.5)
   var p=Vector3(x,land(x,z)+.01,z)
   var size1=rng.randf_range(.045,.17)
   var b=Basis(Vector3.UP,rng.randf()*TAU).rotated(Vector3.RIGHT,rng.randf_range(-.19,.19))
   mm.set_instance_transform(i,Transform3D(b*Basis.from_scale(Vector3(.5,.045 if not j else .26,1.)*size1),p))
  var inst=MultiMeshInstance3D.new()
  add_child(inst)
  inst.multimesh=mm
  inst.visibility_range_end=40

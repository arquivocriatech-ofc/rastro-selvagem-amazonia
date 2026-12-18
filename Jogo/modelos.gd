extends RefCounted
var g
func _init(owner_game):
 g=owner_game

# Seções transversais no eixo longitudinal, interpoladas em curvas cúbicas.
func form(parent,profile,material,shape=1.,steps=4):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rings=[]
 for row in profile:rings.append(Vector4(row[0],row[1],row[2],row[3]))
 var sides=32
 for i in (rings.size()-1)*steps+1:
  var j=mini(floori(float(i)/steps),rings.size()-2)
  var f=float(i)/steps-j
  var a=rings[maxi(j-1,0)]
  var b=rings[j]
  var c=rings[j+1]
  var d=rings[mini(j+2,rings.size()-1)]
  var r=.5*((b*2.)+(c-a)*f+(a*2.-b*5.+c*4.-d)*f*f+(b*3.-c*3.+d-a)*f*f*f)
  for k in sides:
   var u=TAU*k/sides
   var x=cos(u)
   var y=sin(u)
   st.set_uv(Vector2(float(k)/sides,r.x))
   st.add_vertex(Vector3(sign(x)*pow(absf(x),shape)*maxf(.0001,r.z),r.y+sign(y)*pow(absf(y),shape)*maxf(.0001,r.w),r.x))
   if i>0:
    var idx=i*sides+k
    var adj=i*sides+(k+1)%sides
    for v in [idx-sides,idx,adj,idx-sides,adj,adj-sides]:st.add_index(v)
 st.generate_normals()
 st.generate_tangents()
 return g.item(parent,st.commit(),Vector3.ZERO,material)

func capy(n,tone,physical):
 var fur=ShaderMaterial.new()
 fur.shader=load("res://pelagem.gdshader")
 fur.set_shader_parameter("tom",Color(tone))
 var dark=g.mat("422e24")
 var iris=g.mat("17110c")
 iris.roughness=.14
 var ear=g.mat("986750")
 var skin=g.mat("63402a")
 var body=form(n,[[-.776,.619,.001,.002],[-.765,.622,.084,.083],[-.716,.63,.129,.125],[-.60,.668,.149,.149],[-.49,.679,.16,.153],[-.39,.625,.158,.18],[-.294,.546,.188,.218],[-.182,.501,.213,.253],[.036,.475,.239,.277],[.251,.48,.235,.286],[.405,.467,.183,.247],[.508,.45,.084,.15],[.535,.453,.001,.001]],fur)
 if physical:g.collider(body,body.mesh.create_trimesh_shape())
 bristles(n,body.mesh,Color(tone))
 g.orb(n,Vector3(0,.657,-.76),Vector3(.177,.092,.058),dark)
 g.rod(n,Vector3(-.08,.592,-.765),Vector3(.08,.592,-.765),.004,dark)
 var legs=[]
 for side in [-1,1]:
  g.orb(n,Vector3(side*.055,.668,-.784),Vector3(.035,.018,.015),iris)
  g.orb(n,Vector3(side*.145,.726,-.565),Vector3(.047,.044,.048),iris)
  g.orb(n,Vector3(side*.157,.735,-.576),Vector3.ONE*.008,g.mat("efe6cc"))
  g.orb(n,Vector3(side*.128,.823,-.441),Vector3(.074,.102,.053),dark).rotation.z=-side*.48
  g.orb(n,Vector3(side*.129,.825,-.466),Vector3(.05,.066,.014),ear).rotation.z=-side*.48
  for j in 6:
   g.rod(n,Vector3(side*.112,.604+j*.009,-.735),Vector3(side*(.165+.008*j),.565+j*.02,-.72-j*.01),.00086,skin,.0002)
  for z in [-.214,.301]:
   var leg=Node3D.new()
   n.add_child(leg)
   legs.append(leg)
   leg.position=Vector3(side*.136,.398,z)
   var limb=fur.duplicate()
   limb.set_shader_parameter("tom",Color(tone).darkened(.3))
   limb.set_shader_parameter("limb",true)
   var rear=z>0
   var thigh=form(leg,[[-.127,0,.002,.002],[-.073,0,.064,.077],[.01,0,.093,.122 if rear else .084],[.12,-.01,.073,.079],[.225,-.033 if rear else 0.,.046,.047],[.325,.006,.036,.035],[.372,.031,.033,.038],[.38,.038,.001,.001]],limb)
   thigh.rotation.x=PI/2
   g.orb(leg,Vector3(0,-.367,-.041),Vector3(.09,.061,.14),dark)
   for j in [-1,0,1]:
    g.orb(leg,Vector3(j*.029,-.38,-.094),Vector3(.03,.031,.071),iris)
   if physical:
    g.collider(thigh,thigh.mesh.create_convex_shape())
 return legs

func rifle(root,with_hands=true):
 var wood=g.mat("cf884c","fine_grained_wood",2.4)
 var glove=g.mat("917f5b","brown_leather",3.5)
 var fabric=g.mat("6d7750","denim_fabric",3.2)
 for m in [wood,glove,fabric]:
  m.uv1_world_triplanar=false
  m.normal_scale=.54
 wood.roughness=.33
 var steel=g.mat("454950")
 steel.metallic=.82
 steel.roughness=.29
 var edge=g.mat("737878")
 edge.metallic=.87
 edge.roughness=.23
 var rubber=g.mat("1a1e20")
 var glass=g.mat("235054")
 glass.metallic=.44
 glass.emission_enabled=true
 glass.emission=Color("081319")
 glass.roughness=.07
 form(root,[[-.49,-.019,.002,.002],[-.484,-.019,.018,.015],[-.425,-.023,.024,.02],[-.18,-.028,.032,.034],[-.08,-.028,.03,.038],[.013,-.026,.024,.029],[.063,-.043,.02,.033],[.11,-.062,.024,.056],[.173,-.067,.026,.067],[.337,-.075,.028,.081],[.34,-.075,.001,.001]],wood,.72)
 g.rod(root,Vector3.ZERO,Vector3(0,0,-.93),.014,steel,.008)
 g.rod(root,Vector3(0,.006,.032),Vector3(0,.006,-.245),.021,steel)
 g.rod(root,Vector3(.02,.006,0),Vector3(.062,-.024,.014),.0065,edge)
 g.orb(root,Vector3(.063,-.024,.014),Vector3.ONE*.026,steel)
 g.box(root,Vector3(.022,.008,-.061),Vector3(.006,.016,.085),edge)
 g.box(root,Vector3(0,.012,-.91),Vector3(.005,.018,.013),steel)
 for z in [-.16,-.036]:
  g.box(root,Vector3(0,.036,z),Vector3(.029,.025,.023),steel)
  g.rod(root,Vector3(0,.065,z+.009),Vector3(0,.065,z-.009),.023,rubber)
  for x in [-.021,.021]:g.orb(root,Vector3(x,.061,z),Vector3.ONE*.009,edge)
 g.rod(root,Vector3(0,.065,.052),Vector3(0,.065,-.293),.017,steel)
 for row in [[.058,-.027,.032,.03],[-.027,-.054,.03,.017],[-.18,-.23,.017,.038],[-.23,-.306,.038,.038]]:
  g.rod(root,Vector3(0,.065,row[0]),Vector3(0,.065,row[1]),row[2],steel,row[3])
 for i in 13:
  var z=.063-i*.0036
  g.rod(root,Vector3(0,.065,z),Vector3(0,.065,z-.0019),.0325,rubber)
 var lens=g.rod(root,Vector3(0,.065,.064),Vector3(0,.065,.061),.029,glass)
 lens.material_override=ShaderMaterial.new()
 lens.material_override.shader=load("res://lente.gdshader")
 for i in 7:
  var ring=g.rod(root,Vector3(0,.065,.056+i*.0008),Vector3(0,.065,.0566+i*.0008),.030-i*.00022,edge)
  ring.scale.y=.5
 g.rod(root,Vector3(0,.065,-.102),Vector3(0,.096,-.102),.015,steel)
 for i in 5:
  g.rod(root,Vector3(0,.095+i*.002,-.102),Vector3(0,.0965+i*.002,-.102),.017,rubber)
 g.rod(root,Vector3(0,.065,-.102),Vector3(.038,.065,-.102),.015,steel)
 var guard=Vector3(0,-.06,-.052)
 for i in 14:
  var ang=i*PI/14
  var next=(i+1)*PI/14
  g.rod(root,guard+Vector3(0,-.038*sin(ang),.054*cos(ang)),guard+Vector3(0,-.038*sin(next),.054*cos(next)),.0038,steel)
 g.rod(root,guard+Vector3(0,.004,0),guard+Vector3(0,-.022,-.008),.004,edge)
 if not with_hands:return
 # Manga, punho e dedos independentes.
 var wrist=Vector3(-.057,-.083,-.35)
 var elbow=Vector3(-.21,-.245,-.077)
 g.rod(root,elbow,wrist,.071,fabric,.047)
 for i in 7:
  var a=elbow.lerp(wrist,.35+i*.09)
  g.rod(root,a,a+Vector3(.009,.009,-.016),.066-i*.002,fabric,.062-i*.002)
 g.rod(root,wrist,wrist+Vector3(-.021,-.021,.037),.05,glove,.057)
 g.orb(root,Vector3(-.025,-.059,-.369),Vector3(.113,.073,.14),glove)
 for i in 4:
  var q=Vector3(.026,-.051,-.332-.024*i)
  g.orb(root,q,Vector3(.027,.048,.026),glove)
  g.orb(root,q+Vector3(.002,.022,0),Vector3(.022,.027,.024),glove)
 g.orb(root,Vector3(-.032,-.022,-.39),Vector3(.034,.042,.094),glove).rotation.x=.44
var coats={}
func bristles(n,mesh,tone):
 if not coats.has(tone):
  var arr=mesh.surface_get_arrays(0)
  var idx=arr[Mesh.ARRAY_INDEX]
  var pts=arr[Mesh.ARRAY_VERTEX]
  var normals=arr[Mesh.ARRAY_NORMAL]
  var rand1=RandomNumberGenerator.new()
  rand1.seed=2101
  var st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  for i in range(0,idx.size(),3):
   var a=pts[idx[i]]
   var b=pts[idx[i+1]]
   var c=pts[idx[i+2]]
   var normal=normals[idx[i]]
   var count=roundi((b-a).cross(c-a).length()*4700)
   for k in count:
    var v=a.lerp(b,rand1.randf()).lerp(c,rand1.randf())
    var dir=(Vector3(0,-.43,.86)+normal*.49).normalized()
    var cross1=dir.cross(normal).normalized()*.0015
    st.set_normal(normal)
    st.set_color(tone.lerp(Color("e5b175"),rand1.randf_range(-.18,.48)))
    st.add_vertex(v-cross1)
    st.add_vertex(v+cross1)
    st.add_vertex(v+dir*rand1.randf_range(.009,.028))
  var furmat=StandardMaterial3D.new()
  furmat.cull_mode=BaseMaterial3D.CULL_DISABLED
  furmat.vertex_color_use_as_albedo=true
  furmat.vertex_color_is_srgb=true
  furmat.roughness=.85
  st.set_material(furmat)
  coats[tone]=st.commit()
 var hair=g.item(n,coats[tone],Vector3.ZERO)
 hair.visibility_range_end=18
 hair.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

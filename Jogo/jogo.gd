extends "res://vale.gd"
var cam=Camera3D.new()
var gun=Node3D.new()
var hud
var test=false
var clock=0.
var phase=0.
var aim=false
var kick=0.
var swim=false
var moving=false
var sprint=false
var low=false
var stamina=100.
var mode=""
var message=""
var message_left=0.
var ammo=5
var reserve=25
var reloading=0.
var cash=0
var xp=0
var coat=false
var boots=false
var equipped=false
var quiet=false
var herd=[]
var fx

var loading=true
var percent=0
var stage="Iniciando o vale"
var journal=[]
var selected=0
var pending={}
var holstered=false
var models
var preview
var display
var viewer
var anatomy=false
var lite=false
const Report=preload("res://registro.gd")

var atlas
var wildlife
var tablet
var jump_height=0.
var vertical=0.
var recovery=0.
var sway=0.
var smoke=[]
var sensitivity=1.
var open_amount=0.
var game_volume=.85
var resting=false

func jump():
 if swim or jump_height>0 or vertical>0 or stamina<12 or mode!="":return
 vertical=5.1
 stamina-=12.
 low=false

func puff():
 var origin=gun.to_global(Vector3(0,0,-.941))
 if aim:origin=cam.to_global(Vector3(0,-.07,-1.2))
 for i in 7:
  var vapor=mat("e4e2ce")
  vapor.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  vapor.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  vapor.albedo_color.a=.11
  var obj=orb(self,origin,Vector3.ONE*.018,vapor)
  obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  obj.layers=2
  smoke.append({"obj":obj,"life":.38+randf()*.27,"vel":-cam.global_basis.z*randf_range(.25,1.)+Vector3(randf_range(-.17,.18),randf_range(.08,.41),0)})

func recoil(dt):
 var prev=recovery
 var old=sway
 recovery=move_toward(recovery,0.,dt*.134)
 sway=move_toward(sway,0.,dt*.035)
 cam.rotation.x=clampf(cam.rotation.x+recovery-prev,-1.45,1.45)
 cam.rotation.y+=sway-old
 for s in smoke.duplicate():
  s.life-=dt
  s.obj.position+=s.vel*dt
  s.obj.scale+=Vector3.ONE*.31*dt
  s.obj.material_override.albedo_color.a=maxf(0.,s.life*.13)
  if s.life<=0:
   s.obj.queue_free()
   smoke.erase(s)

func toggle_quality():
 lite=not lite
 set_quality()
 inform("Qualidade leve" if lite else "Qualidade alta")
 save_progress()
func full():
 var win=get_window()
 win.mode=Window.MODE_FULLSCREEN if win.mode!=Window.MODE_FULLSCREEN else Window.MODE_WINDOWED

func effect_audio():
 AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.001,game_volume)))
 if not fx.birds:fx.bird.stop()

func _ready():
 atlas=preload("res://atlas.gd").new(self)
 wildlife=preload("res://fauna.gd").new(self)
 test=OS.get_cmdline_user_args().has("teste")
 hud=load("res://hud.gd").new()
 hud.game=self
 add_child(hud)
 models=preload("res://modelos.gd").new(self)
 await progress(5,"Lendo a mochila")
 fx=load("res://sons.gd").new()
 add_child(fx)
 if not test:load_progress()
 effect_audio()
 await build()
 set_quality()
 await progress(82,"Preparando os sons da mata")
 atlas.build()
 tablet=preload("res://tablet.gd").new()
 tablet.game=self
 add_child(tablet)
 await progress(89,"Povoando as margens")
 fauna()
 wildlife.populate()
 add_child(cam)
 cam.near=.024
 cam.far=180
 cam.fov=69
 cam.position=Vector3(0,2.17,6.9)
 cam.rotation.x=-.126
 cam.add_child(gun)
 tablet.make_grip()
 gun.rotation.y=.34
 var bounce=OmniLight3D.new()
 cam.add_child(bounce)
 bounce.light_cull_mask=2
 bounce.light_energy=.38
 bounce.light_color=Color("ffe9bb")
 bounce.position=Vector3(-.18,.16,-.12)
 bounce.omni_range=1.35
 models.rifle(gun)
 for part in gun.get_children():
  if part is MeshInstance3D:part.layers=2
 create_viewer()
 await progress(96,"Ajustando a luz do amanhecer")
 reflect_water(cam,true)
 await progress(100,"Acampamento Central")
 loading=false
 atlas.tick(0.)
 if test:capture()
 else:
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  inform("Tab   Mochila      •      F1   Controles",5.)

func create_viewer():
 preview=SubViewport.new()
 preview.size=Vector2i(840,570)
 preview.transparent_bg=true
 preview.own_world_3d=true
 preview.render_target_update_mode=SubViewport.UPDATE_DISABLED
 preview.msaa_3d=Viewport.MSAA_4X
 add_child(preview)
 viewer=Camera3D.new()
 preview.add_child(viewer)
 viewer.projection=Camera3D.PROJECTION_ORTHOGONAL
 viewer.size=1.29
 viewer.position=Vector3(0,.55,2)
 viewer.rotation.x=-.065
 var light=DirectionalLight3D.new()
 preview.add_child(light)
 light.rotation_degrees=Vector3(-44,-35,0)
 light.light_energy=2.3
 var rim=DirectionalLight3D.new()
 preview.add_child(rim)
 rim.rotation_degrees=Vector3(-20,148,0)
 rim.light_color=Color("ffdf9c")
 rim.light_energy=2.

func show_item(r):
 if display:display.free()
 display=Node3D.new()
 preview.add_child(display)
 viewer.size=1.29
 if r.is_empty():
  models.rifle(display,false)
  display.position=Vector3(.295,.48,0)
  display.rotation=Vector3(.08,PI*.5,-.08)
 else:
  var limbs=[]
  if r.species=="Capivara":limbs=models.capy(display,r.tone,false)
  else:wildlife.model(display,r.species,false)
  if r.get("leg",-1)>=0:limbs[r.leg].rotation.x=r.pose
  viewer.size=2.93 if r.species=="Jacaré-açu" else (1.98 if r.species=="Veado-mateiro" else 1.29)
  Report.mark(self,display,r)
  display.rotation_order=EULER_ORDER_XYZ
  display.rotation.y=-atan2(r.normal.x,r.normal.z)
  display.rotation.x=asin(clampf(r.normal.y,-1,1))*.3
  if r.species=="Jacaré-açu":
   display.rotation.y=signf(display.rotation.y+.001)*1.24
   display.rotation.x=.38
  if anatomy:
   display.rotation.y+=.86
   display.position=Vector3.UP*.43-display.basis*center_item()
   show_organs(r)
  display.position=Vector3.UP*.43-display.basis*center_item()
 preview.render_target_update_mode=SubViewport.UPDATE_ALWAYS

func center_item():
 var r=pending.record if mode=="collect" else journal[selected]
 return Vector3(0,0.,.24) if r.species=="Jacaré-açu" else Vector3.UP*(.68 if r.species=="Veado-mateiro" else .42)

func show_organs(r):
 var ghost=mat("6ca69e")
 ghost.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 ghost.albedo_color.a=.14
 for piece in display.find_children("*","MeshInstance3D",true,false):
  if piece.mesh is ArrayMesh and piece.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]==null:
   piece.hide()
  else:piece.material_override=ghost
 for vol in Report.volumes(r.species):
  var hit=r.organs.contains(vol[0])
  var paint=mat("ef9033" if hit else "557b76")
  paint.emission_enabled=true
  paint.emission=Color("ae5612" if hit else "172926")
  paint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  paint.albedo_color.a=.74 if hit else .34
  orb(display,vol[1],vol[2]*2.,paint)
 var tracer=mat("ffe489")
 tracer.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 rod(display,r.point,r.point+r.direction*.50,.0045,tracer)
 orb(display,r.point,Vector3.ONE*.04,tracer)

func weight():
 return 2.4+.004*(ammo+reserve)+(.8 if equipped else .4)+(1.2 if quiet else .7)
func manage(k):
 match k:
  KEY_1:
   if reloading<=0:holstered=not holstered
  KEY_2:
   if boots:quiet=not quiet
   else:inform("Botas disponíveis na loja a partir do nível 2")
  KEY_3:
   if coat:equipped=not equipped
   else:inform("Camo da Mata disponível na loja a partir do nível 5")
  KEY_R:
   if reloading<=0 and ammo<5 and reserve:
    var take=mini(5-ammo,reserve)
    ammo+=take
    reserve-=take
    fx.play_fx("load")
  KEY_H:
   selected=0
   if journal.size()>0:panel("history")
   else:inform("Nenhuma coleta registrada")
 save_progress()
func confirm_collect():
 if mode!="collect" or not herd.has(pending):return
 var r=pending.record
 cash+=r.value
 xp+=r.xp
 journal.push_front(r)
 if not save_progress():
  cash-=r.value
  xp-=r.xp
  journal.pop_front()
  return
 pending.node.queue_free()
 herd.erase(pending)
 pending={}
 panel("")
 inform("+ R$ %d      + %d XP       Nível %d" % [r.value,r.xp,level()],4.)

func take_image(file):
 if mode!="":open_amount=1.
 for i in 8:await get_tree().process_frame
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../"+file+".png"))
func capture():
 for i in 85:await get_tree().process_frame
 await take_image("acampamento-03")
 print("Primitivas: ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," FPS: ",Engine.get_frames_per_second())
 var ok=await checks()
 get_tree().quit(0 if ok else 1)

func inform(s,t=2.6):
 message=s
 message_left=t

func save_file():
 return 'user://ensaio.cfg' if test else 'user://vale.cfg'
func load_progress():
 if not FileAccess.file_exists(save_file()):return
 var cfg=ConfigFile.new()
 if cfg.load(save_file())==OK:
  atlas.opened=cfg.get_value("jogo","areas",[0])
  atlas.visited=cfg.get_value("jogo","trilha",{})
  sensitivity=cfg.get_value("jogo","sens",1.)
  game_volume=cfg.get_value("jogo","volume",.85)
  wildlife.enabled=cfg.get_value("jogo","pistas",true)
  fx.birds=cfg.get_value("jogo","aves",true)
  cash=cfg.get_value("jogo","saldo",0)
  xp=cfg.get_value("jogo","xp",0)
  coat=cfg.get_value("jogo","casaco",false)
  boots=cfg.get_value("jogo","botas",false)
  equipped=cfg.get_value("jogo","camuflado",coat)
  quiet=cfg.get_value("jogo","silencioso",boots)
  reserve=cfg.get_value("jogo","reserva",25)
  lite=cfg.get_value("jogo","leve",false)
  journal=cfg.get_value("jogo","historico",[])
  holstered=cfg.get_value("jogo","guardada",false)
  ammo=cfg.get_value("jogo","carga",5)
func save_progress():
 var cfg=ConfigFile.new()
 var data={"areas":atlas.opened,"trilha":atlas.visited,"sens":sensitivity,"volume":game_volume,"pistas":wildlife.enabled,"aves":fx.birds,"leve":lite,"historico":journal,"guardada":holstered,"saldo":cash,"xp":xp,"casaco":coat,"botas":boots,"camuflado":equipped,"silencioso":quiet,"reserva":reserve,"carga":ammo}
 for k in data:cfg.set_value("jogo",k,data[k])
 if cfg.save(save_file())!=OK:
  inform("Não foi possível salvar o progresso.")
  return false
 return true
func level():
 return 1+floori(xp/100.)
func shop(n):
 match n:
  1:
   if reserve>=25: return inform("Reserva cheia")
   reserve=25
  2:
   if not boots:
    if cash<400 or level()<2:return inform("Requer nível 2 e R$ 400")
    cash-=400
    boots=true
   quiet=not quiet
  3:
   if not coat:
    if cash<1200 or level()<5:return inform("Requer nível 5 e R$ 1.200")
    cash-=1200
    coat=true
   equipped=not equipped
 inform("Equipamento atualizado")
 save_progress()
func panel(name_):
 if mode=="" and name_!="":open_amount=0.
 if name_=="collect" and (pending.is_empty() or not herd.has(pending) or pending.node.position.distance_to(cam.position)>=3.):return
 if name_=="history" and journal.is_empty():
  inform("Nenhuma coleta registrada")
  return
 mode=name_
 if mode=="map":
  tablet.selected=atlas.locate(atlas.pos())
  atlas.focus=atlas.pos() if atlas.zoom>1. else Vector2.ZERO
  atlas.update_map()
 if mode!="":
  gun.hide()
  cam.fov=69
  if not pending.is_empty() and pending.node.position.distance_to(cam.position)>3.:pending={}
 else:
  save_progress()
  open_amount=0.
 anatomy=false
 if mode=="bag":show_item({})
 elif mode=="collect":show_item(pending.record)
 elif mode=="history":show_item(journal[selected])
 else:preview.render_target_update_mode=SubViewport.UPDATE_DISABLED
 aim=false
 message_left=0
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if mode=="" else Input.MOUSE_MODE_VISIBLE
func set_quality():
 get_viewport().scaling_3d_scale=.77 if lite else 1.
 env.volumetric_fog_enabled=not lite
 env.ssao_enabled=not lite
 mirror.size=Vector2i(384,216) if lite else Vector2i(576,324)
 get_viewport().mesh_lod_threshold=4. if lite else 2.4
 for obj in get_children():
  if obj is DirectionalLight3D:obj.directional_shadow_max_distance=45 if lite else 78
  if obj is MultiMeshInstance3D and obj.has_meta("canopy"):
   obj.visibility_range_end=63 if lite else 85
   obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if lite else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _input(e):
 if loading or test:return
 if mode!="" and (e is InputEventMouseButton or e is InputEventMouseMotion):
  tablet.handle(e)
  return
 if e is InputEventKey and e.pressed and not e.echo:
  var k=e.physical_keycode
  if k==KEY_X and mode in ["collect","history"]:
   anatomy=not anatomy
   show_item(pending.record if mode=="collect" else journal[selected])
   return
  if k==KEY_SPACE and mode=="":jump()
  if k==KEY_TAB:
   panel("bag" if not mode in ["bag","history"] else "")
   return
  if mode=="collect" and k in [KEY_E,KEY_ENTER]:
   confirm_collect()
   return
  if mode=="pause" and k==KEY_H:manage(k)
  if mode=="bag" and k in [KEY_1,KEY_2,KEY_3,KEY_R,KEY_H]:
   manage(k)
   return
  if mode=="history":
   if k in [KEY_H,KEY_ESCAPE]:
    panel("bag")
    return
   if k in [KEY_LEFT,KEY_RIGHT]:
    selected=posmod(selected+(1 if k==KEY_RIGHT else -1),journal.size())
    show_item(journal[selected])
  match e.physical_keycode:
   KEY_ESCAPE,KEY_F1:panel("pause" if mode=="" else "")
   KEY_M:panel("map" if mode!="map" else "")
   KEY_F6:toggle_quality()
   KEY_F11:full()
   KEY_E:
    if mode=="shop":panel("")
    elif mode=="":interact()
   KEY_R:
    if mode=="" and not swim and ammo<5 and reserve>0 and reloading<=0:
     reloading=1.6
     aim=false
     fx.play_fx("load")
   KEY_1,KEY_2,KEY_3:
    if mode=="shop" and near_shop():shop(e.physical_keycode-KEY_1+1)
   KEY_Q:
    if mode=="pause":
     save_progress()
     get_tree().quit()
   KEY_HOME:
    if mode=="pause":atlas.travel(0)
 if mode!="":return
 if e is InputEventMouseMotion:
  var sens=(.00072 if aim else .0023)*sensitivity
  cam.rotation.y-=e.relative.x*sens
  cam.rotation.x=clampf(cam.rotation.x-e.relative.y*sens,-1.45,1.45)
 if e is InputEventMouseButton:
  if e.button_index==MOUSE_BUTTON_RIGHT: aim=e.pressed and not holstered and not swim and reloading<=0
  if e.button_index==MOUSE_BUTTON_LEFT and e.pressed:fire()

func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and not loading and not test:save_progress()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not test and is_node_ready() and not loading:panel("pause")

func fire():
 if holstered or kick>.02 or reloading>0 or swim:return
 if ammo==0:
  inform("R   Recarregar" if reserve else "Reponha a munição na loja")
  return
 ammo-=1
 save_progress()
 kick=.125
 fx.play_fx("shot")
 var dir=-cam.global_basis.z
 var ray=PhysicsRayQueryParameters3D.create(cam.position,cam.position+dir*125)
 var hit=get_world_3d().direct_space_state.intersect_ray(ray)
 puff()
 recovery=.054 if aim else .079
 sway=randf_range(-.012,.012)
 cam.rotation.x=minf(1.45,cam.rotation.x+recovery)
 cam.rotation.y+=sway
 for a in herd:
  if a.down:continue
  if hit and a.node.is_ancestor_of(hit.collider):
   a.record=Report.entry(a,hit,dir,cam.position)
   a.record.leg=-1
   for j in a.legs.size():
    if a.legs[j].is_ancestor_of(hit.collider):
     a.record.leg=j
     a.record.pose=a.legs[j].rotation.x
     a.record.zone="Pata dianteira" if j%2==0 else "Pata traseira"
   Report.mark(self,a.node,a.record)
   wildlife.impact(a)
  elif a.node.position.distance_to(cam.position)<55:wildlife.flee(a)

func near_shop():
 return Vector2(cam.position.x+4.35,cam.position.z+2.6).length()<5.3
func prompt():
 for a in herd:
  if a.down and a.node.position.distance_to(cam.position)<3.:return "E   Examinar "+a.species.to_lower()
 if Vector2(cam.position.x+4.35,cam.position.z+2.6).length()<5.3:return "E   Loja do acampamento"
 return ""
func interact():
 if prompt().contains("Loja"):panel("shop")
 for a in herd:
  if a.down and a.node.position.distance_to(cam.position)<3.:
   pending=a
   panel("collect")
   return

func fauna():
 for coord in [Vector2(1.65,-11),Vector2(-1,-25),Vector2(-12,12),Vector2(-21,-18),Vector2(33,0),Vector2(37,-19),Vector2(0,28),Vector2(-5,43)]:
  var n=Node3D.new()
  add_child(n)
  n.position=Vector3(coord.x,land(coord.x,coord.y),coord.y)
  var shade=rng.randi_range(0,2)
  var tone=["906040","755036","aa7244"][shade]
  var legs=models.capy(n,tone,true)
  n.rotation.y=1.25
  var mass=rng.randi_range(36,67)
  n.scale=Vector3.ONE*pow(mass/51.,.333)
  herd.append({"node":n,"legs":legs,"down":false,"alert":0.,"turn":rng.randf_range(3.,8.),"stride":0.,"walk":false,
   "weight":mass,"age":"Jovem" if mass<42 else "Adulto","sex":"Macho" if rng.randf()<.5 else "Fêmea",
   "tone":tone,"fur":["Castanha","Escura","Dourada"][shade],"voice":rng.randf_range(5.,23.)})
func _process(dt):
 if loading:return
 hud.queue_redraw()
 if mode!="":open_amount=minf(1.,open_amount+dt*3.45)
 tablet.grip()
 tablet.queue_redraw()
 if not test and mode in ["collect","history"] and (Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_D)):
  display.rotation.y+=(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)))*dt*2.
  display.position=Vector3.UP*.43-display.basis*center_item()
 message_left-=dt
 if mode!="":return
 dt=minf(dt,.06)
 clock+=dt
 for boat in boats:
  boat.position.y=.024*sin(clock*1.5+boat.position.z)
  boat.rotation.x=.024*sin(clock*1.8)
 if reloading>0:
  reloading-=dt
  if reloading<=0:
   var take=mini(5-ammo,reserve)
   ammo+=take
   reserve-=take
   save_progress()
 kick=maxf(0.,kick-dt*.21)
 recoil(dt)
 move_player(dt)
 atlas.tick(dt)
 wildlife.tick(dt)
 fx.soundscape(dt)
 reflect_water(cam)
func key(k):
 return float(Input.is_physical_key_pressed(k)) if not test else 0.
func move_player(dt):
 var axis=Vector3(key(KEY_D)-key(KEY_A),0,key(KEY_S)-key(KEY_W)).normalized()
 moving=axis.length()>0
 low=key(KEY_CTRL)>0 and not swim and jump_height<=0
 sprint=moving and not low and not aim and key(KEY_SHIFT)>0 and stamina>1
 stamina=clampf(stamina+dt*(-15 if sprint else (-3 if swim and moving else 11)),0,100)
 var speed=(2. if stamina>0 else 1.) if swim else (5.7 if sprint else (1.38 if low or aim else 3.2))
 var p=cam.position
 var step=axis.rotated(Vector3.UP,cam.rotation.y)*speed*dt
 if not blocked(p.x+step.x,p.z):p.x+=step.x
 if not blocked(p.x,p.z+step.z):p.z+=step.z
 var ground=floor_at(p.x,p.z)
 swim=ground< -1.13
 if swim:
  aim=false
  jump_height=0.
  vertical=0.
 elif vertical!=0 or jump_height>0:
  vertical-=dt*14.
  jump_height=maxf(0.,jump_height+vertical*dt)
  if jump_height<=0.:
   vertical=0.
   fx.walk("wood" if dock(p.x,p.z) else "dirt",false,true)
 var before=phase
 if jump_height==0:phase+=step.length()*2.45
 if int(before/PI)!=int(phase/PI):
  var surface="grass" if absf(p.x+sin(p.z*.24)*1.8+1)>2.6 else "dirt"
  if shore(p.x,p.z)<2.:surface="sand"
  if swim or ground<0:surface="water"
  if dock(p.x,p.z):surface="wood"
  fx.walk(surface,quiet or low,sprint)
 var lift=.065 if swim else (.034 if sprint else .018)
 var eye=maxf(.36,ground+(1.03 if low else 1.63))
 p.y=lerpf(p.y,eye+jump_height+lift*sin(phase)+.009*sin(clock*1.6),minf(1,dt*12))
 cam.position=p
 cam.fov=lerpf(cam.fov,23. if aim else 69.,minf(1,dt*16))
 gun.visible=not holstered and not swim and not aim
 gun.rotation.x=-.112+kick*1.65-.61*sin(maxf(reloading,0.)*PI/1.6)
 gun.position=Vector3(.187+.006*cos(phase),-.217+.005*sin(phase),-.392+kick*.54)

func checks():
 assert(floor_at(16.,0.)< -1.13 and floor_at(7.,-3.)>.5)
 assert(herd.size()==17)
 for terrain in ["dirt","wood","grass","sand","water"]:
  for clip in fx.samples[terrain]:assert(clip.get_length()>.03)
  fx.walk(terrain,false,false)
 for clip in fx.calls:assert(clip.get_length()>.5)
 assert(fx.players[4].playing)
 fx.call_animal(herd[1].node)
 print("ÁUDIO OK")
 assert(Report.entry(herd[0],{"position":herd[0].node.to_global(Vector3(.2,.25,.32)),"normal":Vector3.RIGHT},Vector3.DOWN,cam.position).organs=="Nenhum órgão detectado")
 cam.position=Vector3(15,2,0)
 move_player(.02)
 assert(swim and not gun.visible)
 cam.position=Vector3(1.6,1.91,1.5)
 cam.look_at(Vector3(12.,.23,-8.))
 move_player(.02)
 assert(not swim and gun.visible)
 await take_image("rio-03")
 var a=herd[0]
 a.node.position=Vector3(0,.54,-5)
 a.node.rotation.y=PI*.5
 a.alert=0.
 a.walk=false
 cam.position=Vector3(0,2.17,-2)
 cam.look_at(a.node.to_global(Vector3(0,.54,-.14)))
 await get_tree().physics_frame
 await get_tree().physics_frame
 cam.look_at(a.node.to_global(Vector3(0,.54,-.14)))
 fire()
 assert(ammo==4 and a.down)
 assert(a.record.organs.contains("Pulmão"))
 cam.position.z=-3.3
 interact()
 assert(mode=="collect" and cash==0 and not a.record.organs.is_empty())
 panel("")
 interact()
 await take_image("coleta-03")
 anatomy=true
 show_item(a.record)
 await take_image("trajetoria-03")
 confirm_collect()
 confirm_collect()
 assert(cash>=400 and xp==100 and journal.size()==1)
 shop(2)
 assert(boots and quiet)
 cash=1200
 xp=400
 shop(3)
 assert(coat and equipped and cash==0)
 panel("bag")
 manage(KEY_1)
 assert(holstered)
 manage(KEY_1)
 await take_image("mochila-03")
 manage(KEY_H)
 assert(mode=="history")
 lite=true
 set_quality()
 assert(not env.ssao_enabled)
 lite=false
 set_quality()
 for page in ["shop","map","settings","pause"]:
  panel(page)
  await take_image(page+"-03")
 equipped=false
 journal=[]
 load_progress()
 assert(quiet and equipped and ammo==4 and xp==400 and journal.size()==1)
 var passed=await test_new()
 if passed:print("TESTES OK")
 for p in fx.players:p.stop()
 for p in find_children("*","AudioStreamPlayer3D",true,false):p.stop()
 await get_tree().create_timer(.4).timeout
 return passed
func test_new():
 panel("")
 jump()
 move_player(.06)
 assert(jump_height>.1)
 for i in 16:move_player(.05)
 assert(jump_height==0.)
 fx.delay=0.
 fx.soundscape(.05)
 assert(fx.bird.playing)
 var tree=fx.bird.position
 var original=cam.position
 atlas.travel(2)
 assert(cam.position==original and atlas.target==atlas.sites[2])
 cam.position=Vector3(atlas.target.x,3.,atlas.target.y)
 atlas.tick(.02)
 assert(atlas.opened.has(2) and atlas.explored(2)==100)
 assert(fx.bird.position==tree)
 atlas.travel(0)
 assert(atlas.pos()==atlas.sites[0])
 atlas.travel(2)
 assert(atlas.pos()==atlas.sites[2])
 atlas.opened=[0]
 load_progress()
 assert(atlas.opened.has(2))
 atlas.travel(0)
 panel("map")
 await take_image("exploracao-03")
 tablet.act("zoom+")
 assert(atlas.zoom>1.)
 assert(tablet.from_map(tablet.map_pos(Vector2(-6,14))).distance_to(Vector2(-6,14))<.01)
 panel("")
 var deer=herd[7]
 var cay=herd[-1]
 assert(deer.species=="Veado-mateiro" and cay.species=="Jacaré-açu")
 for critter in [deer,cay]:
  var water=critter==cay
  critter.node.position=Vector3(12,-.144,-9) if water else Vector3(0,.54,-5)
  critter.alert=0.
  critter.heading=1.36
  critter.node.rotation.y=1.36
  critter.walk=false
  critter.turn=20.
  cam.position=Vector3(10.8,2.22,-3.) if water else Vector3(0,2.17,.8)
  cam.look_at(critter.node.position+Vector3.UP*(.2 if water else .71))
  aim=water
  if water:cam.fov=23.
  mode=""
  for i in 12:await get_tree().process_frame
  cam.look_at(critter.node.position+Vector3.UP*(.09 if water else .71))
  await take_image("jacare-03" if water else "veado-03")
  critter.record=Report.entry(critter,{"position":critter.node.to_global(Vector3(.16,.11,.13)),"normal":critter.node.basis.x.normalized()},Vector3.DOWN,cam.position)
  critter.record.leg=-1
  wildlife.impact(critter)
  assert(not critter.down and critter.wound>0)
  var start=critter.node.position
  for j in 172:wildlife.tick(.05)
  assert(critter.down and critter.node.position.distance_to(start)>1. and wildlife.markers.size()>2)
  cam.position=critter.node.position+Vector3(0,1.3,.5)
  pending=critter
  panel("collect")
  await take_image("ficha-jacare-03" if water else "ficha-veado-03")
  panel("")
 panel("pause")
 var sample=herd[1]
 sample.node.position=Vector3(0,.54,-5)
 sample.node.rotation=Vector3(0,PI*.5,0)
 sample.walk=false
 sample.alert=0
 sample.heading=PI*.5
 sample.turn=6.
 cam.position=Vector3(0,2.17,-1)
 aim=false
 cam.fov=69.
 kick=0.
 move_player(.02)
 assert(not swim and not holstered)
 await get_tree().physics_frame
 await get_tree().physics_frame
 panel("")
 cam.look_at(sample.node.to_global(Vector3(0,.44,.34)))
 var pitch=cam.rotation.x
 fire()
 assert(cam.rotation.x>pitch and not smoke.is_empty(), "Recuo ou fumaça ausentes")
 assert(sample.wound>0., "Sem fuga após impacto")
 for j in 55:
  wildlife.tick(.04)
  recoil(.04)
 assert(sample.wound>0. and smoke.is_empty())
 cam.look_at(Vector3(0,.55,-5))
 await take_image("rastros-03")
 var test_cay=herd[-2]
 test_cay.node.position=Vector3(13,-.14,-10)
 test_cay.near=true
 test_cay.lunge=1.
 cam.position=Vector3(13.,.38,-9.1)
 wildlife.tick(.02)
 assert(wildlife.health==68.)
 print("MAPA, SALTO, ÁUDIO ESPACIAL, FAUNA E RASTROS OK")
 return true

extends Control
var game
const ink=Color("101c1c")
const panel=Color("1c302d")
const line=Color("35504a")
const white=Color("eef5ee")
const soft=Color("a4bdb1")
const gold=Color("ffc657")
const mint=Color("80dfbc")
const chart=Rect2(262,163,565,535)
var font=ThemeDB.fallback_font
var camp=preload("res://arte/capa.png")
var clothes=preload("res://arte/roupas.png")
var icons={}
var zones=[]
var hover=Vector2.ZERO
var dragging=false
var offset=Vector2.ZERO
var frame=Transform2D.IDENTITY
var source=Rect2()
var atlas
var selected=0
var hands=Node3D.new()
func rect(x,y,w,h,c,r=12,edge=Color.TRANSPARENT):
 var b=StyleBoxFlat.new()
 b.bg_color=c
 b.set_corner_radius_all(r)
 if edge.a>0:
  b.border_color=edge
  b.set_border_width_all(1)
 draw_style_box(b,Rect2(x,y,w,h))
func label(x,y,t,size=19,c=white,align=0):
 var width=font.get_string_size(str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 draw_string(font,Vector2(x-width*align*.5,y),str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func icon(x,y,id,s=24,c=soft):
 if id=="":return
 if not icons.has(id):icons[id]=load("res://icons/"+id+".svg")
 draw_texture_rect(icons[id],Rect2(x,y,s,s),false,c)
func hot(x,y,w,h,cmd):
 var a=Rect2(x,y,w,h)
 zones.append([a,cmd])
 return a.has_point(hover)
func button(x,y,w,t,cmd,id="",on=false):
 var over=hot(x,y,w,46,cmd)
 rect(x,y,w,46,(gold.lightened(.15) if over else gold) if on else (line if over else panel),11,line)
 var c=ink if on else white
 if id!="":icon(x+15,y+12,id,22,c)
 label(x+(w+ (24 if id else 0))*.5,y+30,t,17,c,1)
func row(x,y,w,id,t,val):
 icon(x,y-19,id,22,soft)
 label(x+35,y,t,18,soft)
 label(x+w,y,val,18,white,2)
 draw_line(Vector2(x,y+17),Vector2(x+w,y+17),line)
func make_grip():
 var g=game
 g.cam.add_child(hands)
 var cloth=g.mat("516041","denim_fabric",2.)
 var leather=g.mat("9a8861","brown_leather",4.)
 cloth.uv1_world_triplanar=false
 leather.uv1_world_triplanar=false
 var seam=g.mat("4f4738")
 for side in [-1,1]:
  var wrist=Vector3(side*.293,-.114,0)
  g.rod(hands,Vector3(.225*side,-.298,.037),wrist,.056,cloth,.044)
  g.rod(hands,wrist-Vector3.UP*.028,wrist,.044,seam,.046)
  g.orb(hands,wrist+Vector3.UP*.036,Vector3(.071,.116,.08),leather)
  for i in 4:
   var p=Vector3(side*.294,-.083+i*.019,.019)
   g.orb(hands,p,Vector3(.053,.023,.044),leather)
   g.orb(hands,p+Vector3(-side*.021,.001,.016),Vector3(.045,.021,.023),leather)
  g.orb(hands,wrist+Vector3(-side*.009,.033,.036),Vector3(.035,.094,.035),leather).rotation.z=.37*side
 for hand in hands.get_children():
  hand.layers=2
  hand.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 hands.hide()
func grip():
 if not hands.get_parent():return
 hands.visible=game.mode!=""
 if not hands.visible:return
 var s=get_viewport_rect().size
 var blend=1.-pow(1.-game.open_amount,3.)
 var ratio=minf(s.x/1530.,s.y/890.)/s.y
 var k=tan(deg_to_rad(game.cam.fov)*.5)*.64
 hands.scale=Vector3.ONE*ratio*k*2200.*(.79+.21*blend)
 hands.position=Vector3(-190.*k/s.y*(1.-blend),-855.*k/s.y*(1.-blend),-.32)
 hands.rotation.z=.24*(1.-blend)

func _draw():
 var g=game
 if g.loading or g.mode=="":return
 atlas=g.atlas
 zones.clear()
 var size2=get_viewport_rect().size
 var blend=1.-pow(1.-g.open_amount,3.)
 draw_rect(get_viewport_rect(),Color(.005,.012,.008,.49*blend))
 var s=minf(size2.x/1530.,size2.y/890.)*(.79+.21*blend)
 frame=Transform2D(-.24*(1.-blend),Vector2.ONE*s,0.,size2*.5+Vector2(-190,855)*(1.-blend))
 frame=frame.translated_local(Vector2(-665,-371))
 draw_set_transform_matrix(frame)
 rect(-37,-32,1404,821,Color(0,0,0,.48),69)
 rect(-33,-33,1396,808,Color("242b2a"),62,Color("697269"))
 rect(-26,-26,1382,794,Color("090f10"),56,Color("515b59"))
 rect(0,0,1330,742,ink,34,line)
 draw_circle(Vector2(665,-13),6,Color("28343a"))
 draw_circle(Vector2(665,-13),3,Color("111b1f"))
 for side in [-12,1342]:
  for i in 6:draw_circle(Vector2(side,110+8*i),2.1,Color("465450"))
 rect(577,752,176,4,Color("6c736c"),2)
 draw_line(Vector2(227,17),Vector2(227,725),line,1)
 draw_line(Vector2(246,76),Vector2(1304,76),line)
 icon(26,27,"mountain",35,gold)
 label(72,51,"RASTRO",24,white)
 label(73,69,"S E L V A G E M",11,soft)
 var nav=[["pause","compass","Início"],["map","map","Mapa"],["bag","backpack","Mochila"],["history","book-open","Registros"],["shop","shopping-bag","Loja"],["settings","sliders-horizontal","Ajustes"]]
 if not g.pending.is_empty() and g.herd.has(g.pending) and g.pending.node.position.distance_to(g.cam.position)<3.:nav.insert(3,["collect","scan-line","Coleta"])
 var j=0
 for a in nav:
  var y=114+62*j
  var active=g.mode==a[0]
  var over=hot(18,y,193,51,a[0])
  if active or over:rect(18,y,193,51,Color("364135") if active else panel,12)
  var c=gold if active else white if over else soft
  icon(34,y+13,a[1],25,c)
  label(74,y+33,a[2],19,c)
  j+=1
 label(31,604,"NÍVEL  %d" % g.level(),17,gold)
 label(198,604,"%d XP" % g.xp,16,soft,2)
 rect(31,618,167,5,line,2)
 rect(31,618,maxf(3,167*(g.xp%100)/100.),5,gold,2)
 button(22,661,183,"Guardar","close","x")
 icon(262,28,"tent-tree",24,mint)
 label(298,47,"VALE DO RIO VERDE   /   PARÁ",16,soft)
 icon(992,27,"wallet",24,mint)
 label(1028,47,"R$ %d" % g.cash,19)
 label(1250,47,"%02d:%02d" % [6+int(g.clock/3600.)%18,int(g.clock/60.)%60],18,soft,2)
 icon(1263,27,"battery-full",26,soft)
 var titles={"bag":"Mochila","map":"Mapa de campo","settings":"Ajustes","history":"Registros","collect":"Coleta","pause":"Painel de campo","shop":"Loja do acampamento"}
 label(262,133,titles[g.mode],37)
 match g.mode:
  "map":map_screen()
  "bag":bag()
  "history","collect":collection()
  "shop":store_screen()
  "settings":settings()
  "pause":home()
 if g.message_left>0:
  rect(370,678,815,48,Color("364135"),12,gold)
  label(777,709,g.message,18,gold,1)
 draw_set_transform_matrix(Transform2D.IDENTITY)

func home():
 rect(262,164,1029,235,panel,18)
 draw_texture_rect_region(camp,Rect2(262,164,1029,235),Rect2(0,157,1672,382),Color(.81,.85,.84))
 rect(262,164,1029,235,Color(.03,.09,.07,.55),15)
 icon(303,203,"tent-tree",45,gold)
 label(304,296,atlas.NAMES[atlas.locate(atlas.pos())],36)
 label(304,335,"%d de 7 acampamentos   •   %d %s" % [atlas.opened.size(),game.journal.size(),"coleta" if game.journal.size()==1 else "coletas"],19,white)
 button(1035,312,221,"Explorar","map","map",true)
 var i=0
 for a in [["map","Mapa","map","M"],["backpack","Mochila","bag","Tab"],["book-open","Registros","history","H"],["sliders-horizontal","Ajustes","settings",""]]:
  var x=262+i*260
  var over=hot(x,420,248,128,a[2])
  rect(x,420,248,128,line if over else panel,17)
  icon(x+23,443,a[0],37,mint)
  label(x+22,522,a[1],21)
  label(x+218,519,a[3],16,soft,2)
  i+=1
 label(265,595,"WASD   Mover      Shift   Correr      Ctrl   Agachar      Espaço   Pular      E   Interagir",18,soft)
 label(265,630,"Mouse   Mirar e disparar      R   Recarregar      M   Mapa      Tab   Mochila      Esc   Voltar",18,soft)
 button(262,663,225,"Sair do jogo","quit","log-out")
 button(1031,663,260,"Voltar ao vale","close","arrow-right",true)

func clothing(x,y,camouflage,w=122):
 var crop=Rect2(57,365 if camouflage else 209,131,140)
 draw_texture_rect_region(clothes,Rect2(x,y,w,w*1.07),crop)
func boots(x,y,active):
 var tint=white if active else Color(.71,.79,.7)
 draw_texture_rect_region(camp,Rect2(x-36,y-11,126,115),Rect2(268,449,91,83),tint)
func bag():
 var g=game
 label(1290,130,"Carga   %.2f kg" % g.weight(),19,mint,2)
 rect(262,163,562,286,panel,18)
 label(288,201,"CABOCLA  .22",20)
 label(800,201,"Guardada" if g.holstered else "Equipada",17,gold,2)
 draw_texture_rect(g.preview.get_texture(),Rect2(282,149,514,323),false)
 button(285,380,233,"Equipar" if g.holstered else "Guardar arma","equip","crosshair")
 button(532,380,264,"Recarregar","reload","boxes",true)
 row(857,200,431,"crosshair","Carregador","%d / 5" % g.ammo)
 row(857,259,431,"boxes","Reserva","%d cartuchos" % g.reserve)
 row(857,318,431,"shirt","Camuflagem","Ativa" if g.equipped else "Comum")
 row(857,377,431,"footprints","Passos","Silenciosos" if g.quiet else "Normais")
 button(855,406,434,"Histórico de coletas   •   %d" % g.journal.size(),"history","book-open")
 for i in 2:
  var x=262+i*524
  rect(x,476,502,203,panel,17)
  if i==0:clothing(x+24,503,g.equipped,133)
  else:boots(x+61,530,g.quiet)
  label(x+186,521,"VESTUÁRIO" if not i else "CALÇADOS",15,soft)
  label(x+186,562,("Camo da Mata" if g.equipped else "Jaqueta leve") if not i else ("Botas de trilha" if g.quiet else "Botas comuns"),23)
  button(x+186,600,271,"Trocar" if (g.coat if not i else g.boots) else "Ver na loja",("jacket" if not i else "boots") if (g.coat if not i else g.boots) else "shop","shirt" if not i else "footprints")

func collection():
 var g=game
 var history=g.mode=="history"
 var r=g.journal[g.selected] if history else g.pending.record
 label(1291,129,"Registro %d de %d" % [g.selected+1,g.journal.size()] if history else "Aguardando confirmação",18,gold,2)
 rect(262,163,561,423,panel,17)
 var area=Rect2(279,173,527,355)
 draw_texture_rect(g.preview.get_texture(),area,false)
 var p=g.display.to_global(r.point)
 var pos=area.position+g.viewer.unproject_position(p)/Vector2(g.preview.size)*area.size
 if g.anatomy:
  var end=g.display.to_global(r.point+r.direction*.50)
  var to=area.position+g.viewer.unproject_position(end)/Vector2(g.preview.size)*area.size
  draw_line(pos,to,gold,3,true)
  draw_circle(to,4,white)
 if (g.display.basis*r.normal).z>0:
  draw_arc(pos,11,0,TAU,48,gold,2.4,true)
  draw_circle(pos,3.5,gold)
 label(287,519,r.species,28)
 label(287,558,"%s   •   %s   •   %d kg" % [r.sex,r.age,r.weight],18,soft)
 var i=0
 for a in [["feather","Aspecto",r.fur],["crosshair","Arma",r.weapon],["route","Distância","%.1f m" % r.distance],["scan-line","Região",r.zone],["cross","Órgãos",r.organs],["wallet","Valor","R$ %d    •    +%d XP" % [r.value,r.xp]]]:
  row(854,205+62*i,433,a[0],a[1],a[2])
  i+=1
 label(853,577,"1 disparo registrado" if r.get("shots",1)==1 else "%d disparos registrados" % r.shots,17,soft)
 button(262,619,253,"A / D    Girar","rotate","rotate-3d")
 button(530,619,293,"X    "+("Superfície" if g.anatomy else "Anatomia"),"anatomy","scan-line")
 if history:
  button(854,619,210,"Anterior","prev","chevron-left")
  button(1077,619,212,"Próximo","next","chevron-right")
 else:button(854,619,435,"E   Coletar     + R$ %d" % r.value,"claim","circle-check",true)
 label(264,703,"Arraste o animal para girar.   •   Anatomia e trajetória simuladas.",16,soft)

func store_screen():
 var g=game
 var near=g.near_shop()
 label(1290,128,"Balcão disponível" if near else "Visite o acampamento central para comprar",17,mint if near else gold,2)
 for i in 3:
  var x=262+i*348
  rect(x,170,330,476,panel,16)
  var owned=[false,g.boots,g.coat][i]
  var active=[false,g.quiet,g.equipped][i]
  label(x+24,211,["REPOSIÇÃO","NÍVEL 2","NÍVEL 5"][i],16,gold)
  if i==2:clothing(x+78,237,true,172)
  elif i==1:boots(x+127,289,true)
  else:
   for j in 6:
    rect(x+71+j*32,282,23,94,Color("b99751"),6)
    rect(x+73+j*32,263,19,42,Color("9a693e"),10)
    rect(x+70+j*32,371,25,6,gold,2)
  label(x+24,463,["Cartuchos .22","Botas de trilha","Camo da Mata"][i],24)
  label(x+24,505,["Até 25 na reserva","Reduz o ruído dos passos","Reduz a visibilidade"][i],17,soft)
  button(x+24,567,282,("Tirar" if active else "Equipar") if owned else ["Grátis","R$ 400","R$ 1.200"][i],"buy"+str(i),"shopping-bag",near)

func settings():
 var g=game
 var i=0
 for a in [["sun","Gráficos","Leve" if g.lite else "Alta","quality"],["maximize","Exibição","Tela cheia / janela","full"],["footprints","Assistência de rastros","Ativa" if g.wildlife.enabled else "Desligada","tracks"],["bird","Tucanos","Ativos" if g.fx.birds else "Desligados","birds"],["volume-2","Volume","%d%%" % roundi(g.game_volume*100),"vol"],["mouse","Sensibilidade","%d%%" % roundi(g.sensitivity*100),"sens"]]:
  var y=160+i*88
  rect(262,y,1029,76,panel,14)
  icon(289,y+24,a[0],28,mint)
  label(340,y+47,a[1],20)
  if i<4:button(995,y+15,265,a[2],a[3])
  else:
   button(995,y+15,64,"−",a[3]+"-")
   label(1127,y+46,a[2],21,white,1)
   button(1196,y+15,64,"+",a[3]+"+")
  i+=1

func map_pos(p):
 return chart.position+((p+atlas.SIZE*.5)*4-source.position)/source.size*chart.size
func from_map(p):
 return (source.position+(p-chart.position)/chart.size*source.size)*.25-atlas.SIZE*.5
func map_screen():
 rect(262,163,565,535,Color("142226"))
 var px=4.*atlas.zoom
 var extent=chart.size/px
 var half=extent*.5
 var limit=(atlas.SIZE*.5-half).max(Vector2.ZERO)
 atlas.focus=atlas.focus.clamp(-limit,limit)
 source=Rect2((atlas.focus+atlas.SIZE*.5-half)*4,extent*4)
 var clipped=source.intersection(Rect2(0,0,416,536))
 draw_texture_rect_region(atlas.texture,Rect2(chart.position+(clipped.position-source.position)*atlas.zoom,clipped.size*atlas.zoom),clipped)
 var inner=chart.grow(-16)
 for j in atlas.sites.size():
  var p=map_pos(atlas.sites[j])
  if not inner.has_point(p):continue
  draw_circle(p,16,ink)
  icon(p.x-11,p.y-11,"tent-tree",22,mint if atlas.opened.has(j) else soft)
  if j!=0 and chart.grow(-49).has_point(p):
   var t=atlas.NAMES[j]
   var w=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
   rect(p.x-w*.5-5,p.y+17,w+10,20,Color(.02,.06,.05,.8),4)
   label(p.x,p.y+32,t,14,white,1)
  hot(p.x-17,p.y-17,34,34,"camp"+str(j))
 if atlas.target!=Vector2.INF:
  var t=map_pos(atlas.target)
  if inner.has_point(t):
   draw_circle(t,9,gold)
   draw_arc(t,14,0,TAU,36,gold,2)
 var player=map_pos(atlas.pos())
 if chart.has_point(player):
  var dir=Vector2.UP.rotated(-game.cam.rotation.y)
  var side=dir.orthogonal()
  draw_circle(player,15,Color(.02,.06,.05,.87))
  draw_colored_polygon(PackedVector2Array([player+dir*15,player-dir*10+side*10,player-dir*5,player-dir*10-side*10]),gold)
 rect(273,174,42,61,ink,9)
 label(294,195,"N",15,white,1)
 icon(281,200,"chevrons-up",26,gold)
 button(274,521,50,"+","zoom+")
 button(274,574,50,"−","zoom-")
 button(274,627,50,"","follow","locate-fixed")
 var here=atlas.locate(atlas.pos())
 label(1287,128,"%d / 7 acampamentos" % atlas.opened.size(),18,mint,2)
 label(855,189,"ACAMPAMENTOS",16,soft)
 label(1288,189,"ÁREA",16,soft,2)
 for i in 7:
  var y=205+i*56
  var over=hot(852,y,439,50,"camp"+str(i))
  rect(852,y,439,50,line if over else panel,10,gold if selected==i else Color.TRANSPARENT)
  icon(868,y+13,"tent-tree",23,mint if i in atlas.opened else soft)
  label(905,y+32,atlas.NAMES[i],18,gold if i==here else white)
  label(1274,y+32,"%d%%" % atlas.explored(i),17,mint if i in atlas.opened else soft,2)
 button(853,614,438,("Viajar" if selected in atlas.opened else "Marcar")+"   •   "+atlas.NAMES[selected],"travel","navigation",true)
 label(854,687,"Visite a tenda para revelar toda a região.",16,soft)
 label(264,725,"Marcar com clique   •   Arrastar   •   Roda para zoom   •   Direito limpa",15,soft)

func handle(e):
 if game.open_amount<.8:return
 hover=frame.affine_inverse()*e.position
 if e is InputEventMouseMotion:
  if e.button_mask&MOUSE_BUTTON_MASK_LEFT:
   if game.mode=="map" and dragging:
    var dv=e.relative/frame.get_scale().x
    offset+=dv
    atlas.focus-=dv/(4*atlas.zoom)
   if game.mode in ["history","collect","bag"] and hover.x<840:
    spin(e.relative.x*.008)
  return
 if e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
  if dragging and offset.length()<5 and game.mode=="map" and chart.has_point(hover):
   var pos=from_map(hover)
   if pos.abs().x<52 and pos.abs().y<67:atlas.target=pos
  dragging=false
  return
 if not e.pressed:return
 if game.mode=="map" and chart.has_point(hover):
  if e.button_index==MOUSE_BUTTON_RIGHT:
   atlas.target=Vector2.INF
   return
  if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
   var focus=from_map(hover)
   act("zoom+" if e.button_index==MOUSE_BUTTON_WHEEL_UP else "zoom-")
   atlas.focus=focus-(hover-chart.get_center())/(4*atlas.zoom)
   return
 if e.button_index!=MOUSE_BUTTON_LEFT:return
 for i in range(zones.size()-1,-1,-1):
  if zones[i][0].has_point(hover):
   act(zones[i][1])
   return
 dragging=game.mode=="map" and chart.has_point(hover)
 offset=Vector2.ZERO
func spin(radians):
 game.display.rotation.y+=radians
 if game.mode!="bag":game.display.position=Vector3.UP*.43-game.display.basis*game.center_item()
func act(cmd):
 var g=game
 match cmd:
  "map","shop","bag","history","collect","settings","pause":
   if cmd=="history":g.selected=0
   g.panel(cmd)
  "close":g.panel("")
  "quit":
   g.save_progress()
   get_tree().quit()
  "quality":g.toggle_quality()
  "full":g.full()
  "tracks":g.wildlife.enabled=not g.wildlife.enabled
  "birds":g.fx.birds=not g.fx.birds
  "vol+","vol-":g.game_volume=clampf(g.game_volume+(.05 if cmd=="vol+" else -.05),0.,1.)
  "sens+","sens-":g.sensitivity=clampf(g.sensitivity+(.1 if cmd=="sens+" else -.1),.3,2.)
  "equip":g.manage(KEY_1)
  "reload":g.manage(KEY_R)
  "boots":g.manage(KEY_2)
  "jacket":g.manage(KEY_3)
  "buy0","buy1","buy2":
   if g.near_shop():g.shop(int(cmd[-1])+1)
   else:g.inform("Compras disponíveis no balcão do acampamento central.")
  "zoom+","zoom-":atlas.zoom=clampf(atlas.zoom*(1.35 if cmd=="zoom+" else 1./1.35),1.,4.)
  "follow":atlas.focus=atlas.pos()
  "travel":atlas.travel(selected)
  "claim":g.confirm_collect()
  "rotate":spin(.62)
  "prev","next":
   g.selected=posmod(g.selected+(1 if cmd=="next" else -1),g.journal.size())
   g.show_item(g.journal[g.selected])
  "anatomy":
   g.anatomy=not g.anatomy
   g.show_item(g.pending.record if g.mode=="collect" else g.journal[g.selected])
  _:
   if cmd.begins_with("camp"):
    selected=int(cmd[-1])
    atlas.focus=atlas.sites[selected]
 if g.mode=="settings":
  g.effect_audio()
  g.save_progress()

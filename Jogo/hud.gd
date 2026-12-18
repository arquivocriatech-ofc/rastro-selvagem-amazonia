extends Control
var game
var font=ThemeDB.fallback_font
const gold=Color("ffca58")
const white=Color("faf7eb")
const shade=Color(.02,.04,.03,.84)
var map=preload("res://mapa.png")
func txt(x,y,s,size=21,c=white,center=false):
 var p=Vector2(x,y)
 if center:p.x-=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2
 draw_string_outline(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,5,Color(0,0,0,.42))
 draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func line(a,b,c=white,w=2.):
 draw_line(a,b,Color(0,0,0,.52),w+2,true)
 draw_line(a,b,c,w,true)
func _draw():
 var g=game
 var v=get_viewport_rect().size
 var x=v.x/2
 var y=v.y/2
 if g.loading:
  loading_screen(v)
  return
 if g.mode in ["bag","history","collect"]:
  inspect(x,y)
  return
 if g.mode=="map":
  draw_rect(Rect2(Vector2.ZERO,v),shade)
  var size2=Vector2(map.get_size())*minf(v.x/map.get_width(),v.y/map.get_height())
  draw_texture_rect(map,Rect2((v-size2)*.5,size2),false)
  draw_rect(Rect2(0,v.y-64,v.x,64),Color("121b14"))
  txt(x,v.y-23,"MAPA CONCEITUAL    •    Posição ilustrativa     /     M   Voltar",20,white,true)
  return
 if g.mode!="":
  draw_rect(Rect2(Vector2.ZERO,v),Color(0,0,0,.46))
  draw_rect(Rect2(x-430,y-295,860,590),shade)
  draw_rect(Rect2(x-430,y-295,5,590),gold)
  var l=x-377
  txt(l,y-229,"RASTRO SELVAGEM     /     ACAMPAMENTO CENTRAL",17,gold)
  if g.mode=="shop":
   txt(l,y-158,"Loja",44)
   txt(x+82,y-158,"Nível %d     •     R$ %d" % [g.level(),g.cash],24,gold)
   var status1=("Equipadas" if g.quiet else "Equipar") if g.boots else "Nv. 2    R$ 400"
   var status2=("Equipada" if g.equipped else "Equipar") if g.coat else "Nv. 5    R$ 1.200"
   var i=0
   for row in [["1    Munição .22","Repor reserva até 25 unidades","Grátis"],["2    Botas de trilha","Menos ruído ao caminhar",status1],["3    Camo da Mata","Menor chance de ser visto",status2]]:
    var py=y-82+i*100
    line(Vector2(l,py-39),Vector2(x+370,py-39),Color(.5,.5,.45),1.)
    txt(l,py,row[0],24)
    txt(l+46,py+29,row[1],18)
    txt(x+156,py,row[2],20,gold)
    i+=1
   txt(l,y+251,"1 – 3    Comprar ou trocar                         E    Fechar",19)
  else:
   txt(l,y-161,"Vale do Rio Verde",42)
   var rows=["W A S D    Caminhar      •      Shift    Correr      •      Ctrl    Agachar","Mouse    Olhar      •      Direito    Luneta      •      Esquerdo    Disparar","R    Recarregar      •      E    Loja ou coleta      •      M    Mapa      •      Tab    Mochila","Entre no rio para nadar. A arma é guardada automaticamente.","Home    Acampamento      •      F6    Qualidade      •      F11    Tela cheia"]
   for i in rows.size():txt(l,y-84+i*52,rows[i],19)
   txt(l,y+187,"Nível %d       %d XP       R$ %d" % [g.level(),g.xp,g.cash],21,gold)
   txt(l,y+250,"Esc    Continuar                                              Q    Sair",21)
 else:
  if g.aim:
   var r=y*.86
   draw_arc(v*.5,r+v.length()*.5,0,TAU,180,Color(.005,.008,.007,.975),v.length(),true)
   for d in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
    draw_line(v*.5+d*3,v*.5+d*r,Color.BLACK,1.7)
   draw_circle(v*.5,2.2,gold)
  elif not g.swim:draw_circle(v*.5,1.8,Color(1,1,1,.65))
  var degrees=-rad_to_deg(g.cam.rotation.y)
  var points=["N","NE","L","SE","S","SO","O","NO"]
  line(Vector2(x-196,54),Vector2(x+196,54),white,1.)
  for i in range(roundi(degrees/9.)-6,roundi(degrees/9.)+7):
   var px=x+(i*9-degrees)*3.16
   var big=i%5==0
   if big:txt(px,41,points[posmod(roundi(i/5.),8)],19,white,true)
   line(Vector2(px,54),Vector2(px,46 if big else 50),white,1.4)
  draw_colored_polygon(PackedVector2Array([Vector2(x-6,9),Vector2(x+6,9),Vector2(x,20)]),gold)
  txt(35,v.y-104,"↗   2 m/s",17)
  for i in 2:
   var py=v.y-69+i*31
   var k=Vector2(45,py)
   if i==0:
    draw_arc(k,10,-PI,1.1,25,white,2,true)
    draw_arc(k,5,-PI,.9,20,white,2,true)
    draw_arc(k+Vector2(0,6),5,0,PI,20,white,2,true)
   else:
    for side in [-1,1]:draw_arc(k+Vector2(0,side*7),15,-side*PI/2-.98,-side*PI/2+.98,20,white,2,true)
    draw_circle(k,4,white)
   var amount=(5 if g.sprint else (1 if g.low else 3)) if g.moving else 0
   if i==1:amount=2 if g.low else 5
   if g.quiet and i==0 or g.equipped and i==1:amount=maxi(0,amount-2)
   for j in 5:draw_rect(Rect2(69+j*15,py-3,13,7),white if j<amount else shade)
  if g.stamina<99:draw_rect(Rect2(33,v.y-16,g.stamina*1.12,3),gold)
  if not g.swim and not g.holstered:
   txt(v.x-83,v.y-57,"%d / %d" % [g.ammo,g.reserve],26,white,true)
   txt(v.x-83,v.y-30,".22 LR",17,white,true)
  var tip="Recarregando…" if g.reloading>0 else g.prompt()
  if tip:txt(x,v.y-114,tip,23,white,true)
 if g.message_left>0:txt(x,v.y-60,g.message,21,gold,true)

func loading_screen(v):
 var g=game
 draw_rect(Rect2(Vector2.ZERO,v),Color("101d17"))
 var size2=Vector2(map.get_size())*maxf(v.x/map.get_width(),v.y/map.get_height())
 draw_texture_rect(map,Rect2((v-size2)*.5,size2),false,Color(.19,.27,.2,.38))
 var x=v.x*.5
 var y=v.y*.5
 draw_rect(Rect2(x-425,y-144,850,288),Color(.025,.059,.043,.92))
 txt(x,y-81,"V A L E    D O    R I O    V E R D E      /      P A",18,gold,true)
 txt(x,y+1,"Rastro Selvagem",58,white,true)
 txt(x-335,y+65,g.stage,21)
 txt(x+265,y+65,"%d%%" % g.percent,20,gold)
 draw_rect(Rect2(x-335,y+88,670,4),Color("475449"))
 draw_rect(Rect2(x-335,y+88,6.7*g.percent,4),gold)

func cells(x,y,width,rows):
 var i=0
 for pair in rows:
  var h=y+i*61
  draw_rect(Rect2(x,h-32,width,1),Color(.86,.9,.79,.19))
  txt(x,h+6,pair[0],19,Color("becabe"))
  var t=pair[1]
  var size2=21 if t.length()<28 else 17
  var length=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size2).x
  txt(x+width-length,h+6,t,size2,pair[2] if pair.size()>2 else white)
  i+=1

func inspect(x,y):
 var g=game
 var bag=g.mode=="bag"
 var history=g.mode=="history"
 var l=x-635
 var r=x+73
 var top=y-366
 var rcd={} if bag else (g.journal[g.selected] if history else g.pending.record)
 draw_rect(get_viewport_rect(),Color(.01,.025,.02,.62))
 draw_rect(Rect2(l,top,1270,732),Color(.038,.076,.061,.96))
 draw_rect(Rect2(l,top,1270,4),gold)
 var title="Mochila" if bag else ("Histórico  /  %d de %d" % [g.selected+1,g.journal.size()] if history else "Coleta")
 txt(l+43,top+47,"VALE DO RIO VERDE     /     PARÁ",16,gold)
 txt(l+42,top+108,title,43)
 txt(x+192,top+82,"Nível %d     •     %d XP" % [g.level(),g.xp],21)
 txt(x+444,top+82,"R$ %d" % g.cash,25,gold)
 draw_rect(Rect2(l+43,y-223,605,452),Color("203229"))
 draw_circle(Vector2(l+345,y-2),192,Color(1,1,.9,.027))
 draw_arc(Vector2(l+345,y-2),192,0,TAU,150,Color(.89,.95,.82,.11),1.5,true)
 var rect=Rect2(l+48,y-210,595,404)
 draw_texture_rect(g.preview.get_texture(),rect,false)
 if bag:
  txt(l+70,y-176,"RIFLE     /     .22 LR",17,gold)
  txt(l+70,y+171,"Cabocla .22",33)
  txt(l+70,y+206,"Guardada" if g.holstered else "Equipada",19,gold)
  cells(r,y-178,510,[["Carregador","%d / 5" % g.ammo],["Reserva","%d munições" % g.reserve],["Vestuário","Camo da Mata" if g.equipped else "Jaqueta leve"],["Calçados","Botas de trilha" if g.quiet else "Botas comuns"],["Carga","%.2f kg" % g.weight()],["Coletas",str(g.journal.size()),gold],["Experiência","%d / 100 XP" % (g.xp%100)]])
  txt(l+45,y+311,"1   %s      R   Recarregar      2   Botas      3   Jaqueta      H   Histórico      Tab   Voltar" % ("Equipar" if g.holstered else "Guardar"),20)
 else:
  var p=g.display.to_global(rcd.point)
  var pos=rect.position+g.viewer.unproject_position(p)/Vector2(g.preview.size)*rect.size
  var facing=(g.display.basis*rcd.normal).z>0.
  if g.anatomy:
   var endpoint=g.display.to_global(rcd.point+rcd.direction*.5)
   var end=rect.position+g.viewer.unproject_position(endpoint)/Vector2(g.preview.size)*rect.size
   line(pos,end,Color("fff7cf"),2.3)
   draw_circle(end,4,white)
  if facing:
   draw_arc(pos,12,0,TAU,50,gold,2.,true)
   draw_circle(pos,3.5,gold)
  txt(l+68,y-188,"TRAJETÓRIA SIMULADA" if g.anatomy else ("ENTRADA DO DISPARO" if facing else "FACE OPOSTA"),16,gold)
  txt(l+68,y+173,rcd.species,34)
  txt(l+68,y+207,"%s    •    %s    •    %d kg" % [rcd.sex,rcd.age,rcd.weight],19)
  cells(r,y-178,510,[["Pelagem",rcd.fur],["Arma",rcd.weapon],["Distância","%.1f m" % rcd.distance],["Região",rcd.zone],["Órgãos",rcd.organs],["Valor","R$ %d" % rcd.value,gold],["Experiência","+ %d XP" % rcd.xp,gold]])
  if history:txt(l+44,y+311,"A / D   Girar       X   Anatomia       ← / →   Registros       H   Mochila       Tab   Voltar",20)
  else:
   txt(l+45,y+311,"A / D   Girar       X   Anatomia       Esc   Voltar sem coletar",20)
   draw_rect(Rect2(r+132,y+268,378,65),gold)
   draw_string(font,Vector2(r+168,y+308),"E    Coletar     + R$ %d" % rcd.value,HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("182016"))
 if g.message_left>0:txt(x,y+410,g.message,19,gold,true)

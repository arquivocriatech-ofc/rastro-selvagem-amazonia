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
 if g.mode!="":return
 g.wildlife.hints(self)
 if g.wildlife.danger>0:draw_rect(Rect2(Vector2.ZERO,v),Color(.74,.06,.02,g.wildlife.danger*.35))
 if g.wildlife.health<100:txt(36,v.y-136,"Saúde  %d" % int(g.wildlife.health),17,gold)
 if g.atlas.target!=Vector2.INF:
  var d=g.atlas.target-g.atlas.pos()
  var a=wrapf(Vector2.UP.rotated(-g.cam.rotation.y).angle_to(d),-PI,PI)
  txt(x+clampf(rad_to_deg(a)*3.16,-195.,195.),84,"◆  %d m" % roundi(d.length()),17,gold,true)
 if g.mode=="":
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

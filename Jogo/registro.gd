extends RefCounted
# Volumes elipsoidais de jogo no referencial local do animal.
const VOLUMES=[
 ["Encéfalo",Vector3(0,.711,-.521),Vector3(.109,.089,.104)],
 ["Coração",Vector3(0,.426,-.183),Vector3(.083,.081,.081)],
 ["Pulmão",Vector3(0,.545,-.133),Vector3(.164,.135,.146)],
 ["Fígado",Vector3(0,.43,.01),Vector3(.16,.105,.089)],
 ["Estômago",Vector3(0,.502,.152),Vector3(.147,.138,.123)],
 ["Intestino",Vector3(0,.438,.284),Vector3(.168,.141,.094)]
]
static func volumes(species):
 if species=="Capivara":return VOLUMES
 var out=[]
 for o in VOLUMES:
  var aquatic=species=="Jacaré-açu"
  var k=Vector3(1.,.64,1.9) if aquatic else Vector3(.76,.76,1.06)
  var p=o[1]*k+Vector3(0,-.29 if aquatic else .33,0)
  if o[0]=="Encéfalo":p=Vector3(0,.108,-.64) if aquatic else Vector3(0,1.14,-.438)
  out.append([o[0],p,o[2]*k])
 return out
static func entry(a,hit,dir,origin):
 var node=a.node
 var p=node.to_local(hit.position)
 var axis=(node.global_basis.inverse()*dir).normalized()
 var where="Cabeça" if p.z<-.418 else ("Pescoço" if p.z<-.32 else ("Tórax" if p.z<-.025 else ("Abdômen" if p.z<.285 else "Garupa")))
 if p.y<.255:where="Pata"
 if a.species=="Jacaré-açu":where="Cabeça" if p.z<-.57 else ("Cauda" if p.z>.59 else "Tronco")
 if a.species=="Veado-mateiro":where="Cabeça" if p.y>1.06 else ("Pata" if p.y<.49 else ("Tórax" if p.z<.01 else "Flanco"))
 var organs=[]
 for o in volumes(a.species):
  var start=(p-o[1])/o[2]
  var step=axis/o[2]
  var b=start.dot(step)
  var d=b*b-step.length_squared()*(start.length_squared()-1.)
  if d<0:continue
  var t=(-b-sqrt(d))/step.length_squared()
  if t>=0 and t<=.5:organs.append([t,o[0]])
 organs.sort_custom(func(u,v):return u[0]<v[0])
 var crossed=PackedStringArray()
 for o in organs:crossed.append(o[1])
 var value=400+roundi((a.weight-36)*3.)
 return {"species":a.species,"sex":a.sex,"weight":a.weight,"age":a.age,"fur":a.fur,"tone":a.tone,
  "zone":where,"organs":" • ".join(crossed) if not organs.is_empty() else "Nenhum órgão detectado",
  "point":p,"normal":(node.global_basis.inverse()*hit.normal).normalized(),"direction":axis,
  "distance":origin.distance_to(hit.position),"weapon":"Cabocla .22","value":value,"xp":100}

static func mark(game,node,r):
 var m=game.mat("5b2318")
 var spot=game.orb(node,r.point+r.normal*.003,Vector3(.049,.049,.013),m)
 spot.quaternion=Quaternion(Vector3.BACK,r.normal)
 game.orb(node,r.point+r.normal*.009,Vector3.ONE*.022,game.mat("261510"))

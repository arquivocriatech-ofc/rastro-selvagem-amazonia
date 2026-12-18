shader_type spatial;
render_mode cull_disabled;
uniform sampler2D skin:source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D detail:hint_normal;
uniform bool aquatic;
uniform float cycle=0.;
uniform float speed=0.;
uniform float pulse=0.;
uniform float reaction=0.;
void vertex(){
 vec3 p=VERTEX;
 if(aquatic){
  float f=smoothstep(-.63,1.48,p.z);
  float wave=sin(cycle-p.z*2.35)*(.088+speed*.26);
  p.x+=wave*f+reaction*.12*cos(p.z*2.);
  p.y+=.022*sin(cycle*1.4+p.z)*f;
  if(p.z<-.72)p.y+=reaction*(-p.z-.72)*.12;
 }else{
  float leg=1.-smoothstep(.29,.64,p.y);
  float phase=cycle+step(.0,p.x)*3.14+step(.0,p.z)*3.14;
  float stride=sin(phase)*speed;
  p.z+=leg*stride*.226;
  p.y+=leg*speed*max(.0,cos(phase))*.149;
  p.y+=(1.-leg)*(.013*sin(pulse)+.051*speed*abs(cos(cycle)));
  float neck=smoothstep(.76,1.12,p.y);
  p.x+=neck*(.047*sin(pulse*.7)+reaction*.07);
  p.y+=neck*(.025*sin(pulse*1.3)-reaction*.12);
 }
 VERTEX=p;
}
void fragment(){
 vec3 c=texture(skin,UV).rgb;
 if(!aquatic && c.b>c.r*1.13)c=vec3(.19,.075,.026)*(.65+c.b);
 ALBEDO=c*(aquatic?vec3(.46,.56,.52):vec3(.89,.73,.56));
 NORMAL_MAP=texture(detail,UV).rgb;
 NORMAL_MAP_DEPTH=.72;
 ROUGHNESS=aquatic?.38:.86;
 RIM=aquatic?.12:.26;
}

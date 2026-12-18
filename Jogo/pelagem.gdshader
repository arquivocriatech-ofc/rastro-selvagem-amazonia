shader_type spatial;
render_mode cull_disabled;
uniform bool limb=false;
uniform vec3 tom:source_color;
varying vec3 p;
float rnd(vec2 a){return fract(sin(dot(a,vec2(41.3,79.35)))*43358.54);}
float noise(vec2 v){
 vec2 i=floor(v),a=smoothstep(vec2(0.),vec2(1.),fract(v));
 return mix(mix(rnd(i),rnd(i+vec2(1,0)),a.x),mix(rnd(i+vec2(0,1)),rnd(i+1.),a.x),a.y);
}
void vertex(){p=VERTEX;}
void fragment(){
 vec2 uv=vec2(p.z+p.x*.41,p.y+.22*p.z+sin(p.z*28.)*.004+p.x*.14);
 float fiber=noise(uv*vec2(94.,660.));
 float macro=noise(uv*vec2(15.,42.));
 float t=smoothstep(.28,.58,p.y);
 vec3 c=mix(tom*vec3(1.48,1.71,2.),tom,t);
 c*=mix(.48,1.,smoothstep(-.785,-.56,p.z));
 if(limb)c=mix(tom*1.52,vec3(.065,.028,.012),smoothstep(.02,.36,p.z));
 ALBEDO=c*(.46+macro*.42+fiber*.74);
 ROUGHNESS=.83;
 RIM=.21;
 RIM_TINT=.76;
}

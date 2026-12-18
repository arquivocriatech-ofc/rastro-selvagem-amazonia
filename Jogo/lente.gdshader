shader_type spatial;
varying vec2 vi;
void vertex(){vi=VERTEX.xz/.029;}
void fragment(){
 vec2 v=vi+VIEW.xy*.075;
 float r=length(v);
 float shine=exp(-pow(abs(r-.86)*20.,2.))*smoothstep(.0,.83,v.y-v.x);
 float glint=exp(-length(v-vec2(-.44,.55))*8.);
 vec3 tint=mix(vec3(.002,.009,.016),vec3(.032,.098,.092),smoothstep(-.15,.88,v.y));
 ALBEDO=tint;
 EMISSION=tint*.53+vec3(.075,.14,.18)*shine+vec3(.16,.21,.25)*glint;
 ROUGHNESS=.16;
 METALLIC=.55;
}

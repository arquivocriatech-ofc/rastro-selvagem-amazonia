shader_type spatial;
render_mode cull_disabled;
uniform sampler2D ondas: hint_normal;
void vertex(){
 VERTEX.y+=.025*sin(VERTEX.x*1.7+TIME)*sin(VERTEX.z*1.2+TIME*.8);
}
void fragment(){
 vec2 p=UV*vec2(12.,30.);
 vec2 n=texture(ondas,p+.018*TIME).rg+texture(ondas,p*1.31-vec2(.013,.02)*TIME).gr-1.;
 NORMAL_MAP=vec3(.5+n*.09,1.);
 ALBEDO=vec3(.024,.115,.093);
 ROUGHNESS=.16;
 SPECULAR=.88;
 METALLIC=.29;
}

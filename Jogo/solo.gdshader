shader_type spatial;
uniform sampler2D mata : source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D trilha : source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D pedras : source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D relevo : hint_normal;
uniform sampler2D barro : hint_normal;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec2 uv=p.xz*0.32;
 vec3 terra=texture(trilha,uv*.71).rgb;
 float w=smoothstep(.14,.87,COLOR.r+terra.r*.45);
 vec3 c=mix(texture(mata,uv).rgb*.72,terra*vec3(1.23,1.01,.79),w);
 ALBEDO=mix(c,texture(pedras,uv).rgb,smoothstep(-.48,-.06,-p.y));
 NORMAL_MAP=mix(texture(relevo,uv).rgb,texture(barro,uv*.71).rgb,w);
 ROUGHNESS=mix(.72,.46,w);
}

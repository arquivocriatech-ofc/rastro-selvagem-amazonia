shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled;
uniform sampler2D fundo:hint_screen_texture,filter_linear;
uniform sampler2D profundidade:hint_depth_texture,filter_nearest;
uniform sampler2D reflexo:filter_linear;
uniform sampler2D ondas:hint_normal;
varying vec3 pos;
void vertex(){
 VERTEX.y+=.015*sin(VERTEX.x*2.+TIME)*sin(VERTEX.z*1.3+TIME*.8);
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 p=pos.xz;
 vec2 q=p*vec2(.11,.25);
 vec2 n=texture(ondas,q+vec2(.007,.014)*TIME).rg+texture(ondas,q.yx*.68-vec2(.011,.013)*TIME).gr-1.;
 n+=.11*vec2(sin(p.y*4.8+TIME+p.x),sin(p.x*6.8+sin(p.y*2.3+TIME)+TIME*1.45));
 vec2 uv=SCREEN_UV;
 float d=texture(profundidade,uv).r;
 vec4 v=INV_PROJECTION_MATRIX*vec4(uv*2.-1.,d,1.);
 float depth=max(0.,VERTEX.z-v.z/v.w);
 float a=clamp(depth*.7,0.,1.);
 vec3 bottom=texture(fundo,uv+n*.014*a).rgb;
 vec3 tint=mix(bottom*vec3(.77,.96,.87),vec3(.009,.085,.059),1.-exp(-depth*.56));
 vec3 mir=texture(reflexo,vec2(uv.x,1.-uv.y)+n*vec2(.018,.051)).rgb;
 float fresnel=pow(1.-abs(dot(NORMAL,VIEW)),3.);
 float spark=pow(max(0.,dot(normalize(reflect(-normalize(CAMERA_POSITION_WORLD-pos),normalize(vec3(n.x*.19,1.,n.y*.19)))),normalize(vec3(.81,.52,-.31)))),350.);
 ALBEDO=mix(tint,mir*vec3(.74,.85,.77),clamp(.14+.75*fresnel,.0,.86)*smoothstep(.0,.42,depth))+vec3(2.,1.78,1.1)*spark;
}

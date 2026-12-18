shader_type spatial;
uniform sampler2D grain : filter_nearest, repeat_enable;
uniform vec3 tint=vec3(1.);
uniform vec2 tiling=vec2(1.);
uniform float glow=0.;
vec3 surface(vec3 coords,float lighting){
 vec2 uv=coords.xy/max(.001,coords.z);
 return tint*(lighting*texture(grain,uv*tiling).rgb+glow);
}

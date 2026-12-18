shader_type spatial;
varying vec3 affine;
vec3 pack_uv(vec2 uv,float w){return vec3(uv*w,w);}
vec2 unpack_uv(vec3 u){return u.xy/max(.001,u.z);}

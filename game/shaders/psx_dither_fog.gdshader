shader_type spatial;
uniform float density=.105;
vec3 finish_pixel(vec3 col,float dist,vec2 pixel){
 float b[16]=float[16](0.,8.,2.,10.,12.,4.,14.,6.,3.,11.,1.,9.,15.,7.,13.,5.);
 ivec2 q=ivec2(mod(pixel,4.));
 vec3 fog=mix(col,vec3(.074,.122,.109),smoothstep(.12,1.,dist*density));
 return floor(fog*31.+b[q.x+4*q.y]/16.)/31.;
}

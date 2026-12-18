shader_type spatial;
uniform float distortion=0.0;
vec4 snap_grid(vec4 p){
 float w=max(0.01,p.w);
 p.xy=floor(p.xy/w*vec2(160.,120.)+.5)*w/vec2(160.,120.);
 p.x+=distortion*sin(TIME*13.+floor(p.y/w*40.))*w;
 return p;
}

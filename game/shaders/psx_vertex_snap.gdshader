shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float glitch=0.0;
varying float light_level;
varying vec3 affine;
varying float depth;
void vertex(){
 vec4 p=MODELVIEW_MATRIX*vec4(VERTEX,1.);
 vec4 clip=PROJECTION_MATRIX*p;
 float w=max(.01,clip.w);
 vec2 grid=vec2(160.,120.);
 clip.x+=glitch*.035*w*sin(floor(TIME*12.)+VERTEX.y*88.);
 clip.xy=floor(clip.xy/w*grid+.5)/grid*w;
 POSITION=clip;
 depth=length(p.xyz);
 light_level=.35+.38*abs(NORMAL.y)+.18*abs(NORMAL.z)+.12*sin(TIME*2.)-.2*step(.98,sin(TIME*7.));
 affine=vec3(UV*w,w);
}

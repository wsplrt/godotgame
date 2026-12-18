shader_type spatial;
render_mode unshaded,cull_disabled;

uniform float distortion=0.0;
vec4 snap_grid(vec4 p){
 float w=max(0.01,p.w);
 p.xy=floor(p.xy/w*vec2(160.,120.)+.5)*w/vec2(160.,120.);
 p.x+=distortion*sin(TIME*13.+floor(p.y/w*40.))*w;
 return p;
}

varying vec3 affine;
vec3 pack_uv(vec2 uv,float w){return vec3(uv*w,w);}
vec2 unpack_uv(vec3 u){return u.xy/max(.001,u.z);}
uniform sampler2D photo:source_color,filter_nearest,repeat_enable;
uniform vec3 tint=vec3(1.);
uniform vec2 tiles=vec2(1.);
uniform float glow=0.;
uniform bool anomaly=false;
uniform vec3 eye;
uniform float darkness=1.;
varying vec3 light;
varying float depth;
void vertex(){
 vec3 q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec4 p=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
 depth=p.w;
 POSITION=snap_grid(p);
 if(anomaly) POSITION.x+=sin(floor(TIME*18.)*12.+q.y*113.)*.15;
 affine=pack_uv(UV*tiles,max(.01,p.w));
 float strobe=.91+.09*sin(TIME*21.)-.5*step(.985,sin(TIME*2.));
 float f=length(vec3(q.x*.83,(q.y-3.)*.65,mod(q.z+4.,8.)-4.));
 float r=length(vec3((q.x-1.85)*1.6,(q.y-2.25)*.68,mod(q.z+6.,8.)-4.));
 light=vec3(.52,.84,.85)*(.032+2.5*strobe/(.7+f*f*f)+1.3/(1.+distance(eye,q)*distance(eye,q)))*darkness;
 light+=vec3(1.,.035,.008)*1.95/(.45+r*r*r)*(.86+.14*sin(TIME*4.));
}
void fragment(){
 int b[16]=int[16](0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5);
 int k=int(mod(FRAGCOORD.x,4.))+4*int(mod(FRAGCOORD.y,4.));
 float d=float(b[k])/16.;
 vec3 c=texture(photo,unpack_uv(affine)).rgb;
 c=mix(vec3(dot(c,vec3(.33))),c,.32)*tint*(light+vec3(glow));
 float fog=smoothstep(3.,23.,depth);
 c=mix(c,vec3(.16,.245,.23)*darkness,fog);
 ALBEDO=floor(c*32.+d)/32.;
}

shader_type spatial;
render_mode unshaded, cull_disabled,depth_draw_never, blend_add;
varying float phase;
float h(vec2 p){return fract(sin(dot(p,vec2(41.7,113.5)))*473.51);}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1)),f.x),f.y);
}
void vertex(){
 phase=MODEL_MATRIX[3].x*1.33+MODEL_MATRIX[3].z;
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],vec4(0,1,0,0),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
 float t=TIME*1.75+phase;
 vec2 p=vec2(UV.x-.5,1.-UV.y);
 float y=p.y;
 p.x+=.125*y*sin(6.*y-2.*t)+.12*y*sin(2.5*t);
 vec2 u=vec2(p.x*7.,y*3.-t);
 float n=.59*noise(u)+.29*noise(u*2.37)+.12*noise(u*5.6);
 float d=(.39-abs(p.x))*2.1-y+(n-.58)*1.18;
 float a=smoothstep(.01,.16,d)*smoothstep(.0,.13,y)*(1.-smoothstep(.75,.99,y));
 vec3 c=mix(vec3(1.,.066,.002),vec3(1.,.56,.036),smoothstep(.0,.45,d));
 c=mix(c,vec3(1.,.93,.61),smoothstep(.42,.77,d));
 float glow=.32*exp(-11.*length(vec2(p.x,y-.25)));
 ALBEDO=c*a+glow*vec3(1.,.33,.008);
 ALPHA=clamp(a+glow,0.,1.);
}

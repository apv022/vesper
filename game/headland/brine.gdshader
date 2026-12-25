shader_type spatial;
uniform sampler2D ripples : hint_normal, repeat_enable, filter_linear_mipmap;
varying float depth;
varying vec2 p;
void vertex(){
 p=VERTEX.xz;
 float wave=.041*sin(p.x*1.75+TIME*1.48+cos(p.y))+.017*sin(p.y*2.6+TIME*2.7);
 VERTEX.y+=wave;
 depth=UV2.x+wave;
}
void fragment(){
 vec2 swell=texture(ripples,p*vec2(.081,.035)+TIME*vec2(.032,.006)).rg-.5;
 vec2 ripple=texture(ripples,p.yx*vec2(.13,.237)+TIME*vec2(-.013,.046)).gr-.5;
 vec2 slope=.37*swell+.26*ripple;
 slope.x+=.065*cos(p.x*1.75+TIME*1.48+cos(p.y));
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(slope.x,0.,slope.y));
 float foam=1.-smoothstep(.01,.085,depth+.95*ripple.r+.76*swell.g);
 float fresnel=pow(1.-max(0.,dot(NORMAL,VIEW)),4.);
 vec3 brine=mix(vec3(.13,.35,.29),vec3(.018,.087,.094),smoothstep(.0,.72,depth));
 ALBEDO=mix(brine+vec3(.32,.38,.43)*fresnel,vec3(.75,.8,.69),foam*.58);
 ROUGHNESS=mix(.19,.64,foam);
 SPECULAR=.58;
}

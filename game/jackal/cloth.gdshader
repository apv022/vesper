shader_type spatial;
render_mode cull_disabled;
uniform sampler2D linen : source_color, filter_linear_mipmap, repeat_enable;
void vertex(){
 VERTEX.z+=.072*sin(6.*UV.x+TIME*2.)*sin(UV.y*3.141593);
}
void fragment(){
 if(!FRONT_FACING){NORMAL=-NORMAL;}
 vec2 p=UV-vec2(.5,.55);
 float d=length(p);
 float fold=.86+.14*cos(UV.x*31.41593);
 vec3 dye=mix(vec3(.73,.08,.037),vec3(1.,.78,.45),step(.5,fract(UV.x*7.+.25)));
 if(d<.237)dye=vec3(.025,.16,.23);
 if(abs(d-.205)<.012 || d<.094 || abs(p.y)<.015 && abs(p.x)<.172)dye=vec3(1.,.62,.13);
 if(UV.y<.036 || UV.y>.96)dye=vec3(.031,.13,.19);
 ALBEDO=dye*texture(linen,UV*2.5).rgb*fold;
 ROUGHNESS=.86;
 EMISSION=ALBEDO*.22;
}

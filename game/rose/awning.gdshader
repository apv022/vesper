shader_type spatial;
render_mode cull_disabled;
uniform sampler2D cloth : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D weave : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D finish : repeat_enable, filter_linear_mipmap;
varying vec3 dye;
void vertex(){
 vec3 p=MODEL_MATRIX[3].xyz;
 dye=p.z>0.0 ? vec3(.58,.058,.033) : vec3(.028,.19,.215);
 float hem=smoothstep(1.5,2.,abs(UV.y));
 VERTEX.x+=hem*.048*sin(TIME*1.8+p.x+p.z+VERTEX.z*3.);
}
void fragment(){
 if(!FRONT_FACING){NORMAL=-NORMAL;}
 vec2 uv=UV*vec2(.79,1.15);
 float width=clamp(fwidth(UV.x),.001,.28);
 float band=abs(mod(UV.x,2.)-1.);
 float stripe=smoothstep(.5-width,.5+width,band);
 vec3 color=mix(vec3(.98,.71,.39),dye,stripe);
 float seam=1.-smoothstep(.014,.014+width,abs(band-.5));
 float braid=1.-smoothstep(.024,.024+width,abs(abs(UV.y)-1.75));
 color=mix(color,vec3(.99,.48,.09),max(seam,braid)*.83);
 vec3 arm=texture(finish,uv).rgb;
 ALBEDO=color*texture(cloth,uv).rgb;
 // Warm reflected light under the undyed sections of the cloth.
 EMISSION=ALBEDO*.048;
 SPECULAR=.13;
 ROUGHNESS=max(.64,arm.g);
 AO=arm.r;
 NORMAL_MAP=texture(weave,uv).rgb;
 NORMAL_MAP_DEPTH=.45;
}

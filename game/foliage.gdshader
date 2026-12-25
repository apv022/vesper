shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform float flexibility = 0.12;
uniform float tips = 9.0;
void vertex(){
 vec3 world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
 float bend = clamp(VERTEX.y / tips,0.,1.);
 float gust = sin(world.x*.23 + world.z*.13 - TIME*1.58) + .28*sin(world.z*1.3-TIME*3.28);
 VERTEX.xz += (vec3(0.90, 0., .42)*mat3(MODEL_MATRIX)).xz*gust*flexibility*bend*bend;
}
void fragment(){
 if(!FRONT_FACING){NORMAL=-NORMAL;}
 ALBEDO = mix(COLOR.rgb*COLOR.rgb,COLOR.rgb,.38);
 EMISSION = ALBEDO*.048;
 ROUGHNESS = 1.;
}

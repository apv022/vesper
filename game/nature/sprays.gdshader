shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D leaf : source_color, filter_linear_mipmap;
uniform sampler2D mask : filter_linear_mipmap;
uniform bool evergreen;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 VERTEX.x+=UV2.x*.091*(sin(p.x*.55+p.z*.45-TIME*1.38)+.36*sin(3.*TIME+p.y));
}
void fragment(){
 float a=texture(mask,UV).r;
 if(a < (evergreen?.24:.36)){discard;}
 vec3 sample_leaf=texture(leaf,UV).rgb;
 ALBEDO=sample_leaf*mix(vec3(.58,.72,.53),vec3(1.,1.04,.78),UV2.y);
 ROUGHNESS=.87;
}

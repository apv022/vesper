shader_type spatial;
// Every quay and bridge surface is axis-aligned. Select its projection
// once per vertex instead of sampling all three planes per fragment.
uniform sampler2D stone : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color;
uniform float wetness=0.;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz/3.5;
 vec3 n=abs(MODEL_NORMAL_MATRIX*NORMAL);
 UV=n.y>.0 ? p.xz : (n.x>.0 ? vec2(-p.z,-p.y) : vec2(p.x,-p.y));
}
void fragment(){
 ALBEDO=tint.rgb*texture(stone,UV).rgb;
 ROUGHNESS=mix(.88,.26,wetness);
 SPECULAR=mix(.16,.67,wetness);
 NORMAL_MAP=texture(relief,UV).rgb;
 NORMAL_MAP_DEPTH=.96;
}

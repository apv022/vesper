shader_type spatial;
// Pigment follows the lime plaster's grain. Reuse the Rose Market CC0 scans.
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D lime : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D relief : filter_linear_mipmap, repeat_enable;
void fragment(){
 vec3 wall=texture(lime,UV*1.5).rgb;
 vec3 nr=texture(relief,UV*1.5).rgb;
 vec3 dye=texture(paint,UV).rgb;
 float worn=.016+.52*smoothstep(.64,.92,nr.b);
 ALBEDO=mix(dye,vec3(.78,.62,.42),worn)*wall*1.04;
 NORMAL_MAP=vec3(nr.rg,1.);
 ROUGHNESS=clamp(nr.b+.29,.5,1.);
 SPECULAR=.18;
}

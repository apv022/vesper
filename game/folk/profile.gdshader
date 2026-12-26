shader_type spatial;
render_mode cull_disabled;

uniform sampler2D complexion : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grain : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color;
uniform vec3 features;

// The artist's projected face chart spans 200 by 300 mm. The same coordinates
// survive decimation, animation and rest poses. Hands lie outside this chart.
float mound(vec2 p, vec2 radius) {
 vec2 d=p/radius;
 float t=max(0.,1.-dot(d,d));
 return t*t;
}
void vertex() {
 vec2 p=vec2(abs(UV.x-.5)*200.,(1.-UV.y)*300.);
 float nose=mound(p-vec2(0.,134.),vec2(17.,32.));
 float cheek=mound(p-vec2(41.,137.),vec2(26.,23.));
 float chin=mound(p-vec2(0.,79.),vec2(40.,18.));
 float jaw=mound(p-vec2(40.,99.),vec2(26.,27.));
 // Displace along the posed surface, leaving the mobile lids and lip joint free.
 VERTEX+=NORMAL*.001*(features.x*nose+features.y*cheek+features.z*(chin-.73*jaw));
}
void fragment() {
 ALBEDO=texture(complexion,UV).rgb*tint.rgb;
 ROUGHNESS=.66;
 NORMAL_MAP=texture(grain,UV).rgb;
 NORMAL_MAP_DEPTH=.12;
}

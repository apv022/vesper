shader_type spatial;
render_mode cull_disabled;
uniform sampler2D textile : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D fibre : hint_normal, filter_linear_mipmap;
void vertex() {
	vec3 pin = MODEL_MATRIX[3].xyz;
	float t = TIME*1.43 + pin.x*.73 + pin.z*.36;
	float sway = sin(t+UV.x*3.0+UV.y*2.3)*.061 + sin(t*.81+UV.x*5.7)*.038;
	VERTEX.z += sway*UV.y*UV.y;
	VERTEX.y += .012*UV.y*sin(t*2.+UV.x*6.);
}
void fragment() {
	ALBEDO = texture(textile,UV).rgb * .82;
	NORMAL_MAP = texture(fibre,UV).rgb;
	NORMAL_MAP_DEPTH = .65;
	ROUGHNESS = .91;
	SPECULAR = .14;
}

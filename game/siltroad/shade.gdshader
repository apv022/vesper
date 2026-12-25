shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
void fragment() {
	vec2 radial = UV*2.0-1.0;
	ALBEDO = vec3(.025,.014,.009);
	ALPHA = .65*(1.0-smoothstep(.01,.96,dot(radial,radial)));
}

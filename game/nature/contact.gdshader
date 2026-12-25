shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
void fragment(){
 float d=length(UV*2.-1.);
 ALBEDO=vec3(.025,.018,.014);
 ALPHA=.52*(1.-smoothstep(.09,.97,d));
}

shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
void fragment(){
 float x=abs(UV.x-.5)*2.;
 float edge=smoothstep(.84,.96,x);
 ALBEDO=mix(vec3(.93,.42,.07),vec3(1.,.91,.47),edge);
 ALPHA=.27+edge*.58;
}

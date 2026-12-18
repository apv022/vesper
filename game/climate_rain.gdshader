shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform float opacity;
void vertex(){
 vec3 fall=normalize(vec3(-.2,1.,-.094));
 vec3 eye=normalize(CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz);
 vec3 side=normalize(cross(fall,eye));
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(side,0.),vec4(fall,0.),vec4(eye,0.),MODEL_MATRIX[3]);
}
void fragment(){
 ALBEDO=vec3(.63,.76,.9);
 float taper=1.-abs(UV.y*2.-1.);
 ALPHA=opacity*taper*(1.-smoothstep(.08,.5,abs(UV.x-.5)))*smoothstep(.65,2.4,-VERTEX.z);
}

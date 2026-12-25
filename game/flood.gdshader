shader_type spatial;
render_mode unshaded;
uniform float remaining = 1.;
void fragment(){
 float width = abs(UV.y-.5)*2.;
 float lip = smoothstep(.89,.96,width);
 float tide = 1.-smoothstep(.0,.045,abs(width-remaining));
 float ripple = sin(width*19.-remaining*11.+sin(UV.x*90.));
 vec3 base = mix(vec3(.018,.12,.16),vec3(.065,.42,.48),.5+.5*ripple);
 ALBEDO = mix(base,vec3(1.,.65,.23),max(lip,tide));
}

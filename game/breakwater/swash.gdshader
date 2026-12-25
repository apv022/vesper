shader_type spatial;

// The gallery's waterline meets strand at z = 8.5 m. Positions are local to
// the 230 x 172 m gallery plane. Campaign scenes keep their own water.
varying vec2 coast;
void vertex() {
	coast = VERTEX.xz + vec2(0.0,86.0);
	VERTEX.y += .048*sin(coast.y*1.2 + TIME + sin(coast.x*1.7)) + .022*sin(coast.x*1.14 - TIME);
}

void fragment() {
	vec2 p = coast + .18*vec2(sin(3.7*coast.y + TIME),cos(3.6*coast.x + TIME));
	float swell = sin(5.0*p.y + TIME*1.9 + sin(2.7*p.x)) + .5*sin(7.1*p.x + TIME);
	float ripple = sin(18.0*p.y - TIME*2.1 + swell) + .3*sin(27.0*p.x + TIME);
	vec3 n = vec3(.046*swell,.98,.059*ripple);
	NORMAL = normalize((VIEW_MATRIX*vec4(normalize(n),0.)).xyz);
	float shoal = 1.0 - smoothstep(8.2,13.0,p.y+.37*swell);
	float foam = 1.0 - smoothstep(.03,.46,abs(p.y-8.59+.19*swell+.11*ripple));
	ALBEDO = mix(vec3(.023,.079,.113),vec3(.087,.213,.21),shoal);
	ALBEDO += vec3(.36,.39,.33)*(foam*max(.1,.56+ripple*.39)+.14*smoothstep(1.14,1.3,ripple));
	ROUGHNESS = .29 + foam*.45;
}

shader_type spatial;
void vertex(){VERTEX.y+=sin(VERTEX.z*1.5+TIME)*.055+sin(VERTEX.x*2.2+TIME*1.8)*.028;}
void fragment(){
 vec2 p=UV*vec2(110.,460.);
 float a=sin(p.y+cos(p.x*.5+TIME)+TIME*2.)*.13+sin(2.*p.y+sin(p.x+TIME)-TIME)*.09;
 NORMAL=normalize(NORMAL+vec3(a*.53,a,a*.6));
 ALBEDO=mix(vec3(.019,.064,.073),vec3(.38,.25,.128),max(0.,a)*1.9);
 ROUGHNESS=.23;METALLIC=.42;
}

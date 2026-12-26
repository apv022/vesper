uniform sampler2D track : source_color, LAND_FILTER, repeat_enable;
uniform sampler2D loam : source_color, LAND_FILTER, repeat_enable;
uniform sampler2D crag : source_color, LAND_FILTER, repeat_enable;
uniform sampler2D track_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D loam_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D crag_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D track_arm : filter_linear_mipmap, repeat_enable;
uniform sampler2D loam_arm : filter_linear_mipmap, repeat_enable;
uniform sampler2D crag_arm : filter_linear_mipmap, repeat_enable;
uniform sampler2D roads : filter_linear, repeat_disable;
uniform sampler2D silt : source_color, LAND_FILTER, repeat_enable;
uniform sampler2D silt_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D moss : source_color, filter_linear_mipmap, repeat_enable;
uniform bool economy = false;
uniform float wetness = 0.;
varying vec3 world;
varying float slope;
varying float axis;
void vertex(){
 world = VERTEX;
 slope = 1.-NORMAL.y;
 axis=abs(NORMAL.x)-abs(NORMAL.z);
 TANGENT=normalize(cross(NORMAL,vec3(0.,0.,1.)));
 BINORMAL=normalize(cross(TANGENT,NORMAL));
}
void fragment(){
 vec2 path_uv=world.xz*.42;
 vec2 soil_uv=world.xz*.31+vec2(.05,-.08)*sin(world.zx*.42);
 vec2 cliff_uv=(world.xz+world.y*vec2(.59,-.85))*.21;
 float cliff=smoothstep(.04,.29,slope);
 float grass=UV2.x;
 vec3 dirt=texture(track,path_uv).rgb;
 vec3 soil=texture(loam,soil_uv).rgb;
 vec3 rock=texture(crag,cliff_uv).rgb;
#ifndef ECONOMY_ONLY
 if(!economy){
  vec3 strata=mix(texture(crag,world.xy*.19).rgb,texture(crag,world.zy*.19).rgb,smoothstep(-.25,.25,axis));
  rock=mix(rock,strata,smoothstep(.06,.33,slope));
 }
#endif
 vec2 dust_uv=mat2(vec2(.27,.19),vec2(-.19,.27))*world.xz;
 vec3 fines=texture(silt,dust_uv).rgb;
 vec3 lichen=texture(moss,world.xz*.069).rgb;
 float cover=clamp(lichen.g*1.6+.25,0.,1.);
 float d=texture(roads,(world.xz+vec2(820.,182.))/vec2(1010.,720.)).r*4.;
 float grit=clamp(fines.r*1.8+rock.r*.34,0.,1.);
 float wash=texture(track,world.zx*.046).r;
 float edge=d+(wash-.4)*1.58+(grit-.66)*.85+(cover-.65)*.66;
 float wheel=(1.-smoothstep(.035,.23,abs(d-.79+(grit-.54)*.22+(wash-.4)*.41)))*(1.-cliff)*smoothstep(.14,.63,wash+grit*.26);
 float trail=1.-smoothstep(1.12,2.78,edge);
 float south=smoothstep(170.,214.,world.z);
 float steppe=smoothstep(240.,400.,-world.x);
 float turf=smoothstep(.04,.94,grass+(soil.g-dirt.r)*.52);
 turf=max(turf,steppe*smoothstep(1.7,3.45,edge))*(1.-trail);
 float cracked=max(.49*south,.46*wheel);
 vec3 path=mix(dirt,fines*1.2,cracked);
 vec3 heath=mix(soil,lichen*1.23,.57)*vec3(.93,1.1,.76);
 vec3 base=mix(mix(path,heath,turf),rock,cliff);
 base*=mix(.72,1.24,cover);
 base*=1.-wheel*(.13+wetness*.16);
 base*=mix(.91,1.08,trail);
 vec3 tint=COLOR.rgb;
 if(OUTPUT_IS_SRGB){tint*=tint;}
 vec3 pigment=mix(vec3(.85,.91,.94),tint*1.54,.34);
 vec3 arm=vec3(.91,.89,0.);
#ifndef ECONOMY_ONLY
 if(!economy){
  arm=mix(mix(texture(track_arm,path_uv).rgb,texture(loam_arm,soil_uv).rgb,turf),texture(crag_arm,cliff_uv).rgb,cliff);
  NORMAL_MAP=mix(mix(mix(texture(track_n,path_uv).rgb,texture(silt_n,dust_uv).rgb,cracked),texture(loam_n,soil_uv).rgb,turf),texture(crag_n,cliff_uv).rgb,cliff);
  NORMAL_MAP_DEPTH=.94;
 }
#endif
 ALBEDO=base*pigment*.98*(1.-wetness*.34);
 // Alpine snow stops north of the salt basin. Wind scours the road
 // and leaves thin, broken gypsum deposits on the higher shoulders.
 float rime=UV2.y*(1.-cliff*.74);
 float dust=smoothstep(.23,.8,fines.r*.91+cover*.34+wash*.23);
 float crust=rime*mix(1.,(.08+.45*dust)*(1.-trail*.87),south);
 ALBEDO=mix(ALBEDO,mix(vec3(.66,.69,.72),vec3(.86,.72,.49),south),crust);
 AO=arm.r;
 ROUGHNESS=mix(clamp(arm.g,.48,.98),.34,wetness*(1.-cliff));
 SPECULAR=.23+wetness*.2;
 // Salt crystallises around shallow brine in the western flats.
 // Reuse soil detail for the broken edge on both graphics presets.
 if(world.z>178.){
  // Broad contact shading along the two stone abutments and crane footings.
  vec2 keep=abs(world.xz-vec2(-519.,459.));
  vec2 lift=abs(world.xz-vec2(-734.,389.));
  float wall=(1.-smoothstep(.3,3.3,keep.y))*(1.-smoothstep(12.,17.,keep.x))*smoothstep(1.,2.7,keep.x);
  float timber=1.-smoothstep(.25,1.6,length(vec2(lift.x-8.,lift.y)));
  ALBEDO*=1.-.43*max(wall,timber);
  float basin=smoothstep(178.,205.,world.z);
  float flats=basin*(1.-smoothstep(.025,.22,slope))*(1.-trail);
  ALBEDO=mix(ALBEDO,rock*vec3(.84,.61,.53)*(.68+wash*.74),cliff*basin);
  float coast=smoothstep(510.,678.,-world.x)*(1.-smoothstep(255.,316.,world.z));
  float veins=clamp(fines.r*1.47+rock.r*.32,0.,1.);
  vec3 chalk=mix(vec3(.19,.15,.09),vec3(.94,.89,.78),smoothstep(.19,.97,veins));
#ifndef ECONOMY_ONLY
  float band=sin(world.x*.86+world.z*.33)+sin(world.z*.91);
  float pan=coast*(1.-smoothstep(3.,6.,world.y))*smoothstep(.38,.87,veins+band*.32);
#else
  // Salt pools occupy the western flats only. Avoid two per-pixel
  // sine waves on the keep plateau in the Economy renderer.
  float pan=coast*(1.-smoothstep(3.,6.,world.y))*smoothstep(.31,.93,veins+(cover-.62)*.6);
#endif
  vec3 brine=mix(vec3(.075,.21,.19),vec3(.21,.41,.38),veins);
  ALBEDO=mix(ALBEDO,mix(chalk,brine,pan),flats*.81);
  ROUGHNESS=mix(ROUGHNESS,.21,pan*flats);
  ALBEDO*=.82+grit*.35;
  SPECULAR+=pan*flats*.22;
 }
}

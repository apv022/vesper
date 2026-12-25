shader_type spatial;
uniform sampler2D track : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D loam : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D crag : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D track_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D loam_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D crag_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D track_arm : filter_linear_mipmap, repeat_enable;
uniform sampler2D loam_arm : filter_linear_mipmap, repeat_enable;
uniform sampler2D crag_arm : filter_linear_mipmap, repeat_enable;
uniform bool economy = false;
uniform float wetness = 0.;
varying vec3 world;
varying float slope;
void vertex(){
 world = VERTEX;
 slope = 1.-NORMAL.y;
 TANGENT=normalize(cross(NORMAL,vec3(0.,0.,1.)));
 BINORMAL=normalize(cross(TANGENT,NORMAL));
}
void fragment(){
 vec2 path_uv=world.xz*.42;
 vec2 soil_uv=world.xz*.31+vec2(.05,-.08)*sin(world.zx*.42);
 vec2 cliff_uv=(world.xz+world.y*vec2(.59,-.85))*.21;
 float cliff=smoothstep(.11,.42,slope);
 float grass=UV2.x;
 vec3 dirt=texture(track,path_uv).rgb;
 vec3 soil=texture(loam,soil_uv).rgb;
 vec3 rock=texture(crag,cliff_uv).rgb;
 float turf=smoothstep(.04,.94,grass+(soil.g-dirt.r)*.52);
 vec3 base=mix(mix(dirt,soil,turf),rock,cliff);
 vec3 tint=COLOR.rgb;
 if(OUTPUT_IS_SRGB){tint*=tint;}
 vec3 pigment=mix(vec3(.85,.91,.94),tint*1.54,.34);
 vec3 arm=vec3(.91,.89,0.);
 if(!economy){
  arm=mix(mix(texture(track_arm,path_uv).rgb,texture(loam_arm,soil_uv).rgb,turf),texture(crag_arm,cliff_uv).rgb,cliff);
  NORMAL_MAP=mix(mix(texture(track_n,path_uv).rgb,texture(loam_n,soil_uv).rgb,turf),texture(crag_n,cliff_uv).rgb,cliff);
  NORMAL_MAP_DEPTH=.74;
 }
 ALBEDO=base*pigment*.98*(1.-wetness*.34);
 ALBEDO=mix(ALBEDO,vec3(.66,.69,.72),UV2.y*(1.-cliff*.74));
 AO=arm.r;
 ROUGHNESS=mix(clamp(arm.g,.48,.98),.34,wetness*(1.-cliff));
 SPECULAR=.23+wetness*.2;
 // Salt crystallises around shallow brine in the western flats.
 // Reuse soil detail for the broken edge on both graphics presets.
 if(world.z>178.){
  float basin=smoothstep(178.,205.,world.z);
  float flats=basin*(1.-smoothstep(.02,.14,slope))*grass;
  float coast=smoothstep(510.,678.,-world.x)*(1.-smoothstep(255.,316.,world.z));
  float veins=clamp(soil.r*1.6+rock.r*.42,0.,1.);
  vec3 chalk=mix(vec3(.25,.22,.18),vec3(.86,.82,.68),veins);
  float band=sin(world.x*.86+world.z*.33)+sin(world.z*.91);
  float pan=coast*(1.-smoothstep(3.,6.,world.y))*smoothstep(.38,.87,veins+band*.32);
  vec3 brine=mix(vec3(.075,.21,.19),vec3(.21,.41,.38),veins);
  ALBEDO=mix(ALBEDO,mix(chalk,brine,pan),flats*.88);
  ROUGHNESS=mix(ROUGHNESS,.21,pan*flats);
  SPECULAR+=pan*flats*.22;
 }
}

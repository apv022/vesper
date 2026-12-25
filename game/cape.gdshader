shader_type spatial;
render_mode cull_disabled;

uniform sampler2D wool : source_color, hint_default_white, filter_linear_mipmap;
uniform sampler2D grain : hint_normal, filter_linear_mipmap;
uniform vec4 dye : source_color = vec4(1.);
uniform float relief;
uniform float rough;
uniform float metal;
uniform vec2 shoulder;
uniform vec2 swing;
uniform float clock;
uniform float flutter;

void vertex() {
 // All three surfaces use the same material-space deformation so the
 // braid and insignia follow the wool. The neck seam stays fixed.
 float drop = clamp(-VERTEX.y/1.42, 0., 1.);
 float load = smoothstep(.03,.95,drop);
 vec2 bend = mix(shoulder,swing,smoothstep(.2,.96,drop))*load;
 float wave = clock*6.1-drop*7.7+VERTEX.x*9.6;
 float billow = flutter*load*(sin(wave)+.43*sin(1.91*wave-3.*VERTEX.x));
 vec2 side = vec2(sin(bend.y),cos(bend.y));
 vec2 lift = vec2(sin(bend.x),cos(bend.x));
 mat3 trail = mat3(vec3(side.y,side.x,0.),vec3(-side.x*lift.y,side.y*lift.y,lift.x),vec3(side.x*lift.x,-side.y*lift.x,lift.y));
 VERTEX = trail*VERTEX;
 VERTEX.z -= billow;
 NORMAL = normalize(trail*NORMAL + vec3(flutter*load*cos(wave)*8.*NORMAL.z,0.,0.));
 TANGENT = trail*TANGENT;
 BINORMAL = trail*BINORMAL;
}
void fragment() {
 ALBEDO = dye.rgb*texture(wool,UV).rgb;
 ROUGHNESS = rough;
 METALLIC = metal;
 NORMAL_MAP = texture(grain,UV).rgb;
 NORMAL_MAP_DEPTH = relief;
}

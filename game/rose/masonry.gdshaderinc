uniform sampler2D base : source_color, PAINT_FILTER, repeat_enable;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform vec4 pigment : source_color;
uniform bool plastered;
uniform bool round_course;
varying vec3 position_m;
varying vec3 along;
varying vec3 upright;
varying vec2 course;

void vertex(){
 vec3 p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec3 n = normalize(MODEL_NORMAL_MATRIX*NORMAL);
 position_m = p;
 // Measure along the face in metres to keep courses level through arches.
 vec3 up = abs(n.y)>.72 ? vec3(0.,0.,-1.) : vec3(0.,1.,0.);
 vec3 t = normalize(cross(up,n));
 vec3 b = cross(n,t);
 float span = plastered ? 2.8 : 3.;
 course = vec2(dot(p,t),-dot(p,b))/span;
 if(round_course && abs(n.y)<.72){
  // Wrap an integer number of courses around each tower without a seam.
  float wraps = max(1.,round(6.283185*length(MODEL_MATRIX[0].xyz)/span));
  course = vec2(UV.x*wraps,-p.y/span);
 }
 along = mat3(VIEW_MATRIX)*t;
 upright = mat3(VIEW_MATRIX)*b;
}

// Tapered strokes of the painted water lily on the south gable.
float petal(vec2 p,vec2 axis,float width){
 float t = dot(p,axis)/dot(axis,axis);
 float d = length(p-axis*t)-width*4.*t*(1.-t);
 return 1.-smoothstep(-.02,.02,d);
}

vec3 painted_lily(vec2 p){
 p.x = abs(p.x);
 vec3 red = vec3(.77,.31,.22);
 vec3 blue = vec3(.16,.46,.54);
 float disk = abs(length(p-vec2(0.,1.24))-.69);
 vec3 ink = mix(vec3(1.),red,1.-smoothstep(.038,.067,disk));
 ink = mix(ink,red,1.-smoothstep(.49,.53,length(p-vec2(0.,1.24))));
 float bloom = max(petal(p,vec2(0.,1.31),.205),petal(p,vec2(.69,1.12),.186));
 bloom = max(bloom,petal(p,vec2(1.17,.69),.16));
 bloom = max(bloom,petal(p,vec2(1.54,.23),.116));
 ink = mix(ink,blue,bloom);
 vec2 bud = p-vec2(2.17,.18);
 ink = mix(ink,blue,petal(bud,vec2(.22,.95),.138));
 ink = mix(ink,red,petal(bud,vec2(-.46,.52),.093));
 ink = mix(ink,red,petal(bud,vec2(.68,.47),.093));
 return ink;
}

void fragment(){
 vec3 colour = texture(base,course).rgb*pigment.rgb;
#ifdef ECONOMY_MASONRY
 // Preserve the painted motifs, scanned albedo and splash line. Use
 // albedo grain for wear instead of a second normal/roughness lookup.
 vec3 nr = vec3(.5,.5,.52+colour.r*.4);
#else
 vec3 nr = texture(detail,course).rgb;
 // The two scans have different neutral XY values in their source JPEGs.
 vec2 xy = (nr.rg-vec2(plastered ? .5 : .61545))*2.;
 NORMAL = normalize(NORMAL+.82*(along*xy.x+upright*xy.y));
#endif
 float y = position_m.y;
 float grain = colour.r-.48;
#ifdef ECONOMY_MASONRY
 float weather = grain*.9;
#else
 float weather = sin(dot(position_m.xz,vec2(.83,.59)))+.46*sin(dot(position_m.xz,vec2(3.11,2.53)));
#endif
 float splash = 1.-smoothstep(.08,.88,y+.18*weather+.2*grain);
 colour *= mix(vec3(1.),vec3(.64,.56,.49),splash);
 if(plastered){
  float above = mod(y-3.32,3.1);
  if(abs(position_m.z-13.065)<.01 && abs(position_m.x-10.)<3.63 && y<6.3){
   vec2 p = position_m.xy-vec2(10.,3.99);
   float coverage = smoothstep(.24,.64,nr.b+.12*grain);
   colour *= mix(vec3(1.),painted_lily(p),coverage);
  }
  float stripe = 1.-smoothstep(.046,.062,abs(above-.21));
  colour *= mix(vec3(1.),vec3(.76,.44,.34),stripe*smoothstep(.15,.55,nr.b));
 }
 ALBEDO = colour;
 ROUGHNESS = clamp(nr.b+(plastered ? .29 : .03)-.12*splash,.5,1.);
 SPECULAR = .22;
}

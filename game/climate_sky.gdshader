shader_type sky;

uniform vec3 solar = vec3(0.,1.,0.);
uniform vec3 zenith : source_color;
uniform vec3 horizon : source_color;
uniform vec3 cloud_lit : source_color;
uniform vec3 cloud_shade : source_color;
uniform vec3 aureole : source_color;
uniform float overcast;
uniform float stars;
uniform float lightning;
uniform float wind;
uniform bool economy;
uniform float transit;
uniform float phase_hour;
uniform float shade;
uniform float midsummer;

float seed(vec2 p) {
 vec3 q = fract(p.xyx * vec3(.1031,.103,.0973));
 q += dot(q, q.yzx + 33.33);
 return fract((q.x + q.y) * q.z);
}
float vapor(vec2 p){
 vec2 f=fract(p);
 f=f*f*(3.-2.*f);
 vec2 u=floor(p);
 return mix(mix(seed(u),seed(u+vec2(1.,0.)),f.x),mix(seed(u+vec2(0.,1.)),seed(u+1.),f.x),f.y);
}
float cloud(vec2 p){
 mat2 m=mat2(vec2(1.72,1.17),vec2(-1.17,1.72));
 float d=.53*vapor(p)+.27*vapor(m*p)+.133*vapor(m*m*p);
 return d + (economy ? .036 : .067*vapor(m*m*m*p+wind*.03));
}
void sky(){
 vec3 dir=EYEDIR;
 float h=max(dir.y,0.);
 float tint=dot(dir,solar);
 vec3 c=mix(horizon,zenith,pow(max(0.,(dir.y+.035)/1.035),.51));
 c+=aureole*pow(max(tint,0.),7.)*.54*(1.-overcast*.86)*(1.-shade);
 if(!AT_CUBEMAP_PASS && dir.y>-.02){
  vec2 plane=dir.xz/(h+.09);
  vec2 u=dir.xz/(h+1.)*286.;
  float s=seed(floor(u));
  float starlight=(1.-smoothstep(.0,.24,length(fract(u)-.5)))*smoothstep(.973,1.,s);
  c+=stars*smoothstep(.02,.25,h)*starlight*vec3(.71,.78,.95);
  float r=length(dir-solar);
  float rm=length(dir+solar);
  float radius=.024+.017*transit+.009*midsummer;
  float edgeSun=1.-smoothstep(radius-.0015,radius+.0015,r);
  c+=aureole*(.33*exp(-r*13.)+.45*exp(-r*34.))*(1.-shade);
  c+=vec3(1.,.77,.42)*2.4*edgeSun;
  if(transit>.001 && r<.49) {
   vec3 east=normalize(cross(solar,vec3(0.,1.,0.)));
   vec3 up=cross(east,solar);
   float phi=atan(dot(dir,up),dot(dir,east)+.000001);
   float arc=1.+.32*cos(phi*2.8)+.19*sin(phi*9.+.8)+.08*cos(phi*21.);
   float glow=exp(-max(0.,r-radius)*35./arc);
   float corona=exp(-abs(r-radius)*175.);
   c+=shade*vec3(.72,.88,1.)*(.82*glow+1.6*corona);
   float x=sign(phase_hour)*max(0.,abs(phase_hour)-.18);
   float gap=length(dir-normalize(solar+(east+up*.22)*x*.17));
   float occult=1.-smoothstep(radius+.0002,radius+.0028,gap);
   c=mix(c,vec3(.012,.014,.033),transit*occult*(.83+.17*shade));
  }
  if(midsummer>.001) {
   float ring=exp(-abs(r-.326)*86.)+.37*exp(-abs(r-.365)*126.);
   float dogs=exp(-abs(dir.y-solar.y)*39.-abs(r-.326)*22.);
   float column=exp(-length(dir.xz*length(solar.xz)-solar.xz*length(dir.xz))*70.-r*4.);
   c+=midsummer*vec3(1.,.63,.23)*(.25*ring+dogs*.74+column*.29);
  }
  vec3 moon=vec3(.74,.86,1.);
  c+=moon*((1.-smoothstep(.029,.032,rm))*(.96-.19*vapor(dir.xz*184.))+.24*exp(-rm*12.));
  vec2 p=plane*vec2(2.22,2.94)+vec2(wind*.021,wind*.014);
  float density=cloud(p);
  float veil=smoothstep(.43-.29*overcast,.72-.21*overcast,density);
  vec3 edge=mix(cloud_lit,cloud_shade,smoothstep(.4-.16*overcast,.78,density));
  edge+=aureole*pow(max(tint,0.),12.)*(1.-overcast)*.54;
  veil*=1.-max(transit,midsummer*.82)*(1.-smoothstep(.08,.65,r));
  c=mix(c,edge,smoothstep(.012,.23,h)*veil);
 }
 COLOR=c+lightning*vec3(.48,.65,.86);
}

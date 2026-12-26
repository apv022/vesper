extends RefCounted

# Turn a fluted reed shaft into an open papyrus capital with a stepped collar.
# Radius in metres, height as a fraction of storey, pigment of the band above.
const PROFILE=[
 [.29,0.,"c88d51"],[.29,.042,"16364c"],[.25,.056,"25948c"],
 [.22,.072,"e6b563"],[.21,.084,"ce9a65"],[.19,.69,"174059"],
 [.198,.702,"e7ae5d"],[.198,.715,"197a79"],[.20,.75,"f1b757"],
 [.21,.765,"244765"],[.21,.78,"348c87"],[.225,.814,"348c87"],
 [.266,.85,"348c87"],[.345,.886,"348c87"],[.425,.91,"e6b35d"],
 [.433,.925,"134061"],[.43,.942,"d59848"],[.34,.951,"bf9355"],
 [.34,1.,"bf9355"]]
const N=20

static func turn(sides=N):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in PROFILE.size()-1:
  var row=PROFILE[j]
  for i in sides:
   var shade=Color(row[2])
   if j>=10 and j<=13 and i%4==0:shade=Color("194965")
   st.set_color(shade)
   for corner in [0,1,2,2,1,3]:
    var k=i+(corner%2)
    var ring=PROFILE[j+(corner>>1)]
    var radius=ring[0]-(.019 if k%2 and ring[1]>=.084 and ring[1]<=.69 else 0.)
    var a=TAU*k/sides
    st.add_vertex(Vector3(radius*cos(a),ring[1],radius*sin(a)))
 st.generate_normals()
 st.index()
 return st.commit()

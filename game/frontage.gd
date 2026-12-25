extends RefCounted
# All measurements in the local frame of the house, looking out towards -Z.
# Structural elements stay in the same 36 metre batches as the building.
var town
var frame
func box(x,y,z,w,h,d,mat,roll=0.):
 town.b(frame*Vector3(x,y,z),Vector3(w,h,d),mat,(frame.basis*Basis(Vector3.BACK,roll)).get_euler())
func col(x,y,z,r,h,mat,t=1.):
 town.post(frame*Vector3(x,y,z),r,h,mat,t,10)

func build(city,p,angle,w,d,h,i,public_house):
 town=city
 frame=Transform3D(Basis(Vector3.UP,angle),p)
 var stone=["sandstone","cut","clay"][i]
 var cloth=["wine","sea","leaf"][i]
 # The warm basin builds up to a roof terrace, snow country uses a deep
 # pitched eave and the orchard has ventilated timber lofts.
 if i==0:
  box(0,h+.02,d*.5,w+.5,.32,d+.6,stone)
  for k in [-1,1]:
   box(k*w*.5,h+.51,d*.5,.33,.86,d+.39,"lime")
   box(0,h+.52,d*(k+1)*.5,w,.87,.3,"lime")
   for j in 4:
    var x=k*(w*.5-j*.91)
    box(x,h+.85,0,.39,.72,.52,stone)
    box(x,h+1.22,0,.49,.09,.57,"cut")
  for j in range(-4,5):
   box(j*w*.105,h-.25,-.26,.17,.23,.83,"beam")
  if public_house:
   # A clerestory lights the miller's map table.
   for j in 7:town.post(frame*Vector3(0,h+.35+.22*j,d*.62),1.94*sqrt(1.-j*j/49.),.29,"tile" if j<6 else "gold",.94,24)
   col(0,h+2.16,d*.62,.16,.97,"gold",0.)
 else:
  for k in [-1,1]:
   var slope=atan(2.94/(w*.5+.5))
   box(w*.25*k,h+1.28,-.58,w*.65,.19,.18,"beam",-k*slope)
   box(k*1.2,h+.65,-.18,2.51,.14,.17,"oak",-k*.54)
   for j in range(5):
    box(k*(w*.5+.18),h-.27,d*j*.25,.79,.17,.15,"beam")
  box(0,h+1.19,-.16,.22,2.76,.32,"beam")
  for j in range(-3,4):
   box(j*.21,h+1.21,-.25,.17,1.01-.11*abs(j),.12,"black")
  for j in range(6):box(0,h+.8+j*.146,-.32,1.41-j*.076,.067,.18,"oak")
 for k in [-1,1]:
  # Stone quoins and a shuttered side bay visible from the road.
  for j in range(1,int(h/.39)):
   var stretch=.4 if j%2 else .57
   box(k*(w*.5-.12),j*.39,0,stretch,.36,.43,stone)
  var x=k*(w*.5+.065)
  for z in [d*.24,d*.71]:
   box(x,2,z,.19,1.54,1.55,"beam")
   box(x+k*.11,2,z,.12,1.36,1.32,"pane" if k<0 else "black")
   for j in [-1,0,1]:
    box(x+k*.21,2,z+j*.34,.07,1.44,.043,"oak")
   for y in [1.41,1.96,2.46]:box(x+k*.2,y,z,.068,.067,1.48,"oak")
   box(x+k*.14,1.16,z,.55,.16,1.78,stone)
   box(x+k*.2,2.88,z,.69,.15,1.91,"tile")
   for side in [-1,1]:
    box(x+k*.14,2,z+side*1.04,.11,1.49,.44,cloth)
    for y in [1.5,2.48]:box(x+k*.21,y,z+side*1.04,.04,.08,.51,"iron")
  # The lintel is carried by a pair of framed stone jambs.
  col(k*1.06,1.27,-.23,.139,2.55,stone)
  for y in [.24,2.45]:col(k*1.06,y,-.23,.208,.23,"cut")
  for j in [0,1]:
   var y=.36+j*1.45
   box(k*.58,y,-.224,.49,.11,.043,"iron")
   col(k*.79,y,-.275,.044,.12,"gold")
  if i==2:
   box(k*w*.317,1.06,-.43,1.45,.32,.44,"clay")
   for j in 9:
    var x0=k*w*.317+(j-4)*.14
    col(x0,1.31,-.46,.134,.31+.15*cos(j),"leaf",.24)
    col(x0,1.48+.061*cos(j),-.46,.086,.1,"berry" if j%3 else "linen")
 for j in range(-6,7):
  var a=j*PI/13
  box(1.06*sin(a),2.49+.64*cos(a),-.215,.274,.29,.33,stone if j else "gold",-a)
 if public_house:
  for j in range(-7,8):
   var x=j*.26
   box(x,3.11,-1.948,.26,.28,.075,cloth if j%2 else "linen")
   col(x,2.95,-1.948,.052,.14,"gold",.25)

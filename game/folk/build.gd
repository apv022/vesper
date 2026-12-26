extends SkeletonModifier3D
# Final pose pass only. No editing the inverse binds, locomotion or foot bones.
var chest:int
var head:int
var arms:PackedInt32Array
var shoulders:Vector3
var skull:Vector3
var face:Vector3
var tone:Color

# Stable art direction for named roles. Other residents use independent salted
# name hashes so that unrelated people can share a profession and a build.
const PORTRAITS={
 "Tavi":[-.72,.66,-.57,-.67,.62,-.53],
 "Olin":[.91,-.7,.81,.92,-.75,.85],
 "Bram":[.94,.7,.32,-.43,.59,.31],
 "Giles":[-.92,-.58,.82,.78,-.64,-.54],
 "Sela":[-.65,-.5,.56,.52,.41,.46],
 "Yali":[.79,.84,-.82,-.51,-.31,-.51],
 "Daro":[.71,-.69,.6,.91,-.35,.74],
 "Erin":[-.72,.77,-.69,-.51,.84,-.59],
 "Captain Rull":[.92,.65,-.26,.92,-.41,.42],
 "Palace sentry":[-.67,-.67,.27,-.81,.74,-.44]
}

func fit(rig:Skeleton3D,key:String,base:StandardMaterial3D):
 var traits=PORTRAITS.get(key,[])
 if traits.is_empty():
  for i in 6:
   traits.append(float(absi(("frame%d/"%i+key).sha256_text().left(6).hex_to_int())%201-100)*.01)
 chest=rig.find_bone("Body")
 head=rig.find_bone("Head")
 arms=PackedInt32Array([rig.find_bone("ArmL"),rig.find_bone("ArmR")])
 shoulders=Vector3.ONE*(1.+.091*traits[0])
 skull=Vector3(1.+.107*traits[1],1.+.062*traits[2],1.+.061*traits[2])
 face=Vector3(6.2*traits[3],4.3*traits[4],4.8*traits[5])
 var warmth=float(absi(key.hash())%25-12)*.01
 var color=base.albedo_color
 tone=Color(color.r*(1.+warmth*.67),color.g*(1.+warmth),color.b*(1.+warmth*1.16))
 var skin=ShaderMaterial.new()
 skin.shader=preload("res://folk/profile.gdshader")
 skin.set_shader_parameter("complexion",base.albedo_texture)
 skin.set_shader_parameter("grain",base.normal_texture)
 skin.set_shader_parameter("tint",tone)
 skin.set_shader_parameter("features",face)
 rig.add_child(self)
 return skin

func _process_modification_with_delta(_delta:float):
 var rig=get_skeleton()
 if not rig or not rig.is_visible_in_tree():return
 var left=rig.get_bone_global_pose(arms[0])
 var right=rig.get_bone_global_pose(arms[1])
 var gaze=rig.get_bone_global_pose(head)
 # Uniform scaling about mid sternum avoids shear in the rotating arms.
 # Returning the child transforms then keeps hand and blade contacts exact.
 var pivot=rig.get_bone_pose_rotation(chest)*Vector3.UP*.25
 rig.set_bone_pose_position(chest,rig.get_bone_pose_position(chest)+pivot*(1.-shoulders.x))
 rig.set_bone_pose_scale(chest,shoulders)
 gaze.basis=gaze.basis.scaled_local(skull)
 rig.set_bone_global_pose(head,gaze)
 # Keep the arms at the authored contact positions, including both grips.
 rig.set_bone_global_pose(arms[0],left)
 rig.set_bone_global_pose(arms[1],right)

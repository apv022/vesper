extends RefCounted
# Both levels share the imported materials. Keep the thickness of the
# scanned weave below the silhouette detail of the authored cloth folds.
static func apply(mat:StandardMaterial3D):
 var hide=mat.resource_name=="Oxhide"
 if not hide and mat.resource_name not in ["Flax","Woad"]:return
 var base="res://pathfinder/cloth/"+("leather" if hide else "linen")
 mat.albedo_texture=load(base+"_color.jpg")
 mat.normal_texture=load(base+"_normal.jpg")
 mat.normal_enabled=true
 mat.normal_scale=.62 if hide else .48
 mat.roughness_texture=load(base+"_arm.jpg")
 mat.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
 mat.roughness=1.
 mat.ao_enabled=true
 mat.ao_texture=mat.roughness_texture
 mat.ao_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED
 mat.uv1_scale=Vector3(.91,.91,1.) if hide else Vector3(.98,.98,1.)
 match mat.resource_name:
  "Oxhide":mat.albedo_color=Color(.89,.95,1.)
  "Flax":mat.albedo_color=Color(.98,.72,.46)
  "Woad":mat.albedo_color=Color(.17,.44,.45)

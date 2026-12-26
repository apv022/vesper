extends RefCounted
# Reuse the court kit's pigment-ready colour, normal and roughness maps.
static func build(city,frame):
 var facade=preload("res://rose/weighhouse.glb").instantiate()
 facade.name="Weighhouse"
 facade.transform=frame
 city.add_child(facade)
 var plaster=city.mats.linen.duplicate()
 plaster.albedo_color=Color.WHITE
 plaster.vertex_color_use_as_albedo=true
 plaster.cull_mode=BaseMaterial3D.CULL_DISABLED
 var finish={"glass":city.mats.pane,"cedar":preload("res://crimson_env/cedar.tres"),"tufa":preload("res://crimson_env/tufa.tres"),"linen":plaster}
 for part in facade.find_children("*","MeshInstance3D",true,false):
  part.visibility_range_end={"Arcade":78.,"Shutters":43.,"Inlay":22.}[part.name]
  part.visibility_range_end_margin=2.
  part.lod_bias=.61
  if part.name=="Inlay":part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  for i in part.mesh.get_surface_count():
   var material=part.mesh.surface_get_material(i)
   if material.resource_name in finish:
    part.set_surface_override_material(i,finish[material.resource_name])
 # The existing building body remains closed. Cover projecting stone jambs
 # under the awning while keeping the gate route open.
 city.solid(frame*Vector3(0,1.47,.16),Vector3(.32,2.94,6.08))

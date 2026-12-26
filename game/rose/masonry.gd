extends RefCounted
# Override existing Rose Market batches without splitting the MultiMeshes.
var finishes={}
const DYES={"wall":Color("fff7e7"),"cut":Color("bba484"),"plaster":Color("ffe4b9"),"grey":Color("e6b393")}

func finish(tag,original):
 if "--plain-market" in OS.get_cmdline_user_args():return original
 var parts=tag.split("|")
 var kind=parts[1]
 if parts[2]!="0" or absi(int(parts[3]))>1 or not DYES.has(kind):return original
 var curved=parts[0]!="box"
 var key=kind+("/round" if curved else "")
 if not finishes.has(key):
  var lime=kind in ["plaster","grey"]
  var base="res://rose/"+("lime" if lime else "ashlar")
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://rose/masonry.gdshader")
  mat.set_shader_parameter("base",load(base+".jpg"))
  mat.set_shader_parameter("detail",load(base+"_nr.jpg"))
  mat.set_shader_parameter("pigment",DYES[kind])
  mat.set_shader_parameter("plastered",lime)
  mat.set_shader_parameter("round_course",curved)
  finishes[key]=mat
 return finishes[key]

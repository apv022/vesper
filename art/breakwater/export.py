from pathlib import Path
import bpy

objects = list(bpy.context.scene.objects)
assert len(objects)==24
assert all(ob.data.uv_layers and ob.data.color_attributes and not ob.data.validate() for ob in objects)
assert all(Path(bpy.path.abspath(i.filepath)).exists() for i in bpy.data.images if i.source=='FILE')
print('Verified 24 meshes, UVs, pigment, linked maps')
import bmesh
for ob in objects:
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bm.to_mesh(ob.data)
    bm.free()
bpy.ops.export_scene.gltf(filepath=str(Path(__file__).with_name('breakwater.glb')),
    export_format='GLB',export_yup=True,export_normals=True,export_tangents=True,
    export_texcoords=True,export_vertex_color='ACTIVE',export_image_format='NONE',
    export_animations=False,export_materials='EXPORT')

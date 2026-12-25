"""Convert the intermediate stream to an editable Blender layout, or export the open file."""
import json
from pathlib import Path
import sys

import bpy
import numpy as np

here = Path(__file__).resolve().parent
root = here.parents[1] / 'game/crimson_env'


def material(name):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nodes, link = mat.node_tree.nodes, mat.node_tree.links.new
    bsdf = nodes.get("Principled BSDF")
    bsdf.location = (150,200)
    tint = nodes.new("ShaderNodeVertexColor")
    tint.layer_name = "Pigment"
    tint.location = (-790,530)
    mix = nodes.new("ShaderNodeMixRGB")
    mix.blend_type = 'MULTIPLY'
    mix.inputs[0].default_value = 1
    mix.location = (-260,430)
    link(tint.outputs[0],mix.inputs[1])
    link(mix.outputs[0],bsdf.inputs["Base Color"])
    normal = nodes.new("ShaderNodeNormalMap")
    normal.location = (-260,-250)
    normal.inputs["Strength"].default_value = .83
    link(normal.outputs[0],bsdf.inputs["Normal"])
    for suffix,y,socket in [('',300,mix.inputs[2]),('_r',-10,bsdf.inputs["Roughness"]),('_n',-340,normal.inputs[1])]:
        tex = nodes.new("ShaderNodeTexImage")
        tex.location = (-790,y)
        tex.image = bpy.data.images.load(str(root/(name+suffix+'.png')))
        if suffix:
            tex.image.colorspace_settings.name = 'Non-Color'
        link(tex.outputs[0],socket)
    return mat


def create():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mats = [material('tufa'),material('cedar')]
    for i,(name,item) in enumerate(json.loads((root/'build.json').read_text()).items()):
        for level in ['near','far']:
            vertices, triangles, uv, colors, groups = [],[],[],[],[]
            for group,count in enumerate(item[level]):
                if not count:
                    continue
                rows = np.fromfile(root/f'{name}_{level}{group}.bin','<f4').reshape(count,3,11)[:,::-1,:]
                index = {}
                seen = set()
                for tri in rows:
                    # Backfaces and separate solids can share a plane. Keep duplicate
                    # triangles on distinct islands so Blender retains both windings.
                    coords = tuple(sorted(tuple(v[:3]) for v in tri))
                    isolated = coords in seen
                    seen.add(coords)
                    face = []
                    for x,y,z,nx,ny,nz,u,v,r,g,b in tri:
                        key = (x,-z,y,len(triangles) if isolated else -1)
                        if key not in index:
                            index[key] = len(vertices)
                            vertices.append(key[:3])
                        face.append(index[key])
                        uv.append((u,1-v))
                        colors.append((r,g,b,1))
                    triangles.append(face)
                    groups.append(group)
            mesh = bpy.data.meshes.new(name+'_'+level)
            mesh.from_pydata(vertices,[],triangles)
            for mat in mats[:max(groups)+1]:
                mesh.materials.append(mat)
            mesh.polygons.foreach_set("material_index",groups)
            layer = mesh.uv_layers.new()
            layer.data.foreach_set("uv",np.array(uv,'f').ravel())
            tint = mesh.color_attributes.new(name="Pigment",type="BYTE_COLOR",domain="CORNER")
            tint.data.foreach_set("color_srgb",np.array(colors,'f').ravel())
            mesh.update()
            assert not mesh.validate(),name
            obj = bpy.data.objects.new(mesh.name,mesh)
            bpy.context.collection.objects.link(obj)
            obj.location = ((i%4-1.5)*7, (1-i//4)*7 + (0 if level=='near' else 25),0)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(here/'court.blend'),compress=True,relative_remap=True)


if '--create' in sys.argv:
    create()
else:
    objects = list(bpy.context.scene.objects)
    assert len(objects)==26 and all(o.data.uv_layers and o.data.color_attributes for o in objects)
    assert all(Path(bpy.path.abspath(img.filepath)).exists() for img in bpy.data.images if img.source=='FILE')
    print('Verified',len(objects),'meshes, UVs, pigment and texture links')
    # Exchange only the visible high detail row. Share the game textures by material name.
    bpy.ops.object.select_all(action='DESELECT')
    for obj in objects:
        if obj.name.endswith('_near'):
            obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(here/'court.glb'),export_format='GLB',
        use_selection=True,export_yup=True,export_texcoords=True,export_normals=True,
        export_tangents=True,export_materials='EXPORT',export_image_format='NONE',
        export_vertex_color='ACTIVE',export_animations=False)

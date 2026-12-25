"""Build two production meshes and two lightweight physics shells with Blender."""
from pathlib import Path
import bpy
from math import cos, sin

folder = Path(__file__).resolve().parent
output = folder.parents[1] / 'game' / 'headland'


def smooth(t):
    t = min(1, max(0, t))
    return t*t*(3-2*t)


def export(key, fraction):
    bpy.ops.wm.open_mainfile(filepath=str(folder / (key+'.blend')))
    obj = bpy.context.active_object
    if key == 'headland':
        # Lower the cut ends of the photogrammetry strip under the tidal bed,
        # curve the face and break the dead level scan boundary at the crest.
        for vertex in obj.data.vertices:
            x,y,z = vertex.co
            falloff = smooth((abs(x)-23)/21)
            vertex.co.z = z*(.96+.14*cos(x*.26)+.08*sin(x*.71)) - falloff*13
            vertex.co.y += 1.55*sin(x*.135)
        obj.data.update()
        # Discard custom split normals from the old shape before export.
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    bpy.ops.export_scene.gltf(filepath=str(output / (key+'.glb')), export_tangents=True)
    mod = obj.modifiers.new("Physics", "DECIMATE")
    mod.ratio = fraction
    mod.use_collapse_triangulate = True
    bpy.ops.object.modifier_apply(modifier=mod.name)
    print(key, "collision triangles", len(obj.data.polygons))
    bpy.ops.export_scene.gltf(filepath=str(output / (key+'_collision.glb')),
                              export_materials='NONE', export_normals=False,
                              export_texcoords=False, export_attributes=False)


export('headland', .047)
export('skerry', .11)

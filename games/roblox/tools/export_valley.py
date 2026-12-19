"""Export linked meshes from Valle.blend, retaining face colors and instance transforms."""
from pathlib import Path
import bpy
from mathutils import Matrix, Vector

basis = Matrix(((1, 0, 0), (0, 0, 1), (0, 1, 0)))
out = Path(__file__).resolve().parents[1] / "src/client/ValleyData.luau"


def pack(numbers):
    return "{" + ",".join(str(round(n, 4)) for n in numbers) + "}"


def export(mesh, objects):
    mesh.calc_loop_triangles()
    # Grasses combines flowers and the old pointed blades. Only retain stems and petals.
    triangles = [t for t in mesh.loop_triangles if mesh.name != "Grasses"
                 or mesh.materials[t.material_index].name[:6] not in {"75C634", "2A9957", "CBE644"}]
    used = sorted({i for t in triangles for i in t.vertices})
    remap = {i: j+1 for j, i in enumerate(used)}
    points = [basis @ mesh.vertices[i].co for i in used]
    lo, hi = (Vector(map(fn, zip(*points))) for fn in (min, max))
    center = (lo + hi) * .5
    verts = pack(v for p in points for v in p - center)
    faces, colors = [], []
    for tri in triangles:
        indices = list(reversed(tri.vertices))
        if mesh.name == "Trail" and tri.normal.z < -.99 and len(mesh.polygons[tri.polygon_index].vertices) == 4:
            indices.reverse()
        faces.extend(remap[i] for i in indices)
        colors.append(tri.material_index + 1)
    palette = ",".join(f'"{m.name[:6]}"' for m in mesh.materials)
    placements = []
    for obj in objects:
        assert not obj.modifiers and min(obj.scale) > 0
        pos = basis @ (obj.matrix_world @ (basis @ center))
        rotation = basis @ obj.matrix_world.to_quaternion().to_matrix() @ basis
        placements.append(pack([*pos, *(n for row in rotation for n in row), *(basis @ obj.scale)]))
    return (f'{mesh.name}={{vertices={verts},faces={pack(faces)},flat=true,'
            f'palette={{{palette}}},colors={pack(colors)},placements={{{",".join(placements)}}}}}')


groups = {}
for obj in sorted(bpy.context.scene.objects, key=lambda x: x.name):
    if obj.type == 'MESH':
        groups.setdefault(obj.data, []).append(obj)
rows = [export(m, objects) for m, objects in groups.items()]
out.write_text("-- Generated from Valle.blend by tools/export_valley.py\nreturn {\n" +
               ",\n".join(rows) + "\n}\n", encoding="utf-8")
print("Valley templates", len(rows), "instances", sum(map(len, groups.values())),
      "triangles", sum(len(m.loop_triangles) * len(objs) for m, objs in groups.items()))

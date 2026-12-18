"""Export Jinetes.blend into shared geometry and six rigid animation groups per rider."""
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

# Swap Blender Y/Z to keep +X right, +Y up and -Z forward. Reverse winding too.
basis = Matrix(((1, 0, 0), (0, 0, 1), (0, 1, 0)))
shapes = {}
sphere_faces = {}
riders = []


def numbers(values):
    return ",".join(f"{v:.6f}".rstrip("0").rstrip(".") if abs(v) >= 0.0000005 else "0"
                    for v in values)


def group(position):
    x, _, z = position
    if z < .21:
        return "FootR" if x > 0 else "FootL"
    if abs(x) > 1 and z < 1.5:
        return "WingR" if x > 0 else "WingL"
    return "Pilot" if z >= 2.25 else "Body"


def export(obj):
    mesh = obj.data
    mesh.calc_loop_triangles()
    assert not obj.modifiers and len(mesh.materials) == 1
    points = [basis @ v.co for v in mesh.vertices]
    lo = Vector(map(min, zip(*points)))
    hi = Vector(map(max, zip(*points)))
    extent, center = hi - lo, (lo + hi) / 2
    assert min(extent) > 0 and min(obj.scale) > 0
    verts = numbers((p[i] - center[i]) / extent[i] for p in points for i in range(3))
    faces = ",".join(str(index + 1) for face in mesh.loop_triangles
                     for index in reversed(face.vertices))
    flat = not mesh.polygons[0].use_smooth
    # Blender picks different diagonals on identical UV spheres. Reuse one tessellation.
    if not flat and len(points) == 222 and len(mesh.loop_triangles) == 440:
        faces = sphere_faces.setdefault(verts, faces)
    kind = "Block" if len(points) == 8 else "Band" if abs(obj.location.z - 3.59) < .01 else "Ball"
    key = (kind, flat, verts, faces)
    shape_id = shapes.setdefault(key, len(shapes) + 1)
    pos = basis @ (obj.matrix_local @ (basis @ center))
    rotation = basis @ obj.matrix_local.to_quaternion().to_matrix() @ basis
    size = extent * (basis @ obj.scale)
    color = mesh.materials[0].name[:6]
    int(color, 16)
    transform = numbers([*size, *pos, *(v for row in rotation for v in row)])
    return f'        {{"{group(obj.location)}",{shape_id},"{color}",{transform}}},'


for name in ("Brisa", "Brasa", "Chispa"):
    objects = sorted(bpy.data.objects[name].children, key=lambda obj: obj.name)
    assert {group(obj.location) for obj in objects} == {"FootL","FootR","WingL","WingR","Body","Pilot"}
    riders.append(f"    {name}={{")
    riders.extend(export(obj) for obj in objects)
    riders.append("    },")
    print(name, len(objects), "pieces,", sum(len(obj.data.loop_triangles) for obj in objects), "triangles")

lines = ["-- Generated from Jinetes.blend by tools/export_rider.py", "return {", "    shapes={"]
for kind, flat, verts, faces in shapes:
    lines.append(f'        {{kind="{kind}",flat={str(flat).lower()},vertices={{{verts}}},faces={{{faces}}}}},')
out = Path(__file__).resolve().parents[1] / "src/shared/RiderData.luau"
out.write_text("\n".join([*lines, "    },", *riders, "}", ""]), encoding="utf-8")
print(len(shapes), "shared shapes")

"""Run with Blender in background on assets/blender/Jinetes.blend."""
import bpy
from pathlib import Path

# Convert Blender XYZ into right-handed Roblox coordinates. +X stays right, -Z faces forward.
rows = []
for obj in sorted(bpy.data.objects['Brisa'].children, key=lambda part: part.name):
    x,y,z = obj.location
    r,s,t = obj.scale
    color = obj.data.materials[0].name[:6]
    part = "Body"
    if z < .21:
        part = 'FootR' if x>0 else 'FootL'
    elif abs(x)>1 and z<1.5:
        part = 'WingR' if x>0 else 'WingL'
    elif z>=2.25:
        part = 'Pilot'
    shape = 'Ball'
    # Cones taper in Blender. Approximate them with rounded parts without uploading meshes.
    if len(obj.data.vertices) <= 64:
        if len(obj.data.vertices)==8:
            shape='Block'
        elif abs(z-3.59)<.01:
            shape='Band'
        r,s,t = [(max(v.co[i] for v in obj.data.vertices)-min(v.co[i] for v in obj.data.vertices))/2 for i in range(3)]
    if shape=='Block': r,s,t=obj.scale
    angle = -obj.rotation_euler.y
    if y < -1.2 and abs(x)<.1:
        r,s,t,angle=.21,.29,.16,0
    if abs(x)>.8 and 2.21<z<2.25:
        r,s,t,angle=.13,.13,.30,(-.62 if x>0 else .62)
    values = ', '.join(str(round(n,4)) for n in (x,z,y,2*r,2*t,2*s,angle))
    rows.append(f'    {{"{part}", "{shape}", "{color}", {values}}},')
assert len(rows)>35
out=Path(__file__).resolve().parents[1]/'src/shared/RiderData.luau'
out.write_text('-- Generated from Jinetes.blend by tools/export_rider.py\nreturn {\n'+'\n'.join(rows)+'\n}\n',encoding='utf-8')
print('Rider parts:',len(rows))

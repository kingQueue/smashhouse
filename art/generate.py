"""Run Blender -b --factory-startup -P art/generate.py to rebuild the hiker."""
import bpy
import json
from pathlib import Path

bpy.ops.wm.read_factory_settings(use_empty=True)
parts = {}

def part(group, color, pos, size, bevel=0.04):
    bpy.ops.mesh.primitive_cube_add(size=1, location=pos)
    obj = bpy.context.object
    obj.name = group
    obj.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    mod = obj.modifiers.new("Rounded edges", 'BEVEL')
    mod.width = bevel
    mod.segments = 2
    bpy.ops.object.modifier_apply(modifier=mod.name)
    mesh = obj.data
    mesh.calc_loop_triangles()
    vertices, faces = parts.setdefault(group, {}).setdefault(color, [[], []])
    base = len(vertices)//3
    for v in mesh.vertices:
        x,y,z = obj.matrix_world @ v.co
        vertices.extend(round(k,4) for k in (x,z,-y))
    for tri in mesh.loop_triangles:
        faces.extend(base+i for i in reversed(tri.vertices))

dark = "233341"
leather = "744634"
skin = "d6986a"
part("body","coat",(0,0,1.02),(.60,.40,.68),.11)
part("body",dark,(0,0,.72),(.56,.38,.11))
part("body",skin,(0,0,1.56),(.48,.46,.48),.12)
part("body",leather,(0,-.16,1.60),(.5,.19,.33),.07)
part("body","coat",(0,0,1.79),(.55,.52,.22),.095)
part("body","coat",(0,.22,1.73),(.55,.27,.07))
part("body","f3bf53",(0,0,1.34),(.54,.49,.13))
part("body",leather,(0,-.25,1.01),(.48,.23,.56),.07)
part("body","b57745",(0,-.36,.99),(.39,.1,.26))
part("body","f3bf53",(0,-.39,1.12),(.08,.07,.13))
for sign,side in [(-1,"L"),(1,"R")]:
    part("body",dark,(sign*.103,.23,1.56),(.045,.03,.075))
    part("arm"+side,"coat",(sign*.36,0,1.04),(.19,.32,.49),.08)
    part("arm"+side,skin,(sign*.36,0,.76),(.18,.22,.19),.06)
    part("leg"+side,dark,(sign*.15,0,.43),(.24,.3,.58),.055)
    part("leg"+side,leather,(sign*.15,.045,.13),(.26,.43,.26),.055)
Path(__file__).with_name("hiker.json").write_text(json.dumps(parts,separators=(",",":")))

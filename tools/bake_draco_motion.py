"""Bake original authored Draco motion curves from a named Blender armature.

Run from repo root:
blender --background --python tools/bake_draco_motion.py
Outputs a compact Godot-compatible motion library and optional .blend source
under build/. No third-party assets, online requests, add-ons or model changes.
"""
import bpy
import json
import math
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
arm = bpy.data.armatures.new("Draco_motion_skeleton")
obj = bpy.data.objects.new("DracoMotionRig", arm)
bpy.context.collection.objects.link(obj)
bpy.context.view_layer.objects.active = obj
obj.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
def bone(name, head, tail, parent=None):
    b=arm.edit_bones.new(name); b.head=head; b.tail=tail
    if parent: b.parent=arm.edit_bones[parent]
    return b
bone("root",(0,0,.6),(0,0,1))
bone("head",(0,-.56,.85),(0,-.96,1.02),"root")
bone("tail",(0,.65,.63),(0,1.35,.48),"root")
bone("wing_l",(-.15,0,.92),(-.95,.15,1.17),"root")
bone("wing_r",(.15,0,.92),(.95,.15,1.17),"root")
bone("paw_l",(-.27,-.43,.56),(-.27,-.43,0),"root")
bone("paw_r",(.27,-.43,.56),(.27,-.43,0),"root")
bone("hind_l",(-.29,.38,.55),(-.29,.38,0),"root")
bone("hind_r",(.29,.38,.55),(.29,.38,0),"root")
bpy.ops.object.mode_set(mode='POSE')
for b in obj.pose.bones: b.rotation_mode='XYZ'
# Normalized channels are authored as key poses on real armature bones.
# Asymmetric contact-and-swing intervals avoid toy-like pogo cycles.
CURVES = {
 "idle": {
   "root":[0,.04,0,-.04,0], "head":[0,.04,-.02,.025,0],
   "tail":[-.12,0,.12,0,-.12], "wing_l":[-.03,.025,0,-.015,-.03],
   "wing_r":[-.015,0,.035,0,-.015], "paw_l":[0,0,0,0,0], "paw_r":[0,0,0,0,0],
   "hind_l":[0,0,0,0,0],"hind_r":[0,0,0,0,0]},
 "walk": {
   "root":[-.05,.02,.065,.02,-.05,.02,.065,.02,-.05],
   "head":[.02,-.05,-.025,.025,.02,-.05,-.025,.025,.02],
   "tail":[-.22,-.12,.04,.19,.22,.12,-.04,-.19,-.22],
   "wing_l":[.035,-.045,-.09,-.025,.035,.07,.09,.06,.035],
   "wing_r":[-.025,.035,.07,.09,.035,-.045,-.09,-.05,-.025],
   "paw_l":[-.30,-.14,.05,.25,.52,.28,-.16,-.40,-.30],
   "paw_r":[.52,.28,-.16,-.40,-.30,-.14,.05,.25,.52],
   "hind_l":[.42,.22,-.17,-.32,-.22,-.12,.08,.23,.42],
   "hind_r":[-.22,-.12,.08,.23,.42,.22,-.17,-.32,-.22]},
 "flight": {
   "root":[-.10,-.03,.12,.08,-.10], "head":[.09,.02,-.05,.015,.09],
   "tail":[-.15,-.05,.075,.02,-.15],
   "wing_l":[-.62,.20,.85,.35,-.62],"wing_r":[-.62,.20,.85,.35,-.62],
   "paw_l":[.18,.24,.30,.22,.18],"paw_r":[.18,.24,.30,.22,.18],
   "hind_l":[.22,.19,.18,.20,.22],"hind_r":[.22,.19,.18,.20,.22]},
 "jump": {
   "root":[0,-.22,-.06,.15,.04,-.12,0],"head":[0,.15,-.12,-.07,0,.10,0],
   "tail":[0,-.18,-.08,.12,.05,-.11,0],
   "wing_l":[0,-.36,.68,.35,.10,-.12,0],"wing_r":[0,-.36,.68,.35,.10,-.12,0],
   "paw_l":[0,.32,.65,.34,-.22,.12,0],"paw_r":[0,.32,.65,.34,-.22,.12,0],
   "hind_l":[0,.15,.50,.28,-.18,.10,0],"hind_r":[0,.15,.50,.28,-.18,.10,0]}
}
scene=bpy.context.scene
scene.render.fps=60
scene.frame_start=1;scene.frame_end=49
library={}
for name, channels in CURVES.items():
    obj.animation_data_clear()
    for channel, vals in channels.items():
        p=obj.pose.bones[channel]
        for i,val in enumerate(vals):
            frame=1+round(48*i/(len(vals)-1))
            p.rotation_euler.x=float(val)
            p.keyframe_insert(data_path="rotation_euler",index=0,frame=frame,group=channel)
    action=obj.animation_data.action
    action.name="Draco_"+name
    action.use_fake_user=True
    samples=[]
    for frame in range(1,50):
        scene.frame_set(frame)
        bpy.context.view_layer.update()
        samples.append([round(float(obj.pose.bones[c].rotation_euler.x),5) for c in channels])
    library[name]=samples
bpy.ops.object.mode_set(mode='OBJECT')
out=ROOT/'assets'/'draco_motion_library.json'
out.write_text(json.dumps({"version":1,"fps":60,"channels":list(CURVES["idle"]),"motions":library},separators=(',',':'))+'\n')
build=ROOT/'build';build.mkdir(exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=str(build/'draco-motion-rig.blend'))
print("BAKED",out,len(library),"motions",len(next(iter(library.values()))),"samples each")

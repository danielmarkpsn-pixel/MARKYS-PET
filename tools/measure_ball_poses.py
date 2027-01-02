"""Geometry metadata for original ball poses; reads pixels, does not edit art.
Run after importing the six original sprite atlases. Uses the existing measured
correspondence algorithm. A common baseline and bounded mesh deformation keep
the planted paws stable while the dominant painting changes."""
from concurrent.futures import ProcessPoolExecutor
from scipy.ndimage import label
from measure_motion import *
PAIRS = [(0,1),(1,2),(2,3),(3,4),(4,0)]
def bounds(name,cols,rows):
    im=image(name); H,W=im.shape[:2]; out=[]
    cuts={"kick_ages_a_61":[0,280,610,882,H],"kick_ages_c_61":[0,281,610,865,H],"kick_ages_b_61":[0,236,525,765,H]}.get(name,[round(j*H/rows) for j in range(rows+1)])
    for y in range(rows):
        for x in range(cols):
            x0,x1=round(x*W/cols),round((x+1)*W/cols)
            y0,y1=cuts[y],cuts[y+1]
            a=im[y0:y1,x0:x1,3]
            labs,n=label(a>160/255);count=np.bincount(labs.ravel());count[0]=0
            ys,xs=np.where(np.isin(labs,np.flatnonzero(count>max(25,count.max()*.018))))
            left=max(x0,x0+int(xs.min())-3);top=max(y0,y0+int(ys.min())-3)
            right=min(x1,x0+int(xs.max())+4);bot=min(y1,y0+int(ys.max())+4)
            out.append((left,top,right-left,bot-top))
    return out
def names(spec,stage):
    group="abc"[spec//2]
    adult="kick_ages_"+group+"_61"
    young="kick_juvenile_"+group+"_61"
    if stage!=2 and (ROOT/"assets"/(adult+".webp")).exists():
        return adult,(spec%2)*2+(1 if stage>=3 else 0),4
    return young,spec%2,2
def metadata(spec,stage):
    name,row,rows=names(spec,stage)
    regs=bounds(name,4,rows)[row*4:row*4+4]
    heights=[1.0]+[r[3]/regs[-1][3] for r in regs]
    return name,regs,heights
def process(spec):
    chunks=[];meta=[]
    for stage in range(5):
        name,regs,heights=metadata(spec,stage)
        crops=[idle(spec,stage)]+[crop_atlas(name,r) for r in regs]
        feats=[feature(im,h) for im,h in zip(crops,heights)]
        for i,j in PAIRS:
            chunks.append(offsets(crops[i],heights[i],flow(feats[i],feats[j]),heights[j]))
            chunks.append(offsets(crops[j],heights[j],flow(feats[j],feats[i]),heights[i]))
        meta.append((name,regs,heights))
        print("ball geometry",spec,stage,flush=True)
    raw=b"".join(chunks)
    return len(raw),base64.b64encode(zlib.compress(raw,9)).decode(),meta
if __name__=="__main__":
    with ProcessPoolExecutor(max_workers=3) as ex: result=list(ex.map(process,range(6)))
    lines=["extends RefCounted","# Original ball pose atlas regions and measured geometric offsets.",
           "const GRID:=13","const QUANTIZATION:=400.0",
           "const PAIRS:=[Vector2i(0,1),Vector2i(1,2),Vector2i(2,3),Vector2i(3,4),Vector2i(4,0)]",
           f"const RAW_SIZE:={result[0][0]}","const PACKED:=["]
    lines.extend('\t"'+r[1]+'",' for r in result)
    lines.extend(["]","const ATLAS:=["])
    for _,_,meta in result:
        lines.append("\t[")
        for name,regs,heights in meta:
            reg=",".join("Rect2(%d,%d,%d,%d)"%r for r in regs)
            hs=",".join(f"{x:.5f}" for x in heights)
            lines.append(f'\t\t{{"path":"res://assets/{name}.webp","regions":[{reg}],"heights":[{hs}]}},')
        lines.append("\t],")
    lines.extend(["]",""])
    (ROOT/"scripts/kick_pose_data.gd").write_text("\n".join(lines))

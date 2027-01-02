"""Measure geometric correspondence of the project's OWN sprite atlases.

Reads pixels only for alpha/color feature matching; never saves or changes an
image. Output is quantized vertex offsets for the Godot motion mesh. Run with
Pillow, numpy and scipy in a developer environment; none ships with the game.
"""
from pathlib import Path
import re, base64, zlib
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates, zoom
ROOT = Path(__file__).resolve().parents[1]
NAMES = ["flamy","aqualy","leafy","sky","lumy","shadow"]
JUMPS = ["fire_water","nature_air","light_shadow"]
GRID = 13
RES = 76.0
SHAPE = (100,180)
CENTER = (90.0,89.0)
# IDLE, 4 walk keys, crouch, airborne. Both directions are measured.
PAIRS = [(1,2),(2,3),(3,4),(4,1),(0,1),(0,2),(0,3),(0,4),(0,5),(5,6),(0,6)]
source = (ROOT/"scripts/draco_motion_frames.gd").read_text()
regions = {}
for name, content in re.findall(r'"(motion_[^"]+)":\[(.*?)\]',source,re.S):
    regions[name] = [tuple(map(int,m)) for m in re.findall(r'Rect2\((\d+),(\d+),(\d+),(\d+)\)',content)]
images = {}
def image(name):
    if name not in images: images[name] = np.asarray(Image.open(ROOT/"assets"/(name+".webp")).convert("RGBA"),dtype=np.float32)/255.0
    return images[name]
def crop_atlas(name, region):
    x,y,w,h=region
    return image(name)[y:y+h,x:x+w]
def idle(spec,stage):
    name,c,r,n=("guardians",3,2,spec) if stage==4 else ("pets",3,2,spec) if stage==1 else ("growth",3,6,spec+{0:0,2:6,3:12}[stage])
    im=image(name); h,w=im.shape[:2]; tw,th=w//c,h//r
    cell=im[n//c*th:(n//c+1)*th,n%c*tw:(n%c+1)*tw]
    ys,xs=np.nonzero(cell[:,:,3]>0)
    return cell[ys.min():ys.max()+1,xs.min():xs.max()+1]
def shape(crop,h):
    return float(crop.shape[1])/crop.shape[0]*h,h
def feature(crop,h):
    w,_=shape(crop,h)
    y,x=np.indices(SHAPE,dtype=np.float32)
    xx=((x-CENTER[0])/RES+w*.5)/w*(crop.shape[1]-1)
    yy=((y-CENTER[1])/RES+h)/h*(crop.shape[0]-1)
    sample=np.stack([map_coordinates(crop[:,:,k],[yy,xx],order=1,mode="constant",cval=0,prefilter=False) for k in range(4)],axis=-1)
    alpha=sample[:,:,3]
    # Color is premultiplied against transparent pixels so background noise
    # cannot drive the matching. Alpha, luminance and color are features.
    lum=sample[:,:,:3]@np.array([.30,.59,.11],dtype=np.float32)
    return np.stack([alpha*.82,alpha*lum*.70,alpha*sample[:,:,0]*.45,alpha*sample[:,:,2]*.45],axis=-1).astype(np.float32)
def flow(a,b):
    # Pyramid iterative Lucas–Kanade. Local least-squares displacement,
    # with regularization where no visual feature exists. Forward and reverse
    # are independent: hidden paws do not need an invented one-to-one match.
    u=v=None
    for factor in [.5,1.0]:
        a1=zoom(a,(factor,factor,1),order=1,prefilter=False)
        b1=zoom(b,(factor,factor,1),order=1,prefilter=False)
        if u is None:
            u=np.zeros(a1.shape[:2],np.float32);v=u.copy()
        else:
            u=zoom(u,(a1.shape[0]/u.shape[0],a1.shape[1]/u.shape[1]),order=1,prefilter=False)*2
            v=zoom(v,(a1.shape[0]/v.shape[0],a1.shape[1]/v.shape[1]),order=1,prefilter=False)*2
        gy,gx=np.gradient(b1,axis=(0,1))
        yy,xx=np.indices(u.shape,dtype=np.float32)
        for _ in range(6):
            coords=[yy+v,xx+u]
            def sample(q):
                return np.stack([map_coordinates(q[:,:,k],coords,order=1,mode="nearest",prefilter=False) for k in range(q.shape[-1])],axis=-1)
            warp=sample(b1); ix=sample(gx); iy=sample(gy); d=a1-warp
            blur=lambda q:gaussian_filter(np.sum(q,axis=-1),1.7)
            aa=blur(ix*ix)+.0015;bb=blur(ix*iy);cc=blur(iy*iy)+.0015
            dd=blur(ix*d);ee=blur(iy*d); det=aa*cc-bb*bb
            du=np.clip((cc*dd-bb*ee)/det,-2,2);dv=np.clip((aa*ee-bb*dd)/det,-2,2)
            u=gaussian_filter(u+du,.85);v=gaussian_filter(v+dv,.85)
    return u,v
def offsets(src,h,fields,other_h):
    w,h=shape(src,h);u,v=fields
    grid=np.linspace(0,1,GRID,dtype=np.float32); yy,xx=np.meshgrid(grid,grid,indexing="ij")
    px=(xx*w-w*.5)*RES+CENTER[0];py=(yy*h-h)*RES+CENTER[1]
    dx=map_coordinates(u,[py,px],order=1,mode="nearest",prefilter=False)/RES
    dy=map_coordinates(v,[py,px],order=1,mode="nearest",prefilter=False)/RES
    # A larger crouch/contact shape has more vertical variation; the weight
    # at the actual floor is zero. Horizontal motion on the floor is allowed
    # for a moving paw, vertical sinking is not.
    dy*=np.clip((1-yy)*9,0,1)
    offsets=np.stack([dx,dy],axis=-1)
    offsets=np.clip(offsets,-.18,.18)
    # Keep the whole directional field valid even at maximum half-blend.
    base=np.stack([(xx-.5)*w,(yy-1)*h],axis=-1)
    step=1/(GRID-1)
    original=w*h*step*step
    def minimum(delta):
        p=base+delta*.5
        a=p[:-1,:-1];b=p[:-1,1:];c=p[1:,:-1];d=p[1:,1:]
        def area(x,y):return x[:,:,0]*y[:,:,1]-x[:,:,1]*y[:,:,0]
        return min(float(area(b-a,c-a).min()),float(area(d-b,c-b).min()))/original
    for _ in range(12):
        if minimum(offsets)>.40:break
        offsets*=.86
    return np.round(offsets*400).clip(-127,127).astype(np.int8).tobytes()
if __name__ == "__main__":
    rows=[]
    for spec,name in enumerate(NAMES):
        chunks=[]
        for stage in range(5):
            walk=[crop_atlas("motion_walk_"+name,r) for r in regions["motion_walk_"+name][stage*4:stage*4+4]]
            jump=[crop_atlas("motion_jump_"+JUMPS[spec//2],r) for r in regions["motion_jump_"+JUMPS[spec//2]][stage*4+(spec%2)*2:stage*4+(spec%2)*2+2]]
            crops=[idle(spec,stage)]+walk+jump
            mean=np.mean([im.shape[0] for im in walk])
            heights=[1.0]+[np.clip(im.shape[0]/mean,.94,1.06) for im in walk]+[.78,.94]
            feats=[feature(im,h) for im,h in zip(crops,heights)]
            for i,j in PAIRS:
                chunks.append(offsets(crops[i],heights[i],flow(feats[i],feats[j]),heights[j]))
                chunks.append(offsets(crops[j],heights[j],flow(feats[j],feats[i]),heights[i]))
            print(name,stage,flush=True)
        raw=b"".join(chunks)
        rows.append((len(raw),base64.b64encode(zlib.compress(raw,9)).decode()))
    output=ROOT/"scripts/draco_pose_data.gd"
    out=["extends RefCounted","# Generated geometry metadata, NOT artwork. See tools/measure_motion.py.","const GRID:=13","const QUANTIZATION:=400.0","const PAIRS:=[Vector2i(1,2),Vector2i(2,3),Vector2i(3,4),Vector2i(4,1),Vector2i(0,1),Vector2i(0,2),Vector2i(0,3),Vector2i(0,4),Vector2i(0,5),Vector2i(5,6),Vector2i(0,6)]",f"const RAW_SIZE:={rows[0][0]}","const PACKED:=["]
    for length,payload in rows:
        assert length==rows[0][0]
        out.append('\t"'+payload+'",')
    out += ["]",""]
    output.write_text("\n".join(out))
    print("Wrote",output,output.stat().st_size,"bytes",flush=True)

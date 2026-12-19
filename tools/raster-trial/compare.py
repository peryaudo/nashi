# SPDX-License-Identifier: Apache-2.0
"""Replay public probe geometry and compare recorded pixel samples in byte units."""
import json
import math
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
ORANGE = (1, .4, 0, 1)
BLUE = (0, .2, 1, 1)
BITMAP = (1, .25, 0, 1)


def rounded(x, y, w, h, rx=0, ry=0):
    if w < 0:
        x, w = x+w, -w
    if h < 0:
        y, h = y+h, -h
    if not w or not h:
        return []
    rx, ry = max(0, rx), max(0, ry)
    if rx and ry:
        rx, ry = min(rx,w/2), min(ry,h/2)
    else:
        rx = ry = 0
    k = 4*(math.sqrt(2)-1)/3
    if not rx:
        return [[(x,y,1),(x+w,y,1),(x+w,y+h,1),(x,y+h,1)]]
    return [[(x+rx,y,1),(x+w-rx,y,1),
             (x+w-rx+k*rx,y,2),(x+w,y+ry-k*ry,2),(x+w,y+ry,1),
             (x+w,y+h-ry,1),(x+w,y+h-ry+k*ry,2),(x+w-rx+k*rx,y+h,2),(x+w-rx,y+h,1),
             (x+rx,y+h,1),(x+rx-k*rx,y+h,2),(x,y+h-ry+k*ry,2),(x,y+h-ry,1),
             (x,y+ry,1),(x,y+ry-k*ry,2),(x+rx-k*rx,y,2),(x+rx,y,1)]]


def ellipse(x,y,w,h):
    return rounded(x,y,w,h,abs(w)/2,abs(h)/2)


def fill(shape, color=ORANGE, aa=True, odd=False):
    return (0,aa,odd,color,shape)


def clip(shape, aa=True):
    return (1,aa,False,ORANGE,shape)


def alpha(color, a):
    return (*color[:3],a)


def rotated(tx):
    c, s = math.cos(math.pi/6), math.sin(math.pi/6)
    return [[(tx+x*c-y*s,8.25+x*s+y*c,t) for x,y,t in rounded(-5,-3,10,6)[0]]]


def cases():
    def edge(name, size, *ops):
        return ("EdgeCoverage",name,size,size,None,ops)
    rect = rounded(1.25,2.375,4,3.875)
    for name in ("a1_default","a2_should_true","a4_allows_true","a7_should_restored"):
        yield edge(name,8,fill(rect))
    for name in ("a3_should_false","a5_allows_false","a6_allows_false_should_true","a8_allows_not_restored"):
        yield edge(name,8,fill(rect,aa=False))
    yield edge("a9_should_false_tie",8,fill(rounded(1.5,2.5,4,3),aa=False))
    for name, ca, fa in (("a10_should_false_clip",False,False),
                         ("u17_clip_false_fill_true",False,True),("u17_clip_true_fill_false",True,False)):
        yield edge(name,8,clip(rect,ca),fill(rounded(0,0,8,8),aa=fa))
    q = rounded(2.25,2.5,6.875,4.875)
    yield edge("b1_rect_quarters_opaque",12,fill(q))
    yield edge("b2_rect_quarters_half",12,fill(q,alpha(ORANGE,.5)))
    for name in ("b3_rect_tenths_opaque","b4_rect_tenths_path"):
        yield edge(name,12,fill(rounded(2.1,3.3,6.77,5.04)))
    for kind in ("direct","path"):
        for n in (-2,-1,1,2):
            sign = "minus" if n<0 else "plus"
            yield edge(f"u4_rect_{kind}_{sign}_{abs(n)}",12,fill(rounded(2.1+n/1024,3.3,6.77,5.04)))
    yield edge("b5_rotated_rect_opaque",16,fill(rotated(7.75)))
    yield edge("b6_rotated_rect_half",16,fill(rotated(7.75),alpha(ORANGE,.5)))
    for n in range(1,5):
        yield edge(f"u6_rotated_translation_{n}",16,fill(rotated(7.75+n/64)))
    rr = rounded(2,3,12,10,4,4)
    yield edge("b7_rounded_rect_opaque",16,fill(rr))
    yield edge("b8_rounded_rect_half",16,fill(rr,alpha(ORANGE,.5)))
    for x,y in ((2,4),(4,2)):
        yield edge(f"u7_rounded_radii_{x}_{y}",16,fill(rounded(2,3,12,10,x,y)))
    circle = ellipse(2.5,1.75,11,11)
    yield edge("b9_circle_opaque",16,fill(circle))
    yield edge("b10_circle_half",16,fill(circle,alpha(ORANGE,.5)))
    yield edge("u8_circle_explicit_path",16,fill(circle))
    rr = rounded(2,2,12,12,5,5)
    full = rounded(0,0,16,16)
    yield edge("b11_rounded_clip_opaque",16,clip(rr),fill(full))
    yield edge("b12_rounded_clip_half",16,clip(rr),fill(full,alpha(ORANGE,.5)))
    yield edge("b17_rounded_clip_reference",16,fill(rr))
    for name,cx,fx in (("b13_rounded_clip_shared_edge",2.5,2.5),
                      ("u12_shared_edge_wide_clip",2.25,2.625),
                      ("u12_shared_edge_wide_shape",2.625,2.25)):
        yield edge(name,16,clip(rounded(cx,2,11,12,4,4)),fill(rounded(fx,4.25,8.25,7.5)))
    yield edge("b14_half_circle_over_rect",16,fill(rounded(2.5,2.5,8,8),BLUE),
               fill(ellipse(5,5,9,9),alpha(ORANGE,.5)))
    yield edge("b15_half_over_same_circle",16,fill(circle,BLUE),fill(circle,alpha(ORANGE,.5)))
    yield edge("b16_half_circle_over_full",16,fill(full,BLUE),fill(circle,alpha(ORANGE,.5)))
    for label,a in (("three_tenths",.3),("three_quarters",.75)):
        yield edge("u13_circle_over_opaque_"+label,16,fill(circle,BLUE),fill(circle,alpha(ORANGE,a)))
        yield edge("u14_repeated_translucent_"+label,16,fill(circle,alpha(BLUE,a)),fill(circle,alpha(ORANGE,a)))
    for name,a in (("u9_color_quarter",.25),("u9_color_three_tenths",.3),
                   ("u9_color_three_quarters",.75),("u10_color_opaque_reference",1)):
        yield edge(name,12,fill(q,(.3,.6,.9,a)))

    def bitmap(name,w,h,points,*ops):
        return ("BitmapContext",name,w,h,points,ops)
    standard = [(8,8),(8,55),(32,32),(55,8),(55,55)]
    corners = [(7,7),(7,56),(32,32),(32,7),(0,32)]
    for name,r in (("rounded_radii",24),("rounded_half",30),("rounded_zero",0),("rounded_negative",-24),("rounded_mutable",24)):
        yield bitmap(name,64,64,corners,fill(rounded(2,2,60,60,r,r),BITMAP))
    yield bitmap("rounded_above_half",64,64,corners[:2]+[(13,13)]+corners[2:],fill(rounded(2,2,60,60,48,48),BITMAP))
    yield bitmap("rounded_unequal",128,128,[(27,6),(6,27),(64,64),(64,6),(0,64)],fill(rounded(4,4,120,120,60,24),BITMAP))
    yield bitmap("rounded_one_dimension_above_half",128,128,[(10,14),(31,9),(64,64),(0,64)],fill(rounded(4,4,120,120,96,24),BITMAP))
    yield bitmap("rounded_both_dimensions_above_half",168,88,[(35,10),(24,27),(84,44),(0,44)],fill(rounded(4,4,160,80,120,80),BITMAP))
    yield bitmap("rounded_equal_radii_oblong",168,88,[(30,9),(15,28),(84,44),(0,44)],fill(rounded(4,4,160,80,70,70),BITMAP))
    for name in ("fill_ellipse","ellipse_path"):
        yield bitmap(name,64,64,standard,fill(ellipse(4,4,56,56),BITMAP))
    for name in ("open_triangle","closed_triangle"):
        yield bitmap(name,64,64,standard,fill([[(4,4,1),(60,4,1),(32,60,1)]],BITMAP))


    def bm(name,*ops,points=standard):
        return bitmap(name,64,64,points,*ops)
    center = rounded(20,20,24,24)
    full = rounded(0,0,64,64)
    small = rounded(3,3,16,20)
    outer = rounded(4,4,56,56)
    light = (.5,.75,1,1)
    blue = (0,.25,1,.5)
    for name in ("rgb_fill","negative_rect","begin_path","fill_discards_path","path_fixed_at_add",
                 "path_survives_state","singular_scale","alpha_clamp"):
        yield bm(name,fill(center,BITMAP))
    for name in ("rect_path_init","rect_path_transform"):
        yield bm(name,fill(center,light))
    yield bm("default_fill",fill(small,(0,0,0,1)))
    yield bm("row_order",fill(rounded(3,0,16,20),BITMAP),points=[(8,2),(8,8),(8,55),(8,61),(55,32)])
    for name in ("empty_rect","empty_rect_height","empty_ellipse","empty_rect_array","empty_fill_path","null_rect","line_without_point"):
        points = {"empty_rect_height": [(8,8),(32,26),(32,36),(55,55)],
                  "empty_ellipse": [(8,8),(26,32),(36,32),(55,55)]}.get(name,standard)
        yield bm(name,fill([],BITMAP),points=points)
    yield bm("infinite_rect",fill(full,BITMAP))
    yield bm("ellipse_negative",fill(ellipse(60,60,-56,-56),BITMAP))
    yield bm("ellipse_discards_path",fill(ellipse(20,20,24,24),light))
    for name,shape in (("translate",rounded(28,28,12,12)),("scale",rounded(20,20,20,20)),
                       ("mirror",rounded(45,3,16,20)),("rotate",rounded(41,3,20,16)),
                       ("concatenate",rounded(24,24,20,20)),("clip_bounds_transformed",full)):
        yield bm(name,fill(shape,BITMAP))
    yield bm("path_transform_order",fill(rounded(28,28,24,24),BITMAP),points=[(8,8),(20,43),(36,27),(55,8)])
    for name in ("clip_rect","clip_negative_rect","unmatched_restore"):
        yield bm(name,clip(center),fill(full,BITMAP))
    yield bm("clip_discards_path",clip(center),fill(full,light))
    yield bm("clip_path",clip(ellipse(4,4,56,56)),fill(full,BITMAP))
    yield bm("clip_intersection",clip(rounded(0,0,44,64)),clip(rounded(20,20,44,24)),fill(full,light))
    yield bm("clip_rect_union",clip(rounded(0,0,20,64)+rounded(44,0,20,64)),fill(full,BITMAP))
    yield bm("clip_even_odd",(1,True,True,ORANGE,outer+center),fill(full,light))
    yield bm("clip_empty_rect",clip(center),clip([]),fill(full,BITMAP),points=[(8,8),(26,32),(36,32),(55,55)])
    yield bm("clip_empty_path",fill(full,BITMAP))
    yield bm("clip_empty_path_restricted",clip(center),fill(full,BITMAP))
    yield bm("clip_empty_array",fill(full,BITMAP))
    yield bm("clip_empty_array_restricted",clip(center),fill(full,BITMAP))
    for label,inner in (("rect",center),("ellipse",ellipse(20,20,24,24))):
        for rule in ("winding","evenOdd"):
            yield bm(f"nested_{label}_{rule}",fill(outer+inner,BITMAP,odd=rule=="evenOdd"))
    for label,inner in (("rect",center),("ellipse",ellipse(20,20,24,24)),("rounded",rounded(20,20,24,24,6,6))):
        for method in ("mutable","initializer","context"):
            if label=="rounded" and method=="context":
                continue
            name = f"{label}_initializer_absolute_winding" if method=="initializer" else f"{method}_{label}_absolute_winding"
            yield bm(name,fill(outer+inner,BITMAP),points=[(0,32),(12,32),(32,32),(52,32)])
    for name in ("clear_rect","clear_negative_rect","clear_normal_alpha"):
        yield bm(name,fill(full,BITMAP),(2,True,False,ORANGE,center))
    yield bm("clear_state",fill(full,BITMAP),clip(rounded(0,0,40,64)),(2,True,False,ORANGE,rounded(20,20,40,40)),points=[(8,32),(25,32),(35,32),(48,32),(32,8)])
    yield bm("copy_blend",fill(full,BITMAP),(3,True,False,blue,center))
    yield bm("alpha_product",fill(center,alpha(blue,.25)))
    yield bm("alpha_replacement",fill(center,alpha(BITMAP,.5)))
    yield bm("normal_blend",fill(rounded(0,0,20,64),BITMAP),fill(rounded(20,0,24,64),alpha(BITMAP,.5)),fill(rounded(0,0,60,64),blue))
    yield bm("overlapping_rects",fill(rounded(0,0,44,64)+rounded(20,0,40,64),blue))
    reset = (4,True,False,ORANGE,[])
    yield bm("nested_state",fill(full,(.25,.5,.75,1)),clip(rounded(20,0,24,64)),fill(full,alpha(blue,.25)),reset,fill(rounded(0,0,16,64),alpha(BITMAP,.75)))
    yield bm("reset_clip",fill(full,BITMAP),clip(center),fill(full,blue))
    strips = [rounded(0,0,20,64),rounded(20,0,24,64),rounded(44,0,16,64)]
    for name,colors in (("gray_fill",[(.25,.25,.25,1),(.5,.5,.5,1),(.75,.75,.75,1)]),
                        ("gray_alpha_clamp",[(0,0,0,1),(1,1,1,.5),(.5,.5,.5,0)]),
                        ("rgb_clamp",[(0,1,.25,1),(1,.25,0,.5),(.25,0,1,1)])):
        yield bm(name,*(fill(shape,color) for shape,color in zip(strips,colors)))
    yield bm("color_spaces",fill(strips[0],(.2,.5,.8,1)),fill(strips[1],(.5,.5,.5,1)))
    yield bm("color_device_to_srgb",fill(center,(.2,.5,.8,.7)))
    yield bm("initial_memory")
    for name in ("format_first","format_skip_last","format_big_endian"):
        yield bitmap(name,32,32,[(5,16),(16,16),(28,16)],
                     fill(rounded(0,0,10,32),(.25,.5,1,1)),
                     fill(rounded(12,0,10,32),(1,.25,.5,.5)))
    yield bitmap("caller_memory",20,20,[(8,8),(0,0)],
                 fill(rounded(0,0,20,20),(32/255,64/255,96/255,1)),
                 fill(rounded(4,4,12,12),(1,0,0,.5)))


def render(binary,w,h,ops):
    lines = [f"{w} {h} {len(ops)}"]
    for op,aa,odd,color,shape in ops:
        rgba = [math.floor(v*255+.5) for v in color]
        lines.append(" ".join(map(str,[op,int(aa),int(odd),*rgba,len(shape)])))
        for contour in shape:
            lines.append(str(len(contour)))
            lines.extend(" ".join(map(str,p)) for p in contour)
    result = subprocess.run([binary],input=("\n".join(lines)+"\n").encode(),check=True,capture_output=True).stdout
    if len(result)!=w*h*4:
        raise ValueError("wrong raster output size")
    return result


def main():
    binaries = sys.argv[1:]
    if len(binaries)!=3:
        raise SystemExit("usage: compare.py FREETYPE BLEND_JIT BLEND_NOJIT")
    print("| Probe | Samples | FreeType/pixman | Blend2D JIT | Blend2D no JIT |")
    print("|---|---:|---|---|---|")
    seen = set()
    for area,name,w,h,points,ops in cases():
        if (area,name) in seen:
            raise ValueError(f"duplicate scene {area}/{name}")
        seen.add((area,name))
        path = ROOT/"conformance"/"goldens"/"CoreGraphics"/area/(name+".json")
        if path.is_symlink() or not path.is_file():
            raise ValueError(f"expected regular golden file: {path}")
        golden = json.loads(path.read_text())
        if golden["probe"] != f"CoreGraphics/{area}/{name}":
            raise ValueError(f"wrong probe id: {path}")
        records = golden["records"]
        record, = [r for r in records if r["kind"] == "sample" and r["key"] in ("pixels","alpha","after")]
        a = record["key"]=="alpha"
        if points is None:
            points = [(x,y) for y in range(h) for x in range(w)]
            reference = [p for row in record["value"] for p in row]
        else:
            reference = record["value"]
        if a:
            reference = [[v] for v in reference]
        channels = [3] if a else [3,0,1,2] if name=="format_first" else list(range(4))
        if len(reference)!=len(points):
            raise ValueError(f"{name}: sample count mismatch")
        if any(not (0 <= x < w and 0 <= y < h) for x,y in points):
            raise ValueError(f"{name}: sample outside raster")
        if any(len(p)!=len(channels) or any(type(v) not in (int,float) or not 0<=v<=1 for v in p)
               for p in reference):
            raise ValueError(f"{name}: invalid pixel reference")
        cells = []
        for binary in binaries:
            raster = render(binary,w,h,ops)
            errors = [[abs(raster[(y*w+x)*4+c]-round(v*255))
                       for c,v in zip(channels,p,strict=True)] for (x,y),p in zip(points,reference,strict=True)]
            maxima = [max(col) for col in zip(*errors)]
            near = sum(max(e)<=2 for e in errors)
            cells.append(f"{'/'.join(map(str,maxima))}; {near}/{len(errors)}")
        print(f"| {area}/{name} | {len(points)} | {' | '.join(cells)} |")
    for area in ("EdgeCoverage","BitmapContext"):
        directory = ROOT/"conformance"/"goldens"/"CoreGraphics"/area
        for path in directory.iterdir():
            if path.is_symlink() or not path.is_file() or path.suffix != ".json" or path.name.startswith("."):
                raise ValueError(f"unexpected golden entry: {path}")
            records = json.loads(path.read_text())["records"]
            if any(r["kind"]=="sample" and r["key"] in ("pixels","alpha","after") for r in records):
                if (area,path.stem) not in seen:
                    raise ValueError(f"missing scene: {area}/{path.stem}")


if __name__ == "__main__":
    main()

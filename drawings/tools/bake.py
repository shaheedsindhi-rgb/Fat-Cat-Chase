"""Bakes the drawing code into sprite sheets for the Godot project."""
import base64, json, pathlib, sys, time
from playwright.sync_api import sync_playwright
root = pathlib.Path(__file__).resolve().parents[1]
out = root/'godot'/'art' if (root/'godot').exists() else root.parent/'art'
only = set(sys.argv[1:])
src = '\n'.join((root/'src'/f).read_text() for f in ['01-core.js','02-data.js','03-sim.js','10-art-core.js','11-art-cat.js','12-art-mice.js','13-art-items.js','14-art-worlds.js','15-art-home.js','16-art-story.js','17-art-fox.js','18-art-icon.js','19-art-climb.js','20-art-floor.js','30-view.js'])
page_html = '<!DOCTYPE html><html><body><script>'+src+'</script><script>'+(root/'tools'/'bake.js').read_text()+'\nwindow.BAKE=BAKE;window.META={FUR:Object.keys(FUR),MICE:[...DEX_ORDER,"decoy","guard"],WORLDS:Object.keys(PLACES)};</script></body></html>'
(root/'tools'/'_bake.html').write_text(page_html)
total = 0
def bleed(data, frames):
    """Small copies of a sprite are mixed from its neighbours, the see-through ones too.
    Those are black by nature, which gives soft brushes a dark rim. This gives them the
    colour of what they are next to."""
    import io
    import numpy as np
    from PIL import Image
    from scipy import ndimage
    a = np.array(Image.open(io.BytesIO(data)).convert('RGBA'))
    solid = a[..., 3] > 24
    near = ndimage.distance_transform_edt(~solid, return_distances=False, return_indices=True)
    a[..., :3] = a[near[0], near[1], :3]
    for f in frames.values():
        x, y, w, h = f[:4]
        part = a[max(0, y - 3):y + h + 3, max(0, x - 3):x + w + 3]
        full = part[part[..., 3] > 200][:, :3]
        if len(full) and full.min() >= 250:
            part[..., :3] = 255              # a brush: white all over
    out_ = io.BytesIO()
    Image.fromarray(a).save(out_, 'PNG', optimize=True)
    return out_.getvalue()

def save(r):
    global total
    p = out/(r['name']+'.png'); p.parent.mkdir(parents=True, exist_ok=True); data = base64.b64decode(r['png'])
    if r['name'] == 'bits' or r['name'].startswith('decor/'): data = bleed(data, r['meta']['frames'])
    p.write_bytes(data); total += len(data)
    if r.get('meta'): p.with_suffix('.json').write_text(json.dumps(r['meta'], separators=(',',':')))
    if r.get('warn'): print('   touches the edge:', r['name'], r['warn'][:8])
    print(f"{r['name']:<24}{r['size'][0]:>5}x{r['size'][1]:<5}{len(data)//1024:>5} KB")
with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(); errs=[]; pg.on('pageerror', lambda e: errs.append((e.stack or str(e))[:600]))
    pg.goto('file://'+str(root/'tools'/'_bake.html')); meta = pg.evaluate('META')
    jobs = [('wear','BAKE.wear()'),('kittens','BAKE.kittens()'),('things','BAKE.things()'),('bits','BAKE.bits()'),('icons','BAKE.icons()'),('thumbs','BAKE.thumbs()'),('floors','BAKE.floors()'),('home','BAKE.home()'),('story','BAKE.story()'),('fox','BAKE.fox()'),('appicon','BAKE.appicon()'),('maps','BAKE.maps()'),('decor','BAKE.decor()')]
    jobs += [('cat',f'BAKE.cat("{f}")') for f in meta['FUR']] + [('mouse',f'BAKE.mouse("{m}")') for m in meta['MICE']] + [('world',f'BAKE.world("{w}")') for w in meta['WORLDS']]
    info = {}
    for kind, js in jobs:
        if only and kind not in only: continue
        t=time.time()
        try: r = pg.evaluate(js)
        except Exception as e: print('FAILED', js, str(e)[:700]); continue
        rs = r if isinstance(r, list) else [r]
        for x in rs:
            save(x)
            if x.get('info'): info[x['name']] = x['info']
    if info: (out/'worlds'/'layers.json').write_text(json.dumps(info, indent=0))
    for e in errs[:5]: print('PAGE ERROR', e)
    b.close()
print('total', total//1024, 'KB')

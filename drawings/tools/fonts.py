"""Builds the game's own fat lettering as real fonts, and trims the text font."""
import math, re, sys, pathlib
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
from fontTools import subset
root = pathlib.Path(__file__).resolve().parents[1]
out = root/'godot'/'fonts' if (root/'godot').exists() else root.parent/'fonts'
js = (root/'src'/'10-art-core.js').read_text(); block = js[js.index('const GLYPHS = {'):js.index('/* Lays a word out.')]
G = {}
for m in re.finditer(r"""(?:'([^'])'|"([^"])"|([A-Za-z0-9])): \[(-?\d+), '([^']*)'\]""", block): G[m[1] or m[2] or m[3]] = (int(m[4]), m[5])
assert len(G) > 45, len(G)
K = 7.0
def flatten(d):
    toks = re.findall(r'[MLQ]|-?\d+(?:\.\d+)?', d); i = 0; lines = []; cur = None; cmd = None
    while i < len(toks):
        if toks[i] in 'MLQ': cmd = toks[i]; i += 1
        n = 2 if cmd in 'ML' else 4; v = [float(x) for x in toks[i:i+n]]; i += n
        if cmd == 'M': cur = (v[0], v[1]); lines.append([cur])
        elif cmd == 'L': cur = (v[0], v[1]); lines[-1].append(cur)
        else:
            x0, y0 = cur; N = 9
            for k in range(1, N+1): t = k/N; lines[-1].append(((1-t)**2*x0+2*(1-t)*t*v[0]+t*t*v[2], (1-t)**2*y0+2*(1-t)*t*v[1]+t*t*v[3]))
            cur = (v[2], v[3])
    return lines
def capsule(pen, a, b, r):
    ang = math.atan2(b[1]-a[1], b[0]-a[0]) if a != b else 0.0
    # clockwise in a y-up font: up the left side of the stroke, round the far end, back, round the near end
    def arc(c, start, end, first):
        n = 4; step = (end-start)/n; pts = []
        for i in range(n):
            t0 = start+step*i; t1 = t0+step; tm = (t0+t1)/2; q = r/math.cos(step/2)
            pts.append(((c[0]+q*math.cos(tm), c[1]+q*math.sin(tm)), (c[0]+r*math.cos(t1), c[1]+r*math.sin(t1))))
        return pts
    s = (a[0]+r*math.cos(ang+math.pi/2), a[1]+r*math.sin(ang+math.pi/2)); pen.moveTo((round(s[0]), round(s[1])))
    e = (b[0]+r*math.cos(ang+math.pi/2), b[1]+r*math.sin(ang+math.pi/2)); pen.lineTo((round(e[0]), round(e[1])))
    for c, p in arc(b, ang+math.pi/2, ang-math.pi/2, True): pen.qCurveTo((round(c[0]), round(c[1])), (round(p[0]), round(p[1])))
    q = (a[0]+r*math.cos(ang-math.pi/2), a[1]+r*math.sin(ang-math.pi/2)); pen.lineTo((round(q[0]), round(q[1])))
    for c, p in arc(a, ang-math.pi/2, ang-math.pi*1.5, False): pen.qCurveTo((round(c[0]), round(c[1])), (round(p[0]), round(p[1])))
    pen.closePath()
def build(name, weight, body=None):
    """weight = stroke; body = the weight whose spacing to use (for the shine layer)"""
    base = body or weight; dx, dy = (-.17*base, -.2*base) if body else (0, 0); gap = 9
    names = ['.notdef', 'space']; cmap = {32: 'space'}; glyphs = {}; adv = {}
    empty = TTGlyphPen(None).glyph(); glyphs['.notdef'] = empty; glyphs['space'] = empty; adv['.notdef'] = (400, 0); adv['space'] = (round(34*K), 0)
    for ch, (w, d) in G.items():
        gn = 'g%04X' % ord(ch); pen = TTGlyphPen(None); ox = base/2 + gap/2
        def P(p): return ((p[0]+ox+dx)*K, (100-(p[1]+dy)+base/2)*K)
        for ln in flatten(d):
            pts = [P(p) for p in ln]
            if len(pts) == 1: capsule(pen, pts[0], pts[0], weight/2*K)
            for a, b in zip(pts, pts[1:]): capsule(pen, a, b, weight/2*K)
        glyphs[gn] = pen.glyph(); names.append(gn); cmap[ord(ch)] = gn; adv[gn] = (round((w+base+gap)*K), 0)
    for ch in 'abcdefghijklmnopqrstuvwxyz':
        if ch not in G: cmap[ord(ch)] = 'g%04X' % ord(ch.upper())
    cmap[0x2019] = cmap[ord("'")]
    fb = FontBuilder(1000, isTTF=True); fb.setupGlyphOrder(names); fb.setupCharacterMap(cmap); fb.setupGlyf(glyphs)
    met = {n: (adv[n][0], (glyphs[n].xMin if hasattr(glyphs[n], 'xMin') and glyphs[n].numberOfContours else 0)) for n in names}
    fb.setupHorizontalMetrics(met); fb.setupHorizontalHeader(ascent=980, descent=-120); fb.setupNameTable({'familyName': name, 'styleName': 'Regular'}); fb.setupOS2(sTypoAscender=980, sTypoDescender=-120, usWinAscent=1000, usWinDescent=200); fb.setupPost(); fb.save(out/(name+'.ttf')); print(name, len(names), 'glyphs', (out/(name+'.ttf')).stat().st_size//1024, 'KB')
build('Chonk', 30); build('ChonkShine', 5.1, 30); build('ChonkFat', 42);
src = '/usr/share/fonts/truetype/google-fonts/ofl/dmsans/DMSans[opsz,wght].ttf'
for nm, w in [('Medium', 600), ('Bold', 800), ('Black', 1000)]:
    f = TTFont(src); axes = {a.axisTag: (a.minValue, a.maxValue) for a in f['fvar'].axes}; inst = instancer.instantiateVariableFont(f, {'wght': min(w, axes['wght'][1]), 'opsz': 14}); o = subset.Options(); o.layout_features = ['kern', 'liga', 'tnum', 'mark']; o.name_IDs = ['*']; o.notdef_outline = True
    s = subset.Subsetter(o); s.populate(unicodes=list(range(32, 127))+list(range(160, 384))+[0x2013, 0x2014, 0x2018, 0x2019, 0x201C, 0x201D, 0x2026, 0x00D7]); s.subset(inst); p = out/f'Text-{nm}.ttf'; inst.save(p); print(p.name, axes, p.stat().st_size//1024, 'KB')
import shutil; shutil.copy('/usr/share/fonts/truetype/google-fonts/ofl/dmsans/OFL.txt', out/'DMSans-OFL.txt')

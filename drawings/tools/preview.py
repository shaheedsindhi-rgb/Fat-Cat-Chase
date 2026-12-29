import pathlib, sys
from playwright.sync_api import sync_playwright
# preview.py <out.png> <w> <h> <js that draws with c>
root=pathlib.Path(__file__).resolve().parents[1]; src='\n'.join((root/'src'/f).read_text() for f in ['01-core.js','02-data.js','03-sim.js','10-art-core.js','11-art-cat.js','12-art-mice.js','13-art-items.js','14-art-worlds.js','15-art-home.js','16-art-story.js','17-art-fox.js','18-art-icon.js','19-art-climb.js','20-art-floor.js','30-view.js'])
out,w,h,js=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),open(sys.argv[4]).read()
with sync_playwright() as p:
    b=p.chromium.launch(); pg=b.new_page(viewport={'width':w,'height':h}); pg.on('pageerror',lambda e:print('ERR',str(e)[:500]))
    pathlib.Path('/tmp/prev.html').write_text(f'<body style="margin:0"><canvas id=k width={w} height={h}></canvas><script>{src}</script><script>const c=document.getElementById("k").getContext("2d");c.fillStyle="#2f8f96";c.fillRect(0,0,{w},{h});{js}</script>')
    pg.goto('file:///tmp/prev.html'); pg.screenshot(path=out); b.close()

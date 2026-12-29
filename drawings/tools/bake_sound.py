"""Renders every sound effect to WAV and every tune to a seamless OGG loop."""
import base64, pathlib, subprocess, wave
import numpy as np
from playwright.sync_api import sync_playwright
root = pathlib.Path(__file__).resolve().parents[1]
out = root/'godot'/'sound' if (root/'godot').exists() else root.parent/'sound'; out.mkdir(parents=True, exist_ok=True)
src = '\n'.join((root/'src'/f).read_text() for f in ['01-core.js','02-data.js','20-save.js','21-audio.js'])
(root/'tools'/'_snd.html').write_text('<!DOCTYPE html><html><body><script>'+src+'''
async function renderFx(name, a, dur, sr){ const x=new OfflineAudioContext(1, Math.ceil(sr*dur), sr); Object.defineProperty(x,'state',{value:'running'});
  const n=x.createBuffer(1,sr,sr), d=n.getChannelData(0); const r=makeRng(7); for(let i=0;i<d.length;i++) d[i]=r()*2-1;
  Sound.ctx=x; Sound.hiss=n; Sound.fx=x.createGain(); Sound.fx.gain.value=.5; Sound.fx.connect(x.destination); Sound.band=x.createGain(); Sound.band.connect(x.destination); Sound.last={}; Sound.taps=0;
  Sound.play(name,a); const b=await x.startRendering(); return pack(b.getChannelData(0)); }
async function renderSong(id, sr){ const s=SONGS[id], bars=s.tune.length*2, len=60/s.bpm/4, T=len*16*bars, x=new OfflineAudioContext(1, Math.ceil(sr*(T*2+.5)), sr);
  const n=x.createBuffer(1,sr,sr), d=n.getChannelData(0); const r=makeRng(5); for(let i=0;i<d.length;i++) d[i]=r()*2-1;
  Sound.ctx=x; Sound.hiss=n; Sound.rush=0; Sound.band=x.createGain(); Sound.band.gain.value=.34; Sound.band.connect(x.destination); Sound.fx=Sound.band; Sound.last={};
  for(let st=0; st<bars*16*2; st++) Sound.beat(s, st%(bars*16), .02+st*len+(st%2?len*s.swing:0), len);
  const b=await x.startRendering(), all=b.getChannelData(0), a=Math.round((.02+T)*sr), e=a+Math.round(T*sr); return pack(all.slice(a,e)); }
function pack(f){ const u=new Uint8Array(f.buffer.slice(f.byteOffset,f.byteOffset+f.byteLength)); let s=''; for(let i=0;i<u.length;i+=32768) s+=String.fromCharCode.apply(null,u.subarray(i,i+32768)); return btoa(s); }
window.R={renderFx,renderSong,songs:Object.keys(SONGS)};</script></body></html>''')
NEW = {'spring','clink','crash','gulp','burp','whoosh','bubble','rockfall','splash'}
FX = {'spring':(0,.5),'clink':(0,.25),'crash':(0,.45),'gulp':(0,.35),'burp':(0,.45),'whoosh':(0,.35),'bubble':(0,.45),'rockfall':(0,.95),'splash':(0,.5),'tap':(260,.2),'jump':(0,.35),'jump2':(0,.35),'slam':(0,.3),'land':(0,.2),'thud':(0,.5),'bite':(0,.25),'bosscatch':(0,1.6),'hurt':(0,.25),'escape':(0,.8),'lost':(0,2),'won':(0,1.3),'bonk':(0,.45),'slip':(0,.7),'goo':(0,.45),'smash':(0,.35),'treat':(0,.3),'catnip':(0,.6),'milk':(0,.7),'charged':(0,.4),'notoy':(0,.3),
 'yarn':(0,.4),'fish':(0,.6),'hairball':(0,.5),'laser':(0,.5),'bait':(0,.45),'cone':(0,.7),'cuke':(0,.6),'zap':(0,.5),'tangle':(0,.4),'splat':(0,.35),'spawn':(0,.35),'trip':(0,.35),'sprint':(0,.3),'drop':(0,.25),'snaptrap':(0,.2),'stomp':(0,.45),'hop':(0,.3),'dive':(0,.4),'rise':(0,.4),'pop':(0,.25),'throw':(0,.3),'vanish':(0,.45),'fade':(0,.55),'roll':(0,.8),'summon':(0,.7),
 'rocket':(0,.65),'beam':(0,.65),'hover':(0,.85),'break':(0,1),'groundhit':(0,.2),'zoomies':(0,.75),'puff':(0,.25),'boss':(0,1.3),'go':(0,.45),'click':(0,.15),'buy':(0,.4),'nope':(0,.25),'wear':(0,.25),'count':(0,.12),'purr':(0,.5),'meow':(0,.65),'grump':(0,.6),'snack':(0,.45)}
def f32(b): return np.frombuffer(base64.b64decode(b), dtype='<f4').copy()
def save(path, a, sr):
    with wave.open(str(path),'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.clip(a,-1,1)*32767).astype('<i2').tobytes())
with sync_playwright() as p:
    b=p.chromium.launch(); pg=b.new_page(); errs=[]; pg.on('pageerror',lambda e:errs.append(str(e)[:300])); pg.goto('file://'+str(root/'tools'/'_snd.html')); sr=32000; jobs=[(n,n,a,d) for n,(a,d) in FX.items()]+[(f'catch{i}','catch',i,.65) for i in range(1,9)]+[(f'star{i}','star',i,.6) for i in (1,2,3)]
    loud={}
    for fn,n,a,d in jobs:
        x=f32(pg.evaluate('([n,a,d,sr])=>R.renderFx(n,a,d,sr)',[n,a,d,sr])); loud[fn]=(x,float(np.abs(x).max()))
    top=max(v for _,v in loud.values()); g=.97/top; quiet=[]; size=0
    for fn,(x,pk) in loud.items():
        if pk<.004: quiet.append(fn)
        x=x*g; idx=np.nonzero(np.abs(x)>.0012)[0]; end=min(len(x),(idx[-1]+400) if len(idx) else 200); x=x[:end]; k=min(160,len(x)); x[-k:]*=np.linspace(1,0,k); save(out/(fn+'.wav'),x,sr); size+=(out/(fn+'.wav')).stat().st_size
    print(len(loud),'effects',size//1024,'KB  loudest',round(top,2),'silent:',quiet)
    for id in pg.evaluate('R.songs'):
        x=f32(pg.evaluate('([i,sr])=>R.renderSong(i,sr)',[id,44100])); x=x/max(.01,np.abs(x).max())*.8; tmp=root/'tools'/f'_{id}.wav'; save(tmp,x,44100); o=out/f'song_{id}.ogg'
        subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-i',str(tmp),'-c:a','libvorbis','-q:a','2',str(o)],check=True); tmp.unlink(); jump=abs(float(x[0]-x[-1])); print(id, round(len(x)/44100,1),'s', o.stat().st_size//1024,'KB  seam jump',round(jump,3),'rms',round(float(np.sqrt((x**2).mean())),3))
    print(errs[:4]); b.close()

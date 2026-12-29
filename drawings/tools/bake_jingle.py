"""The three seconds of sound that go with Shadrack's intro. Times match game/intro.gd."""
import base64, pathlib, wave
import numpy as np
from playwright.sync_api import sync_playwright
root=pathlib.Path(__file__).resolve().parents[1]; page=(root/'tools'/'_snd.html').read_text()
JS='''
async function jingle(sr){ const x=new OfflineAudioContext(1, Math.ceil(sr*3.9), sr); const n=x.createBuffer(1,sr,sr), d=n.getChannelData(0), r=makeRng(11); for(let i=0;i<d.length;i++) d[i]=r()*2-1;
  const S=Sound, comp=x.createDynamicsCompressor(); comp.threshold.value=-12; comp.ratio.value=4; comp.connect(x.destination);
  S.ctx=x; S.hiss=n; S.fx=x.createGain(); S.fx.gain.value=.7; S.fx.connect(comp); S.band=S.fx; S.last={};
  const bass=(f,w,l=.34,v=.62)=>{ S.tone(f,l,{type:'triangle',vol:v,cut:620,wait:w,rise:.006}); S.tone(f*2,l*.5,{type:'sine',vol:v*.28,wait:w}); S.noise(.03,{f:900,vol:.08,wait:w}); };
  const snap=(w,v=.5)=>{ S.noise(.045,{f:2300,q:3,vol:v,wait:w}); S.noise(.09,{f:1500,q:1.4,vol:v*.4,wait:w+.012}); S.tone(1900,.03,{type:'triangle',vol:v*.22,wait:w}); };
  const stab=(fs,w,l,v,cut=2600)=>fs.forEach((f,i)=>{ S.tone(f,l,{type:'sawtooth',vol:v,cut,cutTo:500,wait:w+i*.008,rise:.01}); S.tone(f*1.004,l,{type:'square',vol:v*.35,cut:cut*.7,cutTo:400,wait:w+i*.008,rise:.01}); });
  /* two eyes in the dark: a bass on tiptoe, with fingers snapping */
  bass(110,.25); snap(.44,.26); bass(130.8,.52); snap(.70,.26); bass(146.8,.76); bass(155.6,.95,.2);
  /* lights */
  snap(1.13,.95); S.noise(.5,{pass:'highpass',f:5200,vol:.16,wait:1.15}); bass(164.8,1.15,.5,.8); bass(82.4,1.15,.6,.7); stab([329.6,392,493.9,587.3],1.15,.42,.085);
  /* shades land, then slide down his nose */
  S.tone(900,.12,{type:'triangle',to:300,vol:.2,wait:1.42}); S.noise(.05,{f:3000,vol:.18,wait:1.46}); S.noise(.24,{f:3600,to:700,q:2.4,vol:.16,wait:1.80,rise:.03}); S.tone(620,.24,{type:'sine',to:250,vol:.12,wait:1.80});
  /* eight letters */
  for(let i=0;i<8;i++){ S.noise(.04,{f:700+i*110,q:1.6,vol:.34,wait:1.50+i*.045}); S.tone(98+i*7,.08,{type:'triangle',vol:.34,wait:1.50+i*.045}); }
  /* tail, GAMES, and a gleam */
  S.noise(.36,{f:420,to:2600,q:1.2,vol:.2,wait:1.92,rise:.12}); bass(110,1.98,.2); bass(123.5,2.12,.16);
  snap(2.27,.5); bass(82.4,2.28,.75,.8); stab([246.9,329.6,415.3,493.9,587.3],2.28,.8,.075,2200); S.noise(.5,{pass:'highpass',f:6000,vol:.09,wait:2.28});
  for(const [f,v] of [[2637,.13],[3951,.075],[5274,.04]]) S.tone(f,1.05,{type:'sine',vol:v,wait:2.62,rise:.002}); S.tone(1318.5,.7,{type:'triangle',vol:.05,wait:2.62});
  const b=await x.startRendering(); return pack(b.getChannelData(0)); }
'''
(root/'tools'/'_jingle.html').write_text(page.replace('window.R={',JS+'window.R={jingle,'))
with sync_playwright() as p:
    b=p.chromium.launch(); pg=b.new_page(); pg.on('pageerror',lambda e:print('ERR',str(e)[:300])); pg.goto('file://'+str(root/'tools'/'_jingle.html')); sr=32000
    x=np.frombuffer(base64.b64decode(pg.evaluate('sr=>R.jingle(sr)',sr)),dtype='<f4').copy(); b.close()
pk=float(np.abs(x).max()); x=x/pk*.9; end=np.nonzero(np.abs(x)>.0012)[0][-1]+800; x=x[:end]; x[-800:]*=np.linspace(1,0,min(800,len(x)))
with wave.open(str(root/'godot'/'sound'/'shadrack.wav'),'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((np.clip(x,-1,1)*32767).astype('<i2').tobytes())
print('peak',round(pk,2),'length %.2f s'%(len(x)/sr)); e=[float(np.sqrt((x[int(i*sr*.1):int((i+1)*sr*.1)]**2).mean())) for i in range(int(len(x)/sr*10))]; print(' '.join('%.2f'%v for v in e))

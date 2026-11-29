import numpy as np, sys
from scipy.io import wavfile
from scipy.signal import stft, correlate
def rd(p):
    sr,x=wavfile.read(p); x=x.astype(np.float64)
    if x.dtype!=np.float64 or np.abs(x).max()>2: x=x/32768
    if x.ndim>1: x=x.mean(1)
    return x
ref=rd("clean_ref.wav")
def align(x,ref,maxlag=4800):
    n=min(len(x),len(ref)); a=ref[:n]; b=x[:n]
    # corrélation sur une version décimée
    d=6; c=correlate(b[::d],a[::d],mode="full",method="fft"); lags=np.arange(-len(a[::d])+1,len(b[::d]))
    sel=np.abs(lags*d)<=maxlag; l=lags[sel][np.argmax(c[sel])]*d
    if l>0: y=np.concatenate([x[l:],np.zeros(l)])
    elif l<0: y=np.concatenate([np.zeros(-l),x])
    else: y=x
    y=y[:len(ref)]
    if len(y)<len(ref): y=np.pad(y,(0,len(ref)-len(y)))
    return y,l
act=np.zeros(len(ref),bool)
# parole = trames où la référence est au-dessus d'un seuil, légèrement élargies
w=480; e=np.array([np.sqrt((ref[i:i+w]**2).mean()) for i in range(0,len(ref)-w,w)])
mask=np.repeat(e>0.01,w); act[:len(mask)]=mask
def sisdr(est,ref):
    est=est-est.mean(); ref=ref-ref.mean(); a=(est@ref)/(ref@ref+1e-12); t=a*ref; n=est-t
    return 10*np.log10((t@t+1e-12)/(n@n+1e-12))
def lsd(est,ref):
    f,t,E=stft(est,48000,nperseg=1024,noverlap=768); _,_,R=stft(ref,48000,nperseg=1024,noverlap=768)
    fm=(f>80)&(f<8000); frames=np.abs(R[fm]).sum(0)>np.percentile(np.abs(R[fm]).sum(0),60)
    le=20*np.log10(np.abs(E[fm][:,frames])+1e-6); lr=20*np.log10(np.abs(R[fm][:,frames])+1e-6)
    return float(np.sqrt(((le-lr)**2).mean()))
def resid(est):                       # niveau dans les silences de la parole, par rapport au niveau de la parole (dB)
    sp=np.sqrt((est[act]**2).mean()); si=np.sqrt((est[~act]**2).mean()); return 20*np.log10(si/sp+1e-9)
rows=[]
for snr in (0,6):
    mix=rd("mix_snr%d.wav"%snr)
    out={"mélange brut":mix}
    for nm,f in (("Apple seul","apple"),("Apple + DeepFilterNet (actuel)","both"),("DeepFilterNet seul","dfn")):
        out[nm]=rd("%s_snr%d.wav"%(f,snr))
    ap=align(out["Apple seul"],ref)[0]; mx=align(mix,ref)[0]
    for a in (0.8,0.6):
        out["Apple %d %% + original %d %%"%(a*100,100-a*100)]=a*ap+(1-a)*mx
    print("\n== musique à %d dB sous la voix"%(-snr if snr else 0) if snr else "\n== musique au même niveau que la voix (0 dB)")
    for nm,x in out.items():
        y,l=align(x,ref)
        print("%-34s SI-SDR %6.1f dB | distorsion spectrale %5.1f dB | bruit dans les silences %6.1f dB"%(nm,sisdr(y[act],ref[act]),lsd(y,ref),resid(y)))

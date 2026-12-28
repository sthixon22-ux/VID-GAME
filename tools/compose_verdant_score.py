#!/usr/bin/env python3
"""Original instrumental score for Verdant Oath, rendered offline.

All melodies, voicings, rhythms and synthetic instrument waveforms are authored
here. No samples, recordings, soundtrack fragments or paid services are used.
Requires only NumPy, SciPy and FFmpeg (libvorbis). The shipped Ogg files are the
finished game assets; you don't need these dependencies to play the game.
"""
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path
import argparse
import math
import re
import subprocess
import wave
import tempfile
import numpy as np
from scipy.signal import butter, sosfilt

RATE = 24000
DEST = Path(__file__).resolve().parents[1] / "assets" / "audio" / "score"
PC = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
def midi(s):
    m = re.fullmatch(r"([A-G])([b#]?)(-?\d+)", s)
    l, acc, o = m.groups()
    return 12*(int(o)+1) + PC[l] + (1 if acc=="#" else -1 if acc=="b" else 0)

# Chords explicitly voiced; each family has proper thirds, sevenths or
# suspensions instead of the old root/fifth/octave triad loop.
CHORDS = {}
def define(name, notes):
    CHORDS[name] = [midi(x) for x in notes.split()]
for name, notes in {
 "D":"D2 A2 D3 F#3 A3 E4","G":"G2 D3 G3 B3 D4 A4",
 "A":"A2 E3 A3 C#4 E4 B4","As":"A2 E3 A3 D4 E4 B4",
 "Bm":"B2 F#3 B3 D4 F#4 A4","Em":"E2 B2 E3 G3 B3 D4",
 "F#m":"F#2 C#3 F#3 A3 C#4 E4","C":"C2 G2 E3 G3 C4 D4",
 "Gm":"G2 D3 G3 Bb3 D4 F4","Cm":"C2 G2 Eb3 G3 C4 Bb4",
 "Eb":"Eb2 Bb2 G3 Bb3 Eb4 F4","Bb":"Bb2 F3 Bb3 D4 F4 G4",
 "Fs":"F2 C3 Bb3 C4 F4 G4","F":"F2 C3 F3 A3 C4 G4",
 "Dm":"D2 A2 D3 F3 A3 C4","Am":"A2 E3 A3 C4 E4 G4",
 "E":"E2 B2 E3 G#3 B3 D4","D7":"D2 A2 D3 F#3 C4 E4",
 "Ab":"Ab2 Eb3 Ab3 C4 Eb4 Bb4","Db":"Db2 Ab2 F3 Ab3 Db4 Eb4",
 "G7":"G2 D3 G3 B3 F4 A4","B7":"B2 F#3 A3 B3 D#4",
 "F#":"F#2 C#3 F#3 A#3 C#4 E4","Bbm":"Bb2 F3 Bb3 Db4 F4 Ab4",
 "Dbs":"Db2 Ab2 F3 Ab3 Eb4","A7":"A2 E3 A3 C#4 G4 B4",
 "C7":"C2 G2 C3 E3 Bb3 D4",
}.items(): define(name,notes)

@dataclass
class Cue:
    key:str; name:str; tempo:int; meter:float; harmony:str; phrases:list
    style:str

# Each phrase line is an independently authored melodic bar, expressed as
# pitch:beats. R is a breath. Repetition within the longer phrase is deliberate;
# melodic answers and shifts of register keep the looping music from fatiguing.
CUES = [
 Cue("title","The Unbroken Promise",94,3,
     "D Bm G D Em Bm G As D A F#m Bm Em G D A D Bm G D Em Bm G A",
     [
      "F#4:.5 A4:.5 E5:1 D5:1","C#5:.5 B4:1.5 F#4:1","G4:.5 B4:.5 A4:.5 G4:.5 E4:1","F#4:2 R:1",
      "E4:.5 F#4:.5 G4:1 B4:1","D5:1 C#5:.5 B4:.5 A4:1","B4:1 A4:.5 G4:.5 E4:1","D4:.5 E4:.5 A4:2",
      "D5:1 F#5:.5 E5:.5 C#5:1","B4:.5 C#5:.5 E5:2","F#5:.5 E5:.5 C#5:1 A4:1","B4:2 R:1",
      "G4:1 B4:.5 D5:.5 E5:1","D5:1.5 B4:.5 A4:1","F#4:.5 A4:.5 D5:2","C#5:1 B4:.5 A4:.5 E4:1",
      "F#4:.5 A4:.5 E5:1 D5:1","F#5:1 E5:.5 C#5:.5 B4:1","D5:1 E5:.5 D5:.5 B4:1","A4:2 R:1",
      "E4:.5 G4:.5 B4:1 D5:1","C#5:.5 D5:.5 F#5:1 E5:1","B4:.5 A4:.5 G4:1 E4:1","A4:1 E4:1 R:1",
     ],"title"),
 Cue("town","Honeylight Market",112,3,
     "G C G D Em C Am D G Bm C G Em Am D G G C Em Bm C Am D G",
     [
      "B4:.5 D5:.5 G5:.5 F#5:.5 D5:1","E5:.5 D5:.5 C5:1 G4:1","A4:.5 B4:.5 D5:.5 B4:.5 G4:1","A4:1.5 F#4:.5 A4:1",
      "B4:1 E5:.5 D5:.5 B4:1","C5:.5 E5:.5 G5:1 E5:1","D5:.5 C5:.5 A4:1 E4:.5 G4:.5","F#4:1 A4:1 R:1",
      "D5:.5 B4:.5 G4:.5 A4:.5 B4:1","F#5:1 D5:.5 B4:.5 A4:1","E5:1 G5:.5 E5:.5 C5:1","B4:1 D5:1 G5:1",
      "G5:.5 F#5:.5 E5:1 B4:1","C5:.5 B4:.5 A4:1 E5:1","D5:.5 E5:.5 C5:.5 A4:.5 F#4:1","G4:2 R:1",
      "B4:.5 D5:.5 G5:.5 F#5:.5 D5:1","E5:.5 G5:.5 E5:.5 D5:.5 C5:1","B4:.5 G4:.5 E4:1 G4:1","B4:1.5 C#5:.5 D5:1",
      "E5:.5 G5:.5 A5:1 G5:1","E5:.5 D5:.5 C5:1 A4:1","D5:1 C5:.5 A4:.5 F#4:1","G4:1 D5:1 R:1",
     ],"town"),
 Cue("woodland","Leaf-Lit Trails",98,4,
     "D G F#m Bm Em G D As Bm G D A Em G As D",
     [
       "A4:1 F#4:.5 E4:.5 D4:1 F#4:1","G4:.5 B4:.5 A4:1 D5:1 B4:1","A4:1.5 G#4:.5 F#4:1 C#5:1","B4:2 D5:1 A4:1",
       "G4:1 B4:.5 D5:.5 E5:1.5 B4:.5","A4:.5 G4:.5 B4:1 D5:1.5 G4:.5","F#4:.5 A4:.5 B4:.5 A4:.5 D5:2","C#5:1 E5:1 B4:1 R:1",
       "F#5:1 E5:.5 D5:.5 B4:1 D5:1","G5:1 F#5:1 E5:.5 D5:.5 B4:1","A4:1.5 F#4:.5 E4:1 D4:1","E4:.5 A4:.5 C#5:1 B4:1 A4:1",
       "G4:1 E5:1 D5:.5 B4:.5 G4:1","B4:.5 A4:.5 G4:1 E4:1 F#4:1","A4:1 E5:1 C#5:1 B4:1","F#4:1 E4:1 D4:1 R:1"
     ],"forest"),
 Cue("river","Reeds in the Current",90,4,
     "Gm Eb Bb F Gm Cm Eb D7 Gm Bb Cm Eb F Eb D7 Gm",
     [
       "D5:1.5 Bb4:.5 G4:1 A4:1","Bb4:1 G4:1 F4:.5 G4:.5 C5:1","D5:1 C5:.5 Bb4:.5 F4:1 G4:1","A4:2 F4:1 R:1",
       "G4:.5 Bb4:.5 D5:1 C5:.5 Bb4:.5 A4:1","G4:1 Eb5:1 D5:1 C5:1","Bb4:.5 G4:.5 Eb4:1 G4:1 Bb4:1","A4:2 F#4:1 R:1",
       "Bb4:.5 D5:.5 G5:1 F5:1 D5:1","F5:1 D5:.5 C5:.5 Bb4:1 D5:1","Eb5:1 G5:1.5 F5:.5 Eb5:1","Bb4:.5 C5:.5 D5:1 G4:2",
       "A4:1 C5:1 F5:1 C5:1","G5:.5 F5:.5 Eb5:1 D5:1 Bb4:1","A4:1 D5:1 F#5:1 A4:1","G4:2 D5:1 R:1",
     ],"river"),
 Cue("sanctuary","Stone Remembers",78,4,
     "Dm Bb Gm Am Dm F Eb Dm Gm Bb F C Gm Eb A7 Dm",
     [
       "A4:2 F4:1 E4:1","D4:1 F4:.5 G4:.5 Bb4:2","A4:1 G4:1 D5:2","E5:1 C5:1 B4:1 R:1",
       "A4:.5 C5:.5 D5:2 A4:1","C5:1 F5:1 E5:1 C5:1","G4:1 Bb4:1 Ab4:1 Eb4:1","F4:2 A4:1 R:1",
       "D5:1 G5:2 F5:1","Eb5:1 D5:.5 C5:.5 Bb4:2","C5:1 A4:1 F4:2","G4:1 C5:1 E5:1 G5:1",
       "F5:1 D5:1 Bb4:1 G4:1","Bb4:2 G4:1 Eb4:1","E4:1 G4:1 C#5:1 E5:1","D5:2 A4:1 R:1",
     ],"dungeon"),
 Cue("desert","The Amber Horizon",102,4,
     "Dm Eb Dm A7 Dm Gm Eb A7 Bb Eb Dm A7 Gm Eb A7 Dm",
     [
       "A4:.75 Bb4:.25 A4:1 F4:.5 Eb4:.5 D4:1","G4:.5 F4:.5 Eb4:1 Bb4:1 G4:1","F4:1 A4:.5 D5:.5 C5:1 A4:1","Bb4:.5 A4:.5 G4:1 C#5:1 R:1",
       "D5:.5 Eb5:.5 D5:1 A4:1 F4:1","G4:.5 Bb4:.5 D5:1 Eb5:.5 D5:.5 Bb4:1","G4:1 F4:.5 G4:.5 Bb4:1 Eb5:1","E5:.5 D5:.5 C#5:1 Bb4:1 A4:1",
       "F5:1 D5:.5 C5:.5 Bb4:1 D5:1","Eb5:.5 G5:.5 F5:1 Eb5:1 Bb4:1","D5:1 A4:.5 Bb4:.5 D5:1 F5:1","E5:1 C#5:1 Bb4:.5 A4:.5 G4:1",
       "D5:1 Bb4:1 G4:1 A4:1","Bb4:.5 A4:.5 G4:1 Eb4:1 G4:1","E4:.5 A4:.5 C#5:1 D5:.5 C#5:.5 A4:1","D5:2 D4:1 R:1",
     ],"desert"),
 Cue("highland","Over the Silver Ridge",92,4,
     "D Bm G A D F#m G A Bm D Em G Bm G A D",
     [
       "D5:1 A4:.5 B4:.5 F#5:1 E5:1","D5:1 B4:1 F#4:.5 A4:.5 B4:1","G4:1 B4:1 D5:1 E5:1","C#5:2 A4:1 R:1",
       "F#5:.5 A5:.5 F#5:1 D5:1 A4:1","C#5:1 A4:1 F#4:.5 E4:.5 F#4:1","G4:.5 A4:.5 B4:1 D5:1 G5:1","E5:1.5 C#5:.5 A4:1 R:1",
       "F#5:1 B5:1 A5:.5 F#5:.5 D5:1","A5:1 F#5:1 E5:1 D5:1","G5:1 E5:1 B4:1 D5:1","B4:.5 D5:.5 F#5:1 G5:2",
       "F#5:1 D5:1 B4:1 A4:1","B4:.5 A4:.5 G4:1 D5:1 B4:1","A4:1 E5:1 C#5:1 B4:.5 A4:.5","D5:2 F#4:1 R:1",
     ],"highland"),
 Cue("shadow","Ashes of Memory",82,4,
     "Cm Ab Eb G7 Cm Fm Ab G7 Cm Eb Bb Ab Cm Ab G7 Cm",
     [
       "G4:1 Eb4:.5 D4:.5 C4:2","C4:1 Eb4:1 Ab4:1 G4:1","G4:1 Bb4:.5 D5:.5 Eb5:1 Bb4:1","B4:2 G4:1 R:1",
       "C5:.5 G4:.5 Eb4:1 F4:1 G4:1","Ab4:1 C5:1 Eb5:1 C5:1","Bb4:.5 Ab4:.5 Eb4:1 G4:1 Ab4:1","B4:1 D5:1 G4:1 R:1",
       "Eb5:1 G5:2 D5:1","Bb4:1 Eb5:1 G5:1 F5:1","D5:1 F5:1 C5:.5 Bb4:.5 D5:1","Eb5:1 C5:1 Ab4:1 G4:1",
       "G4:1 C5:1 Eb5:.5 D5:.5 C5:1","Ab4:1 Eb5:1 D5:1 C5:1","B4:1 G4:1 D5:1 B4:1","C5:2 G4:1 R:1",
     ],"shadow"),
 Cue("battle","Blade and Bough",132,4,
     "Am F C G Am Dm F E Am C F G Dm Am E Am Am F Dm E F G E Am",
     [
       "A4:.5 C5:.5 E5:1 D5:.5 C5:.5 B4:1","A4:.5 F4:.5 A4:.5 C5:.5 F5:1 E5:1","G5:1 E5:.5 D5:.5 C5:1 E5:1","D5:.5 G5:.5 F5:.5 D5:.5 B4:1 G4:1",
       "A4:.5 C5:.5 E5:1 F5:.5 E5:.5 C5:1","D5:1 F5:.5 A5:.5 G5:1 F5:1","E5:.5 F5:.5 A5:1 G5:1 F5:1","E5:1 G#5:.5 F5:.5 E5:1 B4:1",
       "C5:.5 E5:.5 A5:2 G5:1","E5:1 G5:.5 C6:.5 B5:1 G5:1","A5:.5 G5:.5 F5:1 C5:1 E5:1","D5:.5 F5:.5 G5:1 B5:1 G5:1",
       "F5:1 D5:.5 E5:.5 F5:.5 A5:.5 G5:1","E5:.5 C5:.5 A4:1 C5:.5 E5:.5 A5:1","G#5:1 F5:1 E5:.5 D5:.5 B4:1","A4:1 E5:1 A5:1 R:1",
       "A4:.5 C5:.5 E5:1 D5:.5 C5:.5 B4:1","A4:.5 G4:.5 F4:.5 A4:.5 C5:1 F5:1","D5:.5 F5:.5 A5:1 G5:.5 F5:.5 E5:1","G#5:1 B5:.5 A5:.5 G#5:1 E5:1",
       "A5:.5 F5:.5 C5:1 D5:.5 E5:.5 F5:1","G5:.5 B5:.5 D6:1 C6:.5 B5:.5 G5:1","G#5:1 F5:.5 E5:.5 D5:1 B4:1","A4:2 E5:1 R:1",
     ],"battle"),
 Cue("boss","Weight of the Oath",120,4,
     "Dm Bb Eb A7 Dm Gm Bb A7 Cm Ab Eb G7 Cm Fm Ab G7 Dm Bb Gm A7 Eb Gm A7 Dm",
     [
       "D4:1 A4:.5 C5:.5 D5:1 F5:1","Eb5:1 D5:1 Bb4:.5 A4:.5 F4:1","G4:1 Bb4:1 Eb5:1 F5:1","E5:1 C#5:.5 D5:.5 A4:1 R:1",
       "D5:.5 F5:.5 A5:1 G5:.5 F5:.5 D5:1","Bb4:1 D5:.5 G5:.5 F5:1 D5:1","F5:1 Bb5:1 A5:1 F5:1","E5:1 C#5:1 A4:1 E5:1",
       "G5:.5 Eb5:.5 C5:1 G4:1 Bb4:1","C5:1 Eb5:1 Ab5:1 G5:1","Bb5:.5 G5:.5 Eb5:1 D5:1 G5:1","F5:1 D5:1 B4:1 R:1",
       "G5:1 C6:1 Bb5:.5 G5:.5 Eb5:1","F5:.5 Ab5:.5 C6:1 Bb5:1 Ab5:1","Eb5:1 Ab5:1 G5:.5 F5:.5 Eb5:1","D5:1 B4:1 G4:1 B4:1",
       "D5:1 F5:1 A5:1 C6:1","Bb5:1 A5:.5 F5:.5 D5:1 F5:1","G5:1.5 F5:.5 D5:1 Bb4:1","E5:1 C#5:1 A4:.5 Bb4:.5 C#5:1",
       "Eb5:.5 G5:.5 Bb5:1 F5:1 G5:1","D5:1 G5:1 Bb5:1 A5:1","E5:.5 G5:.5 C#5:1 A4:1 E5:1","D5:2 A4:1 R:1",
     ],"boss"),
]
# F minor was omitted intentionally from the earlier shared palette.
define("Fm","F2 C3 F3 Ab3 C4 Eb4")

def filter_noise(rng, n, lo, hi):
    x = rng.normal(0, 1, n)
    filt = butter(2, (lo,hi), btype='bandpass', fs=RATE, output='sos')
    return sosfilt(filt,x)

def smooth_attack(t, sec):
    return .5-.5*np.cos(np.pi*np.clip(t/max(sec,.001), 0, 1))

# A small original virtual chamber ensemble. Realistic-ish attacks and evolving
# overtone spectra matter more than an endlessly repeated raw oscillator.
@lru_cache(maxsize=384)
def voice(inst, pitch, n):
    d=n/RATE
    release={"flute":.12,"reed":.14,"strings":.34,"horn":.24,"harp":.72,
             "lute":.30,"bass":.14,"bell":1.08,"frame":.31,"brush":.12,
             "timpani":.48,"cymbal":.72,"pizz":.34}[inst]
    length=n+int(release*RATE)
    t=np.arange(length,dtype=np.float64)/RATE
    f=440*2**((pitch-69)/12)
    rng=np.random.default_rng(pitch*71+n+sum(map(ord,inst))*31)
    if inst in ("frame","brush","timpani","cymbal"):
        if inst=="brush":
            y=filter_noise(rng,length,1300,9500)*np.exp(-t*18)
            y*=smooth_attack(t,.004); y*=.80
        elif inst=="cymbal":
            y=filter_noise(rng,length,3200,10500)*np.exp(-t*4.5)*smooth_attack(t,.006)*.7
        else:
            p=(75 if inst=="frame" else 66*2**((pitch-36)/12))
            phi=2*np.pi*(p*t+33*(1-np.exp(-t*21))/21)
            y=(np.sin(phi)*np.exp(-t*(10 if inst=="frame" else 5.3))+
               .3*np.sin(phi*1.55+.7)*np.exp(-t*15)+
               .22*filter_noise(rng,length,200,4000)*np.exp(-t*22))*smooth_attack(t,.007)
    else:
        # Subtle breath and pitch/rate variance, not obvious electronic wobble.
        vibrato={"flute":.0020,"reed":.0016,"strings":.0026,"horn":.0017}.get(inst,0)
        phi=2*np.pi*f*t + (f*vibrato/5.2)*np.sin(2*np.pi*5.2*t)*np.minimum(t/.25,1)
        partial=lambda h,amp,decay=0,phase=0: amp*np.sin(h*phi+phase)*np.exp(-t*decay) if h*f < RATE*.46 else np.zeros_like(t)
        if inst=="flute":
            y=partial(1,1)+partial(2,.16)+partial(3,.075)+partial(4,.045)+partial(5,.018)
            y+=.055*filter_noise(rng,length,450,3700)
            y*=smooth_attack(t,.065)*(0.94+.06*np.sin(2*np.pi*3.1*t))
        elif inst=="reed":
            y=partial(1,1)+partial(2,.46)+partial(3,.27)+partial(4,.14)+partial(5,.065)+partial(7,.025)
            y+=.035*filter_noise(rng,length,500,4900)
            y*=smooth_attack(t,.043)
        elif inst=="strings":
            # Three lightly detuned bowed sources; high partials don't turn
            # into clipped saw buzz. Independent bow phases soften the ensemble.
            y=np.zeros_like(t)
            for voice_i,det in enumerate((-.0024,.0000,.0028)):
                vphi=phi+2*np.pi*f*det*t+voice_i*.87
                for h,a in enumerate((1,.42,.30,.19,.12,.075,.045,.025),1):
                    if h*f < RATE*.46:y+=np.sin(h*vphi+.13*h*voice_i)*a/3
            y*=smooth_attack(t,.16)*(0.95+.05*np.sin(2*np.pi*.43*t))
        elif inst=="horn":
            y=partial(1,1)+partial(2,.42)+partial(3,.26)+partial(4,.11)+partial(5,.06)+partial(6,.025)
            y*=smooth_attack(t,.085)*(0.91+.09*np.minimum(t/.3,1))
        elif inst in ("harp","lute","pizz","bass"):
            controls={"harp":([1,.42,.26,.12,.075,.055,.034],2.2,1.2),
                      "lute":([1,.58,.41,.24,.14,.10,.07,.035],4.1,1.9),
                      "pizz":([1,.35,.25,.12,.055],5.2,1.8),
                      "bass":([1,.42,.16,.07],2.1,.8)}
            weights,base,fall=controls[inst]
            y=np.zeros_like(t)
            for h,a in enumerate(weights,1):
                hphi=(h+0.00011*h*h)*phi
                if h*f < RATE*.46:y+=a*np.sin(hphi+0.23*h)*np.exp(-t*(base+fall*(h-1)))
            y*=smooth_attack(t,.008 if inst!="bass" else .014)
        elif inst=="bell":
            y=partial(1,1,2.1)+partial(2,.26,4.4)+partial(3.015,.21,5.1)+partial(4.19,.065,7.4)
            y*=smooth_attack(t,.006)
        end=np.clip((t-d)/release,0,1)
        y*=.5+.5*np.cos(np.pi*end)
    # Note-end zeroes; wrap-around mixing handles notes at the loop boundary.
    y[-1]=0
    return y.astype(np.float32)

class Render:
    def __init__(self,cue):
        self.cue=cue; self.beat=60/cue.tempo
        self.bars=cue.harmony.split()
        self.n=round(RATE*self.beat*cue.meter*len(self.bars))
        assert len(self.bars)==len(cue.phrases),(cue.key,len(self.bars),len(cue.phrases))
        self.x=np.zeros((self.n,2),np.float32)
        self.rng=np.random.default_rng(sum(map(ord,cue.key))*513)
    def note(self,inst,pitch,when,duration,volume,pan=0,human=.010):
        # Equal power panning, tiny intentional player/timing difference.
        when+=self.rng.uniform(-human,human)
        volume*=self.rng.uniform(.92,1.08)
        d=max(.02,duration*self.beat)
        note=voice(inst,int(pitch),round(d*RATE))
        offset=round(when*self.beat*RATE)%self.n
        mult=np.array([math.sqrt((1-pan)/2),math.sqrt((1+pan)/2)],np.float32)*volume
        first=min(len(note),self.n-offset)
        self.x[offset:offset+first]+=note[:first,None]*mult
        if first<len(note):
            self.x[:len(note)-first]+=note[first:,None]*mult
    def phrase(self,b,lead,vol,octave=0,pan=-.12):
        when=b*self.cue.meter
        total=0
        for token in self.cue.phrases[b].split():
            name,length=token.split(":");length=float(length)
            if name!="R":self.note(lead,midi(name)+octave,when,length*.91,vol,pan)
            when+=length;total+=length
        assert abs(total-self.cue.meter)<.001,(self.cue.key,b,total)
    def arrang(self,b,c):
        t=b*self.cue.meter; m=self.cue.meter; s=self.cue.style
        p=CHORDS[c]; root=p[0]; harmonies=p[2:]
        dynamics=(.90 if b%8==7 else 1.05 if b%8 in (4,5) else 1.0)
        # Independent voicings, timbre and rhythm profiles for different regions.
        if s in ("title","forest","highland"):
            lead=("flute" if s=="forest" else "horn" if s=="highland" else "flute")
            section_b=(b//8)%2==1
            if section_b and s=="title":lead="horn"
            if section_b and s=="forest":lead="reed"
            self.phrase(b,lead,.135*dynamics)
            if s=="highland" or section_b:
                self.phrase(b,"strings",.062*dynamics,-12,.26)
            for i,k in enumerate(harmonies[:3]):
                self.note("strings",k,t+.055*i,m*.91,.046 if s=="title" else .036,(-.63,-.17,.45)[i])
            self.note("bass",root,t,m*.78,.087,-.13)
            arp=[harmonies[0],harmonies[2],harmonies[1]+12,harmonies[-1],harmonies[2]+12,harmonies[1],harmonies[0]+12,harmonies[-1]]
            for i in range(int(m*2)):
                self.note("harp" if s!="forest" else "lute",arp[i],t+i*.5,.43,.055*(1 if i%2 else 1.14),.48)
            if b%4==3 or (section_b and b%2==0):
                self.note("bell",harmonies[-1]+12,t+m-1,.7,.026,-.48)
            if s=="highland":
                self.note("frame",36,t,.34,.09,-.28)
                self.note("brush",38,t+2.5,.2,.04,.34)
        elif s=="town":
            self.phrase(b,"flute" if b//8%2==0 else "reed",.14*dynamics)
            self.note("bass",root,t,.8,.097,-.15)
            for j in [1,2]:
                for i,k in enumerate(harmonies[:3]):
                    self.note("lute",k,t+j+i*.026,.68,.043,(.12,.4,.65)[i])
            self.note("pizz",p[1],t+1.95,.6,.055,-.6)
            if b%2==0:self.note("bell",harmonies[1]+12,t+2.5,.42,.028,.64)
            if b//8%2:
                for j in [0,.75,1.5,2.25]:
                    self.note("harp",harmonies[int(j*4)%len(harmonies)]+12,t+j,.48,.045,-.45)
            self.note("brush",38,t+1,.2,.032,-.6)
        elif s=="river":
            self.phrase(b,"reed" if b//8%2==0 else "flute",.137*dynamics)
            self.note("strings",harmonies[0],t,m*.91,.05,-.5)
            self.note("strings",harmonies[2],t+.2,m*.87,.038,.54)
            self.note("bass",root,t,m*.66,.083,-.2)
            for i,j in enumerate([0,.75,1.5,2.25,3]):
                self.note("harp",harmonies[(i+1)%len(harmonies)]+(12 if i==2 else 0),t+j,.57,.068,.5)
            self.note("bell",harmonies[-1]+12,t+3.5,.35,.018,-.56)
            if b%2==1:self.note("frame",38,t+2.75,.25,.047,-.25)
        elif s in ("dungeon","shadow"):
            self.phrase(b,"flute" if s=="dungeon" else "reed",.113*dynamics)
            for i,k in enumerate(harmonies[:3]):
                self.note("strings",k,t+.15*i,m*.83,.043,(-.6,.2,.56)[i])
            self.note("bass",root,t,m*.74,.07,-.14)
            for j,i in zip((.5,1.75,3),(0,2,1)):
                self.note("harp",harmonies[i]+12,t+j,.62,.056,.5)
            if b%2==0:self.note("bell",harmonies[-1]+12,t+2,.7,.026,-.5)
            if s=="shadow" and b%2==1:self.note("timpani",33,t+3,.6,.078,-.15)
            if b//8%2:
                self.phrase(b,"strings",.045,-12,.24)
        elif s=="desert":
            self.phrase(b,"reed",.15*dynamics)
            self.note("bass",root,t,1.45,.088,-.21)
            self.note("lute",p[1],t+2,.88,.064,-.5)
            for j,i in zip((0,.75,1.5,2.25,2.75,3.5),(1,0,2,1,0,2)):
                self.note("lute",harmonies[i]+(12 if i==2 else 0),t+j,.42,.066,.47)
            self.note("strings",harmonies[0],t,m*.89,.036,.48)
            self.note("strings",harmonies[2],t,m*.84,.033,-.44)
            for j,v in [(0,.1),(1.5,.06),(2.5,.1),(3.25,.06)]:
                self.note("frame",36,t+j,.27,v,-.3)
            self.note("brush",38,t+.75,.18,.04,.63)
            self.note("brush",38,t+3.75,.18,.04,.63)
        elif s in ("battle","boss"):
            boss=s=="boss"
            self.phrase(b,"horn" if boss or b//8%2==0 else "reed",.150*dynamics)
            self.phrase(b,"strings",.087*dynamics,-12,.33)
            if boss:
                for i,k in enumerate(harmonies[:3]):
                    self.note("strings",k,t+i*.04,m*.89,.042,(-.54,.16,.6)[i])
            pattern=[root,root,p[1],root,p[1],root,root+12,p[1]]
            for i,k in enumerate(pattern):
                self.note("bass",k,t+i*.5,.42,.092 if i%2==0 else .067,-.12)
                note=harmonies[(i+1)%len(harmonies)]
                self.note("pizz" if boss else "lute",note,t+i*.5,.40,.058,.44 if i%2==0 else -.49)
            for j in [0,2]:
                self.note("timpani" if boss else "frame",36,t+j,.36,.118,-.25)
                self.note("brush",38,t+j+1,.25,.073,.33)
            for j in [.5,1.5,2.5,3.5]:
                self.note("brush",42,t+j,.12,.024,.68)
            if b%4==3:
                self.note("timpani",38,t+3,.24,.09,-.2)
                self.note("timpani",41,t+3.5,.23,.10,-.1)
            if b%8==0:self.note("cymbal",46,t,.6,.055,.44)
            if b%8==7:self.note("cymbal",46,t+3.75,.6,.042,-.44)
        else:raise ValueError(s)
    def finish(self):
        for b,c in enumerate(self.bars):self.arrang(b,c)
        # Early stereo reflections, diffuse late echoes. Circular convolution
        # means the room tail at the end is already present at loop start.
        dry=self.x
        wet=dry.copy()
        for sec,gain,swap in [(.031,.11,False),(.053,.14,True),(.089,.078,False),(.137,.072,True),(.211,.047,False),(.307,.033,True),(.431,.020,False)]:
            wet+=np.roll(dry[:,::-1] if swap else dry,round(sec*RATE),axis=0)*gain
        # gentle high-pass and low-pass with circular extension (ordinary
        # filtering would create an audible fresh filter start at every loop).
        ext=np.concatenate([wet[-RATE:],wet,wet[:RATE]],axis=0)
        ext=sosfilt(butter(2,[32,11000],btype='bandpass',fs=RATE,output='sos'),ext,axis=0)
        wet=ext[RATE:RATE+self.n]
        rms=np.sqrt(np.mean(wet**2))
        wet*=.145/max(rms,1e-9)
        # Very light soft limiting for dense orchestral hits; rate preserved.
        wet=.88*np.tanh(wet/.88)
        if np.max(abs(wet))>.89:raise RuntimeError("peak overflow")
        return wet

def write(cue,out,keep_wav=False):
    y=Render(cue).finish()
    out.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        p=Path(tmp)/"track.wav"
        with wave.open(str(p),"wb") as f:
            f.setnchannels(2); f.setsampwidth(2);f.setframerate(RATE)
            f.writeframes((y*32767).astype("<i2").tobytes())
        subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-y","-i",str(p),"-map_metadata","-1",
                        "-metadata","title="+cue.name,"-c:a","libvorbis","-q:a","1.0",
                        str(out/(cue.key+".ogg"))],check=True)
        if keep_wav:(out/(cue.key+".wav")).write_bytes(p.read_bytes())
    print(f"{cue.key:10} {len(y)/RATE:6.2f}s peak {20*np.log10(np.max(abs(y))):5.1f} dBFS RMS {20*np.log10(np.sqrt(np.mean(y*y))):5.1f} dBFS {cue.name}",flush=True)

if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--only",nargs="*",choices=[c.key for c in CUES])
    parser.add_argument("--out",type=Path,default=DEST)
    parser.add_argument("--keep-wav",action="store_true")
    args=parser.parse_args()
    for cue in CUES:
        if not args.only or cue.key in args.only:
            write(cue,args.out,args.keep_wav)
            voice.cache_clear()

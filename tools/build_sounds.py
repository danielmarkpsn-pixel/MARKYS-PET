#!/usr/bin/env python3
"""Bake Encantics sounds from CC0 recordings. Sources in /tmp/enc-som/{x,fs}.
Every output is a processed real recording (trim/pitch/EQ/layer/normalize);
no sine/beep synthesis. See docs/SONS-FONTES-E-LICENCAS.md for provenance."""
import subprocess, os, math, wave
import numpy as np
from scipy import signal

SRC = os.environ.get("ENCANTICS_SOUND_SRC", "/tmp/enc-som")
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
C1 = f"{SRC}/x/80-CC0-creature-SFX_0"
C2 = f"{SRC}/x/80-CC0-creature-sfx-2"
RPG = f"{SRC}/x/80-CC0-RPG-SFX_0"
S100 = f"{SRC}/x/100-CC0-SFX_0"
S100B = f"{SRC}/x/sfx_100_v2"
WM = f"{SRC}/x/100-CC0-wood-metal-SFX"
WAT = f"{SRC}/x/water-splash-slime-sfx"
BRK = f"{SRC}/x/sfx_breaking_and_falling"
CRU = f"{SRC}/x/crunch_-_tito"
COIN = f"{SRC}/x/coins_-_starninjas"
SWI = f"{SRC}/x/swishes/swishes"
LOOP = f"{SRC}/x/sfx_loops"
WING = f"{SRC}/x/wings_flap_large"
FS = f"{SRC}/fs"

def load(path, sr):
    p = subprocess.run(['ffmpeg','-v','error','-i',path,'-ac','1','-ar',str(sr),'-f','f32le','-'],
                       capture_output=True)
    x = np.frombuffer(p.stdout, dtype=np.float32).astype(np.float64)
    assert len(x) > 100, path
    return x

def filt(x, sr, hp=None, lp=None):
    if hp:
        sos = signal.butter(2, hp, 'highpass', fs=sr, output='sos')
        x = signal.sosfilt(sos, x)
    if lp:
        sos = signal.butter(2, lp, 'lowpass', fs=sr, output='sos')
        x = signal.sosfilt(sos, x)
    return x

def trim_active(x, sr, thr_ratio=0.06, pad=0.015):
    peak = np.max(np.abs(x))
    idx = np.where(np.abs(x) > peak * thr_ratio)[0]
    if len(idx) == 0:
        return x
    a = max(0, idx[0] - int(pad * sr)); b = min(len(x), idx[-1] + int(pad * 2 * sr))
    return x[a:b]

def pitch(x, ratio):
    if abs(ratio - 1.0) < 0.001:
        return x
    n = max(16, int(len(x) / ratio))
    return np.interp(np.linspace(0, len(x) - 1, n), np.arange(len(x)), x)

def fade(x, sr, fin=0.004, fout=0.03):
    x = x.copy()
    a = min(len(x), int(fin * sr)); b = min(len(x), int(fout * sr))
    if a > 1: x[:a] *= np.linspace(0, 1, a) ** 1.5
    if b > 1: x[-b:] *= np.linspace(1, 0, b) ** 1.5
    return x

def layer(sr, parts):
    """parts: dicts src, gain(db), pitch, at(s), hp, lp, seg(a,b), trim(bool), drive"""
    out = np.zeros(int(sr * 0.05))
    for p in parts:
        x = load(p['src'], sr)
        if 'seg' in p:
            a, b = p['seg']; x = x[int(a * sr):int(b * sr)]
        elif p.get('trim', True):
            x = trim_active(x, sr)
        if p.get('reverse'): x = x[::-1].copy()
        x = filt(x, sr, p.get('hp'), p.get('lp'))
        x = pitch(x, p.get('pitch', 1.0))
        if p.get('drive'):
            d = p['drive']; x = np.tanh(x * d) / np.tanh(d)
        x = fade(x, sr, 0.003, p.get('fout', 0.025))
        x *= 10 ** (p.get('gain', 0) / 20)
        at = int(p.get('at', 0) * sr)
        end = at + len(x)
        if end > len(out):
            out = np.pad(out, (0, end - len(out)))
        out[at:end] += x
    return out

def finish(x, sr, rms_db=-17.0, peak_db=-3.0, max_dur=None):
    if max_dur:
        x = x[:int(max_dur * sr)]
    x = filt(x, sr, hp=45)
    x = fade(x, sr, 0.003, 0.04)
    rms = np.sqrt(np.mean(x ** 2)) + 1e-12
    x *= 10 ** (rms_db / 20) / rms
    peak = np.max(np.abs(x))
    cap = 10 ** (peak_db / 20)
    if peak > cap:
        x = np.tanh(x / cap * 1.15) * cap / np.tanh(1.15)  # soft limit, no clipping
        peak = np.max(np.abs(x))
        if peak > cap: x *= cap / peak
    return x

def write_wav(path, x, sr):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    pcm = np.clip(x, -1, 1)
    with wave.open(path, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr)
        w.writeframes((pcm * 32767).astype(np.int16).tobytes())
    print(f"{path.split('assets/')[-1]:42s} {len(x)/sr:5.2f}s rms{20*math.log10(np.sqrt(np.mean(x**2))+1e-12):6.1f} pk{20*math.log10(np.max(np.abs(x))):5.1f} {os.path.getsize(path)//1024}KB")

def write_ogg(path, x, sr):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    p = subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(sr),'-ac','1','-i','-',
                        '-c:a','libvorbis','-q:a','4', path],
                       input=np.clip(x, -1, 1).astype(np.float32).tobytes())
    assert p.returncode == 0, path
    print(f"{path.split('assets/')[-1]:42s} {len(x)/sr:5.2f}s rms{20*math.log10(np.sqrt(np.mean(x**2))+1e-12):6.1f} pk{20*math.log10(np.max(np.abs(x))):5.1f} {os.path.getsize(path)//1024}KB")

# ---------- voice base clips (wav 22050, runtime PCM sequencing) ----------
V = f"{REPO}/assets/voice"; SRV = 22050
voice = {
 'cute1': [dict(src=f"{C1}/cute_01.ogg")],
 'cute2': [dict(src=f"{C1}/cute_02.ogg")],
 'cute3': [dict(src=f"{C1}/cute_05.ogg")],
 'cute4': [dict(src=f"{C1}/cute_08.ogg")],
 'cute5': [dict(src=f"{C1}/cute_10.ogg")],
 'cute6': [dict(src=f"{C1}/cute_03.ogg")],
 'chirp': [dict(src=f"{FS}/cat_chirp_steprock.mp3", seg=(0.10, 0.62), hp=300)],
 'meow':  [dict(src=f"{FS}/cat_chirp_steprock.mp3", seg=(1.12, 1.92), hp=250)],
 'grunt1':[dict(src=f"{C1}/grunt_02.ogg", lp=3800)],
 'grunt2':[dict(src=f"{C2}/grunt_08.ogg", lp=3200)],
 'huff':  [dict(src=f"{C1}/nose.ogg", lp=4500)],
 'ooh':   [dict(src=f"{C1}/ooh.ogg")],
 'burble':[dict(src=f"{C1}/burble_01.ogg", seg=(0.05, 0.75))],
 'breath':[dict(src=f"{C1}/breath.ogg", hp=400)],
 'snore': [dict(src=f"{C1}/snore.ogg", hp=300)],
 'purr':  [dict(src=f"{FS}/purr_soundofsong.mp3", seg=(15.8, 18.6), hp=60, lp=2600)],
 'yawn':  [dict(src=f"{FS}/yawn_owlstorm.mp3", seg=(0.24, 1.02), hp=200, pitch=1.28)],
 'cough': [dict(src=f"{C1}/cough_02.ogg", lp=5000)],
 'hurt':  [dict(src=f"{C1}/hurt_05.ogg", lp=5200)],
 'eat':   [dict(src=f"{C1}/eat_01.ogg", seg=(0.0, 0.45))],
 'misc':  [dict(src=f"{C1}/misc_08.ogg")],
 'weird': [dict(src=f"{C1}/weird_03.ogg")],
 'note':  [dict(src=f"{RPG}/item_gem_04.ogg"), dict(src=f"{S100}/bell_02.ogg", gain=-9, at=0.01)],
}
for name, parts in voice.items():
    write_wav(f"{V}/{name}.wav", finish(layer(SRV, parts), SRV, rms_db=-16.5), SRV)

# ---------- meal / care / ball clips (wav 22050) ----------
M = f"{REPO}/assets/meal"
meal = {
 'bite_crunch':[dict(src=f"{CRU}/crunch.4.ogg", hp=250)],
 'bite_crunch2':[dict(src=f"{CRU}/crunch.3.ogg", hp=250)],
 'bite_soft':  [dict(src=f"{C1}/eat_02.ogg", lp=3600)],
 'chew':       [dict(src=f"{C1}/eat_03.ogg", lp=4200), dict(src=f"{WAT}/slime_16.ogg", gain=-13, lp=2400)],
 'chew_wet':   [dict(src=f"{WAT}/slime_15.ogg", seg=(0.0, 0.42), lp=3800)],
 'sip':        [dict(src=f"{WAT}/bubble_02.ogg"), dict(src=f"{WAT}/splash_10.ogg", gain=-12, at=0.03, lp=4200)],
 'swallow':    [dict(src=f"{WAT}/slime_09.ogg", seg=(0.05, 0.55), lp=2600), dict(src=f"{C1}/burble_02.ogg", seg=(0.05, 0.4), gain=-16, lp=1800)],
 'scrub':      [dict(src=f"{WAT}/splash_08.ogg", seg=(0.0, 0.42), lp=5200), dict(src=f"{WAT}/slime_06.ogg", gain=-10, lp=3000)],
 'rinse':      [dict(src=f"{LOOP}/water_flowing.ogg", seg=(0.2, 1.15), trim=False), dict(src=f"{WAT}/splash_04.ogg", gain=-9, at=0.05)],
 'rustle':     [dict(src=f"{S100}/paper_01.ogg", hp=500)],
 'ball_thud':  [dict(src=f"{BRK}/bfh1_hit_02.ogg", lp=1500), dict(src=f"{S100}/wooden_01.ogg", gain=-11, lp=1200)],
}
for name, parts in meal.items():
    write_wav(f"{M}/{name}.wav", finish(layer(SRV, parts), SRV, rms_db=-16.0), SRV)

# ---------- foley / UI (ogg 32000) ----------
F = f"{REPO}/assets/foley"; SRF = 32000
def tok(src, **kw): return dict(src=src, hp=180, **kw)
foley = {
 # UI: woody tok / page / switch — recorded, not Kenney beeps
 'ui_1':[tok(f"{WM}/wood_hit_05.ogg")],
 'ui_2':[tok(f"{WM}/wood_hit_09.ogg", pitch=1.12)],
 'ui_3':[tok(f"{RPG}/item_wood_02.ogg", pitch=1.25)],
 'ui_4':[tok(f"{S100}/wooden_03.ogg", pitch=1.3)],
 'select_1':[dict(src=f"{WAT}/bubble_02.ogg", pitch=1.15), tok(f"{WM}/wood_hit_05.ogg", gain=-14)],
 'select_2':[dict(src=f"{RPG}/item_gem_02.ogg"), tok(f"{WM}/wood_hit_09.ogg", gain=-16, pitch=1.2)],
 'door_1':[dict(src=f"{S100}/door_open.ogg", lp=6000), dict(src=f"{S100B}/sfx100v2_switch_01.ogg", gain=-12, at=0.16)],
 'door_2':[dict(src=f"{WM}/wood_squeak_01.ogg", seg=(0.0, 0.55)), dict(src=f"{S100}/door_close_03.ogg", gain=-8, at=0.3, lp=3800)],
 'toggle_1':[dict(src=f"{S100B}/sfx100v2_switch_02.ogg"), tok(f"{WM}/wood_hit_05.ogg", gain=-13, at=0.045, pitch=1.35)],
 'tile_1':[tok(f"{RPG}/item_stone_04.ogg", pitch=1.1), tok(f"{WM}/wood_hit_03.ogg", pitch=1.25, gain=-9, at=0.18)],
 'tile_2':[tok(f"{WM}/wood_hit_03.ogg", pitch=1.18)],
 'confirm_1':[dict(src=f"{COIN}/coin.2.ogg"), dict(src=f"{S100}/bell_02.ogg", gain=-13, at=0.05)],
 'confirm_2':[dict(src=f"{COIN}/coin.9.ogg"), dict(src=f"{RPG}/item_gem_01.ogg", gain=-11, at=0.06)],
 'confirm_3':[dict(src=f"{RPG}/item_coins_01.ogg"), dict(src=f"{S100}/bell_02.ogg", gain=-15, at=0.07, pitch=1.12)],
 'coin_1':[dict(src=f"{COIN}/coin.5.ogg"), dict(src=f"{COIN}/coin.3.ogg", gain=-6, at=0.14)],
 'coin_2':[dict(src=f"{RPG}/item_coins_02.ogg", seg=(0.0, 0.55))],
 'coin_3':[dict(src=f"{COIN}/coin.10.ogg"), dict(src=f"{COIN}/coin.3.ogg", gain=-7, at=0.09)],
 'drop_1':[dict(src=f"{S100}/plop_02.ogg", lp=4200)],
 'drop_2':[dict(src=f"{WAT}/splash_09.ogg", seg=(0.0, 0.3), lp=5200)],
 'open_1':[dict(src=f"{RPG}/book_01.ogg", seg=(0.02, 0.62), hp=400)],
 'open_2':[dict(src=f"{RPG}/book_02.ogg", seg=(0.05, 0.7), hp=400)],
 'close_1':[dict(src=f"{RPG}/book_03.ogg", seg=(0.05, 0.6), hp=400, pitch=0.92)],
 'error_1':[tok(f"{S100}/wooden_01.ogg", pitch=0.72, lp=1600), tok(f"{S100}/wooden_01.ogg", pitch=0.64, lp=1400, at=0.13, gain=-3)],
 'bite_1':[dict(src=f"{CRU}/crunch.4.ogg", hp=250)],
 'bite_2':[dict(src=f"{CRU}/crunch.6.ogg", hp=250)],
 'bite_3':[dict(src=f"{CRU}/crunch.7.ogg", seg=(0.1, 0.75), hp=250)],
 # world / game foley
 'crystal':[dict(src=f"{RPG}/item_gem_04.ogg"), dict(src=f"{S100}/bell_02.ogg", gain=-12, at=0.04, pitch=1.25)],
 'bump':[dict(src=f"{BRK}/bfh1_hit_07.ogg", lp=2200), tok(f"{S100}/wooden_01.ogg", gain=-10, lp=1400)],
 'crack':[dict(src=f"{FS}/egg_anthousai.mp3", seg=(0.05, 0.62), hp=350), dict(src=f"{WM}/wood_cracking_01.ogg", gain=-9, at=0.03)],
 'cap_crack':[dict(src=f"{FS}/egg_anthousai.mp3", seg=(0.05, 0.7), hp=300, pitch=0.9), dict(src=f"{WM}/wood_cracking_03.ogg", gain=-6, at=0.05), dict(src=f"{CRU}/crunch.5.ogg", seg=(0.2, 0.6), gain=-13, at=0.16, hp=500)],
 'hatch':[dict(src=f"{FS}/egg_anthousai.mp3", seg=(0.05, 0.65), hp=300),
          dict(src=f"{WM}/wood_cracking_04.ogg", gain=-7, at=0.22),
          dict(src=f"{FS}/egg_anthousai.mp3", seg=(0.08, 0.55), hp=350, pitch=1.15, at=0.42),
          dict(src=f"{FS}/cat_chirp_steprock.mp3", seg=(0.10, 0.62), hp=300, gain=-4, at=0.78),
          dict(src=f"{WAT}/bubble_02.ogg", gain=-13, at=0.72)],
 'flutter':[dict(src=f"{WING}/wings_flap_large.ogg", seg=(0.05, 0.85), pitch=1.7, hp=250), dict(src=f"{SWI}/swish-9.wav", gain=-13, at=0.05)],
 'pour':[dict(src=f"{LOOP}/water_flowing.ogg", seg=(0.15, 1.25), trim=False), dict(src=f"{WAT}/splash_02.ogg", gain=-10, at=0.08)],
 'annoyed':[dict(src=f"{C1}/grunt_02.ogg", lp=3400), dict(src=f"{C1}/nose.ogg", gain=-8, at=0.34, lp=4200)],
 'waking':[dict(src=f"{FS}/yawn_owlstorm.mp3", seg=(0.24, 1.02), hp=200, pitch=1.3), dict(src=f"{C1}/cute_01.ogg", gain=-7, at=0.62)],
 'landing':[dict(src=f"{BRK}/bfh1_hit_02.ogg", lp=1700), dict(src=f"{S100B}/sfx100v2_footstep_wood_01.ogg", gain=-9, at=0.02, lp=2600)],
 'footstep_1':[dict(src=f"{S100B}/sfx100v2_footstep_wood_01.ogg", lp=3200), dict(src=f"{S100B}/sfx100v2_footstep_wood_03.ogg", lp=3200, at=0.24, gain=-4)],
 'footstep_2':[dict(src=f"{S100B}/sfx100v2_footstep_wood_03.ogg", lp=3200)],
 'footstep_3':[dict(src=f"{S100B}/sfx100v2_footstep_02.ogg", lp=3400)],
 'wing':[dict(src=f"{SWI}/swish-9.wav", pitch=0.9), dict(src=f"{WING}/wings_flap_large.ogg", seg=(0.05, 0.75), pitch=1.7, gain=-10, hp=300), dict(src=f"{SWI}/swish-7.wav", pitch=1.0, at=0.2, gain=-9)],
 'bolt':[dict(src=f"{RPG}/spell_02.ogg", lp=6500), dict(src=f"{SWI}/swish-7.wav", gain=-12, at=0.02)],
 'burst':[dict(src=f"{BRK}/bfh1_breaking_02.ogg", lp=5200), dict(src=f"{RPG}/spell_01.ogg", gain=-9, at=0.03), dict(src=f"{WAT}/bubble_01.ogg", gain=-14, at=0.1)],
 'object':[dict(src=f"{RPG}/item_wood_01.ogg"), tok(f"{WM}/wood_hit_05.ogg", gain=-12, at=0.1, pitch=1.3), dict(src=f"{RPG}/item_misc_02.ogg", gain=-14, at=0.2)],
 'level_up':[dict(src=f"{S100}/bell_02.ogg", pitch=1.0), dict(src=f"{S100}/bell_02.ogg", pitch=1.26, at=0.13, gain=-3),
             dict(src=f"{S100}/bell_01.ogg", pitch=1.5, at=0.27, gain=-5), dict(src=f"{COIN}/coin.2.ogg", gain=-9, at=0.3),
             dict(src=f"{RPG}/item_gem_04.ogg", gain=-10, at=0.42)],
 'achievement':[dict(src=f"{COIN}/coin.9.ogg"), dict(src=f"{COIN}/coin.2.ogg", at=0.12, gain=-4),
                dict(src=f"{S100}/bell_01.ogg", pitch=1.34, at=0.24, gain=-7), dict(src=f"{FS}/cat_chirp_steprock.mp3", seg=(0.10, 0.62), hp=300, gain=-11, at=0.3)],
 'plaza_greet':[dict(src=f"{FS}/cat_chirp_steprock.mp3", seg=(0.10, 0.62), hp=300), dict(src=f"{C1}/cute_02.ogg", gain=-6, at=0.42), dict(src=f"{S100}/bell_02.ogg", gain=-17, at=0.5)],
 'nest_land':[dict(src=f"{BRK}/bfh1_hit_02.ogg", lp=1300, gain=-3), dict(src=f"{S100}/paper_02.ogg", gain=-13, at=0.04, hp=500), dict(src=f"{C1}/cute_08.ogg", gain=-13, at=0.18)],
 'trial_rock_roll':[dict(src=f"{RPG}/stones_01.ogg", lp=3800), dict(src=f"{BRK}/bfh1_rock_falling_02.ogg", seg=(0.0, 0.9), gain=-8, at=0.15, lp=3000)],
 'trial_wake':[dict(src=f"{RPG}/creature_roar_02.ogg", seg=(0.05, 0.8), pitch=1.35, lp=3000, gain=-3), dict(src=f"{RPG}/spell_01.ogg", gain=-13, at=0.1)],
 'trial_sky_chain':[dict(src=f"{RPG}/chain_01.ogg", hp=600), dict(src=f"{RPG}/chain_02.ogg", gain=-9, at=0.2, hp=600)],
 'trial_armor':[dict(src=f"{WM}/metal_hit_02.ogg", hp=400), dict(src=f"{RPG}/chain_03.ogg", seg=(0.0, 0.6), gain=-11, at=0.08, hp=700)],
 'splash_1':[dict(src=f"{WAT}/splash_04.ogg", seg=(0.0, 0.75))],
 'splash_2':[dict(src=f"{WAT}/splash_08.ogg")],
 'splash_3':[dict(src=f"{WAT}/splash_06.ogg"), dict(src=f"{WAT}/bubble_03.ogg", gain=-12, at=0.06)],
 'shake':[dict(src=f"{WAT}/splash_10.ogg", lp=5200), dict(src=f"{WAT}/splash_15.ogg", gain=-5, at=0.14), dict(src=f"{WAT}/bubble_01.ogg", gain=-13, at=0.24)],
}
for name, parts in foley.items():
    write_ogg(f"{F}/{name}.ogg", finish(layer(SRF, parts), SRF, rms_db=-16.5), SRF)
print("bake done")

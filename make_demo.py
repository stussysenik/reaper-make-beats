"""Constrained demo: 128 BPM, 16 bars, four voices, one master chain.

Voices: kick, snare, hat, bass, pluck, pad.
Master: highpass, gentle bus compression, soft-clip limiter.
Seeded, so the same song comes back every run.
"""
import os
import wave

import numpy as np
from scipy.signal import butter, sosfilt

ROOT = os.path.dirname(os.path.abspath(__file__))
SR = 44100
BPM = 128
BEAT = 60 / BPM
BARS = 16
DUR = BARS * 4 * BEAT
N = int(DUR * SR)
rng = np.random.default_rng(128)


defLP = lambda x, hz, order=4: sosfilt(butter(order, hz, btype="low", fs=SR, output="sos"), x)
defHP = lambda x, hz, order=2: sosfilt(butter(order, hz, btype="high", fs=SR, output="sos"), x)


def place(buf, sig, t):
    i = int(t * SR)
    j = min(i + len(sig), len(buf))
    if i < len(buf):
        buf[i:j] += sig[: j - i]


def kick():
    t = np.arange(int(0.42 * SR)) / SR
    f = 48 + 110 * np.exp(-t * 42)
    ph = 2 * np.pi * np.cumsum(f) / SR
    body = np.sin(ph) * np.exp(-t * 9)
    click = rng.normal(0, 1, len(t)) * np.exp(-t * 320) * 0.25
    return np.tanh((body + click) * 1.6) * 0.95


def snare():
    t = np.arange(int(0.24 * SR)) / SR
    noise = defHP(rng.normal(0, 1, len(t)), 1400)
    body = np.sin(2 * np.pi * 185 * t) * np.exp(-t * 24)
    return (noise * np.exp(-t * 22) * 0.55 + body * 0.3) * 0.8


def hat(open_=False):
    t = np.arange(int((0.16 if open_ else 0.055) * SR)) / SR
    n = defHP(rng.normal(0, 1, len(t)), 6500)
    return n * np.exp(-t * (26 if open_ else 75)) * 0.22


def note(freq, dur, kind="pluck"):
    t = np.arange(int(dur * SR)) / SR
    if kind == "pluck":
        raw = np.sign(np.sin(2 * np.pi * freq * t)) * 0.5 + np.sin(2 * np.pi * 2 * freq * t) * 0.3
        env = np.exp(-t * 11)
        out = defLP(raw * env, 2600)
    elif kind == "bass":
        ph = 2 * np.pi * freq * t
        raw = np.sign(np.sin(ph)) * 0.45 + np.sin(ph / 2) * 0.55
        env = np.minimum(1, t * 90) * np.exp(-t * 3.4)
        out = defLP(raw * env, 700)
    else:
        det = [freq * (1 + d) for d in (-0.006, 0, 0.006)]
        raw = sum(np.sin(2 * np.pi * f * t + i) for i, f in enumerate(det)) / 3
        env = np.minimum(1, t * 2.5) * np.minimum(1, (dur - t) * 2.5)
        sweep = 0.8 + 0.2 * np.sin(2 * np.pi * 0.12 * t)
        out = defLP(raw * env, 1400) * sweep
    return out


kick_s, snare_s, hat_s, hat_o = kick(), snare(), hat(), hat(True)

drums = np.zeros(N)
bass = np.zeros(N)
pluck = np.zeros(N)
pad = np.zeros(N)

# Bars 0-3: hats and pad. Bars 4-11: full. Bars 12-15: strip back.
chord = [110.0, 130.81, 146.83, 98.0]  # Am - F - G - Em roots
arp = [0, 7, 12, 15, 12, 7, 3, 7]

for bar in range(BARS):
    root = chord[bar % 4]
    bar_t = bar * 4 * BEAT
    for b in range(4):
        t0 = bar_t + b * BEAT
        if bar >= 4 and bar < 12:
            if b in (0, 2):
                place(drums, kick_s, t0)
            place(drums, snare_s, t0 + BEAT)
        elif bar >= 12 and b == 0:
            place(drums, kick_s, t0)
        place(drums, hat_o if b == 3 and bar >= 4 else hat_s, t0 + BEAT / 2)
        if bar >= 4:
            place(bass, note(root, BEAT * 0.9, "bass"), t0)
        for step, semi in enumerate(arp):
            if bar < 4 and step % 2:
                continue
            if bar >= 12 and step % 3 == 0:
                continue
            f = root * 4 * 2 ** (semi / 12)
            place(pluck, note(f, BEAT * 0.42, "pluck"), t0 + step * BEAT / 4)
    for c in (root * 2, root * 2 * 2 ** (3 / 12), root * 2 * 2 ** (7 / 12)):
        place(pad, note(c, 4 * BEAT * 0.98, "pad"), bar_t)

# Sidechain: duck bass and pad on each kick.
duck = np.ones(N)
for bar in range(4, 12):
    for b in (0, 2):
        i = int((bar * 4 + b) * BEAT * SR)
        n = int(0.28 * SR)
        if i + n < N:
            duck[i : i + n] = 0.35 + 0.65 * np.linspace(0, 1, n) ** 0.5

stems = {
    "drums": drums * 0.85,
    "bass": bass * duck * 0.85,
    "pluck": pluck * 0.30,
    "pad": pad * duck * 0.13,
}


def write_wav(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((data * 32767).astype("<i2").tobytes())


for name, data in stems.items():
    write_wav(os.path.join(ROOT, "stems", name + ".wav"), np.stack([data, data], axis=1))

mix = sum(stems.values())

# Master: highpass, soft bus compression, soft-clip limiter, fade.
mix = defHP(mix, 28)
env = np.abs(mix)
comp = np.ones_like(mix)
for i in range(1, len(mix)):
    comp[i] = comp[i - 1] * 0.9997 + 0.0003 * min(1.0, 0.9 / (env[i] + 0.1))
mix *= 0.55 + 0.45 * comp
mix = np.tanh(mix * 1.5) * 0.85
fade = int(0.6 * SR)
mix[-fade:] *= np.linspace(1, 0, fade)

stereo = np.stack([mix, np.roll(mix, 47) * 0.96 + mix * 0.04], axis=1)
peak = np.max(np.abs(stereo))
stereo *= 0.89 / peak

write_wav(os.path.join(ROOT, "demo.wav"), stereo)

print(f"bars={BARS} bpm={BPM} duration={DUR:.1f}s peak={np.max(np.abs(stereo)):.3f}")

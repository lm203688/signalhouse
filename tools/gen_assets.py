#!/usr/bin/env python3
"""Generate The Signal House 1024 icon and synthesized WAV audio cues."""
import math
import struct
import wave
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
AUDIO = ROOT / "assets" / "audio"
ASSETS = ROOT / "assets"
AUDIO.mkdir(parents=True, exist_ok=True)
SR = 22050


def save_wav(name, samples):
    samples = np.asarray(samples, dtype=np.float64)
    peak = max(1e-6, float(np.max(np.abs(samples))))
    samples = samples / peak * 0.82
    pcm = (np.clip(samples, -1.0, 1.0) * 32767).astype("<i2")
    with wave.open(str(AUDIO / name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())


def env(n, attack=0.015, release=0.3):
    a = max(1, int(SR * attack))
    r = max(1, int(SR * release))
    e = np.ones(n)
    e[:min(a, n)] = np.linspace(0, 1, min(a, n))
    e[-min(r, n):] *= np.linspace(1, 0, min(r, n))
    return e


def tone(freq, dur, kind="sine", attack=0.01, release=0.2):
    n = int(SR * dur)
    t = np.arange(n) / SR
    if kind == "sine":
        y = np.sin(2 * math.pi * freq * t)
    elif kind == "bell":
        y = np.sin(2 * math.pi * freq * t) + 0.36 * np.sin(2 * math.pi * freq * 2.01 * t) + 0.18 * np.sin(2 * math.pi * freq * 2.99 * t)
    elif kind == "brass":
        y = np.tanh(2.4 * (np.sin(2 * math.pi * freq * t) + 0.45 * np.sin(2 * math.pi * freq * 2 * t) + 0.2 * np.sin(2 * math.pi * freq * 3 * t)))
    else:
        y = np.sin(2 * math.pi * freq * t)
    return y * env(n, attack, release)


def plink(freq=620.0, dur=0.22, drop=0.55):
    n = int(SR * dur)
    t = np.arange(n) / SR
    f = freq * (1 + drop * np.exp(-t * 26))
    phase = 2 * math.pi * np.cumsum(f) / SR
    y = np.sin(phase) + 0.3 * np.sin(phase * 2.4) * np.exp(-t * 18)
    return y * env(n, 0.004, 0.15)


def mix_at(total_s, events):
    n = int(SR * total_s)
    out = np.zeros(n)
    for start, sig in events:
        i = int(SR * start)
        m = min(len(sig), n - i)
        if m > 0:
            out[i:i + m] += sig[:m]
    return out


def build_audio():
    rng = np.random.default_rng(20261225)
    # 12-second storm bed: low sea hum, wind and a distant bell-like overtone.
    n = int(SR * 12)
    t = np.arange(n) / SR
    drone = 0.30 * np.sin(2 * math.pi * 49 * t) + 0.16 * np.sin(2 * math.pi * 73.4 * t) + 0.07 * np.sin(2 * math.pi * 147 * t)
    drone *= 0.55 + 0.45 * np.sin(2 * math.pi * 0.09 * t) ** 2
    noise = rng.normal(0, 1, n)
    noise = np.convolve(noise, np.ones(220) / 220, mode="same")
    sea = noise * (0.15 + 0.10 * np.sin(2 * math.pi * 0.15 * t + 0.7))
    bed = drone + sea
    fade = min(4000, n // 4)
    bed[:fade] *= np.linspace(0, 1, fade)
    bed[-fade:] *= np.linspace(1, 0, fade)
    save_wav("storm_drone.wav", bed)

    save_wav("set.wav", plink(560, 0.24, 0.35))
    save_wav("clear.wav", mix_at(0.5, [(0.0, plink(680, 0.25, 0.4)), (0.12, plink(840, 0.25, 0.35)), (0.24, plink(1040, 0.24, 0.3))]))
    save_wav("combo.wav", mix_at(0.55, [(0.0, tone(523.25, 0.25, "bell")), (0.09, tone(659.25, 0.28, "bell")), (0.18, tone(830.61, 0.32, "bell"))]))
    save_wav("hint.wav", mix_at(0.42, [(0.0, tone(830.61, 0.18, "sine")), (0.14, tone(1108.73, 0.26, "sine"))]))
    save_wav("undo.wav", mix_at(0.34, [(0.0, plink(520, 0.20, -0.25)), (0.11, plink(390, 0.22, -0.25))]))
    save_wav("deny.wav", tone(146.83, 0.20, "brass", 0.005, 0.16))
    save_wav("print.wav", mix_at(0.9, [(0.0, tone(220, 0.55, "brass")), (0.08, tone(329.63, 0.55, "brass")), (0.16, tone(440, 0.6, "bell")), (0.24, tone(659.25, 0.6, "bell"))]))
    save_wav("seal.wav", mix_at(0.8, [(0.0, tone(98, 0.5, "brass")), (0.06, tone(73.42, 0.7, "sine")), (0.24, plink(220, 0.3, -0.3))]))
    save_wav("chime.wav", mix_at(1.6, [(0.0, tone(523.25, 0.7, "bell")), (0.1, tone(659.25, 0.7, "bell")), (0.2, tone(783.99, 0.8, "bell")), (0.32, tone(1046.5, 1.2, "bell"))]))
    save_wav("click.wav", plink(460, 0.08, 0.2))


def build_icon():
    s = 1024
    px = np.zeros((s, s, 3), dtype=np.float64)
    yy, xx = np.mgrid[0:s, 0:s]
    cx, cy = s / 2, s / 2 - 30
    r = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / (s * 0.78)
    for c, (a, b) in enumerate([(10, 18), (24, 62), (40, 88)]):
        px[:, :, c] = a + (1 - np.clip(r, 0, 1)) * (b - a)
    bg = Image.fromarray(px.astype(np.uint8))
    d = ImageDraw.Draw(bg, "RGBA")
    # 7x7 dim lamp matrix in the background corners.
    for row in range(7):
        for col in range(7):
            lx = 90 + col * 36
            ly = 90 + row * 36
            lit = (row * 3 + col * 5) % 4 == 0
            colr = (255, 196, 104, 190) if lit else (86, 110, 122, 90)
            d.ellipse((lx - 8, ly - 8, lx + 8, ly + 8), fill=colr)
            dx = s - 90 - col * 36
            d.ellipse((dx - 8, ly - 8, dx + 8, ly + 8), fill=colr)

    brass = (214, 164, 78, 255)
    brass_dark = (120, 78, 30, 255)
    amber = (255, 198, 96, 255)
    cream = (246, 232, 194, 255)
    # Rotating beams from the lamp room.
    for ang, alpha in [(-0.36, 70), (0.36, 70), (math.pi - 0.36, 46), (math.pi + 0.36, 46)]:
        tip1 = (cx + 600 * math.cos(ang - 0.10), cy + 600 * math.sin(ang - 0.10))
        tip2 = (cx + 600 * math.cos(ang + 0.10), cy + 600 * math.sin(ang + 0.10))
        d.polygon([(cx, cy), tip1, tip2], fill=(255, 196, 96, alpha))
    # Lighthouse tower (banded cream and red).
    d.polygon([(cx - 150, 640), (cx - 96, 40), (cx + 96, 40), (cx + 150, 640)], fill=(244, 236, 214, 255))
    d.polygon([(cx - 128, 360), (cx - 114, 250), (cx + 114, 250), (cx + 128, 360)], fill=(176, 66, 56, 255))
    d.polygon([(cx - 142, 540), (cx - 132, 450), (cx + 132, 450), (cx + 142, 540)], fill=(176, 66, 56, 255))
    d.rectangle((cx - 110, 20, cx + 110, 46), fill=brass_dark)
    d.rectangle((cx - 132, 10, cx + 132, 34), fill=brass)
    d.rectangle((cx - 94, -74, cx + 94, 14), fill=(255, 212, 124, 255))
    d.rectangle((cx - 94, -74, cx + 94, 14), outline=brass_dark, width=10)
    d.line((cx - 34, -70, cx - 34, 12), fill=brass_dark, width=6)
    d.line((cx + 34, -70, cx + 34, 12), fill=brass_dark, width=6)
    d.polygon([(cx - 130, -74), (cx, -168), (cx + 130, -74)], fill=brass)
    d.ellipse((cx - 52, -58, cx + 52, 46), fill=(255, 236, 170, 230))
    d.ellipse((cx - 30, -36, cx + 30, 26), fill=(255, 252, 230, 255))
    # Door and gallery rails.
    d.rectangle((cx - 46, 560, cx + 46, 660), fill=(58, 38, 24, 255))
    d.arc((cx - 46, 512, cx + 46, 608), 180, 360, fill=(58, 38, 24, 255), width=14)
    d.line((cx - 120, 640, cx + 120, 640), fill=brass, width=12)
    # Base rocks / waves.
    d.rectangle((0, 780, s, s), fill=(8, 24, 36, 255))
    for k in range(3):
        y = 790 + k * 46
        pts = []
        for x in range(0, s + 20, 20):
            pts.append((x, y + 14 * math.sin(x * 0.012 + k * 1.7)))
        d.line(pts, fill=(80, 148, 164, 150 - k * 34), width=8)
    d.ellipse((cx - 190, 636, cx + 190, 716), fill=(20, 42, 52, 255))
    img = bg.filter(ImageFilter.GaussianBlur(0.5))
    img.save(ASSETS / "icon.png")
    img.resize((512, 512), Image.LANCZOS).save(ASSETS / "icon_512.png")
    print("Icon generated: assets/icon.png 1024x1024")


if __name__ == "__main__":
    build_audio()
    build_icon()
    print("Audio cues:", sorted(p.name for p in AUDIO.glob("*.wav")))
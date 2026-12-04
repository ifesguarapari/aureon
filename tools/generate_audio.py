"""Síntese original determinística, mono PCM 16-bit/22050 Hz. Sem samples externos."""

import math
from pathlib import Path
import random
import struct
import wave

RATE = 22050
OUT = Path("assets/audio")
OUT.mkdir(parents=True, exist_ok=True)


def synth(name, duration, tones, noise=0.0, decay=8.0, seed=1550):
    rng = random.Random(seed)
    data = []
    for i in range(round(RATE * duration)):
        t = i / RATE
        value = 0.0
        for start, hz, gain in tones:
            if t >= start:
                age = t - start
                attack = min(1.0, age * 400)
                value += gain * math.sin(math.tau * hz * age) * math.exp(-decay * age) * attack
        value += noise * rng.uniform(-1, 1) * math.exp(-30 * t) * min(1, t * 800)
        value *= min(1, (duration - t) * 100)
        data.append(struct.pack("<h", round(max(-0.95, min(0.95, value)) * 32767)))
    with wave.open(str(OUT / f"{name}.wav"), "wb") as output:
        output.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        output.writeframes(b"".join(data))


synth("ui", 0.12, [(0, 600, 0.18), (0.025, 900, 0.1)], decay=28)
synth("step", 0.13, [(0, 95, 0.18), (0, 170, 0.1)], noise=0.25, decay=35)
synth("purchase", 0.48, [(0, 440, 0.2), (0.10, 660, 0.17), (0.19, 880, 0.12)])
synth(
    "coins",
    0.5,
    [(0, 1800, 0.12), (0.05, 2400, 0.1), (0.13, 3100, 0.07), (0.19, 1700, 0.09)],
    noise=0.05,
    decay=18,
)
synth("delivery", 0.65, [(0, 330, 0.17), (0.12, 440, 0.18), (0.25, 660, 0.17)])
synth("wood", 0.24, [(0, 160, 0.26), (0, 340, 0.12), (0.09, 220, 0.18)], noise=0.28, decay=25)
synth("news", 0.7, [(0, 523, 0.16), (0.15, 659, 0.16), (0.3, 784, 0.16)], decay=7)
synth(
    "day", 1.1, [(0, 262, 0.13), (0.15, 330, 0.13), (0.30, 392, 0.13), (0.45, 523, 0.13)], decay=5
)
synth(
    "ambient",
    4,
    [(0, 140, 0.025), (0, 210, 0.015), (1.2, 1800, 0.03), (1.3, 2300, 0.02), (2.7, 1900, 0.03)],
    noise=0.015,
    decay=1,
)
print("9 efeitos sintetizados em", OUT)

"""Original short PCM effects. Writes only PresentationAssets/Audio/HF_*.wav."""
import math
from pathlib import Path
import random
import struct
import wave

ROOT = Path(__file__).resolve().parent / 'Audio'
RATE = 22050


def save(name, notes, noise=0):
    rng = random.Random(37)
    samples = []
    for frequency, duration in notes:
        count = int(RATE * duration)
        for i in range(count):
            t = i / RATE
            envelope = min(1, t / .008) * max(0, 1 - t / duration) ** 1.7
            tone = math.sin(2 * math.pi * frequency * t) + .22 * math.sin(4 * math.pi * frequency * t)
            value = (tone * (1-noise) + rng.uniform(-1, 1) * noise) * envelope * .22
            samples.append(int(max(-1, min(1, value)) * 32767))
    with wave.open(str(ROOT / ('HF_' + name + '.wav')), 'wb') as output:
        output.setparams((1, 2, RATE, len(samples), 'NONE', 'not compressed'))
        output.writeframes(struct.pack('<' + 'h' * len(samples), *samples))


def main():
    ROOT.mkdir(exist_ok=True)
    effects = {
        'Pickup': ([(660, .10), (880, .10)], 0),
        'Complete': ([(660, .12), (880, .12), (1100, .22)], 0),
        'Cancel': ([(440, .12), (330, .16)], 0),
        'Warning': ([(330, .14), (220, .16)], 0),
        'Countdown': ([(660, .12)], 0),
        'Start': ([(440, .12), (660, .12), (880, .32)], 0),
        'Result': ([(523, .16), (659, .16), (784, .16), (1046, .40)], 0),
        'Chop': ([(160, .07)], .65),
        'Boil': ([(100, .14), (145, .12)], .70),
        'Wash': ([(850, .22)], .85),
    }
    for name, (notes, noise) in effects.items():
        save(name, notes, noise)
    print('Generated', len(effects), 'PCM16 mono effects at', RATE, 'Hz')


if __name__ == '__main__':
    main()

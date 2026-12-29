"""Makes new sounds for Last Call 2.3 only from recordings that are already in the game (assets/sfx).
usage: python3 make_sounds.py <folder with the 2.2 sounds> <output folder>
Needs numpy, scipy, ffmpeg. The same input gives the same output (fixed seed)."""
import subprocess, sys
import numpy as np
from scipy import signal

SR = 44100
SRC, OUT = sys.argv[1].rstrip('/') + '/', sys.argv[2].rstrip('/') + '/'
rng = np.random.default_rng(7)


def load(n, ch=1):
    r = subprocess.run(['ffmpeg', '-v', 'error', '-i', SRC + n + '.ogg', '-ac', str(ch), '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True).stdout
    x = np.frombuffer(r, 'f4').astype(float)
    return x if ch == 1 else x.reshape(-1, ch)


def save(n, x, q=5, rate=SR):
    ch = 1 if x.ndim == 1 else x.shape[1]
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f64le', '-ar', str(SR), '-ac', str(ch), '-i', '-', '-ar', str(rate), '-map_metadata', '-1', '-c:a', 'libvorbis', '-q:a', str(q), OUT + n + '.ogg'], input=x.tobytes(), check=True)
    print('%-14s %.3f s' % (n, len(x) / SR))


def filt(x, kind, f, order=4):
    return signal.sosfilt(signal.butter(order, f, kind, fs=SR, output='sos'), x, axis=0)


def pitch(x, p):
    return np.interp(np.arange(0, len(x) - 1, p), np.arange(len(x)), x)


def fade(x, a, b):
    """a and b in seconds"""
    x = x.copy()
    a, b = min(int(a * SR), len(x)), min(int(b * SR), len(x))
    if a: x[:a] = (x[:a].T * np.sin(np.linspace(0, np.pi / 2, a)) ** 2).T
    if b: x[-b:] = (x[-b:].T * np.cos(np.linspace(0, np.pi / 2, b)) ** 2).T
    return x


def cut(n, ms, secs, tail=0.0):
    """A hit that begins at `ms`, with 1 ms before it."""
    x = load(n) if isinstance(n, str) else n
    i = max(0, int((ms - 1.0) * SR / 1000))
    y = x[i:i + int(secs * SR)]
    return fade(y / np.abs(y).max(), 0.0008, tail or secs * 0.7)


def kweight(x):
    f0, G, Q = 1681.974450955533, 3.999843853973347, 0.7071752369554196
    K = np.tan(np.pi * f0 / SR); Vh = 10 ** (G / 20); Vb = Vh ** 0.4996667741545416; a0 = 1 + K / Q + K * K
    y = signal.lfilter([(Vh + Vb * K / Q + K * K) / a0, 2 * (K * K - Vh) / a0, (Vh - Vb * K / Q + K * K) / a0], [1, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0], x, axis=0)
    f0, Q = 38.13547087602444, 0.5003270373238773
    K = np.tan(np.pi * f0 / SR); a0 = 1 + K / Q + K * K
    return signal.lfilter([1, -2, 1], [1, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0], y, axis=0)


def loud(x, w=0.4):
    """Loudest 0.4 s in LUFS, a mono sound counted in both ears like in the game."""
    p = kweight(x) ** 2
    p = 2 * p if p.ndim == 1 else p.sum(1)
    n = int(w * SR); p = np.concatenate([np.zeros(n), p, np.zeros(n)]); c = np.concatenate([[0], np.cumsum(p)])
    return -0.691 + 10 * np.log10(((c[n:] - c[:-n]) / n).max() + 1e-12)


def peak(x):
    return 20 * np.log10(np.abs(signal.resample_poly(x, 4, 1, axis=0)).max())


def soft(x, ceil_db):
    """Rounds only what is above the ceiling."""
    c = 10 ** (ceil_db / 20); k = 0.6 * c; a = np.abs(x)
    return np.where(a <= k, x, np.sign(x) * (k + (c - k) * np.tanh((a - k) / (c - k))))


def level(x, lufs, ceil_db=-1.5):
    for _ in range(12):
        x = soft(x * 10 ** ((lufs - loud(x)) / 20), ceil_db)
    return x


def mix(n, *layers):
    out = np.zeros(int(n * SR))
    for x, g, at in layers:
        i = int(at * SR); y = x[:len(out) - i]; out[i:i + len(y)] += y * g
    return out


# 1. The drum stops: a hard metal click, a wooden clack and a short low knock. All start at 1 ms, all equally loud.
low = lambda p, s: fade(filt(pitch(cut('stamp', 65, 0.20), p), 'lowpass', 260)[:int(s * SR)], 0.0008, s * 0.7)
metal = [('stop_2', 5), ('stop_3', 5), ('stop', 107), ('stop_4', 130), ('stop_3', 45), ('stop', 224)]
wood = [('click', 105), ('knock', 334), ('click_4', 10), ('click_3', 40), ('knock', 571), ('click', 47)]
for i in range(6):
    m, w = cut(*metal[i], 0.12), cut(*wood[i], 0.10)
    x = mix(0.21, (m, 0.75, 0), (w, 0.55, 0.002), (low(1.05 + 0.05 * i, 0.15), 0.62, 0))
    save('stop' + ('_%d' % (i + 1) if i else ''), level(fade(x, 0, 0.06), -20.0))
# the fifth drum: heavier, with the clack of the old lever behind it
x = mix(0.42, (cut('stop_3', 5, 0.14), 0.8, 0), (cut('click', 105, 0.12), 0.6, 0.002), (low(0.80, 0.22), 1.0, 0), (cut('lever_4', 432, 0.14), 0.30, 0.055))
save('stop_last', level(fade(x, 0, 0.12), -17.5))

# 2. The low hit under a big win. You feel it with headphones, and small speakers still get the 150-500 Hz part.
st, fa = load('stamp'), load('fall')
a = pitch(cut(st, 65, 0.55), 0.55)
b = pitch(cut(fa, 352, 1.0), 0.9)
x = mix(1.1, (filt(a, 'lowpass', 220), 1.0, 0), (filt(b, 'lowpass', 170), 0.7, 0.01))
x = filt(x / np.abs(x).max(), 'highpass', 32, 2)
grit = filt(np.tanh(5 * x), 'bandpass', [150, 520], 2)
save('win_low', level(fade(x + 0.55 * grit, 0, 0.5), -16.0))

# 3. The heartbeat: the same recording, but small speakers can play it too.
h = load('heart')
beat = h[:int(0.90 * SR)]
one = filt(beat, 'highpass', 38, 2); one /= np.abs(one).max()
grit = filt(np.tanh(6 * one), 'bandpass', [110, 420], 2)
one = fade(0.55 * one + 0.75 * grit, 0.001, 0.05)
x = np.concatenate([one * g for g in (1.0, 0.94, 0.98, 0.92)])
save('heart', level(x, -16.0))

# 4. Falling coins: the end is no longer cut off, and there are three versions.
p = load('payout')
def join(parts, over=0.12):
    o = int(over * SR); w = np.linspace(0, 1, o); out = parts[0]
    for q in parts[1:]:
        out = np.concatenate([out[:-o], out[-o:] * np.sqrt(1 - w) + q[:o] * np.sqrt(w), q[o:]])
    return out
s = lambda a, b: p[int(a * SR):int(b * SR)]
for n, x in [('payout', p), ('payout_2', join([s(1.30, 2.55), s(0.0, 1.42), s(2.43, 3.79)])), ('payout_3', pitch(join([s(2.05, 3.30), s(0.62, 2.17), s(0.10, 1.10)]), 1.05))]:
    save(n, level(fade(x, 0.004, 0.9), -14.3, -1.0))

# 5. The bed of the hall: voices from the pub through the doorway, in a bigger room, and quiet air.
c = load('crowd'); c = np.concatenate([c, c[:int(3 * SR)]])
LEN = 66.0
def room(x, secs, seed):
    r = np.random.default_rng(seed); n = int(secs * 1.4 * SR); t = np.arange(n) / SR
    ir = r.standard_normal(n) * 10 ** (-3 * t / secs)
    ir = filt(ir, 'lowpass', 1800, 1); ir[:int(0.018 * SR)] = 0
    ir /= np.sqrt((ir ** 2).sum())
    return signal.fftconvolve(x, ir)[:len(x)]
far = filt(filt(c, 'lowpass', 900, 2), 'highpass', 120, 2)
rn = load('rain')
air = filt(filt(rn, 'lowpass', 260, 2), 'highpass', 45, 2)
over = 3.0
side = []
for k in (0, 1):
    v = 0.35 * far + 0.65 * room(far, 1.1, 20 + k)
    v = v[int(2 * SR):int((2 + LEN + over) * SR)]
    q = np.roll(air, int((7 + 19 * k) * SR))[:len(v)]
    q *= 10 ** (-9 / 20) * np.sqrt((v ** 2).mean() / (q ** 2).mean())
    side.append(v + q)
x = np.stack(side, 1)
o = int(over * SR); w = np.linspace(0, 1, o)[:, None]
x = np.concatenate([x[-o:] * np.sqrt(1 - w) + x[:o] * np.sqrt(w), x[o:-o]])
save('bed_hall', x * 10 ** ((-23.0 - (-0.691 + 10 * np.log10((kweight(x) ** 2).sum(1).mean()))) / 20), 2, 32000)

# 6. Steps on the carpet of the hall: the same shoes, no click of the wood.
for i in range(1, 6):
    x = load('step%d' % i)
    x = filt(filt(x, 'lowpass', 420, 2), 'highpass', 60, 2)
    save('stepc%d' % i, level(fade(x, 0.003, 0.08), -22.0))

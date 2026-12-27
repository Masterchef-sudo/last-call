"""Builds assets/sfx/rwheel.ogg: a real ball rolling on a real wheel, then real knocks at the moments the ball hops in roulette.gd.
usage: roulette_sound.py <709624.mp3> <59194.mp3> <709623.mp3> <out.ogg>"""
import subprocess, sys, numpy as np
SR = 44100
def load(f):
    return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True).stdout, 'f4').astype(float)
def fade(x, a, b):
    x = x.copy(); a = int(a * SR); b = int(b * SR)
    if a: x[:a] *= np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    if b: x[-b:] *= np.cos(np.linspace(0, np.pi / 2, b)) ** 2
    return x
wheel, evian, damp = load(sys.argv[1]), load(sys.argv[2]), load(sys.argv[3])
T = 10.5
out = np.zeros(int((T + 0.6) * SR))
def put(x, at, g=1.0):
    i = int(at * SR); x = x[:len(out) - i]; out[i:i + len(x)] += x * g
s = lambda x, a, b: x[int(a * SR):int(b * SR)]
put(fade(s(wheel, 0.1, 4.6), 0.12, 0.9), 0.0)          # fast
put(fade(s(wheel, 6.9, 11.2), 0.9, 1.3), 3.6, 1.05)     # slower and slower
put(fade(s(wheel, 11.8, 14.7), 0.8, 1.2), 6.9, 0.22)    # only the wheel is left
# the knocks: loudest separate hits of the ball in the casino recording
part = s(evian, 19.95, 21.9); env = np.abs(part); n = int(0.004 * SR)
env = np.convolve(env, np.ones(n) / n, 'same'); hits = []
e = env.copy()
while len(hits) < 7:
    i = int(e.argmax()); hits.append(i); e[max(0, i - int(0.10 * SR)):i + int(0.10 * SR)] = 0
hits.sort(); print('hits', [round(19.95 + h / SR, 2) for h in hits])
hop = [(0.67 + (k - 0.5) * np.pi / 46) * T for k in (1, 2, 3, 4)]
seq = [(6.55, 0.55), (hop[0], 1.0), (hop[0] + 0.21, 0.4), (hop[1], 0.8), (hop[2], 0.6), (hop[2] + 0.17, 0.3), (hop[3], 0.45)]
for h, (at, g) in zip(hits, seq):
    x = part[max(0, h - int(0.008 * SR)):h + int(0.13 * SR)]
    put(fade(x / np.abs(x).max(), 0.002, 0.09), at - 0.008, 0.42 * g)
put(damp / np.abs(damp).max(), 9.92, 0.22)
out *= 0.62 / np.abs(out).max()
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f64le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '5', sys.argv[4]], input=out.tobytes(), check=True)
w = out[:len(out) // (SR // 4) * (SR // 4)].reshape(-1, SR // 4)
print('rms per 0.25s', np.round(20 * np.log10(np.sqrt((w ** 2).mean(1)) + 1e-6)).astype(int).tolist())

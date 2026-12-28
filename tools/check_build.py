#!/usr/bin/env python3
"""Looks inside an exported game: python3 tools/check_build.py "Last Call.exe" """
import struct, sys
f = open(sys.argv[1], "rb"); d = f.read(); bad = 0
def say(ok, t):
    global bad; bad += not ok; print("ok  " if ok else "BAD ", t)
size = len(d); i = d.rfind(b"GDPC", 0, size - 12) if d[-4:] == b"GDPC" else d.find(b"GDPC")
if d[-4:] == b"GDPC": i = size - 12 - struct.unpack("<Q", d[-12:-4])[0]
ver, a, b, c, flags, base = struct.unpack("<5IQ", d[i + 4:i + 32])
if ver >= 3: at = i + struct.unpack("<Q", d[i + 32:i + 40])[0]
else: at = i + 32 + 64
n = struct.unpack("<I", d[at:at + 4])[0]; at += 4; files = {}
for _ in range(n):
    l = struct.unpack("<I", d[at:at + 4])[0]; name = d[at + 4:at + 4 + l].rstrip(b"\0").decode(); at += 4 + l
    files[name.replace("res://", "")] = struct.unpack("<Q", d[at + 8:at + 16])[0]; at += 36
print("Godot %d.%d.%d, %d files, %.1f MB" % (a, b, c, n, size / 1e6))
for p in ["addons/", "tools/", "docs/", "test.", "override.cfg", "PIEZIMES", ".mcp"]:
    hit = [x for x in files if x.startswith(p)]; say(not hit, "no %s %s" % (p, hit[:3] or ""))
for p in ["scripts/main.gd", "main.tscn"]:
    say(any(x.startswith(p) for x in files), "has " + p)
say(size < 400e6, "smaller than 400 MB")
try:
    import pefile
    p = pefile.PE(sys.argv[1], fast_load=True); p.parse_data_directories([2])
    t = {k.decode(): v.decode() for g in p.FileInfo for e in g if hasattr(e, "StringTable") for s in e.StringTable for k, v in s.entries.items()}
    say(t.get("ProductName") == "Last Call", "exe name: %s %s" % (t.get("ProductName"), t.get("ProductVersion")))
    say(any(r.id == 3 for r in p.DIRECTORY_ENTRY_RESOURCE.entries), "exe has an icon")
except Exception as e: print("--   exe name not checked:", type(e).__name__, e)
print("RESULT:", "GOOD" if not bad else "%d BAD" % bad); sys.exit(bad > 0)

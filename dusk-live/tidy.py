#!/usr/bin/env python3
"""Edits Plasma's desktop config while Plasma is stopped: removes the dead Panel Colorizer widget and swaps the wallpaper video."""
import re, sys
path, old, new = sys.argv[1:4]
s = open(path, encoding="utf-8").read()
blocks = re.split(r"(?m)^(?=\[)", s)
dead = set()
for b in blocks:
    m = re.match(r"\[Containments\]\[(\d+)\]\[Applets\]\[(\d+)\]\n", b)
    if m and re.search(r"(?m)^plugin=luisbocanegra\.panel\.colorizer$", b): dead.add(m.groups())
keep = [b for b in blocks if not any(b.startswith("[Containments][%s][Applets][%s]" % d) for d in dead)]
for i, b in enumerate(keep):
    for c, a in dead:
        if b.startswith("[Containments][%s][General]" % c):
            keep[i] = b = re.sub(r"(?m)^AppletOrder=(.*)$", lambda m: "AppletOrder=" + ";".join(x for x in m.group(1).split(";") if x != a), b)
out = "".join(keep)
if new: out = out.replace(old, new)
open(path, "w", encoding="utf-8").write(out)
print("removed", len(dead), "dead widget(s); video", "switched" if new and new in out else "unchanged")

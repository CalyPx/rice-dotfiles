#!/usr/bin/env python3
"""Run while Plasma is stopped: points the Torii wallpaper at the smooth video and makes it start from the first frame."""
import re, sys
path, url = sys.argv[1:3]
s = open(path, encoding="utf-8").read(); n = 0
def fix(m):
    global n; n += 1
    head, body = m.group(1), m.group(2)
    keep = [l for l in body.split("\n") if l and not re.match(r"(LastVideo\w*|ResumeLastVideo)=", l)]
    keep = [re.sub(r"file://[^\"]*/snowlit-torii-gate[^\"/]*\.mp4", url, l) for l in keep]
    return head + "\n".join(["LastVideoPosition=0", "ResumeLastVideo=false"] + keep) + "\n\n"
s = re.sub(r"(\[Containments\]\[\d+\]\[Wallpaper\]\[rice\.torii\.live\]\[General\]\n)((?:(?!\[).*\n?)*)", fix, s)
open(path, "w", encoding="utf-8").write(s); print("wallpaper entries updated:", n); sys.exit(0 if n else 1)

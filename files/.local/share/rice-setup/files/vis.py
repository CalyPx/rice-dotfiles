#!/usr/bin/env python3
"""Set desktop widget positions + visualizer style by editing plasma-org.kde.plasma.desktop-appletsrc.
Run ONLY while plasmashell is stopped (vis.sh does that). Usage: vis.py <appletsrc> <screen_w> <screen_h>"""
import re, sys, json

path, SW, SH = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
with open(path, encoding="utf-8") as f:
    lines = f.read().split("\n")

# --- find the desktop containment: the one that has ItemGeometries* keys
cont = None
for l in lines:
    m = re.match(r"\[Containments\]\[(\d+)\]$", l)
    if m: cur = m.group(1)
    if l.startswith("ItemGeometries") and 'cur' in dir():
        cont = cur; break
if cont is None:
    sys.exit("no desktop containment with widgets found")

# --- applet ids in that containment
ids = {}
sec = None
for l in lines:
    m = re.match(r"\[Containments\]\[%s\]\[Applets\]\[(\d+)\]$" % cont, l)
    if m: sec = m.group(1)
    elif l.startswith("["): sec = None if not l.startswith("[Containments][%s][Applets][" % cont) else sec
    m2 = re.match(r"plugin=(.+)$", l)
    if m2 and sec: ids[m2.group(1)] = sec
clock, vis = ids.get("org.kde.plasma.digitalclock"), ids.get("luisbocanegra.audio.visualizer")
if not clock or not vis:
    sys.exit("need both a desktop clock and the visualizer widget (found: %s)" % list(ids))

H = 170
geo = "Applet-%s:90,90,520,200,0;Applet-%s:0,%d,%d,%d,0;" % (clock, vis, SH - H, SW, H)
out, in_cont = [], False
for l in lines:
    if re.match(r"\[Containments\]\[%s\]$" % cont, l): in_cont = True
    elif l.startswith("["): in_cont = False
    if in_cont and l.startswith("ItemGeometries"):
        l = l.split("=", 1)[0] + "=" + geo
    out.append(l)
lines = out

# --- visualizer config
bar = {"enabled": False, "lightness": 0.5, "saturation": 0.5, "alpha": 0.9, "systemColor": "highlightColor",
       "systemColorSet": "Window", "custom": "#66a8dc", "list": ["#70c6d8", "#66a8dc", "#a0a9e6"], "reverseList": False,
       "followColor": 0, "saturationEnabled": False, "lightnessEnabled": False, "sourceType": 0, "smoothGradient": True,
       "colorsOrientation": 0, "image": {"source": "", "fillMode": 2}, "hueStart": 0, "hueEnd": 360}
want = {"visualizerStyle": "0", "desktopWidgetBg": "0", "barCount": "240", "barWidth": "4", "barGap": "4",
        "roundedBars": "true", "barColors": json.dumps(bar, separators=(",", ":"))}

header = "[Containments][%s][Applets][%s][Configuration][General]" % (cont, vis)
start = next((i for i, l in enumerate(lines) if l == header), None)
if start is None:   # create the group right after the widget's [Configuration] group (or at the end)
    lines += ["", header]
    start = len(lines) - 1
end = start + 1
while end < len(lines) and not lines[end].startswith("["): end += 1
body = [l for l in lines[start + 1:end] if l and l.split("=", 1)[0] not in want]
body += ["%s=%s" % (k, v) for k, v in want.items()]
lines = lines[:start + 1] + body + [""] + lines[end:]

with open(path, "w", encoding="utf-8") as f:
    f.write("\n".join(lines))
print("clock", clock, "visualizer", vis, "containment", cont, "->", geo)

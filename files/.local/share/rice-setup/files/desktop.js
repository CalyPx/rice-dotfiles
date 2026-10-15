// Desktop widgets: big clock top-left; audio visualizer as a borderless strip along the bottom edge. Re-running is safe.
var d = desktops()[0];
var sw = 1920, sh = 1200;
try { var sg = screenGeometry(0); sw = sg.width; sh = sg.height; } catch (e) {}
var out = "screen " + sw + "x" + sh + "\n";

// remove old clock, music box and visualizer; they are re-added below with the right geometry
var ids = d.widgetIds;
for (var i = 0; i < ids.length; i++) {
  var wd = d.widgetById(ids[i]);
  if (wd && (wd.type == "org.kde.plasma.digitalclock" || wd.type == "org.kde.plasma.mediacontroller" || wd.type == "luisbocanegra.audio.visualizer")) { wd.remove(); }
}

var clk = d.addWidget("org.kde.plasma.digitalclock", 90, 100, 520, 230);
try {
  clk.currentConfigGroup = ["Appearance"];
  clk.writeConfig("showDate", "true");
  clk.writeConfig("dateFormat", "longDate");
  clk.writeConfig("use24hFormat", "2");
  clk.writeConfig("autoFontAndSize", "false");
  clk.writeConfig("fontFamily", "JetBrainsMono Nerd Font");
  clk.writeConfig("fontStyleName", "Bold");
  clk.writeConfig("fontSize", "72");
} catch (e) { out += "clock config failed; "; }
out += "clock at " + clk.geometry.x + "," + clk.geometry.y + " " + clk.geometry.width + "x" + clk.geometry.height + "\n";

// audio visualizer: full width, ~170px tall, flush with the bottom edge, no box
var h = 170;
var v = d.addWidget("luisbocanegra.audio.visualizer", 0, sh - h, sw, h);
try {
  v.currentConfigGroup = ["General"];
  v.writeConfig("desktopWidgetBg", "0");
  v.writeConfig("barCount", "110");
  v.writeConfig("barWidth", "4");
  v.writeConfig("barGap", "4");
  v.writeConfig("roundedBars", "true");
} catch (e) { out += "visualizer config failed; "; }
out += "visualizer at " + v.geometry.x + "," + v.geometry.y + " " + v.geometry.width + "x" + v.geometry.height + "\n";
print(out);
out;

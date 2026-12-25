// Swaps the plain desktop clock for the lantern clock (right of the gate) and adds the visualizer along the bottom.
var d = null, ds = desktops(), out = "";
for (var i = 0; i < ds.length; i++) if (ds[i].screen == 0) d = ds[i];
if (d) {
  var g = screenGeometry(0);
  var c = d.addWidget("rice.lantern.clock", g.width - 736, 96, 640, 300);
  if (c) {
    out += " clock:ok";
    var ids = d.widgetIds;
    for (var k = 0; k < ids.length; k++) {
      var w = d.widgetById(ids[k]);
      if (!w || w.id == c.id) continue;
      if (w.type == "org.kde.plasma.digitalclock" || w.type == "rice.lantern.clock" || w.type == "luisbocanegra.audio.visualizer") w.remove();
    }
  }
  var h = 130, v = d.addWidget("luisbocanegra.audio.visualizer", 0, g.height - h, g.width, h);
  if (v) {
    v.currentConfigGroup = ["General"];
    v.writeConfig("desktopWidgetBg", "0"); v.writeConfig("barCount", "240"); v.writeConfig("barWidth", "3");
    v.writeConfig("barGap", "5"); v.writeConfig("roundedBars", "true");
    v.writeConfig("barColors", JSON.stringify({ sourceType: 2, alpha: 0.85, smoothGradient: true, colorsOrientation: 0, list: ["#f0c274", "#a0a9e6", "#70c6d8", "#66a8dc"] }));
    v.reloadConfig(); out += " visualizer:ok";
  }
}
print(out);

// Run by install.sh inside plasmashell. Only touches the wallpaper and the visualizer widget.
var ds = desktops(), out = "";
for (var i = 0; i < ds.length; i++) {
  var d = ds[i];
  if (d.screen < 0) continue;
  var id = "luisbocanegra.smart.video.wallpaper.reborn";
  d.wallpaperPlugin = id;
  d.currentConfigGroup = ["Wallpaper", id, "General"];
  d.writeConfig("VideoUrls", JSON.stringify([{ filename: "@VIDEO@", enabled: true, duration: 0, customDuration: 0, playbackRate: 0, alternativePlaybackRate: 0, loop: true }]));
  d.writeConfig("PauseMode", 0);            // pause behind maximized / fullscreen windows
  d.writeConfig("BatteryPausesVideo", true);
  d.writeConfig("PauseBatteryLevel", 100);  // pause whenever running on battery
  d.writeConfig("MuteMode", 5);
  d.writeConfig("FillMode", 2);
  d.writeConfig("BackgroundColor", "#0c0d0f");
  d.reloadConfig();
  if (d.screen == 0) {
    var ids = d.widgetIds;
    for (var k = 0; k < ids.length; k++) {
      var w = d.widgetById(ids[k]);
      if (w && w.type == "luisbocanegra.audio.visualizer") w.remove();
    }
    var g = screenGeometry(0), h = 170;
    var v = d.addWidget("luisbocanegra.audio.visualizer", 0, g.height - h, g.width, h);
    if (v) {
      v.currentConfigGroup = ["General"];
      v.writeConfig("desktopWidgetBg", "0"); v.writeConfig("barCount", "240");
      v.writeConfig("barWidth", "3"); v.writeConfig("barGap", "5"); v.writeConfig("roundedBars", "true");
      v.writeConfig("barColors", JSON.stringify({ sourceType: 0, custom: "#dcdee2", alpha: 0.8 }));
      v.reloadConfig(); out += " visualizer:ok";
    }
  }
  out += " wallpaper:" + d.wallpaperPlugin;
}
print(out);

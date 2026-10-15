// Minimal floating top bar: workspaces | (empty) | tray + clock. No app icons, no launcher button.
// Hides only when a window covers it; slides back in when the cursor hits the top edge.
// Old panels are removed only after the new one is built.
var old = panels();
var p = new Panel();
p.location = "top";
p.height = 32;
try { p.floating = true; } catch (e) {}
try { p.lengthMode = "fill"; } catch (e) {}
try { p.alignment = "center"; } catch (e) {}
try { p.hiding = "dodgewindows"; if (p.hiding != "dodgewindows") { p.hiding = "windowscover"; } } catch (e) {}

try { p.opacity = "translucent"; } catch (e) {}

// Full-screen app dashboard: press the Super key alone to open it (apps, search, power buttons)
var dash = p.addWidget("org.kde.plasma.kickerdash");
try { dash.currentConfigGroup = ["General"]; dash.writeConfig("icon", "view-app-grid-symbolic"); } catch (e) {}

var pager = p.addWidget("org.kde.plasma.pager");
try { pager.currentConfigGroup = ["General"]; pager.writeConfig("displayedText", "None"); pager.writeConfig("showWindowIcons", "false"); } catch (e) {}

p.addWidget("org.kde.plasma.panelspacer");
p.addWidget("org.kde.plasma.systemtray");
var clock = p.addWidget("org.kde.plasma.digitalclock");
try { clock.currentConfigGroup = ["Appearance"]; clock.writeConfig("showDate", "false"); clock.writeConfig("use24hFormat", "2"); } catch (e) {}

for (var i = 0; i < old.length; i++) { try { old[i].remove(); } catch (e) {} }

const $ = id => document.getElementById(id);

function tick() {
  const now = new Date();
  $("clock").textContent = String(now.getHours()).padStart(2, "0") + ":" + String(now.getMinutes()).padStart(2, "0");
  $("date").textContent = `${now.toLocaleDateString("en", { weekday: "long" })} ${now.getDate()} ${now.toLocaleDateString("en", { month: "long" })}`.toLowerCase();
}
tick();
setInterval(tick, 1000);

const starters = "github https://github.com/CalyPx\nyoutube https://www.youtube.com\nmail https://mail.google.com\nclaude https://claude.ai";
let saved = starters;
try { saved = localStorage.getItem("links") ?? starters; } catch {}

function parse(text) {
  return text.split("\n").map(line => {
    const m = line.trim().match(/^(.*?)\s+(\S+)$/);
    if (!m) return null;
    try { const url = new URL(/^[a-z]+:\/\//i.test(m[2]) ? m[2] : "https://" + m[2]); return /^https?:$/.test(url.protocol) ? { name: m[1], url: url.href } : null; } catch { return null; }
  }).filter(Boolean);
}
function draw() {
  $("links").replaceChildren(...parse(saved).map(({ name, url }) => Object.assign(document.createElement("a"), { textContent: name, href: url })));
  const edit = Object.assign(document.createElement("button"), { textContent: "edit", type: "button" });
  edit.onclick = () => { $("list").value = saved; $("edit").showModal(); };
  $("links").append(edit);
}
draw();
$("edit").addEventListener("close", () => {
  if ($("edit").returnValue !== "save") return;
  saved = $("list").value;
  try { localStorage.setItem("links", saved); } catch {}
  draw();
});

// an address goes straight there, anything else is a search
$("find").addEventListener("submit", e => {
  const q = new FormData(e.target).get("q").trim();
  if (!q) return e.preventDefault();
  if (/^https?:\/\/\S+$/i.test(q)) { e.preventDefault(); location.href = q; }
  else if (/^localhost(:\d+)?(\/\S*)?$/i.test(q)) { e.preventDefault(); location.href = "http://" + q; }
  else if (/^[\w-]+(\.[\w-]+)*\.(com|org|net|io|dev|ai|app|edu|gov|np|co|me)(\/\S*)?$/i.test(q)) { e.preventDefault(); location.href = "https://" + q; }
});
// press / to jump to the search line
addEventListener("keydown", e => { if (e.key === "/" && !$("edit").open && document.activeElement?.name !== "q") { e.preventDefault(); $("find").q.focus(); } });

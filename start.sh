#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
export PORT

# Time every external setup/build/serve command for worker diagnostics.
timed() { /usr/bin/time -p "$@"; }

if [[ -f package.json ]]; then
  if [[ -f package-lock.json ]]; then
    timed npm ci --no-audit --no-fund
  else
    timed npm install --no-audit --no-fund
  fi
  if timed node -e "const p=require('./package.json'); process.exit(p.scripts?.build ? 0 : 1)"; then
    timed npm run build
  elif [[ ! -f dist/index.html && ! -f index.html ]]; then
    echo "package.json has no build script and no static index.html." >&2
    exit 1
  fi
fi

STATIC_DIR="$PROJECT_DIR/dist"
if [[ ! -f "$STATIC_DIR/index.html" && -f "$PROJECT_DIR/index.html" ]]; then
  STATIC_DIR="$PROJECT_DIR"
elif [[ ! -f "$PROJECT_DIR/index.html" && ! -f package.json ]]; then
  # This repository has no application source yet. Generate a self-contained,
  # offline playable sortie board as the static build artifact.
  timed mkdir -p "$STATIC_DIR"
  cat > "$STATIC_DIR/index.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="theme-color" content="#101619"><title>IRON TIDE — Field Operations</title>
<style>
:root{color-scheme:dark;--bg:#101619;--panel:#192225;--panel2:#202b2c;--line:#354342;--text:#e9e9dc;--muted:#9ca89c;--lime:#c8df8a;--orange:#dc8759;--blue:#87bac1;font-family:Inter,ui-sans-serif,system-ui,-apple-system,"Segoe UI",sans-serif}*{box-sizing:border-box}body{margin:0;background:radial-gradient(ellipse at 75% -10%,#34433b 0,transparent 36%),var(--bg);color:var(--text);min-height:100vh}button{font:inherit;color:inherit;cursor:pointer}.shell{max-width:1440px;margin:auto;padding:20px 34px 40px}.top{height:56px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line);margin-bottom:28px}.brand{display:flex;align-items:center;gap:12px;letter-spacing:.18em;font-size:13px;font-weight:800}.mark{width:26px;height:26px;border:1px solid var(--lime);color:var(--lime);display:grid;place-items:center;transform:rotate(45deg);font-size:12px}.mark span{transform:rotate(-45deg)}.topright{font:11px ui-monospace,monospace;color:var(--muted);letter-spacing:.1em}.topright b{color:var(--lime);font-weight:500}.layout{display:grid;grid-template-columns:minmax(0,1.5fr) minmax(300px,.8fr);gap:22px}.eyebrow{font:10px ui-monospace,monospace;color:var(--lime);letter-spacing:.2em;text-transform:uppercase}.hero{padding:24px 4px 20px}.hero h1{font-size:clamp(35px,5vw,63px);line-height:.98;letter-spacing:-.055em;margin:12px 0 15px;max-width:730px}.hero p{color:var(--muted);font-size:14px;line-height:1.6;max-width:630px;margin:0}.mission{position:relative;min-height:335px;overflow:hidden;border:1px solid var(--line);background:#273332}.mapbg{position:absolute;inset:0;background-image:linear-gradient(90deg,rgba(13,20,20,.96) 0%,rgba(13,20,20,.62) 49%,rgba(13,20,20,.12) 100%),linear-gradient(0deg,#101619 0%,transparent 55%),url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 800 440'%3E%3Cpath d='M40 60 160 30 205 90 300 72 350 145 475 110 490 40 620 68 680 22 770 90 735 190 790 250 670 290 630 390 505 340 430 405 320 350 240 410 190 300 80 275 120 190 20 145Z' fill='%234b5b4b'/%3E%3Cpath d='M80 120 190 140 270 105 350 160 450 140 520 200 650 150 710 225M70 245 190 215 270 270 390 230 470 305 570 255 700 315M205 50 245 140 220 210 300 330M510 80 490 170 550 240 500 340M640 65 600 145 660 220 610 335' fill='none' stroke='%2396a383' stroke-opacity='.25' stroke-width='2'/%3E%3Cpath d='M95 180Q200 100 310 175T535 170T710 225' fill='none' stroke='%23d1b16e' stroke-opacity='.65' stroke-width='2' stroke-dasharray='6 8'/%3E%3Ccircle cx='310' cy='175' r='8' fill='%23df8054'/%3E%3Ccircle cx='535' cy='170' r='6' fill='%23d1b16e'/%3E%3C/svg%3E");background-size:cover;background-position:center}.mapgrid{position:absolute;inset:0;background-image:linear-gradient(rgba(220,230,200,.035) 1px,transparent 1px),linear-gradient(90deg,rgba(220,230,200,.035) 1px,transparent 1px);background-size:34px 34px;mask-image:linear-gradient(90deg,#000,transparent 95%)}.missioninfo{position:relative;z-index:1;padding:26px;max-width:450px}.missioninfo h2{font-size:28px;letter-spacing:-.04em;margin:9px 0}.missioninfo p{font-size:13px;color:#b8c2b5;line-height:1.55}.tags{display:flex;gap:8px;flex-wrap:wrap;margin:18px 0}.tag{border:1px solid #536059;background:#17201fbd;color:#d9dfcf;padding:6px 9px;font:10px ui-monospace,monospace;letter-spacing:.08em}.primary,.secondary{padding:12px 16px;border:0;background:var(--lime);color:#18211c;font-weight:800;font-size:12px;letter-spacing:.06em;text-transform:uppercase}.primary:hover{background:#d9f0a3}.secondary{background:transparent;color:var(--text);border:1px solid var(--line)}.missionstats{display:flex;gap:24px;margin-top:22px;font:10px ui-monospace,monospace;color:var(--muted)}.missionstats b{display:block;color:var(--text);font-size:13px;font-weight:500;margin-top:5px}.side{display:flex;flex-direction:column;gap:18px}.card{background:linear-gradient(145deg,#202a2a,#182022);border:1px solid var(--line);padding:19px}.cardtitle{display:flex;justify-content:space-between;align-items:center;margin-bottom:16px;font-size:12px;font-weight:700;letter-spacing:.1em;text-transform:uppercase}.cardtitle small{font:10px ui-monospace,monospace;color:var(--muted)}.vehicle{border:1px solid transparent;padding:12px 11px;display:flex;gap:12px;align-items:center;cursor:pointer;transition:.15s}.vehicle:hover,.vehicle.active{border-color:#879b68;background:#29352f}.vehicle-icon{width:50px;height:42px;background:#303d37;display:grid;place-items:center;color:var(--lime);font:20px ui-monospace,monospace;clip-path:polygon(15% 0,100% 0,100% 80%,85% 100%,0 100%,0 15%)}.vehicle strong{display:block;font-size:12px;letter-spacing:.04em}.vehicle span{display:block;margin-top:4px;color:var(--muted);font:10px ui-monospace,monospace}.status{margin-left:auto;color:var(--lime);font:10px ui-monospace,monospace}.divider{height:1px;background:var(--line);margin:7px 0}.brief{display:grid;grid-template-columns:1fr 1fr;gap:13px}.brief div{color:var(--muted);font:10px ui-monospace,monospace}.brief b{display:block;color:var(--text);font-size:12px;font-weight:500;margin-top:5px}.bottom{display:grid;grid-template-columns:1.5fr .8fr;gap:22px;margin-top:22px}.campaign,.crew{background:var(--panel);border:1px solid var(--line);padding:19px}.missionlist{display:grid;grid-template-columns:repeat(3,1fr);gap:10px}.mini{padding:13px;background:#202a2a;border:1px solid var(--line);min-height:91px}.mini b{font-size:11px}.mini span{display:block;font:10px ui-monospace,monospace;color:var(--muted);margin-top:8px;line-height:1.5}.crewrow{display:flex;align-items:center;gap:10px;color:var(--muted);font-size:11px;margin:12px 0}.avatar{width:28px;height:28px;border-radius:50%;display:grid;place-items:center;background:#39453b;color:var(--lime);font-size:10px}.crewrow b{color:var(--text);font-weight:500;display:block;margin-bottom:3px}.crewrow em{margin-left:auto;font:10px ui-monospace,monospace;color:var(--lime);font-style:normal}.overlay{position:fixed;inset:0;background:#050909d9;z-index:5;display:none;place-items:center;padding:18px}.overlay.show{display:grid}.game{width:min(760px,100%);background:#172021;border:1px solid #59634d;box-shadow:0 20px 80px #000b;padding:24px}.gamehead{display:flex;justify-content:space-between;align-items:center}.gamehead h2{margin:7px 0;font-size:24px}.close{background:none;border:1px solid var(--line);padding:7px 10px}.field{position:relative;height:min(46vh,320px);min-height:220px;background:linear-gradient(180deg,#324542,#202e2f 68%,#3b4635);border:1px solid #526157;margin:17px 0;overflow:hidden;cursor:crosshair}.field:before,.field:after{content:"";position:absolute;left:8%;right:-10%;height:100px;border:1px solid #87937c44;border-radius:50%;transform:rotate(-8deg);top:35%}.field:after{left:34%;top:54%;transform:rotate(9deg)}.horizon{position:absolute;inset:0;background:linear-gradient(180deg,transparent 55%,#161d19a8 56%,transparent 57%)}.target{position:absolute;left:70%;top:43%;width:44px;height:34px;background:#d17a53;clip-path:polygon(7% 35%,45% 35%,55% 0,71% 0,69% 35%,96% 35%,100% 63%,70% 70%,60% 100%,47% 100%,48% 70%,12% 68%);filter:drop-shadow(0 0 9px #ed9869);transition:left .2s,top .2s}.target:after{content:""}.hud{display:flex;justify-content:space-between;color:var(--muted);font:11px ui-monospace,monospace}.hud b{color:var(--lime);font-weight:500}.result{display:none;color:var(--lime);padding:9px 0;font-size:13px}.gamehelp{font-size:12px;line-height:1.5;color:var(--muted)}@media(max-width:850px){.shell{padding:14px 16px 30px}.layout,.bottom{grid-template-columns:1fr}.side{display:grid;grid-template-columns:1fr 1fr;align-items:start}.mission{min-height:310px}.bottom{margin-top:18px}}@media(max-width:560px){.shell{padding:12px 12px 24px}.top{margin-bottom:14px;height:46px}.topright{display:none}.brand{letter-spacing:.13em}.brand>span{display:none}.layout{gap:12px}.hero{padding:16px 2px}.hero h1{font-size:39px}.hero p{font-size:12px}.mission{min-height:335px}.missioninfo{padding:19px}.missioninfo h2{font-size:25px}.side{display:flex;gap:12px}.card{padding:15px}.vehicle{padding:10px 5px}.missionstats{gap:16px}.bottom{gap:12px}.missionlist{grid-template-columns:1fr 1fr}.mini:last-child{display:none}.brief{gap:10px}.game{padding:17px}.field{height:250px}}
</style>
</head>
<body>
<div class="shell">
<header class="top"><div class="brand"><div class="mark"><span>✦</span></div> IRON TIDE <span style="color:var(--muted);font-weight:400">/ FIELD OPERATIONS</span></div><div class="topright"><b>● LOCAL COMMAND</b> &nbsp;·&nbsp; NO NETWORK REQUIRED</div></header>
<div class="layout"><main><section class="hero"><div class="eyebrow">Single-player tactical operations · Sector 08</div><h1>Every front<br>has a turning point.</h1><p>Lead a crew through a fractured borderland. Read the terrain, choose your machine, and bring everyone home. Your campaign moves with every decision.</p></section>
<section class="mission"><div class="mapbg"></div><div class="mapgrid"></div><div class="missioninfo"><div class="eyebrow">Recommended operation / 01</div><h2>Quiet Crossing</h2><p>A supply team missed its last check-in near the old floodway. Scout the crossing, disrupt the roadblock, then guide the convoy to friendly ground.</p><div class="tags"><span class="tag">GROUND · SOLO</span><span class="tag">OVERCAST / 16:40</span><span class="tag">EST. 12 MIN</span></div><button class="primary" id="launch">Begin sortie&nbsp; ↗</button><div class="missionstats"><div>OBJECTIVES<b>03 / 03</b></div><div>THREAT LEVEL<b>MODERATE</b></div><div>REWARD<b>+240 XP</b></div></div></div></section></main>
<aside class="side"><section class="card"><div class="cardtitle">Choose your vehicle <small>HANGAR 04</small></div><div class="vehicle active" data-vehicle="Morrow K-4"><div class="vehicle-icon">▰</div><div><strong>MORROW K-4</strong><span>MEDIUM TANK · FLEXIBLE</span></div><div class="status">READY</div></div><div class="vehicle" data-vehicle="Sable S-9"><div class="vehicle-icon">✈</div><div><strong>SABLE S-9</strong><span>STRIKE AIRCRAFT · FAST</span></div><div class="status">READY</div></div><div class="vehicle" data-vehicle="Northwind P-2"><div class="vehicle-icon">⌁</div><div><strong>NORTHWIND P-2</strong><span>PATROL CRAFT · STEADY</span></div><div class="status">READY</div></div><div class="divider"></div><div class="brief"><div>CREW CONDITION<b>Fit for duty</b></div><div>FIELD SUPPLIES<b>Standard issue</b></div><div>DIFFICULTY<b>Field ready</b></div><div>LAST DEPLOYMENT<b>New assignment</b></div></div></section>
<section class="card"><div class="cardtitle">Mission brief <small>LIVE INTEL</small></div><div class="brief"><div>WEATHER<b>Low cloud / dry</b></div><div>VISIBILITY<b>Clear at range</b></div><div>FRIENDLIES<b>Convoy + 2 escorts</b></div><div>SUPPORT<b>On-call recovery</b></div></div></section></aside></div>
<div class="bottom"><section class="campaign"><div class="cardtitle">Campaign / The Shale Marches <small>CHAPTER 1 · 2/6</small></div><div class="missionlist"><div class="mini"><b>01 — Quiet Crossing</b><span>Recon · Escort<br>AVAILABLE NOW</span></div><div class="mini"><b>02 — High Water</b><span>Hold the bridge<br>UNLOCKS NEXT</span></div><div class="mini"><b>03 — Beacon Hill</b><span>Night recovery<br>STORY BRANCH</span></div></div></section><section class="crew"><div class="cardtitle">Your crew <small>4 ASSIGNED</small></div><div class="crewrow"><div class="avatar">AR</div><div><b>Ari Rook</b>Vehicle commander</div><em>STEADY</em></div><div class="crewrow"><div class="avatar">KM</div><div><b>Kei Morrow</b>Field mechanic</div><em>READY</em></div></section></div>
</div>
<div class="overlay" id="overlay" role="dialog" aria-modal="true" aria-labelledby="sortieTitle"><section class="game"><div class="gamehead"><div><div class="eyebrow">Field exercise / local simulation</div><h2 id="sortieTitle">Quiet Crossing</h2></div><button class="close" id="close" aria-label="Close sortie">✕</button></div><div class="hud"><span>VEHICLE <b id="vehicleName">MORROW K-4</b></span><span>CONTACTS <b id="score">0 / 3</b></span><span>HULL <b>100%</b></span></div><div class="field" id="field" aria-label="Click the marked targets in the field"><div class="horizon"></div><div class="target" id="target" role="button" aria-label="Marked hostile target"></div></div><div class="result" id="result">Area secure. Convoy route is open — mission complete.</div><div class="gamehelp" id="gamehelp">Click the marked contact to secure the approach. This short offline field exercise is a preview of the operation.</div></section></div>
<script>
(()=>{const vehicles=[...document.querySelectorAll('.vehicle')];let selected='MORROW K-4',score=0;const overlay=document.getElementById('overlay'),target=document.getElementById('target'),field=document.getElementById('field');function launch(){score=0;document.getElementById('score').textContent='0 / 3';document.getElementById('result').style.display='none';document.getElementById('gamehelp').style.display='block';target.style.display='block';target.style.left='70%';target.style.top='43%';document.getElementById('vehicleName').textContent=selected;overlay.classList.add('show')}vehicles.forEach(v=>v.addEventListener('click',()=>{vehicles.forEach(x=>x.classList.remove('active'));v.classList.add('active');selected=v.dataset.vehicle.toUpperCase()}));document.getElementById('launch').addEventListener('click',launch);document.getElementById('close').addEventListener('click',()=>overlay.classList.remove('show'));overlay.addEventListener('click',e=>{if(e.target===overlay)overlay.classList.remove('show')});target.addEventListener('click',e=>{e.stopPropagation();if(score>=3)return;score++;document.getElementById('score').textContent=score+' / 3';if(score===3){target.style.display='none';document.getElementById('result').style.display='block';document.getElementById('gamehelp').style.display='none';return}target.style.left=(15+Math.random()*65)+'%';target.style.top=(22+Math.random()*58)+'%'});document.addEventListener('keydown',e=>{if(e.key==='Escape')overlay.classList.remove('show')});})();
</script>
</body></html>
HTML
fi

if [[ ! -f "$STATIC_DIR/index.html" ]]; then
  echo "Static build output has no index.html: $STATIC_DIR" >&2
  exit 1
fi

# Publish worker metadata outside the source tree; the built files stay in PROJECT_DIR.
WEB_META_DIR="${OPENCODE_WEB_DIR:-${RUNNER_TEMP:-/tmp}/omgithub-web}"
timed mkdir -p "$WEB_META_DIR"
timed node -e 'const fs=require("node:fs"); const path=require("node:path"); fs.writeFileSync(process.argv[1], JSON.stringify({project:process.argv[2],directory:process.argv[3]}))' \
  "$WEB_META_DIR/deployment-output.json" "$PROJECT_DIR" "$STATIC_DIR"

# Serve the built static directory in the foreground so the launcher owns its lifecycle.
/usr/bin/time -p node - "$STATIC_DIR" <<'NODE'
const http = require('node:http')
const fs = require('node:fs')
const path = require('node:path')
const root = path.resolve(process.argv[2])
const mime = { '.html':'text/html; charset=utf-8', '.css':'text/css; charset=utf-8', '.js':'text/javascript; charset=utf-8', '.svg':'image/svg+xml', '.png':'image/png', '.jpg':'image/jpeg', '.json':'application/json' }
const server = http.createServer((req, res) => {
  let pathname
  try { pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname) } catch { res.writeHead(400).end('Bad request'); return }
  const file = path.resolve(root, '.' + pathname)
  if (file !== root && !file.startsWith(root + path.sep)) { res.writeHead(403).end('Forbidden'); return }
  const target = pathname.endsWith('/') ? path.join(file, 'index.html') : file
  fs.readFile(target, (error, data) => {
    if (error) { res.writeHead(404, { 'Content-Type':'text/plain; charset=utf-8' }).end('Not found'); return }
    res.writeHead(200, { 'Content-Type':mime[path.extname(target)] || 'application/octet-stream', 'Cache-Control':'no-store' })
    res.end(data)
  })
})
server.listen(Number(process.env.PORT || 3000), '0.0.0.0', () => console.log(`Static preview ready on ${process.env.PORT || 3000}; ${root}`))
for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => server.close(() => process.exit(0)))
NODE

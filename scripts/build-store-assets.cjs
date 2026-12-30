// Reproducible, code-native store layouts. Raw Android captures stay untouched.
const fs = require('fs');
const path = require('path');
const { Resvg } = require('../.tools/node_modules/@resvg/resvg-js');
const root = path.resolve(__dirname, '..');
const out = path.join(root,'play_store');
const sources = path.join(out,'sources');
fs.mkdirSync(sources,{recursive:true});
const uri = file => 'data:image/png;base64,'+fs.readFileSync(path.join(root,file)).toString('base64');
const esc = s => s.replaceAll('&','&amp;').replaceAll('<','&lt;');
const base = (w,h,inside) => `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}"><defs><pattern id="dots" width="44" height="44" patternUnits="userSpaceOnUse"><circle cx="2" cy="2" r="1.5" fill="#253622"/></pattern><linearGradient id="bg" x2="1" y2="1"><stop stop-color="#101a12"/><stop offset="1" stop-color="#070e0a"/></linearGradient><filter id="shadow" x="-30%" y="-15%" width="160%" height="150%"><feDropShadow dx="0" dy="20" stdDeviation="20" flood-color="#000" flood-opacity=".5"/></filter></defs><rect width="${w}" height="${h}" fill="url(#bg)"/><rect width="${w}" height="${h}" fill="url(#dots)"/>${inside}</svg>`;
function screenshot(file,x,y,w,h){return `<svg x="${x}" y="${y}" width="${w}" height="${h}" viewBox="0 120 1080 2200" preserveAspectRatio="xMidYMid meet"><image href="${uri(file)}" width="1080" height="2392"/></svg>`;}
function save(name,svg){fs.writeFileSync(path.join(sources,name+'.svg'),svg);const rendered = new Resvg(svg,{font:{loadSystemFonts:true}}).render();fs.writeFileSync(path.join(out,name+'.png'),rendered.asPng());}
const cards = [
 ['01-pocket-arcade','02-classic.png','SNAKE.','BACK IN YOUR HANDS.','Tactile D-pad. Pure arcade instinct.'],
 ['02-time-attack','03-time-attack.png','60 SECONDS.','MAKE THEM COUNT.','Race the clock in Time Attack.'],
 ['03-maze','04-maze.png','FIND YOUR LINE.','DODGE THE GARDEN.','Tight turns. Garden obstacles. Maze mode.'],
 ['04-five-modes','01-home.png','FIVE MODES.','ONE MORE RUN.','Classic / Infinity / Time Attack / Zen / Maze'],
 ['05-statistics','05-statistics.png','CHASE YOUR','PERSONAL BEST.','Saved scores, play statistics and recent runs.'],
 ['06-palettes','06-themes.png','YOUR ARCADE.','YOUR ATMOSPHERE.','Neon, Amber and Ice arena palettes.'],
];
for(let i=0;i<cards.length;i++){
 const [name,shot,l1,l2,sub]=cards[i];
 const body=`<path d="M-80 1530H100V1730H980V1880H1160" fill="none" stroke="#b6f23f" stroke-width="28" opacity=".13"/><text x="72" y="77" font-family="Consolas" font-size="23" letter-spacing="6" fill="#b6f23f">SNEK / POCKET ARCADE</text><text x="1008" y="77" text-anchor="end" font-family="Consolas" font-size="22" fill="#91a783">0${i+1}</text><text x="72" y="185" font-family="Segoe UI" font-weight="900" font-size="76" letter-spacing="-3" fill="#f2f8e9">${esc(l1)}</text><text x="72" y="275" font-family="Segoe UI" font-weight="900" font-size="76" letter-spacing="-3" fill="#b6f23f">${esc(l2)}</text><text x="74" y="333" font-family="Segoe UI" font-size="28" fill="#b7c7ac">${esc(sub)}</text><rect x="178" y="380" width="724" height="1475" rx="8" fill="#172516" filter="url(#shadow)"/>${screenshot('screenshots/'+shot,180,382,720,1467)}<text x="540" y="1892" text-anchor="middle" font-family="Consolas" font-size="18" letter-spacing="4" fill="#91a783">EAT. GROW. SURVIVE. REPEAT.</text>`;
 save(name,base(1080,1920,body));
}
save('feature-graphic-1024x500',base(1024,500,`<path d="M610 -30V100H970V190H650V410H1050" fill="none" stroke="#b6f23f" stroke-width="38" opacity=".14"/><text x="62" y="85" font-family="Consolas" font-size="23" letter-spacing="5" fill="#b6f23f">SNEK / POCKET ARCADE</text><text x="57" y="199" font-family="Segoe UI" font-weight="900" font-size="92" letter-spacing="-4" fill="#f2f8e9">Eat. Grow.</text><text x="57" y="295" font-family="Segoe UI" font-weight="900" font-size="92" letter-spacing="-4" fill="#b6f23f">One more go.</text><text x="62" y="362" font-family="Segoe UI" font-size="25" fill="#b7c7ac">Retro Snake. Five ways to play.</text><text x="62" y="407" font-family="Consolas" font-size="17" letter-spacing="2" fill="#91a783">D-PAD CONTROL / OFFLINE ARCADE</text>${screenshot('screenshots/04-maze.png',760,32,220,448)}`));
console.log('Exported six 1080x1920 posters and a 1024x500 feature graphic.');

// Google Play requires screenshot/feature PNGs without an alpha channel.
const {spawnSync} = require('node:child_process');
const conversion = spawnSync('python', ['-c', 'from pathlib import Path; from PIL import Image; [(lambda im,p: im.convert("RGB").save(p,optimize=True))(Image.open(p),p) for p in Path("play_store").glob("*.png") if p.name != "app-icon-512.png"]'], {cwd:root,encoding:'utf8'});
if(conversion.status !== 0) throw new Error(conversion.stderr);

<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>Wishing Note</title>
<meta name="claude:search" content="Wishing Note is a greeting card maker for birthdays, anniversaries and other wishes with a liquid glass look. Write lines or ask the AI in your chosen language, add photos, stickers and a tune, then share a link or download a picture or video.">
<link href="https://fonts.googleapis.com/css2?family=Atma:wght@500&family=Baloo+Da+2:wght@600&family=Galada&family=Hind+Siliguri:wght@400;600&family=Mina:wght@700&family=Tiro+Bangla&display=swap" rel="stylesheet">
<style>
:root{color-scheme:dark;--a:#ff5fa2;--b:#5b5bff;box-sizing:border-box;padding:env(safe-area-inset-top,0) 0 env(safe-area-inset-bottom,0)}
*{box-sizing:inherit}
body{margin:0;min-height:100vh;color:#fff;font:16px/1.5 'Hind Siliguri',sans-serif;background:radial-gradient(circle at 15% 10%,var(--a),transparent 45%),radial-gradient(circle at 90% 80%,var(--b),transparent 50%),#171033;background-attachment:fixed}
main{max-width:900px;margin:auto;padding:16px;display:flex;flex-wrap:wrap;gap:16px;justify-content:center}
h1{width:100%;margin:0;font:400 2.2rem Galada,cursive;text-align:center}
canvas{width:min(100%,360px);aspect-ratio:9/16;border-radius:28px;align-self:start}
section{flex:1 1 320px;display:grid;gap:10px;align-content:start}
.g{background:#ffffff1c;border:1px solid #ffffff55;border-radius:22px;padding:14px;backdrop-filter:blur(18px) saturate(1.6);box-shadow:inset 0 1px 1px #fff8,0 10px 30px #0003;display:grid;gap:8px}
input,textarea,select,button{font:inherit;color:#fff;background:#0004;border:1px solid #fff5;border-radius:14px;padding:9px 12px;width:100%;min-width:0}
option{color:#000}button{cursor:pointer;background:#fff3;font-weight:600}button:disabled{opacity:.5}
.r{display:flex;gap:8px}input[type=color]{height:42px;padding:4px}
#msg{margin:0;min-height:1.5em;white-space:pre-wrap}
.view #edit{display:none}#again{display:none}.view #again{display:block;flex-basis:100%;max-width:360px}
h2{margin:0;font-size:1.05rem}label{display:grid;gap:3px;flex:1;min-width:120px}small{opacity:.85;font-size:.85rem;line-height:1.35}
</style></head><body>
<main>
<h1>Wishing Note</h1>
<canvas id="c" width="720" height="1280" aria-label="Wish preview"></canvas>
<section id="edit">
<div class="g"><h2>1. AI assistant: writes the note for you</h2>
<label><b>Note language</b><small>Which language should the note be written in: Bangla, English or another?</small><select id="lang"></select></label>
<label><b>Other language</b><small>Fill this only if you chose “Other” above.</small><input id="other" placeholder="e.g. Japanese"></label>
<label><b>Your feelings</b><small>Say who it is for and what you want to tell them.</small><textarea id="feel" rows="3" placeholder="e.g. My best friend’s birthday. We argued and I miss her."></textarea></label>
<label><b>Occasion</b><small>What you are wishing for.</small><select id="occ"></select></label>
<label><b>Relationship</b><small>Who this person is to you.</small><select id="rel"></select></label>
<label><b>How you address them</b><small>Sets the tone in Bangla and similar languages.</small><select id="form"></select></label>
<button id="ask">Write my note with AI</button>
<p id="guide"></p>
</div>
<div class="g"><h2>2. Your words and photos</h2>
<label><b>Heading</b><small>The big title at the top of the note.</small><input id="title" value="Happy Birthday!"></label>
<label><b>Note lines</b><small>Each line appears one after another.</small><textarea id="notes" rows="5">Today is all about you
You make life brighter
Keep smiling, always</textarea></label>
<label><b>Your name</b><small>Shown at the bottom so they know who sent it.</small><input id="from"></label>
<label><b>Photos</b><small>Add up to 10 pictures to show in the note.</small><input id="files" type="file" accept="image/*" multiple></label>
</div>
<div class="g"><h2>3. Look</h2>
<label><b>Theme</b><small>Ready-made background colors.</small><select id="theme"></select></label>
<label><b>Font style</b><small>The lettering used on the note.</small><select id="font"></select></label>
<div class="r"><label><b>Color 1</b><small>Top color.</small><input id="c1" type="color"></label>
<label><b>Color 2</b><small>Bottom color.</small><input id="c2" type="color"></label>
</div>
<label><b>Glass strength</b><small>How solid the glass card looks.</small><input id="glass" type="range" min="5" max="45" value="18"></label>
<label><b>Effect</b><small>What floats or falls across the screen.</small><select id="effect"></select></label>
<label><b>Sticker set</b><small>Pick a mood for the stickers.</small><select id="pack"></select></label>
<label><b>Your stickers</b><small>Type your own emoji, separated by spaces.</small><input id="stickers" value="🎂 🎈 🎁 ✨ 💖 🌸"></label>
</div>
<div class="g"><h2>4. Music</h2>
<label><b>Background tune</b><small>Plays with the note and goes into the link and video.</small><select id="song"></select></label>
</div>
<div class="g"><h2>5. Send it</h2>
<small>Make a link to share the animated note.</small><button id="link">Create wish link</button>
<small>Save one still picture of the note.</small><button id="png">Download picture</button>
<small>Record the animation as a video file.</small><button id="vid">Make video</button>
</div>
</section>
<p id="msg" role="status"></p>
<div class="r" style="flex-basis:100%;max-width:360px"><button id="play">🎵 Play tune</button><span id="fps" title="Animation speed" style="white-space:nowrap;align-self:center"></span></div>
<button id="again">Make your own wish</button>
</main>
<script>
const $=id=>document.getElementById(id),cv=$('c'),x=cv.getContext('2d');
const themes=[['Rose','#ff5fa2','#5b5bff'],['Ocean','#00c2b8','#2356e8'],['Sunset','#ff8a3d','#b32f8f'],['Night','#6a4cff','#0b7a9e']];
const fonts=['Hind Siliguri','Galada','Baloo Da 2','Atma','Mina','Tiro Bangla'];
const effects={confetti:'Confetti',hearts:'Hearts',balloons:'Balloons',sparkles:'Sparkles'};
themes.forEach((t,i)=>$('theme').add(new Option(t[0],i)));
fonts.forEach(f=>$('font').add(new Option(f,f)));
for(const k in effects)$('effect').add(new Option(effects[k],k));
const keys=['title','notes','from','font','c1','c2','glass','effect','stickers','occ','rel','form','song','lang','other'];
let photos=[],imgs=[],start=performance.now();
const say=t=>$('msg').textContent=t;
['Bangla','English','Hindi','Urdu','Arabic','Other'].forEach(v=>$('lang').add(new Option(v,v)));
const restart=()=>start=performance.now();
function paint(){document.documentElement.style.setProperty('--a',$('c1').value);document.documentElement.style.setProperty('--b',$('c2').value);
 document.fonts.load('40px "'+$('font').value+'"','আ').catch(()=>{})}
function theme(i){const t=themes[i]||themes[0];$('theme').value=i;$('c1').value=t[1];$('c2').value=t[2];paint()}
theme(0);
$('theme').onchange=e=>theme(+e.target.value);
$('edit').addEventListener('input',e=>{if(e.target.id!=='theme')paint()});
const load=src=>new Promise((ok,no)=>{const i=new Image();i.onload=()=>ok(i);i.onerror=no;i.src=src});
$('files').onchange=async e=>{try{const out=[];for(const f of [...e.target.files].slice(0,10)){
  const u=URL.createObjectURL(f),i=await load(u),k=Math.min(1,640/Math.max(i.width,i.height)),c=document.createElement('canvas');
  c.width=i.width*k;c.height=i.height*k;c.getContext('2d').drawImage(i,0,0,c.width,c.height);URL.revokeObjectURL(u);out.push(c.toDataURL('image/jpeg',.7))}
 photos=out;imgs=await Promise.all(out.map(load));restart()}catch{say('Could not read that photo. Use a JPG or PNG.')}};

const lines=()=>$('notes').value.split('\n').map(s=>s.trim()).filter(Boolean);
const fill=(id,arr)=>arr.forEach(v=>$(id).add(new Option(v,v)));
fill('occ',['Birthday','Anniversary','Eid / festival','Congratulations','Sorry','Missing you']);
fill('rel',['Friend','Brother','Sister','Mother','Father','Life partner','Loved one','Teacher','Colleague','Someone else']);
fill('form',['Tumi (warm)','Tui (very close)','Apni (respectful)']);
const packs={'Happy':'🎂 🎈 🎉 🥳 🎁 ✨','Love':'❤️ 💖 💌 😘 💞 🌹','Flowers':'🌸 🌷 🌻 🌺 💐 🦋','Cute':'🧸 🍓 🐣 🎀 🍭 ☁️','Night sky':'🌙 ⭐ 🌌 💫 🪐 ✨','Festival':'🌙 🕌 🎇 🪔 🍬 🎊'};
fill('pack',Object.keys(packs));
$('pack').onchange=e=>$('stickers').value=packs[e.target.value];

const tunes=[['Happy Birthday',100,'triangle'],['Soft Love',76,'sine','02432024'],['Flower Garden',104,'triangle','01234543'],['Moonlit Night',66,'sine','43204310'],['Sweet Memory',80,'sine','23420120'],['Festive Joy',132,'square','02450542'],['Rainy Day',88,'triangle','54342321'],['Lullaby',60,'sine','21021432'],['Friendship',116,'triangle','03524135'],['Dream',72,'sine','05354520'],['Sparkling Party',140,'square','55305420'],['Morning Light',92,'triangle','01243575']];
tunes.forEach((t,i)=>$('song').add(new Option('🎵 '+t[0],i)));
let ac,out,rec,timer;
function stopSong(){clearInterval(timer);timer=0;if(out)out.disconnect();out=null;$('play').textContent='🎵 Play tune'}
function startSong(){stopSong();ac=ac||new AudioContext();ac.resume();rec=rec||ac.createMediaStreamDestination();out=ac.createGain();out.connect(ac.destination);out.connect(rec);
 const n=+$('song').value||0,t=tunes[n],beat=60/t[1],seq=n?[...t[3]].map(d=>[0,2,4,7,9,12,14,16][+d]):[7,7,9,7,12,11,7,7,9,7,14,12,7,7,19,16,12,11,9,17,17,16,12,14,12];
 let i=0,when=ac.currentTime+.05;
 const tick=()=>{while(when<ac.currentTime+.4){const o=ac.createOscillator(),g=ac.createGain();o.type=t[2];o.frequency.value=261.63*2**(seq[i++%seq.length]/12);g.gain.setValueAtTime(0,when);g.gain.linearRampToValueAtTime(t[2]==='square'?.05:.18,when+.03);g.gain.exponentialRampToValueAtTime(.001,when+beat*1.4);o.connect(g);g.connect(out);o.start(when);o.stop(when+beat*1.5);when+=beat}};
 tick();timer=setInterval(tick,100);$('play').textContent='⏸ Stop tune'}
$('play').onclick=()=>timer?stopSong():(startSong(),restart());
$('song').onchange=startSong;

const SLIDE=4.2,count=()=>Math.max(1,lines().length,imgs.length);
const rnd=n=>Math.abs(Math.sin(n*91.7)*43758.5)%1;
const make=(w,h,f)=>{const c=document.createElement('canvas');c.width=w;c.height=h;f(c.getContext('2d'));return c};
const glow=make(256,256,g=>{const r=g.createRadialGradient(128,128,0,128,128,128);r.addColorStop(0,'#fff8');r.addColorStop(1,'#fff0');g.fillStyle=r;g.fillRect(0,0,256,256)});
const cache={};
const sprite=e=>cache[e]||(cache[e]=make(96,96,g=>{g.font='72px serif';g.textAlign='center';g.textBaseline='middle';g.fillText(e,48,52)}));
const put=(e,px,py,sz,rot=0)=>{x.save();x.translate(px,py);x.rotate(rot);x.drawImage(sprite(e),-sz/2,-sz/2,sz,sz);x.restore()};
let base,baseKey;
function bg(t){const k=$('c1').value+$('c2').value;if(k!==baseKey){baseKey=k;base=make(72,128,g=>{const l=g.createLinearGradient(0,0,72,128);l.addColorStop(0,$('c1').value);l.addColorStop(1,$('c2').value);g.fillStyle=l;g.fillRect(0,0,72,128)})}
 x.drawImage(base,0,0,720,1280);for(let i=0;i<4;i++)x.drawImage(glow,360+Math.sin(t*.4+i*2)*300-330,640+Math.cos(t*.3+i*1.7)*520-330,660,660)}
function box(a,b,w,h,r){x.beginPath();x.moveTo(a+r,b);x.arcTo(a+w,b,a+w,b+h,r);x.arcTo(a+w,b+h,a,b+h,r);x.arcTo(a,b+h,a,b,r);x.arcTo(a,b,a+w,b,r);x.closePath()}
const ease=v=>1-Math.pow(1-Math.max(0,Math.min(1,v)),4);
function words(text,size,y,max,age){const font=$('font').value;let rows;do{x.font=size+'px "'+font+'",sans-serif';rows=[''];for(const w of text.split(' ')){const n=rows[rows.length-1],m=n?n+' '+w:w;if(x.measureText(m).width>540&&n)rows.push(w);else rows[rows.length-1]=m}size-=4}while(rows.length*size*1.45>max&&size>20);
 const gap=x.measureText(' ').width,alpha=x.globalAlpha;let k=0;
 rows.forEach((row,r)=>{let px=360-x.measureText(row).width/2;const py=y+(r-(rows.length-1)/2)*size*1.45;
  for(const w of row.split(' ')){const e=ease((age-k++*.12)*1.6),len=x.measureText(w).width;x.globalAlpha=alpha*e;x.save();x.translate(px+len/2,py+(1-e)*50);x.rotate((1-e)*.25);x.fillStyle='#0006';x.fillText(w,2,3);x.fillStyle='#fff';x.fillText(w,0,0);x.restore();px+=len+gap}});
 x.globalAlpha=alpha}
function draw(t){
 bg(t);x.save();box(50,130,620,1020,70);x.clip();x.translate(360,640);x.scale(1.18,1.18);x.translate(-360,-640);bg(t+.6);x.restore();
 box(50,130,620,1020,70);x.fillStyle='rgba(255,255,255,'+$('glass').value/100+')';x.fill();x.lineWidth=3;x.strokeStyle='#ffffffaa';x.stroke();
 x.save();x.clip();x.translate((t*260)%2000-600,640);x.rotate(.4);x.fillStyle='#ffffff14';x.fillRect(0,-800,90,1600);x.restore();
 const n=Math.floor(t/SLIDE),i=n%count(),age=t%SLIDE,e=ease(age/1.3),leave=Math.max(0,(age-SLIDE+.6)/.6),img=imgs.length&&imgs[i%imgs.length];
 x.textAlign='center';x.textBaseline='middle';x.fillStyle='#fff';
 words($('title').value,76,245,170,t);
 if(img){const s=430,m=Math.min(img.width,img.height),mode=n%3,d=1-e;x.save();x.translate(360,590);x.globalAlpha=1-leave;
  if(mode===0){x.translate(Math.cos(d*7)*d*420,Math.sin(d*7)*d*420);x.rotate(d*6);x.scale(.3+.7*e,.3+.7*e)}
  else if(mode===1){x.scale(Math.max(.02,Math.abs(Math.cos(d*9.42))),1);x.translate(0,d*200)}
  else{x.translate(0,-d*800);x.rotate(Math.sin(age*5)*.35*Math.exp(-age*1.6))}
  x.rotate((i%2?1:-1)*.05+leave*.6);x.translate(leave*500,0);
  x.fillStyle='#0004';x.fillRect(-s/2-6,-s/2-6,s+40,s+90);x.fillStyle='#fff';x.fillRect(-s/2-22,-s/2-22,s+44,s+90);
  x.drawImage(img,(img.width-m)/2,(img.height-m)/2,m,m,-s/2,-s/2,s,s);put('💖',0,s/2+34,48);x.restore()}
 const l=lines();x.save();x.globalAlpha=1-leave;words(l.length?l[i%l.length]:'',52,img?965:660,img?180:500,age-.4);x.restore();
 x.fillStyle='#fff';if($('from').value){x.font='34px "'+$('font').value+'"';x.fillText('— '+$('from').value,360,1095,540)}
 const st=$('stickers').value.split(/\s+/).filter(Boolean);if(st.length){
  for(let k=0;k<8;k++){const q=t*.22+k*.785,z=1+Math.sin(t*2+k)*.15;put(st[k%st.length],360+Math.cos(q)*318,640+Math.sin(q)*560,76*z,Math.sin(t+k)*.3)}
  if(age<1.4)for(let k=0;k<10;k++){const q=k*.628+n,r=80+ease(age/1.4)*380;x.globalAlpha=1-age/1.4;put(st[k%st.length],360+Math.cos(q+age)*r,600+Math.sin(q+age)*r,48,age*3);x.globalAlpha=1}}
 const fx=$('effect').value,up=fx==='hearts'||fx==='balloons';
 for(let k=0;k<(fx==='balloons'?10:28);k++){const v=(rnd(k+1)+t*(.05+rnd(k+9)*.09))%1,px=rnd(k+3)*720+Math.sin(t+k)*35,py=(up?1-v:v)*1400-60;
  if(fx==='confetti'){x.save();x.translate(px,py);x.rotate(t*3+k);x.fillStyle=`hsl(${k*47} 95% 70%)`;x.fillRect(-8,-4,16,8*Math.cos(t*4+k));x.restore()}
  else{x.globalAlpha=fx==='sparkles'?Math.abs(Math.sin(t*3+k)):.85;put(fx==='hearts'?'💗':fx==='balloons'?'🎈':'✨',px,py,fx==='balloons'?70:34);x.globalAlpha=1}}
}
const still=matchMedia('(prefers-reduced-motion: reduce)').matches;
let big=false,frames=0,mark=0;
function size(full){big=full;cv.width=full?720:540;cv.height=full?1280:960;x.setTransform(cv.width/720,0,0,cv.width/720,0,0)}
size(false);
(function loop(now=performance.now()){const t=Math.max(0,now-start)/1000;draw(still?n0(t):t);frames++;if(now-mark>1000){$('fps').textContent=Math.round(frames*1000/(now-mark))+' FPS';frames=0;mark=now}requestAnimationFrame(loop)})();
function n0(t){return Math.floor(t/SLIDE)*SLIDE+2.5}

const use=n=>window.claude?claude.use(n).catch(()=>null):Promise.resolve(null);
const history_=[];
$('ask').onclick=async()=>{const q=$('feel').value.trim();$('ask').disabled=true;$('guide').textContent='Reading your feelings and writing…';
 try{const s=await use('sample');if(!s)throw 0;history_.push(q);const language=$('lang').value==='Other'?$('other').value.trim()||'English':$('lang').value;const who=`উপলক্ষ: ${$('occ').value}। প্রাপক আমার: ${$('rel').value}। অবশ্যই "${$('form').value}" সম্বোধনে লিখবে।`;
  const r=await s.json(`তুমি একজন সহানুভূতিশীল উইশ-লেখক। ${who} ব্যবহারকারীর কথার পেছনের আবেগ বোঝো। তাঁর আগের ও নতুন কথা (শেষেরটা সবচেয়ে নতুন): ${JSON.stringify(history_.slice(-5))}
শুধু JSON দাও: {"guide":"তাঁর অনুভূতি কী বুঝলে আর একটা ছোট পরামর্শ, ২ বাক্য","title":"ছোট শিরোনাম","notes":["৩ থেকে ৫টা ছোট লাইন"],"theme":0-3 (০ গোলাপি,১ সাগর,২ সূর্যাস্ত,৩ রাত),"font":${JSON.stringify(fonts)} থেকে একটা,"effect":"confetti|hearts|balloons|sparkles","stickers":"৬টা ইমোজি, স্পেস দিয়ে আলাদা","song":0-11 (সুর: ${tunes.map(t=>t[0]).join(', ')})}। title ও notes অবশ্যই ${language} ভাষায় লেখো, আর guide ইংরেজিতে।`);
  $('guide').textContent=r.guide||'';$('title').value=r.title||'';$('notes').value=[].concat(r.notes||[]).join('\n');theme(+r.theme||0);
  if(fonts.includes(r.font))$('font').value=r.font;if(effects[r.effect])$('effect').value=r.effect;$('stickers').value=r.stickers||$('stickers').value;if(tunes[r.song])$('song').value=r.song;paint();restart()
 }catch{$('guide').textContent='The AI is not responding. Try again shortly or write your own.'}
 $('ask').disabled=false};

let mine='';
$('link').onclick=async()=>{$('link').disabled=true;say('Saving…');
 try{const db=await use('db');if(!db)throw 0;
  const id=Array.from(crypto.getRandomValues(new Uint8Array(9)),b=>(b%36).toString(36)).join('');
  for(let i=0;i<photos.length;i++)await db.doc(`w/${id}/p/${i}`).set({src:photos[i]});
  const d={n:photos.length};keys.forEach(k=>d[k]=$(k).value);await db.doc('w/'+id).set(d);
  mine='w-'+id;location.hash=mine;say('Link ready! Open Share at the top, turn on access and copy the link. It ends with #'+mine)
 }catch{say('Could not save. Sign in and try again, or send a video instead.')}
 $('link').disabled=false};
async function open_(){const h=location.hash.slice(1);if(!h.startsWith('w-')||h===mine)return;
 document.body.classList.add('view');say('Opening your wish…');
 try{const db=await use('db'),id=h.slice(2),s=await db.doc('w/'+id).get();if(!s.exists)throw 0;const d=s.data();
  stopSong();keys.forEach(k=>$(k).value=d[k]??'');photos=[];for(let i=0;i<Math.min(10,d.n);i++){const p=(await db.doc(`w/${id}/p/${i}`).get()).data().src;if(p.startsWith('data:image/'))photos.push(p)}
  imgs=await Promise.all(photos.map(load));paint();restart();say('')
 }catch{say('Could not open this wish. Ask the sender to turn on access, then sign in and retry.')}}
addEventListener('hashchange',open_);open_();
$('again').onclick=()=>{document.body.classList.remove('view');mine=location.hash.slice(1);say('')};

async function save(blob,name){const d=await use('downloads');
 try{if(d)await d.save({filename:name,data:blob});else{const a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download=name;a.click()}say('File ready: '+name)}catch{say('Download failed. Press again.')}}
$('png').onclick=()=>{size(true);draw(SLIDE*.65);cv.toBlob(b=>save(b,'wish.png'));size(false)};
$('vid').onclick=()=>{try{size(true);startSong();const stream=cv.captureStream(90);rec.stream.getAudioTracks().forEach(t=>stream.addTrack(t));
 const type=['video/mp4','video/webm'].find(t=>MediaRecorder.isTypeSupported(t)),r=new MediaRecorder(stream,{mimeType:type,videoBitsPerSecond:6e6}),parts=[],sec=SLIDE*count();
 r.ondataavailable=e=>parts.push(e.data);r.onstop=()=>{$('vid').disabled=false;stopSong();size(false);save(new Blob(parts,{type}),'wish.'+type.split('/')[1])};
 restart();r.start();$('vid').disabled=true;say(`Recording video, about ${Math.ceil(sec)} seconds. Stay on this page.`);setTimeout(()=>r.stop(),sec*1000)
 }catch{size(false);stopSong();say('This browser cannot make video. Try a newer Chrome or Safari.')}};
</script></body></html>

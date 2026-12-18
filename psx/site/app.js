'use strict';
const options=['Download game','Controls','Game gallery','Credits'];
const keys=[['W A S D','Move'],['Mouse','Look'],['E','Interact'],['Shift','Walk quietly'],['Tab','Radio receiver'],['Esc','Pause and save']];
const gallery=[['menu.png','Main menu','The corridor of Bunker No. 7.'],['level1.png','01 / Ventilation','The entrance to the sector.'],['frames/game1.png','01 / Ventilation','The first valve.'],['frames/game12.png','02 / Pump room','A flooded compartment with a pump.'],['frames/game23.png','03 / Archive','Shelves of recordings.'],['frames/game14.png','04 / Medical','The entrance to the ward.'],['frames/game25.png','05 / Core','Inspecting the cylinders.']];
const buttons=[...document.querySelectorAll('nav button')], dialog=document.querySelector('dialog'), panel=document.querySelector('#panel');
let selected=0, shot=0, page=-1;
function select(i){selected=i;buttons.forEach((b,n)=>b.classList.toggle('active',n===i));}
function render(){document.querySelector('#panel-title').textContent=options[page];
 if(page===0)panel.innerHTML='<p>Extract the ZIP archive and launch Descent.exe on your computer.</p><a href="../builds/Descent-Windows.zip" download>Windows <small>x86-64</small> ↓</a><a href="../source/Countdown-source.zip" download>Godot project <small>Source</small> ↓</a><a class="sub" href="./README.txt" target="_blank" rel="noopener">Instructions and credits ↗</a>';
 if(page===1)panel.innerHTML=keys.map(([k,v])=>`<div class="row"><span>${v}</span><kbd>${k}</kbd></div>`).join('')+'<p>There are three tapes for the whole game. Each save closes the path behind you.</p>';
 if(page===2){const [url,title,desc]=gallery[shot];panel.innerHTML=`<img src="./${url}" alt="${title}"><div class="row"><button id="previous" aria-label="Previous image">←</button><span>${title}</span><button id="next" aria-label="Next image">→</button></div><p>${desc} Godot 4, 320 × 240.</p>`;document.querySelector('#previous').onclick=()=>changeShot(-1);document.querySelector('#next').onclick=()=>changeShot(1);}
 if(page===3)panel.innerHTML='<h3>Countdown</h3><p>You are the operator of Bunker No. 7. Forty people are in the shelter. Your shift has 72 hours left. The ventilation has stopped.</p>'+[['Engine','Godot 4.4.1'],['Recordings','Freesound • CC0'],['Textures','Poly Haven • CC0'],['Voices','eSpeak']].map(([a,b])=>`<div class="row">${a}<span>${b}</span></div>`).join('');
}
function changeShot(n){shot=(shot+n+gallery.length)%gallery.length;render();}
function openPage(i){page=i;shot=0;select(i);render();dialog.showModal();}
buttons.forEach((b,i)=>{b.addEventListener('mouseenter',()=>select(i));b.addEventListener('focus',()=>select(i));b.addEventListener('click',()=>openPage(i));});
document.querySelector('#close').onclick=()=>dialog.close();dialog.addEventListener('click',e=>{if(e.target===dialog)dialog.close();});dialog.addEventListener('close',()=>page=-1);
window.addEventListener('keydown',e=>{if(dialog.open){if(page===2&&['ArrowLeft','ArrowRight'].includes(e.key)){e.preventDefault();changeShot(e.key==='ArrowLeft'?-1:1);}return;}if(['ArrowUp','ArrowDown'].includes(e.key)){e.preventDefault();document.activeElement.blur();select((selected+(e.key==='ArrowDown'?1:3))%4);}else if(e.key==='Enter'&&document.activeElement.tagName!=='BUTTON')openPage(selected);});
const hum=document.querySelector('#hum'),sound=document.querySelector('#sound');sound.onclick=async()=>{if(hum.paused){try{hum.volume=.48;await hum.play();}catch{return;}}else hum.pause();sound.setAttribute('aria-pressed',String(!hum.paused));sound.textContent=hum.paused?'♪':'♫';};
document.querySelector('#fullscreen').onclick=async()=>{try{if(document.fullscreenElement)await document.exitFullscreen();else await document.documentElement.requestFullscreen();}catch{}};
let seconds=259198;setInterval(()=>{seconds=seconds?seconds-1:259198;document.querySelector('#clock').textContent=[Math.floor(seconds/3600),Math.floor(seconds/60)%60,seconds%60].map(n=>String(n).padStart(2,'0')).join(':');},1000);

'use strict';
const buttons = [...document.querySelectorAll('nav button')];
const dialog = document.querySelector('dialog');
const title = document.querySelector('#dialog-title');
const content = document.querySelector('#dialog-content');
const audio = document.querySelector('#audio');
const sound = document.querySelector('.sound');
let active = 0;
const pages = [
  `<p>Extract the ZIP archive and launch Countdown.exe.</p><a class="row" href="./countdown-windows.zip" download><strong>↓ Windows x64</strong>ZIP</a>`,
  [['W A S D','Move'],['Mouse','Look'],['Shift','Walk quietly'],['E','Interact'],['Tab','Receiver'],['Esc','Pause and save']].map(([key, text]) => `<div class="row"><strong>${key}</strong>${text}</div>`).join(''),
  `<p>The city has been evacuated. You are the last operator of Bunker No. 7. Forty people are in the shelter, and the ventilation has stopped.</p><p>You have 72 hours to restore the pressure. The same voice counts down in your headphones.</p><p class="muted">First-person horror · 5 levels · 2 endings</p>`,
  `<p>Download the Godot project with scripts, scenes, shaders, and audio. Extract the ZIP and open project.godot in Godot 4.4.1.</p><a class="row" href="./countdown-source.zip" download><strong>↓ Godot source project</strong>ZIP</a>`
];
function select(i) { active = i; buttons.forEach((b, n) => b.classList.toggle('selected', n === i)); }
function openPage(i) { select(i); title.textContent = buttons[i].textContent; content.innerHTML = pages[i]; dialog.showModal(); }
buttons.forEach((button, i) => { button.addEventListener('mouseenter', () => select(i)); button.addEventListener('focus', () => select(i)); button.addEventListener('click', () => openPage(i)); });
document.querySelector('.close').addEventListener('click', () => dialog.close());
document.querySelector('.return').addEventListener('click', () => dialog.close());
dialog.addEventListener('click', e => { if (e.target === dialog) dialog.close(); });
window.addEventListener('keydown', e => { if (dialog.open) return; if (e.key === 'ArrowUp' || e.key === 'ArrowDown') { e.preventDefault(); document.activeElement.blur(); select((active + (e.key === 'ArrowUp' ? 3 : 1)) % 4); } else if (e.key === 'Enter' && document.activeElement.tagName !== 'BUTTON') { e.preventDefault(); openPage(active); } });
sound.addEventListener('click', async () => { if (audio.paused) { try { audio.volume = .55; await audio.play(); } catch { return; } } else audio.pause(); const playing = !audio.paused; sound.classList.toggle('on', playing); sound.setAttribute('aria-pressed', String(playing)); document.querySelector('#sound-label').textContent = `Sound: ${playing ? 'on' : 'off'}`; });
let seconds = 259198;
setInterval(() => { seconds = seconds ? seconds - 1 : 259198; document.querySelector('#timer').textContent = [Math.floor(seconds / 3600), Math.floor(seconds / 60) % 60, seconds % 60].map(n => String(n).padStart(2, '0')).join(':'); }, 1000);

import { WORLD, STATIONS, createWorld, step, keyboardInput, gamepadInput, neutral } from './core.js';
import { TRAY } from './service.js';

const $ = id => document.getElementById(id);
const canvas = $('game'), ctx = canvas.getContext('2d');
const keys = new Set();
let world, records, sessionId, startedAt, flashes, paused = false, focused = document.hasFocus();
let last = performance.now(), padIdentity = '', inputs = [neutral(), neutral()];
const heldCodes = new Set(['KeyW','KeyS','KeyA','KeyD','KeyE','KeyQ','Slash','ArrowUp','ArrowDown','ArrowLeft','ArrowRight','Enter']);
function log(type, detail = {}) {
  const event = { type, frame: world.frame, activeMs: Math.round(world.elapsed * 1000), ...detail };
  records.push(event);
  if (type !== 'move_sample') console.info('[P03]', event);
  $('log').textContent = records.slice(-12).map(e => `#${e.frame} ${e.activeMs}ms ${e.type} ${JSON.stringify(e)}`).join('\n');
  $('log').scrollTop = $('log').scrollHeight;
}
function reset() {
  world = createWorld({ service: true }); records = []; flashes = []; keys.clear();
  sessionId = crypto.randomUUID(); startedAt = new Date().toISOString();
  paused = false; padIdentity = ''; $('pause').textContent = 'Pause';
  log('session_start', { sessionId, build: 'p03-0.3.0', p2Mode: $('mode').value,
    userAgent: navigator.userAgent });
  $('status').textContent = 'Either player: interact at MIX to prepare → pass near your teammate → the holder delivers at SERVE.';
}
function clearInput(reason) {
  keys.clear(); inputs = [neutral(), neutral()];
  world.players.forEach(p => { p.held = true; p.passHeld = true; });
  if (world.dualMoving) { world.dualMoving = false; log('dual_move_end', { reason }); }
}
function isControl(target) { return target instanceof HTMLElement && !!target.closest('button,select,input'); }
window.addEventListener('keydown', event => {
  if (isControl(event.target)) return;
  if (heldCodes.has(event.code)) { event.preventDefault(); if (focused && !paused) keys.add(event.code); }
});
window.addEventListener('keyup', event => { keys.delete(event.code); });
window.addEventListener('blur', () => { focused = false; clearInput('blur'); log('suspend', { reason: 'blur' }); });
window.addEventListener('focus', () => { focused = !document.hidden; last = performance.now(); log('resume', { reason: 'focus' }); });
document.addEventListener('visibilitychange', () => {
  focused = !document.hidden && document.hasFocus(); clearInput('visibility'); last = performance.now();
  log(focused ? 'resume' : 'suspend', { reason: 'visibility' });
});
canvas.addEventListener('click', () => {
  canvas.focus();
  $('status').textContent = 'Bar focused · E / Enter / A to interact; Q / Slash / B to pass. Use keyboard or gamepad controls.';
});
$('pause').onclick = () => {
  paused = !paused; clearInput('pause'); log(paused ? 'pause' : 'resume', { reason: 'button' });
  $('pause').textContent = paused ? 'Resume' : 'Pause'; canvas.focus();
};
$('mode').onchange = () => { clearInput('mode_change'); log('input_mode', { p2Mode: $('mode').value }); canvas.focus(); };
$('reset').onclick = () => { reset(); canvas.focus(); };
$('export').onclick = () => {
  log('export');
  const data = { schemaVersion: 2, build: 'p03-0.3.0', sessionId, startedAt,
    exportedAt: new Date().toISOString(), evidenceKind: 'browser-session',
    summary: { dualMoveSeconds: world.dualMoveSeconds, dualInteractions: world.dualInteractions,
      interactions: world.players.map(p => ({ playerId: p.id, count: p.count })),
      service: structuredClone(world.service) }, records };
  const url = URL.createObjectURL(new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' }));
  const link = document.createElement('a'); link.href = url; link.download = `p03-${sessionId}.json`; link.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
};
function draw() {
  ctx.fillStyle = '#222e33'; ctx.fillRect(0, 0, 960, 480);
  ctx.fillStyle = '#37443f'; ctx.fillRect(0, 0, 960, 108);
  ctx.fillStyle = '#d9b981'; ctx.font = 'bold 21px Segoe UI'; ctx.fillText('SIPDIARY / SHARED SERVICE', 32, 46);
  ctx.fillStyle = '#b5c1ba'; ctx.font = '14px Segoe UI'; ctx.fillText('MIX → PASS / TRAY → SERVE · Gin ×1 + Tonic ×1 → $12', 32, 77);
  for (const station of [...STATIONS, TRAY]) {
    ctx.beginPath(); ctx.arc(station.x, station.y, WORLD.reach, 0, Math.PI * 2);
    ctx.strokeStyle = '#526158'; ctx.setLineDash([5, 7]); ctx.stroke(); ctx.setLineDash([]);
    ctx.fillStyle = '#78644c'; ctx.fillRect(station.x - 72, station.y - 33, 144, 58);
    ctx.fillStyle = '#fff1d5'; ctx.textAlign = 'center'; ctx.font = 'bold 16px Segoe UI'; ctx.fillText(station.label, station.x, station.y + 3);
  }
  world.players.forEach((p, i) => {
    const color = i ? '#ffc180' : '#73d3c3';
    ctx.beginPath(); ctx.arc(p.x, p.y, WORLD.radius, 0, Math.PI * 2); ctx.fillStyle = color; ctx.fill();
    ctx.fillStyle = '#172329'; ctx.font = 'bold 13px Segoe UI'; ctx.fillText(`P${p.id}`, p.x, p.y + 5);
    const carrying = world.service.item?.holder === p.id;
    if (carrying) { ctx.fillStyle = '#fff1d5'; ctx.fillRect(p.x + 18, p.y - 20, 12, 18); }
    ctx.fillStyle = color; ctx.fillText(`P${p.id} · ${carrying ? 'Holding drink-1' : 'Empty-handed'} · ${p.count}`, i ? 680 : 280, 440);
    $('p' + p.id).textContent = `${inputs[i].x || inputs[i].y ? 'Moving' : 'Idle'} · ${carrying ? 'Holding drink-1' : 'Empty-handed'} · Successes ${p.count}`;
  });
  flashes = flashes.filter(f => f.until > world.elapsed);
  for (const f of flashes) {
    const p = world.players[f.playerId - 1]; ctx.fillStyle = f.type === 'interaction' ? '#f7e3a6' : '#ff9990';
    ctx.font = 'bold 14px Segoe UI'; ctx.fillText(f.type === 'interaction' ? f.action : f.reason, p.x, p.y - 32);
  }
  if (paused || !focused) {
    ctx.fillStyle = '#101b23cc'; ctx.fillRect(0, 0, 960, 480); ctx.fillStyle = '#f2eadc'; ctx.font = 'bold 24px Segoe UI';
    ctx.fillText(paused ? 'PAUSED' : 'Window unfocused · Click the bar to continue', 480, 245);
  }
  ctx.textAlign = 'left';
  $('movement').textContent = `${world.dualMoveSeconds.toFixed(2)} s`;
  $('interactions').textContent = world.dualInteractions;
  $('frame').textContent = world.frame;
  const s = world.service;
  $('order').textContent = `${s.order.id} · ${s.order.recipe} · ${s.order.status} · Owner ${s.order.owner ? 'P' + s.order.owner : 'None (shared)'}`;
  $('stock').textContent = `Gin ${s.stock.gin} · Tonic ${s.stock.tonic} · Cash $${s.cash} · Payments ${s.payments.length}`;
  $('holder').textContent = `drink-1: ${s.item ? (typeof s.item.holder === 'number' ? 'P' + s.item.holder : s.item.holder) : 'Not prepared'} · Handoffs ${s.handoffs}`;
}
function tick(now) {
  const dt = (now - last) / 1000; last = now;
  const pads = navigator.getGamepads ? Array.from(navigator.getGamepads()) : [];
  const pad = pads.find(p => p?.connected && p.mapping === 'standard');
  const identity = pad ? `${pad.index}: ${pad.id}` : '';
  if (identity !== padIdentity) { padIdentity = identity; log('gamepad_device', { device: identity || 'none' }); }
  $('device').textContent = $('mode').value === 'keyboard' ? 'Arrows move · Enter interact · Slash pass'
    : pad ? `Connected #${pad.index} · ${pad.id}` : 'No standard gamepad: press a gamepad button to activate it, or select keyboard';
  if (focused && !paused) {
    inputs = [keyboardInput(keys, 1), $('mode').value === 'keyboard' ? keyboardInput(keys, 2) : gamepadInput(pad)];
    for (const event of step(world, inputs, dt)) {
      log(event.type, event);
      if (event.type.startsWith('interaction')) flashes.push({ ...event, until: world.elapsed + 0.9 });
      if (event.type.startsWith('interaction')) $('status').textContent = `P${event.playerId} · ${event.action || ''} · ${event.reason || 'Success'} · frame ${event.frame}`;
      if (event.type === 'dual_interaction') $('status').textContent = `Dual interaction! P1 + P2 acted in the same frame ${event.frame}.`;
    }
    if (world.frame % 15 === 0 && inputs.some(input => input.x || input.y)) log('move_sample', {
      players: world.players.map(({ id, x, y }) => ({ id, x, y })), inputs,
    });
  }
  draw(); requestAnimationFrame(tick);
}
reset(); requestAnimationFrame(tick);

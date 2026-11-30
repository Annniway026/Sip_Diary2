import { connectCustomerAgent, CUSTOMER_AGENT } from './customer-agent.js';
import {posAction} from './pos.js';
import { counterOrder, DINING_TIMING } from './dining-state.js';
import { BAR_STATIONS, PREPARATION, nextPreparation, orderPrompt, requestKnown } from './preparation.js';
import { MAP_VERSION, nearbyArea, nearbySlot, WORK_SLOTS, DINING_SEATS, WORK_AREA, ENTRANCE, routePosition, BAR_GRID, BAR_SLOTS, POS_TERMINAL, nearbyPOS, PASSAGE, COUNTER_RETURN, FLOOR, PLAYER_SPAWNS } from './map.js';
import { createWeek, weekAction, barActive, customerWaiting, patience, shiftClock, TIMING, WATER_SERVICE, INGREDIENTS, draftCost, totals } from './economy.js';
import { WORLD, createWorld, step, neutral } from './core.js';
import { PLAYER_AGENT, validateControllers, playerInputs, nextAgentWeekAction, agentDecision, playerObservation } from './controllers.js';
import { RELATIONSHIP_VERSION, customerLabel, publicDiary, knownCustomerName } from './relationships.js';
import { CUSTOMER_PROFILE_VERSION, profileForOrder } from './customer-profiles.js';
import { CONVERSATION_VERSION, conversationChoices, DRINK_NAMES } from './conversation.js';

const activeConversation = s => s.queue.find(o=>o.id===s.conversationOrderId && o.prepStep===0) || counterOrder(s);
const $ = id => document.getElementById(id);
const canvas = $('game'), ctx = canvas.getContext('2d');
const keys = new Set();
let world, records, sessionId, startedAt, flashes, paused = false, focused = document.hasFocus();
let last = performance.now(), padIdentity = '', inputs = [neutral(), neutral()];
let started = false, controllers = ['keyboard', 'keyboard'], agentWait = 0;
const BUILD = 'p07-0.17.0';
let pendingChoices=[null,null];
let requestedCustomerMode = 'authored';
let diaryOpen = false;
let planningRows=[0,0];
let displayedScreen=null;
let planningPad='';
let posRow=0,posPad='';
const runConfiguration = () => ({ dialoguePilot:world.service.dialoguePilot, conversationVersion:CONVERSATION_VERSION, days: world.service.totalDays, map:MAP_VERSION, collisionRules:'solid-circle-v1',pathfinding:'shared-floor-grid-v1',passageWidth:PASSAGE.width,barGrid:{top:4,right:3,seats:6,pos:POS_TERMINAL.id}, arrivalProfile: 'three-customers-island-v2', dailyCustomers: 3, dining: true, courtesyWater: {...WATER_SERVICE}, seatingPolicy:'bar-first-v1', relationships: RELATIONSHIP_VERSION, customerProfiles: CUSTOMER_PROFILE_VERSION, customerMode: requestedCustomerMode, requestedCustomerMode, customerAgent: requestedCustomerMode === 'agent' ? CUSTOMER_AGENT : null, customerFallbackReason: null, playerPolicy: PLAYER_AGENT });
let arrivalSeed, visibleLog;
let lastIntents = [null, null];
const heldCodes = new Set(['KeyW','KeyS','KeyA','KeyD','KeyE','KeyQ','KeyR','ShiftRight','Slash','ArrowUp','ArrowDown','ArrowLeft','ArrowRight','Enter','KeyF','KeyG','Numpad1','Numpad2']);
function log(type, detail = {}) {
  if (!started) return;
  const event = { type, frame: world.frame, activeMs: Math.round(world.elapsed * 1000),
    ...(detail.playerId ? { controller: controllers[detail.playerId - 1] } : {}), ...detail };
  records.push(event);
  if (type !== 'move_sample') console.info('[P07]', event);
  if (type === 'agent_intent') return;
  const { trustBefore, trustAfter, regularId, ...publicEvent } = event;
  if (event.customerId) {
    const r=world.service.relationships[event.customerId];
    const visit=world.service.orders.find(o=>o.id===event.orderId);
    publicEvent.customerId=knownCustomerName(world.service,event.customerId) || `Customer #${r?.firstNumber || visit?.customerNumber || event.customerNumber}`;
  }
  visibleLog.push(`#${event.frame} ${event.activeMs}ms ${type} ${JSON.stringify(publicEvent)}`);
  if (visibleLog.length > 12) visibleLog.shift();
  $('log').textContent = visibleLog.join('\n');
  $('log').scrollTop = $('log').scrollHeight;
}
function reset() {
  world = createWorld({ service: true }); world.service = createWeek(); world.players.forEach((p,i)=>Object.assign(p,PLAYER_SPAWNS[i])); records = []; visibleLog = []; flashes = []; keys.clear(); lastIntents = [null, null];
  started = false; sessionId = null; startedAt = null; agentWait = 0; inputs = [neutral(), neutral()];
  planningRows=[0,0];planningPad='';diaryOpen=false;posRow=0;posPad='';$('pos-message').textContent='';
  paused = false; padIdentity = ''; $('pause').textContent = 'Pause';
  $('setup').hidden = false; $('gameplay').hidden = true; $('setup-error').hidden = true; $('pause').disabled = true; $('export').disabled = true; $('log').textContent = '';
  $('controller-1').disabled = false; $('controller-2').disabled = false;
  $('test-days').disabled = false; $('customer-mode').disabled = false; updateCustomerModeNote();
  $('dialogue-scenario').disabled=false;pendingChoices=[null,null];
  for (const id of [1,2]) $('recipe-' + id).value = 'gin';
  $('status').textContent = 'Choose your players, customer mode and game length, then Start game.';
  last = performance.now(); renderWeek();
}
function controllerRecord() {
  return controllers.map((type, i) => ({ playerId: i + 1, type,
    ...(type === 'agent' ? { agentId: PLAYER_AGENT, policy: 'deterministic-local', modelCalls: false } : {}) }));
}
function updateCustomerModeNote() {
  $('customer-mode-note').textContent = $('customer-mode').value === 'agent'
    ? 'Agent customers use bounded model requests; the dialogue pilot generates personality-based reactions and decisions. Unavailable, late or invalid replies use scripted fallback.'
    : 'Scripted customers use authored dialogue and verified service history. The dialogue pilot includes personality-based persuasion without API calls.';
}
$('customer-mode').onchange = updateCustomerModeNote;
$('start').onclick = () => {
  if (started) return;
  try {
    const chosen = validateControllers([$('controller-1').value, $('controller-2').value]);
    const customerMode = $('customer-mode').value;
    if (!['authored', 'agent'].includes(customerMode)) throw new Error('Choose Scripted or Agent customers.');
    world.service = createWeek({days:Number($('test-days').value),dialoguePilot:$('dialogue-scenario').value==='pilot'});
    requestedCustomerMode = customerMode;
    controllers = chosen;
  }
  catch (error) { $('setup-error').textContent = error.message; $('setup-error').hidden = false; return; }
  started = true; sessionId = crypto.randomUUID(); startedAt = new Date().toISOString(); padIdentity = '';
  if(requestedCustomerMode==='agent')connectCustomerAgent(world.service,{sessionId});
  arrivalSeed = Math.floor(Math.random() * 0x100000000);
  let randomState = arrivalSeed;
  world.random = () => {
    randomState = (Math.imul(randomState, 1664525) + 1013904223) >>> 0;
    return randomState / 0x100000000;
  };
  $('setup').hidden = true; $('gameplay').hidden = false; $('setup-error').hidden = true; $('controller-1').disabled = true; $('controller-2').disabled = true;
  $('test-days').disabled = true; $('customer-mode').disabled = true;
  $('dialogue-scenario').disabled=true;
  $('pause').disabled = false; $('export').disabled = false;
  clearInput('session_start'); last = performance.now();
  log('session_start', { sessionId, build: BUILD, arrivalSeed, runConfiguration: runConfiguration(), controllers: controllerRecord(), p2Mode: controllers[1], userAgent: navigator.userAgent });
  $('status').textContent = 'Review the in-game menu and purchases. Both players must confirm; there is no planning timer.';
  renderWeek(); focusCurrentScreen();
};
function focusCurrentScreen() { (started && world.service.phase==='planning'?$('planning'):canvas).focus(); }
$('planning').addEventListener('click',event=>{if(!isControl(event.target))$('planning').focus();});
function clearPOSKeys(playerId) {
  const codes=playerId===1?['KeyW','KeyS','KeyA','KeyD','KeyE','KeyQ','KeyR']:['ArrowUp','ArrowDown','ArrowLeft','ArrowRight','Enter','Slash','ShiftRight'];
  for(const code of codes)keys.delete(code);
}
function managePOS(action) {
  const owner=world.service.posSession?.playerId;
  if(!started || !owner || paused || !focused)return;
  const result=posAction(world,action,owner,(type,detail)=>log(type,detail));
  $('pos-message').textContent=result.ok?(action.type==='pos-menu'?'Menu updated for new arrivals.':''):result.reason;
  if(result.ok && action.type==='end-shift')$('status').textContent='Shift ended at POS. Review the daily receipt.';
  renderWeek();if(!world.service.posSession){clearPOSKeys(owner);canvas.focus();}
}
function posCommand(command) {
  if(command==='close')return managePOS({type:'pos-close'});
  if(command==='up'||command==='down'){posRow=(posRow+(command==='up'?4:1))%5;renderWeek();return;}
  if(command==='confirm')return managePOS(posRow<3?{type:'pos-menu',menu:menuOptions[posRow]}:{type:posRow===3?'end-shift':'pos-close'});
}
for(const i of [0,1,2])$('pos-menu-'+i).onclick=()=>{posRow=i;managePOS({type:'pos-menu',menu:menuOptions[i]});};
$('pos-end').onclick=()=>managePOS({type:'end-shift'});
$('pos-close').onclick=()=>managePOS({type:'pos-close'});
function clearInput(reason) {
  keys.clear(); inputs = [neutral(), neutral()];
  pendingChoices=[null,null];
  world.players.forEach(p => { p.held = true; p.passHeld = true; p.pickupHeld=true; p.choiceHeld=true; });
  if (world.dualMoving) { world.dualMoving = false; log('dual_move_end', { reason }); }
}
function isControl(target) { return target instanceof HTMLElement && !!target.closest('button,select,input'); }
window.addEventListener('keydown', event => {
  const pos=world.service.posSession;
  if(started && pos) {
    const commands=pos.playerId===1?{KeyW:'up',KeyS:'down',KeyE:'confirm'}:{ArrowUp:'up',ArrowDown:'down',Enter:'confirm'};
    const command=event.code==='Escape'?'close':commands[event.code];
    if(command){event.preventDefault();if(!event.repeat && !paused && focused)posCommand(command);return;}
    if(heldCodes.has(event.code)){event.preventDefault();if(focused&&!paused)keys.add(event.code);return;}
  }
  if (isControl(event.target)) return;
  if (started && event.code === 'KeyJ') {
    event.preventDefault(); if (!event.repeat) toggleDiary(); return;
  }
  const recipePlayer = event.code==='KeyC'?1:event.code==='Numpad0'?2:null;
  if(started && recipePlayer && controllers[recipePlayer-1]==='keyboard' && barActive(world.service)) {
    event.preventDefault();
    if(!event.repeat) {
      const field=$('recipe-'+recipePlayer), choices=['gin','whiskey','water'];
      field.value=choices[(choices.indexOf(field.value)+1)%choices.length];
      $('status').textContent=`P${recipePlayer} recipe: ${field.value}`;
      log('recipe_selection',{playerId:recipePlayer,recipe:field.value});
    }
    return;
  }
  const recommendation = { Digit1: 'gin', Digit2: 'whiskey', Digit3: 'water' }[event.code];
  if (started && recommendation) {
    event.preventDefault();
    if(world.service.dialoguePilot)return;
    if (!event.repeat) actWeek({ type: 'recommend', drink: recommendation, orderId: (activeConversation(world.service)?.id || 'none') });
    return;
  }
  if(started&&focused&&!paused&&world.service.phase==='planning') {
    if(heldCodes.has(event.code)){event.preventDefault();if(!event.repeat)planningKey(event.code);}
    return;
  }
  if (heldCodes.has(event.code)) { event.preventDefault(); if (started && focused && !paused) keys.add(event.code); }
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
  $('status').textContent = 'E / Enter / A: use or process · R / Right Shift / X: take/place · Q / Slash / B: direct pass';
});
$('pause').onclick = () => {
  if (!started) return;
  paused = !paused; last = performance.now(); clearInput('pause'); log(paused ? 'pause' : 'resume', { reason: 'button' });
  $('pause').textContent = paused ? 'Resume' : 'Pause'; renderWeek(); focusCurrentScreen();
};
$('reset').onclick = () => { reset(); $('controller-1').focus(); };
$('export').onclick = () => {
  if (!started) return;
  log('export');
  const data = { schemaVersion: 18, build: BUILD, sessionId, startedAt, arrivalSeed, runConfiguration: runConfiguration(), controllers: controllerRecord(),
    exportedAt: new Date().toISOString(), evidenceKind: 'browser-session',
    summary: { dualMoveSeconds: world.dualMoveSeconds, dualInteractions: world.dualInteractions,
      interactions: world.players.map(p => ({ playerId: p.id, count: p.count })),
      service: structuredClone(world.service) }, records };
  const url = URL.createObjectURL(new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' }));
  const link = document.createElement('a'); link.href = url; link.download = `p07-${sessionId}.json`; link.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
};
function drawPressure(s) {
  const active = barActive(s);
  const clock = s.endShiftRequested ? `${shiftClock(s)} · Closed` : active ? shiftClock(s) : s.phase === 'planning' ? 'Counter closed' : '00:00 · Counter closed';
  const overtime = s.phase === 'overtime' ? ` · Overtime ${Math.ceil(TIMING.shift + TIMING.overtime - s.serviceSeconds)}s` : '';
  $('shift-clock').textContent = clock + overtime;
  for (let i = 0; i < 3; i++) {
    const order = s.queue.filter(o=>o.prepStep===0)[i];
    $('queue-row-' + i).hidden = !order;
    if (!order) continue;
    const remaining = patience(s, order);
    const mood = remaining.fraction <= 0.2 ? 'Leaving soon' : remaining.fraction <= 0.5 ? 'Impatient' : 'Waiting';
    $('queue-label-' + i).textContent = `${customerLabel(order, s)} · ${order.id} · ${requestKnown(order)?order.recipe:'Waiting to order'} · ${Math.ceil(remaining.seconds)}s · ${mood} · Familiarity ${s.relationships[order.regularId]?.familiarity || 0}`;
    $('queue-meter-' + i).value = remaining.fraction;
  }
  $('queue-empty').hidden = !!counterOrder(s);
  $('queue-empty').textContent = active && s.phase === 'service' ? 'No customers waiting for a seat' : 'Queue closed';
  if (!customerWaiting(s)) return;
  const remaining = patience(s, s.queue[0]);
  ctx.fillStyle = '#172329';
  ctx.fillRect(586, 66, 320, 16);
  ctx.fillStyle = remaining.fraction <= 0.2 ? '#ff9990' : remaining.fraction <= 0.5 ? '#ffd65a' : '#73d3c3';
  ctx.fillRect(586, 66, 320 * remaining.fraction, 16);
  ctx.font = 'bold 14px Segoe UI';
  ctx.fillText(`Oldest unserved · ${Math.ceil(remaining.seconds)}s · ${s.queue.length} unserved`, 586, 101);
}
const menuOptions=[['gin','water'],['whiskey','water'],['gin','whiskey','water']];
function planningKey(code, gamepad=false) {
  for(const id of [1,2]) {
    if(controllers[id-1]!=='keyboard'&&!(gamepad&&id===2&&controllers[1]==='gamepad'))continue;
    if(gamepad&&id!==2)continue;
    const [up,down,left,right,confirm]=id===1?['KeyW','KeyS','KeyA','KeyD','KeyE']:['ArrowUp','ArrowDown','ArrowLeft','ArrowRight','Enter'];
    let row=planningRows[id-1];
    if(code===up)planningRows[id-1]=(row+6)%7;
    if(code===down)planningRows[id-1]=(row+1)%7;
    const actor={source:'human',playerId:id},s=world.service;
    if(code===left||code===right) {
      const delta=code===left?-1:1;
      if(row===0){const n=menuOptions.findIndex(m=>m.join(',')===s.menu.join(','));actWeek({type:'menu',menu:menuOptions[(n+delta+3)%3]},actor);}
      else if(row<6){const ingredient=Object.keys(INGREDIENTS)[row-1];actWeek({type:'draft',ingredient,quantity:Math.max(0,s.draft[ingredient]+delta)},actor);}
    }
    if(code===confirm&&row===6)actWeek({type:'ready',playerId:id,revision:s.planningRevision},actor);
  }
}
function drawDining(s) {
  ctx.fillStyle='#303e38';ctx.fillRect(FLOOR.x,FLOOR.y,FLOOR.width,344);
  ctx.fillStyle='#29383e';ctx.fillRect(WORK_AREA.x,WORK_AREA.y,WORK_AREA.width,WORK_AREA.height);
  ctx.textAlign='center';ctx.fillStyle='#d9b981';ctx.font='bold 20px Segoe UI';
  ctx.fillText('Dining Area',WORLD.width/2,370);
  ctx.fillText('Shared Work Area',520,775);
  ctx.fillStyle='#6f5a43';ctx.fillRect(COUNTER_RETURN.rect.x,COUNTER_RETURN.rect.y,COUNTER_RETURN.rect.width,COUNTER_RETURN.rect.height);
  ctx.fillStyle='#38534b';ctx.fillRect(PASSAGE.x+5,440,PASSAGE.width-10,170);
  ctx.fillStyle='#b5dbc7';ctx.font='bold 14px Segoe UI';ctx.fillText('PASSAGE · 2 GRIDS',PASSAGE.x+PASSAGE.width/2,490);
  ctx.beginPath();ctx.moveTo(520,520);ctx.lineTo(520,560);ctx.strokeStyle='#b5dbc7';ctx.stroke();
  ctx.font='bold 14px Segoe UI';ctx.fillStyle='#e4c387';ctx.fillText('Bar Counter · 4 + 3 slots',228,520);
  ctx.font='13px Segoe UI';ctx.fillText('ENTRANCE',ENTRANCE.x-20,ENTRANCE.y+35);
  const terminal=POS_TERMINAL,pr=terminal.rect;
  ctx.fillStyle=world.players.some(p=>nearbyPOS(p))?'#516f71':'#344f57';ctx.fillRect(pr.x,pr.y,pr.width,pr.height);ctx.strokeStyle='#e4c387';ctx.lineWidth=2;ctx.strokeRect(pr.x,pr.y,pr.width,pr.height);ctx.lineWidth=1;
  ctx.fillStyle='#87d3cf';ctx.fillRect(pr.x+24,pr.y+15,56,32);ctx.fillStyle='#17252b';ctx.font='bold 14px Segoe UI';ctx.fillText('POS',pr.x+52,pr.y+36);
  ctx.fillStyle='#f2eadc';ctx.font='12px Segoe UI';ctx.fillText('TERMINAL',pr.x+52,pr.y+66);ctx.fillText('E / Enter / A',pr.x+52,pr.y+88);
  for(const t of s.seats) {
    const a=DINING_SEATS.find(a=>a.id===t.id),r=a.rect,o=s.orders.find(o=>o.id===t.orderId);
    const color=t.state==='Dirty'?'#8e6048':['Empty','Clean'].includes(t.state)?'#476154':'#615c4b';
    ctx.fillStyle=color;ctx.fillRect(r.x,r.y,r.width,r.height);ctx.strokeStyle='#cab78e';ctx.strokeRect(r.x,r.y,r.width,r.height);
    ctx.fillStyle='#f2eadc';ctx.font='bold 14px Segoe UI';
    if(a.kind==='table') {
      ctx.fillText(a.label,r.x+r.width/2,r.y+30);ctx.font='13px Segoe UI';ctx.fillText(t.state,r.x+r.width/2,r.y+55);
    } else {
      ctx.fillText(a.label,r.x+r.width/2,r.y+24);ctx.font='12px Segoe UI';ctx.fillText(t.state,r.x+r.width/2,r.y+48);
    }
    ctx.strokeStyle=color;ctx.strokeRect(a.customer.x-20,a.customer.y-20,40,40);
    if(t.state==='Dirty') {
      const cups=s.items.filter(c=>(t.dirtyCupIds || [t.cupId]).includes(c.id) && c.holder===t.id);
      const cup=cups[0];
      ctx.fillStyle='#b29373';
      if(cup?.holder===t.id){ctx.fillRect(a.customer.x-7,a.customer.y-8,14,20);ctx.fillStyle='#ffd65a';ctx.font='12px Segoe UI';ctx.fillText(`${cups.length} cup${cups.length===1?'':'s'}`,a.x,a.y+20);}
      else {ctx.font='12px Segoe UI';ctx.fillStyle='#ffd65a';ctx.fillText('Wash at sink',a.x,a.y+20);}
    }
    if(o && ['Occupied','Eating'].includes(t.state)) {
      const p=routePosition(o.customerRoute,(s.serviceSeconds-o.walkStartedAt)/DINING_TIMING.walk);
      ctx.fillStyle='#c5b4eb';ctx.beginPath();ctx.arc(p.x,p.y,15,0,Math.PI*2);ctx.fill();
      ctx.fillStyle='#f2eadc';ctx.font='13px Segoe UI';ctx.fillText(customerLabel(o,s),p.x,p.y-24);
      if(t.state==='Occupied'){const wait=patience(s,o);ctx.fillStyle=wait.fraction<=.5?'#ffd65a':'#b7bebf';ctx.font='12px Segoe UI';ctx.fillText(`${Math.ceil(wait.seconds)}s${wait.fraction<=.5&&!o.watersServed?' · Water +20s':''}`,p.x,p.y+30);}
      if(o.courtesyCupIds?.length){ctx.fillStyle='#87d3ef';ctx.fillRect(p.x+20,p.y,10,14);}
    }
    const near=world.players.filter(p=>Math.hypot(p.x-a.x,p.y-a.y)<=32);
    if(near.length){ctx.strokeStyle='#ffd65a';ctx.beginPath();ctx.arc(a.x,a.y,20,0,Math.PI*2);ctx.stroke();}
  }
}
function drawCustomers(s) {
  if (!customerWaiting(s)) return;
  s.queue.filter(o=>!o.seatId).forEach((order, i) => {
    const x=ENTRANCE.x, y=ENTRANCE.y-i*55, remaining=patience(s,order);
    const color=remaining.fraction<=.2?'#ff9990':remaining.fraction<=.5?'#ffd65a':'#c5b4eb';
    // Stable arrival numbers stay with the customer when the queue moves up.
    ctx.fillStyle=color;ctx.fillRect(x-23,y-4,46,21);
    ctx.beginPath();ctx.arc(x,y-12,15,0,Math.PI*2);ctx.fill();
    ctx.strokeStyle=i===0?'#ffd65a':'#81918f';ctx.lineWidth=i===0?3:1;
    ctx.strokeRect(x-27,y-29,54,48);ctx.lineWidth=1;
    ctx.textAlign='center';ctx.font='bold 13px Segoe UI';ctx.fillStyle='#172329';
    const name=knownCustomerName(s,order.regularId);
    if(name)ctx.font='bold 11px Segoe UI';
    ctx.fillText(`#${order.customerNumber}${name?` ${name}`:''}`,x,y+8);
    ctx.fillStyle='#fff1d5';ctx.font='11px Segoe UI';
    ctx.fillText(requestKnown(order)?{gin:'Gin & Tonic',whiskey:'Whiskey HB',water:'Sparkling Water'}[order.drink]:'Waiting to order',x,y+31);
  });
}
function wrapText(text, width) {
  const lines = [''];
  for (const word of text.split(' ')) {
    const last = lines.length - 1;
    if (lines[last] && lines[last].length + word.length + 1 > width) lines.push(word);
    else lines[last] += (lines[last] ? ' ' : '') + word;
  }
  return lines;
}
function drawDiary(s) {
  ctx.fillStyle='#101b23f5';ctx.fillRect(30,115,805,350);ctx.textAlign='left';
  ctx.fillStyle='#e4c387';ctx.font='bold 18px Segoe UI';
  ctx.fillText('SHARED DIARY · J to close · Service keeps running',48,143);
  const allEntries=publicDiary(s), entries=allEntries.slice(-3);
  ctx.fillStyle='#f2eadc';ctx.font='15px Segoe UI';
  if (!entries.length) ctx.fillText('Talk to a customer to discover their preferences.',48,180);
  entries.forEach((entry,i)=>{
    const y=180+i*90, last=entry.encounters.at(-1);
    ctx.fillStyle='#73d3c3';ctx.fillText(`${entry.name} · Familiarity ${entry.familiarity}${entry.nameKnown?'':`/${entry.nameThreshold}`}`,48,y);
    ctx.fillStyle='#f2eadc';ctx.fillText(entry.clue,48,y+21);
    ctx.fillText(last?`Day ${last.day}: ${last.drink} · ${last.outcome} · ${last.waitSeconds.toFixed(1)}s`:'First conversation · No completed visit yet.',48,y+42);
    ctx.fillStyle='#b7bebf';ctx.fillText(`${entry.summary.served} served · ${entry.summary.lost} confirmed orders lost · ${allEntries.length} discovered · Full history below the bar`,48,y+63);
  });
}
function drawDialogue(s) {
  const o=activeConversation(s), d=o?.dialogue;
  if (!customerWaiting(s) || !d || o.prepStep>0) return;
  const speaker=d.speaker==='customer'?routePosition(o.customerRoute,(s.serviceSeconds-o.walkStartedAt)/DINING_TIMING.walk):world.players.find(p=>p.id===d.playerId);
  const lines=wrapText(d.text, 46), height=64+lines.length*19;
  const x=Math.max(18,Math.min(WORLD.width-408,speaker.x-180)),y=Math.max(118,Math.min(WORLD.height-height-20,speaker.y-height-20)),width=390;
  ctx.fillStyle=d.speaker==='customer'?'#e4daf7':'#d4f2eb';
  ctx.beginPath();ctx.moveTo(x+width-24,y+height);ctx.lineTo(speaker.x,speaker.y-20);ctx.lineTo(x+width-48,y+height);ctx.closePath();ctx.fill();
  ctx.fillRect(x,y,width,height);ctx.strokeStyle='#172329';ctx.strokeRect(x,y,width,height);
  ctx.textAlign='left';ctx.fillStyle='#172329';ctx.font='bold 13px Segoe UI';
  ctx.fillText(d.speaker==='customer'?customerLabel(o, s):`P${d.playerId} · To customer #${o.customerNumber}`,x+12,y+20);
  ctx.font='15px Segoe UI';
  lines.forEach((line,i)=>ctx.fillText(line.trim(),x+12,y+43+i*19));
  ctx.font='12px Segoe UI';ctx.fillText(s.dialoguePilot?`E / Enter / A: ${orderPrompt(o)} · Reply options below`:`E / Enter / A: ${orderPrompt(o)} · 1/2/3: suggest`,x+12,y+height-12);
}
function draw() {
  const s = world.service;
  ctx.fillStyle = '#222e33'; ctx.fillRect(0, 0, WORLD.width, WORLD.height);
  ctx.fillStyle = '#37443f'; ctx.fillRect(0, 0, WORLD.width, 108);
  ctx.fillStyle = '#d9b981'; ctx.font = 'bold 21px Segoe UI'; ctx.fillText('SIPDIARY / SHARED SERVICE', 32, 46);
  ctx.fillStyle = '#b5c1ba'; ctx.font = '14px Segoe UI'; ctx.fillText(`${s.phase.toUpperCase()} · Day ${s.day}/${s.totalDays} · FUNCTION TEST MAP`, 32, 77);
  ctx.fillStyle = '#f2eadc'; ctx.font = 'bold 23px Segoe UI';
  ctx.fillText(barActive(s) ? shiftClock(s) : '', 586, 46);
  if (s.phase === 'overtime') {
    ctx.fillStyle = '#ffd65a'; ctx.font = 'bold 16px Segoe UI';
    ctx.fillText(`OVERTIME ${Math.ceil(TIMING.shift + TIMING.overtime - s.serviceSeconds)}s`, 674, 46);
  }
  drawPressure(s);
  drawDining(s);
  const activeAreas=world.players.map(p=>nearbyArea(p));
  for (const station of BAR_STATIONS) {
    if(station.id==='work'||station.id==='counter')continue;
    const r=station.rect, users=activeAreas.flatMap((a,i)=>a?.id===station.id?[i+1]:[]);
    ctx.fillStyle = users.length?'#50665e':'#4b5054'; ctx.fillRect(r.x,r.y,r.width,r.height);
    ctx.strokeStyle=users.length?'#f7e3a6':'#81918f';ctx.lineWidth=users.length?3:1;
    ctx.strokeRect(r.x,r.y,r.width,r.height);ctx.lineWidth=1;
    ctx.fillStyle='#f2eadc';ctx.textAlign='center';ctx.font='bold 13px Segoe UI';
    ctx.fillText(station.label,r.x+r.width/2,station.id==='counter'?r.y+14:station.id==='tap'?r.y+r.height-8:r.y+r.height/2);
    if(station.id==='tap'){ctx.strokeStyle='#bcd7df';ctx.lineWidth=4;ctx.beginPath();ctx.moveTo(r.x+20,r.y+35);ctx.lineTo(r.x+20,r.y+15);ctx.lineTo(r.x+48,r.y+15);ctx.lineTo(r.x+48,r.y+28);ctx.stroke();ctx.lineWidth=1;ctx.fillStyle='#87d3ef';ctx.beginPath();ctx.arc(r.x+48,r.y+36,4,0,Math.PI*2);ctx.fill();}
    if(users.length) {
      ctx.font='12px Segoe UI';
      ctx.fillText(users.map(id=>`P${id} ${controllers[id-1]==='agent'?'':id===1?'[E]':'[Enter / A]'}`).join(' · '),r.x+r.width/2,station.id==='counter'?r.y+r.height+16:r.y+r.height/2+18);
    }
  }
  for(const [i,slot] of WORK_SLOTS.entries()) {
    const r=slot.rect, occupants=world.players.filter(p=>nearbyArea(p)?.id==='work'&&nearbySlot(p)?.id===slot.id);
    ctx.fillStyle=occupants.length?'#50665e':'#4b5054';ctx.fillRect(r.x+2,r.y,r.width-4,r.height);
    ctx.strokeStyle=occupants.length?'#f7e3a6':'#81918f';ctx.strokeRect(r.x+2,r.y,r.width-4,r.height);
    ctx.textAlign='center';ctx.fillStyle='#f2eadc';ctx.font='12px Segoe UI';ctx.fillText(`WORK ${i+1}`,r.x+r.width/2,r.y+16);
    const cup=world.service.items.find(item=>item.id===world.service.slots[i]);
    if(cup){ctx.fillStyle=cup.invalid?'#ff9990':'#fff1d5';ctx.fillRect(r.x+30,r.y+23,14,18);ctx.fillText(`${cup.recipe || 'glass'} · ${cup.prepStep}/8`,r.x+r.width/2,r.y+55);}
    else ctx.fillText('Empty',r.x+r.width/2,r.y+43);
  }
  drawCustomers(s);
  world.players.forEach((p, i) => {
    const color = i ? '#ffc180' : '#73d3c3';
    ctx.beginPath(); ctx.arc(p.x, p.y, WORLD.radius, 0, Math.PI * 2); ctx.fillStyle = color; ctx.fill();
    ctx.fillStyle = '#172329'; ctx.font = 'bold 13px Segoe UI'; ctx.fillText(`P${p.id}`, p.x, p.y + 5);
    const cup=s.items.find(c=>c.holder===p.id);
    const carrying = !!cup;
    if(!carrying && controllers[i]!=='agent'){ctx.fillStyle=color;ctx.font='12px Segoe UI';ctx.fillText(`Recipe: ${$('recipe-'+p.id).value}`,p.x,p.y+32);}
    if (carrying) { ctx.fillStyle = cup.dirty ? '#a68c71' : '#fff1d5'; ctx.fillRect(p.x + 18, p.y - 20, 12, 18); ctx.font='bold 12px Segoe UI'; ctx.fillText(cup.dirty?'DIRTY':{gin:'GIN',whiskey:'HIGHBALL',water:'WATER','tap-water':'TAP WATER'}[cup.recipe] || 'GLASS',p.x+25,p.y-25); }
    ctx.fillStyle = color;
    $('p' + p.id).textContent = `${inputs[i].x || inputs[i].y ? 'Moving' : 'Idle'} · ${carrying ? cup.dirty?'Dirty cup · Take to sink':`Holding ${cup.recipe || 'glass'}` : 'Empty-handed'} · Successes ${p.count}`;
  });
  flashes = flashes.filter(f => f.until > world.elapsed);
  for (const f of flashes) {
    const p = world.players[f.playerId - 1]; ctx.fillStyle = f.type === 'interaction' ? '#f7e3a6' : '#ff9990';
    ctx.font = 'bold 14px Segoe UI'; ctx.fillText(f.type === 'interaction' ? f.action : f.reason, p.x, p.y - 32);
  }
  drawDialogue(s);
  if(started&&diaryOpen)drawDiary(s);
  if (!started || paused || !focused) {
    ctx.fillStyle = '#101b23cc'; ctx.fillRect(0, 0, WORLD.width, WORLD.height); ctx.fillStyle = '#f2eadc'; ctx.font = 'bold 24px Segoe UI';
    ctx.fillText(!started ? 'Choose players above, then start the game / test' : paused ? 'PAUSED' : 'Window unfocused · Click the bar to continue', 480, 245);
  }
  ctx.textAlign = 'left';
  $('movement').textContent = `${world.dualMoveSeconds.toFixed(2)} s`;
  $('interactions').textContent = world.dualInteractions;
  $('frame').textContent = world.frame;
  renderWeek();
  const visitor=activeConversation(s);
  $('customer').textContent = visitor ? `${customerLabel(visitor,s)} · ${visitor.dialogue?.text || 'Approach their seat to greet them.'}` : 'Visit a seated customer to take their order.';
  $('preparation').textContent = 'Visit seat → Remember customer ID, drink and seat → Prepare → Deliver to seat → Collect dirty cup → Wash at sink';
  $('next-step').textContent = 'Take orders at each customer’s seat. Seated customers do not display their orders. Use E / Enter / A to serve, collect or wash.';
  $('order').textContent = s.seats.map(t=>`${DINING_SEATS.find(a=>a.id===t.id).label}: ${t.state}${t.orderId?` · Customer #${s.orders.find(o=>o.id===t.orderId)?.customerNumber}`:''}`).join(' · ');
  $('stock').textContent = `${Object.entries(s.stock).map(([k,v]) => `${k} ${v}`).join(' · ')} · Cash $${s.cash} · Payments ${s.payments.length}`;
  $('holder').textContent = world.players.map(p=>{const c=s.items.find(c=>c.holder===p.id);return `P${p.id}: ${c?c.dirty?'dirty cup':c.recipe || 'empty glass':'empty-handed'}`;}).join(' · ');
}
function conversationForPlayer(s,playerId) {
  return [...s.queue].reverse().find(o=>o.conversation?.owner===playerId && o.prepStep===0);
}
function queueConversationChoice(playerId,index) {
  const o=conversationForPlayer(world.service,playerId);
  if(!started||paused||!focused||controllers[playerId-1]==='agent'||!o||o.customerReplyPending)return;
  pendingChoices[playerId-1]={choice:index,choiceRevision:o.conversation.revision,choiceOrderId:o.id};
  canvas.focus();
}
for(const id of [1,2])for(const index of [1,2])$('conversation-'+id+'-'+index).onclick=()=>queueConversationChoice(id,index);
function renderConversations(s) {
  $('conversation-panel').hidden=!started||!s.dialoguePilot||!barActive(s)||!s.queue.some(o=>o.conversation && o.prepStep===0);
  for(const id of [1,2]) {
    const o=conversationForPlayer(s,id),c=o?.conversation;
    $('conversation-'+id).hidden=!o;
    if(!o)continue;
    $('conversation-title-'+id).textContent=`P${id} · ${customerLabel(o,s)} · Reply ${c.turns}/3`;
    $('conversation-reply-'+id).textContent=o.customerReplyPending?'Customer is thinking…':o.dialogue.text;
    const refs=o.dialogue.eventIds||[];
    $('conversation-memory-'+id).textContent=c.memory?`Verified memory · ${c.memory.text}${refs.includes(c.memory.id)?' · Used in this reply':''}`:'First visit · No previous service memory.';
    $('conversation-ticket-'+id).textContent=c.phase==='ready'?`Agreed order: ${DRINK_NAMES[o.drink]} · E / Enter / A at the seat to confirm.`:`Current request: ${DRINK_NAMES[c.originalDrink]}`;
    const choices=conversationChoices(s,o);
    for(const index of [1,2]) {
      const button=$('conversation-'+id+'-'+index),choice=choices[index-1];
      button.hidden=!choice;button.textContent=choice?`${index===1?(id===1?'F':'Num 1 / LB'):(id===1?'G':'Num 2 / RB')} · ${choice.text}`:'';
      button.disabled=!choice||o.customerReplyPending||paused||!focused||controllers[id-1]==='agent';
    }
  }
}
function tick(now) {
  const dt = (now - last) / 1000; last = now;
  const pads = navigator.getGamepads ? Array.from(navigator.getGamepads()) : [];
  const pad = pads.find(p => p?.connected && p.mapping === 'standard');
  const identity = pad ? `${pad.index}: ${pad.id}` : '';
  if (identity !== padIdentity) { padIdentity = identity; log('gamepad_device', { device: identity || 'none' }); }
  for (const [i, mode] of controllers.entries()) {
    const label = !started ? 'Not started' : mode === 'agent' ? 'Agent · Local service agent' : `Human · ${mode === 'gamepad' ? 'Gamepad' : 'Keyboard'}`;
    $('p' + (i + 1) + '-label').textContent = `P${i + 1} · ${label}`;
    const hint = !started ? 'Choose controllers in game settings' : mode === 'agent' ? 'Automatic planning, movement and workbench use · No API calls'
      : mode === 'keyboard' ? i === 0 ? 'WASD move · E use · R take/place · Q pass · C recipe' : 'Arrows move · Enter use · Right Shift take/place · Slash pass · Numpad 0 recipe'
      : pad ? `Connected #${pad.index} · ${pad.id}` : 'No standard gamepad. Activate a controller or start a new week with keyboard.';
    $(i === 0 ? 'p1-device' : 'device').textContent = hint;
  }
  $('session-controllers').textContent = !started ? 'Configure your bar to begin' : controllers.map((m,i) => `P${i+1}: ${m === 'agent' ? 'Agent' : 'Human ' + m}`).join(' · ') + (requestedCustomerMode === 'agent' ? ' · Customers: Agent (scripted fallback available)' : ' · Customers: Scripted');
  if (started && focused && !paused) {
    if(world.service.posSession?.playerId===2 && controllers[1]==='gamepad') {
      const command=pad?.buttons[1]?.pressed?'close':pad?.buttons[0]?.pressed?'confirm':(pad?.buttons[12]?.pressed||pad?.axes[1]<-.5)?'up':(pad?.buttons[13]?.pressed||pad?.axes[1]>.5)?'down':'';
      if(command&&command!==posPad)posCommand(command);posPad=command;
    }else posPad='';
    if(world.service.phase==='planning'&&controllers[1]==='gamepad') {
      const code=pad?.buttons[0]?.pressed?'Enter':(pad?.buttons[12]?.pressed||pad?.axes[1]<-.5)?'ArrowUp':(pad?.buttons[13]?.pressed||pad?.axes[1]>.5)?'ArrowDown':(pad?.buttons[14]?.pressed||pad?.axes[0]<-.5)?'ArrowLeft':(pad?.buttons[15]?.pressed||pad?.axes[0]>.5)?'ArrowRight':'';
      if(code&&code!==planningPad)planningKey(code,true);
      planningPad=code;
    } else planningPad='';
    agentWait += Math.max(0, Math.min(dt, 0.05));
    if (agentWait >= 0.35) {
      agentWait = 0;
      const proposal = nextAgentWeekAction(world.service, controllers);
      if (proposal) actWeek(proposal.action, { source: 'agent', playerId: proposal.playerId });
    }
  }
  if (started && focused && !paused && (barActive(world.service) || world.service.phase === 'planning')) {
    const serving = barActive(world.service);
    inputs = serving ? playerInputs(world, controllers, keys, pad) : [neutral(), neutral()];
    for(let i=0;i<2;i++)if(pendingChoices[i]){Object.assign(inputs[i],pendingChoices[i]);pendingChoices[i]=null;}
    for (let i=0;i<2;i++) if (controllers[i]!=='agent' && $('recipe-'+(i+1)).value!=='ticket') inputs[i].recipe=$('recipe-'+(i+1)).value;
    for (let i = 0; i < 2; i++) if (serving && controllers[i] === 'agent') {
      const intent = agentDecision(playerObservation(world, i + 1, inputs[1 - i], controllers[1 - i] !== 'agent'));
      const key = `${intent.orderId}:${intent.task}`;
      if (lastIntents[i] !== key) {
        lastIntents[i] = key;
        log('agent_intent', { playerId: i + 1, policy: PLAYER_AGENT, task: intent.task, label: intent.label, target: intent.target, orderId: intent.orderId, planForFrame: world.frame + 1 });
      }
    }
    if(world.service.posSession)inputs[world.service.posSession.playerId-1]=neutral();
    for (const event of step(world, inputs, dt)) {
      log(event.type, event);
      if(event.type==='pos_opened'){posRow=0;posPad=event.playerId===2?'confirm':'';$('pos-message').textContent='';clearPOSKeys(event.playerId);$('pos-title').focus();}
      if (event.type === 'shift_closed') $('status').textContent = event.overtime ? 'Midnight. Finish deliveries and cleanup in overtime.' : 'Midnight. New orders are closed.';
      if (event.type === 'customer_departed') $('status').textContent = `${event.orderId} left · ${event.reason}`;
      if (event.type === 'shift_settled') $('status').textContent = `Day ${event.day} settled. Review the receipt.`;
      if (event.type === 'customer_arrived') $('status').textContent = `Customer #${event.customerNumber} arrived! Meet them at their seat.`;
      if (event.type.startsWith('interaction')) flashes.push({ ...event, until: world.elapsed + 0.9 });
      if (event.type.startsWith('interaction')) $('status').textContent = `P${event.playerId} · ${event.action || ''} · ${event.reason || 'Success'} · frame ${event.frame}`;
      if(event.action==='delivered'){const o=world.service.orders.find(o=>o.id===event.orderId);if(o?.feedback)$('status').textContent=`Delivered · ${o.feedback==='liked'?'This suits my taste. Thank you!':o.feedback==='disliked'?'I was willing to try it, but the flavor is not for me.':'Thank you. This is fine.'}`;}
      if(event.action==='water_served') $('status').textContent=`Customer water served · +${event.patienceAdded}s patience`;
      if (event.type === 'dual_interaction') $('status').textContent = `Dual interaction! P1 + P2 acted in the same frame ${event.frame}.`;
    }
    if (world.frame % 15 === 0 && inputs.some(input => input.x || input.y)) log('move_sample', {
      players: world.players.map(({ id, x, y }) => ({ id, x, y })), inputs,
    });
  }
  draw(); requestAnimationFrame(tick);
}
function actWeek(action, actor = { source: 'operator' }) {
  if (!started) { $('status').textContent = 'Choose players and start before changing the week.'; return; }
  if (paused || !focused) { $('status').textContent = 'Resume or focus the game before changing the week.'; $('planning-feedback').textContent=$('status').textContent; return; }
  if (actor.source !== 'agent' && (controllers.every(m => m === 'agent') ||
      (action.type === 'ready' && controllers[action.playerId - 1] === 'agent'))) return;
  const result = weekAction(world.service, action, { ...actor, source:actor.source==='agent'?'agent':'human' }, log);
  log(result.ok ? 'week_action' : 'week_rejected', { action, actor, ...result, day: world.service.day, cash: world.service.cash,
    planningRevision:world.service.planningRevision,menu:[...world.service.menu],draft:{...world.service.draft},ready:[...world.service.ready],confirmations:{...world.service.confirmations} });
  $('status').textContent = result.ok ? `${action.type} · ${result.responseId || world.service.phase}` : result.reason;
  $('planning-feedback').textContent=paused?'Planning is paused.':result.ok?(action.type==='ready'?`P${action.playerId} confirmed the current plan.`:'Plan updated. Both players must confirm again.'):result.reason;
  clearInput('week_action'); renderWeek();
}
for (const key of Object.keys(INGREDIENTS)) {
  const updateDraft = event => {
    const quantity=Number(event.target.value);
    if (quantity!==world.service.draft[key]) actWeek({ type: 'draft', ingredient: key, quantity });
    event.target.value = world.service.draft[key];
  };
  for(const [suffix,delta] of [['minus',-1],['plus',1]])$('buy-'+key+'-'+suffix).onclick=()=>actWeek({type:'draft',ingredient:key,quantity:Math.max(0,Math.min(999,world.service.draft[key]+delta))});
  // Commit on input, before the next render can restore an uncommitted value.
  $('buy-' + key).oninput = updateDraft;
  $('buy-' + key).onchange = updateDraft;
}
for(const [id,delta] of [['menu-prev',-1],['menu-next',1]])$(id).onclick=()=>{
 const index=menuOptions.findIndex(m=>m.join(',')===world.service.menu.join(','));actWeek({type:'menu',menu:menuOptions[(index+delta+3)%3]});
};
$('planning-pause').onclick=()=> $('pause').onclick();
$('planning-export').onclick=()=> $('export').onclick();
$('planning-reset').onclick=()=> $('reset').onclick();
$('menu-choice').onchange = event => actWeek({ type: 'menu', menu: event.target.value.split(',') });
for (const playerId of [1, 2]) $('ready-' + playerId).onclick = () => actWeek({ type: 'ready', playerId });
$('decline').onclick = () => actWeek({ type: 'decline', orderId: (activeConversation(world.service)?.id || 'none') });
$('next').onclick = () => actWeek({ type: 'next' });
function toggleDiary() {
  if (!started) return;
  diaryOpen = !diaryOpen;
  log('diary_view', { open: diaryOpen });
  canvas.focus();
}
$('diary-toggle').onclick = toggleDiary;
for (const drink of ['gin', 'whiskey', 'water']) $('recommend-' + drink).onclick = () => {
  actWeek({ type: 'recommend', drink, orderId: (activeConversation(world.service)?.id || 'none') }); canvas.focus();
};
for (const id of [1,2]) $('recipe-'+id).onchange = () => {
  log('recipe_selection',{playerId:id,recipe:$('recipe-'+id).value});
  canvas.focus();
};
function renderWeek() {
  const s = world.service, t = totals(s);
  const screen=!started?'setup':s.phase==='planning'?'planning':'gameplay';
  $('planning').hidden=screen!=='planning';$('gameplay').hidden=screen!=='gameplay';
  if(screen!==displayedScreen){displayedScreen=screen;if(screen==='planning'){planningRows=[0,0];$('planning-feedback').textContent='';}if(started)focusCurrentScreen();}
  $('planning-day').textContent=`DAY ${s.day} / ${s.totalDays} · BEFORE OPENING`;
  $('planning-cash').textContent=`$${s.cash}`;$('planning-cost').textContent=`$${draftCost(s)}`;$('planning-left').textContent=`$${s.cash-draftCost(s)}`;
  for(let row=0;row<7;row++){const who=[1,2].filter(id=>controllers[id-1]!=='agent' && planningRows[id-1]===row);$('planning-cursor-'+row).textContent=who.map(id=>`P${id} selected`).join(' · ');$('planning-row-'+row).classList?.toggle('is-selected',who.length>0);}
  $('planning-pause').textContent=paused?'Resume':'Pause';$('planning-export').disabled=!started;

  const pos=s.posSession;
  $('pos-panel').hidden=!started||!pos;
  if(pos){
    $('pos-owner').textContent=`P${pos.playerId} managing · Service keeps running`;
    $('pos-stock').textContent=Object.entries(s.stock).map(([k,n])=>`${k}: ${n}`).join('\n')+`\nCash: $${s.cash}`;
    $('pos-controls').textContent=pos.playerId===1?'W/S select · E apply · Esc close':controllers[1]==='gamepad'?'D-pad select · A apply · B close':'Arrows select · Enter apply · Esc close';
    for(const i of [0,1,2]){$('pos-menu-'+i).disabled=paused||s.phase!=='service';$('pos-menu-'+i).setAttribute?.('aria-pressed',String(s.menu.join(',')===menuOptions[i].join(',')));}
    ['pos-menu-0','pos-menu-1','pos-menu-2','pos-end','pos-close'].forEach((id,i)=>$(''+id).classList?.toggle('pos-active',i===posRow));
    $('pos-end').disabled=paused||!barActive(s);$('pos-close').disabled=paused;
  }
  $('week').textContent = `Day ${s.day}/${s.totalDays} · ${s.totalDays<7?'Short test · ':''}${s.phase} · Cash $${s.cash} · Net profit $${t.profit}${s.totalDays===7?' / $30 target':''}${s.result ? ' · ' + s.result : ''}`;
  for (const id of [1,2]) {
    $('recipe-control-'+id).hidden = !started || controllers[id-1]==='agent';
    $('recipe-'+id).disabled = !started || paused || !barActive(s) || controllers[id-1]==='agent';
  }
  $('planning').hidden = !started || s.phase !== 'planning'; $('service-controls').hidden = !started || s.phase !== 'service'; $('next').hidden = !started || s.phase !== 'settlement';
  if(s.dialoguePilot)$('service-controls').hidden=true;
  renderConversations(s);
  $('planning-clock').textContent = 'No timer · Both players must confirm the current menu and purchases';
  $('draft-cost').textContent = `Purchase $${draftCost(s)} · Cash after purchase $${s.cash - draftCost(s)} · Ready: ${s.ready.map(id => 'P' + id).join(', ') || 'Neither player'}`;
  $('menu-choice').value = s.menu.join(',');
  for (const key of Object.keys(INGREDIENTS)) if (document.activeElement !== $('buy-' + key)) $('buy-' + key).value = s.draft[key];
  const automated = controllers.every(m => m === 'agent');
  $('diary-toggle').disabled = !started;
  $('diary-toggle').textContent = `${diaryOpen ? 'Hide' : 'Show'} diary in bar (J)`;
  $('diary-toggle').setAttribute?.('aria-pressed', String(diaryOpen));
  for (const drink of ['gin', 'whiskey', 'water']) {
    $('recommend-' + drink).disabled = !started || paused || automated || s.phase !== 'service' || ((activeConversation(s) || s.order).recommendations || 0) >= profileForOrder(activeConversation(s) || s.order).ordering.recommendationLimit ||
      !activeConversation(s) || activeConversation(s).status !== 'open' || (activeConversation(s) || s.order).dialogue?.stage !== 'request' || !s.menu.includes(drink);
  }
  const diary = publicDiary(s);
  $('diary').textContent = diary.length ? diary.map(entry => `${entry.name} — Familiarity ${entry.familiarity}${entry.nameKnown?'':`/${entry.nameThreshold} to learn name`} — ${entry.clue}\n` +
    `${entry.summary.served} served · ${entry.summary.lost} confirmed orders lost · ${entry.summary.unserved} unserved\n` +
    entry.encounters.map(e => `Day ${e.day}: ${e.drink} · ${e.outcome} · ${e.waitSeconds.toFixed(1)}s` +
      (e.feedback ? ` · Feedback: ${e.feedback}` : '') +
      (e.conversation ? ` · Conversation: ${e.conversation.map(t=>`${t.action} → ${t.decision}`).join('; ')}` : '') +
      (e.offers.length ? ` · Offers: ${e.offers.map(o => `${o.drink} (${o.responseId})`).join(', ')}` : '')).join('\n')).join('\n\n')
    : 'Talk to a stranger to discover a clue. Serve their correct drink twice to learn their name. Verified outcomes appear here after each visit.';
  for (const id of [1, 2]) {
    $('ready-' + id).disabled = !started || paused || controllers[id - 1] === 'agent' || s.ready.includes(id);
    $('ready-' + id).textContent = `P${id} ${controllers[id - 1] === 'agent' && started ? 'Agent' : 'Confirm plan'}${s.ready.includes(id) ? ' · Confirmed' : ''}`;
  }
  $('menu-choice').disabled = !started || paused || automated || s.phase!=='planning';
  for(const id of ['menu-prev','menu-next'])$(id).disabled=$('menu-choice').disabled;
  for (const key of Object.keys(INGREDIENTS)) {
    const disabled=!started||paused||automated||s.phase!=='planning';$('buy-'+key).disabled=disabled;
    $('buy-'+key+'-minus').disabled=disabled||s.draft[key]===0;
    $('buy-'+key+'-plus').disabled=disabled||s.draft[key]>=999||draftCost(s)+INGREDIENTS[key]>s.cash;
    $('planning-stock-'+key).textContent=`In stock: ${s.stock[key]} · Buying: ${s.draft[key]}`;
  }
  $('decline').disabled = !started || paused || automated || !activeConversation(s) || activeConversation(s).status !== 'open';
  $('next').disabled = !started || paused || automated;
  $('ledger').textContent = s.ledger.map(r => `Day ${r.day} · ${r.type} · $${r.amount} · Balance $${r.balance}`).join('\n') || 'Opening cash $100. No transactions yet.';
  $('receipt').textContent = s.receipts.map(r => `Day ${r.day}: sales $${r.sales}, tips $${r.tips}, purchases $${r.purchases}, rent $${r.rent}, profit $${r.profit}, cash $${r.cash}. Lost ${r.lost}, left before ordering ${r.unserved}, unadmitted ${r.unadmitted}, overtime ${r.overtimeSeconds.toFixed(1)}s. Uncleared tables ${r.dirtySeats || 0}.${r.endedEarly?' Closed early.':''} Stock ${JSON.stringify(r.stock)}. Discarded ${JSON.stringify(r.waste)}.`).join('\n');
}
reset(); renderWeek(); requestAnimationFrame(tick);

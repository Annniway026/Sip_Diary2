import { BAR_STATIONS, PREPARATION } from '../src/preparation.js';
import test from 'node:test';
import assert from 'node:assert/strict';
import { createWeek, weekAction as action, totals, advanceWeek, finishWeekTick, dailyArrivalSchedule } from '../src/economy.js';
import { createWorld, step, neutral } from '../src/core.js';
const open = s => { action(s, { type: 'ready', playerId: 1 }); action(s, { type: 'ready', playerId: 2 }); };
const close = s => { advanceWeek(s, 150); finishWeekTick(s); };
const buy = (s, ingredient, quantity) => action(s, { type: 'draft', ingredient, quantity });
function serve(w, drink) {
  const s = w.service;
  const nextSlot = dailyArrivalSchedule(s.day, s.dining)[s.nextArrival];
  advanceWeek(s, Math.max(0, nextSlot - s.serviceSeconds), () => (s.menu.indexOf(drink) + 0.5) / s.menu.length);
  drink=s.order.drink;
  const act = () => { step(w, [neutral(), neutral()], 0); return step(w, [{ ...neutral(), interact: true }, neutral()], .016); };
  for (const [stationId] of PREPARATION) { Object.assign(w.players[0], (({x,y})=>({x,y}))(BAR_STATIONS.find(t=>t.id===stationId))); if(stationId==='work'&&s.item?.holder===1){step(w,[neutral(),neutral()],0);step(w,[{...neutral(),pickup:true},neutral()],0);}
if(stationId==='counter'&&s.item?.holder?.startsWith?.('slot-')){const t=BAR_STATIONS.find(a=>a.id==='work');Object.assign(w.players[0],{x:t.x,y:t.y});step(w,[neutral(),neutral()],0);step(w,[{...neutral(),pickup:true},neutral()],0);Object.assign(w.players[0],(({x,y})=>({x,y}))(BAR_STATIONS[0]));}
if(stationId==='counter'&&s.order.prepStep===0){act();act();}act(); }
}
test('scripted seven-day week reconciles every balance, purchases, stock and rent', () => {
  const w = createWorld({ service: true }); w.service = createWeek({ dining: false }); const s = w.service;
  for (let day = 1; day <= 7; day++) {
    for (const k of ['gin', 'tonic', 'garnish', 'whiskey', 'soda']) buy(s, k, 2);
    open(s); serve(w, 'gin'); serve(w, 'gin');
    close(s);
    const snapshot = structuredClone(s);
    close(s); assert.deepEqual(s, snapshot);
    if (day < 7) action(s, { type: 'next' });
  }
  assert.equal(s.cash, 100 + totals(s).profit);
  assert.equal(s.payments.reduce((n,p)=>n+p.amount,0),totals(s).sales);
  assert.equal(s.result, totals(s).profit>=30?'Successful week':'Week completed below target'); assert.equal(s.receipts.length, 7);
  assert.equal(s.payments.length, 14); assert.equal(new Set(s.payments.map(p => p.itemId)).size, 14);
  let balance = 100; for (const r of s.ledger) { balance += r.amount; assert.equal(r.balance, balance); }
  assert.equal(s.cash, balance); assert.ok(Object.values(s.stock).every(q=>q>=0));
});
test('invalid drafts are atomic; editing clears votes; purchases cannot replay', () => {
  const s = createWeek({ dining: false }); buy(s, 'gin', 3); action(s, { type: 'ready', playerId: 1 });
  for (const quantity of [-1, .5, NaN, Infinity, 9999, 100]) {
    const before = structuredClone(s); assert.equal(buy(s, 'gin', quantity).ok, false); assert.deepEqual(s, before);
  }
  buy(s, 'soda', 2); assert.deepEqual(s.ready, []); open(s);
  assert.equal(s.cash, 92); open(s); assert.equal(s.cash, 92);
  assert.equal(buy(s, 'gin', 1).ok, false);
});
test('all recipes, menu constraints and carryover use shared service', () => {
  const w = createWorld({ service: true }); w.service = createWeek({ dining: false }); const s = w.service;
  assert.equal(action(s, { type: 'menu', menu: ['gin'] }).ok, false);
  action(s, { type: 'menu', menu: ['gin', 'whiskey', 'water'] });
  for (const [k,q] of Object.entries({ gin: 1, tonic: 1, whiskey: 1, garnish: 2, soda: 3 })) buy(s,k,q);
  open(s); for (const drink of ['gin','whiskey','water']) serve(w,drink);
  assert.equal(s.cash, 125); close(s); action(s,{type:'next'});
  assert.equal(s.stock.soda,1); assert.equal(s.cash,115);
});
test('close discards prepared stock without charging twice, and service locks outside shift', () => {
  const w = createWorld({service:true}); w.service=createWeek({ dining: false }); const s=w.service;
  buy(s,'soda',1); open(s); advanceWeek(s, 0, () => .99);
  for (const [id] of PREPARATION.slice(0,7)) {
    Object.assign(w.players[0], (({x,y})=>({x,y}))(BAR_STATIONS.find(t=>t.id===id)));
    if(id==='work'&&s.item?.holder===1){step(w,[neutral(),neutral()],0);step(w,[{...neutral(),pickup:true},neutral()],0);}
    if(id==='counter'&&s.order.prepStep===0)for(let i=0;i<2;i++){step(w,[neutral(),neutral()],0);step(w,[{...neutral(),interact:true},neutral()],0);}
    step(w,[neutral(),neutral()],0); step(w,[{...neutral(),interact:true},neutral()],.016);
  }
  close(s); assert.equal(s.item.holder,'discarded'); assert.equal(s.cash,89);
  assert.deepEqual(s.receipts[0].waste,{soda:1});
  const before=structuredClone(s);
    step(w,[neutral(),neutral()],0); step(w,[{...neutral(),interact:true},neutral()],.016); assert.deepEqual(s,before);
});
test('below-target week and bankruptcy are terminal; zero cash may continue', () => {
  const s=createWeek({ dining: false }); for(let i=1;i<=7;i++){open(s);close(s);if(i<7)action(s,{type:'next'});}
  assert.equal(s.result,'Week completed below target'); assert.equal(s.cash,30);
  assert.equal(action(s,{type:'next'}).ok,false);
  const b=createWeek({ dining: false }); buy(b,'soda',90);open(b);close(b);assert.equal(b.cash,0);assert.equal(b.phase,'settlement');
  action(b,{type:'next'});open(b);close(b);assert.equal(b.result,'Bankrupt');
});

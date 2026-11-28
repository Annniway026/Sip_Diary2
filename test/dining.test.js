import test from 'node:test';
import assert from 'node:assert/strict';
import { createWorld, step } from '../src/core.js';
import { createWeek, weekAction, advanceWeek, finishWeekTick, dailyArrivalSchedule } from '../src/economy.js';
import { resolveService } from '../src/service.js';
import { BAR_STATIONS, WORK_SLOTS, DINING_SEATS, WORK_AREA, inWorkArea, canServeSeat, customerRoute, routePosition } from '../src/map.js';
import { playerInputs, nextAgentWeekAction } from '../src/controllers.js';

function setup() {
  const w=createWorld();w.service=createWeek();w.random=()=>0;
  Object.assign(w.service.stock,{gin:10,whiskey:10,tonic:10,soda:10,garnish:10});
  for(const playerId of [1,2])weekAction(w.service,{type:'ready',playerId});
  advanceWeek(w.service,0,w.random);return w;
}
function use(w, station, action='interact', playerId=1, recipe='gin') {
  const target=[...BAR_STATIONS,...DINING_SEATS,...WORK_SLOTS].find(t=>t.id===station);
  Object.assign(w.players[playerId-1],{x:target.x,y:target.y});
  const events=[];resolveService(w,[{playerId,action,recipe}],(type,d)=>events.push({type,...d}));return events;
}
const confirm=(w,playerId=1)=>{
  const o=w.service.queue.find(o=>o.prepStep===0 && o.seatId);
  if(w.service.serviceSeconds<o.seatedAt)advanceWeek(w.service,o.seatedAt-w.service.serviceSeconds,w.random);
  use(w,o.seatId,'interact',playerId);use(w,o.seatId,'interact',playerId);return use(w,o.seatId,'interact',playerId);
};
function prepare(w, recipe='gin') {
  use(w,'glass');use(w,'ice');use(w,'materials','interact',1,recipe);
  use(w,'slot-1','pickup');for(let i=0;i<3;i++)use(w,'slot-1');use(w,'slot-1','pickup');
}

test('default dining has exactly three daily visitors, seats are self-selected and orders can coexist',()=>{
  const w=setup(),s=w.service;
  assert.deepEqual(dailyArrivalSchedule(1),[0,18,36]);
  confirm(w);const first=s.orders[0];assert.equal(first.seatId,'seat-1');
  assert.equal(first.seatedAt,3);assert.equal(s.seats[0].state,'Occupied');
  advanceWeek(s,18,w.random);w.random=()=>.99;confirm(w);
  assert.equal(s.orders[1].seatId,'seat-2');assert.equal(first.prepStep,1);
  advanceWeek(s,18,w.random);
  assert.equal(s.orders[2].seatId,'seat-6','third arrival uses the third grid seat');
  assert.equal(s.orders[2].seatKind,'bar');
  assert.equal(s.orders[2].prepStep,0);
  assert.equal(s.orders.length,3);
});

test('seat delivery validates actual drink, recipient and walk completion without duplicate payment',()=>{
  const w=setup(),s=w.service;
  assert.ok(use(w,'seat-1').some(e=>e.reason==='customer_walking'));
  confirm(w);prepare(w);
  assert.equal(s.payments.length,0);
  advanceWeek(s,4,w.random);
  assert.ok(use(w,'seat-2').some(e=>e.reason==='wrong_station'));
  assert.ok(use(w,'counter').some(e=>e.reason==='out_of_range'));
  assert.equal(s.payments.length,0);
  use(w,'seat-1');use(w,'seat-1');
  assert.equal(s.payments.length,1);assert.equal(s.payments[0].customerId,s.orders[0].customerId);
  assert.equal(s.seats[0].state,'Eating');
  assert.equal(s.relationships.nico.familiarity,1);
  const wrong=setup();confirm(wrong);prepare(wrong,'water');advanceWeek(wrong.service,4,wrong.random);
  assert.ok(use(wrong,'seat-1').some(e=>e.reason==='wrong_drink'));
  assert.equal(wrong.service.payments.length,0);
  use(wrong,'sink');assert.equal(wrong.service.orders[0].prepStep,1);
});

test('drinking leaves a dirty seat; only collection plus sink washing reopens it',()=>{
  const w=setup(),s=w.service;confirm(w);prepare(w);advanceWeek(s,4,w.random);use(w,'seat-1');
  advanceWeek(s,10,w.random);assert.equal(s.seats[0].state,'Dirty');assert.equal(s.items[0].dirty,true);
  use(w,'seat-1');assert.equal(s.seats[0].state,'Dirty');assert.equal(s.items[0].holder,1);
  assert.ok(use(w,'glass').some(e=>e.reason==='wash_at_sink'));
  advanceWeek(s,2,w.random);assert.equal(s.orders[1].seatId,'seat-2','Dirty bar seat remains excluded while its cup is carried');
  use(w,'sink');assert.equal(s.seats[0].state,'Clean');assert.equal(s.items[0].holder,'washed');
  advanceWeek(s,17,w.random);assert.equal(s.orders[2].seatId,'seat-1','cleaned bar seat takes priority over empty dining tables');
  use(w,'sink');assert.equal(s.payments.length,1);assert.equal(s.relationships.nico.familiarity,1);
});

test('confirmed customer expiry releases their reserved seat and cup exactly once',()=>{
  const w=setup(),s=w.service;confirm(w);use(w,'glass');
  advanceWeek(s,110,w.random);assert.equal(s.orders[0].status,'lost');
  assert.notEqual(s.seats[0].orderId,s.orders[0].id,'released seat can be immediately reused by a later arrival');assert.equal(s.items[0].holder,'discarded');
  assert.equal(s.relationships.nico.summary.lost,1);advanceWeek(s,1,w.random);
  assert.equal(s.relationships.nico.summary.lost,1);
});

test('closing allows cleanup and dirty seats persist into the next day if neglected',()=>{
  const w=setup(),s=w.service;confirm(w);prepare(w);advanceWeek(s,4,w.random);use(w,'seat-1');
  advanceWeek(s,116,w.random);finishWeekTick(s);assert.equal(s.phase,'overtime');
  advanceWeek(s,30,w.random);finishWeekTick(s);assert.equal(s.phase,'settlement');
  assert.equal(s.receipts[0].dirtySeats,1);weekAction(s,{type:'next'});assert.equal(s.seats[0].state,'Dirty');
});

test('two agents finish three-customer dining days with washing, reconciled payments and no lost orders',()=>{
  const w=createWorld();w.service=createWeek({days:2});w.random=()=>0;
  const modes=['agent','agent'],events=[];let wait=0;
  for(let i=0;i<7000 && w.service.phase!=='result';i++) {
    wait+=.05;if(wait>=.35){wait=0;const p=nextAgentWeekAction(w.service,modes);if(p)weekAction(w.service,p.action);}
    events.push(...step(w,playerInputs(w,modes,new Set(),null),.05));
  }
  const s=w.service;
  assert.equal(s.result,'Test completed (2 days)');
  assert.equal(s.orders.length,6);assert.equal(s.payments.length,6);
  assert.equal(s.receipts.reduce((n,r)=>n+r.lost+r.unserved+r.unadmitted,0),0);
  assert.equal(events.filter(e=>e.action==='washed').length,6);
  assert.ok(s.seats.every(t=>['Empty','Clean'].includes(t.state)));
  assert.equal(s.cash,100+s.ledger.reduce((n,r)=>n+r.amount,0));
  for(const k of ['gin','tonic','soda','garnish']) {
    const bought=s.ledger.filter(r=>r.type==='purchase');assert.equal(bought.length,2);
    assert.ok(s.stock[k]>=0);
  }
});


test('two players can prepare independent cups and deliver their own orders in one frame',()=>{
  const w=setup(),s=w.service;confirm(w);prepare(w);
  // Leave player 1 holding the first completed cup while player 2 takes the next order.
  advanceWeek(s,18,w.random);
  confirm(w,2);
  for(const station of ['glass','ice','materials'])use(w,station,'interact',2);
  use(w,'slot-2','pickup',2);for(let i=0;i<3;i++)use(w,'slot-2','interact',2);use(w,'slot-2','pickup',2);
  assert.equal(s.items.filter(c=>typeof c.holder==='number').length,2);
  advanceWeek(s,4,w.random);
  s.orders.slice(0,2).forEach((o,i)=>{const t=DINING_SEATS.find(t=>t.id===o.seatId);Object.assign(w.players[i],{x:t.x,y:t.y});});
  const events=[];resolveService(w,[{playerId:1,action:'interact'},{playerId:2,action:'interact'}],(type,d)=>events.push({type,...d}));
  assert.equal(s.payments.length,2);assert.equal(new Set(s.payments.map(p=>p.itemId)).size,2);
  assert.equal(events.filter(e=>e.action==='delivered').length,2);
});

test('simultaneous collection cannot duplicate a dirty cup and washing cannot clear another table',()=>{
  const w=setup(),s=w.service;confirm(w);prepare(w);advanceWeek(s,4,w.random);use(w,'seat-1');advanceWeek(s,10,w.random);
  for(const p of w.players)Object.assign(p,{x:DINING_SEATS[0].x,y:DINING_SEATS[0].y});
  const events=[];resolveService(w,[{playerId:1,action:'interact'},{playerId:2,action:'interact'}],(type,d)=>events.push({type,...d}));
  assert.equal(events.filter(e=>e.action==='dirty_cup_collected').length,1);
  assert.equal(s.items[0].holder,1);assert.equal(s.seats[0].state,'Dirty');
  use(w,'sink','interact',2);assert.equal(s.seats[0].state,'Dirty');
  use(w,'sink');assert.equal(s.seats[0].state,'Clean');
});


test('upper/right bar seats are served inside the work area, perimeter dining seats require leaving it',()=>{
  const bars=DINING_SEATS.filter(t=>t.kind==='bar'),tables=DINING_SEATS.filter(t=>t.kind==='table');
  assert.equal(bars.length,6);assert.equal(tables.length,3);
  for(const t of bars){assert.ok(inWorkArea(t));assert.ok(canServeSeat(t,t));assert.ok(!inWorkArea(t.customer));assert.equal(canServeSeat(t.customer,t),false);}
  for(const t of tables){assert.ok(!inWorkArea(t));assert.ok(t.rect.y+t.rect.height<WORK_AREA.y);assert.ok(canServeSeat(t,t));assert.equal(canServeSeat({x:500,y:650},t),false);}
  for(const t of DINING_SEATS){
    const route=customerRoute(t);assert.deepEqual(routePosition(route,1),t.customer);
    for(let i=0;i<=100;i++) {
      const p=routePosition(route,i/100);assert.ok(!inWorkArea(p),'customer never enters the shared work area');
      for(const table of tables) assert.ok(!(p.x>table.rect.x && p.x<table.rect.x+table.rect.width && p.y>table.rect.y && p.y<table.rect.y+table.rect.height),'customer route avoids table furniture');
    }
  }
});

test('bar priority, dirty-seat exclusion and ID mappings survive cleaning and later seating',()=>{
  const w=setup(),s=w.service;
  for(const t of s.seats.filter(t=>['seat-6','seat-7','seat-8','seat-9'].includes(t.id)))t.state='Occupied';
  advanceWeek(s,36,w.random);
  assert.deepEqual(s.orders.map(o=>o.seatId),['seat-1','seat-2','seat-3']);
  for(const o of s.orders){const t=s.seats.find(t=>t.id===o.seatId);assert.equal(t.customerId,o.customerId);assert.equal(t.orderId,o.id);}
  const o=s.orders[2];advanceWeek(s,3,w.random);
  for(let i=0;i<3;i++)use(w,o.seatId);
  prepare(w);assert.equal(s.items[0].orderId,o.id);
  use(w,'seat-1');assert.equal(s.payments.length,0,'inside-work-area delivery cannot reach the dining guest');
  use(w,o.seatId);assert.equal(s.payments[0].customerId,o.customerId);assert.equal(s.seats.find(t=>t.id===o.seatId).state,'Eating');
  advanceWeek(s,10,w.random);assert.equal(s.seats.find(t=>t.id===o.seatId).state,'Dirty');
  use(w,o.seatId);assert.equal(s.seats.find(t=>t.id===o.seatId).state,'Dirty');use(w,'sink');assert.equal(s.seats.find(t=>t.id===o.seatId).state,'Clean');
  assert.equal(s.seats.find(t=>t.id===o.seatId).customerId,null);
});

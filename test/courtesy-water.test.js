import test from 'node:test';
import assert from 'node:assert/strict';
import {createWorld} from '../src/core.js';
import {createWeek,weekAction,advanceWeek,finishWeekTick,patience} from '../src/economy.js';
import {resolveService} from '../src/service.js';
import {BAR_STATIONS,DINING_SEATS,WORK_SLOTS} from '../src/map.js';
import {playerObservation,agentDecision} from '../src/controllers.js';
function setup(){const w=createWorld();w.service=createWeek();w.random=()=>0;Object.assign(w.service.stock,{gin:5,tonic:5,garnish:5,soda:5});for(const playerId of [1,2])weekAction(w.service,{type:'ready',playerId});advanceWeek(w.service,0,w.random);return w;}
function use(w,id,action='interact',playerId=1){const a=[...BAR_STATIONS,...DINING_SEATS,...WORK_SLOTS].find(a=>a.id===id);Object.assign(w.players[playerId-1],{x:a.x,y:a.y});const events=[];resolveService(w,[{playerId,action}],(type,d)=>events.push({type,...d}));return events;}
function confirm(w,id='seat-1'){for(let i=0;i<3;i++)use(w,id);}
function water(w,playerId=1){use(w,'glass','pickup',playerId);use(w,'tap','interact',playerId);}
function prepare(w){use(w,'glass');use(w,'ice');use(w,'materials');use(w,'slot-1','pickup');for(let i=0;i<3;i++)use(w,'slot-1');use(w,'slot-1','pickup');}

test('tap water restores low patience once without changing stock, payment, relationship or the ordered drink',()=>{
 const w=setup(),s=w.service,o=s.orders[0],stock={...s.stock};water(w);
 assert.ok(use(w,'seat-1').some(e=>e.reason==='customer_unavailable'));
 advanceWeek(s,4,w.random);assert.ok(use(w,'seat-1').some(e=>e.reason==='patience_not_low'));
 assert.equal(o.waterPatienceBonus,undefined);advanceWeek(s,76,w.random);
 const before=patience(s,o).seconds,drink=o.drink;
 assert.ok(use(w,'seat-1').some(e=>e.action==='water_served' && e.patienceAdded===20));
 assert.equal(patience(s,o).seconds,before+20);assert.equal(o.drink,drink);assert.equal(o.status,'open');assert.equal(o.prepStep,0);
 assert.equal(s.payments.length,0);assert.deepEqual(s.stock,stock);assert.equal(s.relationships.nico.familiarity,0);assert.equal(s.relationships.nico.summary.visits,0);
 water(w);assert.ok(use(w,'seat-1').some(e=>e.reason==='water_already_served'));assert.equal(o.waterPatienceBonus,20);
 use(w,'sink');confirm(w);advanceWeek(s,30,w.random);assert.equal(o.status,'open','old patience deadline no longer expires the confirmed guest');
 advanceWeek(s,20,w.random);assert.equal(o.status,'lost');assert.equal(o.resolvedAt,130);
 assert.equal(s.seats[0].state,'Dirty','water cup still requires cleanup after an unserved departure');
});

test('an untouched order glass can become courtesy water; both used cups must be washed after the real meal',()=>{
 const w=setup(),s=w.service;advanceWeek(s,4,w.random);confirm(w);const o=s.orders[0];
 use(w,'glass');const first=s.items[0];assert.equal(o.prepStep,2);use(w,'tap');
 assert.equal(first.kind,'courtesy');assert.equal(o.prepStep,1);assert.equal(o.itemId,null);
 advanceWeek(s,76,w.random);use(w,'seat-1');prepare(w);
 assert.notEqual(o.itemId,first.id);use(w,'seat-1');assert.equal(s.payments.length,1);assert.equal(s.relationships.nico.familiarity,1);
 advanceWeek(s,10,w.random);const seat=s.seats[0];assert.equal(seat.dirtyCupIds.length,2);
 use(w,'seat-1','interact',1);use(w,'seat-1','interact',2);
 use(w,'sink','interact',1);assert.equal(seat.state,'Dirty','another carried cup keeps this seat blocked');
 use(w,'sink','interact',2);assert.equal(seat.state,'Clean');assert.equal(s.payments.length,1);assert.equal(s.relationships.nico.familiarity,1);
});

test('iced or prepared glasses cannot be silently converted at the tap; passed cups cannot create a second held glass',()=>{
 const w=setup(),s=w.service;advanceWeek(s,4,w.random);confirm(w);use(w,'glass');use(w,'ice');
 const before=structuredClone(s);assert.ok(use(w,'tap').some(e=>e.reason==='empty_glass_required'));assert.deepEqual(s,before);
 use(w,'sink');water(w);const glass=BAR_STATIONS.find(a=>a.id==='glass');for(const p of w.players)Object.assign(p,{x:glass.x,y:glass.y});
 const events=[];resolveService(w,[{playerId:1,action:'pass'},{playerId:2,action:'pickup'}],(type,d)=>events.push({type,...d}));
 assert.equal(s.items.filter(c=>c.holder===2).length,1);assert.ok(events.some(e=>e.reason==='cup_transferred_this_frame'));
});

test('courtesy water cannot revive an expired guest or extend beyond overtime closing',()=>{
 const w=setup(),s=w.service;advanceWeek(s,36,w.random);advanceWeek(s,3,w.random);confirm(w,s.orders[2].seatId);water(w);
 advanceWeek(s,101,w.random);assert.equal(s.phase,'overtime');assert.ok(use(w,s.orders[2].seatId).some(e=>e.action==='water_served'));
 advanceWeek(s,10,w.random);finishWeekTick(s);assert.equal(s.orders[2].status,'lost');assert.equal(s.orders[2].departureReason,'overtime');assert.equal(s.orders[2].resolvedAt,150);
 const expired=setup();water(expired);expired.service.serviceSeconds=110;
 assert.ok(use(expired,'seat-1').some(e=>e.reason==='customer_expired'));assert.equal(expired.service.orders[0].waterPatienceBonus,undefined);
});

test('player agents can fill an inherited courtesy glass and collect all dirty cups',()=>{
 const w=setup(),s=w.service;advanceWeek(s,80,w.random);use(w,'glass','pickup',2);
 let decision=agentDecision(playerObservation(w,2));assert.equal(decision.target.id,'tap');
 use(w,'tap','interact',2);decision=agentDecision(playerObservation(w,2));assert.equal(decision.target.id,'seat-1');
 use(w,'seat-1','interact',2);const result=weekAction(s,{type:'decline',orderId:s.orders[0].id});assert.equal(result.ok,true);
 assert.equal(s.seats[0].state,'Dirty');assert.ok(playerObservation(w,2).dirtySeats.some(t=>t.id==='seat-1'));
 use(w,'seat-1','interact',2);use(w,'sink','interact',2);assert.equal(s.seats[0].state,'Clean');
});

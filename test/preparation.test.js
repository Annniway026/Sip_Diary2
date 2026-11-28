import test from 'node:test';
import assert from 'node:assert/strict';
import {createWorld,step,neutral} from '../src/core.js';
import {createWeek,weekAction,advanceWeek,finishWeekTick} from '../src/economy.js';
import {BAR_STATIONS,WORK_SLOTS} from '../src/map.js';
import {PREPARATION} from '../src/preparation.js';
function setup(){const w=createWorld();w.service=createWeek({ dining: false });w.random=()=>0;Object.assign(w.service.stock,{gin:2,tonic:2,garnish:2,soda:2});for(const playerId of [1,2])weekAction(w.service,{type:'ready',playerId});advanceWeek(w.service,0,()=>0);return w;}
function at(w,id,area){const a=[...BAR_STATIONS,...WORK_SLOTS].find(a=>a.id===area);Object.assign(w.players[id-1],{x:a.x,y:a.y});}
function act(w,id=1,action='interact',extra={}){step(w,[neutral(),neutral()],0);return step(w,[1,2].map(p=>p===id?{...neutral(),[action]:true,...extra}:neutral()),.016);}
function through(w,n){for(const [station] of PREPARATION.slice(0,n)){at(w,1,station);if(station==='counter'&&w.service.order.prepStep===0){act(w);act(w);}if(station==='work'&&w.service.item.holder===1)act(w,1,'pickup');act(w);}}
function finish(w){for(const [station] of PREPARATION.slice(w.service.order.prepStep)){if(station==='counter'&&typeof w.service.item.holder==='string'){at(w,1,w.service.item.holder);act(w,1,'pickup');}at(w,1,station);if(station==='counter'&&w.service.order.prepStep===0){act(w);act(w);}if(station==='work'&&w.service.item.holder===1)act(w,1,'pickup');act(w);}}

test('delivery checks customer, ticket, cup and actual recipe before committing any payment',()=>{
 for(const [field,value,reason] of [['customerId','ava','wrong_customer'],['orderId','order-2','wrong_customer'],['id','another-cup','wrong_customer'],['recipe','water','wrong_drink']]) {
  const w=setup(),s=w.service;through(w,7);at(w,1,'work');act(w,1,'pickup');at(w,1,'counter');
  s.item[field]=value;s.item.invalid=false;
  const before=structuredClone(s);
  assert.ok(act(w).some(e=>e.reason===reason),field);
  assert.equal(s.cash,before.cash);assert.deepEqual(s.payments,before.payments);assert.deepEqual(s.ledger,before.ledger);
  assert.equal(s.queue[0].id,before.queue[0].id);assert.equal(s.order.status,'prepared');assert.equal(s.item.holder,1);
  assert.equal(s.relationships.nico.familiarity,0,'wrong delivery gives no familiarity');
 }
});

test('different queued drinks go to their own numbered customers after cup transfer',()=>{
 const w=setup(),s=w.service;advanceWeek(s,12,()=>.99);
 const [first,second]=s.queue;
 assert.deepEqual(s.queue.map(o=>[o.customerNumber,o.customerId,o.drink]),[[1,'nico','gin'],[2,'ava','water']]);
 through(w,7);at(w,2,'work');act(w,2,'pickup');at(w,2,'counter');act(w,2);
 assert.equal(s.items[0].deliveredTo,first.customerId);
 // The promoted customer retains arrival number 2 and gets a fresh bound cup.
 step(w,[neutral(),neutral()],0);
 assert.equal(s.order,second);through(w,7);at(w,1,'work');act(w,1,'pickup');at(w,1,'counter');act(w);
 assert.deepEqual(s.payments.map(p=>[p.customerId,p.customerNumber,p.recipe,p.playerId]),[['nico',1,'gin',2],['ava',2,'water',1]]);
 assert.equal(s.relationships.nico.familiarity,1,'teammate delivery increases the shared familiarity');
 assert.equal(s.relationships.ava.familiarity,1);
 assert.ok(s.payments.every(p=>s.items.some(c=>c.id===p.itemId&&c.orderId===p.orderId&&c.deliveredTo===p.customerId&&c.recipe===p.recipe)));
});

test('five slots replace handoff; placement and processing use different actions and cup progress survives transfer',()=>{
 const w=setup(),s=w.service;through(w,4);const cup=s.item;
 at(w,1,'slot-1');assert.ok(act(w).some(e=>e.reason==='place_on_workbench'));
 assert.equal(cup.prepStep,4);act(w,1,'pickup');assert.equal(s.slots[0],cup.id);
 assert.equal(cup.holder,'slot-1');assert.equal(cup.prepStep,4);
 at(w,2,'slot-1');act(w,2);assert.equal(cup.prepStep,5);assert.equal(cup.holder,'slot-1');
 act(w,2,'pickup');assert.equal(cup.holder,2);assert.equal(s.slots[0],null);assert.equal(s.handoffs,1);
 at(w,2,'slot-5');act(w,2,'pickup');act(w,2);act(w,2);assert.equal(cup.prepStep,7);
 assert.equal(s.slots[4],cup.id);act(w,2,'pickup');at(w,2,'counter');act(w,2);
 assert.equal(s.payments.length,1);assert.equal(s.items[0],cup);assert.equal(cup.deliveredBy,2);
});
test('wrong cup can be removed at any stage, discarded and remade without refund or patience reset',()=>{
 const w=setup(),s=w.service;through(w,3);at(w,1,'materials');act(w,1,'interact',{recipe:'water'});
 const old=s.item,admitted=s.order.admittedAt,confirmed=s.order.confirmedAt;
 at(w,1,'slot-2');act(w,1,'pickup');assert.equal(old.invalid,true);
 act(w,1,'pickup');at(w,1,'sink');act(w);
 assert.equal(old.holder,'discarded');assert.equal(s.slots[1],null);assert.equal(s.order.prepStep,1);
 assert.deepEqual(s.order.discarded,{soda:1});assert.equal(s.stock.soda,1);
 at(w,1,'glass');act(w);assert.notEqual(s.item.id,old.id);assert.equal(s.items.length,2);
 assert.equal(s.item.prepStep,2);finish(w);
 assert.equal(s.payments.length,1);assert.equal(s.order.admittedAt,admitted);assert.equal(s.order.confirmedAt,confirmed);
 advanceWeek(s,150,()=>0);finishWeekTick(s);assert.deepEqual(s.receipts[0].waste,{soda:1});
});
test('wrong recipe cannot be served and missing ingredient deducts nothing',()=>{
 const w=setup(),s=w.service;through(w,3);s.stock.tonic=0;at(w,1,'materials');
 assert.ok(act(w).some(e=>e.reason==='insufficient_stock'));assert.equal(s.stock.gin,2);
 act(w,1,'interact',{recipe:'water'});at(w,1,'work');act(w,1,'pickup');for(let i=0;i<3;i++)act(w);
 act(w,1,'pickup');at(w,1,'counter');assert.ok(act(w).some(e=>e.reason==='wrong_drink'));assert.equal(s.payments.length,0);
});
test('same-frame slot contention cannot duplicate a cup or advance processing twice',()=>{
 const w=setup(),s=w.service;through(w,4);at(w,1,'slot-3');at(w,2,'slot-3');act(w,1,'pickup');
 step(w,[neutral(),neutral()],0);const events=step(w,[{...neutral(),interact:true},{...neutral(),interact:true}],.016);
 assert.equal(events.filter(e=>e.action==='shaken').length,1);assert.equal(s.item.prepStep,5);
 step(w,[neutral(),neutral()],0);const take=step(w,[{...neutral(),pickup:true},{...neutral(),pickup:true}],.016);
 assert.equal(take.filter(e=>e.action==='picked_up').length,1);assert.equal(s.item.holder,1);assert.equal(s.slots[2],null);
});
test('occupied tool slot rejects placement atomically; empty slot take does not move a cup elsewhere',()=>{
 const w=setup(),s=w.service;through(w,4);s.slots[0]='tool-shaker';at(w,1,'slot-1');
 assert.ok(act(w,1,'pickup').some(e=>e.reason==='slot_occupied'));assert.equal(s.item.holder,1);assert.equal(s.item.prepStep,4);
 at(w,2,'slot-5');assert.ok(act(w,2,'pickup').some(e=>e.reason==='slot_empty'));assert.equal(s.item.holder,1);
});
test('all five slots accept a cup and preserve its state through repeated placement and pickup',()=>{
 const w=setup(),s=w.service;through(w,3);const cup=s.item;
 for(const slot of WORK_SLOTS){at(w,1,slot.id);act(w,1,'pickup');assert.equal(cup.holder,slot.id);assert.equal(s.slots.filter(Boolean).length,1);assert.equal(cup.prepStep,3);act(w,1,'pickup');assert.equal(cup.holder,1);assert.ok(s.slots.every(x=>x===null));}
 s.order.prepStep=6;assert.equal(cup.prepStep,3,'order metadata cannot overwrite the cup');
 at(w,1,'materials');act(w);assert.equal(cup.prepStep,4);assert.equal(s.order.prepStep,4);
});
test('expiry clears workbench occupancy and counts prior discards plus current ingredients once',()=>{
 const w=setup(),s=w.service;through(w,3);at(w,1,'materials');act(w,1,'interact',{recipe:'water'});at(w,1,'sink');act(w);
 at(w,1,'glass');act(w);finishPartial();
 function finishPartial(){for(const id of ['ice','materials']){at(w,1,id);act(w);}at(w,1,'slot-4');act(w,1,'pickup');}
 const expired=s.item;advanceWeek(s,150,()=>0);finishWeekTick(s);
 assert.ok(s.slots.every(v=>v===null));assert.equal(expired.holder,'discarded');assert.deepEqual(s.receipts[0].waste,{soda:1,gin:1,tonic:1});assert.equal(s.payments.length,0);
});

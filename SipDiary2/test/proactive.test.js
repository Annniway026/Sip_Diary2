import test from 'node:test';
import assert from 'node:assert/strict';
import { createWorld, step, neutral } from '../src/core.js';
import { createWeek, weekAction, advanceWeek, finishWeekTick, dailyArrivalSchedule } from '../src/economy.js';
import { BAR_STATIONS } from '../src/map.js';
const area = id => { const {x,y}=BAR_STATIONS.find(a=>a.id===id); return {x,y}; };
import { playerInputs, playerObservation, agentDecision } from '../src/controllers.js';

function setup() {
  const w=createWorld({service:true});w.service=createWeek({ dining: false });w.random=()=>0;
  Object.assign(w.service.stock,{gin:8,tonic:8,garnish:8,soda:8});
  for(const playerId of [1,2])weekAction(w.service,{type:'ready',playerId});
  advanceWeek(w.service,0,w.random);return w;
}
test('agent receives an arrival and then takes the nearby glass without human input, in either slot',()=>{
  for(const agentId of [1,2]) {
    const w=setup(), modes=agentId===1?['agent','keyboard']:['keyboard','agent'];
    Object.assign(w.players[agentId-1],area('counter'));
    Object.assign(w.players[2-agentId],area('materials'));
    assert.equal(agentDecision(playerObservation(w,agentId,neutral(),true)).input.interact,true);
    let events=step(w,playerInputs(w,modes,new Set(),null),.016);
    assert.ok(events.some(e=>e.playerId===agentId&&e.action==='greeted'));
    for(let i=0;i<64;i++)events.push(...step(w,playerInputs(w,modes,new Set(),null),.05));
    assert.ok(events.some(e=>e.playerId===agentId&&e.action==='customer_replied'));
    assert.ok(events.some(e=>e.playerId===agentId&&e.action==='received'));
    Object.assign(w.players[agentId-1],area('glass'));
    step(w,[neutral(),neutral()],0);
    events=step(w,playerInputs(w,modes,new Set(),null),.016);
    assert.ok(events.some(e=>e.playerId===agentId&&e.action==='glass'));
    assert.equal(w.service.item.holder,agentId);
  }
});
test('agent fetches a glass after human reception, yields to a simultaneous human interaction, and never steals a held cup',()=>{
  const w=setup(),s=w.service;s.order.prepStep=1;
  Object.assign(w.players[0],area('counter'));Object.assign(w.players[1],area('glass'));
  const events=step(w,playerInputs(w,['keyboard','agent'],new Set(),null),.016);
  assert.ok(events.some(e=>e.playerId===2&&e.action==='glass'));
  // A holder on the other side of the bar is never an agent movement target.
  s.item.holder=1;s.item.preparedBy=1;
  const plan=agentDecision(playerObservation(w,2,neutral(),true));
  assert.equal(plan.input.interact,false);
  assert.notDeepEqual(plan.target,area('counter'));
  s.order.prepStep=1;s.item=null;Object.assign(w.players[0],area('glass'));
  assert.equal(agentDecision(playerObservation(w,2,{...neutral(),interact:true},true)).input.interact,false);
});
test('a closer idle human has a bounded courtesy window; missing stock never becomes a retry storm',()=>{
  const w=setup(),s=w.service;
  Object.assign(w.players[0],area('counter'));Object.assign(w.players[1],{x:500,y:185});
  assert.equal(agentDecision(playerObservation(w,2,neutral(),true)).task,'positioning');
  advanceWeek(s,2.1,w.random);
  assert.equal(agentDecision(playerObservation(w,2,neutral(),true)).task,'preparing');
  s.order.prepStep=3;s.item={holder:2,preparedBy:2};s.stock.tonic=0;
  Object.assign(w.players[1],area('materials'));
  const events=[];
  for(let i=0;i<100;i++) events.push(...step(w,playerInputs(w,['keyboard','agent'],new Set(),null),.05));
  assert.equal(s.order.prepStep,3);
  assert.equal(events.filter(e=>e.reason==='insufficient_stock').length,0);
  assert.equal(s.stock.gin,8);
});
test('short sessions stop at the selected settlement; a short profit never declares weekly success',()=>{
  for(const days of [1,3,7]) {
    const s=createWeek({days, dining:false});
    for(let day=1;day<=days;day++) {
      for(const playerId of [1,2])weekAction(s,{type:'ready',playerId});
      advanceWeek(s,150,()=>0);finishWeekTick(s);
      assert.equal(s.receipts.length,day);
      assert.equal(s.phase,day===days?'result':'settlement');
      if(day<days)assert.equal(weekAction(s,{type:'next'}).ok,true);
    }
    assert.equal(weekAction(s,{type:'next'}).ok,false);
    if(days<7)assert.match(s.result,/Test completed/);
  }
  for(const days of [0,8,1.5,NaN,'1'])assert.throws(()=>createWeek({days, dining:false}));
});
test('pressure tuning schedules eight daily arrivals while preserving late arrivals and queue capacity',()=>{
  for(const day of [1,3,5]) {
    const slots=dailyArrivalSchedule(day, false);
    assert.equal(slots.length,8);assert.equal(slots.at(-1),112);
    assert.ok(slots.every((n,i)=>i===0||n>slots[i-1]));
    const w=setup();w.service.day=day;
    advanceWeek(w.service,30,w.random);
    assert.equal(w.service.queue.length,day===1?2:3);
  }
});
test('an agent discards an incorrect cup it holds and restarts at the glass rack',()=>{
  const w=setup(),s=w.service;
  s.order.status='preparing';s.order.prepStep=4;s.order.consumed={soda:1};
  s.item={id:'drink-1',orderId:s.order.id,holder:2,preparedBy:1,invalid:true,recipe:'water',consumed:{soda:1}};
  Object.assign(w.players[1],{x:760,y:300});
  assert.equal(agentDecision(playerObservation(w,2,neutral(),true)).target.id,'sink');
  for(let i=0;i<100&&!s.discards.length;i++)step(w,playerInputs(w,['keyboard','agent'],new Set(),null),.05);
  assert.equal(s.discards.length,1);assert.equal(s.order.prepStep,1);
  assert.equal(s.item.holder,'discarded');assert.deepEqual(s.order.discarded,{soda:1});
});
test('a solo active Agent completes workbench processing without a mandatory handoff',()=>{
 const w=setup(),s=w.service; const events=[];
 for(let i=0;i<1500&&!s.payments.length;i++)events.push(...step(w,playerInputs(w,['keyboard','agent'],new Set(),null),.05));
 assert.equal(s.payments.length,1);
 assert.ok(events.some(e=>e.action==='placed'));
 assert.ok(events.some(e=>e.action==='picked_up'));
});

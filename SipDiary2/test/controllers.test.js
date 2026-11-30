import { WORK_SLOTS } from '../src/map.js';
import { BAR_STATIONS, PREPARATION } from '../src/preparation.js';
import test from 'node:test';
import assert from 'node:assert/strict';
import { createWorld, step, neutral } from '../src/core.js';
import { createWeek, weekAction, advanceWeek, barActive } from '../src/economy.js';
import { validateControllers, playerInputs, playerObservation, nextAgentWeekAction, agentDecision, teamRoles, canSwapTasks, TEAM_POINTS } from '../src/controllers.js';

function world() { const w = createWorld({ service: true }); w.service = createWeek({ dining: false }); return w; }
function openOrder(w) {
  for (const ingredient of ['gin', 'tonic', 'garnish']) weekAction(w.service, { type: 'draft', ingredient, quantity: 1 });
  for (const playerId of [1, 2]) weekAction(w.service, { type: 'ready', playerId });
  advanceWeek(w.service, 0, () => 0);
}

test('all four human/agent combinations are valid, invalid settings cannot silently start', () => {
  for (const a of ['keyboard', 'agent']) for (const b of ['keyboard', 'agent']) {
    assert.deepEqual(validateControllers([a,b]), [a,b]);
  }
  assert.deepEqual(validateControllers(['agent', 'gamepad']), ['agent','gamepad']);
  for (const bad of [[], ['agent'], ['gamepad','keyboard'], ['keyboard','unknown'], null]) {
    assert.throws(() => validateControllers(bad));
  }
});

test('each input source is isolated and agent observations cannot mutate authoritative state', () => {
  const w = world(); openOrder(w);
  const snapshot = structuredClone(w);
  const obs = playerObservation(w, 1);
  obs.players[0].x = 999; obs.order.status = 'paid'; obs.stock.gin = 999; obs.order.ingredients.gin = 0;
  assert.deepEqual(w, snapshot);
  const keys = new Set(['KeyD','KeyE','ArrowLeft','Enter']);
  const agents = playerInputs(w, ['agent','agent'], keys, null);
  assert.deepEqual(agents, playerInputs(w, ['agent','agent'], new Set(), null));
  const mixed = playerInputs(w, ['keyboard','agent'], keys, null);
  assert.equal(mixed[0].x, 1); assert.equal(mixed[0].interact, true);
  assert.deepEqual(mixed[1], agents[1]);
});

test('mixed Agent can propose purchases; human edits are respected and each side confirms independently',()=>{
  const w=world(),s=w.service;
  assert.equal(nextAgentWeekAction(s,['keyboard','agent']).action.type,'draft');
  weekAction(s,{type:'draft',ingredient:'soda',quantity:2},{source:'human'});
  const proposal=nextAgentWeekAction(s,['keyboard','agent']);
  assert.equal(proposal.action.type,'ready');assert.equal(proposal.playerId,2);
  weekAction(s,proposal.action);assert.equal(s.phase,'planning');
  weekAction(s,{type:'ready',playerId:1});assert.equal(s.phase,'service');
});

test('two agents complete seven days through shared movement, handoffs, stock and ledger validation', () => {
  const w = world(), controllers = ['agent','agent']; w.random = () => 0; let wait = 0; const events = [];
  for (let i=0;i<22000 && w.service.phase!=='result';i++) {
    wait += .05;
    if (wait >= .35) {
      wait=0; const proposal=nextAgentWeekAction(w.service,controllers);
      if(proposal) assert.equal(weekAction(w.service,proposal.action).ok,true);
    }
    if(barActive(w.service)) events.push(...step(w,playerInputs(w,controllers,new Set(),null),.05));
  }
  assert.equal(w.service.result,'Successful week');
  assert.equal(w.service.cash,420); assert.equal(w.service.payments.length,56);
  for (const relationship of Object.values(w.service.relationships)) {
    assert.ok(relationship.summary.served>=1);
    assert.equal(relationship.familiarity,relationship.summary.served);
    assert.equal(relationship.encounters.length,Math.min(3,relationship.summary.visits));
  }
  assert.equal(w.service.receipts.length,7);
  assert.ok(events.some(e=>e.action==='glass' && e.playerId===1));
  assert.ok(events.some(e=>e.action==='placed' && e.playerId===1));
  assert.ok(events.some(e=>e.action==='picked_up' && e.playerId===2));
  assert.ok(events.some(e=>e.action==='delivered' && e.playerId===2));
});

test('a free Agent works on and retrieves a human cup without chasing its previous holder',()=>{
 const w=world();openOrder(w);const s=w.service;
 s.order.prepStep=4;s.order.status='preparing';
 s.item={id:'drink-1',orderId:s.order.id,customerId:s.order.customerId,customerNumber:s.order.customerNumber,recipe:s.order.drink,holder:'slot-3',preparedBy:1,prepStep:4,consumed:{}};
 s.order.itemId=s.item.id;
 s.items.push(s.item);s.slots[2]=s.item.id;
 Object.assign(w.players[1],{x:WORK_SLOTS[2].x,y:WORK_SLOTS[2].y});
 const events=[];
 for(let i=0;i<500&&!s.payments.length;i++)events.push(...step(w,playerInputs(w,['keyboard','agent'],new Set(),null),.05));
 assert.equal(s.payments.length,1);assert.equal(s.item.deliveredBy,2);
 assert.ok(events.some(e=>e.action==='shaken'&&e.playerId===2));
 assert.ok(events.some(e=>e.action==='picked_up'&&e.playerId===2));
});

test('assigned agent yields when its human teammate prepares in the same frame', () => {
  const w=world();openOrder(w);w.service.order.prepStep=1;Object.assign(w.players[1],(({x,y})=>({x,y}))(BAR_STATIONS.find(a=>a.id==='glass')));
  const inputs=playerInputs(w,['agent','keyboard'],new Set(['Enter']),null);
  assert.equal(inputs[0].interact,false);
  const events=step(w,inputs,.016);
  assert.equal(w.service.item.preparedBy,2);
  assert.equal(events.filter(e=>e.type==='interaction'&&e.action==='glass').length,1);
  assert.equal(events.some(e=>e.type==='interaction_missed'),false);
});

test('reception and glass collection depend on proximity, not a preassigned maker', () => {
  const w=world();
  openOrder(w);
  assert.equal(agentDecision(playerObservation(w,1)).task,'positioning');
  assert.equal(agentDecision(playerObservation(w,2)).task,'preparing');
  w.service.order.prepStep=1;
  Object.assign(w.players[0],(({x,y})=>({x,y}))(BAR_STATIONS[0]));Object.assign(w.players[1],(({x,y})=>({x,y}))(BAR_STATIONS[1]));
  assert.equal(agentDecision(playerObservation(w,2)).input.interact,true);
  const events=step(w,playerInputs(w,['agent','agent'],new Set(),null),.016);
  assert.equal(w.service.item.preparedBy,2);
  assert.equal(events.filter(e=>e.action==='glass').length,1);
});

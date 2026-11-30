import test from 'node:test';
import assert from 'node:assert/strict';
import { createWeek, weekAction, advanceWeek, customerWaiting, patience, shiftClock, TIMING } from '../src/economy.js';
import { createWorld, step, neutral } from '../src/core.js';
import { BAR_STATIONS, PREPARATION } from '../src/preparation.js';

function setup({ day = 1, menu = ['gin', 'water'], ready = true } = {}) {
  const world = createWorld({ service: true });
  const s = world.service = createWeek({ dining: false });
  s.day = day;
  weekAction(s, { type: 'menu', menu });
  if (ready) open(s);
  world.random = () => 0;
  return world;
}
function open(s) {
  for (const playerId of [1, 2]) weekAction(s, { type: 'ready', playerId });
}
const idle = (w, dt = 0) => step(w, [neutral(), neutral()], dt);
function actionAt(w, station, dt = 0, action='interact') {
  const { x, y } = BAR_STATIONS.find(s => s.id === station);
  Object.assign(w.players[0], { x, y });
  idle(w);
  return step(w, [{ ...neutral(), [action]: true }, neutral()], dt);
}
function prepare(w, steps = 7) {
  Object.assign(w.service.stock, { gin: 1, tonic: 1, garnish: 1, soda: 1 });
  for (const [station] of PREPARATION.slice(0, steps)) {
    if(station==='counter'&&w.service.order.prepStep===0){actionAt(w,'counter');actionAt(w,'counter');}
    if(station==='work'&&w.service.item?.holder===1)actionAt(w,'work',0,'pickup');
    assert.ok(actionAt(w, station).some(e => e.type === 'interaction'));
  }
}

test('scheduled customer requests sample each menu choice independently of stock', () => {
  for (const menu of [['gin', 'water'], ['whiskey', 'water'], ['gin', 'whiskey', 'water']]) {
    for (const [i, drink] of menu.entries()) {
      const w = setup({ menu });
      w.random = () => (i + .5) / menu.length;
      const arrival = idle(w, .016).find(e => e.type === 'customer_arrived');
      assert.equal(arrival.drink, drink);
      assert.equal(w.service.order, w.service.queue[0]);
      assert.equal(customerWaiting(w.service), true);
      assert.ok(Object.values(w.service.stock).every(q => q === 0));
      assert.equal(idle(w, .016).some(e => e.type === 'customer_arrived'), false);
    }
  }
});

test('counter conversation requires greeting, menu response and confirmation, without resetting patience',()=>{
  for (const [menu,drink,r] of [[['gin','water'],'gin',0],[['whiskey','water'],'whiskey',0],[['gin','water'],'water',.99]]) {
    const w=setup({menu}),s=w.service;w.random=()=>r;idle(w);
    const admitted=s.order.admittedAt,stock={...s.stock};
    assert.ok(actionAt(w,'counter').some(e=>e.action==='greeted'));
    assert.equal(s.order.dialogue.speaker,'bartender');assert.match(s.order.dialogue.text,/Good evening/);
    assert.equal(s.order.prepStep,0);assert.equal(s.order.confirmedAt,undefined);assert.equal(s.item,null);
    assert.ok(actionAt(w,'glass').some(e=>e.reason==='wrong_station'));
    advanceWeek(s,2,w.random);
    assert.ok(actionAt(w,'counter').some(e=>e.action==='customer_replied'));
    assert.equal(s.order.drink,drink);assert.ok(s.order.dialogue.text.includes(s.order.recipe));
    assert.equal(s.order.dialogue.speaker,'customer');assert.equal(s.order.prepStep,0);
    assert.ok(actionAt(w,'counter').some(e=>e.action==='received'));
    assert.equal(s.order.dialogue.stage,'confirmed');assert.equal(s.order.prepStep,1);
    assert.equal(s.order.confirmedAt,2);assert.equal(s.order.admittedAt,admitted);
    assert.deepEqual(s.stock,stock);assert.equal(s.payments.length,0);assert.equal(patience(s,s.order).seconds,58);
  }
});

test('simultaneous or held counter input cannot skip conversation turns; either player can continue',()=>{
  const w=setup(),s=w.service;idle(w);
  const counter=BAR_STATIONS.find(a=>a.id==='counter');
  for(const p of w.players)Object.assign(p,{x:counter.x,y:counter.y});
  const both=[{...neutral(),interact:true},{...neutral(),interact:true}];
  let events=step(w,both,0);
  assert.equal(events.filter(e=>e.action==='greeted').length,1);
  assert.ok(events.some(e=>e.reason==='dialogue_already_advanced'));
  assert.equal(s.order.dialogue.stage,'greeting');
  step(w,both,0);assert.equal(s.order.dialogue.stage,'greeting','holding does not advance');
  idle(w);events=step(w,[neutral(),{...neutral(),interact:true}],0);
  assert.ok(events.some(e=>e.action==='customer_replied'&&e.playerId===2));
  assert.equal(s.order.dialogue.stage,'request');
  advanceWeek(s,60,w.random);assert.equal(s.orders[0].status,'departed');
  assert.equal(s.order.dialogue,undefined,'next customer starts a fresh conversation');
});

test('planning has no timeout and only both confirmations open the shift',()=>{
 const w=setup({ready:false}),s=w.service;
 weekAction(s,{type:'draft',ingredient:'gin',quantity:2});
 weekAction(s,{type:'ready',playerId:1});advanceWeek(s,100000);
 assert.equal(s.phase,'planning');assert.equal(s.serviceSeconds,0);assert.equal(s.cash,100);
 weekAction(s,{type:'ready',playerId:2});assert.equal(s.phase,'service');assert.equal(s.cash,96);
 advanceWeek(s,30);assert.equal(shiftClock(s),'21:00');
});

test('a full queue defers arrivals and starts each waiting budget only at admission', () => {
  const w = setup(), s = w.service;
  idle(w);
  advanceWeek(s, 12);
  advanceWeek(s, 36);
  assert.equal(s.queue.length, 2);
  assert.equal(s.nextArrival, 2);
  assert.deepEqual(s.queue.map(o => patience(s, o)), [
    { seconds: 12, fraction: 1 - .8 ** 2 }, { seconds: 24, fraction: 1 - .6 ** 2 },
  ]);
  advanceWeek(s, 11.95);
  const events = idle(w, .05);
  assert.deepEqual(events.filter(e=>['customer_departed','customer_arrived'].includes(e.type)).slice(0, 2).map(e => [e.type, e.orderId]), [
    ['customer_departed', 'order-1'], ['customer_arrived', 'order-3'],
  ]);
  assert.equal(s.order.id, 'order-2');
  assert.equal(s.queue[1].admittedAt, 60);
  assert.deepEqual(patience(s, s.queue[1]), { seconds: 60, fraction: 1 });
  advanceWeek(s, 24);
  advanceWeek(s, 35.95);
  idle(w, .05);
  assert.equal(s.phase, 'settlement');
  assert.equal(s.queue.length, 0);
  assert.equal(s.receipts[0].unadmitted, 4);
  assert.equal(s.receipts[0].unserved, 4);
  assert.equal(s.receipts[0].lost, 0);
});

test('confirmation and tray staging preserve patience; expiry wins a same-frame delivery tie', () => {
  const w = setup(), s = w.service;
  idle(w);
  advanceWeek(s, 10);
  prepare(w);
  assert.equal(s.order.confirmedAt, 10);
  assert.equal(patience(s, s.order).seconds, 50);
  actionAt(w, 'work',0,'pickup');
  advanceWeek(s, 49.95);
  assert.equal(s.item.holder, 1);
  const expired = s.order;
  const events = actionAt(w, 'counter', .05);
  assert.ok(events.some(e => e.type === 'customer_departed' && e.orderId === expired.id && e.confirmed));
  assert.equal(expired.status, 'lost');
  assert.equal(expired.resolvedAt, 60);
  assert.equal(s.order.prepStep, 0, 'the old interaction cannot confirm the next ticket');
  assert.equal(s.payments.length, 0);
  assert.deepEqual(expired.consumed, { gin: 1, tonic: 1, garnish: 1 });
  advanceWeek(s, 60);
  idle(w);
  assert.deepEqual(s.receipts[0].waste, expired.consumed);
  assert.equal(s.ledger.filter(r => r.type === 'rent').length, 1);
});

test('midnight cancels a same-frame confirmation and settles without overtime', () => {
  const w = setup(), s = w.service;
  advanceWeek(s, 112);
  advanceWeek(s, 7.95);
  const events = actionAt(w, 'counter', .05);
  assert.equal(shiftClock(s), '00:00');
  assert.equal(s.phase, 'settlement');
  assert.equal(customerWaiting(s), false);
  assert.ok(events.some(e => e.type === 'shift_closed' && !e.overtime));
  assert.equal(events.some(e => e.action === 'received'), false);
  assert.equal(s.receipts[0].lost, 0);
  assert.equal(s.receipts[0].overtimeSeconds, 0);
});

function lateOrder() {
  const w = setup(), s = w.service;
  // Clear the first seven visits to reach the final scheduled customer.
  for (const slot of [0, 12, 28, 44, 60, 76, 92]) {
    advanceWeek(s, slot - s.serviceSeconds, w.random);
    assert.ok(weekAction(s, { type: 'decline', orderId: s.order.id }).ok);
  }
  advanceWeek(s, 20, w.random);
  prepare(w);actionAt(w,'work',0,'pickup');
  return w;
}
test('confirmed delivery in overtime pays once and immediately settles', () => {
  const w = lateOrder(), s = w.service;
  advanceWeek(s, TIMING.shift - s.serviceSeconds);
  assert.equal(s.phase, 'overtime');
  assert.equal(shiftClock(s), '00:00');
  const events = actionAt(w, 'counter', .05);
  assert.deepEqual(events.filter(e => ['interaction', 'shift_settled'].includes(e.type)).map(e => e.type), ['interaction', 'shift_settled']);
  assert.equal(s.payments.length, 1);
  assert.equal(s.payments[0].overtime, true);
  assert.equal(s.receipts[0].sales, 15);
  assert.equal(s.receipts[0].overtimeSeconds > 0, true);
  const settled = structuredClone(s);
  actionAt(w, 'counter');
  assert.deepEqual(s, settled);
});

test('overtime expires at its exact cutoff and records unused stock only once', () => {
  const w = lateOrder(), s = w.service;
  advanceWeek(s, 149.95 - s.serviceSeconds);
  const events = actionAt(w, 'counter', .05);
  assert.ok(events.some(e => e.type === 'customer_departed' && e.reason === 'overtime'));
  assert.equal(s.phase, 'settlement');
  assert.equal(s.item.holder, 'discarded');
  assert.equal(s.payments.length, 0);
  assert.equal(s.receipts[0].overtimeSeconds, 30);
  assert.deepEqual(s.receipts[0].waste, { gin: 1, tonic: 1, garnish: 1 });
  assert.equal(s.ledger.filter(r => r.type === 'rent').length, 1);
});

test('late shift keeps the confirmed customer and their earlier personal deadline', () => {
  const w = setup({ day: 5 }), s = w.service;
  for (const slot of [0, 6, 22, 28, 49, 65]) {
    advanceWeek(s, slot - s.serviceSeconds, w.random);
    weekAction(s, { type: 'decline' });
  }
  advanceWeek(s, 19, w.random);
  prepare(w);
  advanceWeek(s, 28, w.random);
  assert.equal(s.queue.length, 2);
  assert.equal(s.queue[0].patienceBudget, 45);
  advanceWeek(s, 8);
  assert.equal(s.queue.length, 1);
  assert.equal(s.orders.at(-1).departureReason, 'closing');
  advanceWeek(s, 8.95);
  const events = actionAt(w, 'counter', .05);
  assert.ok(events.some(e => e.type === 'customer_departed' && e.reason === 'patience'));
  assert.equal(s.payments.length, 0);
  assert.equal(s.receipts[0].overtimeSeconds, 9);
});

import test from 'node:test';
import assert from 'node:assert/strict';
import { createWeek, weekAction, advanceWeek, finishWeekTick, dailyArrivalSchedule } from '../src/economy.js';
import { createWorld, step, neutral } from '../src/core.js';
import { BAR_STATIONS, PREPARATION } from '../src/preparation.js';
import { REGULARS, TRUST_RULES, FAMILIARITY_RULES, knownCustomerName, customerLabel, legalResponses, publicDiary, requestDialogue, recordEncounter, regularForSlot } from '../src/relationships.js';

function setup() {
  const w = createWorld({ service: true });
  w.service = createWeek({ dining: false }); w.random = () => 0;
  weekAction(w.service, { type: 'menu', menu: ['gin', 'whiskey', 'water'] });
  open(w.service);
  Object.assign(w.service.stock, { gin: 100, whiskey: 100, tonic: 100, soda: 100, garnish: 100 });
  return w;
}
function open(s) {
  for (const playerId of [1, 2]) assert.equal(weekAction(s, { type: 'ready', playerId }).ok, true);
}
function at(w, station, action = 'interact', recipe) {
  const { x, y } = BAR_STATIONS.find(a => a.id === station);
  Object.assign(w.players[0], { x, y });
  step(w, [neutral(), neutral()], 0);
  return step(w, [{ ...neutral(), [action]: true, recipe }, neutral()], 0);
}
function meet(w, regularId) {
  const s = w.service;
  for (const slot of dailyArrivalSchedule(s.day, s.dining).slice(s.nextArrival)) {
    advanceWeek(s, slot - s.serviceSeconds, w.random);
    if (s.order.regularId === regularId) return s.order;
    assert.equal(weekAction(s, { type: 'decline', orderId: s.order.id }).ok, true);
  }
  assert.fail(`Missing regular ${regularId}`);
}
function listen(w) { at(w, 'counter'); return at(w, 'counter'); }
function serve(w) {
  const s = w.service;
  if (!s.order.dialogue) listen(w);
  const events = [];
  for (const [station] of PREPARATION) {
    if (station === 'work' && s.item?.holder === 1) at(w, 'work', 'pickup');
    if (station === 'counter' && s.item?.holder?.startsWith?.('slot-')) at(w, 'work', 'pickup');
    events.push(...at(w, station));
  }
  assert.equal(s.orders.find(o => o.id === s.payments.at(-1).orderId).status, 'paid');
  return events;
}
function nextDay(w) {
  advanceWeek(w.service, 150, w.random); finishWeekTick(w.service);
  assert.equal(weekAction(w.service, { type: 'next' }).ok, true); open(w.service);
}

test('everyone starts a stranger; two verified correct deliveries reveal only that customer name',()=>{
 const w=setup(),s=w.service;
 for(const id of Object.keys(REGULARS)) {
  assert.equal(s.relationships[id].familiarity,0);
  assert.equal(knownCustomerName(s,id),null);
 }
 const first=meet(w,'rowan');listen(w);
 assert.equal(customerLabel(first,s),`Customer #${first.customerNumber}`);
 assert.equal(publicDiary(s)[0].nameKnown,false);
 assert.equal(s.relationships.rowan.familiarity,0,'conversation gives no points');
 weekAction(s,{type:'recommend',orderId:first.id,drink:'water'});
 assert.equal(s.relationships.rowan.familiarity,0,'recommendation gives no points');
 serve(w);
 assert.equal(s.relationships.rowan.familiarity,1);
 assert.equal(knownCustomerName(s,'rowan'),null);
 recordEncounter(s,first);assert.equal(s.relationships.rowan.familiarity,1,'no duplicate credit');
 nextDay(w);const second=meet(w,'rowan');listen(w);
 assert.equal(knownCustomerName(s,'rowan'),null,'returning alone gives no points');
 const events=serve(w);
 assert.equal(s.relationships.rowan.familiarity,FAMILIARITY_RULES.nameThreshold);
 assert.equal(knownCustomerName(s,'rowan'),'Rowan');
 assert.match(customerLabel(second,s),/Rowan/);
 const entry=publicDiary(s).find(e=>e.customerId==='rowan');
 assert.equal(entry.name,'Rowan');assert.equal(entry.nameKnown,true);assert.equal(entry.familiarity,2);
 assert.equal(events.filter(e=>e.nameRevealed).length,1);
 assert.equal(s.relationships.mina.familiarity,0);assert.equal(knownCustomerName(s,'mina'),null);
 assert.equal(createWeek({ dining: false }).relationships.rowan.familiarity,0,'new week resets familiarity');
});

test('loss, decline and forged payment cannot increase familiarity; correct compatible service does',()=>{
 for(const mode of ['lost','declined','unconfirmed']) {
  const w=setup(),s=w.service,o=meet(w,'rowan');listen(w);
  if(mode==='lost')at(w,'counter');
  if(mode==='declined')weekAction(s,{type:'decline',orderId:o.id});
  advanceWeek(s,60,w.random);
  assert.equal(s.relationships.rowan.familiarity,0);
  recordEncounter(s,o);assert.equal(s.relationships.rowan.familiarity,0);
 }
 const w=setup(),s=w.service,o=meet(w,'mina');listen(w);
 s.relationships.mina.trust=2;
 assert.equal(weekAction(s,{type:'recommend',orderId:o.id,drink:'whiskey'}).responseId,'accept');
 serve(w);assert.equal(s.relationships.mina.familiarity,1,'points depend on ticket accuracy, not preference');
 const other=meet(w,'jules');other.status='paid';
 s.payments.push({orderId:other.id,customerId:other.customerId,recipe:other.drink,itemId:'invented'});
 recordEncounter(s,other);assert.equal(s.relationships.jules.familiarity,0);
});

test('verified service changes a later legal recommendation and cites only that regular’s event', () => {
  const w = setup(), s = w.service;
  const first = meet(w, 'mina'); listen(w);
  assert.equal(first.drink, 'gin');
  assert.deepEqual(legalResponses(s, first, 'whiskey'), ['decline']);
  const before = { cash: s.cash, stock: { ...s.stock }, admittedAt: first.admittedAt };
  assert.equal(weekAction(s, { type: 'recommend', orderId: first.id, drink: 'whiskey' }).responseId, 'decline');
  assert.equal(first.drink, 'gin');
  assert.equal(first.prepStep, 0);
  assert.deepEqual({ cash: s.cash, stock: s.stock, admittedAt: first.admittedAt }, before);
  const events = serve(w);
  assert.equal(s.relationships.mina.trust, 2);
  assert.equal(events.filter(e => e.type === 'relationship_outcome').length, 1);
  const verifiedId = s.relationships.mina.encounters[0].id;
  nextDay(w);
  const second = meet(w, 'mina'); listen(w);
  assert.equal(second.customerId, first.customerId);
  assert.notEqual(second.customerNumber, first.customerNumber);
  assert.match(second.dialogue.text, /Last time you served me Gin & Tonic/);
  assert.deepEqual(second.dialogue.eventIds, [verifiedId]);
  assert.deepEqual(legalResponses(s, second, 'whiskey'), ['accept']);
  assert.equal(weekAction(s, { type: 'recommend', orderId: second.id, drink: 'whiskey' }).responseId, 'accept');
  assert.equal(second.recipe, 'Whiskey Highball');
  assert.deepEqual(second.ingredients, { whiskey: 1, soda: 1, garnish: 1 });
  serve(w);
  assert.equal(s.payments.at(-1).recipe, 'whiskey');
  assert.equal(s.relationships.mina.trust, 2, 'compatible service is neutral');
  const jules = meet(w, 'jules'); listen(w);
  assert.deepEqual(jules.dialogue.eventIds, []);
  assert.doesNotMatch(jules.dialogue.text, /Gin|Mina|Last time/);
});

test('complete trust table enforces hard restrictions at every trust and menu state', () => {
  const w = setup(), s = w.service;
  for (let trust = 0; trust <= 3; trust++) {
    for (const regularId of Object.keys(REGULARS)) {
      s.relationships[regularId].trust = trust;
      for (const drink of ['gin', 'whiskey', 'water']) {
        const profile = REGULARS[regularId];
        const expected = profile.alcoholFree && drink !== 'water' ? 'restricted'
          : trust >= TRUST_RULES.acceptance[profile.tastes[drink]] ? 'accept' : 'decline';
        assert.deepEqual(legalResponses(s, { regularId }, drink), [expected]);
      }
    }
  }
  const jules = meet(w, 'jules'); listen(w);
  assert.equal(jules.drink, 'water');
  for (const drink of ['gin', 'whiskey']) {
    assert.equal(weekAction(s, { type: 'recommend', orderId: jules.id, drink }).responseId, 'restricted');
    assert.equal(jules.drink, 'water');
  }
  s.menu = ['gin', 'water'];
  const snapshot = structuredClone(s);
  assert.equal(weekAction(s, { type: 'recommend', orderId: jules.id, drink: 'whiskey' }).ok, false);
  assert.deepEqual(s, snapshot);
});

test('confirmed expiry penalizes once, unconfirmed expiry and operator decline are neutral', () => {
  for (const outcome of ['confirmed', 'unconfirmed', 'declined']) {
    const w = setup(), s = w.service, o = meet(w, 'rowan'); listen(w);
    if (outcome === 'confirmed') at(w, 'counter');
    if (outcome === 'declined') weekAction(s, { type: 'decline', orderId: o.id });
    advanceWeek(s, 60, w.random);
    const r = s.relationships.rowan;
    assert.equal(r.trust, outcome === 'confirmed' ? 0 : 1);
    assert.equal(r.encounters.length, 1);
    assert.equal(r.encounters[0].outcome, outcome === 'confirmed' ? 'lost' : 'unserved');
    recordEncounter(s, o); advanceWeek(s, 60, w.random); finishWeekTick(s);
    assert.equal(r.encounters.length, 1);
    assert.equal(r.trust, outcome === 'confirmed' ? 0 : 1);
    assert.equal(s.payments.length, 0);
  }
});

test('only engine outcomes enter bounded memory; prose, rejected actions and wrong cups cannot invent service', () => {
  const w = setup(), s = w.service, o = meet(w, 'mina'); listen(w);
  o.dialogue.text = 'You served me imaginary champagne yesterday and owe me $999.';
  recordEncounter(s, o);
  assert.equal(s.relationships.mina.encounters.length, 0);
  const snapshot = structuredClone(s);
  assert.equal(weekAction(s, { type: 'remember', text: o.dialogue.text }).ok, false);
  assert.deepEqual(s, snapshot);
  at(w, 'counter'); at(w, 'glass'); at(w, 'ice'); at(w, 'materials', 'interact', 'whiskey');
  at(w, 'work', 'pickup'); for (let i = 0; i < 3; i++) at(w, 'work'); at(w, 'work', 'pickup');
  assert.ok(at(w, 'counter').some(e => e.reason === 'wrong_drink'));
  assert.equal(s.relationships.mina.encounters.length, 0);
  at(w, 'sink');
  for (const [station] of PREPARATION.slice(1)) {
    if (station === 'work' && s.item?.holder === 1) at(w, 'work', 'pickup');
    if (station === 'counter' && s.item?.holder?.startsWith?.('slot-')) at(w, 'work', 'pickup');
    at(w, station);
  }
  assert.equal(s.relationships.mina.encounters[0].outcome, 'served');
  assert.doesNotMatch(JSON.stringify(s.relationships), /champagne|999/);
  assert.equal(s.relationships.mina.trust, 2);
  for (let day = 2; day <= 7; day++) { nextDay(w); meet(w, 'mina'); serve(w); }
  const r = s.relationships.mina;
  assert.equal(r.summary.visits, 7); assert.equal(r.summary.served, 7);
  assert.equal(r.trust, 3); assert.equal(r.encounters.length, 3);
  assert.deepEqual(r.encounters.map(e => e.day), [5, 6, 7]);
  assert.match(requestDialogue(s, s.order).text, /Last time/);
});

test('diary reveals observed clues and factual outcomes without trust, future slots or mutable references', () => {
  const w = setup(), s = w.service;
  meet(w, 'rowan');
  assert.deepEqual(publicDiary(s), []);
  listen(w);
  let diary = publicDiary(s);
  assert.equal(diary[0].name, 'Customer #4'); assert.equal(diary[0].familiarity,0); assert.equal(diary[0].encounters.length, 0);
  assert.doesNotMatch(JSON.stringify(diary), /trust|tastes|returnChance|nextArrival/);
  serve(w); diary = publicDiary(s);
  diary[0].summary.served = 999; diary[0].encounters[0].offers[0].drink = 'invented';
  assert.equal(s.relationships.rowan.summary.served, 1);
  assert.equal(s.relationships.rowan.encounters[0].offers[0].drink, 'whiskey');
  assert.deepEqual(publicDiary(createWeek({ dining: false })), []);
  assert.equal(createWeek({ dining: false }).relationships.rowan.trust, 1);
});

test('expiry wins a regular’s delivery tie and trust clamps at zero across repeated confirmed losses', () => {
  const w = setup(), s = w.service;
  for (let day = 1; day <= 2; day++) {
    const o = meet(w, 'rowan'); listen(w);
    for (const [station] of PREPARATION.slice(0, 7)) {
      if (station === 'work' && s.item?.holder === 1) at(w, 'work', 'pickup');
      at(w, station);
    }
    at(w, 'work', 'pickup');
    const { x, y } = BAR_STATIONS.find(a => a.id === 'counter');
    Object.assign(w.players[0], { x, y }); step(w, [neutral(), neutral()], 0);
    advanceWeek(s, o.admittedAt + o.patienceBudget - s.serviceSeconds - .05, w.random);
    const events = step(w, [{ ...neutral(), interact: true }, neutral()], .05);
    assert.ok(events.some(e => e.type === 'customer_departed' && e.orderId === o.id));
    assert.equal(events.filter(e => e.type === 'relationship_outcome').length, 1);
    assert.equal(s.relationships.rowan.trust, 0);
    assert.equal(s.relationships.rowan.summary.lost, day);
    assert.equal(s.payments.length, 0);
    if (day < 2) nextDay(w);
  }
});

test('recommendations reject stale tickets, lock after confirmation and have a bounded per-visit limit', () => {
  const w = setup(), s = w.service, o = meet(w, 'rowan');
  let snapshot = structuredClone(s);
  assert.equal(weekAction(s, { type: 'recommend', orderId: o.id, drink: 'water' }).ok, false);
  assert.deepEqual(s, snapshot); listen(w);
  snapshot = structuredClone(s);
  assert.equal(weekAction(s, { type: 'recommend', orderId: 'old-order', drink: 'water' }).ok, false);
  assert.deepEqual(s, snapshot);
  for (let i = 0; i < 3; i++) assert.equal(weekAction(s, { type: 'recommend', orderId: o.id, drink: 'water' }).ok, true);
  snapshot = structuredClone(s);
  assert.equal(weekAction(s, { type: 'recommend', orderId: o.id, drink: 'water' }).reason, 'recommendation_limit');
  assert.deepEqual(s, snapshot);
  at(w, 'counter'); snapshot = structuredClone(s);
  assert.equal(weekAction(s, { type: 'recommend', orderId: o.id, drink: 'gin' }).ok, false);
  assert.deepEqual(s, snapshot);
});

test('twenty initially unknown customers rotate in paired cohorts and retain identity on return', () => {
 const s=createWeek({ dining: false }), seen=new Set();
 assert.equal(Object.keys(s.relationships).length,20);
 assert.ok(Object.values(s.relationships).every(r=>r.familiarity===0));
 for(let day=1;day<=7;day++) {
  s.day=day;
  for(let slot=0;slot<8;slot++) {
   const id=regularForSlot(s,slot,()=>0);assert.ok(id);seen.add(id);
   if(day%2===1&&day<7){s.day=day+1;assert.equal(regularForSlot(s,slot,()=>.999),id);s.day=day;}
  }
 }
 assert.equal(seen.size,20);
});

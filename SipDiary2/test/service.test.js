import test from 'node:test';
import assert from 'node:assert/strict';
import { createWorld, step, neutral, keyboardInput, gamepadInput } from '../src/core.js';

const interact = { ...neutral(), interact: true };
const pass = { ...neutral(), pass: true };
const world = () => createWorld({ service: true });
function at(w, id, x, y) { Object.assign(w.players[id - 1], { x, y }); }
function act(w, a = neutral(), b = neutral()) {
  step(w, [neutral(), neutral()], 0);
  return step(w, [a, b], 0.016);
}
function invariant(w) {
  const s = w.service;
  assert.ok(Object.values(s.stock).every(n => Number.isInteger(n) && n >= 0));
  assert.ok(s.payments.length <= 1);
  assert.equal(s.cash, s.payments.reduce((sum, p) => sum + p.amount, 0));
  assert.equal(s.order.owner, typeof s.item?.holder === 'number' ? s.item.holder : null);
  assert.equal(s.order.status === 'paid', s.payments.length === 1);
  if (s.item) { assert.equal(s.item.orderId, s.order.id); assert.equal(s.order.itemId, s.item.id); }
}

for (const maker of [1, 2]) test(`P${maker} prepares, passes, teammate delivers exactly once`, () => {
  const w = world(), other = 3 - maker;
  at(w, maker, 280, 185); act(w, ...(maker === 1 ? [interact, neutral()] : [neutral(), interact]));
  at(w, 1, 480, 250); at(w, 2, 500, 250);
  act(w, ...(maker === 1 ? [pass, neutral()] : [neutral(), pass]));
  assert.equal(w.service.item.holder, other);
  at(w, other, 680, 185);
  for (let i = 0; i < 5; i++) act(w, interact, interact);
  assert.equal(w.service.cash, 12); assert.equal(w.service.payments.length, 1);
  assert.equal(w.service.item.preparedBy, maker); assert.equal(w.service.item.deliveredBy, other);
  assert.deepEqual(w.service.stock, { gin: 0, tonic: 0 }); invariant(w);
});

test('simultaneous preparation creates one item and deducts the last recipe once', () => {
  const w = world(); at(w, 2, 280, 185);
  const events = act(w, interact, interact);
  assert.equal(w.service.item.holder, 1);
  assert.equal(events.filter(e => e.type === 'interaction').length, 1);
  assert.ok(events.some(e => e.reason === 'order_unavailable'));
  assert.deepEqual(w.service.stock, { gin: 0, tonic: 0 }); invariant(w);
});

test('missing ingredient rejects the whole recipe without partial deduction', () => {
  for (const stock of [{ gin: 1, tonic: 0 }, { gin: 0, tonic: 1 }]) {
    const w = world(); w.service.stock = { ...stock };
    const events = act(w, interact);
    assert.ok(events.some(e => e.reason === 'insufficient_stock'));
    assert.deepEqual(w.service.stock, stock); assert.equal(w.service.item, null); invariant(w);
  }
});

test('tray contention has one winner; place/pickup cannot chain within a frame', () => {
  const w = world(); act(w, interact);
  at(w, 1, 480, 320); at(w, 2, 480, 320);
  act(w, interact, interact);
  assert.equal(w.service.item.holder, 'tray'); invariant(w);
  const events = act(w, interact, interact);
  assert.equal(w.service.item.holder, 1);
  assert.ok(events.some(e => e.reason === 'item_unavailable')); invariant(w);
  act(w, interact); act(w, neutral(), interact);
  assert.equal(w.service.order.owner, 2); invariant(w);
});

test('pass and delivery conflict cannot chain, duplicate or lose the drink', () => {
  const w = world(); act(w, interact);
  at(w, 1, 660, 185); at(w, 2, 680, 185);
  act(w, pass, interact);
  assert.equal(w.service.cash, 0); assert.equal(w.service.item.holder, 2);
  act(w, pass, pass); assert.equal(w.service.item.holder, 1);
  act(w, interact, pass); assert.equal(w.service.cash, 12); invariant(w);
});

test('range, held buttons and overlapping interact/pass preserve ownership', () => {
  const w = world(); act(w, interact);
  assert.ok(act(w, pass).some(e => e.reason === 'partner_out_of_range'));
  at(w, 2, 300, 265);
  act(w, pass, pass); assert.equal(w.service.item.holder, 2);
  step(w, [pass, pass], 0.016); assert.equal(w.service.item.holder, 2);
  act(w, { ...interact, pass: true }, neutral());
  assert.equal(w.service.item.holder, 2); invariant(w);
  assert.equal(keyboardInput(new Set(['KeyQ']), 1).pass, true);
  assert.equal(keyboardInput(new Set(['Slash']), 2).pass, true);
  assert.equal(gamepadInput({ mapping: 'standard', axes: [], buttons: [{}, { pressed: true }] }).pass, true);
});

test('seeded adversarial input sequences preserve stock, ownership and payment invariants', () => {
  let seed = 703;
  const rand = n => { seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0; return (seed >>> 16) % n; };
  const positions = [[280,185], [480,320], [680,185], [30,450]];
  for (let run = 0; run < 100; run++) {
    const w = world();
    for (let i = 0; i < 100; i++) {
      for (const p of w.players) [p.x, p.y] = positions[rand(4)];
      act(w, [neutral(), interact, pass, { ...interact, pass: true }][rand(4)],
        [neutral(), interact, pass, { ...interact, pass: true }][rand(4)]);
      invariant(w);
      assert.deepEqual(w.service.stock, w.service.item ? { gin: 0, tonic: 0 } : { gin: 1, tonic: 1 });
    }
  }
});

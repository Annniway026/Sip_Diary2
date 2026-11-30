import test from 'node:test';
import assert from 'node:assert/strict';
import { createWorld, step, keyboardInput, gamepadInput, neutral } from '../src/core.js';

test('both keyboard streams move and interact on the same frame', () => {
  const world = createWorld();
  const keys = new Set(['KeyD', 'KeyE', 'ArrowLeft', 'Enter']);
  const events = step(world, [keyboardInput(keys, 1), keyboardInput(keys, 2)], 1 / 60);
  assert.ok(world.players[0].x > 280);
  assert.ok(world.players[1].x < 680);
  assert.equal(world.dualMoving, true);
  const interactions = events.filter(e => e.type === 'interaction');
  assert.deepEqual(interactions.map(e => [e.playerId, e.stationId, e.frame]), [[1, 'mix', 1], [2, 'serve', 1]]);
  assert.equal(events.filter(e => e.type === 'dual_interaction').length, 1);
});

test('keyboard and standard gamepad can act together; holding does not repeat', () => {
  const world = createWorld();
  const pad = { mapping: 'standard', axes: [-1, 0], buttons: [{ pressed: true }] };
  const inputs = [keyboardInput(new Set(['KeyD', 'KeyE']), 1), gamepadInput(pad)];
  step(world, inputs, 1 / 60);
  for (let i = 0; i < 10; i++) assert.equal(step(world, inputs, 1 / 60).filter(e => e.type === 'interaction').length, 0);
  assert.deepEqual(world.players.map(p => p.count), [1, 1]);
  step(world, [neutral(), neutral()], 1 / 60);
  assert.equal(step(world, inputs, 1 / 60).filter(e => e.type === 'interaction').length, 2);
});

test('one player holding interaction never blocks the other player', () => {
  const world = createWorld();
  step(world, [{ ...neutral(), interact: true }, neutral()], 0.016);
  const events = step(world, [{ ...neutral(), interact: true }, { ...neutral(), interact: true }], 0.016);
  assert.deepEqual(events.filter(e => e.type === 'interaction').map(e => e.playerId), [2]);
});

test('out of range input provides failure feedback without success', () => {
  const world = createWorld(); world.players[0].x = 30; world.players[0].y = 450;
  const events = step(world, [{ ...neutral(), interact: true }, neutral()], 0.016);
  assert.equal(world.players[0].count, 0);
  assert.equal(events[0].type, 'interaction_missed');
});

test('gamepad deadzone, missing device, unsupported mapping, D-pad', () => {
  assert.deepEqual(gamepadInput(null), neutral());
  assert.deepEqual(gamepadInput({ mapping: '' }), neutral());
  assert.deepEqual(gamepadInput({ mapping: 'standard', axes: [0.1, -0.19], buttons: [] }), neutral());
  const buttons = Array.from({ length: 16 }, (_, i) => ({ pressed: i === 15 }));
  assert.equal(gamepadInput({ mapping: 'standard', axes: [0, 0], buttons }).x, 1);
});

test('movement speed is diagonal-normalized and long frames are capped', () => {
  const world = createWorld();
  step(world, [{ x: 1, y: 1, interact: false }, neutral()], 10);
  assert.ok(Math.abs(Math.hypot(world.players[0].x - 280, world.players[0].y - 265) - 8) < 1e-9);
  assert.equal(world.elapsed, 0.05);
});

test('simultaneous movement evidence ends when one stream stops', () => {
  const world = createWorld(), moving = { x: 1, y: 0, interact: false };
  step(world, [moving, moving], 0.02);
  const events = step(world, [moving, neutral()], 0.02);
  assert.equal(world.dualMoveSeconds, 0.02);
  assert.equal(events[0].type, 'dual_move_end');
});

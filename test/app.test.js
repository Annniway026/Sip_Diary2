import test from 'node:test';
import assert from 'node:assert/strict';

test('browser adapter wires keyboard, feedback, pause, focus, and log export', async () => {
  // A simulated DOM checks our event wiring. It is NOT a real browser/hardware test.
  const listeners = new Map(), nodes = new Map();
  const drawing = new Proxy({}, { get: () => () => {} });
  class Element {
    constructor(id) { this.id = id; this.value = id === 'mode' ? 'gamepad' : ''; this.textContent = ''; }
    closest() { return null; }
    addEventListener(type, fn) { listeners.set(`${this.id}:${type}`, fn); }
    getContext() { return drawing; }
    focus() {}
    click() { this.onclick?.(); }
  }
  const on = (type, fn) => listeners.set(type, fn);
  const dispatch = (type, props = {}) => listeners.get(type)?.({ target: nodes.get('game'), preventDefault() {}, ...props });
  let nextFrame, exportedBlob, now = performance.now(), urlRevoked = false;
  const originalLog = console.info;
  console.info = () => {};
  globalThis.HTMLElement = Element;
  globalThis.window = { addEventListener: on };
  globalThis.document = { hasFocus: () => true, hidden: false,
    getElementById: id => { if (!nodes.has(id)) nodes.set(id, new Element(id)); return nodes.get(id); },
    addEventListener: on, createElement: id => new Element(id) };
  Object.defineProperty(globalThis, 'navigator', { configurable: true,
    value: { userAgent: 'simulated-dom-test', getGamepads: () => [] } });
  globalThis.requestAnimationFrame = fn => { nextFrame = fn; };
  const originalCreate = URL.createObjectURL, originalRevoke = URL.revokeObjectURL;
  URL.createObjectURL = blob => { exportedBlob = blob; return 'blob:test'; };
  URL.revokeObjectURL = () => { urlRevoked = true; };
  const frame = () => { now += 16.667; nextFrame(now); };
  try {
    await import('../src/app.js');
    nodes.get('mode').value = 'keyboard'; nodes.get('mode').onchange(); frame();
    for (const code of ['KeyD', 'ArrowLeft', 'KeyE', 'Enter']) dispatch('keydown', { code });
    frame();
    assert.equal(nodes.get('interactions').textContent, 0);
    assert.match(nodes.get('status').textContent, /not_deliverable/);
    assert.match(nodes.get('p1').textContent, /Successes 1/);
    assert.match(nodes.get('p2').textContent, /Successes 0/);
    frame(); assert.equal(nodes.get('interactions').textContent, 0);
    nodes.get('pause').click();
    const pausedFrame = nodes.get('frame').textContent;
    frame(); assert.equal(nodes.get('frame').textContent, pausedFrame);
    nodes.get('pause').click(); frame();
    assert.match(nodes.get('p1').textContent, /Idle/);
    dispatch('blur'); const blurredFrame = nodes.get('frame').textContent;
    frame(); assert.equal(nodes.get('frame').textContent, blurredFrame);
    dispatch('focus'); frame();
    assert.notEqual(nodes.get('frame').textContent, blurredFrame);
    for (const code of ['KeyD', 'ArrowLeft', 'KeyE', 'Enter']) dispatch('keyup', { code });
    const move = (code, count) => { dispatch('keydown', { code }); for (let i = 0; i < count; i++) frame(); dispatch('keyup', { code }); frame(); };
    move('KeyD', 75); move('ArrowLeft', 40);
    dispatch('keydown', { code: 'KeyQ' }); frame(); dispatch('keyup', { code: 'KeyQ' }); frame();
    assert.match(nodes.get('p2').textContent, /Holding drink-1/);
    move('ArrowRight', 40);
    dispatch('keydown', { code: 'Enter' }); frame(); dispatch('keyup', { code: 'Enter' }); frame();
    assert.match(nodes.get('stock').textContent, /Cash \$12 · Payments 1/);
    assert.match(nodes.get('order').textContent, /paid/);
    nodes.get('export').click();
    const data = JSON.parse(await exportedBlob.text());
    assert.equal(data.evidenceKind, 'browser-session');
    assert.equal(data.summary.dualInteractions, 0);
    assert.equal(data.summary.service.cash, 12);
    assert.equal(data.summary.service.item.preparedBy, 1);
    assert.equal(data.summary.service.item.deliveredBy, 2);
    assert.ok(data.summary.dualMoveSeconds > 0);
    assert.ok(data.records.some(e => e.action === 'passed'));
    assert.ok(data.records.some(e => e.action === 'delivered'));
    // Every movement sample and interaction is attributable to a frame.
    assert.ok(data.records.every(e => Number.isInteger(e.frame)));
    await new Promise(resolve => setTimeout(resolve, 1050));
    assert.equal(urlRevoked, true);
  } finally {
    console.info = originalLog;
    URL.createObjectURL = originalCreate; URL.revokeObjectURL = originalRevoke;
  }
});

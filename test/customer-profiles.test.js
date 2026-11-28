import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { CUSTOMER_PROFILES, getCustomerProfile, createCustomerCatalog, validateCustomerProfile, matchCustomerPreference } from '../src/customer-profiles.js';
import { buildCustomerContext } from '../src/customer-context.js';
import { createWeek, weekAction, advanceWeek, finishWeekTick } from '../src/economy.js';
import { requestDialogue, recommendationDialogue, requestedDrink, legalResponses, REGULARS } from '../src/relationships.js';
import { createWorld, step, neutral } from '../src/core.js';
import { BAR_STATIONS, PREPARATION } from '../src/preparation.js';

test('individual JSON profiles are the validated, deeply frozen runtime source', async () => {
  assert.equal(Object.values(CUSTOMER_PROFILES).filter(p=>p.kind==='regular').length,20);
  assert.equal(Object.keys(CUSTOMER_PROFILES).length,21);
  for (const [id, profile] of Object.entries(CUSTOMER_PROFILES)) {
    const json = JSON.parse(await readFile(new URL(`../src/data/customers/${id}.json`, import.meta.url), 'utf8'));
    assert.deepEqual(profile, json);
    assert.equal(validateCustomerProfile(json), json);
    assert.ok(Object.isFrozen(profile.interaction.responseTemplates));
    assert.throws(() => { profile.preferences.drinkAffinity.water = 'restricted'; }, TypeError);
    if (profile.kind === 'regular') {
      assert.equal(REGULARS[id].clue, json.interaction.publicClue);
      assert.deepEqual(REGULARS[id].tastes, json.preferences.drinkAffinity);
    }
  }
  assert.throws(() => getCustomerProfile('missing'), /Unknown customer/);
});

test('validation rejects malformed profiles, unknown fields, conflicting rules and unsafe template slots', () => {
  const changes = [
    p => { delete p.id; }, p => { p.schemaVersion = 2; }, p => { p.id = '../rowan'; },
    p => { p.preferences.drinkAffinity.gin = 'sometimes'; },
    p => { p.preferences.drinkAffinity.water = 'disliked'; },
    p => { p.preferences.hardRestrictions.alcoholFree = true; },
    p => { p.preferences.flavorTags.liked.push('mild'); },
    p => { p.preferences.flavorTags.disliked.push('mild'); },
    p => { p.ordering.recommendationLimit = 4; }, p => { p.ordering.recommendationLimit = 1.5; },
    p => { p.ordering.arrivalSlot = null; }, p => { p.ordering.arrivalSlot = 9; },
    p => { p.ordering.requestPolicy = 'unknown_policy'; },
    p => { p.interaction.memory.maxEncounters = 999; },
    p => { p.interaction.memory.trust = 3; }, p => { p.interaction.publicClue = ''; },
    p => { p.interaction.requestTemplate = '{memory}{futureSchedule} {drink}'; },
    p => { p.interaction.responseTemplates.accept = '{memory} Yes.'; },
    p => { p.interaction.requestTemplate = 'An order without a drink slot.'; },
    p => { p.verifiedHistory = [{ text: 'invented service' }]; },
  ];
  for (const change of changes) {
    const p = structuredClone(CUSTOMER_PROFILES.rowan); change(p);
    assert.throws(() => validateCustomerProfile(p));
  }
  const profiles = Object.values(CUSTOMER_PROFILES);
  assert.throws(() => createCustomerCatalog([...profiles, profiles[0]]), /Duplicate customer ID/);
  const duplicateSlot = structuredClone(CUSTOMER_PROFILES.mina); duplicateSlot.ordering.arrivalSlot = 4;
  assert.doesNotThrow(() => createCustomerCatalog([profiles[0], duplicateSlot, CUSTOMER_PROFILES.walkin]));
  assert.throws(() => createCustomerCatalog([profiles[0]]), /walkin archetype/);
});

test('preference matching differentiates restrictions, tastes and unknown drinks without granting trust acceptance', () => {
  assert.deepEqual(matchCustomerPreference('jules', 'gin'), { allowed: false, affinity: 'restricted', reason: 'hard_restriction' });
  assert.deepEqual(matchCustomerPreference('rowan', 'gin'), { allowed: true, affinity: 'disliked', reason: 'preference' });
  assert.equal(matchCustomerPreference('mina', 'whiskey').affinity, 'compatible');
  assert.equal(matchCustomerPreference('mina', 'water').affinity, 'preferred');
  assert.equal(matchCustomerPreference('mina', 'unknown').reason, 'unknown_drink');
  assert.equal(matchCustomerPreference('mina', 'toString').reason, 'unknown_drink');
});

test('every customer requests an available unrestricted drink across all menus, sampled choices and trust levels', () => {
  const s = createWeek({ dining: false });
  for (const profile of Object.values(CUSTOMER_PROFILES)) {
    const regularId = profile.kind === 'regular' ? profile.id : null;
    for (const menu of [['gin', 'water'], ['whiskey', 'water'], ['gin', 'whiskey', 'water']]) {
      s.menu = menu;
      for (let trust = 0; trust <= 3; trust++) {
        if (regularId) s.relationships[regularId].trust = trust;
        for (const sampled of menu) {
          const drink = requestedDrink(s, regularId, sampled);
          const label = `${profile.id}, menu ${menu}, trust ${trust}, sampled ${sampled}`;
          assert.ok(menu.includes(drink), label);
          assert.equal(matchCustomerPreference(profile.id, drink).allowed, true, label);
          if (profile.ordering.requestPolicy === 'preferred_menu_choice') {
            assert.deepEqual(legalResponses(s, { regularId }, drink), ['accept'], label);
          }
        }
      }
    }
  }
});

function regularWorld(id) {
  const w = createWorld({ service: true }), s = w.service = createWeek({ dining: false });
  w.random = () => 0;
  weekAction(s, { type: 'menu', menu: ['gin', 'whiskey', 'water'] });
  for (const playerId of [1, 2]) weekAction(s, { type: 'ready', playerId });
  for (const slot of [0, 12, 28, 44, 60, 76]) {
    advanceWeek(s, slot - s.serviceSeconds, w.random);
    if (s.order.regularId === id) return w;
    weekAction(s, { type: 'decline' });
  }
  assert.fail('Expected regular not admitted');
}
function interact(w, station, action = 'interact') {
  const { x, y } = BAR_STATIONS.find(a => a.id === station);
  Object.assign(w.players[0], { x, y });
  step(w, [neutral(), neutral()], 0);
  return step(w, [{ ...neutral(), [action]: true }, neutral()], 0);
}

test('agent context derives identity and legal choices, excludes other customers and scheduling, and cannot mutate state', () => {
  const w = regularWorld('jules'), s = w.service, o = s.order;
  // These fields must never be serialized through an accidental whole-world clone.
  s.secretTestMarker = 'private-marker';
  const context = buildCustomerContext(s, o);
  assert.equal(context.customer.profileId, 'jules');
  assert.equal(context.customer.name,null);
  assert.equal(context.customer.kind,'stranger');
  assert.equal(context.preferences.hardRestrictions.alcoholFree, true);
  assert.deepEqual(context.verifiedHistory, []);
  assert.equal(context.allowedResponses[0].authoredText, requestDialogue(s, o).text);
  assert.doesNotMatch(JSON.stringify(context), /private-marker|arrivalSlot|nextArrival|trust|rowan|mina|cash|stock/);
  context.preferences.hardRestrictions.alcoholFree = false;
  context.encounter.activeMenu.length = 0;
  assert.equal(getCustomerProfile('jules').preferences.hardRestrictions.alcoholFree, true);
  assert.equal(s.menu.length, 3);
  assert.throws(() => buildCustomerContext(s, { ...o }), /current unconfirmed/);
  assert.throws(() => buildCustomerContext(s, o, { stage: 'recommendation', offeredDrink: 'gin' }), /heard request/);
  interact(w, 'counter'); interact(w, 'counter');
  const offer = buildCustomerContext(s, o, { stage: 'recommendation', offeredDrink: 'gin' });
  assert.deepEqual(offer.allowedResponses, [{ id: 'restricted', authoredText: recommendationDialogue(s, o, 'gin', 'restricted').text }]);
  assert.equal(offer.boundaries.mayChangeWorldState, false);
  assert.equal(s.relationships.jules.trust, 1);
  for (let i = 0; i < 3; i++) weekAction(s, { type: 'recommend', orderId: o.id, drink: 'gin' });
  assert.throws(() => buildCustomerContext(s, o, { stage: 'recommendation', offeredDrink: 'water' }), /limit reached/);
  interact(w, 'counter');
  assert.throws(() => buildCustomerContext(s, o), /current unconfirmed/);
});

test('agent history contains only actual own outcomes and event IDs, with diagnostic trust omitted', () => {
  const w = regularWorld('mina'), s = w.service, o = s.order;
  Object.assign(s.stock, { gin: 1, tonic: 1, garnish: 1 });
  interact(w, 'counter'); interact(w, 'counter');
  for (const [station] of PREPARATION) {
    if (station === 'work' && s.item?.holder === 1) interact(w, 'work', 'pickup');
    if (station === 'counter' && s.item?.holder?.startsWith?.('slot-')) interact(w, 'work', 'pickup');
    interact(w, station);
  }
  assert.equal(o.status, 'paid');
  // Same customer starts a new encounter through the next day's real admission.
  advanceWeek(s, 150, w.random); finishWeekTick(s);
  weekAction(s, { type: 'next' });
  for (const playerId of [1, 2]) weekAction(s, { type: 'ready', playerId });
  for (const slot of [0, 12, 28, 44, 60]) {
    advanceWeek(s, slot - s.serviceSeconds, w.random);
    if (s.order.regularId === 'mina') break;
    weekAction(s, { type: 'decline' });
  }
  const context = buildCustomerContext(s, s.order);
  assert.equal(context.verifiedHistory.length, 1);
  assert.equal(context.verifiedHistory[0].outcome, 'served');
  assert.equal(context.verifiedHistory[0].drink, 'gin');
  assert.deepEqual(context.allowedEventIds, [s.relationships.mina.encounters[0].id]);
  assert.equal(context.allowedResponses[0].id, 'return_request');
  assert.match(context.allowedResponses[0].authoredText, /Last time you served me Gin & Tonic/);
  assert.doesNotMatch(JSON.stringify(context), /trustBefore|trustAfter|rowan|jules/);
  context.verifiedHistory[0].offers[0].drink = 'invented';
  assert.equal(s.relationships.mina.encounters[0].offers[0].drink, 'gin');
});

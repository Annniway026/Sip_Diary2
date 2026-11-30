import { CUSTOMER_PROFILES, profileForOrder, matchCustomerPreference, renderCustomerTemplate } from './customer-profiles.js';
// Engine-owned relationship rules. Dialogue is a projection, never a memory source.
export const RELATIONSHIP_VERSION = 'customer-familiarity-v2';
export const FAMILIARITY_RULES = Object.freeze({ initial: 0, correctDelivery: 1, nameThreshold: 2 });
export const TRUST_RULES = Object.freeze({ initial: 1, min: 0, max: 3,
  acceptance: Object.freeze({ preferred: 0, compatible: 2, disliked: 3 }),
  service: Object.freeze({ preferred: 1, compatible: 0, disliked: -1, lost: -1 }),
  returnChance: Object.freeze([0, .35, .7, 1]) });
// Compatibility view for the existing diary and service rules; JSON is the source.
export const REGULARS = Object.freeze(Object.fromEntries(Object.values(CUSTOMER_PROFILES)
  .filter(p => p.kind === 'regular').map(p => [p.id, Object.freeze({ name: p.displayName,
    clue: p.interaction.publicClue, tastes: p.preferences.drinkAffinity,
    alcoholFree: p.preferences.hardRestrictions.alcoholFree })])));
const drinkNames = { gin: 'Gin & Tonic', whiskey: 'Whiskey Highball', water: 'Sparkling Water' };
const noop = () => {};
export function createRelationships() {
  return Object.fromEntries(Object.keys(REGULARS).map(id => [id, { trust: TRUST_RULES.initial, familiarity: FAMILIARITY_RULES.initial, firstNumber: null, discovered: false,
    encounters: [], summary: { visits: 0, served: 0, lost: 0, unserved: 0 } }]));
}
// Rotate cohorts every two days so strangers can return and become known.
// All twenty identities are eligible within the seven-day schedule.
export function regularForSlot(s, slot, random) {
  const pool = Object.values(CUSTOMER_PROFILES).filter(p => p.kind === 'regular' && p.ordering.arrivalSlot === slot + 1);
  return pool[Math.floor((s.day - 1) / 2) % pool.length]?.id || null;
}
export function legalResponses(s, o, drink) {
  if (!drinkNames[drink] || !s.menu.includes(drink)) return ['unavailable'];
  const profile = REGULARS[o.regularId];
  if (!profile) return ['accept'];
  const match = matchCustomerPreference(o.regularId, drink);
  if (!match.allowed) return ['restricted'];
  const taste = match.affinity;
  return s.relationships[o.regularId].trust >= TRUST_RULES.acceptance[taste] ? ['accept'] : ['decline'];
}
export function requestedDrink(s, regularId, sampled) {
  if (!regularId) return sampled;
  if (CUSTOMER_PROFILES[regularId].ordering.requestPolicy === 'random_menu_choice') return sampled;
  const o = { regularId };
  const choices = s.menu.filter(drink => legalResponses(s, o, drink).includes('accept'));
  const preferred = choices.filter(drink => REGULARS[regularId].tastes[drink] === 'preferred');
  return (preferred.includes(sampled) ? sampled : preferred[0]) || (choices.includes(sampled) ? sampled : choices[0]);
}
export function knownCustomerName(s, id) {
  return s.relationships[id]?.familiarity >= FAMILIARITY_RULES.nameThreshold ? REGULARS[id]?.name : null;
}
export function customerLabel(o, s) {
  const name = s && knownCustomerName(s, o.regularId);
  return `Customer #${o.customerNumber}${name ? ` · ${name}` : ''}`;
}
function memoryCue(s, o) {
  if (profileForOrder(o).interaction.memory.mentionPolicy === 'none') return { text: '', eventIds: [] };
  const prior = s.relationships[o.regularId]?.encounters.at(-1);
  if (!prior) return { text: '', eventIds: [] };
  const text = prior.outcome === 'served'
    ? `Last time you served me ${drinkNames[prior.drink]}. `
    : prior.outcome === 'lost' ? 'Last time my confirmed order never arrived. ' : 'Last time I left without a drink. ';
  return { text, eventIds: [prior.id] };
}
export function requestDialogue(s, o) {
  const p = profileForOrder(o), cue = memoryCue(s, o);
  return { text: renderCustomerTemplate(p.interaction.requestTemplate, { memory: cue.text, clue: p.interaction.publicClue, drink: o.recipe }),
    eventIds: cue.eventIds, responseId: !o.regularId ? 'request' : cue.eventIds.length ? 'return_request' : 'first_request' };
}
export function observeRequest(s, o, emit = noop) {
  if (!o.regularId || o.requestObserved) return;
  o.requestObserved = true;
  s.relationships[o.regularId].discovered = true;
  s.relationships[o.regularId].firstNumber ??= o.customerNumber;
  emit('customer_clue', { customerId: o.customerId, orderId: o.id, clue: REGULARS[o.regularId].clue });
}
export function recordOffer(s, o, drink, responseId, emit = noop) {
  const offer = { id: `${o.id}-offer-${(o.offers?.length || 0) + 1}`, drink, responseId, at: s.serviceSeconds };
  (o.offers ||= []).push(offer);
  emit('customer_offer', { customerId: o.customerId, orderId: o.id, ...offer });
}
export function recommendationDialogue(s, o, drink, responseId) {
  const p = profileForOrder(o), cue = memoryCue(s, o);
  const line = renderCustomerTemplate(p.interaction.responseTemplates[responseId], { drink: drinkNames[drink] });
  return { text: cue.text + line, eventIds: cue.eventIds, responseId };
}
// Called only at a verified terminal engine transition. Idempotence is per order.
export function recordEncounter(s, o, emit = noop) {
  if (!o.regularId || o.relationshipRecorded || !s.orders.includes(o)) return;
  let outcome;
  if (o.status === 'paid' && s.payments.some(p => p.orderId === o.id && p.customerId === o.customerId && p.recipe === o.drink &&
      s.items.some(c => c.id === p.itemId && c.orderId === o.id && c.deliveredTo === o.customerId && c.recipe === o.drink))) outcome = 'served';
  else if (o.status === 'lost' && o.confirmedAt !== undefined && o.departureReason) outcome = 'lost';
  else if (['departed', 'declined'].includes(o.status)) outcome = 'unserved';
  else return;
  const r = s.relationships[o.regularId], before = r.trust;
  const familiarityBefore = r.familiarity;
  r.firstNumber ??= o.customerNumber;
  if (outcome === 'served') r.familiarity += FAMILIARITY_RULES.correctDelivery;
  const delta = outcome === 'served' ? TRUST_RULES.service[REGULARS[o.regularId].tastes[o.drink]]
    : outcome === 'lost' ? TRUST_RULES.service.lost : 0;
  r.trust = Math.max(TRUST_RULES.min, Math.min(TRUST_RULES.max, before + delta));
  const event = { id: `${o.id}-outcome`, orderId: o.id, customerId: o.customerId, day: o.day,
    drink: o.drink, outcome, confirmed: o.confirmedAt !== undefined, waitSeconds: o.resolvedAt - o.admittedAt,
    reason: o.departureReason || (outcome === 'unserved' ? 'declined' : 'delivered'),
    offers: (o.offers || []).map(offer => ({ ...offer })), trustBefore: before, trustAfter: r.trust,
    ...(o.conversation?{feedback:o.feedback || null,conversation:o.conversation.transcript.map(t=>({...t,eventIds:[...t.eventIds]}))}:{}),
    familiarityBefore, familiarityAfter: r.familiarity, nameRevealed: familiarityBefore < FAMILIARITY_RULES.nameThreshold && r.familiarity >= FAMILIARITY_RULES.nameThreshold };
  o.relationshipRecorded = true;
  r.encounters.push(event);
  r.encounters = r.encounters.slice(-profileForOrder(o).interaction.memory.maxEncounters);
  r.summary.visits++;
  r.summary[outcome === 'served' ? 'served' : outcome === 'lost' ? 'lost' : 'unserved']++;
  emit('relationship_outcome', { ...event, offers: event.offers.map(offer => ({ ...offer })) });
}
// Public diary excludes trust values, private tastes and future return chances.
export function publicDiary(s) {
  return Object.entries(s.relationships).filter(([, r]) => r.discovered).map(([id, r]) => ({
    customerId: id, name: knownCustomerName(s, id) || `Customer #${r.firstNumber}`, familiarity:r.familiarity,
    nameKnown:!!knownCustomerName(s,id), nameThreshold:FAMILIARITY_RULES.nameThreshold, clue: REGULARS[id].clue, summary: { ...r.summary },
    encounters: r.encounters.map(({ id, day, drink, outcome, waitSeconds, offers,feedback,conversation }) => ({
      id, day, drink, outcome, waitSeconds, ...(conversation?{feedback,conversation:structuredClone(conversation)}:{}), offers: offers.map(({ drink, responseId }) => ({ drink, responseId })) })),
  }));
}

import { CUSTOMER_PROFILE_VERSION, profileForOrder } from './customer-profiles.js';
import { legalResponses, requestDialogue, recommendationDialogue, knownCustomerName, FAMILIARITY_RULES } from './relationships.js';

// A detached allowlisted projection for the bounded customer agent; never serialize the world.
// Derive identity from the active engine order rather than accepting a profile ID.
export function buildCustomerContext(s, o, { stage = 'arrival', offeredDrink, turn } = {}) {
  if (!s.orders.includes(o) || !s.queue.includes(o) || !['service', 'overtime'].includes(s.phase) ||
      o.status !== 'open' || o.prepStep !== 0) throw new Error('Customer context requires a current unconfirmed encounter');
  if(stage==='conversation' && turn && o.conversation) return structuredClone({
    customer:{id:o.customerId},encounter:{orderId:o.id,stage},conversation:turn.context,
    allowedEventIds:turn.memory?[turn.memory.id]:[],
  });
  if (!['arrival', 'recommendation'].includes(stage)) throw new Error('Unsupported customer interaction stage');
  if (stage === 'recommendation' && (s.phase !== 'service' || (s.dining ? !s.queue.includes(o) : s.queue[0] !== o) || o.dialogue?.stage !== 'request' || typeof offeredDrink !== 'string')) {
    throw new Error('Recommendations require the front customer, a heard request and an offered drink');
  }
  const p = profileForOrder(o), r = o.regularId ? s.relationships[o.regularId] : null;
  if (stage === 'recommendation' && (o.recommendations || 0) >= p.ordering.recommendationLimit) throw new Error('Recommendation limit reached');
  if (o.customerId !== (o.regularId || `customer-${o.customerNumber}`)) throw new Error('Customer identity does not match the encounter');
  const history = p.interaction.memory.mentionPolicy === 'none' ? []
    : (r?.encounters || []).slice(-p.interaction.memory.maxEncounters).map(e => ({
      id: e.id, day: e.day, drink: e.drink, outcome: e.outcome, confirmed: e.confirmed,
      waitSeconds: e.waitSeconds, reason: e.reason,
      offers: e.offers.map(({ id, drink, responseId }) => ({ id, drink, responseId })),
    }));
  const responseIds = stage === 'recommendation' ? legalResponses(s, o, offeredDrink)
    : [requestDialogue(s, o).responseId];
  return structuredClone({
    schemaVersion: 1, profileVersion: CUSTOMER_PROFILE_VERSION,
    customer: { id: o.customerId, profileId: p.id, name: knownCustomerName(s, o.regularId), kind: r?.familiarity >= FAMILIARITY_RULES.nameThreshold ? 'regular' : 'stranger', description: p.description },
    preferences: p.preferences,
    ordering: { style: p.ordering.style, requestPolicy: p.ordering.requestPolicy, recommendationLimit: p.ordering.recommendationLimit },
    interaction: { tone: p.interaction.tone, verbosity: p.interaction.verbosity, publicClue: p.interaction.publicClue,
      memoryMentionPolicy: p.interaction.memory.mentionPolicy, maxReplyCharacters: p.interaction.maxReplyCharacters },
    encounter: { orderId: o.id, day: o.day, stage, activeMenu: [...s.menu], requestedDrink: o.drink,
      ...(stage === 'recommendation' ? { offeredDrink } : {}) },
    verifiedHistory: history,
    allowedResponses: responseIds.map(id => ({ id, authoredText: stage === 'recommendation'
      ? recommendationDialogue(s, o, offeredDrink, id).text : requestDialogue(s, o).text })),
    allowedEventIds: history.map(e => e.id),
    boundaries: { historySource: 'verified_events_only', mayChangeWorldState: false, mayOverrideRestrictions: false },
  });
}

import { profileForOrder, matchCustomerPreference } from './customer-profiles.js';

export const CONVERSATION_VERSION = 'three-customer-dialogue-v1';
export const PILOT_CUSTOMERS = ['nico', 'theo', 'ava'];
export const DRINK_NAMES = { gin: 'Gin & Tonic', whiskey: 'Whiskey Highball', water: 'Sparkling Water' };
export const isPilot = (s, o) => !!s.dialoguePilot && !!profileForOrder(o).conversation;

// History facts are rendered by the engine. Generated present-tense reactions never supply memory.
export function relevantMemory(s, o) {
  const events = s.relationships[o.regularId]?.encounters || [];
  const prior = [...events].reverse().find(e => e.outcome === 'served') || events.at(-1);
  if (!prior) return null;
  const text = prior.outcome === 'served'
    ? `On day ${prior.day}, you served me ${DRINK_NAMES[prior.drink]}.${prior.feedback === 'liked' ? ' I liked it.' : prior.feedback === 'disliked' ? ' It was not to my taste.' : ''}`
    : prior.outcome === 'lost' ? `On day ${prior.day}, my confirmed order did not arrive.`
      : `On day ${prior.day}, I left without a drink.`;
  return { id: prior.id, drink: prior.drink, outcome: prior.outcome, feedback: prior.feedback || null, text };
}

export function startConversation(s, o, playerId) {
  const p = profileForOrder(o), memory = relevantMemory(s, o);
  o.conversation = { owner: playerId, revision: 0, turns: 0, phase: 'opening', originalDrink: o.drink,
    proposedDrink: null, asked: false, decision: null, memory, transcript: [] };
  o.dialogue = { stage: 'choice', speaker: 'customer', playerId,
    text: `${p.interaction.publicClue} A ${DRINK_NAMES[o.drink]}, perhaps?`, eventIds: [], responseId: 'opening', changedAt: s.serviceSeconds };
}

function suggestion(s, o) {
  const p = profileForOrder(o);
  return s.menu.filter(d => d !== o.conversation.originalDrink && matchCustomerPreference(p.id, d).allowed)
    .sort((a, b) => Number(p.preferences.drinkAffinity[b] === 'preferred') - Number(p.preferences.drinkAffinity[a] === 'preferred'))[0] || null;
}

export function conversationChoices(s, o) {
  const c = o?.conversation;
  if (!c || c.phase === 'ready' || o.prepStep !== 0 || o.status !== 'open') return [];
  const keep = { id: 'keep', text: `Let's keep your ${DRINK_NAMES[c.originalDrink]}.` };
  const candidate = suggestion(s, o);
  if (c.phase === 'opening') return [
    { id: 'ask', text: 'What matters most to you in a drink tonight?' },
    candidate ? { id: 'suggest', drink: candidate, text: `Would you try ${DRINK_NAMES[candidate]} for a change?` } : keep,
  ];
  if (c.phase === 'discuss') return [candidate
    ? { id: 'explain', drink: candidate, text: `Try ${DRINK_NAMES[candidate]}: ${candidate === 'gin' ? 'botanical, bitter and crisp' : candidate === 'whiskey' ? 'oak and light' : 'crisp and alcohol-free'}.` } : keep,
    candidate ? keep : { id: 'finish', text: 'That settles it. Let me take your order.' }];
  if (c.phase === 'hesitant') {
    const recall = c.memory?.outcome === 'served' && c.memory.feedback === 'liked' && c.memory.drink === c.proposedDrink;
    return [{ id: recall ? 'recall' : 'clarify', drink: c.proposedDrink,
      text: recall ? 'You liked this drink on your previous visit. Would you try it again?'
        : `About ${DRINK_NAMES[c.proposedDrink]}: ${c.proposedDrink === 'gin' ? 'it is bitter; I would not call it mild' : c.proposedDrink === 'whiskey' ? 'its flavor is oak and light' : 'it is crisp and alcohol-free'}. Does that help?` }, keep];
  }
  return [];
}

export function buildConversationTurn(s, o, choiceId) {
  const c = o.conversation, p = profileForOrder(o);
  const choice = conversationChoices(s, o).find(x => x.id === choiceId);
  if (!choice || c.turns >= 3) throw Error('invalid-dialogue-choice');
  const drink = choice.drink || c.proposedDrink || c.originalDrink;
  const match = matchCustomerPreference(p.id, drink), style = p.conversation.archetype;
  let decisions, fallback;
  if (choice.id === 'ask') { decisions = ['explain_preference']; fallback = decisions[0]; }
  else if (['keep', 'finish'].includes(choice.id)) { decisions = ['keep']; fallback = 'keep'; }
  else if (!s.menu.includes(drink) || !match.allowed) { decisions = ['decline']; fallback = 'decline'; }
  else if (choice.id === 'suggest') {
    const welcomesNovelty=p.conversation.novelty>=2 && p.conversation.explanationNeed<2;
    decisions = welcomesNovelty ? ['accept', 'hesitate', 'decline'] : ['hesitate', 'decline'];
    fallback = welcomesNovelty ? 'accept' : 'hesitate';
  } else {
    const persuasive = match.affinity !== 'disliked' && (p.conversation.familiarityNeed<2 || c.asked || choice.id === 'recall' || c.memory?.feedback === 'liked' && c.memory.drink === drink);
    decisions = persuasive ? (choice.id==='explain' && c.turns<2 ? ['accept','hesitate','decline'] : ['accept', 'decline']) : ['decline'];
    fallback = persuasive ? 'accept' : 'decline';
  }
  const expressions = {
    explain_preference: style === 'curious' ? 'I enjoy discovering a different flavor. What would you recommend?'
      : style === 'cautious' ? 'I need a clear flavor description. I would rather avoid bitterness.'
        : 'I prefer a familiar choice. Please give me a reason that fits my tastes.',
    accept: style === 'curious' ? 'That sounds interesting. Let me try it!'
      : style === 'cautious' ? 'That explanation helps. I am willing to try it.' : 'That fits what I want. I can make a change tonight.',
    hesitate: style === 'cautious' ? 'I am unsure. Can you describe the flavor before I decide?' : 'I prefer my usual choice. What makes this suitable for me?',
    decline: style === 'habitual' ? 'I would rather stay with my original choice. Please leave it there.' : 'That does not suit what I want. My original choice, please.',
    keep: style === 'curious' ? 'Sure, that works for me!' : 'Thank you for respecting my choice.',
  };
  return { choice, drink, decisions, fallback, expressions,
    memory: choice.id === 'recall' ? c.memory : null,
    context: { archetype: style, traits: p.conversation, tone: p.interaction.tone,
      preference: { affinity: match.affinity, clue: p.interaction.publicClue },
      restrictions:p.preferences.hardRestrictions,
      playerText: choice.text, action: choice.id, drink: DRINK_NAMES[drink],
      turns: c.transcript.map(({ action, decision }) => ({ action, decision })),
      decisions, memoryAvailable: choice.id === 'recall' } };
}

export function applyConversationTurn(s, o, turn, reply, emit) {
  const c = o.conversation, decision = reply.responseId;
  c.turns++; c.revision++; c.decision = decision;
  c.asked ||= turn.choice.id === 'ask';
  if (turn.choice.drink) c.proposedDrink = turn.drink;
  c.phase = decision === 'explain_preference' ? 'discuss' : decision === 'hesitate' && c.turns < 3 ? 'hesitant' : 'ready';
  if (decision === 'accept') o.drink = turn.drink;
  if (decision === 'keep') o.drink = c.originalDrink;
  const event = { id: `${o.id}-dialogue-${c.turns}`, playerId: c.owner, action: turn.choice.id,
    playerText: turn.choice.text, decision, drink: turn.drink, text: reply.text,
    eventIds: [...reply.eventIds], at: s.serviceSeconds };
  c.transcript.push(event);
  o.dialogue = { stage: c.phase === 'ready' ? 'request' : 'choice', speaker: 'customer', playerId: c.owner,
    ...reply, changedAt: s.serviceSeconds };
  o.stepChangedAt = s.serviceSeconds;
  emit('conversation_turn', { customerId: o.customerId, orderId: o.id, ...event });
}

// A conservative guard, not a proof of semantic truth. No generated prose becomes a fact.
export function validPresentReaction(text) {
  return typeof text === 'string' && text.trim().length > 0 && text.length <= 180 &&
    !/[\d${}<>\[\]\n\r]/u.test(text) &&
    !/\b(last|previous|yesterday|remember|remembered|ago|served|paid|promis\w*|always|never|discount|free|price|dollars?|refund)\b|上次|昨天|记得|记忆|以前|曾经|免费|折扣|承诺/iu.test(text);
}

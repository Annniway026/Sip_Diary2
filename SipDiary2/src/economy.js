import { requestCustomerReply, flushCustomerReplies, accrueCustomerWait } from './customer-agent.js';
import { createDining, assignSeat, advanceDining, releaseSeat, diningPending } from './dining-state.js';
import { createRelationships, regularForSlot, requestedDrink, legalResponses, recommendationDialogue, recordOffer, recordEncounter } from './relationships.js';
import { profileForOrder } from './customer-profiles.js';
import { PILOT_CUSTOMERS } from './conversation.js';
export const INGREDIENTS = { gin: 2, whiskey: 2, tonic: 1, soda: 1, garnish: 1 };
export const MENU = {
  gin: { name: 'Gin & Tonic', price: 15, tags: 'bitter · crisp', recipe: { gin: 1, tonic: 1, garnish: 1 } },
  whiskey: { name: 'Whiskey Highball', price: 15, tags: 'oak · light', recipe: { whiskey: 1, soda: 1, garnish: 1 } },
  water: { name: 'Sparkling Water', price: 5, tags: 'non-alcoholic · crisp', recipe: { soda: 1 } },
};
export const WATER_SERVICE = Object.freeze({ lowPatience: .5, bonusSeconds: 20, perVisit: 1 });
export const TIMING = { planning: null, shift: 120, overtime: 30 };
const arrivalSlots = [
  [0, 12, 28, 44, 60, 76, 92, 112],
  [0, 8, 24, 39, 56, 72, 90, 112],
  [0, 6, 22, 28, 49, 65, 84, 112],
];
const timingTier = day => day <= 2 ? 0 : day <= 4 ? 1 : 2;
const emptyStock = () => Object.fromEntries(Object.keys(INGREDIENTS).map(k => [k, 0]));
const noOrder = () => ({ id: 'none', recipe: 'No active ticket', status: 'inactive', owner: null });
const freshTimers = () => ({ planningSeconds: 0, serviceSeconds: 0, nextArrival: 0, endShiftRequested: false, posSession: null });
const noop = () => {};

export const dailyArrivalCount = (day, dining = true) => dailyArrivalSchedule(day, dining).length;
export const dailyArrivalSchedule = (day, dining = true) => dining ? [0, 18, 36] : [...arrivalSlots[timingTier(day)]];
export function createWeek({ days = 7, dining = true, dialoguePilot = false } = {}) {
  if (!Number.isInteger(days) || days < 1 || days > 7) throw new Error('Choose 1–7 test days.');
  if(dialoguePilot && !dining)throw new Error('The dialogue pilot requires seated dining.');
  return { dining, dialoguePilot, seats: createDining(), day: 1, totalDays: days, phase: 'planning', cash: 100, stock: emptyStock(), draft: emptyStock(),
    ...freshTimers(), queue: [], menu: dialoguePilot?['gin','whiskey','water']:['gin', 'water'], ready: [], ledger: [], receipts: [], orders: [],
    relationships: createRelationships(),
    serial: 0, order: noOrder(), item: null, items:[], slots:Array(5).fill(null), planningRevision:0, humanEdited:false, confirmations:{}, payments: [], discards: [], handoffs: 0, result: null };
}
export const draftCost = s => Object.entries(s.draft).reduce((n, [k, q]) => n + INGREDIENTS[k] * q, 0);
export const barActive = s => s.phase === 'service' || s.phase === 'overtime';
export const customerWaiting = s => barActive(s) && s.queue.length > 0;
export function patience(s, order) {
  const waited = Math.max(0, s.serviceSeconds - order.admittedAt - (order.waterPatienceBonus || 0) - (order.customerWaitBonus || 0));
  return { seconds: Math.max(0, order.patienceBudget - waited),
    fraction: Math.max(0, 1 - (waited / order.patienceBudget) ** 2) };
}
export function shiftClock(s) {
  const minutes = (1200 + Math.min(240, Math.floor(s.serviceSeconds * 2))) % 1440;
  return [Math.floor(minutes / 60), minutes % 60].map(n => String(n).padStart(2, '0')).join(':');
}
export function totals(s, day) {
  const rows = s.ledger.filter(r => day === undefined || r.day === day);
  const sum = type => rows.filter(r => r.type === type).reduce((n, r) => n + r.amount, 0);
  const sales = sum('sale'), purchases = -sum('purchase'), rent = -sum('rent');
  return { sales, tips: 0, purchases, rent, profit: sales - purchases - rent };
}
export function post(s, type, amount, reference) {
  if (s.ledger.some(r => r.reference === reference)) return false;
  s.cash += amount;
  s.ledger.push({ id: s.ledger.length + 1, day: s.day, type, amount, reference, balance: s.cash });
  return true;
}
function openBar(s) {
  const cost = draftCost(s);
  post(s, 'purchase', -cost, `purchase-${s.day}`);
  for (const k of Object.keys(INGREDIENTS)) s.stock[k] += s.draft[k];
  s.phase = 'service';
}
function settle(s, emit) {
  if(s.posSession){emit('pos_closed',{playerId:s.posSession.playerId,reason:'shift_settled'});s.posSession=null;}
  const today = s.orders.filter(o => o.day === s.day);
  const waste = {};
  for (const o of today) {
    for (const [key, quantity] of Object.entries(o.status === 'lost' ? o.consumed : o.discarded || {})) waste[key] = (waste[key] || 0) + quantity;
  }
  post(s, 'rent', -10, `rent-${s.day}`);
  const receipt = { day: s.day, endShiftRequested:s.endShiftRequested, endedEarly:!!s.endShiftRequested && s.serviceSeconds<TIMING.shift, closedAtSeconds:s.serviceSeconds, ...totals(s, s.day), cash: s.cash, stock: { ...s.stock }, waste,
    lost: today.filter(o => o.status === 'lost').length,
    unserved: today.filter(o => o.status === 'departed').length,
    unadmitted: dailyArrivalCount(s.day, s.dining) - s.nextArrival,
    dirtySeats: s.dining ? s.seats.filter(t=>t.state==='Dirty').length : 0,
    overtimeSeconds: Math.max(0, s.serviceSeconds - TIMING.shift) };
  s.receipts.push(receipt);
  s.phase = s.cash < 0 || s.day === s.totalDays ? 'result' : 'settlement';
  if (s.phase === 'result') s.result = s.cash < 0 ? 'Bankrupt' : s.totalDays < 7 ? `Test completed (${s.totalDays} ${s.totalDays===1?'day':'days'})` : totals(s).profit >= 30 ? 'Successful week' : 'Week completed below target';
  emit('shift_settled', receipt);
}
export function weekAction(s, action, actor = {}, emit = noop) {
  const fail = reason => ({ ok: false, reason });
  if (action.type === 'draft') {
    if (s.phase !== 'planning') return fail('planning_only');
    const { ingredient, quantity } = action;
    if (!Object.hasOwn(INGREDIENTS, ingredient) || !Number.isSafeInteger(quantity) || quantity < 0 || quantity > 999) return fail('invalid_quantity');
    const cost = draftCost(s) + (quantity - s.draft[ingredient]) * INGREDIENTS[ingredient];
    if (cost > s.cash) return fail('unaffordable');
    if(s.draft[ingredient]===quantity)return {ok:true};
    s.draft[ingredient] = quantity; s.ready = [];s.confirmations={};s.planningRevision++;
    if(actor.source==='human')s.humanEdited=true;
  } else if (action.type === 'menu' || action.type === 'pos-menu') {
    if(action.type==='pos-menu') {
      if(!s.dining || s.phase!=='service' || !actor.terminal || s.posSession?.playerId!==actor.playerId || s.posSession?.day!==s.day) return fail('terminal_required');
    } else if (s.phase !== 'planning') return fail('planning_only');
    if (!Array.isArray(action.menu) || !action.menu.includes('water') || action.menu.length < 2 || action.menu.length > 3 || new Set(action.menu).size !== action.menu.length || action.menu.some(k => !Object.hasOwn(MENU, k))) return fail('invalid_menu');
    if(s.menu.join(',')===action.menu.join(','))return {ok:true};
    const previousMenu=[...s.menu];
    s.menu = [...action.menu];
    if(action.type==='pos-menu') {emit('menu_changed',{playerId:actor.playerId,previousMenu,menu:[...s.menu],appliesTo:'new_arrivals'});return {ok:true};}
    s.ready = [];s.confirmations={};s.planningRevision++;
    if(actor.source==='human')s.humanEdited=true;
  } else if (action.type === 'ready') {
    if (s.phase !== 'planning' || ![1, 2].includes(action.playerId)) return fail('invalid_ready');
    if(action.revision!==undefined&&action.revision!==s.planningRevision)return fail('stale_plan');
    if (!s.ready.includes(action.playerId)) s.ready.push(action.playerId);
    s.confirmations[action.playerId]=s.planningRevision;
    if (s.ready.length === 2) openBar(s);
  } else if (action.type === 'recommend') {
    if(s.dialoguePilot) return fail('use_dialogue_choices');
    const o = s.dining ? s.queue.find(o=>o.id===action.orderId && o.prepStep===0) : s.order;
    if (!o) return fail('cannot_recommend');
    if(o.customerReplyPending)return fail('customer_reply_pending');
    if (s.phase !== 'service' || (!s.dining && s.queue[0] !== o) || o.status !== 'open' || o.prepStep !== 0 ||
        o.dialogue?.stage !== 'request' || action.orderId !== o.id) return fail('cannot_recommend');
    if (!Object.hasOwn(MENU, action.drink) || !s.menu.includes(action.drink)) return fail('unavailable_drink');
    if ((o.recommendations || 0) >= profileForOrder(o).ordering.recommendationLimit) return fail('recommendation_limit');
    const responseId = legalResponses(s, o, action.drink)[0];
    requestCustomerReply(s,o,{stage:'recommendation',offeredDrink:action.drink},recommendationDialogue(s,o,action.drink,responseId),(reply,replyEmit)=>{
      o.recommendations = (o.recommendations || 0) + 1;
      recordOffer(s, o, action.drink, responseId, replyEmit);
      o.dialogue = { ...o.dialogue, ...reply, changedAt: s.serviceSeconds };
      o.stepChangedAt = s.serviceSeconds;
      replyEmit('customer_response', { customerId: o.customerId, orderId: o.id, drink: action.drink,
        responseId, text: o.dialogue.text, eventIds: [...o.dialogue.eventIds] });
      if (responseId === 'accept') {
        const choice = MENU[action.drink];
        Object.assign(o, { drink: action.drink, recipe: choice.name, ingredients: { ...choice.recipe }, price: choice.price });
      }
    },emit);
    return { ok: true, responseId };
  } else if (action.type === 'decline') {
    const o = s.dining ? s.queue.find(o=>o.id===action.orderId && o.prepStep===0) : s.order;
    if (!o) return fail('cannot_decline');
    if (s.phase !== 'service' || o.status !== 'open' || o.prepStep !== 0 ||
        (action.orderId !== undefined && action.orderId !== o.id)) return fail('cannot_decline');
    if(s.dining) releaseSeat(s,o,emit);
    o.status = 'declined';
    o.resolvedAt = s.serviceSeconds;
    recordEncounter(s, o, emit);
    s.queue.splice(s.queue.indexOf(o), 1);
  } else if(action.type==='end-shift') {
    if(!s.dining || !barActive(s) || !actor.terminal || s.posSession?.playerId!==actor.playerId || s.posSession?.day!==s.day) return fail('terminal_required');
    for(const o of [...s.queue]) {
      const deadline=o.admittedAt+o.patienceBudget+(o.waterPatienceBonus || 0)+(o.customerWaitBonus || 0);
      depart(s,o,deadline<=s.serviceSeconds?'patience':'early_close',Math.min(deadline,s.serviceSeconds),emit);
    }
    advanceDining(s,emit,true);s.endShiftRequested=true;
    emit('shift_ended',{playerId:actor.playerId,day:s.day,at:s.serviceSeconds,reason:'pos'});
    settle(s,emit);
  } else if (action.type === 'next') {
    if (s.phase !== 'settlement') return fail('settlement_only');
    s.day++; s.phase = 'planning'; s.draft = emptyStock(); s.ready = [];s.confirmations={};s.planningRevision++;s.humanEdited=false;s.slots=Array(5).fill(null);
    Object.assign(s, freshTimers());
    s.order = noOrder(); s.item = null;
  } else return fail('invalid_action');
  return { ok: true };
}

function admit(s, random, emit) {
  const sampled = s.menu[Math.min(s.menu.length - 1, Math.floor(random() * s.menu.length))];
  const regularId = s.dialoguePilot ? PILOT_CUSTOMERS[s.nextArrival % 3] : regularForSlot(s, s.nextArrival, random);
  const drink = requestedDrink(s, regularId, sampled);
  const { name, recipe, price } = MENU[drink];
  const number = ++s.serial;
  const order = { id: `order-${number}`, customerId: regularId || `customer-${number}`, regularId, customerNumber: number, day: s.day, drink, recipe: name, ingredients: { ...recipe },
    price, status: 'open', prepStep: 0, consumed: {}, discarded: {}, attempts: 0, stepChangedAt: s.serviceSeconds, owner: null, itemId: null, admittedAt: s.serviceSeconds,
    patienceBudget: s.dining ? 110 : [60, 50, 45][timingTier(s.day)] };
  s.nextArrival++;
  s.orders.push(order);
  s.queue.push(order);
  if(s.dining) assignSeat(s,order,random,emit);
  emit('customer_arrived', { day: s.day, customerId: order.customerId, customerNumber: number, orderId: order.id, drink, recipe: name,
    regularId,
    admittedAt: order.admittedAt, patienceBudget: order.patienceBudget });
}

function depart(s, order, reason, at, emit) {
  const confirmed = order.prepStep > 0;
  order.status = confirmed ? 'lost' : 'departed';
  order.owner = null;
  order.resolvedAt = at;
  order.departureReason = reason;
  const cup = s.items.find(c=>c.id===order.itemId);
  if (cup) { s.slots=s.slots.map(id=>id===cup.id?null:id); cup.holder='discarded'; }
  if(s.dining) releaseSeat(s, order, emit);
  s.queue.splice(s.queue.indexOf(order), 1);
  recordEncounter(s, order, emit);
  emit('customer_departed', { day: s.day, customerId: order.customerId, customerNumber: order.customerNumber, orderId: order.id, reason, confirmed,
    waitSeconds: at - order.admittedAt, waste: { ...order.consumed } });
}

// Fixed resolution order: deadlines and closing, player inputs, then overtime settlement.
export function advanceWeek(s, dt, random = Math.random, emit = noop) {
  accrueCustomerWait(s,dt);
  const rounded = seconds => Math.round(seconds * 1e9) / 1e9;
  if (s.phase === 'planning') {
    return;
  } else if (barActive(s)) {
    s.serviceSeconds = Math.min(TIMING.shift + TIMING.overtime, rounded(s.serviceSeconds + dt));
  } else return;

  if(s.dining) advanceDining(s, emit, s.serviceSeconds>=TIMING.shift+TIMING.overtime);
  if (s.phase === 'service' && s.serviceSeconds >= TIMING.shift) {
    for (const order of [...s.queue]) {
      const deadline = rounded(order.admittedAt + order.patienceBudget + (order.waterPatienceBonus || 0) + (order.customerWaitBonus || 0));
      if (deadline <= TIMING.shift) depart(s, order, 'patience', deadline, emit);
      else if (order.prepStep === 0) depart(s, order, 'closing', TIMING.shift, emit);
    }
    s.phase = 'overtime';
    emit('shift_closed', { day: s.day, overtime: s.queue.length > 0,
      unadmitted: dailyArrivalCount(s.day, s.dining) - s.nextArrival });
    if (!s.queue.length && !s.dining) s.serviceSeconds = TIMING.shift;
  }
  for (const order of [...s.queue]) {
    const personalDeadline = rounded(order.admittedAt + order.patienceBudget + (order.waterPatienceBonus || 0) + (order.customerWaitBonus || 0));
    const deadline = Math.min(personalDeadline, TIMING.shift + TIMING.overtime);
    if (s.serviceSeconds >= deadline) {
      depart(s, order, personalDeadline === deadline ? 'patience' : 'overtime', deadline, emit);
      if (s.phase === 'overtime' && !s.queue.length && !s.dining) s.serviceSeconds = deadline;
    }
  }
  if (s.phase === 'service') {
    const tier = timingTier(s.day);
    const capacity = s.dining ? 3 : tier === 0 ? 2 : 3;
    const slots = dailyArrivalSchedule(s.day, s.dining);
    while (s.queue.length < capacity && slots[s.nextArrival] <= s.serviceSeconds) admit(s, random, emit);
    if (s.queue.length && s.order !== s.queue[0]) {
      s.order = s.queue[0];
      s.item = s.items.find(c=>c.id===s.order.itemId) || null;
    }
  }
  flushCustomerReplies(s,0,emit);
}

export function finishWeekTick(s, emit = noop) {
  if (s.phase === 'overtime' && !s.queue.length && (!s.dining || !diningPending(s) || s.serviceSeconds >= TIMING.shift + TIMING.overtime)) settle(s, emit);
}

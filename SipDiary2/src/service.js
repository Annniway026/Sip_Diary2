import { resolveDining } from './dining.js';
import { resolvePreparation } from './preparation.js';
import { post } from './economy.js';
// Single local authority: validate and commit synchronously, with no await between
// stock check and deduction, or between delivery validation and payment.
export const TRAY = { id: 'tray', label: 'TRAY', x: 480, y: 320 };
export const RECIPE = { gin: 1, tonic: 1 };
export function createService() {
  return { stock: { gin: 1, tonic: 1 }, cash: 0,
    order: { id: 'order-1', recipe: 'Gin & Tonic', status: 'open', owner: null, itemId: null, price: 12 },
    item: null, payments: [], handoffs: 0 };
}

export function resolveService(world, intents, emit) {
  if (world.service.dining) return resolveDining(world,intents,emit);
  if (world.service.phase) return resolvePreparation(world, intents, emit);
  const s = world.service, order = s.order;
  if (s.phase && s.phase !== 'service') return;
  const recipe = order.ingredients || RECIPE;
  const stations = [{ id: 'mix', x: 280, y: 185 }, { id: 'serve', x: 680, y: 185 }, TRAY];
  // Freeze eligibility at the start of this frame: an item cannot be passed,
  // picked up, and delivered by another input in the same frame.
  const startHolder = s.item?.holder;
  const startStatus = order.status;
  const acted = new Set();
  for (const intent of [...intents].sort((a, b) => a.playerId - b.playerId)) {
    const p = world.players.find(p => p.id === intent.playerId);
    const reject = reason => emit('interaction_missed', { playerId: intent.playerId, action: intent.action, reason, orderId: order.id });
    if (!p || !['interact', 'pass'].includes(intent.action)) { reject('invalid_action'); continue; }
    if (acted.has(p.id)) { reject('one_action_per_frame'); continue; }
    acted.add(p.id);
    const held = s.item?.holder === p.id;
    let action;
    if (intent.action === 'pass') {
      const other = world.players.find(q => q.id !== p.id);
      if (!held || startHolder !== p.id) { reject('not_holder'); continue; }
      if (Math.hypot(other.x - p.x, other.y - p.y) > 96) { reject('partner_out_of_range'); continue; }
      s.item.holder = other.id; order.owner = other.id; s.handoffs++; action = 'passed';
    } else {
      const station = stations.find(t => Math.hypot(t.x - p.x, t.y - p.y) <= 96);
      if (!station) { reject('out_of_range'); continue; }
      if (station.id === 'mix') {
        if (order.status !== 'open' || startStatus !== 'open') { reject('order_unavailable'); continue; }
        if (!Object.entries(recipe).every(([key, amount]) => s.stock[key] >= amount)) { reject('insufficient_stock'); continue; }
        for (const [key, amount] of Object.entries(recipe)) s.stock[key] -= amount;
        s.item = { id: s.phase ? `drink-${s.serial}` : 'drink-1', orderId: order.id, holder: p.id, preparedBy: p.id, deliveredBy: null };
        order.status = 'prepared'; order.owner = p.id; order.itemId = s.item.id; action = 'prepared';
      } else if (station.id === 'tray') {
        if (!s.item || order.status !== 'prepared') { reject('tray_empty'); continue; }
        if (held && startHolder === p.id) { s.item.holder = 'tray'; order.owner = null; action = 'placed'; }
        else if (s.item.holder === 'tray' && startHolder === 'tray') {
          s.item.holder = p.id; order.owner = p.id;
          if (s.item.preparedBy !== p.id) s.handoffs++;
          action = 'picked_up';
        } else { reject('item_unavailable'); continue; }
      } else {
        if (order.status !== 'prepared' || !held || startHolder !== p.id) { reject('not_deliverable'); continue; }
        if (s.item.orderId !== order.id || s.item.id !== order.itemId) { reject('wrong_customer'); continue; }
        // Terminal status and unique payment commit together. Further actions reject.
        order.status = 'paid'; order.owner = null; s.item.holder = 'customer'; s.item.deliveredBy = p.id;
        if (s.phase) post(s, 'sale', order.price, order.id);
        else s.cash += order.price; s.payments.push({ orderId: order.id, itemId: s.item.id, amount: order.price, playerId: p.id });
        action = 'delivered';
      }
    }
    p.count++;
    emit('interaction', { playerId: p.id, action, orderId: order.id, itemId: s.item?.id,
      holder: s.item?.holder, owner: order.owner, stock: { ...s.stock }, cash: s.cash, status: order.status });
  }
}

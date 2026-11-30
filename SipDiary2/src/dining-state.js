import { DINING_SEATS, customerRoute, routePosition } from './map.js';
export const DINING_TIMING = Object.freeze({ walk: 3, drinking: 10 });
export const createDining = () => DINING_SEATS.map(t=>({ id:t.id, kind:t.kind, state:'Empty', customerId:null, orderId:null, cupId:null, dirtyCupIds:[] }));
export const counterOrder = s => s.queue.find(o=>o.prepStep===0) || null;
export const diningPending = s => s.seats.some(t=>!['Empty','Clean'].includes(t.state));
export function assignSeat(s, o, random = Math.random, emit = ()=>{}) {
  if(o.seatId) return s.seats.some(t=>t.id===o.seatId && t.orderId===o.id && t.customerId===o.customerId && t.state==='Occupied');
  const available=s.seats.filter(t=>['Empty','Clean'].includes(t.state));
  const bar=available.filter(t=>DINING_SEATS.find(a=>a.id===t.id).kind==='bar');
  const free=bar.length?bar:available;
  if (!free.length) return false;
  const t=free[0];
  Object.assign(t, {state:'Occupied', customerId:o.customerId, orderId:o.id, cupId:null});
  o.seatId=t.id; o.seatKind=DINING_SEATS.find(a=>a.id===t.id).kind;
  o.customerRoute=customerRoute(DINING_SEATS.find(a=>a.id===t.id)); o.walkStartedAt=s.serviceSeconds; o.seatedAt=s.serviceSeconds+DINING_TIMING.walk;
  emit('customer_seat_chosen', {orderId:o.id, customerId:o.customerId, customerNumber:o.customerNumber, seatId:t.id, seatKind:o.seatKind, seatedAt:o.seatedAt});
  return true;
}
export function releaseSeat(s, o, emit = ()=>{}) {
  const t=s.seats.find(t=>t.orderId===o.id);
  if(t?.state==='Occupied') {
    if(o.courtesyCupIds?.length) {
      t.state='Dirty';t.dirtyCupIds=[...o.courtesyCupIds];
      for(const id of t.dirtyCupIds){const c=s.items.find(c=>c.id===id);c.holder=t.id;c.dirty=true;}
    } else Object.assign(t,{state:'Clean',customerId:null,orderId:null,cupId:null,dirtyCupIds:[]});
    emit(t.state==='Dirty'?'seat_dirty':'seat_released',{seatId:t.id,orderId:o.id,reason:'unserved_departure'});
  }
}
export function advanceDining(s, emit = ()=>{}, forceDeparture = false) {
  if(s.phase==='service') for(const o of s.queue.filter(o=>o.prepStep===0 && !o.seatId)) assignSeat(s,o,undefined,emit);
  for(const o of s.queue.filter(o=>o.seatId)) o.customerPosition=routePosition(o.customerRoute,(s.serviceSeconds-o.walkStartedAt)/DINING_TIMING.walk);
  for(const t of s.seats) {
    const o=s.orders.find(o=>o.id===t.orderId);
    if(t.state==='Eating' && (s.serviceSeconds>=o.finishedDrinkingAt || forceDeparture)) {
      t.dirtyCupIds=[t.cupId,...(o.courtesyCupIds || [])];
      for(const id of t.dirtyCupIds){const c=s.items.find(c=>c.id===id);c.holder=t.id;c.dirty=true;}
      t.state='Dirty'; o.leftSeatAt=Math.min(s.serviceSeconds,o.finishedDrinkingAt);
      emit('customer_finished_drink',{orderId:o.id,customerId:o.customerId,seatId:t.id,itemId:t.cupId,itemIds:[...t.dirtyCupIds],at:o.leftSeatAt});
    }
  }
}

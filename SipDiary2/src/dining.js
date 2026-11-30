import {openPOS} from './pos.js';
import { nearbyArea, nearbySlot, nearbySeat, nearbyPOS } from './map.js';
import { barActive, patience, WATER_SERVICE } from './economy.js';
import { counterOrder } from './dining-state.js';
import { resolvePreparation } from './preparation.js';

// Select each intent from the same frame snapshot. Preparation still owns stock,
// cup progress and payment validation; different orders can now be worked in parallel.
export function resolveDining(world, intents, emit) {
  const s=world.service;
  if(!barActive(s)) return;
  const snapshot=s.items.map(c=>({...c}));
  const groups=new Map(), acted=new Set();
  for(const intent of [...intents].sort((a,b)=>a.playerId-b.playerId)) {
    const p=world.players.find(p=>p.id===intent.playerId);
    const miss=reason=>emit('interaction_missed',{playerId:intent.playerId,action:intent.action,reason});
    if(!p || acted.has(p.id)) { miss('one_action_per_frame'); continue; }
    acted.add(p.id);
    if(s.posSession?.playerId===p.id){miss('pos_panel_open');continue;}
    if(intent.action==='interact' && nearbyPOS(p)) {const result=openPOS(world,p.id,emit);if(!result.ok)miss(result.reason);else p.count++;continue;}
    const held=snapshot.find(c=>c.holder===p.id), area=nearbyArea(p), seat=nearbySeat(p);
    if(!held && s.items.some(c=>c.holder===p.id)){miss('cup_transferred_this_frame');continue;}
    if(intent.action==='interact' && held?.dirty && area?.id==='sink') {
      const cup=s.items.find(c=>c.id===held.id), table=s.seats.find(t=>(t.dirtyCupIds || [t.cupId]).includes(cup.id));
      cup.holder='washed'; cup.dirty=false; cup.cleanedAt=s.serviceSeconds;
      const pending=(table.dirtyCupIds || [table.cupId]).some(id=>s.items.find(c=>c.id===id)?.holder!=='washed');
      if(!pending) Object.assign(table,{state:'Clean',customerId:null,orderId:null,cupId:null,dirtyCupIds:[]}); p.count++;
      emit('interaction',{playerId:p.id,action:'washed',itemId:cup.id,seatId:table.id}); continue;
    }
    // Filling an untouched order glass detaches it; its original ticket remains due.
    if(intent.action==='interact' && area?.id==='tap' && held && !held.dirty) {
      const cup=s.items.find(c=>c.id===held.id);
      if(cup.recipe || cup.prepStep!==2) {miss('empty_glass_required');continue;}
      const original=s.orders.find(o=>o.id===cup.orderId);
      if(original){original.itemId=null;original.prepStep=1;original.owner=null;original.stepChangedAt=s.serviceSeconds;}
      Object.assign(cup,{kind:'courtesy',orderId:null,customerId:null,customerNumber:null,recipe:'tap-water'});p.count++;
      emit('interaction',{playerId:p.id,action:'water_filled',itemId:cup.id});continue;
    }
    if(held?.kind==='courtesy' && !held.dirty) {
      const cup=s.items.find(c=>c.id===held.id);
      if(intent.action==='pass') {
        const other=world.players.find(q=>q.id!==p.id);
        if(Math.hypot(p.x-other.x,p.y-other.y)>96){miss('partner_out_of_range');continue;}
        if(s.items.some(c=>c.holder===other.id)){miss('partner_hands_full');continue;}
        cup.holder=other.id;s.handoffs++;p.count++;emit('interaction',{playerId:p.id,action:'passed',itemId:cup.id});continue;
      }
      if(intent.action==='interact' && area?.id==='sink') {
        cup.holder='discarded';p.count++;emit('interaction',{playerId:p.id,action:'water_discarded',itemId:cup.id});continue;
      }
      if(intent.action!=='interact' || !seat || cup.recipe!=='tap-water'){miss('fill_at_water_tap');continue;}
      const table=s.seats.find(t=>t.id===seat.id),o=s.queue.find(o=>o.id===table.orderId && o.customerId===table.customerId);
      if(table.state!=='Occupied' || !o || s.serviceSeconds<o.seatedAt){miss('customer_unavailable');continue;}
      const remaining=patience(s,o);
      if(remaining.seconds<=0){miss('customer_expired');continue;}
      if((o.watersServed || 0)>=WATER_SERVICE.perVisit){miss('water_already_served');continue;}
      if(remaining.fraction>WATER_SERVICE.lowPatience){miss('patience_not_low');continue;}
      o.waterPatienceBonus=(o.waterPatienceBonus || 0)+WATER_SERVICE.bonusSeconds;o.watersServed=(o.watersServed || 0)+1;
      (o.courtesyCupIds ||= []).push(cup.id);
      Object.assign(cup,{holder:'guest-water',deliveredTo:o.customerId,servedOrderId:o.id,seatId:seat.id});p.count++;
      emit('interaction',{playerId:p.id,action:'water_served',itemId:cup.id,orderId:o.id,customerId:o.customerId,seatId:seat.id,patienceAdded:WATER_SERVICE.bonusSeconds,patienceSeconds:patience(s,o).seconds});continue;
    }
    if(!held && area?.id==='glass' && (intent.action==='pickup' || (intent.action==='interact' && !s.queue.some(o=>o.prepStep===1 && !s.items.some(c=>c.id===o.itemId && !['discarded','washed','customer'].includes(c.holder)))))) {
      const id=`water-glass-${s.day}-${s.items.length+1}`;
      s.items.push({id,kind:'courtesy',holder:p.id,recipe:null,prepStep:2,consumed:{},invalid:false});p.count++;
      emit('interaction',{playerId:p.id,action:'water_glass_taken',itemId:id});continue;
    }
    if(held?.dirty) { miss('wash_at_sink'); continue; }
    if(['interact','choose'].includes(intent.action) && !held && seat?.id) {
      const t=s.seats.find(t=>t.id===seat.id);
      if(t.state==='Occupied') {
        const o=s.queue.find(o=>o.id===t.orderId && o.prepStep===0);
        if(o) {if(!groups.has(o.id))groups.set(o.id,{order:o,intents:[]});groups.get(o.id).intents.push(intent);continue;}
      }
      if(intent.action==='choose'){miss('no_dialogue_choices');continue;}
      const dirtyCup=s.items.find(c=>(t.dirtyCupIds || [t.cupId]).includes(c.id) && c.holder===t.id);
      if(t.state!=='Dirty' || !dirtyCup) { miss('no_dirty_cup'); continue; }
      const cup=dirtyCup;
      cup.holder=p.id; p.count++;
      emit('interaction',{playerId:p.id,action:'dirty_cup_collected',seatId:t.id,itemId:cup.id}); continue;
    }
    let order;
    if(held) order=s.orders.find(o=>o.id===held.orderId);
    else if(area?.id==='counter') order=null;
    else if(area?.id==='work') {
      const slot=nearbySlot(p), cup=snapshot.find(c=>c.holder===slot?.id);
      order=cup && s.orders.find(o=>o.id===cup.orderId);
    } else if(area?.id==='glass') {
      order=s.queue.find(o=>o.prepStep===1 && !s.items.some(c=>c.id===o.itemId && !['discarded','washed','customer'].includes(c.holder)));
    }
    if(!order) { miss('no_order_here'); continue; }
    if(!groups.has(order.id)) groups.set(order.id,{order,intents:[]});
    groups.get(order.id).intents.push(intent);
  }
  for(const {order,intents:group} of groups.values()) {
    s.order=order; s.item=s.items.find(c=>c.id===order.itemId) || null;
    resolvePreparation(world,group,emit);
  }
  s.order=s.queue.find(o=>o.prepStep>0) || counterOrder(s) || {id:'none',recipe:'No active ticket',status:'inactive',owner:null};
  s.item=s.items.find(c=>c.id===s.order.itemId) || null;
}

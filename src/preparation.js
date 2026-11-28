import { requestCustomerReply } from './customer-agent.js';
import { assignSeat } from './dining-state.js';
import { barActive, post, MENU } from './economy.js';
import { nearbyArea, nearbySlot, nearbySeat } from './map.js';
import { requestDialogue, observeRequest, recordOffer, recordEncounter } from './relationships.js';
import { isPilot, startConversation, conversationChoices, buildConversationTurn, applyConversationTurn } from './conversation.js';
import { profileForOrder } from './customer-profiles.js';
export { BAR_STATIONS } from './map.js';
export const PREPARATION = [
  ['counter', 'Receive order', 'received'], ['glass', 'Retrieve glass', 'glass'],
  ['ice', 'Add ice', 'iced'], ['materials', 'Collect / measure ingredients', 'measured'],
  ['work', 'Shake', 'shaken'], ['work', 'Pour into glass', 'poured'],
  ['work', 'Add garnish', 'garnished'], ['counter', 'Serve drink', 'served'],
];
export const preparationIndex = s => s.item && !['discarded','customer'].includes(s.item.holder) ? s.item.prepStep ?? s.order.prepStep ?? 0 : s.order.prepStep ?? 0;
export function orderPrompt(o) {
  if(o.dialogue?.stage==='choice')return 'Choose a reply';
  return !o.dialogue ? 'Greet customer' : o.dialogue.stage === 'greeting' ? 'Listen to customer' : 'Confirm order';
}
export const requestKnown = o => ['request','confirmed'].includes(o.dialogue?.stage);
export function nextPreparation(s) {
  if (preparationIndex(s) === 0) return ['counter', orderPrompt(s.order), 'received'];
  return PREPARATION[preparationIndex(s)] || null;
}
export function resolvePreparation(world, intents, emit) {
  const s = world.service, o = s.order;
  if (!barActive(s)) return;
  const startHolder = s.item?.holder, startStep = preparationIndex(s), startDialogue = o.dialogue?.stage, acted = new Set();
  for (const intent of [...intents].sort((a,b)=>a.playerId-b.playerId)) {
    const p = world.players.find(p=>p.id===intent.playerId);
    const reject = reason => emit('interaction_missed',{playerId:intent.playerId,action:intent.action,reason,orderId:o.id});
    if (!p || !['interact','pass','pickup','choose'].includes(intent.action)) { reject('invalid_action'); continue; }
    if (acted.has(p.id)) { reject('one_action_per_frame'); continue; } acted.add(p.id);
    if (!['open','preparing','prepared'].includes(o.status)) { reject('order_unavailable'); continue; }
    if(intent.action==='choose' && (!isPilot(s,o) || o.prepStep!==0 || s.items.some(c=>c.holder===p.id))){reject('no_dialogue_choices');continue;}
    const held = s.item?.holder === p.id && startHolder === p.id;
    let action;
    if (intent.action === 'pass') {
      const other = world.players.find(q=>q.id!==p.id);
      if (!held) { reject('not_holder'); continue; }
      if (Math.hypot(other.x-p.x,other.y-p.y)>96) { reject('partner_out_of_range'); continue; }
      if(s.dining && s.items.some(c=>c.holder===other.id)) {reject('partner_hands_full');continue;}
      s.item.holder=other.id; o.owner=other.id; s.handoffs++; action='passed';
    } else {
      const station = s.dining && (startStep===0 || (startStep===7 && held)) ? nearbySeat(p) || nearbyArea(p,!s.dining) : nearbyArea(p,!s.dining);
      if (!station) { reject('out_of_range'); continue; }
      if (station.id==='work' && intent.action==='pickup') {
        if(preparationIndex(s)!==startStep){reject('step_already_completed');continue;}
        const slot=nearbySlot(p), index=Number(slot?.id.split('-')[1])-1;
        if(!slot){reject('out_of_range');continue;}
        if(held) {
          if(s.slots[index]){reject('slot_occupied');continue;}
          s.slots[index]=s.item.id;s.item.holder=slot.id;o.owner=null;action='placed';
        } else if(s.slots[index]===s.item?.id && startHolder===slot.id && s.item.holder===slot.id) {
          s.slots[index]=null;s.item.holder=p.id;o.owner=p.id;
          if(s.item.preparedBy!==p.id)s.handoffs++;action='picked_up';
        } else {reject('slot_empty');continue;}
      } else if(intent.action==='pickup') {reject('workbench_only');continue;}
      else if (station.id==='sink') {
        if (!held) { reject('not_holder'); continue; }
        const waste = { ...s.item.consumed };
        for (const [k,n] of Object.entries(waste)) o.discarded[k]=(o.discarded[k]||0)+n;
        s.discards.push({day:s.day,orderId:o.id,itemId:s.item.id,playerId:p.id,waste,at:s.serviceSeconds});
        s.item.holder='discarded'; o.owner=null; o.prepStep=1; o.status='preparing';
        o.stepChangedAt=s.serviceSeconds; action='discarded';
      } else {
        const index=preparationIndex(s), step=PREPARATION[index];
        if (index!==startStep) { reject('step_already_completed'); continue; }
        if (!step || ((index===0 || index===7) && s.dining ? station.id!==o.seatId : step[0]!==station.id)) { reject('wrong_station'); continue; }
        if (index===0) {
          if(o.customerReplyPending){reject('customer_reply_pending');continue;}
          if(s.dining) s.conversationOrderId=o.id;
          if(s.dining && s.serviceSeconds < o.seatedAt) { reject('customer_walking'); continue; }
          if (o.dialogue?.stage !== startDialogue) { reject('dialogue_already_advanced'); continue; }
          if(isPilot(s,o)) {
            if(intent.action==='choose' && intent.orderId!==o.id){reject('stale_dialogue_choice');continue;}
            if(!o.conversation) {
              if(intent.action==='choose'){reject('greet_first');continue;}
              if(s.queue.some(other=>other!==o && other.conversation?.owner===p.id && other.conversation.phase!=='ready')){reject('finish_current_conversation');continue;}
              startConversation(s,o,p.id);observeRequest(s,o,emit);o.stepChangedAt=s.serviceSeconds;p.count++;
              emit('conversation_started',{orderId:o.id,customerId:o.customerId,playerId:p.id});continue;
            }
            if(o.conversation.owner!==p.id){reject('conversation_owned_by_partner');continue;}
            if(o.conversation.phase!=='ready') {
              if(intent.action!=='choose'){reject('choose_dialogue_option');continue;}
              if(intent.revision!==o.conversation.revision){reject('stale_dialogue_choice');continue;}
              const choice=conversationChoices(s,o)[intent.choice-1];
              if(!choice){reject('invalid_dialogue_choice');continue;}
              const turn=buildConversationTurn(s,o,choice.id);
              const fallback={text:turn.expressions[turn.fallback],responseId:turn.fallback,eventIds:turn.memory?[turn.memory.id]:[]};
              requestCustomerReply(s,o,{stage:'conversation',turn},fallback,(reply,replyEmit)=>{
                applyConversationTurn(s,o,turn,reply,replyEmit);
                const selected=MENU[o.drink];Object.assign(o,{recipe:selected.name,ingredients:{...selected.recipe},price:selected.price});
                if(turn.choice.drink)recordOffer(s,o,turn.drink,reply.responseId,replyEmit);
              },emit);
              p.count++;continue;
            }
            if(intent.action==='choose'){reject('dialogue_complete');continue;}
          } else if(intent.action==='choose'){reject('no_dialogue_choices');continue;}
          if (!o.dialogue || o.dialogue.stage === 'greeting') {
            const greeting = !o.dialogue;
            const commit=(reply,replyEmit)=>{
              o.dialogue = { stage:greeting?'greeting':'request', playerId:p.id, speaker:greeting?'bartender':'customer', ...reply, changedAt:s.serviceSeconds };
              if (!greeting) {
                observeRequest(s, o, replyEmit);
                recordOffer(s, o, o.drink, 'accept', replyEmit);
              }
              o.stepChangedAt=s.serviceSeconds;
              p.count++;
              replyEmit('interaction',{playerId:p.id,action:greeting?'greeted':'customer_replied',orderId:o.id,customerId:o.customerId,customerNumber:o.customerNumber,speaker:o.dialogue.speaker,text:o.dialogue.text,responseId:o.dialogue.responseId,eventIds:o.dialogue.eventIds});
            };
            if(greeting)commit({text:o.customerNumber % 2 ? 'Good evening, what can I get for you tonight?' : 'What do you feel like drinking tonight?'},emit);
            else requestCustomerReply(s,o,{stage:'arrival'},requestDialogue(s,o),commit,emit);
            continue;
          }
          if(s.dining && !o.seatId && !assignSeat(s,o,world.random,emit)) { reject('no_clean_seat'); continue; }
          o.dialogue = {...o.dialogue,stage:'confirmed',changedAt:s.serviceSeconds};
        }
        const slot=nearbySlot(p);
        const onTable=station.id==='work' && slot && startHolder===slot.id && s.item?.holder===slot.id && s.slots[Number(slot.id.split('-')[1])-1]===s.item.id;
        if(index>=4&&index<=6&&!onTable){reject('place_on_workbench');continue;}
        if (index>=2 && !(index>=4&&index<=6) && !held) { reject('not_holder'); continue; }
        if (index===7) {
          if ((!s.dining && s.queue[0] !== o) || s.item.orderId !== o.id || s.item.id !== o.itemId ||
              !o.customerId || s.item.customerId !== o.customerId) { reject('wrong_customer'); continue; }
          if(s.dining && !s.seats.some(t=>t.id===o.seatId && t.orderId===o.id && t.customerId===o.customerId && t.state==='Occupied')) { reject('wrong_customer'); continue; }
          if(s.dining && s.serviceSeconds < o.seatedAt) { reject('customer_walking'); continue; }
          if (s.item.invalid || s.item.recipe !== o.drink) { reject('wrong_drink'); continue; }
        }
        const recipe = index===3 ? (intent.recipe || o.drink) : s.item?.recipe;
        if (index===3 && !Object.hasOwn(MENU,recipe)) { reject('invalid_recipe'); continue; }
        const ingredients = MENU[recipe]?.recipe || o.ingredients;
        const required = index===3 ? Object.fromEntries(Object.entries(ingredients).filter(([k])=>k!=='garnish'))
          : index===6 ? { garnish:ingredients.garnish || 0 } : {};
        if (!Object.entries(required).every(([k,n])=>(s.stock[k]||0)>=n)) { reject('insufficient_stock'); continue; }
        for (const [k,n] of Object.entries(required)) if(n) {
          s.stock[k]-=n; o.consumed[k]=(o.consumed[k]||0)+n;
          s.item.consumed[k]=(s.item.consumed[k]||0)+n;
        }
        if (index===3) { s.item.recipe=recipe; s.item.invalid=!s.dining && recipe!==o.drink; }
        if(index===1 && s.dining && s.items.some(c=>c.holder===p.id)) { reject('hands_full'); continue; }
        if (index===0) o.confirmedAt = s.serviceSeconds;
        if (index===1) {
          o.attempts=(o.attempts||0)+1;
          s.item={id:o.id.replace('order-', 'drink-')+(o.attempts>1?`-r${o.attempts}`:''),orderId:o.id,customerId:o.customerId,customerNumber:o.customerNumber,holder:p.id,preparedBy:p.id,deliveredBy:null,consumed:{},invalid:false,prepStep:2};
          s.items.push(s.item);
          o.itemId=s.item.id; o.owner=p.id; o.status='preparing';
        }
        o.prepStep=index+1; o.stepChangedAt=s.serviceSeconds; action=step[2];
        if(s.item)s.item.prepStep=index+1;
        if(index===6) o.status='prepared';
        if(index===7) {
          o.status='paid'; o.owner=null; s.item.holder='customer'; s.item.deliveredBy=p.id; s.item.deliveredTo=o.customerId;
          o.resolvedAt = s.serviceSeconds;
          s.queue.splice(s.queue.indexOf(o),1);
          if(s.dining) {
            const seat=s.seats.find(t=>t.id===o.seatId);
            Object.assign(seat,{state:'Eating',cupId:s.item.id});
            o.finishedDrinkingAt=s.serviceSeconds+10;
          }
          post(s,'sale',o.price,o.id);
          s.payments.push({orderId:o.id,...(s.dining?{seatId:o.seatId}:{}),customerId:o.customerId,customerNumber:o.customerNumber,recipe:s.item.recipe,itemId:s.item.id,amount:o.price,playerId:p.id,
            waitSeconds:o.resolvedAt-o.admittedAt,overtime:s.phase==='overtime'}); action='delivered';
          if(o.conversation) {
            const affinity=profileForOrder(o).preferences.drinkAffinity[o.drink];
            o.feedback=affinity==='preferred'?'liked':affinity==='disliked'?'disliked':'neutral';
            emit('customer_feedback',{customerId:o.customerId,orderId:o.id,drink:o.drink,feedback:o.feedback,
              text:o.feedback==='liked'?'This suits my taste. Thank you!':o.feedback==='disliked'?'I was willing to try it, but the flavor is not for me.':'Thank you. This is fine.'});
          }
          recordEncounter(s, o, emit);
        }
      }
    }
    p.count++;
    emit('interaction',{playerId:p.id,action,orderId:o.id,customerId:o.customerId,customerNumber:o.customerNumber,itemId:s.item?.id,holder:s.item?.holder,
      owner:o.owner,stock:{...s.stock},cash:s.cash,status:o.status,prepStep:preparationIndex(s),
      recipe:s.item?.recipe,invalid:!!s.item?.invalid,attempt:o.attempts,
      slots:[...s.slots],...(s.dining?{seatId:o.seatId}:{}),
      waitSeconds:s.serviceSeconds-o.admittedAt,overtime:s.phase==='overtime'});
  }
}

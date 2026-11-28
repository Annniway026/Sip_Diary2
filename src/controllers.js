import {navigationWaypoint} from './navigation.js';
import { BAR_STATIONS, PREPARATION } from './preparation.js';
import { nearbyArea, nearbySlot, WORK_SLOTS, DINING_SEATS, nearbySeat } from './map.js';
import { neutral, keyboardInput, gamepadInput, WORLD } from './core.js';
import { barActive, INGREDIENTS, draftCost, dailyArrivalCount, patience, WATER_SERVICE } from './economy.js';

export const PLAYER_AGENT = 'local-service-agent-v9';
export const TEAM_POINTS = {
  prepare: { x: 280, y: 645 },
  stage: { x: WORK_SLOTS[2].x, y: WORK_SLOTS[2].y },
  collect: { x: WORK_SLOTS[3].x, y: WORK_SLOTS[3].y },
};
export function teamRoles(preparerId = 1) {
  if (![1, 2].includes(preparerId)) throw new Error('Choose P1 or P2 to prepare drinks.');
  return { preparerId, serverId: 3 - preparerId };
}
export function canSwapTasks(service) {
  return service.phase === 'planning' || service.phase === 'settlement' ||
    (service.phase === 'service' && !service.queue.length);
}
export function validateControllers(modes) {
  if (!Array.isArray(modes) || modes.length !== 2 ||
      !['keyboard', 'agent'].includes(modes[0]) || !['keyboard', 'agent', 'gamepad'].includes(modes[1])) {
    throw new Error('Choose a valid controller for each player.');
  }
  return [...modes];
}

// Explicit public observation. The policy receives no mutable world reference,
// future schedule, private customer preference, or shortcut to the state engine.
export function playerObservation(world, playerId, teammateInput = neutral(), teammateIsHuman = false) {
  const s = world.service;
  if(s.dining) return diningObservation(world,playerId,teammateInput,teammateIsHuman);
  return {
    playerId, players: world.players.map(({ id, x, y, held, passHeld, pickupHeld }) => ({ id, x, y, held, passHeld, pickupHeld })),
    slots:[...s.slots], prepStep: s.item && !['discarded','customer'].includes(s.item.holder) ? s.item.prepStep ?? s.order.prepStep : s.order.prepStep, phase: s.phase, stock: { ...s.stock }, team: { ...teamRoles(world.team?.preparerId) },
    order: { id: s.order.id, status: s.order.status, ingredients: { ...s.order.ingredients }, dialogueStage:s.order.dialogue?.stage },
    stepAge: Math.max(0, s.serviceSeconds - (s.order.stepChangedAt ?? s.serviceSeconds)),
    item: s.item ? { holder: s.item.holder, preparedBy: s.item.preparedBy, invalid: s.item.invalid } : null,
    teammateInput: { interact: !!teammateInput.interact }, teammateIsHuman,
  };
}

function diningObservation(world, playerId, teammateInput, teammateIsHuman) {
  const s=world.service, own=s.items.find(c=>c.holder===playerId);
  const otherHeld=c=>typeof c?.holder==='number' && c.holder!==playerId;
  const pending=s.queue.filter(o=>o.prepStep>0 && !otherHeld(s.items.find(c=>c.id===o.itemId)));
  const o=(own && s.orders.find(o=>o.id===own.orderId)) || pending[0] || s.queue.find(o=>o.prepStep===0) || s.order;
  const item=s.items.find(c=>c.id===o.itemId);
  return {
    dining:true, playerId, phase:s.phase, players:world.players.map(({id,x,y,held,pickupHeld,choiceHeld})=>({id,x,y,held,pickupHeld,choiceHeld})),
    slots:[...s.slots], stock:{...s.stock},
    order:{id:o.id,status:o.status,ingredients:{...o.ingredients},dialogueStage:o.dialogue?.stage,drink:o.requestObserved?o.drink:null,seatId:o.seatId,
      conversation:o.conversation?{owner:o.conversation.owner,phase:o.conversation.phase,revision:o.conversation.revision}:null},
    prepStep:item && !['discarded','customer','washed'].includes(item.holder)?item.prepStep:o.prepStep,
    stepAge:Math.max(0,s.serviceSeconds-(o.stepChangedAt??s.serviceSeconds)),
    item:item?{holder:item.holder,preparedBy:item.preparedBy,invalid:item.invalid || !!(item.recipe && o.requestObserved && item.recipe!==o.drink),recipe:item.recipe}:null,
    dirtyCup:own?.dirty?{id:own.id}:null,
    courtesyCup:own?.kind==='courtesy'?{id:own.id,recipe:own.recipe}:null,
    waterTargets:s.queue.filter(o=>o.seatId && s.serviceSeconds>=o.seatedAt && patience(s,o).seconds>0 && patience(s,o).fraction<=WATER_SERVICE.lowPatience && !o.watersServed).map(o=>({seatId:o.seatId})),
    dirtySeats:s.seats.filter(t=>t.state==='Dirty' && s.items.some(c=>(t.dirtyCupIds || [t.cupId]).includes(c.id) && c.holder===t.id)).map(t=>({id:t.id})),
    teammateInput:{interact:!!teammateInput.interact},teammateIsHuman,
    busyPlayerIds:s.items.filter(c=>typeof c.holder==='number').map(c=>c.holder),
    noCleanSeat:!s.seats.some(t=>['Empty','Clean'].includes(t.state)),
  };
}

function toward(player, target) {
  const waypoint=navigationWaypoint(player,target);if(!waypoint)return neutral();
  const dx = waypoint.x - player.x, dy = waypoint.y - player.y;
  const length = Math.hypot(dx, dy);
  if(Math.hypot(target.x-player.x,target.y-player.y)<=5||length<.25)return neutral();
  const speed=Math.min(1,length/(WORLD.speed*.05));
  return {...neutral(),x:dx/length*speed,y:dy/length*speed};
}

export function agentDecision(observation) {
  const {playerId,players,order,item}=observation;
  const self=players.find(p=>p.id===playerId),other=players.find(p=>p.id!==playerId);
  const decision=(task,input=neutral(),target=null)=>({task,label:task,input,target,orderId:order.id});
  const at=target=>target.id?.startsWith('seat-')?nearbySeat(self)?.id===target.id:target.id?.startsWith('slot-')?(nearbyArea(self,!observation.dining)?.id==='work' && nearbySlot(self)?.id===target.id):nearbyArea(self,!observation.dining)?.id===target.id;
  const act=(target,pickup=false)=>at(target)?{...neutral(),[pickup?'pickup':'interact']:pickup?!self.pickupHeld:!self.held}:toward(self,target);
  const station=id=>BAR_STATIONS.find(a=>a.id===id);
  if(!barActive(observation))return decision('waiting');
  if(observation.dining) {
    if(observation.dirtyCup) return decision('washing',act(station('sink')),station('sink'));
    if(observation.courtesyCup) {
      const target=!observation.courtesyCup.recipe?station('tap'):observation.waterTargets.length?DINING_SEATS.find(t=>t.id===observation.waterTargets[0].seatId):station('sink');
      return decision('courtesy_water',act(target),target);
    }
    if(observation.dirtySeats.length && item?.holder!==playerId) {
      const target=DINING_SEATS.find(t=>t.id===observation.dirtySeats[0].id);
      const distance=p=>Math.hypot(p.x-target.x,p.y-target.y);
      if(distance(self)<=distance(other) || observation.teammateIsHuman) return decision('clearing_table',act(target),target);
    }
    if(!order.seatId && observation.prepStep===0) return decision('waiting_for_clean_seat');
  }
  const index=observation.prepStep;
  if(!['open','preparing','prepared'].includes(order.status))return decision('waiting_for_order',toward(self,TEAM_POINTS.prepare),TEAM_POINTS.prepare);
  if(index<2){
    const target=observation.dining && index===0 ? DINING_SEATS.find(t=>t.id===order.seatId) : station(PREPARATION[index][0]);
    if(!target) return decision('waiting_for_seat');
    if(index===0 && order.conversation && order.conversation.phase!=='ready') {
      if(order.conversation.owner!==playerId)return decision('partner_conversation');
      if(observation.stepAge<1.5)return decision('listening');
      const input=at(target)?{...neutral(),choice:!self.choiceHeld?(order.conversation.phase==='opening'?1:2):0,choiceRevision:order.conversation.revision,choiceOrderId:order.id}:toward(self,target);
      return decision('choosing_reply',input,target);
    }
    if(observation.teammateIsHuman&&observation.teammateInput.interact&&!other.held&&nearbyArea(other,!observation.dining)?.id===target.id)return decision('yielding_preparation');
    const distance=p=>Math.hypot(p.x-target.x,p.y-target.y);
    const closer=!observation.busyPlayerIds?.includes(other.id) && (distance(other)<distance(self)||(distance(other)===distance(self)&&other.id<playerId));
    if(closer&&(!observation.teammateIsHuman||observation.stepAge<2))return decision('positioning',toward(self,station('glass')),station('glass'));
    if(index===0&&!Object.entries(order.ingredients).every(([k,n])=>(observation.stock[k]||0)>=n))return decision('waiting_for_stock');
    if(index===0&&order.dialogueStage&&observation.stepAge<1.5)return decision('listening');
    return decision('preparing',act(target),target);
  }
  const slot=WORK_SLOTS.find(a=>a.id===item?.holder);
  if(slot){
    // The maker yields the placed cup to a nearby partner; reclaim after 3s if idle.
    const otherDistance=Math.hypot(other.x-slot.x,other.y-slot.y);
    if(item.preparedBy===playerId&&observation.stepAge<3&&otherDistance<210)return decision('yielding_workbench',toward(self,TEAM_POINTS.prepare),TEAM_POINTS.prepare);
    const target=slot;
    if(item.invalid||index===7)return decision('collecting_workbench',act(target,true),target);
    if(index===6&&(observation.stock.garnish||0)<(order.ingredients.garnish||0))return decision('waiting_for_stock');
    return decision('processing_workbench',act(target),target);
  }
  if(item?.holder!==playerId)return decision('waiting_for_cup',toward(self,TEAM_POINTS.prepare),TEAM_POINTS.prepare);
  if(item.invalid)return decision('discarding',act(station('sink')),station('sink'));
  if(index>=4&&index<=6){
    const target=WORK_SLOTS.find((a,i)=>!observation.slots[i]);
    return target?decision('placing_workbench',act(target,true),target):decision('waiting_for_slot');
  }
  const target=observation.dining && index===7?DINING_SEATS.find(t=>t.id===order.seatId):station(PREPARATION[index]?.[0]);
  if(!target)return decision('waiting');
  const required=index===3?Object.entries(order.ingredients).filter(([k])=>k!=='garnish'):[];
  if(!required.every(([k,n])=>(observation.stock[k]||0)>=n))return decision('waiting_for_stock');
  const input=act(target);
  if(observation.dining && index===3) input.recipe=order.drink;
  return decision(index===7?'delivering':'preparing',input,target);
}

export const agentInput = observation => agentDecision(observation).input;

export function playerInputs(world, controllers, keys, pad) {
  const humans = controllers.map((mode, i) => mode === 'keyboard' ? keyboardInput(keys, i + 1)
    : mode === 'gamepad' ? gamepadInput(pad) : neutral());
  return controllers.map((mode, i) => mode === 'agent' ? agentInput(playerObservation(world, i + 1, humans[1 - i], controllers[1 - i] !== 'agent')) : humans[i]);
}

// Mixed sessions share operator planning. Two agents stock for the daily visit cap.
export function nextAgentWeekAction(s, controllers) {
  const agents = controllers.flatMap((mode, i) => mode === 'agent' ? [i + 1] : []);
  if (agents.length === 0) return null;
  const propose = action => ({ playerId: agents[0], action });
  if (s.phase === 'planning') {
    if(s.humanEdited || (agents.length===1&&s.ready.includes(3-agents[0]))) {
      const playerId=agents.find(id=>!s.ready.includes(id));
      return playerId?{playerId,action:{type:'ready',playerId,revision:s.planningRevision}}:null;
    }
    const menu=s.dialoguePilot?['gin','whiskey','water']:['gin','water'];
    if (s.menu.join(',') !== menu.join(',')) return propose({ type: 'menu', menu });
    for (const ingredient of Object.keys(INGREDIENTS)) {
      const target = ingredient === 'whiskey' && !s.dialoguePilot ? 0 : Math.max(0, dailyArrivalCount(s.day, s.dining) - s.stock[ingredient]);
      if (s.draft[ingredient] !== target && draftCost(s) + (target - s.draft[ingredient]) * INGREDIENTS[ingredient] <= s.cash) {
        return propose({ type: 'draft', ingredient, quantity: target });
      }
    }
    const playerId = agents.find(id => !s.ready.includes(id));
    return playerId ? { playerId, action: { type: 'ready', playerId } } : null;
  }
  if (agents.length===1)return null;
  if (s.phase === 'settlement') return propose({ type: 'next' });
  if (s.phase !== 'service' || s.order.status !== 'open' || s.order.prepStep !== 0) return null;
  const canMake = Object.entries(s.order.ingredients).every(([k, q]) => s.stock[k] >= q);
  return canMake ? null : propose({ type: 'decline', orderId: s.order.id });
}

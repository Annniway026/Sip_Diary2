import {MAP_SIZE,moveOnFloor} from './map.js';
import { advanceWeek, barActive, finishWeekTick } from './economy.js';
import { createService, resolveService } from './service.js';
import { nearbySeat } from './map.js';
export const WORLD = { width: MAP_SIZE.width, height: MAP_SIZE.height, speed: 160, radius: 18, reach: 96 };
export const STATIONS = [
  { id: 'mix', label: 'MIX', x: 280, y: 185 },
  { id: 'serve', label: 'SERVE', x: 680, y: 185 },
];
export const neutral = () => ({ x: 0, y: 0, interact: false, pass: false, pickup:false, choice:0 });

export function keyboardInput(keys, player) {
  const [up, down, left, right, action] = player === 1
    ? ['KeyW', 'KeyS', 'KeyA', 'KeyD', 'KeyE']
    : ['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'Enter'];
  return { x: Number(keys.has(right)) - Number(keys.has(left)),
    y: Number(keys.has(down)) - Number(keys.has(up)), interact: keys.has(action),
    pass: keys.has(player === 1 ? 'KeyQ' : 'Slash'), pickup:keys.has(player===1?'KeyR':'ShiftRight'),
    choice: keys.has(player===1?'KeyF':'Numpad1')?1:keys.has(player===1?'KeyG':'Numpad2')?2:0 };
}

export function gamepadInput(pad) {
  if (!pad || pad.mapping !== 'standard') return neutral();
  const axis = value => Math.abs(value || 0) <= 0.2 ? 0 : Math.sign(value) * (Math.abs(value) - 0.2) / 0.8;
  const pressed = index => !!pad.buttons[index]?.pressed;
  return {
    x: pressed(14) || pressed(15) ? Number(pressed(15)) - Number(pressed(14)) : axis(pad.axes[0]),
    y: pressed(12) || pressed(13) ? Number(pressed(13)) - Number(pressed(12)) : axis(pad.axes[1]),
    interact: pressed(0),
    pass: pressed(1),
    pickup:pressed(2),
    choice:pressed(4)?1:pressed(5)?2:0,
  };
}

export function createWorld({ service = false } = {}) {
  return { ...(service ? { service: createService() } : {}), frame: 0, elapsed: 0, players: [
    { id: 1, x: 280, y: 265, held: false, count: 0 },
    { id: 2, x: 680, y: 265, held: false, count: 0 },
  ], dualMoving: false, dualMoveSeconds: 0, dualInteractions: 0 };
}

// Snapshot both streams first, then update both players in the SAME tick.
// No shared selected player, shared interaction latch, or else-if input chain.
export function step(world, inputs, dt) {
  dt = Math.max(0, Math.min(dt, 0.05));
  world.frame++;
  world.elapsed += dt;
  const events = [];
  const emit = (type, detail = {}) => events.push({ type, frame: world.frame,
    activeMs: Math.round(world.elapsed * 1000), ...detail });
  const timed = world.service?.phase;
  const previousOrder = world.service?.order;
  if (timed) {
    advanceWeek(world.service, dt, world.random, emit);
    finishWeekTick(world.service, emit);
    if (!barActive(world.service)) return events;
  }
  const intents = [];
  const moving = world.players.map((player, index) => {
    const input = inputs[index] || neutral();
    const length = Math.max(1, Math.hypot(input.x, input.y));
    const old = { x: player.x, y: player.y };
    if(timed)moveOnFloor(player,input.x/length*WORLD.speed*dt,input.y/length*WORLD.speed*dt,WORLD.radius);
    else {player.x=Math.max(24,Math.min(WORLD.width-24,player.x+input.x/length*WORLD.speed*dt));player.y=Math.max(130,Math.min(WORLD.height-24,player.y+input.y/length*WORLD.speed*dt));}
    const choiceEdge=input.choice && !player.choiceHeld;
    if(world.service && choiceEdge) {
      const o=world.service.queue?.find(o=>o.seatId===nearbySeat(player)?.id && o.prepStep===0);
      intents.push({playerId:player.id,action:'choose',choice:input.choice,revision:input.choiceRevision??o?.conversation?.revision,orderId:input.choiceOrderId??o?.id});
    }
    if (!choiceEdge && input.interact && !player.held) {
      const station = STATIONS.find(s => Math.hypot(s.x - player.x, s.y - player.y) <= WORLD.reach);
      if (world.service) intents.push({ playerId: player.id, action: 'interact', recipe: input.recipe });
      else if (station) {
        player.count++;
        emit('interaction', { playerId: player.id, stationId: station.id, count: player.count });
      } else emit('interaction_missed', { playerId: player.id, reason: 'out_of_range' });
    }
    if (!choiceEdge && world.service && input.pass && !player.passHeld) intents.push({ playerId: player.id, action: 'pass' });
    if (!choiceEdge && world.service && input.pickup && !player.pickupHeld) intents.push({playerId:player.id,action:'pickup'});
    player.choiceHeld=!!input.choice;
    player.pickupHeld=!!input.pickup;
    player.passHeld = !!input.pass;
    player.held = input.interact;
    return old.x !== player.x || old.y !== player.y;
  });
  if (world.service && !(previousOrder?.departureReason && previousOrder !== world.service.order)) {
    resolveService(world, intents, emit);
  }
  const dual = moving.every(Boolean);
  if (dual) world.dualMoveSeconds += dt;
  if (dual !== world.dualMoving) emit(dual ? 'dual_move_start' : 'dual_move_end', {
    players: world.players.map(({ id, x, y }) => ({ id, x, y })),
  });
  world.dualMoving = dual;
  if (events.filter(e => e.type === 'interaction').length === 2) {
    world.dualInteractions++;
    emit('dual_interaction', { playerIds: [1, 2], stationIds: events.filter(e => e.type === 'interaction').map(e => e.stationId) });
  }
  if (timed) finishWeekTick(world.service, emit);
  return events;
}

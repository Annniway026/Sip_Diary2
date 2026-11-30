// Development reference only. The Godot game never runs or imports this file.
import {writeFileSync} from 'node:fs';
import {createWorld} from '../src/core.js';
import {createWeek,weekAction,advanceWeek,finishWeekTick} from '../src/economy.js';
import {resolveService} from '../src/service.js';
import {posAction} from '../src/pos.js';
import {BAR_STATIONS,WORK_SLOTS,DINING_SEATS,POS_TERMINAL} from '../src/map.js';
const w=createWorld();w.service=createWeek({dialoguePilot:false});let seed=1;
w.random=()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296;};
const steps=[];
const snapshot=()=>{
 const s=w.service;
 return {phase:s.phase,day:s.day,cash:s.cash,stock:s.stock,menu:s.menu,ready:s.ready,
 orders:s.orders.map(o=>({id:o.id,customerId:o.customerId,drink:o.drink,status:o.status,prepStep:o.prepStep,owner:o.owner??0,itemId:o.itemId??'',consumed:o.consumed,discarded:o.discarded})),
 items:s.items.map(c=>({id:c.id,orderId:c.orderId,customerId:c.customerId,holder:c.holder,recipe:c.recipe??'',prepStep:c.prepStep,consumed:c.consumed})),
 seats:s.seats.map(t=>({id:t.id,state:t.state,orderId:t.orderId??'',customerId:t.customerId??'',cupId:t.cupId??'',dirtyCupIds:t.dirtyCupIds})),
 ledger:s.ledger,payments:s.payments.map(p=>({orderId:p.orderId,customerId:p.customerId,itemId:p.itemId,recipe:p.recipe,amount:p.amount,playerId:p.playerId}))};
};
function execute(command){
 const s=w.service;
 if(command.kind==='week')weekAction(s,command.action,{playerId:command.playerId,source:'human'});
 else if(command.kind==='advance'){advanceWeek(s,command.dt,w.random);finishWeekTick(s);}
 else if(command.kind==='use'){
  const p=w.players[command.playerId-1];const t=[...BAR_STATIONS,...WORK_SLOTS,...DINING_SEATS,POS_TERMINAL].find(t=>t.id===command.target);Object.assign(p,{x:t.x,y:t.y});
  resolveService(w,[{playerId:p.id,action:command.action||'interact',recipe:command.recipe||'gin'}],()=>{});
 }else if(command.kind==='pos')posAction(w,command.action,command.playerId);
 steps.push({command,expected:structuredClone(snapshot())});
}
for(const ingredient of ['gin','tonic','soda','garnish'])execute({kind:'week',playerId:1,action:{type:'draft',ingredient,quantity:3}});
for(const playerId of [1,2])execute({kind:'week',playerId,action:{type:'ready',playerId}});
execute({kind:'advance',dt:0});execute({kind:'advance',dt:3});
for(let i=0;i<3;i++)execute({kind:'use',playerId:1,target:'seat-1'});
for(const target of ['glass','ice','materials'])execute({kind:'use',playerId:1,target});
execute({kind:'use',playerId:1,target:'slot-1',action:'pickup'});
for(let i=0;i<3;i++)execute({kind:'use',playerId:2,target:'slot-1'});
execute({kind:'use',playerId:2,target:'slot-1',action:'pickup'});
execute({kind:'use',playerId:2,target:'seat-2'});
execute({kind:'use',playerId:2,target:'seat-1'});
execute({kind:'use',playerId:2,target:'seat-1'});
execute({kind:'advance',dt:10});
execute({kind:'use',playerId:1,target:'seat-1'});execute({kind:'use',playerId:1,target:'sink'});
execute({kind:'use',playerId:2,target:'pos'});
execute({kind:'pos',playerId:2,action:{type:'pos-menu',menu:['gin','whiskey','water']}});
execute({kind:'pos',playerId:2,action:{type:'end-shift'}});
execute({kind:'week',playerId:1,action:{type:'next'}});
writeFileSync(new URL('../godot/tests/fixtures/web-service.json',import.meta.url),JSON.stringify({reference:'Web workspace p07-0.17.0',seed:1,steps},null,2)+'\n');
console.log(`Wrote ${steps.length} Web reference snapshots.`);

import test from 'node:test';
import assert from 'node:assert/strict';
import {createWeek,weekAction,advanceWeek} from '../src/economy.js';
import {nextAgentWeekAction} from '../src/controllers.js';

test('each menu or procurement revision invalidates both votes; stale confirmation cannot open',()=>{
 const s=createWeek({ dining: false });
 weekAction(s,{type:'ready',playerId:1});const old=s.planningRevision;
 weekAction(s,{type:'menu',menu:['whiskey','water']},{source:'human'});
 assert.deepEqual(s.ready,[]);assert.deepEqual(s.confirmations,{});
 assert.equal(weekAction(s,{type:'ready',playerId:2,revision:old}).reason,'stale_plan');
 weekAction(s,{type:'ready',playerId:2,revision:s.planningRevision});
 weekAction(s,{type:'draft',ingredient:'soda',quantity:4},{source:'human'});
 assert.deepEqual(s.ready,[]);advanceWeek(s,99999);assert.equal(s.phase,'planning');assert.equal(s.planningSeconds,0);
 const revision=s.planningRevision;
 weekAction(s,{type:'ready',playerId:1,revision});assert.equal(s.phase,'planning');
 weekAction(s,{type:'ready',playerId:2,revision});assert.equal(s.phase,'service');
 assert.deepEqual(s.confirmations,{1:revision,2:revision});assert.equal(s.cash,96);assert.equal(s.stock.soda,4);
 const before=structuredClone(s);weekAction(s,{type:'ready',playerId:2});assert.deepEqual(s,before);
});
test('Agent selects its menu via the shared plan and confirms only its own player slot in mixed play',()=>{
 for(const modes of [['keyboard','agent'],['agent','keyboard']]){
  const s=createWeek({ dining: false }),agentId=modes.indexOf('agent')+1;
  weekAction(s,{type:'menu',menu:['whiskey','water']});
  const menu=nextAgentWeekAction(s,modes);assert.equal(menu.action.type,'menu');assert.equal(menu.playerId,agentId);
  weekAction(s,menu.action,{source:'agent'});assert.deepEqual(s.menu,['gin','water']);
  for(let i=0;i<20;i++){const p=nextAgentWeekAction(s,modes);if(p)weekAction(s,p.action,{source:'agent'});}
  assert.deepEqual(s.ready,[agentId]);assert.equal(s.phase,'planning');
  weekAction(s,{type:'draft',ingredient:'soda',quantity:3},{source:'human'});
  const p=nextAgentWeekAction(s,modes);assert.equal(p.action.type,'ready');
  weekAction(s,p.action);assert.equal(s.draft.soda,3);assert.equal(s.phase,'planning');
  weekAction(s,{type:'ready',playerId:3-agentId});assert.equal(s.phase,'service');
 }
});

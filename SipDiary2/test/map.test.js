import test from 'node:test';
import assert from 'node:assert/strict';
import { BAR_STATIONS, nearbyArea, areaDistance, AREA_REACH } from '../src/map.js';
import { createWorld, step, neutral, WORLD } from '../src/core.js';
import { createWeek, weekAction, advanceWeek } from '../src/economy.js';

test('all seven functional rectangles and approach points fit the playable floor and identify the right area',()=>{
  assert.equal(BAR_STATIONS.length,7);
  for(const a of BAR_STATIONS) {
    assert.ok(a.rect.x>=0&&a.rect.y>=130&&a.rect.x+a.rect.width<=WORLD.width&&a.rect.y+a.rect.height<=WORLD.height);
    assert.equal(nearbyArea(a,!!a.legacy).id,a.id,a.id);
    assert.ok(areaDistance(a,a)<=AREA_REACH);
  }
});
test('interaction uses rectangle edges, includes the exact reach boundary, and excludes distant floor',()=>{
  const glass=BAR_STATIONS.find(a=>a.id==='glass');
  const p={x:glass.rect.x+glass.rect.width+AREA_REACH,y:glass.y};
  assert.equal(nearbyArea(p).id,'glass');
  assert.equal(nearbyArea({...p,x:p.x+.01}),null);
  assert.equal(nearbyArea({x:480,y:300}),null);
  const work=BAR_STATIONS.find(a=>a.id==='work');
  assert.equal(nearbyArea({x:work.rect.x+20,y:work.y}).id,'work','wide areas work away from their approach point');
});
test('overlapping reach zones select one nearest rectangle, independent of preparation step',()=>{
  const sink=BAR_STATIONS.find(a=>a.id==='sink');
  const p={x:sink.rect.x+30,y:sink.rect.y+20};
  assert.equal(nearbyArea(p).id,'sink');
  assert.equal(nearbyArea(p).id,'sink');
});
test('ingredients are collected at the bottom material area; the workstation cannot silently perform that step',()=>{
  const w=createWorld();w.service=createWeek({ dining: false });
  Object.assign(w.service.stock,{gin:1,tonic:1,garnish:1});
  for(const playerId of [1,2])weekAction(w.service,{type:'ready',playerId});
  advanceWeek(w.service,0,()=>0);
  w.service.order.prepStep=3;w.service.order.status='preparing';
  w.service.item={id:'drink-1',orderId:w.service.order.id,holder:1,preparedBy:1,consumed:{}};
  const act=id=>{
    const a=BAR_STATIONS.find(a=>a.id===id);Object.assign(w.players[0],{x:a.x,y:a.y});
    step(w,[neutral(),neutral()],0);
    return step(w,[{...neutral(),interact:true},neutral()],.016);
  };
  assert.ok(act('work').some(e=>e.reason==='wrong_station'));
  assert.equal(w.service.stock.gin,1);
  assert.ok(act('materials').some(e=>e.action==='measured'));
  assert.equal(w.service.stock.gin,0);assert.equal(w.service.order.prepStep,4);
  act('work');step(w,[neutral(),neutral()],0);step(w,[{...neutral(),pickup:true},neutral()],0);assert.ok(act('work').some(e=>e.action==='shaken'));
});

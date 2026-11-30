import test from 'node:test';
import assert from 'node:assert/strict';
import {COLLIDERS,BAR_STATIONS,WORK_SLOTS,BAR_SLOTS,TABLE_SEATS,DINING_SEATS,POS_TERMINAL,PLAYER_SPAWNS,PASSAGE,BAR_GRID,FLOOR,canStandAt,segmentClear,moveOnFloor,customerRoute} from '../src/map.js';
import {findPath} from '../src/navigation.js';
import {createWorld,step,neutral} from '../src/core.js';
import {createWeek,weekAction,advanceWeek} from '../src/economy.js';
import {playerInputs,nextAgentWeekAction} from '../src/controllers.js';

test('every visible station, work slot, bar cell and dining table has a solid collider',()=>{
 const expected=[...BAR_STATIONS.filter(a=>!a.legacy&&a.id!=='work'),...WORK_SLOTS,...BAR_SLOTS,...TABLE_SEATS];
 for(const a of expected){assert.ok(COLLIDERS.some(c=>c.id===a.id),a.id);assert.equal(canStandAt({x:a.rect.x+a.rect.width/2,y:a.rect.y+a.rect.height/2}),false,a.id);}
 for(const obstacle of COLLIDERS){
  const r=obstacle.rect;
  const faces=[{p:{x:r.x-30,y:r.y+r.height/2},dx:r.width+60,dy:0},{p:{x:r.x+r.width+30,y:r.y+r.height/2},dx:-r.width-60,dy:0},{p:{x:r.x+r.width/2,y:r.y-30},dx:0,dy:r.height+60},{p:{x:r.x+r.width/2,y:r.y+r.height+30},dx:0,dy:-r.height-60}].filter(a=>canStandAt(a.p));
  assert.ok(faces.length,`${obstacle.id} has an accessible edge`);
  for(const f of faces){moveOnFloor(f.p,f.dx,f.dy);assert.ok(canStandAt(f.p),obstacle.id);assert.ok(!(f.p.x>r.x&&f.p.x<r.x+r.width&&f.p.y>r.y&&f.p.y<r.y+r.height));}
 }
});

test('P1 and P2 cannot cross a counter even with held input or a long frame',()=>{
 const w=createWorld();w.service=createWeek();for(const playerId of [1,2])weekAction(w.service,{type:'ready',playerId});
 for(const [i,p] of w.players.entries())Object.assign(p,{x:BAR_SLOTS[i].x,y:620});
 for(let i=0;i<80;i++){step(w,[{...neutral(),y:-1},{...neutral(),y:-1}],10);for(const p of w.players)assert.ok(canStandAt(p));}
 for(const p of w.players)assert.ok(p.y>=BAR_GRID.topY+BAR_GRID.cell+18-1e-7);
 const p={x:300,y:610};for(let i=0;i<80;i++){moveOnFloor(p,5,-5);assert.ok(canStandAt(p),'sliding cannot cut an inflated obstacle corner');}
 const edge={x:1200,y:380};moveOnFloor(edge,1000,0);assert.equal(edge.x,FLOOR.x+FLOOR.width-18);
});

test('two-grid passage is physically open and every authored service approach is connected',()=>{
 assert.equal(PASSAGE.width,BAR_GRID.cell*2);
 for(const x of [PASSAGE.x+52,PASSAGE.x+156]){
  const p={x,y:620};for(let i=0;i<60;i++){moveOnFloor(p,0,-4);assert.ok(canStandAt(p));}assert.equal(p.y,380);
 }
 const targets=[...BAR_STATIONS.filter(a=>!a.legacy),...WORK_SLOTS,...DINING_SEATS,POS_TERMINAL];
 for(const p of PLAYER_SPAWNS)assert.ok(canStandAt(p),'spawn is on clear floor');
 for(const target of targets){
  assert.ok(canStandAt(target),`${target.id} approach is outside furniture`);
  for(const start of PLAYER_SPAWNS){const path=findPath(start,target);assert.ok(path.length,`${target.id} reachable`);let previous=start;for(const point of path){assert.ok(segmentClear(previous,point),`${target.id} safe segment`);previous=point;}}
 }
 const path=findPath(PLAYER_SPAWNS[0],TABLE_SEATS[1]);assert.ok(path.some(p=>p.x>PASSAGE.x+18&&p.x<PASSAGE.x+PASSAGE.width-18&&p.y>=470&&p.y<=574),'dining route actually uses the passage');
 for(const seat of DINING_SEATS){const route=customerRoute(seat);for(let i=1;i<route.length;i++)assert.ok(segmentClear(route[i-1],route[i]),`${seat.id} customer route`);}
});

test('two agents carry meals through the passage to all three distant tables and wash the used cups',()=>{
 const w=createWorld();w.service=createWeek({days:1});w.random=()=>0;
 w.players.forEach((p,i)=>Object.assign(p,PLAYER_SPAWNS[i]));
 // Reserve bar seats in this focused scenario to exercise the far-service path.
 for(const seat of w.service.seats.filter(t=>t.kind==='bar'))seat.state='Occupied';
 Object.assign(w.service.stock,{gin:5,tonic:5,garnish:5,soda:5});for(const playerId of [1,2])weekAction(w.service,{type:'ready',playerId});
 advanceWeek(w.service,36,w.random);
 let wait=0;const events=[],crossed=new Set();
 for(let i=0;i<4000&&w.service.phase!=='result';i++){
  wait+=.05;if(wait>=.35){wait=0;const proposal=nextAgentWeekAction(w.service,['agent','agent']);if(proposal)weekAction(w.service,proposal.action);}
  events.push(...step(w,playerInputs(w,['agent','agent'],new Set(),null),.05));
  for(const p of w.players){assert.ok(canStandAt(p),`P${p.id} never overlaps furniture`);if(p.y>=470&&p.y<=574&&p.x>PASSAGE.x+18&&p.x<PASSAGE.x+PASSAGE.width-18)crossed.add(p.id);}
 }
 assert.equal(w.service.payments.length,3);assert.equal(events.filter(e=>e.action==='washed').length,3);
 assert.ok(w.service.payments.every(p=>TABLE_SEATS.some(t=>t.id===p.seatId)));assert.ok(crossed.size>=1);
 assert.equal(w.service.receipts[0].lost,0);assert.ok(w.service.seats.filter(t=>t.kind==='table').every(t=>t.state==='Clean'));
});

import test from 'node:test';
import assert from 'node:assert/strict';
import {createWorld,step,neutral} from '../src/core.js';
import {createWeek,weekAction,advanceWeek,finishWeekTick} from '../src/economy.js';
import {BAR_SLOTS,BAR_SEATS,POS_TERMINAL,nearbyPOS,nearbySeat,inWorkArea,BAR_STATIONS,WORK_SLOTS} from '../src/map.js';
import {resolveService} from '../src/service.js';
import {openPOS,posAction} from '../src/pos.js';
import {assignSeat} from '../src/dining-state.js';
function setup(){const w=createWorld();w.service=createWeek();w.random=()=>0;Object.assign(w.service.stock,{gin:5,tonic:5,garnish:5,soda:5,whiskey:5});for(const playerId of [1,2])weekAction(w.service,{type:'ready',playerId});advanceWeek(w.service,0,w.random);return w;}
function atPOS(w,id=1){Object.assign(w.players[id-1],{x:POS_TERMINAL.x,y:POS_TERMINAL.y});}
function use(w,id,action='interact',playerId=2){const a=[...BAR_STATIONS,...BAR_SEATS,...WORK_SLOTS].find(a=>a.id===id);Object.assign(w.players[playerId-1],{x:a.x,y:a.y});resolveService(w,[{playerId,action}],()=>{});}

test('bar grid has four upper cells, three right cells and one unseatable bottom POS node',()=>{
 assert.equal(BAR_SLOTS.length,7);assert.equal(BAR_SEATS.length,6);
 assert.equal(BAR_SLOTS.filter(t=>t.edge==='top').length,4);assert.equal(BAR_SLOTS.filter(t=>t.edge==='right').length,3);
 const right=BAR_SLOTS.filter(t=>t.edge==='right');assert.equal(right[2].id,'pos');assert.ok(right[2].rect.y>right[1].rect.y);
 assert.equal(new Set(BAR_SLOTS.map(t=>`${t.grid.row}:${t.grid.column}`)).size,7);
 for(const cell of BAR_SLOTS){assert.equal(cell.rect.width,104);assert.equal(cell.rect.height,104);assert.ok(inWorkArea(cell));}
 assert.ok(nearbyPOS(POS_TERMINAL));assert.equal(nearbySeat(POS_TERMINAL),null);
 const s=createWeek();for(let i=0;i<7;i++){const o={id:`test-${i}`,customerId:`guest-${i}`};assert.equal(assignSeat(s,o,()=>0),true);assert.notEqual(o.seatId,'pos');if(i===6)assert.equal(o.seatKind,'table');}
});

test('POS opens only by nearby interaction, keeps time running and rejects another operator or remote writes',()=>{
 const w=setup(),s=w.service;assert.equal(openPOS(w,1).ok,false);assert.equal(posAction(w,{type:'end-shift'},1).ok,false);
 atPOS(w);const events=[];resolveService(w,[{playerId:1,action:'interact'}],(type,d)=>events.push({type,...d}));
 assert.equal(s.posSession.playerId,1);assert.ok(events.some(e=>e.type==='pos_opened'));
 const before=s.serviceSeconds;step(w,[neutral(),neutral()],.05);assert.ok(s.serviceSeconds>before);
 atPOS(w,2);assert.equal(openPOS(w,2).reason,'pos_busy');assert.equal(posAction(w,{type:'end-shift'},2).ok,false);
 Object.assign(w.players[0],{x:280,y:645});const stock={...s.stock};assert.equal(posAction(w,{type:'pos-menu',menu:['whiskey','water']},1).ok,false);
 assert.deepEqual(s.stock,stock);assert.deepEqual(s.menu,['gin','water']);assert.equal(s.posSession,null);
});

test('POS menu edits preserve existing requests, accounting and stock while changing new arrivals',()=>{
 const w=setup(),s=w.service;advanceWeek(s,4,w.random);for(let i=0;i<3;i++)use(w,'seat-1');
 const first=structuredClone(s.orders[0]),stock={...s.stock},ledger=structuredClone(s.ledger);atPOS(w);openPOS(w,1);
 const invalid=structuredClone(s);assert.equal(posAction(w,{type:'pos-menu',menu:['gin']},1).ok,false);assert.deepEqual(s,invalid);
 assert.equal(weekAction(s,{type:'menu',menu:['whiskey','water']}).ok,false,'external planning controls cannot edit an open shift');
 assert.equal(weekAction(s,{type:'pos-menu',menu:['whiskey','water']}).ok,false,'session alone is not a terminal action');
 const events=[];assert.equal(posAction(w,{type:'pos-menu',menu:['whiskey','water']},1,(type,d)=>events.push({type,...d})).ok,true);
 assert.deepEqual(s.orders[0],first);assert.deepEqual(s.stock,stock);assert.deepEqual(s.ledger,ledger);assert.ok(events.some(e=>e.type==='menu_changed'));
 advanceWeek(s,14,w.random);assert.equal(s.orders[1].drink,'whiskey');assert.deepEqual(s.orders[0],first);
 posAction(w,{type:'pos-close'},1);assert.equal(posAction(w,{type:'end-shift'},1).ok,false);
});

test('live inventory reflects teammate preparation while POS is open',()=>{
 const w=setup(),s=w.service;advanceWeek(s,4,w.random);for(let i=0;i<3;i++)use(w,'seat-1');
 atPOS(w);openPOS(w,1);const gin=s.stock.gin;for(const id of ['glass','ice','materials'])use(w,id);
 assert.equal(s.stock.gin,gin-1);assert.equal(s.posSession.playerId,1);
});

test('End Shift stops arrivals and settles unfinished orders and rent once, preserving dirty cups',()=>{
 const w=setup(),s=w.service;advanceWeek(s,4,w.random);for(let i=0;i<3;i++)use(w,'seat-1');
 use(w,'glass');use(w,'ice');use(w,'materials');const item=s.items[0];atPOS(w);openPOS(w,1);
 const events=[];assert.equal(posAction(w,{type:'end-shift'},1,(type,d)=>events.push({type,...d})).ok,true);
 assert.equal(s.phase,'settlement');assert.equal(s.orders[0].status,'lost');assert.equal(item.holder,'discarded');assert.equal(s.orders[0].departureReason,'early_close');
 assert.equal(s.receipts.length,1);assert.equal(s.receipts[0].endedEarly,true);assert.equal(s.receipts[0].closedAtSeconds,4);assert.equal(s.receipts[0].unadmitted,2);
 assert.deepEqual(s.receipts[0].waste,{gin:1,tonic:1});assert.equal(s.ledger.filter(r=>r.type==='rent').length,1);assert.equal(s.posSession,null);
 assert.equal(posAction(w,{type:'end-shift'},1).ok,false);advanceWeek(s,200,w.random);finishWeekTick(s);assert.equal(s.orders.length,1);assert.equal(s.receipts.length,1);
 assert.ok(events.some(e=>e.type==='shift_ended'));weekAction(s,{type:'next'});assert.equal(s.endShiftRequested,false);
 const c=setup();advanceWeek(c.service,80,c.random);use(c,'glass','pickup');use(c,'tap');use(c,'seat-1');atPOS(c);openPOS(c,1);posAction(c,{type:'end-shift'},1);
 assert.equal(c.service.seats[0].state,'Dirty');assert.equal(c.service.receipts[0].dirtySeats,1);
});

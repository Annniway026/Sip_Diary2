import test from 'node:test';
import assert from 'node:assert/strict';
import { createWeek, weekAction, advanceWeek, finishWeekTick } from '../src/economy.js';
import { createWorld, step, neutral, keyboardInput, gamepadInput } from '../src/core.js';
import { resolveService } from '../src/service.js';
import { DINING_SEATS, BAR_STATIONS, WORK_SLOTS } from '../src/map.js';
import { conversationChoices, buildConversationTurn, relevantMemory } from '../src/conversation.js';
import { connectCustomerAgent, flushCustomerReplies, validateReply } from '../src/customer-agent.js';
import { createCustomerProvider } from '../tools/customer-provider.mjs';
import { playerInputs, nextAgentWeekAction } from '../src/controllers.js';

const drain=()=>new Promise(resolve=>setImmediate(resolve));
function setup() {
  const w=createWorld();w.service=createWeek({dialoguePilot:true});w.random=()=>.99;
  Object.assign(w.service.stock,{gin:30,whiskey:30,tonic:30,soda:30,garnish:30});
  for(const playerId of [1,2])weekAction(w.service,{type:'ready',playerId});
  advanceWeek(w.service,39,w.random);
  advanceWeek(w.service,3,w.random);
  return w;
}
function use(w,o,action='interact',playerId=1,extra={}) {
  const target=DINING_SEATS.find(t=>t.id===o.seatId);
  Object.assign(w.players[playerId-1],{x:target.x,y:target.y});
  const events=[];resolveService(w,[{playerId,action,orderId:o.id,...extra}],(type,d)=>events.push({type,...d}));return events;
}
function choose(w,o,index,extra={}) {return use(w,o,'choose',o.conversation.owner,{choice:index,revision:o.conversation.revision,...extra});}
function greet(w,index=0,player=1) {const o=w.service.queue[index];use(w,o,'interact',player);return o;}
function deliver(w,o) {
  use(w,o);assert.equal(o.prepStep,1);
  for(const [id,action] of [['glass','interact'],['ice','interact'],['materials','interact'],['slot-1','pickup'],['slot-1','interact'],['slot-1','interact'],['slot-1','interact'],['slot-1','pickup']]) {
    const target=[...BAR_STATIONS,...WORK_SLOTS].find(t=>t.id===id);Object.assign(w.players[0],{x:target.x,y:target.y});
    resolveService(w,[{playerId:1,action,recipe:o.drink}],()=>{});
  }
  use(w,o);assert.equal(o.status,'paid');
}

test('the same recommendation yields curiosity, a cautious question, and habitual resistance',()=>{
  for(const [index,expected] of [[0,'accept'],[1,'hesitate'],[2,'hesitate']]) {
    const w=setup(),o=greet(w,index);const before=w.service.relationships[o.regularId].trust;
    assert.equal(conversationChoices(w.service,o).length,2);
    choose(w,o,2);assert.equal(o.conversation.decision,expected);
    assert.equal(w.service.relationships[o.regularId].trust,before,'talking does not grant trust');
    if(index===1){choose(w,o,1);assert.equal(o.conversation.decision,'accept','honest flavor explanation can persuade');}
    if(index===2){choose(w,o,1);assert.equal(o.conversation.decision,'decline','novelty alone cannot persuade habitual guest');}
  }
});

test('asking first makes a taste-based reason persuasive for the habitual guest; confirmation is explicit',()=>{
  const w=setup(),o=greet(w,2),original=o.drink;
  choose(w,o,1);assert.equal(o.conversation.phase,'discuss');
  choose(w,o,1);assert.equal(o.conversation.decision,'accept');assert.notEqual(o.drink,original);
  assert.equal(o.prepStep,0);assert.equal(o.confirmedAt,undefined);
  assert.equal(o.recipe,'Whiskey Highball');assert.deepEqual(o.ingredients,{whiskey:1,soda:1,garnish:1});
  use(w,o);assert.equal(o.prepStep,1);assert.equal(conversationChoices(w.service,o).length,0);
});

test('respecting the original choice terminates conversation without changing trust or allowing legacy offers',()=>{
  const w=setup(),o=greet(w,1),original=o.drink;
  choose(w,o,1);choose(w,o,2);
  assert.equal(o.drink,original);assert.equal(o.conversation.phase,'ready');assert.equal(o.conversation.turns,2);
  assert.equal(weekAction(w.service,{type:'recommend',orderId:o.id,drink:'gin'}).reason,'use_dialogue_choices');
  assert.equal(choose(w,o,1).at(-1).reason,'dialogue_complete');
});

test('partner, remote, stale and simultaneous choices cannot take over or duplicate a dialogue turn',()=>{
  const w=setup(),o=greet(w),revision=o.conversation.revision;
  assert.equal(use(w,o,'choose',2,{choice:1,revision}).at(-1).reason,'conversation_owned_by_partner');
  assert.equal(choose(w,o,1,{revision:99}).at(-1).reason,'stale_dialogue_choice');
  assert.equal(choose(w,o,1,{orderId:'another-order'}).at(-1).reason,'stale_dialogue_choice');
  Object.assign(w.players[0],{x:50,y:130});
  resolveService(w,[{playerId:1,action:'choose',choice:1,revision,orderId:o.id}],()=>{});
  assert.equal(o.conversation.turns,0);
  const other=w.service.queue[1];assert.equal(use(w,other).at(-1).reason,'finish_current_conversation');
  const target=DINING_SEATS.find(t=>t.id===o.seatId);Object.assign(w.players[0],{x:target.x,y:target.y});
  resolveService(w,[{playerId:1,action:'choose',choice:1,revision,orderId:o.id},{playerId:1,action:'choose',choice:1,revision,orderId:o.id}],()=>{});
  assert.equal(o.conversation.turns,1);
  assert.equal(choose(w,o,1,{revision}).at(-1).reason,'stale_dialogue_choice');
});

test('actual delivery records preference feedback and conversation; returning memory cites that customer only',()=>{
  const w=setup(),o=greet(w,2);choose(w,o,1);choose(w,o,1);deliver(w,o);
  const r=w.service.relationships.ava,prior=r.encounters[0];
  assert.equal(prior.feedback,'liked');assert.equal(prior.conversation.length,2);
  assert.equal(relevantMemory(w.service,o).id,prior.id);assert.match(relevantMemory(w.service,o).text,/I liked it/);
  const other=w.service.queue[0];assert.equal(relevantMemory(w.service,other),null);
  advanceWeek(w.service,120,w.random);finishWeekTick(w.service);assert.equal(w.service.phase,'settlement');
  weekAction(w.service,{type:'next'});for(const playerId of [1,2])weekAction(w.service,{type:'ready',playerId});
  advanceWeek(w.service,39,w.random);
  advanceWeek(w.service,3,w.random);
  const returning=w.service.queue.find(o=>o.regularId==='ava');use(w,returning);
  assert.equal(returning.conversation.memory.id,prior.id);
  choose(w,returning,2);assert.equal(returning.conversation.phase,'hesitant');
  assert.equal(conversationChoices(w.service,returning)[0].id,'recall');
  choose(w,returning,1);assert.equal(returning.conversation.decision,'accept');
  assert.deepEqual(returning.dialogue.eventIds,[prior.id]);
});

test('served alone never becomes a claim of liking; lost visits retain truthful outcome',()=>{
  const w=setup(),o=w.service.queue[0],r=w.service.relationships[o.regularId];
  r.encounters.push({id:'verified',day:1,drink:'gin',outcome:'served'});
  assert.doesNotMatch(relevantMemory(w.service,o).text,/liked/);
  r.encounters=[{id:'lost',day:1,drink:'gin',outcome:'lost'}];assert.match(relevantMemory(w.service,o).text,/did not arrive/);
});

test('keyboard and shoulder-button choices are independent, edge-triggered and leave teammate movement running',()=>{
  assert.equal(keyboardInput(new Set(['KeyF']),1).choice,1);assert.equal(keyboardInput(new Set(['Numpad2']),2).choice,2);
  assert.equal(gamepadInput({mapping:'standard',axes:[],buttons:[{},{},{},{},{pressed:true}]}).choice,1);
  const w=setup(),o=greet(w);const y=w.players[1].y;
  step(w,[{...neutral(),choice:1},{...neutral(),y:-1}],.05);
  step(w,[{...neutral(),choice:1},{...neutral(),y:-1}],.05);
  assert.equal(o.conversation.turns,1);assert.notEqual(w.players[1].y,y);
});

test('reply inputs cannot advance preparation or collect dirty cups',()=>{
  const w=setup(),o=greet(w);choose(w,o,1);choose(w,o,2);deliver(w,o);
  advanceWeek(w.service,11,w.random);
  const events=use(w,o,'choose',1,{choice:1,revision:2});
  assert.equal(events.at(-1).reason,'no_dialogue_choices');
  assert.equal(w.service.items.find(c=>c.id===o.itemId).holder,o.seatId);
  const other=greet(w,0);choose(w,other,1);choose(w,other,2);use(w,other);
  const target=BAR_STATIONS.find(t=>t.id==='glass');Object.assign(w.players[0],{x:target.x,y:target.y});
  resolveService(w,[{playerId:1,action:'choose',choice:1,orderId:other.id,revision:2}],()=>{});
  assert.equal(other.prepStep,1);assert.equal(other.itemId,null);
});

test('model selects a legal decision and generates a reaction; unsupported decisions and memory prose fall back',async()=>{
  for(const invalid of [false,'decision','history']) {
    const w=setup();let captured;
    connectCustomerAgent(w.service,{sessionId:'pilot-test',transport:async r=>{
      captured=r;return {reply:{request_id:r.request_id,customer_id:r.customer_id,encounter_id:r.encounter_id,state_version:r.state_version,
        response_id:invalid==='decision'?'accept':'hesitate',referenced_event_ids:r.eventIds,
        dialogue:invalid==='history'?'Last time you gave me whiskey.':'Could you explain the flavor a little more?'}};
    }});
    const o=greet(w,1);choose(w,o,2);assert.equal(o.conversation.turns,0);
    await drain();const events=[];flushCustomerReplies(w.service,0,(type,d)=>events.push({type,...d}));
    assert.equal(o.conversation.decision,'hesitate');assert.equal(o.conversation.turns,1);
    assert.equal(events.some(e=>e.type==='customer_agent_reply'),!invalid);
    assert.equal(captured.context.conversation.archetype,'cautious');
    assert.doesNotMatch(JSON.stringify(captured.context),/cash|schedule|verifiedHistory|trust/);
    assert.equal(Object.hasOwn(captured.context,'allowedResponses'),false);
  }
});

test('pending and late results cannot duplicate a turn; a menu change invalidates the outstanding reply',async()=>{
  const w=setup();let done,now=0;
  connectCustomerAgent(w.service,{sessionId:'pilot-test',now:()=>now,transport:r=>new Promise(resolve=>done=()=>resolve({reply:{request_id:r.request_id,customer_id:r.customer_id,encounter_id:r.encounter_id,state_version:r.state_version,response_id:'accept',referenced_event_ids:[],dialogue:'Sounds exciting!'}}))});
  const o=greet(w);choose(w,o,2);await drain();
  assert.equal(choose(w,o,2).at(-1).reason,'customer_reply_pending');
  now=3000;flushCustomerReplies(w.service,0,()=>{});assert.equal(o.conversation.turns,1);
  done();await drain();flushCustomerReplies(w.service,0,()=>{});assert.equal(o.conversation.turns,1);
  const other=greet(w,1,2);choose(w,other,2);await drain();w.service.menu=['water'];done();await drain();
  flushCustomerReplies(w.service,0,()=>{});assert.equal(other.conversation.turns,0);assert.equal(other.customerReplyPending,false);
});

test('a model can ask one additional clarification and reach agreement on the third turn',async()=>{
  const w=setup();
  connectCustomerAgent(w.service,{sessionId:'three-turns',transport:async r=>({reply:{
    request_id:r.request_id,customer_id:r.customer_id,encounter_id:r.encounter_id,state_version:r.state_version,
    response_id:{ask:'explain_preference',explain:'hesitate',clarify:'accept'}[r.context.conversation.action],
    referenced_event_ids:[],dialogue:'That gives me something to consider.',
  }})});
  const o=greet(w,1);
  for(let i=0;i<3;i++){choose(w,o,1);await drain();flushCustomerReplies(w.service,0,()=>{});}
  assert.equal(o.conversation.turns,3);assert.equal(o.conversation.phase,'ready');assert.equal(o.conversation.decision,'accept');
  assert.equal(conversationChoices(w.service,o).length,0);assert.equal(o.prepStep,0);
});

test('private adapter supports generated pilot reactions, validates references and caps each visit at three requests',async()=>{
  const w=setup();let captured;
  connectCustomerAgent(w.service,{sessionId:'pilot-test',transport:async r=>{captured=r;return {reason:'unavailable'};}});
  const o=greet(w);choose(w,o,2);await drain();
  let calls=0;
  const provider=createCustomerProvider({env:{SIPDIARY_API_KEY:'synthetic-key',SIPDIARY_MODEL:'mock',SIPDIARY_INPUT_USD_PER_MILLION:'0',SIPDIARY_OUTPUT_USD_PER_MILLION:'0'},fetchImpl:async(url,init)=>{
    calls++;const body=JSON.parse(init.body);assert.match(body.messages[0].content,/present-tense/);
    return {ok:true,json:async()=>({usage:{prompt_tokens:500,completion_tokens:30},choices:[{finish_reason:'stop',message:{content:JSON.stringify({decision:'decline',expression:'I would prefer my original choice, please.'})}}]})};
  }});
  for(let i=0;i<3;i++) {
    const r={...captured,request_id:`pilot-${i}`},result=await provider(r);assert.ok(result.reply);validateReply(result.reply,r);
  }
  assert.equal((await provider({...captured,request_id:'fourth'})).reason,'call-cap');assert.equal(calls,3);
  assert.equal((await provider({...captured,eventIds:['foreign']})).reason,'invalid-context');
});

test('two local service agents complete the entire pilot week including explicit choices, deliveries and cleanup',()=>{
  const w=createWorld();w.service=createWeek({dialoguePilot:true});w.random=()=>.99;
  const modes=['agent','agent'];
  for(let i=0;i<24000 && w.service.phase!=='result';i++) {
    const proposal=nextAgentWeekAction(w.service,modes);
    if(proposal)weekAction(w.service,proposal.action,{source:'agent',playerId:proposal.playerId});
    step(w,playerInputs(w,modes,new Set(),null),.05);
  }
  assert.equal(w.service.receipts.length,7);assert.equal(w.service.payments.length,21);
  assert.ok(w.service.orders.every(o=>o.conversation.turns===2 && o.status==='paid'));
  assert.deepEqual([...new Set(w.service.orders.map(o=>o.regularId))],['nico','theo','ava']);
});

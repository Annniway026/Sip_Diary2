import test from 'node:test';
import assert from 'node:assert/strict';
import {createWeek,weekAction,advanceWeek,patience,TIMING} from '../src/economy.js';
import {requestDialogue} from '../src/relationships.js';
import {connectCustomerAgent,requestCustomerReply,flushCustomerReplies,validateReply} from '../src/customer-agent.js';
import {createCustomerProvider} from '../tools/customer-provider.mjs';

const drain=()=>new Promise(resolve=>setImmediate(resolve));
function setup(transport,now=()=>0){
  const s=createWeek({dining:false});for(const playerId of [1,2])weekAction(s,{type:'ready',playerId});advanceWeek(s,0,()=>0);
  const o=s.queue[0];o.dialogue={stage:'greeting'};
  connectCustomerAgent(s,{sessionId:'test-session',transport,now});
  const events=[],emit=(type,detail)=>events.push({type,...detail});
  const request=()=>requestCustomerReply(s,o,{stage:'arrival'},requestDialogue(s,o),(reply)=>{o.dialogue={stage:'request',...reply};},emit);
  return {s,o,events,emit,request};
}
function reply(r){return {request_id:r.request_id,customer_id:r.customer_id,encounter_id:r.encounter_id,state_version:r.state_version,response_id:r.context.allowedResponses[0].id,referenced_event_ids:r.eventIds,dialogue:r.context.allowedResponses[0].alternateText};}
async function sample(){let captured;const f=setup(async r=>{captured=r;return {reply:reply(r)};});f.request();await drain();return captured;}

test('model choice participates in the engine, freezes only own patience and commits once',async()=>{
  let resolve,calls=0;const f=setup(r=>{calls++;return new Promise(done=>resolve=()=>done({reply:reply(r)}));});
  advanceWeek(f.s,12,()=>0,f.emit);
  const other=f.s.queue[1],otherBefore=patience(f.s,other).seconds;
  f.request();f.request();await drain();assert.equal(calls,1);
  const before=patience(f.s,f.o).seconds;advanceWeek(f.s,1,()=>0,f.emit);assert.equal(patience(f.s,f.o).seconds,before);assert.equal(f.s.serviceSeconds,13);assert.equal(patience(f.s,other).seconds,otherBefore-1);
  resolve();await drain();assert.equal(f.o.dialogue.stage,'greeting','network result alone never changes simulation');
  flushCustomerReplies(f.s,0,f.emit);assert.equal(f.o.dialogue.stage,'request');assert.match(f.o.dialogue.text,/Thanks\.$/);
  flushCustomerReplies(f.s,0,f.emit);assert.equal(f.events.filter(e=>e.type==='customer_agent_reply').length,1);
});
test('strict validator rejects extra fields, foreign history, illegal choices and invented prose',async()=>{
  const r=await sample(),valid=reply(r);validateReply(valid,r);
  for(const patch of [{extra:1},{request_id:'old'},{customer_id:'other'},{state_version:0},{response_id:'accept'},{referenced_event_ids:['foreign']},{dialogue:'You gave me $20 last time.'},{dialogue:'x'.repeat(221)}])assert.throws(()=>validateReply({...valid,...patch},r));
});
test('deadline falls back once, late completion cannot overwrite it, and closing wins ready replies',async()=>{
  let now=0,resolve;const f=setup(r=>new Promise(done=>resolve=()=>done({reply:reply(r)})),()=>now);
  f.request();await drain();now=3000;flushCustomerReplies(f.s,0,f.emit);assert.equal(f.events.at(-1).reason,'deadline');const text=f.o.dialogue.text;
  resolve();await drain();flushCustomerReplies(f.s,0,f.emit);assert.equal(f.o.dialogue.text,text);
  const g=setup(async r=>({reply:reply(r)}));g.request();await drain();g.s.serviceSeconds=TIMING.shift-0.01;
  advanceWeek(g.s,0.02,()=>0,g.emit);assert.equal(g.o.status,'departed');assert.ok(g.events.some(e=>e.type==='customer_agent_discarded'));
});
test('stale menus discard buffered output; invalid and unavailable results use authored fallback',async()=>{
  const f=setup(async r=>({reply:reply(r)}));f.request();await drain();f.s.menu=['water'];flushCustomerReplies(f.s,0,f.emit);assert.equal(f.o.dialogue.stage,'greeting');assert.equal(f.events.at(-1).reason,'stale-state');
  for(const transport of [async()=>{throw Error('secret should not leak');},async r=>({reply:{...reply(r),dialogue:'invented'}})]){
    const g=setup(transport);g.request();await drain();flushCustomerReplies(g.s,0,g.emit);assert.equal(g.o.dialogue.text,requestDialogue(g.s,g.o).text);assert.ok(g.events.some(e=>e.type==='customer_agent_fallback'));assert.doesNotMatch(JSON.stringify(g.events),/secret should/);
  }
});
const env={SIPDIARY_API_KEY:'secret-test-key',SIPDIARY_MODEL:'test-model',SIPDIARY_INPUT_USD_PER_MILLION:'1',SIPDIARY_OUTPUT_USD_PER_MILLION:'4'};
const response=()=>({ok:true,json:async()=>({choices:[{finish_reason:'stop',message:{content:'{"choice":1}'}}],usage:{prompt_tokens:300,completion_tokens:5}})});
test('private provider enforces configuration, call deduplication, usage and cost reservations without exposing keys',async()=>{
  const r=await sample();assert.equal((await createCustomerProvider({env:{}})(r)).reason,'provider-not-configured');
  let calls=0;const provider=createCustomerProvider({env,fetchImpl:async(url,options)=>{calls++;assert.equal(options.headers.Authorization,'Bearer secret-test-key');assert.equal(JSON.parse(options.body).max_completion_tokens,160);return response();}});
  const result=await provider(r);assert.equal(result.reply.dialogue,r.context.allowedResponses[0].alternateText);assert.equal(calls,1);assert.doesNotMatch(JSON.stringify(result),/secret-test-key/);
  assert.equal((await provider(r)).reason,'call-cap');
  const costly=createCustomerProvider({env:{...env,SIPDIARY_INPUT_USD_PER_MILLION:'1000'},fetchImpl:async()=>{assert.fail('must reserve before calling');}});
  assert.equal((await costly(r)).reason,'cost-cap');
  const deadline=createCustomerProvider({env,deadlineMs:5,fetchImpl:()=>new Promise(()=>{})});assert.equal((await deadline(r)).reason,'deadline');
  const bad=createCustomerProvider({env,fetchImpl:async()=>({ok:true,json:async()=>({choices:[],usage:{prompt_tokens:1001,completion_tokens:1}})})});assert.equal((await bad(r)).reason,'usage-invalid');
});
test('first recommendation waits for a valid reply and cannot race confirmation or a second offer',async()=>{
  const {s,o,emit}=setup(async r=>({reply:reply(r)}));
  o.dialogue={stage:'request',...requestDialogue(s,o)};
  const offer={type:'recommend',orderId:o.id,drink:'water'};
  assert.equal(weekAction(s,offer,{},emit).ok,true);assert.equal(o.recommendations,undefined);
  assert.equal(weekAction(s,offer,{},emit).reason,'customer_reply_pending');
  await drain();advanceWeek(s,0,()=>0,emit);
  assert.equal(o.recommendations,1);assert.equal(o.offers.length,1);assert.equal(o.dialogue.responseId,'accept');assert.equal(o.drink,'water');
});
test('provider bounds input, visit calls and total attempts even across new sessions',async()=>{
  const r=await sample();const provider=createCustomerProvider({env:{...env,SIPDIARY_INPUT_USD_PER_MILLION:'0',SIPDIARY_OUTPUT_USD_PER_MILLION:'0'},fetchImpl:async()=>response()});
  const huge=structuredClone(r);huge.context.interaction.tone='x'.repeat(2000);
  assert.equal((await provider(huge)).reason,'input-cap');
  assert.ok((await provider(r)).reply);
  assert.ok((await provider({...r,request_id:'second'})).reply);
  assert.equal((await provider({...r,request_id:'third'})).reason,'call-cap');
  for(let i=2;i<84;i++)assert.ok((await provider({...r,session_id:`session-${i}`,request_id:`request-${i}`})).reply);
  assert.equal((await provider({...r,session_id:'new-session',request_id:'new-request'})).reason,'call-cap');
});

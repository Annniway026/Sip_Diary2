import { buildCustomerContext } from './customer-context.js';
import { validPresentReaction } from './conversation.js';

export const CUSTOMER_AGENT = 'bounded-customer-v2';
export const LIMITS = Object.freeze({deadlineMs:3000, callsPerVisit:3, attempts:84, inputTokens:2400, outputTokens:160, costUsd:0.25});
const sessions = new WeakMap();
// Standard mode uses authored slots. Pilot mode accepts current reactions; no prose becomes memory.
export function validateReply(reply, request) {
  const fields=['request_id','customer_id','encounter_id','state_version','response_id','referenced_event_ids','dialogue'];
  if (!reply || typeof reply!=='object' || Object.keys(reply).length!==fields.length || fields.some(k=>!Object.hasOwn(reply,k))) throw Error('invalid-schema');
  for(const k of fields.slice(0,4)) if(reply[k]!==request[k]) throw Error('identifier-mismatch');
  if(request.context.conversation) {
    const c=request.context.conversation;
    if(!c.decisions.includes(reply.response_id) || !validPresentReaction(reply.dialogue)) throw Error('unsupported-dialogue');
    if(JSON.stringify(reply.referenced_event_ids)!==JSON.stringify(request.eventIds)) throw Error('unsupported-memory');
    return {text:reply.dialogue,responseId:reply.response_id,eventIds:[...request.eventIds]};
  }
  const choice=request.context.allowedResponses.find(c=>c.id===reply.response_id);
  if(!choice || typeof reply.dialogue!=='string' || reply.dialogue.length>220 || ![choice.authoredText,choice.alternateText].includes(reply.dialogue)) throw Error('unsupported-dialogue');
  if(!Array.isArray(reply.referenced_event_ids) || JSON.stringify(reply.referenced_event_ids)!==JSON.stringify(request.eventIds)) throw Error('unsupported-memory');
  return {text:reply.dialogue,responseId:reply.response_id,eventIds:[...reply.referenced_event_ids]};
}
const fingerprint = (s,o) => JSON.stringify([s.day,s.phase,s.menu,o.status,o.prepStep,o.drink,o.dialogue,o.offers,o.recommendations,o.conversation]);
export function connectCustomerAgent(s, {sessionId, transport = async request => {
  const response=await fetch('/api/customer-reply',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(request),signal:AbortSignal.timeout(LIMITS.deadlineMs)});
  if(!response.ok) throw Error('service-unavailable');
  return response.json();
}, now=()=>Date.now()}={}) {
  sessions.set(s,{sessionId,transport,now,pending:new Map(),calls:new Map(),sequence:0,attempts:0});
}
export function requestCustomerReply(s,o,options,fallback,commit,emit) {
  const runtime=sessions.get(s);
  if(!runtime){commit(fallback,emit);return;}
  if(runtime.pending.has(o.id))return;
  const visitCap=options.stage==='conversation'?LIMITS.callsPerVisit:2;
  if(runtime.attempts>=LIMITS.attempts || (runtime.calls.get(o.id)||0)>=visitCap){
    emit('customer_agent_fallback',{orderId:o.id,reason:'call-cap'});commit(fallback,emit);return;
  }
  let context;
  try{context=buildCustomerContext(s,o,options);}catch{emit('customer_agent_fallback',{orderId:o.id,reason:'invalid-context'});commit(fallback,emit);return;}
  for(const choice of context.allowedResponses || []) choice.alternateText=choice.authoredText.length<=212 ? choice.authoredText+' Thanks.' : choice.authoredText;
  const request={session_id:runtime.sessionId,request_id:`${runtime.sessionId}-${++runtime.sequence}`,customer_id:o.customerId,encounter_id:o.id,state_version:runtime.sequence,context,eventIds:fallback.eventIds};
  const task={o,request,fallback,commit,fingerprint:fingerprint(s,o),started:runtime.now(),done:false};
  runtime.pending.set(o.id,task);o.customerReplyPending=true;
  runtime.attempts++;runtime.calls.set(o.id,(runtime.calls.get(o.id)||0)+1);
  emit('customer_agent_request',{orderId:o.id,requestId:request.request_id,stage:options.stage});
  Promise.resolve().then(()=>runtime.transport(request)).then(result=>{task.result=result;task.completedAt=runtime.now();task.done=true;},()=>{task.result={reason:'service-unavailable'};task.completedAt=runtime.now();task.done=true;});
}
export function accrueCustomerWait(s,dt) {
  const runtime=sessions.get(s);if(!runtime)return;
  for(const task of runtime.pending.values())if(!task.done && runtime.now()-task.started<LIMITS.deadlineMs)
    task.o.customerWaitBonus=(task.o.customerWaitBonus||0)+dt;
}
// Called only by the active simulation: paused/blurred sessions never present results.
export function flushCustomerReplies(s,dt,emit) {
  const runtime=sessions.get(s);if(!runtime)return;
  for(const [id,task] of runtime.pending){
    const {o}=task;
    const fresh=s.queue.includes(o)&&o.status==='open'&&o.prepStep===0&&fingerprint(s,o)===task.fingerprint;
    if(!fresh){runtime.pending.delete(id);o.customerReplyPending=false;emit('customer_agent_discarded',{orderId:id,reason:'stale-state'});continue;}
    const timedOut=(task.completedAt??runtime.now())-task.started>=LIMITS.deadlineMs;
    if(!task.done&&!timedOut)continue;
    runtime.pending.delete(id);o.customerReplyPending=false;
    let reply=task.fallback,reason=timedOut?'deadline':task.result?.reason;
    if(!reason){try{reply=validateReply(task.result.reply,task.request);}catch(e){reason=e.message;}}
    emit(reason?'customer_agent_fallback':'customer_agent_reply',{orderId:id,requestId:task.request.request_id,reason:reason||null,usage:task.result?.usage,latencyMs:runtime.now()-task.started});
    task.commit(reply,emit);
  }
}

import {POS_TERMINAL,PLAYER_SPAWNS} from '../src/map.js';
import test from 'node:test';
import assert from 'node:assert/strict';

test('browser adapter locks unified settings, handles input/pause/reset and completes the dining week', async()=>{
  const nodes=new Map(),listeners=new Map();let nextFrame,exportedBlob,now=performance.now();
  const drawing=new Proxy({},{get:()=>()=>{}});
  class Element {
    constructor(id){this.id=id;this.value=id.startsWith('controller-')?'keyboard':id==='test-days'?'7':id==='customer-mode'?'authored':'';this.textContent='';}
    closest(){return null;} addEventListener(type,fn){listeners.set(`${this.id}:${type}`,fn);}
    getContext(){return drawing;} focus(){} click(){this.onclick?.();}
  }
  const original={info:console.info,random:Math.random,create:URL.createObjectURL,revoke:URL.revokeObjectURL,fetch:globalThis.fetch};
  globalThis.fetch=async()=>({ok:true,json:async()=>({reason:'provider-not-configured'})});
  console.info=()=>{};Math.random=()=>0;
  globalThis.HTMLElement=Element;globalThis.window={addEventListener:(t,f)=>listeners.set(t,f)};
  globalThis.document={hasFocus:()=>true,hidden:false,getElementById:id=>{if(!nodes.has(id))nodes.set(id,new Element(id));return nodes.get(id);},addEventListener:(t,f)=>listeners.set(t,f),createElement:id=>new Element(id)};
  Object.defineProperty(globalThis,'navigator',{configurable:true,value:{userAgent:'simulated-dom-test',getGamepads:()=>[]}});
  globalThis.requestAnimationFrame=fn=>{nextFrame=fn;};
  URL.createObjectURL=blob=>{exportedBlob=blob;return 'blob:test';};URL.revokeObjectURL=()=>{};
  const frame=()=>{now+=16.667;nextFrame(now);};
  const dispatch=(t,p={})=>listeners.get(t)?.({target:nodes.get('game'),preventDefault(){},...p});
  const data=async()=>{nodes.get('export').click();return JSON.parse(await exportedBlob.text());};
  try {
    await import('../src/app.js');frame();
    assert.equal(nodes.get('gameplay').hidden,true);assert.equal(nodes.get('frame').textContent,0);
    nodes.get('customer-mode').value='invalid';nodes.get('start').click();assert.equal(nodes.get('setup-error').hidden,false);
    nodes.get('customer-mode').value='authored';nodes.get('start').click();frame();
    assert.equal(nodes.get('setup').hidden,true);assert.equal(nodes.get('gameplay').hidden,true);assert.equal(nodes.get('planning').hidden,false);assert.equal(nodes.get('customer-mode').disabled,true);
    // Buttons, typed quantities and both keyboard cursors operate the shared full-page plan.
    nodes.get('buy-gin-plus').click();frame();assert.equal(nodes.get('buy-gin').value,1);
    nodes.get('buy-gin-minus').click();frame();assert.equal(nodes.get('buy-gin').value,0);
    nodes.get('buy-tonic').value='4';nodes.get('buy-tonic').oninput({target:nodes.get('buy-tonic')});frame();
    assert.equal(nodes.get('planning-cost').textContent,'$4');assert.equal(nodes.get('planning-left').textContent,'$96');
    nodes.get('ready-1').click();frame();assert.match(nodes.get('ready-1').textContent,/Confirmed/);
    nodes.get('buy-soda-plus').click();frame();assert.doesNotMatch(nodes.get('ready-1').textContent,/Confirmed/);
    nodes.get('buy-gin').value='999';nodes.get('buy-gin').oninput({target:nodes.get('buy-gin')});frame();
    assert.equal(nodes.get('buy-gin').value,0);assert.match(nodes.get('planning-feedback').textContent,/unaffordable/);
    nodes.get('menu-next').click();frame();assert.equal(nodes.get('menu-choice').value,'whiskey,water');
    nodes.get('menu-prev').click();frame();assert.equal(nodes.get('menu-choice').value,'gin,water');
    const press=code=>{dispatch('keydown',{code});frame();dispatch('keyup',{code});frame();};
    press('KeyS');press('KeyD');assert.equal(nodes.get('buy-gin').value,1);
    press('ArrowDown');press('ArrowRight');assert.equal(nodes.get('buy-gin').value,2);
    assert.equal(nodes.get('planning-cursor-1').textContent,'P1 selected · P2 selected');
    // Restore a zero-purchase plan for the subsequent POS regression.
    for(const key of ['gin','tonic','soda']){nodes.get('buy-'+key).value='0';nodes.get('buy-'+key).oninput({target:nodes.get('buy-'+key)});}
    nodes.get('pause').click();const paused=nodes.get('frame').textContent;frame();assert.equal(nodes.get('frame').textContent,paused);nodes.get('pause').click();
    dispatch('blur');const blurred=nodes.get('frame').textContent;frame();assert.equal(nodes.get('frame').textContent,blurred);dispatch('focus');frame();
    const first=await data();assert.equal(first.runConfiguration.dailyCustomers,3);assert.equal(first.runConfiguration.dining,true);
    nodes.get('customer-mode').value='agent';nodes.get('start').click();assert.equal((await data()).runConfiguration.requestedCustomerMode,'authored');
    // Reach the POS through normal keyboard movement, then operate the real panel.
    for(let i=0;i<5;i++){press('KeyS');press('ArrowDown');}
    press('KeyE');assert.equal(nodes.get('planning').hidden,false,'one vote cannot open');
    press('Enter');assert.equal(nodes.get('planning').hidden,true);assert.equal(nodes.get('gameplay').hidden,false);
    dispatch('keydown',{code:'KeyD'});for(let i=0;i<Math.round((POS_TERMINAL.x-PLAYER_SPAWNS[0].x)/(160*.016667));i++)frame();dispatch('keyup',{code:'KeyD'});frame();
    dispatch('keydown',{code:'KeyS'});for(let i=0;i<Math.round((POS_TERMINAL.y-PLAYER_SPAWNS[0].y)/(160*.016667));i++)frame();dispatch('keyup',{code:'KeyS'});frame();
    dispatch('keydown',{code:'KeyE'});frame();dispatch('keyup',{code:'KeyE'});frame();
    assert.equal(nodes.get('pos-panel').hidden,false);assert.match(nodes.get('pos-stock').textContent,/gin: 0/);
    nodes.get('pos-menu-2').click();frame();assert.match(nodes.get('pos-message').textContent,/Menu updated/);
    dispatch('keydown',{code:'KeyD'});dispatch('keydown',{code:'ArrowRight'});for(let i=0;i<30;i++)frame();
    dispatch('keyup',{code:'KeyD'});dispatch('keyup',{code:'ArrowRight'});frame();
    nodes.get('pos-end').click();frame();const closed=await data();
    assert.deepEqual(closed.summary.service.menu,['gin','whiskey','water']);assert.equal(closed.summary.service.receipts.length,1);
    assert.equal(closed.summary.service.receipts[0].endedEarly,true);assert.equal(nodes.get('pos-panel').hidden,true);
    assert.ok(closed.records.some(e=>e.type==='pos_opened'));assert.ok(closed.records.some(e=>e.type==='menu_changed'));
    assert.ok(closed.records.some(e=>e.type==='move_sample' && e.players[1].x>900),'teammate can move during POS use');
    nodes.get('next').click();frame();assert.equal(nodes.get('planning').hidden,false);assert.equal(nodes.get('gameplay').hidden,true);assert.match(nodes.get('planning-day').textContent,/DAY 2/);
    nodes.get('planning-reset').click();frame();assert.equal(nodes.get('setup').hidden,false);assert.equal(nodes.get('planning').hidden,true);assert.equal(nodes.get('gameplay').hidden,true);
    nodes.get('customer-mode').onchange();assert.match(nodes.get('customer-mode-note').textContent,/bounded model requests/);
    for(const id of [1,2])nodes.get('controller-'+id).value='agent';nodes.get('start').click();
    for(let i=0;i<55000;i++){frame();if(i%100===0)await new Promise(r=>setImmediate(r));}
    const run=await data();assert.notEqual(run.sessionId,first.sessionId);
    assert.equal(run.runConfiguration.requestedCustomerMode,'agent');assert.equal(run.runConfiguration.customerMode,'agent');
    assert.equal(run.runConfiguration.customerFallbackReason,null);assert.equal(run.runConfiguration.map,'compact-colliders-v1');
    assert.ok(run.records.some(e=>e.type==='customer_agent_fallback'&&e.reason==='provider-not-configured'));
    assert.equal(run.summary.service.orders.length,21);assert.equal(run.summary.service.payments.length,21);assert.equal(run.summary.service.receipts.length,7);
    assert.equal(run.records.filter(e=>e.action==='washed').length,21);assert.ok(run.summary.service.seats.every(t=>['Empty','Clean'].includes(t.state)));
    assert.equal(run.summary.service.receipts.reduce((n,r)=>n+r.lost+r.unserved+r.unadmitted,0),0);
    assert.ok(run.records.some(e=>e.type==='customer_seat_chosen'));assert.deepEqual(run.records.find(e=>e.type==='session_start').runConfiguration,run.runConfiguration);
    assert.doesNotMatch(nodes.get('log').textContent,/trustBefore|trustAfter/);
    nodes.get('reset').click();nodes.get('test-days').value='1';nodes.get('start').click();
    for(let i=0;i<8500;i++){frame();if(i%100===0)await new Promise(r=>setImmediate(r));}
    const short=await data();assert.equal(short.summary.service.result,'Test completed (1 day)');assert.equal(short.summary.service.payments.length,3);
    nodes.get('reset').click();nodes.get('dialogue-scenario').value='pilot';nodes.get('test-days').value='2';nodes.get('start').click();
    assert.equal(nodes.get('dialogue-scenario').disabled,true);
    let sawChoices=false,sawMemory=false;
    for(let i=0;i<20000;i++) {
      frame();if(i%100===0)await new Promise(r=>setImmediate(r));
      for(const id of [1,2]) {
        if(nodes.get('conversation-'+id).hidden)continue;
        if(!nodes.get('conversation-'+id+'-1').hidden){sawChoices=true;assert.ok(nodes.get('conversation-'+id+'-1').textContent.length>5);assert.ok(nodes.get('conversation-'+id+'-2').textContent.length>5);}
        if(nodes.get('conversation-memory-'+id).textContent.startsWith('Verified memory'))sawMemory=true;
      }
    }
    const pilot=await data();assert.equal(pilot.runConfiguration.dialoguePilot,true);
    assert.equal(pilot.schemaVersion,18);assert.equal(pilot.summary.service.payments.length,6);
    assert.ok(sawChoices);assert.ok(sawMemory);
    assert.ok(pilot.records.some(e=>e.type==='conversation_turn'));
    assert.ok(pilot.records.some(e=>e.type==='customer_feedback'));
    assert.deepEqual([...new Set(pilot.summary.service.orders.map(o=>o.regularId))],['nico','theo','ava']);
    // Human mouse choices go through the same frame inputs, with partner movement still active.
    nodes.get('reset').click();for(const id of [1,2])nodes.get('controller-'+id).value='keyboard';
    nodes.get('customer-mode').value='authored';nodes.get('test-days').value='1';nodes.get('start').click();
    nodes.get('ready-1').click();nodes.get('ready-2').click();
    dispatch('keydown',{code:'KeyD'});for(let i=0;i<150;i++)frame();dispatch('keyup',{code:'KeyD'});frame();
    for(let i=0;i<40;i++)frame();press('KeyE');
    assert.equal(nodes.get('conversation-1').hidden,false);assert.equal(nodes.get('conversation-1-1').disabled,false);
    dispatch('keydown',{code:'ArrowRight'});nodes.get('conversation-1-1').click();frame();frame();
    nodes.get('conversation-1-2').click();frame();frame();dispatch('keyup',{code:'ArrowRight'});
    const agreed=await data();assert.equal(agreed.summary.service.orders[0].conversation.turns,2);
    assert.equal(agreed.summary.service.orders[0].prepStep,0);assert.match(nodes.get('conversation-ticket-1').textContent,/Agreed order/);
    press('KeyE');assert.equal((await data()).summary.service.orders[0].prepStep,1);


  } finally { globalThis.fetch=original.fetch;console.info=original.info;Math.random=original.random;URL.createObjectURL=original.create;URL.revokeObjectURL=original.revoke; }
});

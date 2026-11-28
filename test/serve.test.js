import { CUSTOMER_PROFILES } from '../src/customer-profiles.js';
import test from 'node:test';
import assert from 'node:assert/strict';
import { get } from 'node:http';
import { once } from 'node:events';
import { createPreviewServer } from '../tools/serve.mjs';
import { createCustomerProvider } from '../tools/customer-provider.mjs';
import {buildCustomerContext} from '../src/customer-context.js';
import {createWeek,weekAction,advanceWeek} from '../src/economy.js';
import {requestDialogue} from '../src/relationships.js';

test('preview serves styled HTML and every game module with correct MIME types', async () => {
  const server = createPreviewServer();
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  const request = path => new Promise((resolve, reject) => {
    const req = get({ host: '127.0.0.1', port: server.address().port, path }, res => {
      let body = '';res.setEncoding('utf8');res.on('data', chunk => {body += chunk;});
      res.on('end', () => resolve({ status:res.statusCode, headers:res.headers, body }));
      res.on('error', reject);
    });
    req.setTimeout(3000, () => req.destroy(new Error('Local preview request timed out')));
    req.on('error', reject);
  });
  try {
    const root = await request('/'), named = await request('/index.html');
    assert.equal(root.status,200);assert.match(root.headers['content-type'],/^text\/html/);
    assert.equal(named.body,root.body);
    assert.match(root.body,/href="\.\/src\/style.css"/);
    assert.match(root.body,/import\('\.\/src\/app.js'\)/);
    assert.match(root.body,/location.protocol === 'file:'/);
    assert.doesNotMatch(root.body,/id="(?:preparer|team-plan|swap-tasks|p1-intent|p2-intent)"/);
    assert.match(root.body, /id="tutorial"[^>]*disabled/);
    assert.match(root.body, /id="planning" class="setup planning-screen"/);
    assert.ok(root.body.indexOf('id="planning"')<root.body.indexOf('id="gameplay"'),'planning is a separate screen outside gameplay');
    const css = await request('/src/style.css');
    assert.equal(css.status,200);assert.match(css.headers['content-type'],/^text\/css/);
    assert.match(css.body,/background:#171b20/);assert.match(css.body,/canvas\{/);
    for(const name of ['conversation','navigation','customer-agent','pos','dining','dining-state','app','map','core','service','economy','relationships','customer-profiles','customer-context','controllers','preparation']) {
      const module = await request(`/src/${name}.js`);
      assert.equal(module.status,200,name);assert.match(module.headers['content-type'],/^text\/javascript/,name);
      assert.equal(module.headers['cache-control'],'no-store');
    }
    for (const name of [...Object.keys(CUSTOMER_PROFILES),'profile.schema']) {
      const response = await request(`/src/data/customers/${name}.json`);
      assert.equal(response.status, 200);
      assert.match(response.headers['content-type'], /^application\/json/);
      const profile = JSON.parse(response.body);
      if (name !== 'profile.schema') assert.equal(profile.id, name);
    }
    assert.equal((await request('/src/data/customers/unlisted.json')).status, 404);
    assert.equal((await request('/.git/config')).status,404);
    assert.equal((await request('/tools/customer-provider.mjs')).status,404);
    assert.equal((await request('/.env')).status,404);
    assert.equal((await request('/api/customer-reply')).status,403);
    assert.equal((await request('/INITIAL-GDD.md')).status,404);
  } finally {
    await new Promise((resolve,reject)=>server.close(error=>error?reject(error):resolve()));
  }
});

test('same-origin customer endpoint reaches the private adapter; rejects foreign origins and oversized bodies',async()=>{
  let calls=0;
  const provider=createCustomerProvider({env:{SIPDIARY_API_KEY:'server-only-secret',SIPDIARY_MODEL:'test-model',SIPDIARY_INPUT_USD_PER_MILLION:'1',SIPDIARY_OUTPUT_USD_PER_MILLION:'4'},fetchImpl:async()=>{
    calls++;return {ok:true,json:async()=>({usage:{prompt_tokens:100,completion_tokens:5},choices:[{finish_reason:'stop',message:{content:'{"choice":0}'}}]})};
  }});
  const server=createPreviewServer({customerProvider:provider});server.listen(0,'127.0.0.1');await once(server,'listening');
  const origin=`http://127.0.0.1:${server.address().port}`;
  try{
    const s=createWeek({dining:false});for(const playerId of [1,2])weekAction(s,{type:'ready',playerId});advanceWeek(s,0,()=>0);
    const o=s.queue[0],context=buildCustomerContext(s,o);context.allowedResponses[0].alternateText=context.allowedResponses[0].authoredText;
    const body=JSON.stringify({session_id:'http-session',request_id:'http-request',customer_id:o.customerId,encounter_id:o.id,state_version:1,context,eventIds:requestDialogue(s,o).eventIds});
    const send=(body,source=origin)=>fetch(`${origin}/api/customer-reply`,{method:'POST',headers:{origin:source,'Content-Type':'application/json'},body});
    assert.equal((await send(body,'https://foreign.example')).status,403);assert.equal(calls,0);
    assert.equal((await send('x'.repeat(17000))).status,413);assert.equal(calls,0);
    assert.equal((await send('{')).status,400);
    const result=await send(body);assert.equal(result.status,200);const data=await result.json();
    assert.equal(data.reply.dialogue,context.allowedResponses[0].authoredText);assert.equal(calls,1);assert.doesNotMatch(JSON.stringify(data),/server-only-secret/);
  }finally{await new Promise(resolve=>server.close(resolve));}
});

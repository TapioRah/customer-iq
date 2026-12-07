import test from 'node:test';
import assert from 'node:assert/strict';
import worker from '../src/worker.mjs';
const origin='https://demo.example';
const records=[{id:'F1',text:'Support took three days.',topic:'Support',status:'Open'}];
const req=(body,extra={})=>new Request(origin+'/api/ai',{method:'POST',headers:{Origin:origin,'Content-Type':'application/json'},body:JSON.stringify(body),...extra});
const payload={mode:'analyze',synthetic:true,records};
const analysis={summary:'Slow support.',findings:[{id:'F1',sentiment:'negative',themes:['Support'],urgency:'medium',reason:'Three days'}],evidence:['F1','F999']};
const env=(response=analysis)=>({AI_ENABLED:'true',AI:{run:async()=>({response})},AI_USER_LIMIT:{limit:async()=>({success:true})},AI_SHARED_LIMIT:{limit:async()=>({success:true})},ASSETS:{fetch:async()=>new Response('asset')}});
test('analysis and evidence filtering',async()=>{const r=await worker.fetch(req(payload),env());assert.equal(r.status,200);assert.deepEqual((await r.json()).result.evidence,['F1']);});
test('ask uses valid source IDs',async()=>{const r=await worker.fetch(req({...payload,mode:'ask',question:'What is wrong?'}),env({answer:'Support delays',evidence:['F1'],limitations:'One example'}));assert.equal(r.status,200);});
test('plan requires valid evidence',async()=>{const plan={primary_action:{title:'Review support',description:'Review ticket queues',owner:'Support lead',priority:'medium',evidence:['F1']}};const q=req({...payload,mode:'plan',findings:'Slow support'});assert.equal((await worker.fetch(q,env(plan))).status,200);plan.primary_action.evidence=['fake'];assert.equal((await worker.fetch(req({...payload,mode:'plan',findings:'Slow support'}),env(plan))).status,502);});
test('invalid classifications rejected',async()=>{assert.equal((await worker.fetch(req(payload),env({...analysis,findings:[]}))).status,502);});
test('missing confirmation and oversized input rejected',async()=>{assert.equal((await worker.fetch(req({...payload,synthetic:false}),env())).status,400);assert.equal((await worker.fetch(req({...payload,question:'x'.repeat(21000)}),env())).status,400);});
test('cross origin denied',async()=>{assert.equal((await worker.fetch(req(payload,{headers:{Origin:'https://other.example','Content-Type':'application/json'}}),env())).status,403);});
test('quota limit fails closed',async()=>{let e=env();e.AI_USER_LIMIT.limit=async()=>({success:false});assert.equal((await worker.fetch(req(payload),e)).status,429);delete e.AI_SHARED_LIMIT;assert.equal((await worker.fetch(req(payload),e)).status,503);});
test('static routes untouched',async()=>{assert.equal(await (await worker.fetch(new Request(origin+'/'),env())).text(),'asset');});

test('empty action plan rejected',async()=>{const r=await worker.fetch(req({...payload,mode:'plan',findings:'Slow support'}),env({actions:[]}));assert.equal(r.status,502);assert.match((await r.json()).error,/No valid action plan/);});

'use strict';
const base='https://aigryerbadcutjxfmznj.supabase.co';
const key='sb_publishable_9SR_hW-PmHaXFAxcXwnczw__XzJaUDO';
const tables=['workspaces','memberships','customers','feedback','surveys','responses','subscriptions','subscription_events'];
const out=document.querySelector('#result');
async function req(path,token,body){const headers={apikey:key,Accept:'application/json'};if(token)headers.Authorization='Bearer '+token;if(body!==undefined)headers['Content-Type']='application/json';const r=await fetch(base+path,{method:body===undefined?'GET':'POST',headers,body:body===undefined?undefined:JSON.stringify(body),cache:'no-store',signal:AbortSignal.timeout(20000)});return {status:r.status,ok:r.ok,data:await r.json().catch(()=>null)};}
function assert(ok,msg){if(!ok)throw Error(msg);out.textContent+='PASS: '+msg+'\n';}
async function rows(table,token,query='select=*'){let all=[];for(let i=0;i<100;i++){const r=await req('/rest/v1/'+table+'?'+query+'&limit=500&offset='+i*500,token);if(!r.ok||!Array.isArray(r.data))throw Error('Read failed: '+table+' (HTTP '+r.status+')');all.push(...r.data);if(r.data.length<500)return all;}throw Error('Record limit exceeded');}
document.querySelector('#test').addEventListener('submit',async e=>{e.preventDefault();const f=e.currentTarget, v=new FormData(f), role=v.get('role');f.querySelector('button').disabled=true;out.textContent='Testing '+role+'…\n';let token=null;try{
for(const t of tables){const r=await req('/rest/v1/'+t+'?select=*&limit=1');assert([401,403].includes(r.status),'Anonymous read denied: '+t);}
const login=await req('/auth/v1/token?grant_type=password',null,{email:v.get('email'),password:v.get('password')});f.querySelector('[name=password]').value='';v.delete('password');if(!login.ok||!login.data?.access_token)throw Error('Sign-in failed (HTTP '+login.status+')');token=login.data.access_token;const uid=login.data.user.id;
const m=await rows('memberships',token), w=await rows('workspaces',token);const expected=role==='analyst'?'BluePeak Demo':'Northstar Demo';assert(m.length===1&&m[0].user_id===uid&&m[0].role===role,'Only own membership and expected role');assert(w.length===1&&w[0].name===expected&&w[0].id===m[0].workspace_id,'Only assigned workspace');
for(const t of tables.slice(2)){const records=await rows(t,token,'select=*&order=id.asc');assert(records.length>0&&records.every(r=>r.workspace_id===w[0].id),'Unfiltered API read returns own records only: '+t+' ('+records.length+')');const foreign=await rows(t,token,'select=id&workspace_id=neq.'+encodeURIComponent(w[0].id));assert(foreign.length===0,'Explicit foreign-workspace filter returns zero: '+t);}
out.textContent+='\nPASS: direct API read checks completed for '+role+'.';
}catch(err){out.textContent+='\nFAIL / INCOMPLETE: '+err.message;}finally{f.querySelector('[name=password]').value='';if(token){try{await req('/auth/v1/logout?scope=local',token,{});}catch{}}token=null;f.querySelector('button').disabled=false;}});

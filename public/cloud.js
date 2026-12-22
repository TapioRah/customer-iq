'use strict';
// Public project configuration. Authentication and row policies govern access.
const projectURL='https://aigryerbadcutjxfmznj.supabase.co';
const publishableKey='sb_publishable_9SR_hW-PmHaXFAxcXwnczw__XzJaUDO';
let session=null, workspace=null, membershipRole=null, memberships=[], baseline=null, busy=false, expiryTimer;
const emptyCloud=()=>({customers:[],feedback:[],surveys:[],responses:[]});
function cloudCanWrite(){return !!session&&['admin','analyst'].includes(membershipRole);}
function cloudBusy(value){busy=value;$('#cloud-busy').hidden=!value;$('.sidebar').inert=value;$('.shell').inert=value;}
async function request(path,{method='GET',body,token=session?.access_token,returnRows=false}={}){
  const headers={apikey:publishableKey,Accept:'application/json'};
  if(token)headers.Authorization=`Bearer ${token}`;
  if(body!==undefined)headers['Content-Type']='application/json';
  if(returnRows)headers.Prefer='return=representation';
  const response=await fetch(projectURL+path,{method,headers,body:body===undefined?undefined:JSON.stringify(body),cache:'no-store',signal:AbortSignal.timeout(20000)});
  const raw=await response.text();let result;try{result=raw?JSON.parse(raw):null;}catch{result=null;}
  if(!response.ok){const e=new Error(result?.message||result?.msg||result?.error_description||`Request failed (${response.status})`);e.status=response.status;throw e;}
  return result;
}
function resetCloud(message=''){
  clearTimeout(expiryTimer);session=null;workspace=null;membershipRole=null;memberships=[];baseline=null;history=null;data=emptyCloud();form=null;page='Overview';filter='';statusFilter='All';$('#view').replaceChildren();$('#workspace-name').textContent='Workspace';$('#workspace-role').textContent='';document.body.classList.add('cloud-locked');$('#login-form').reset();$('#login-status').textContent=message;
}
async function logout(message='Signed out.'){
  const token=session?.access_token;resetCloud(message);if(token)try{await request('/auth/v1/logout?scope=local',{method:'POST',token});}catch{/* Local session was cleared even if remote logout fails. */}
}
async function readAll(table,query){
  const result=[];for(let offset=0;;offset+=500){const batch=await request(`/rest/v1/${table}?${query}&limit=500&offset=${offset}`);if(!Array.isArray(batch))throw Error('Unexpected database response.');result.push(...batch);if(batch.length<500)return result;if(offset>=49500)throw Error('Demo workspace record limit exceeded.');}
}
async function loadCloud(){
  const q=`workspace_id=eq.${encodeURIComponent(workspace.id)}&select=*&order=id.asc`;
  const [customers,feedback,surveys,responses,subscriptions,events]=await Promise.all(['customers','feedback','surveys','responses','subscriptions','subscription_events'].map(t=>readAll(t,q)));
  history={subscriptions,events};
  data={customers:customers.map(({id,name,industry,status,mrr})=>({id,name,industry,status,mrr:Number(mrr)})),feedback:feedback.map(({id,customer_id,category,body,status,feedback_date})=>({id,customer:customer_id,category,body,status,date:feedback_date})),surveys:surveys.map(({id,title,type,status})=>({id,title,type,status})),responses:responses.map(({id,survey_id,score,response_date})=>({id,survey:survey_id,score,date:response_date}))};
  baseline=structuredClone(data);
}
async function selectWorkspace(wid){
  const member=memberships.find(m=>m.workspace_id===wid);if(!member)throw Error('No workspace has been assigned to your account.');
  const rows=await request(`/rest/v1/workspaces?id=eq.${encodeURIComponent(wid)}&select=id,name`);if(rows?.length!==1)throw Error('The workspace is unavailable.');
  workspace=rows[0];membershipRole=member.role;await loadCloud();form=null;page='Overview';filter='';statusFilter='All';$('#workspace-name').textContent=workspace.name;$('#workspace-role').textContent=membershipRole;document.body.classList.remove('cloud-locked');render();
}
function cloudSettings(){return heading('Settings','Authenticated demonstration workspace.')+`<section class="card"><h2>Workspace information</h2><p>${esc(workspace?.name)} · EUR · UTC reporting dates</p><p>Role: <strong>${esc(membershipRole)}</strong></p><p class="muted">Records are stored in the cloud. Use fictional information only. Workspace membership is managed by the database administrator. Refresh the page or sign in again to load the latest changes.</p><label>Switch workspace<select id="workspace-switch">${opts(memberships.map(m=>[m.workspace_id, m.workspace_id===workspace.id?workspace.name:m.workspace_id]),workspace.id)}</select></label><p><a href="index.html">Return to the local demo (sign out first)</a></p></section>`;}
function payload(table,row,insert){
  let fields;if(table==='customers')fields={name:row.name,industry:row.industry,status:row.status,mrr:row.mrr};
  if(table==='feedback')fields={customer_id:row.customer,category:row.category,body:row.body,status:row.status,feedback_date:row.date};
  if(table==='surveys')fields=insert?{title:row.title,type:row.type,status:row.status}:{title:row.title,status:row.status};
  if(table==='responses')fields={survey_id:row.survey,survey_type:data.surveys.find(s=>s.id===row.survey)?.type,score:row.score,response_date:row.date};
  if(!fields)throw Error('Unsupported record type.');return insert?{...fields,id:row.id,workspace_id:workspace.id}:fields;
}
async function cloudCommit(message){
  if(busy)return;if(!cloudCanWrite()){data=structuredClone(baseline);form=null;render();toast('Read-only access.');return;}
  cloudBusy(true);try{
    const changes=[];for(const table of Object.keys(baseline)){const old=new Map(baseline[table].map(r=>[r.id,r]));for(const row of data[table]){const before=old.get(row.id);if(!before||JSON.stringify(before)!==JSON.stringify(row))changes.push({table,row,insert:!before});old.delete(row.id);}if(old.size)throw Error('Deletion is not permitted.');}
    if(changes.length!==1)throw Error('Expected exactly one changed record.');
    const {table,row,insert}=changes[0];const query=insert?'':`?id=eq.${encodeURIComponent(row.id)}&workspace_id=eq.${encodeURIComponent(workspace.id)}`;
    const result=await request(`/rest/v1/${table}${query}`,{method:insert?'POST':'PATCH',body:payload(table,row,insert),returnRows:true});
    if(result?.length!==1)throw Error('No record was saved. Check your workspace access.');
    await loadCloud();form=null;render();toast(message+' in the cloud');
  }catch(e){if(e.status===401){await logout('Your session has expired. Sign in again.');}else{try{await loadCloud();form=null;render();toast('Could not confirm that your changes were saved: '+e.message);}catch{resetCloud('Unable to verify cloud records. Sign in again.');}}}finally{cloudBusy(false);}
}
$('#login-form').addEventListener('submit',async e=>{
  e.preventDefault();if(busy)return;const f=e.currentTarget, values=new FormData(f);f.querySelector('button').disabled=true;$('#login-status').textContent='Signing in…';busy=true;
  try{const signed=await request('/auth/v1/token?grant_type=password',{method:'POST',token:null,body:{email:values.get('email'),password:values.get('password')}});if(!signed?.access_token||!signed?.user?.id)throw Error('No sign-in session was returned.');session={access_token:signed.access_token};f.reset();memberships=await readAll('memberships',`user_id=eq.${encodeURIComponent(signed.user.id)}&select=workspace_id,role&order=workspace_id.asc`);if(!memberships.length)throw Error('No workspace has been assigned to this account.');await selectWorkspace(memberships[0].workspace_id);expiryTimer=setTimeout(()=>logout('Your session has expired. Sign in again.'),Math.max(1000,(Number(signed.expires_in)||3600)*1000-5000));$('#login-status').textContent='';}
  catch(e){resetCloud(e.message);}finally{busy=false;f.querySelector('button').disabled=false;}
});
$('#signout').addEventListener('click',()=>logout());
$('#refresh-cloud').addEventListener('click',async()=>{if(busy)return;cloudBusy(true);try{await loadCloud();form=null;render();toast('Workspace refreshed');}catch(e){resetCloud('Refresh failed. Sign in again.');}finally{cloudBusy(false);}});
document.addEventListener('change',async e=>{if(e.target.id!=='workspace-switch'||busy)return;cloudBusy(true);try{await selectWorkspace(e.target.value);}catch(e){resetCloud('The workspace is unavailable. Sign in again.');}finally{cloudBusy(false);}});
document.addEventListener('click',e=>{const action=e.target.closest('button')?.dataset.action;if(action&&(/^(new-|edit-|toggle-|reset$)/.test(action))&&!cloudCanWrite()){e.stopImmediatePropagation();toast('Read-only access.');}},true);

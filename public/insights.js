'use strict';
// Transparent prioritisation based on selected-period feedback; not a predictive model.
function insightStats(records, first, last, now, categories) {
  const open = records.feedback.filter(f => f.status !== 'Closed' && f.date >= first && f.date <= last);
  const age = f => Math.max(0, Math.floor((Date.parse(now+'T00:00:00Z')-Date.parse(f.date+'T00:00:00Z'))/86400000));
  const summarise = items => ({count:items.length, overdue:items.filter(f=>age(f)>=14).length, oldest:Math.max(0,...items.map(age)), accounts:new Set(items.map(f=>f.customer)).size, score:items.length+2*items.filter(f=>age(f)>=14).length});
  const topics = categories.map(category=>{const items=open.filter(f=>f.category===category);return {category,items,...summarise(items)};}).filter(x=>x.count).sort((a,b)=>b.score-a.score||b.count-a.count||a.category.localeCompare(b.category));
  const accounts = records.customers.map(customer=>{const items=open.filter(f=>f.customer===customer.id);return {customer,items,...summarise(items)};}).filter(x=>x.count).sort((a,b)=>b.score-a.score||b.count-a.count||a.customer.name.localeCompare(b.customer.name));
  return {open,overdue:open.filter(f=>age(f)>=14).length,topics,accounts};
}
function reconciliationRows(customers, subscriptions, events, date) {
  const snapshot=snapshotAt(subscriptions,events,date);
  return customers.map(c=>{const current=c.status==='Active'?Number(c.mrr):0;const recorded=snapshot.has(c.id)?snapshot.get(c.id):null;return {customer:c,current,recorded,difference:recorded===null?null:current-recorded};}).sort((a,b)=>Math.abs(b.difference??b.current)-Math.abs(a.difference??a.current)||a.customer.name.localeCompare(b.customer.name));
}
function insightView(){
  const s=insightStats(data,dateAgo(period-1),today(),today(),cats);
  const actions={Onboarding:'Review onboarding guides and first-week support.',Support:'Review response times and unresolved requests.',Usability:'Validate friction points with usability testing.',Performance:'Investigate affected workflows and response times.',Pricing:'Review plan information and customer questions.',Other:'Review individual records and assign an owner.'};
  return heading('Insights','Evidence-based priorities for customer experience improvement.',periodControl())+
    `<p class="note">Rule-based prioritisation. Score = unresolved feedback count + 2 × count aged at least 14 days. The age threshold is a demonstration rule, not a contractual SLA. Suggestions require human review.</p><div class="grid">${card('Unresolved feedback',s.open.length,'Received in selected period')}${card('Aged 14+ days',s.overdue,'Unresolved records in period')}${card('Affected accounts',s.accounts.length,'Distinct accounts with unresolved feedback')}${card('Top priority topic',esc(s.topics[0]?.category??'—'),s.topics.length?`Priority score ${s.topics[0].score}`:'No unresolved topics')}</div><section class="card insight-section"><h2>Prioritised improvement opportunities</h2>${s.topics.length?s.topics.map((t,i)=>`<article class="insight"><span class="pill">Priority ${i+1} · Score ${t.score}</span><h3>${esc(t.category)}</h3><p>${esc(actions[t.category])}</p><p class="muted">${t.count} unresolved · ${t.overdue} aged 14+ days · ${t.accounts} affected accounts · oldest ${t.oldest} days</p><details><summary>Supporting feedback (${t.count})</summary>${t.items.map(f=>`<p class="muted evidence">${esc(name(f.customer))} · ${esc(f.date)} · ${esc(f.status)}: ${esc(f.body)}</p>`).join('')}</details></article>`).join(''):'<p class="empty">No unresolved feedback in this period.</p>'}</section><section class="card insight-section"><h2>Accounts requiring follow-up</h2><p class="muted">Priority is based on observed feedback, not a predicted churn probability.</p>${table(['Account','Unresolved','Aged 14+ days','Oldest (days)','Priority score'],s.accounts.map(a=>[esc(a.customer.name),a.count,a.overdue,a.oldest,a.score]))}</section>`;
}
function reconciliationView(){
  if(!cloudMode||!history)return '';
  const rows=reconciliationRows(data.customers,history.subscriptions,history.events,today());
  const missing=rows.filter(r=>r.recorded===null), differences=rows.filter(r=>r.difference!==null&&r.difference!==0);
  return `<section class="card insight-section"><h2>Revenue reconciliation</h2><p class="muted">Compare current account values with the latest recorded subscription snapshot. No historical records are modified.</p><div class="grid history-grid">${card('Missing history',missing.length,'No recorded snapshot')}${card('Mismatched accounts',differences.length,'Recorded amount differs from current MRR')}</div>${table(['Account','Current MRR','Recorded MRR','Difference','Status'],rows.map(r=>[esc(r.customer.name),money(r.current),r.recorded===null?'—':money(r.recorded),r.difference===null?'—':money(r.difference),r.recorded===null?'No history':r.difference===0?'Matched':'Review']))}<p class="note">A missing snapshot is not the same as zero revenue. After migration 002, cloud customer changes append subscription events automatically. Earlier history remains unchanged. Review any remaining discrepancies with the database administrator.</p></section>`;
}

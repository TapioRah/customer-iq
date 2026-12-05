'use strict';
// Analytics are derived from workspace records, not fixed display values.
// All money is represented as integer euro cents.
function experienceStats(records, first, last) {
  const types=new Map(records.surveys.map(s=>[s.id,s.type]));
  const responses=records.responses.filter(r=>r.date>=first&&r.date<=last);
  const n=responses.filter(r=>types.get(r.survey)==='NPS'&&Number.isInteger(r.score)&&r.score>=0&&r.score<=10);
  const c=responses.filter(r=>types.get(r.survey)==='CSAT'&&Number.isInteger(r.score)&&r.score>=1&&r.score<=5);
  const promoters=n.filter(r=>r.score>=9).length, passives=n.filter(r=>r.score>=7&&r.score<=8).length, detractors=n.length-promoters-passives;
  const satisfied=c.filter(r=>r.score>=4).length;
  const feedback=records.feedback.filter(r=>r.date>=first&&r.date<=last);
  return {n:n.length,c:c.length,promoters,passives,detractors,satisfied,nps:n.length?100*(promoters-detractors)/n.length:null,csat:c.length?100*satisfied/c.length:null,feedback,closed:feedback.filter(f=>f.status==='Closed').length,csatCounts:[1,2,3,4,5].map(i=>[String(i),c.filter(r=>r.score===i).length])};
}
function snapshotAt(subscriptions, events, date) {
  const end=Date.parse(date+'T00:00:00Z')+86400000;
  const latest=new Map();
  for(const e of events){const ts=Date.parse(e.effective_at);if(!Number.isFinite(ts)||ts>=end)continue;const prev=latest.get(e.subscription_id);if(!prev||ts>Date.parse(prev.effective_at))latest.set(e.subscription_id,e);}
  const accounts=new Map();
  for(const s of subscriptions){const e=latest.get(s.id);if(!e)continue;const amount=e.status==='Active'?Number(e.monthly_amount_cents):0;accounts.set(s.customer_id,(accounts.get(s.customer_id)||0)+amount);}
  return accounts;
}
function revenueStats(subscriptions,events,startDate,endDate){
  const start=snapshotAt(subscriptions,events,startDate),end=snapshotAt(subscriptions,events,endDate);
  const sum=m=>[...m.values()].reduce((a,b)=>a+b,0);
  const opening=sum(start),closing=sum(end);let expansion=0,contraction=0,lost=0,newMrr=0,lostAccounts=0,cohort=0;
  for(const key of new Set([...start.keys(),...end.keys()])){const a=start.get(key)||0,b=end.get(key)||0;if(a>0){cohort++;if(b===0){lost+=a;lostAccounts++;}else if(b>a)expansion+=b-a;else contraction+=a-b;}else if(b>0)newMrr+=b;}
  return {opening,closing,expansion,contraction,lost,newMrr,cohort,lostAccounts,nrr:opening?100*(opening+expansion-contraction-lost)/opening:null,grr:opening?100*(opening-contraction-lost)/opening:null,churn:cohort?100*lostAccounts/cohort:null,covered:new Set(subscriptions.filter(s=>events.some(e=>e.subscription_id===s.id&&Date.parse(e.effective_at)<Date.parse(endDate+'T00:00:00Z')+86400000)).map(s=>s.customer_id)).size};
}
const pct=x=>x===null?'—':x.toFixed(1)+'%';
function metricDelta(a,b,unit){if(a===null||b===null)return 'No comparable prior responses';const d=a-b;return `${d>=0?'+':''}${d.toFixed(1)} ${unit} vs previous period`;}
function analyticsView(){
  const s=experienceStats(data,dateAgo(period-1),today()), prev=experienceStats(data,dateAgo(2*period-1),dateAgo(period));
  const rate=s.feedback.length?100*s.closed/s.feedback.length:null;
  const buckets=Array.from({length:6},(_,i)=>{const a=Math.floor(i*period/6),b=Math.floor((i+1)*period/6);const first=dateAgo(period-1-a),last=dateAgo(period-b);return {first,last,...experienceStats(data,first,last)};});
  const max=Math.max(1,...buckets.map(b=>b.feedback.length));
  const topicRows=cats.map(c=>{const f=s.feedback.filter(x=>x.category===c);return [c,f.length,f.filter(x=>x.status!=='Closed').length];}).sort((a,b)=>b[2]-a[2]);
  return heading('Customer analytics','Compare customer experience across reporting periods.',periodControl())+`<div class="grid">${card('Net Promoter Score',s.nps===null?'—':s.nps.toFixed(1),metricDelta(s.nps,prev.nps,'points'))}${card('Customer satisfaction',pct(s.csat),metricDelta(s.csat,prev.csat,'pp'))}${card('Feedback received',s.feedback.length,`${prev.feedback.length} in previous period`)}${card('Feedback closed',pct(rate),`${s.closed} of ${s.feedback.length} records`)}</div>
  <div class="two"><section class="card"><h2>NPS distribution</h2><p class="muted">${s.n} valid scores · promoters 9–10 · passives 7–8 · detractors 0–6</p>${bars([['Promoters',s.promoters],['Passives',s.passives],['Detractors',s.detractors]])}</section><section class="card"><h2>CSAT score distribution</h2><p class="muted">${s.c} valid scores · satisfied = 4 or 5</p>${bars(s.csatCounts)}</section></div>
  <section class="card"><h2>Feedback activity</h2><div class="chart">${buckets.map(b=>`<div class="chart-col"><b>${b.feedback.length}</b><div class="column"><span style="height:${b.feedback.length/max*100}%"></span></div>${b.first.slice(5)}</div>`).join('')}</div>${table(['Interval (UTC)','NPS','CSAT','Feedback'],buckets.map(b=>[`${b.first} – ${b.last}`,b.nps===null?'—':b.nps.toFixed(1),pct(b.csat),b.feedback.length]))}</section>
  <section class="card"><h2>Feedback by topic</h2>${table(['Topic','Received','Unresolved'],topicRows)}</section><p class="note">Closed share reflects current status of feedback received within the selected period, not historical closure speed. Missing scores display as unavailable.</p>`;
}
function revenueView(){
  const m=metrics(),active=data.customers.filter(c=>c.status==='Active');
  const hist=cloudMode&&history&&history.events.length?revenueStats(history.subscriptions,history.events,dateAgo(period),today()):null;
  const corrections=history?.events?.filter(e=>e.source==='reconciliation'&&Date.parse(e.effective_at)>=Date.parse(dateAgo(period-1)+'T00:00:00Z')&&Date.parse(e.effective_at)<Date.parse(today()+'T00:00:00Z')+86400000).length||0;
  const trend=hist?Array.from({length:6},(_,i)=>{const d=dateAgo(Math.round(period*(5-i)/5));return [d,[...snapshotAt(history.subscriptions,history.events,d).values()].reduce((a,b)=>a+b,0)];}):[];
  const max=Math.max(1,...trend.map(t=>t[1]));
  return heading('Revenue','Current recurring revenue and recorded subscription history.',periodControl())+`<div class="grid">${card('Current MRR',money(m.mrr),'Active customer records')}${card('ARR run rate',money(m.mrr*12),'Current MRR × 12')}${card('Active accounts',active.length,'Current customer records')}${card('Historical coverage',hist?`${hist.covered}/${data.customers.length}`:'—','Accounts with recorded events')}</div>`+
  (hist?`<section class="card"><h2>Recorded subscription history</h2>${corrections?`<p class="note">${corrections} baseline correction event(s) in this period. Revenue movements may reflect reconciliation, not actual sales or churn.</p>`:''}<p class="muted">Opening: ${dateAgo(period)} · Closing: ${today()} · EUR · UTC end-of-day snapshots</p><div class="grid history-grid">${card('Historical closing MRR',money(hist.closing),'From recorded subscription events')}${card('Net revenue retention (NRR)',pct(hist.nrr),'Opening paying cohort')}${card('Gross revenue retention (GRR)',pct(hist.grr),'Excludes expansion')}${card('Customer churn',pct(hist.churn),`${hist.lostAccounts} lost / ${hist.cohort} opening paying accounts`)}</div><div class="chart">${trend.map(([d,v])=>`<div class="chart-col"><b>${money(v)}</b><div class="column"><span style="height:${v/max*100}%"></span></div>${d.slice(5)}</div>`).join('')}</div>${table(['Movement','MRR change'],[['Opening MRR',money(hist.opening)],['New / reactivated',money(hist.newMrr)],['Expansion',money(hist.expansion)],['Contraction',money(-hist.contraction)],['Lost / churned',money(-hist.lost)],['Closing MRR',money(hist.closing)]])}</section><p class="note">History covers recorded events only; accounts with no earlier event are treated as absent from the opening cohort. New/reactivated combines both movements. Changes between snapshots may cancel out. Cloud customer changes create subscription events after database migration 002. Reconciliation events establish a current baseline; periods containing those events may include data corrections rather than business movements. Earlier history is not reconstructed. These are recurring run rates, not recognised revenue.</p>`:'<p class="note">No recorded subscription history is available in this view. Local mode shows current customer records only. In cloud mode, verify the demonstration dataset has been loaded.</p>')+
  `<section class="card"><h2>Current recurring revenue by account</h2>${table(['Account','Monthly amount','Share of MRR'],[...active].sort((a,b)=>b.mrr-a.mrr).map(c=>[esc(c.name),money(c.mrr),m.mrr?(100*c.mrr/m.mrr).toFixed(1)+'%':'—']))}</section>`+reconciliationView();
}

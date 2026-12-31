/* Anonymous website event ingestion. No customer data or secret keys. */
const endpoint='https://lkrhjkwesgkzenuokqzj.supabase.co/rest/v1/mano_web_events';
const key="sb_publishable_4fV0Yx5lZBFQbRRa1xvVog_DwD43ifp";
const uuid=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const safe=/^[a-zA-Z0-9_-]{1,64}$/;
const product=/^[a-zA-Z0-9|._ -]{0,130}$/;
module.exports=async(req,res)=>{
 res.setHeader('Cache-Control','no-store');
 if(req.method!=='POST')return res.status(405).json({error:'POST required'});
 if(req.headers.origin&&req.headers.origin!=='https://'+req.headers.host)return res.status(403).json({error:'Wrong origin'});
 const b=req.body||{};
 if(typeof b!=='object'||!uuid.test(b.event_id||'')||!uuid.test(b.visit_id||'')||!safe.test(b.source||'')||!product.test(b.product_key||'')||!['visit','product_view','whatsapp_click'].includes(b.event_type)||!['','product','demo','finance','cart','general','support'].includes(b.intent)||!['home','catalogue','product','comparison','cart','offers','other'].includes(b.page))return res.status(400).json({error:'Invalid event'});
 const row={event_id:b.event_id,visit_id:b.visit_id,event_type:b.event_type,source:b.source,product_key:b.product_key||'',intent:b.intent,page:b.page,browser_id:uuid.test(b.browser_id||'')?b.browser_id:null,channel:process.env.VERCEL_ENV==='production'?'production':'preview'};
 try{const r=await fetch(endpoint,{method:'POST',headers:{apikey:key,'Content-Type':'application/json',Prefer:'return=minimal'},body:JSON.stringify(row)});if(r.ok||r.status===409)return res.status(204).end();return res.status(502).json({error:'Event not stored'})}catch{return res.status(503).json({error:'Event service unavailable'})}
};
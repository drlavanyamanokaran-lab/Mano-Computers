const {randomBytes,createHash}=require('node:crypto');
const base='https://lkrhjkwesgkzenuokqzj.supabase.co/rest/v1/',key='sb_publishable_4fV0Yx5lZBFQbRRa1xvVog_DwD43ifp';
const text=(v,n)=>typeof v==='string'?v.trim().slice(0,n):'';
const hash=s=>createHash('sha256').update(s).digest('hex');
const write=(table,row)=>fetch(base+table,{method:'POST',headers:{apikey:key,'Content-Type':'application/json',Prefer:'return=minimal'},body:JSON.stringify(row),signal:AbortSignal.timeout(6000)});
module.exports=async(req,res)=>{
 res.setHeader('Cache-Control','no-store');if(req.method!=='POST')return res.status(405).json({error:'POST required'});
 if(req.headers.origin!=='https://'+req.headers.host)return res.status(403).json({error:'Wrong origin'});
 const b=req.body||{};if(!b||typeof b!=='object'||Array.isArray(b))return res.status(400).json({error:'Invalid request'});
 try{
 if(b.action==='optout'){const token=text(b.token,64);if(!/^[a-f0-9]{64}$/.test(token))return res.status(400).json({error:'Invalid preference code'});let r=await write('mano_privacy_requests',{preference_hash:hash(token)});if(!r.ok)throw Error();return res.status(200).json({ok:true});}
 if(b.action!=='register')return res.status(400).json({error:'Invalid request'});
 if(b.website)return res.status(400).json({error:'Request not accepted'});
 const name=text(b.name,100),mobile=text(b.mobile,25).replace(/[\s()-]/g,'').replace(/^\+91/,''),email=text(b.email,254),category=text(b.category,60),brand=text(b.brand,50),product_key=text(b.product_key,130),budget=text(b.budget,25),request_type=text(b.request_type,30),requirement=text(b.requirement,1000),source=text(b.source,64)||'direct';
 if(!name||!/^[6-9]\d{9}$/.test(mobile)||email&&!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)||!['club','price-alert','shortlist','finder','demo','quote','finance','exchange','business'].includes(request_type)||!['','under-30000','30000-50000','50000-75000','75000-100000','over-100000'].includes(budget)||!/^[a-zA-Z0-9_-]{1,64}$/.test(source)||b.contact_consent!==true)return res.status(400).json({error:'Enter your name, valid Indian mobile number and contact permission.'});
 const token=randomBytes(32).toString('hex');
 const r=await write('mano_customer_requests',{name,mobile,email,category,brand,product_key,budget,request_type,requirement,source,contact_consent:true,marketing_opt_in:b.marketing_opt_in===true,preference_hash:hash(token)});
 if(!r.ok)throw Error();return res.status(201).json({ok:true,token});
 }catch{return res.status(503).json({error:'We could not save your request. Please try again or contact our showroom.'})}
};
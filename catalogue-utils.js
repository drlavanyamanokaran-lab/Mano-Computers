/* Shared catalogue search and exact-model routing. */
(function(root){
 const norm=s=>String(s??'').normalize('NFKC').toLowerCase().replace(/[^a-z0-9]+/g,' ').trim();
 const compact=s=>norm(s).replace(/ /g,'');
 const category=s=>/^gaming( laptops)?$/i.test(s||'')?'Gaming laptops':s;
 const models=p=>{const raw=p.model.split(/\s*\/\s*/);return [p.model,...raw,...raw.map(x=>x.replace(new RegExp('^'+p.brand+'\\s+','i'),'')),...raw.map(x=>x.replace(/^Victus\s+/i,''))];};
 function resolve(items,query){
   let p=new URLSearchParams(query),brand=p.get('brand')||'',sku=p.get('model')||'';
   // Recover links where a shared URL encodes the parameter separator.
   if(!sku){const m=brand.match(/^([^&]+)&model=(.+)$/i);if(m){brand=m[1];sku=m[2];}}
   if(!sku)return null;
   const candidates=items.filter(x=>(!brand||norm(x.brand)===norm(brand))&&models(x).some(m=>compact(m)===compact(sku)));
   return candidates.length===1?candidates[0]:null;
 }
 function link(p){return 'product.html?brand='+encodeURIComponent(p.brand)+'&model='+encodeURIComponent(p.model)}
 function matches(p,q){const n=norm(q);if(!n)return true;const hay=norm([p.brand,p.name,p.model,category(p.category),...Object.values(p.specs||{})].join(' '));return n.split(' ').every(t=>hay.includes(t))||compact(hay).includes(compact(n));}
 function group(p,g){const c=category(p.category)||'',s=[p.name,...Object.values(p.specs||{})].join(' ');switch(g){case 'laptops':return /laptop|chromebook|convertible/i.test(c);case 'desktops':return /desktop|all-in-one/i.test(c);case 'gaming':return c==='Gaming laptops';case 'printers':return /printer|scanner|laser|ecotank|a3 colour|a3 mono/i.test(c);case 'monitors':return /monitor/i.test(c);case 'ai':return /ryzen ai|core ultra|snapdragon x/i.test(s);default:return true;}}
 root.ManoQA={norm,compact,category,resolve,link,matches,group};
})(typeof window==='undefined'?globalThis:window);

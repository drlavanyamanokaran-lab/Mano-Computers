-- REVIEW ONLY: do not run against production until the preview is approved.
-- Website public fields only. Existing CRM tables remain private.
create table if not exists public.mano_website_products (
 id text primary key, product jsonb not null check (jsonb_typeof(product)='object')
);
alter table public.mano_website_products enable row level security;
revoke all on public.mano_website_products from anon, authenticated;
grant select,insert,update on public.mano_website_products to service_role;
-- Atomic CRM capture via service role, never callable from the public browser.
create or replace function public.mano_website_enquiry(p_name text,p_mobile text,p_requirement text)
returns void language plpgsql security invoker set search_path='' as $$
declare cid uuid;
begin
 insert into public.crm_customers(customer_type,customer_name,mobile)
 values ('individual',p_name,p_mobile) returning id into cid;
 insert into public.crm_enquiries(customer_id,enquiry_source,source_detail,product_category,customer_requirement,status)
 values(cid,'Other','Mano website','Other',p_requirement,'New');
end $$;
revoke all on function public.mano_website_enquiry(text,text,text) from PUBLIC,anon,authenticated;
grant execute on function public.mano_website_enquiry(text,text,text) to service_role;

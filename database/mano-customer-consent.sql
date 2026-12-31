-- Production migrations applied through Supabase; reference for maintenance only.

create table public.mano_customer_requests (
 id uuid primary key default gen_random_uuid(),
 created_at timestamptz not null default now(),
 name text not null check (length(btrim(name)) between 1 and 100),
 mobile text not null check (mobile ~ '^[6-9][0-9]{9}$'),
 email text not null default '' check (length(email)<=254),
 category text not null default '' check(length(category)<=60),
 brand text not null default '' check(length(brand)<=50),
 product_key text not null default '' check(length(product_key)<=130),
 budget text not null default '' check(budget in ('','under-30000','30000-50000','50000-75000','75000-100000','over-100000')),
 request_type text not null check(request_type in ('club','price-alert','shortlist','finder','demo','quote','finance','exchange','business')),
 requirement text not null default '' check(length(requirement)<=1000),
 source text not null default 'direct' check(source ~ '^[a-zA-Z0-9_-]{1,64}$'),
 contact_consent boolean not null check(contact_consent),
 marketing_opt_in boolean not null default false,
 consent_version text not null default '2027-01-v1' check(consent_version='2027-01-v1'),
 preference_hash text not null check(preference_hash ~ '^[a-f0-9]{64}$'),
 opted_out_at timestamptz,
 verified_at timestamptz,
 owner_id uuid references auth.users(id),
 status text not null default 'new' check(status in ('new','contacted','quoted','visited','sold','lost')),
 next_followup date,
 notes text not null default '' check(length(notes)<=2000)
);
alter table public.mano_customer_requests enable row level security;
revoke all on public.mano_customer_requests from public,anon,authenticated;
grant insert (name,mobile,email,category,brand,product_key,budget,request_type,requirement,source,contact_consent,marketing_opt_in,preference_hash) on public.mano_customer_requests to anon,authenticated;
grant select (id,created_at,name,mobile,email,category,brand,product_key,budget,request_type,requirement,source,contact_consent,marketing_opt_in,consent_version,opted_out_at,verified_at,owner_id,status,next_followup,notes) on public.mano_customer_requests to authenticated;
grant update (owner_id,status,next_followup,notes,verified_at,opted_out_at) on public.mano_customer_requests to authenticated;
grant delete on public.mano_customer_requests to authenticated;
create policy customer_submit on public.mano_customer_requests for insert to anon,authenticated with check (contact_consent and owner_id is null and status='new' and verified_at is null and opted_out_at is null);
create policy customer_read on public.mano_customer_requests for select to authenticated using ((select mano_private.portal_role())='admin' or ((select mano_private.portal_role())='staff' and owner_id=(select auth.uid())));
create policy customer_edit on public.mano_customer_requests for update to authenticated using ((select mano_private.portal_role())='admin' or ((select mano_private.portal_role())='staff' and owner_id=(select auth.uid()))) with check ((select mano_private.portal_role())='admin' or ((select mano_private.portal_role())='staff' and owner_id=(select auth.uid())));
create policy customer_remove on public.mano_customer_requests for delete to authenticated using ((select mano_private.portal_role())='admin');
create index mano_customer_owner_idx on public.mano_customer_requests(owner_id,created_at desc);
create index mano_customer_mobile_idx on public.mano_customer_requests(mobile,created_at desc);
create unique index mano_customer_preference_idx on public.mano_customer_requests(preference_hash);
create table public.mano_privacy_requests (id uuid primary key default gen_random_uuid(), preference_hash text not null check(preference_hash ~ '^[a-f0-9]{64}$'), received_at timestamptz not null default now());
alter table public.mano_privacy_requests enable row level security;
revoke all on public.mano_privacy_requests from public,anon,authenticated;
grant insert(preference_hash) on public.mano_privacy_requests to anon,authenticated;
create policy privacy_submit on public.mano_privacy_requests for insert to anon,authenticated with check(true);
create function mano_private.customer_optout() returns trigger language plpgsql security definer set search_path='' as $$
begin
 update public.mano_customer_requests set opted_out_at=coalesce(opted_out_at,now())
 where mobile=(select mobile from public.mano_customer_requests where preference_hash=new.preference_hash);
 return null;
end $$;
revoke all on function mano_private.customer_optout() from public,anon,authenticated;
create trigger customer_optout before insert on public.mano_privacy_requests for each row execute function mano_private.customer_optout();
create function mano_private.customer_protect() returns trigger language plpgsql set search_path='' as $$
begin
 if old.opted_out_at is not null then new.opted_out_at=old.opted_out_at; end if;
 if new.verified_at is not null and old.verified_at is not null then new.verified_at=old.verified_at; end if;
 return new;
end $$;
revoke all on function mano_private.customer_protect() from public,anon,authenticated;
create trigger customer_protect before update on public.mano_customer_requests for each row execute function mano_private.customer_protect();
alter table public.mano_sales_outcomes add column customer_request_id uuid references public.mano_customer_requests(id) on delete set null;
create index mano_sales_customer_idx on public.mano_sales_outcomes(customer_request_id);
alter table public.mano_web_events add column browser_id uuid;


create table mano_private.customer_suppression (mobile text primary key, opted_out_at timestamptz not null default now());
revoke all on mano_private.customer_suppression from public,anon,authenticated;
alter table mano_private.customer_suppression enable row level security;
create function mano_private.customer_on_optout() returns trigger language plpgsql security definer set search_path='' as $$
begin
 insert into mano_private.customer_suppression(mobile,opted_out_at) values(new.mobile,new.opted_out_at) on conflict(mobile) do nothing;
 update public.mano_customer_requests set opted_out_at=new.opted_out_at where mobile=new.mobile and id<>new.id and opted_out_at is null;
 return new;
end $$;
revoke all on function mano_private.customer_on_optout() from public,anon,authenticated;
create trigger customer_on_optout after update of opted_out_at on public.mano_customer_requests for each row when (old.opted_out_at is null and new.opted_out_at is not null) execute function mano_private.customer_on_optout();
create function mano_private.customer_before_submit() returns trigger language plpgsql security definer set search_path='' as $$
begin
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext(new.mobile));
 if (select count(*) from public.mano_customer_requests where mobile=new.mobile and created_at>now()-interval '1 hour')>=8 then raise exception 'Please contact the showroom for further requests'; end if;
 select s.opted_out_at into new.opted_out_at from mano_private.customer_suppression s where s.mobile=new.mobile;
 return new;
end $$;
revoke all on function mano_private.customer_before_submit() from public,anon,authenticated;
create trigger customer_before_submit before insert on public.mano_customer_requests for each row execute function mano_private.customer_before_submit();
alter policy customer_submit on public.mano_customer_requests with check (contact_consent and owner_id is null and status='new' and verified_at is null);

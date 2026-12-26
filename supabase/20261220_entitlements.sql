-- Kids Money monetization foundation: direct one-time sales via Lynk.id.
create table if not exists public.entitlements (
  user_id uuid primary key references auth.users(id) on delete cascade,
  status text not null default 'expired' check (status in ('trialing', 'premium', 'expired', 'revoked')),
  trial_started_at timestamptz,
  premium_granted_at timestamptz,
  purchase_ref text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.entitlements enable row level security;
drop policy if exists "users read own entitlement" on public.entitlements;
create policy "users read own entitlement" on public.entitlements
  for select using (user_id = auth.uid());

drop policy if exists "users create own trial" on public.entitlements;
create policy "users create own entitlement" on public.entitlements
  for insert with check (user_id = auth.uid() and status = 'expired');

create or replace function public.get_or_create_entitlement()
returns public.entitlements
language plpgsql
security invoker
set search_path = public
as $$
declare
  result public.entitlements;
begin
  if auth.uid() is null then raise exception 'login_required'; end if;
  insert into public.entitlements(user_id, status)
  values (auth.uid(), 'expired')
  on conflict (user_id) do nothing;
  select * into result from public.entitlements where user_id = auth.uid();
  return result;
end;
$$;

revoke all on function public.get_or_create_entitlement() from public;
grant execute on function public.get_or_create_entitlement() to authenticated;

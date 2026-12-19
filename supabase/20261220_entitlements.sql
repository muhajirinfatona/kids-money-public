-- Kids Money monetization foundation: server-side trial and lifetime entitlement.
create table if not exists public.entitlements (
  user_id uuid primary key references auth.users(id) on delete cascade,
  status text not null default 'trialing' check (status in ('trialing', 'premium', 'expired', 'revoked')),
  trial_started_at timestamptz not null default now(),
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
create policy "users create own trial" on public.entitlements
  for insert with check (user_id = auth.uid() and status = 'trialing');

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
  insert into public.entitlements(user_id)
  values (auth.uid())
  on conflict (user_id) do nothing;
  select * into result from public.entitlements where user_id = auth.uid();
  if result.status = 'trialing' and result.trial_started_at + interval '3 days' <= now() then
    update public.entitlements
    set status = 'expired', updated_at = now()
    where user_id = auth.uid() and status = 'trialing'
    returning * into result;
  end if;
  return result;
end;
$$;

revoke all on function public.get_or_create_entitlement() from public;
grant execute on function public.get_or_create_entitlement() to authenticated;

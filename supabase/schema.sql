-- Kids Money production schema
-- Apply with Supabase migrations. All money values are integer rupiah.

create table if not exists public.children (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 80),
  age_group text not null default '5_7' check (age_group in ('5_7', '8_10', '11_13', '14_plus')),
  avatar text not null default '🙂' check (char_length(avatar) between 1 and 16),
  created_at timestamptz not null default now()
);

create table if not exists public.wallets (
  id uuid primary key default gen_random_uuid(),
  child_id uuid not null references public.children(id) on delete cascade,
  wallet_type text not null check (wallet_type in ('spend', 'save', 'share')),
  balance bigint not null default 0 check (balance >= 0),
  updated_at timestamptz not null default now(),
  unique (child_id, wallet_type)
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  child_id uuid not null references public.children(id) on delete cascade,
  description text not null check (char_length(trim(description)) between 1 and 240),
  amount bigint not null check (amount > 0),
  wallet_type text not null check (wallet_type in ('spend', 'save', 'share')),
  type text not null check (type in ('income', 'expense')),
  category text not null default 'other',
  created_at timestamptz not null default now()
);

create table if not exists public.savings_goals (
  id uuid primary key default gen_random_uuid(),
  child_id uuid not null references public.children(id) on delete cascade,
  title text not null check (char_length(trim(title)) between 1 and 120),
  current_amount bigint not null default 0 check (current_amount >= 0),
  target_amount bigint not null check (target_amount > 0),
  created_at timestamptz not null default now()
);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  child_id uuid not null references public.children(id) on delete cascade,
  title text not null check (char_length(trim(title)) between 1 and 120),
  reward_amount bigint not null check (reward_amount > 0),
  status text not null default 'active' check (status in ('active', 'waitingApproval', 'completed')),
  created_at timestamptz not null default now()
);

alter table public.children enable row level security;
alter table public.wallets enable row level security;
alter table public.transactions enable row level security;
alter table public.savings_goals enable row level security;
alter table public.tasks enable row level security;

create or replace function public.owns_child(p_child_id uuid)
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (select 1 from public.children where id = p_child_id and user_id = auth.uid());
$$;

revoke all on function public.owns_child(uuid) from public;
grant execute on function public.owns_child(uuid) to authenticated;

drop policy if exists "parents manage own children" on public.children;
create policy "parents manage own children" on public.children
  for all using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "parents manage child wallets" on public.wallets;
create policy "parents manage child wallets" on public.wallets
  for all using (public.owns_child(child_id)) with check (public.owns_child(child_id));

drop policy if exists "parents manage child transactions" on public.transactions;
create policy "parents manage child transactions" on public.transactions
  for all using (public.owns_child(child_id)) with check (public.owns_child(child_id));

drop policy if exists "parents manage child goals" on public.savings_goals;
create policy "parents manage child goals" on public.savings_goals
  for all using (public.owns_child(child_id)) with check (public.owns_child(child_id));

drop policy if exists "parents manage child tasks" on public.tasks;
create policy "parents manage child tasks" on public.tasks
  for all using (public.owns_child(child_id)) with check (public.owns_child(child_id));

create or replace function public.seed_child_wallets()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.wallets(child_id, wallet_type)
  values (new.id, 'spend'), (new.id, 'save'), (new.id, 'share')
  on conflict (child_id, wallet_type) do nothing;
  return new;
end;
$$;

drop trigger if exists on_child_created on public.children;
create trigger on_child_created after insert on public.children
for each row execute function public.seed_child_wallets();

create or replace function public.record_transaction(
  p_child_id uuid, p_type text, p_amount numeric, p_wallet_type text, p_description text
) returns void language plpgsql security definer set search_path = public
as $$
declare
  current_balance bigint;
begin
  if not public.owns_child(p_child_id) then raise exception 'child_not_owned'; end if;
  if p_type not in ('income', 'expense') then raise exception 'invalid_transaction_type'; end if;
  if p_wallet_type not in ('spend', 'save', 'share') then raise exception 'invalid_wallet_type'; end if;
  if p_amount is null or p_amount <= 0 or p_amount <> trunc(p_amount) then raise exception 'invalid_amount'; end if;
  if p_description is null or char_length(trim(p_description)) = 0 then raise exception 'invalid_description'; end if;

  select balance into current_balance from public.wallets
  where child_id = p_child_id and wallet_type = p_wallet_type for update;
  if current_balance is null then raise exception 'wallet_not_found'; end if;
  if p_type = 'expense' and current_balance < p_amount then raise exception 'insufficient_balance'; end if;

  insert into public.transactions(child_id, type, amount, wallet_type, category, description)
  values (p_child_id, p_type, p_amount::bigint, p_wallet_type, 'other', left(trim(p_description), 240));

  update public.wallets
  set balance = current_balance + case when p_type = 'income' then p_amount::bigint else -p_amount::bigint end,
      updated_at = now()
  where child_id = p_child_id and wallet_type = p_wallet_type;
end;
$$;

revoke all on function public.record_transaction(uuid, text, numeric, text, text) from public;
grant execute on function public.record_transaction(uuid, text, numeric, text, text) to authenticated;

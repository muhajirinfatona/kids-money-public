-- Align an existing Kids Money Supabase project with the Flutter data contract.
-- This migration is safe for projects that have either the legacy or aligned columns.

alter table if exists public.wallets add column if not exists updated_at timestamptz not null default now();
alter table if exists public.transactions add column if not exists wallet_type text;

-- Copy legacy transaction wallet values only when the legacy column exists.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'transactions' and column_name = 'wallet'
  ) then
    execute 'update public.transactions set wallet_type = wallet where wallet_type is null and wallet is not null';
  end if;
end $$;

alter table if exists public.transactions drop constraint if exists transactions_wallet_check;
alter table if exists public.transactions drop column if exists wallet;
alter table if exists public.transactions add column if not exists category text not null default 'other';
alter table if exists public.transactions alter column wallet_type set not null;
alter table if exists public.transactions add constraint transactions_wallet_type_check check (wallet_type in ('spend', 'save', 'share'));

alter table if exists public.tasks add column if not exists reward_amount bigint;

do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'tasks' and column_name = 'reward'
  ) then
    execute 'update public.tasks set reward_amount = reward where reward_amount is null and reward is not null';
  end if;
end $$;

alter table if exists public.tasks drop column if exists reward;
alter table if exists public.tasks alter column reward_amount set not null;
alter table if exists public.tasks add constraint tasks_reward_amount_check check (reward_amount > 0);

create or replace function public.owns_child(p_child_id uuid)
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (select 1 from public.children where id = p_child_id and user_id = auth.uid());
$$;

revoke all on function public.owns_child(uuid) from public;
grant execute on function public.owns_child(uuid) to authenticated;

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

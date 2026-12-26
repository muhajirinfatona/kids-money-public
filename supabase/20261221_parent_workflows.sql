-- Parent workflows: approve task rewards and contribute from save wallet to a goal.
create or replace function public.submit_task(p_task_id uuid)
returns void language plpgsql security definer set search_path = public
as $$
begin
  update public.tasks t
  set status = 'waitingApproval'
  where t.id = p_task_id
    and public.owns_child(t.child_id)
    and t.status = 'active';
  if not found then raise exception 'task_not_active'; end if;
end;
$$;

create or replace function public.approve_task(p_task_id uuid)
returns void language plpgsql security definer set search_path = public
as $$
declare
  task_row public.tasks%rowtype;
begin
  select * into task_row from public.tasks where id = p_task_id and public.owns_child(child_id) for update;
  if task_row.id is null then raise exception 'task_not_found'; end if;
  if task_row.status <> 'waitingApproval' then raise exception 'task_not_waiting_approval'; end if;
  perform public.record_transaction(task_row.child_id, 'income', task_row.reward_amount, 'spend', 'Reward misi: ' || task_row.title);
  update public.tasks set status = 'completed' where id = p_task_id;
end;
$$;

create or replace function public.contribute_to_goal(p_goal_id uuid, p_amount numeric)
returns void language plpgsql security definer set search_path = public
as $$
declare
goal_row public.savings_goals%rowtype;
current_balance bigint;
new_amount bigint;
begin
  if p_amount is null or p_amount <= 0 or p_amount <> trunc(p_amount) then raise exception 'invalid_amount'; end if;
  select * into goal_row from public.savings_goals where id = p_goal_id and public.owns_child(child_id) for update;
  if goal_row.id is null then raise exception 'goal_not_found'; end if;
  select balance into current_balance from public.wallets where child_id = goal_row.child_id and wallet_type = 'save' for update;
  if current_balance < p_amount then raise exception 'insufficient_balance'; end if;
  new_amount := least(goal_row.target_amount, goal_row.current_amount + p_amount::bigint);
  if new_amount = goal_row.current_amount then raise exception 'goal_complete'; end if;
  update public.wallets set balance = balance - (new_amount - goal_row.current_amount), updated_at = now() where child_id = goal_row.child_id and wallet_type = 'save';
  update public.savings_goals set current_amount = new_amount where id = p_goal_id;
  insert into public.transactions(child_id, description, amount, wallet_type, type, category)
  values (goal_row.child_id, 'Kontribusi target: ' || goal_row.title, new_amount - goal_row.current_amount, 'save', 'expense', 'saving_goal');
end;
$$;

revoke all on function public.submit_task(uuid) from public;
revoke all on function public.approve_task(uuid) from public;
revoke all on function public.contribute_to_goal(uuid, numeric) from public;
grant execute on function public.submit_task(uuid) to authenticated;
grant execute on function public.approve_task(uuid) to authenticated;
grant execute on function public.contribute_to_goal(uuid, numeric) to authenticated;

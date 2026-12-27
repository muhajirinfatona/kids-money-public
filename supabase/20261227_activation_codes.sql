-- Kids Money: Sistem Kode Aktivasi (1 Kode = 1 Keluarga)
-- Jalankan SQL ini di Supabase SQL Editor project Kids Money (gcgxouridqlydvklhyjt).

create table if not exists public.activation_codes (
  code text primary key,
  is_used boolean not null default false,
  used_by uuid references auth.users(id) on delete set null,
  used_at timestamptz,
  notes text,
  created_at timestamptz not null default now()
);

alter table public.activation_codes enable row level security;

-- Tidak ada policy SELECT/INSERT/UPDATE untuk client agar daftar kode tidak bisa dilihat publik.

-- 1. Cek apakah kode aktivasi valid dan belum dipakai (dipanggil saat Daftar sebelum signUp).
create or replace function public.check_activation_code(p_code text)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_code text;
  v_valid boolean := false;
begin
  v_code := upper(trim(coalesce(p_code, '')));
  if v_code = '' then
    return false;
  end if;

  select exists (
    select 1
    from public.activation_codes
    where upper(trim(code)) = v_code
      and is_used = false
  ) into v_valid;

  return coalesce(v_valid, false);
end;
$$;

revoke all on function public.check_activation_code(text) from public;
grant execute on function public.check_activation_code(text) to anon, authenticated;

-- 2. Tandai kode terpakai dan aktifkan entitlement keluarga (dipanggil saat session aktif).
create or replace function public.redeem_activation_code(p_code text)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_code text;
  v_uid uuid;
begin
  v_uid := auth.uid();
  if v_uid is null then
    return false;
  end if;

  v_code := upper(trim(coalesce(p_code, '')));
  if v_code = '' then
    return false;
  end if;

  update public.activation_codes
  set is_used = true,
      used_by = v_uid,
      used_at = now()
  where upper(trim(code)) = v_code
    and (is_used = false or used_by = v_uid);

  if not found then
    return false;
  end if;

  insert into public.entitlements (user_id, status, premium_granted_at, purchase_ref)
  values (v_uid, 'premium', now(), v_code)
  on conflict (user_id) do update
    set status = 'premium',
        premium_granted_at = coalesce(public.entitlements.premium_granted_at, now()),
        purchase_ref = excluded.purchase_ref,
        updated_at = now();

  return true;
end;
$$;

revoke all on function public.redeem_activation_code(text) from public;
grant execute on function public.redeem_activation_code(text) to authenticated;

-- 3. Otomatis kunci kode saat user baru mendaftar (meskipun verifikasi email aktif).
create or replace function public.consume_activation_code_on_signup()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_code text;
begin
  v_code := upper(trim(coalesce(new.raw_user_meta_data->>'activation_code', '')));
  if v_code <> '' then
    update public.activation_codes
    set is_used = true,
        used_by = new.id,
        used_at = now()
    where upper(trim(code)) = v_code
      and is_used = false;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_consume_activation_code_on_signup on auth.users;
create trigger trg_consume_activation_code_on_signup
  after insert on auth.users
  for each row execute function public.consume_activation_code_on_signup();

-- Contoh menambah kode aktivasi baru (ganti / tambah sesuai pembeli Anda):
-- insert into public.activation_codes (code, notes) values
--   ('KM-2026-0001', 'Pembeli #1'),
--   ('KM-2026-0002', 'Pembeli #2'),
--   ('KM-2026-0003', 'Pembeli #3')
-- on conflict (code) do nothing;

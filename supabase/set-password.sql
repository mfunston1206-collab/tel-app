-- TEL: mật khẩu nhân viên do CEO quản lý (mục Phân quyền).
-- Chạy 1 lần trong Supabase → SQL Editor → New query → dán toàn bộ → Run. Chạy lại cũng không sao.
-- Chỉ tài khoản CEO (email chủ) gọi được các hàm này; danh sách mật khẩu mặc định chỉ CEO đọc được.

create table if not exists tel.default_pw (uid uuid primary key, pw text not null, updated_at timestamptz not null default now());
alter table tel.default_pw enable row level security;   -- không có policy: chỉ đọc/ghi qua các hàm bên dưới
revoke all on tel.default_pw from public, anon, authenticated;

-- Đặt mật khẩu cho một tài khoản
create or replace function tel.set_user_password(target uuid, new_password text) returns void
language plpgsql security definer set search_path = tel, extensions, pg_temp as $$
begin
  if tel.role() is distinct from 'ceo' then raise exception 'Chi CEO duoc dat mat khau'; end if;
  if length(coalesce(new_password, '')) < 6 then raise exception 'Mat khau toi thieu 6 ky tu'; end if;
  update auth.users set encrypted_password = extensions.crypt(new_password, extensions.gen_salt('bf')), updated_at = now() where id = target;
  if not found then raise exception 'Khong tim thay tai khoan'; end if;
end $$;

-- Danh sách mật khẩu mặc định (CEO xem)
create or replace function tel.list_default_pw() returns table(uid uuid, pw text)
language plpgsql security definer set search_path = tel, pg_temp as $$
begin
  if tel.role() is distinct from 'ceo' then raise exception 'Chi CEO'; end if;
  return query select d.uid, d.pw from tel.default_pw d;
end $$;

-- Lưu mật khẩu mặc định cho một người (không đổi mật khẩu hiện tại của họ)
create or replace function tel.save_default_pw(target uuid, new_password text) returns void
language plpgsql security definer set search_path = tel, pg_temp as $$
begin
  if tel.role() is distinct from 'ceo' then raise exception 'Chi CEO'; end if;
  if length(coalesce(new_password, '')) < 6 then raise exception 'Mat khau toi thieu 6 ky tu'; end if;
  insert into tel.default_pw(uid, pw, updated_at) values (target, new_password, now())
  on conflict (uid) do update set pw = excluded.pw, updated_at = now();
end $$;

-- Đưa mật khẩu của một người về mật khẩu mặc định
create or replace function tel.reset_to_default_pw(target uuid) returns void
language plpgsql security definer set search_path = tel, extensions, pg_temp as $$
declare p text;
begin
  if tel.role() is distinct from 'ceo' then raise exception 'Chi CEO'; end if;
  select d.pw into p from tel.default_pw d where d.uid = target;
  if p is null then raise exception 'Chua co mat khau mac dinh'; end if;
  perform tel.set_user_password(target, p);
end $$;

revoke all on function tel.set_user_password(uuid, text), tel.list_default_pw(), tel.save_default_pw(uuid, text), tel.reset_to_default_pw(uuid) from public, anon;
grant execute on function tel.set_user_password(uuid, text), tel.list_default_pw(), tel.save_default_pw(uuid, text), tel.reset_to_default_pw(uuid) to authenticated;

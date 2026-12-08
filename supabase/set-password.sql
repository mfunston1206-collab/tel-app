-- TEL: cho phép CEO đặt lại mật khẩu cho nhân viên ngay trong app (mục Phân quyền).
-- Chạy 1 lần trong Supabase → SQL Editor → Run. Chỉ tài khoản CEO (email chủ) gọi được.
create or replace function tel.set_user_password(target uuid, new_password text) returns void
language plpgsql security definer set search_path = tel, extensions, pg_temp as $$
begin
  if tel.role() is distinct from 'ceo' then raise exception 'Chỉ CEO được đặt lại mật khẩu'; end if;
  if length(coalesce(new_password, '')) < 6 then raise exception 'Mật khẩu tối thiểu 6 ký tự'; end if;
  update auth.users set encrypted_password = extensions.crypt(new_password, extensions.gen_salt('bf')), updated_at = now() where id = target;
  if not found then raise exception 'Không tìm thấy tài khoản'; end if;
end $$;
revoke all on function tel.set_user_password(uuid, text) from public, anon;
grant execute on function tel.set_user_password(uuid, text) to authenticated;

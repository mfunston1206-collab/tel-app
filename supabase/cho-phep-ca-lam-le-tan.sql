-- TEL: cho phép lưu ca làm của lễ tân (t/<uid>/shifts). Chạy 1 lần: Supabase → SQL Editor → Run.
alter table tel.docs drop constraint if exists docs_known_groups;
alter table tel.docs add constraint docs_known_groups check (
  col in ('teachers','holidays','pay','people','joins','names','students','fees','classes','lessons')
  or col ~ '^t/[A-Za-z0-9_-]+/(classes|lessons|bills|shifts)$'
  or col ~ '^slips/[A-Za-z0-9_-]+/months$'
);

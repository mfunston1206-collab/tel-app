-- TEL: cho phép lưu ca làm lễ tân (t/<uid>/shifts) và sổ tư vấn (t/crm/leads). Chạy 1 lần: Supabase → SQL Editor → Run.
alter table tel.docs drop constraint if exists docs_known_groups;
alter table tel.docs add constraint docs_known_groups check (
  col in ('teachers','holidays','pay','people','joins','names','students','fees','classes','lessons')
  or col ~ '^t/[A-Za-z0-9_-]+/(classes|lessons|bills|shifts|leads)$'
  or col ~ '^slips/[A-Za-z0-9_-]+/months$'
);

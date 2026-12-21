-- Run as postgres against a disposable local Supabase database after migration.
-- Example: psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f supabase/checks/verify_schema.sql
-- All fixtures and changes are rolled back on success. On error, disconnect
-- to roll back the open transaction.
begin;

insert into auth.users (id, email) values
  ('10000000-0000-4000-8000-000000000001', 'people-memory-test-a@example.invalid'),
  ('10000000-0000-4000-8000-000000000002', 'people-memory-test-b@example.invalid');

set local role authenticated;
select set_config('request.jwt.claim.sub', '10000000-0000-4000-8000-000000000001', true);
select set_config('request.jwt.claims', '{"sub":"10000000-0000-4000-8000-000000000001","role":"authenticated"}', true);

insert into public.people (id, display_name) values
  ('20000000-0000-4000-8000-000000000001', 'Fictional Anna'),
  ('20000000-0000-4000-8000-000000000002', 'Fictional Bea');
insert into public.interactions (id, person_id, occurred_at, summary) values
  ('30000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', now(), 'Discussed gardening');
insert into public.memories (id, person_id, interaction_id, kind, value) values
  ('40000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001',
   '30000000-0000-4000-8000-000000000001', 'birthday', '{"month":2,"day":29}');
insert into public.follow_ups (person_id, interaction_id, title) values
  ('20000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', 'Ask about gardening');

do $$
begin
  begin
    insert into public.memories (person_id, kind, value)
      values ('20000000-0000-4000-8000-000000000001', 'birthday', '{"month":2,"day":30}');
    raise exception 'Invalid date was accepted';
  exception when check_violation then null;
  end;
  begin
    insert into public.memories (person_id, interaction_id, kind, value)
      values ('20000000-0000-4000-8000-000000000002', '30000000-0000-4000-8000-000000000001', 'note', '{"text":"Test"}');
    raise exception 'Cross-person interaction was accepted';
  exception when foreign_key_violation then null;
  end;
end;
$$;

select set_config('request.jwt.claim.sub', '10000000-0000-4000-8000-000000000002', true);
select set_config('request.jwt.claims', '{"sub":"10000000-0000-4000-8000-000000000002","role":"authenticated"}', true);
do $$
begin
  if exists (select from public.people) or exists (select from public.memories)
     or exists (select from public.interactions) or exists (select from public.follow_ups) then
    raise exception 'Cross-owner read succeeded';
  end if;
  update public.memories set source_text = 'Unauthorized' where id = '40000000-0000-4000-8000-000000000001';
  if found then raise exception 'Cross-owner update succeeded'; end if;
  delete from public.people where id = '20000000-0000-4000-8000-000000000001';
  if found then raise exception 'Cross-owner delete succeeded'; end if;
  begin
    insert into public.memories (person_id, kind, value)
      values ('20000000-0000-4000-8000-000000000001', 'note', '{"text":"Test"}');
    raise exception 'Cross-owner link was accepted';
  exception when foreign_key_violation then null;
  end;
  begin
    insert into public.people (owner_id, display_name)
      values ('10000000-0000-4000-8000-000000000001', 'Unauthorized');
    raise exception 'Cross-owner insert succeeded';
  exception when insufficient_privilege then null;
  end;
end;
$$;

select set_config('request.jwt.claim.sub', '10000000-0000-4000-8000-000000000001', true);
select set_config('request.jwt.claims', '{"sub":"10000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
delete from public.interactions where id = '30000000-0000-4000-8000-000000000001';
do $$
begin
  if not exists (select from public.memories where id = '40000000-0000-4000-8000-000000000001' and interaction_id is null)
     or not exists (select from public.follow_ups where interaction_id is null) then
    raise exception 'Interaction unlink failed';
  end if;
end;
$$;
delete from public.people where id = '20000000-0000-4000-8000-000000000001';
do $$
begin
  if exists (select from public.memories) or exists (select from public.follow_ups) then
    raise exception 'Person cascade failed';
  end if;
end;
$$;

reset role;
set local role anon;
do $$
begin
  begin
    perform 1 from public.people;
    raise exception 'Anonymous read was allowed';
  exception when insufficient_privilege then null;
  end;
end;
$$;
rollback;

-- Supabase Postgres. Apply to a fresh project through the migration workflow.
create table public.people (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  display_name text not null check (length(trim(display_name)) between 1 and 200),
  context text,
  contact jsonb not null default '{}'::jsonb check (jsonb_typeof(contact) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (owner_id, id)
);

create table public.interactions (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  person_id uuid not null,
  occurred_at timestamptz not null,
  kind text not null default 'other' check (kind in ('in_person','call','message','email','other')),
  summary text not null check (length(trim(summary)) > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (owner_id, person_id) references public.people(owner_id, id) on delete cascade,
  unique (owner_id, person_id, id)
);

-- Birthday and annual dates may omit the year. Validate against a leap year
-- when the year is unknown so February 29 remains representable.
create function public.valid_memory_value(kind text, value jsonb)
returns boolean language plpgsql immutable set search_path = '' as $$
declare
  y integer := 2000;
  m integer;
  d integer;
begin
  if jsonb_typeof(value) is distinct from 'object' then return false; end if;
  if kind in ('birthday', 'important_date') then
    if coalesce(value->>'month', '') !~ '^[0-9]{1,2}$'
       or coalesce(value->>'day', '') !~ '^[0-9]{1,2}$' then return false; end if;
    if jsonb_typeof(value->'month') <> 'number' or jsonb_typeof(value->'day') <> 'number' then return false; end if;
    if value ? 'year' then
      if jsonb_typeof(value->'year') <> 'number' or coalesce(value->>'year', '') !~ '^[0-9]{4}$' then return false; end if;
      y := (value->>'year')::integer;
      if y < 1 then return false; end if;
    end if;
    m := (value->>'month')::integer;
    d := (value->>'day')::integer;
    perform make_date(y, m, d);
    return true;
  elsif kind = 'favorite' then
    return coalesce(jsonb_typeof(value->'topic') = 'string' and length(trim(value->>'topic')) > 0
      and jsonb_typeof(value->'text') = 'string' and length(trim(value->>'text')) > 0, false);
  elsif kind in ('fact', 'note', 'church_context') then
    return coalesce(jsonb_typeof(value->'text') = 'string' and length(trim(value->>'text')) > 0, false);
  end if;
  return false;
exception when datetime_field_overflow or invalid_text_representation then
  return false;
end;
$$;

create table public.memories (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  person_id uuid not null,
  interaction_id uuid,
  kind text not null check (kind in ('birthday','important_date','favorite','fact','note','church_context')),
  value jsonb not null check (public.valid_memory_value(kind, value)),
  source_text text,
  perspective text not null default 'unspecified' check (perspective in ('volunteered','observation','interpretation','unspecified')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (owner_id, person_id) references public.people(owner_id, id) on delete cascade,
  foreign key (owner_id, person_id, interaction_id)
    references public.interactions(owner_id, person_id, id) on delete set null (interaction_id)
);

create table public.follow_ups (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  person_id uuid not null,
  interaction_id uuid,
  title text not null check (length(trim(title)) between 1 and 500),
  due_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (owner_id, person_id) references public.people(owner_id, id) on delete cascade,
  foreign key (owner_id, person_id, interaction_id)
    references public.interactions(owner_id, person_id, id) on delete set null (interaction_id)
);

create index interactions_person_time_idx on public.interactions(owner_id, person_id, occurred_at desc);
create index memories_person_kind_idx on public.memories(owner_id, person_id, kind);
create index memories_interaction_idx on public.memories(owner_id, person_id, interaction_id) where interaction_id is not null;
create index follow_ups_person_idx on public.follow_ups(owner_id, person_id);
create index follow_ups_interaction_idx on public.follow_ups(owner_id, person_id, interaction_id) where interaction_id is not null;
create index follow_ups_open_due_idx on public.follow_ups(owner_id, due_at) where completed_at is null;

create function public.touch_owned_row()
returns trigger language plpgsql set search_path = '' as $$
begin
  if new.id is distinct from old.id or new.owner_id is distinct from old.owner_id
     or new.created_at is distinct from old.created_at then
    raise exception 'id, owner_id and created_at are immutable';
  end if;
  new.updated_at := now();
  return new;
end;
$$;

do $$
declare t text;
begin
  foreach t in array array['people','interactions','memories','follow_ups'] loop
    execute format('create trigger touch_owned_row before update on public.%I for each row execute function public.touch_owned_row()', t);
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from public, anon, authenticated', t);
    execute format('grant select, insert, update, delete on table public.%I to authenticated', t);
    execute format('create policy owner_select on public.%I for select to authenticated using ((select auth.uid()) = owner_id)', t);
    execute format('create policy owner_insert on public.%I for insert to authenticated with check ((select auth.uid()) = owner_id)', t);
    execute format('create policy owner_update on public.%I for update to authenticated using ((select auth.uid()) = owner_id) with check ((select auth.uid()) = owner_id)', t);
    execute format('create policy owner_delete on public.%I for delete to authenticated using ((select auth.uid()) = owner_id)', t);
  end loop;
end;
$$;

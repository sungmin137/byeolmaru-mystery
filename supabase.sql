-- 별마루 산장 살인사건: 실시간 공유용 테이블
create table if not exists public.mm_room (
  room text primary key check (room ~ '^[0-9]{3,6}$'),
  phase int not null default 0 check (phase between 0 and 6),
  updated_at timestamptz not null default now()
);
create table if not exists public.mm_shared (
  room text not null check (room ~ '^[0-9]{3,6}$'),
  clue text not null check (clue ~ '^[cit][0-9]{1,2}$'),
  seat int not null check (seat between 1 and 10),
  created_at timestamptz not null default now(),
  primary key (room, clue)
);
alter table public.mm_room enable row level security;
alter table public.mm_shared enable row level security;
drop policy if exists mm_room_read on public.mm_room;
drop policy if exists mm_room_insert on public.mm_room;
drop policy if exists mm_room_update on public.mm_room;
drop policy if exists mm_shared_read on public.mm_shared;
drop policy if exists mm_shared_insert on public.mm_shared;
create policy mm_room_read on public.mm_room for select to anon using (true);
create policy mm_room_insert on public.mm_room for insert to anon with check (true);
create policy mm_room_update on public.mm_room for update to anon using (true) with check (true);
create policy mm_shared_read on public.mm_shared for select to anon using (true);
create policy mm_shared_insert on public.mm_shared for insert to anon with check (true);
grant select, insert, update on public.mm_room to anon;
grant select, insert on public.mm_shared to anon;
do $$ begin
  alter publication supabase_realtime add table public.mm_room;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.mm_shared;
exception when duplicate_object then null; end $$;
select 'ok' as result, (select count(*) from pg_publication_tables where pubname='supabase_realtime' and tablename like 'mm_%') as realtime_tables;

-- 각자 폰으로 투표하기
create table if not exists public.mm_votes (
  room text not null check (room ~ '^[0-9]{3,6}$'),
  round int not null check (round in (1,2)),
  seat int not null check (seat between 1 and 10),
  target int not null check (target between 0 and 9),
  created_at timestamptz not null default now(),
  primary key (room, round, seat)
);
alter table public.mm_votes enable row level security;
drop policy if exists mm_votes_read on public.mm_votes;
drop policy if exists mm_votes_insert on public.mm_votes;
create policy mm_votes_read on public.mm_votes for select to anon using (true);
create policy mm_votes_insert on public.mm_votes for insert to anon with check (true);
grant select, insert on public.mm_votes to anon;
do $$ begin
  alter publication supabase_realtime add table public.mm_votes;
exception when duplicate_object then null; end $$;
select 'ok' as result;

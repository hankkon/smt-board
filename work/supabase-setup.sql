-- SMT 客服工作看板（多人版）Supabase 建表
-- 用法：Supabase 專案 → SQL Editor → New query → 貼上全部 → Run
-- 最後一行的 Email 改成管理者自己的 Email（小寫）再執行

create table if not exists public.members (
  email text primary key,
  name  text not null default '',
  role  text not null default 'member' check (role in ('member','admin'))
);

create table if not exists public.board_docs (
  col text not null,
  id  text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (col, id)
);

-- 目前登入者在名單裡的權限（沒在名單 = null）
create or replace function public.my_role() returns text
language sql stable security definer set search_path = public as $$
  select role from public.members where email = lower(auth.jwt() ->> 'email')
$$;

alter table public.members    enable row level security;
alter table public.board_docs enable row level security;

drop policy if exists members_read  on public.members;
drop policy if exists members_admin on public.members;
create policy members_read  on public.members for select to authenticated using (public.my_role() is not null);
create policy members_admin on public.members for all    to authenticated using (public.my_role() = 'admin') with check (public.my_role() = 'admin');

drop policy if exists docs_rw on public.board_docs;
create policy docs_rw on public.board_docs for all to authenticated
  using (public.my_role() is not null) with check (public.my_role() is not null);

-- 即時同步
alter table public.board_docs replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.board_docs;
exception when duplicate_object then null; end $$;

-- 第一位管理者（改成你的 Email、名字）
insert into public.members (email, name, role) values ('your.email@example.com', 'Ian', 'admin')
on conflict (email) do update set role = 'admin', name = excluded.name;

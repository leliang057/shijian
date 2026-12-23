-- 诗间 v5.9.0：账号云端诗笺、会员状态与匿名访问统计
-- 此 SQL 已在项目 ccrddvrcjzmkhjbcgttn 执行。

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table if not exists public.user_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  membership_status text not null default 'regular' check (membership_status in ('regular','member')),
  membership_updated_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.user_profiles enable row level security;
drop policy if exists "Users can read their own profile" on public.user_profiles;
create policy "Users can read their own profile" on public.user_profiles
  for select to authenticated using ((select auth.uid()) = user_id);
grant select on public.user_profiles to authenticated;

create table if not exists public.user_poem_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{"daily":{},"records":[]}'::jsonb,
  updated_at timestamptz not null default now(),
  constraint user_poem_data_payload_object check (jsonb_typeof(payload) = 'object')
);
alter table public.user_poem_data enable row level security;
drop policy if exists "Users can read own poem data" on public.user_poem_data;
create policy "Users can read own poem data" on public.user_poem_data
  for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "Users can create own poem data" on public.user_poem_data;
create policy "Users can create own poem data" on public.user_poem_data
  for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "Users can update own poem data" on public.user_poem_data;
create policy "Users can update own poem data" on public.user_poem_data
  for update to authenticated using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
grant select, insert, update on public.user_poem_data to authenticated;

create table if not exists public.site_analytics (
  id bigint generated always as identity primary key,
  visitor_id uuid not null,
  user_id uuid references auth.users(id) on delete set null,
  event_name text not null check (event_name in ('page_view','daily_active')),
  page_path text not null default '/',
  created_at timestamptz not null default now()
);
create index if not exists site_analytics_created_at_idx on public.site_analytics(created_at desc);
create index if not exists site_analytics_visitor_created_idx on public.site_analytics(visitor_id, created_at desc);
alter table public.site_analytics enable row level security;
drop policy if exists "Anonymous visitors can record anonymous analytics" on public.site_analytics;
create policy "Anonymous visitors can record anonymous analytics" on public.site_analytics
  for insert to anon with check (user_id is null and event_name in ('page_view','daily_active'));
drop policy if exists "Signed-in visitors can record own analytics" on public.site_analytics;
create policy "Signed-in visitors can record own analytics" on public.site_analytics
  for insert to authenticated with check (user_id = (select auth.uid()) and event_name in ('page_view','daily_active'));
revoke all on public.site_analytics from anon, authenticated;
grant insert on public.site_analytics to anon, authenticated;

create or replace function private.handle_new_user_profile()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.user_profiles(user_id) values (new.id)
  on conflict (user_id) do nothing;
  return new;
end;
$$;
revoke all on function private.handle_new_user_profile() from public, anon, authenticated;
drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile after insert on auth.users
for each row execute function private.handle_new_user_profile();

insert into public.user_profiles(user_id)
select id from auth.users on conflict (user_id) do nothing;

-- 管理员手动授予会员时使用（先核对邮箱及账号身份）：
-- update public.user_profiles
-- set membership_status='member', membership_updated_at=now(), updated_at=now()
-- where user_id=(select id from auth.users where lower(email)=lower('替换为邮箱'));

-- 后台统计：按日查看访问量、独立访客、游客与登录用户
-- select date_trunc('day', created_at)::date as day,
--   count(*) filter (where event_name='page_view') as page_views,
--   count(distinct visitor_id) filter (where event_name='page_view') as unique_visitors,
--   count(distinct visitor_id) filter (where event_name='page_view' and user_id is null) as guest_visitors,
--   count(distinct user_id) filter (where event_name='page_view' and user_id is not null) as signed_in_users
-- from public.site_analytics group by 1 order by 1 desc;

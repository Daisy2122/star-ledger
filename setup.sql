-- Supabase: open "SQL Editor" > "New query", paste everything below, click Run.
create table expenses(
  id uuid primary key default gen_random_uuid(),
  d date not null, c text not null, s text default '',
  a numeric(12,2) not null, n text default '',
  by_name text not null, by_id uuid default auth.uid(),
  created_at timestamptz default now());
create table ledger_config(id int primary key, data jsonb not null default '{}');
alter table expenses enable row level security;
alter table ledger_config enable row level security;
create policy "team access" on expenses for all to authenticated using (true) with check (true);
create policy "team access" on ledger_config for all to authenticated using (true) with check (true);

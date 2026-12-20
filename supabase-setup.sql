-- Run in Supabase Dashboard -> SQL Editor -> New query.
-- Each signed-in account can access only its own library rows.
create extension if not exists pgcrypto;

create table if not exists public.books (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 title text not null, author text not null, category text,
 kind text not null check (kind in ('physical','digital')),
 quantity integer not null default 1 check (quantity >= 1),
 pdf_url text, created_at timestamptz not null default now(),
 constraint books_owner_id_id_unique unique(owner_id,id)
);
create table if not exists public.members (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 name text not null, phone text, email text, created_at timestamptz not null default now(),
 constraint members_owner_id_id_unique unique(owner_id,id)
);
create table if not exists public.loans (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 book_id uuid not null, member_id uuid not null,
 loaned_at date not null default current_date, returned_at timestamptz,
 created_at timestamptz not null default now(),
 constraint loans_book_same_owner_fk foreign key(owner_id,book_id) references public.books(owner_id,id) on delete cascade,
 constraint loans_member_same_owner_fk foreign key(owner_id,member_id) references public.members(owner_id,id) on delete cascade
);
create index if not exists books_owner_idx on public.books(owner_id);
create index if not exists members_owner_idx on public.members(owner_id);
create index if not exists loans_owner_idx on public.loans(owner_id);
alter table public.books enable row level security;
alter table public.members enable row level security;
alter table public.loans enable row level security;
drop policy if exists "Each user manages their own books" on public.books;
create policy "Each user manages their own books" on public.books for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
drop policy if exists "Each user manages their own members" on public.members;
create policy "Each user manages their own members" on public.members for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
drop policy if exists "Each user manages their own loans" on public.loans;
create policy "Each user manages their own loans" on public.loans for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
grant usage on schema public to authenticated;
revoke all on table public.books,public.members,public.loans from anon;
revoke all on table public.books,public.members,public.loans from authenticated;
grant select,insert,update,delete on table public.books,public.members,public.loans to authenticated;

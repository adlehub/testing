-- Soultakers: usernames and the Contact form.
-- Paste all of this into Supabase > SQL Editor > New query, then tap Run.
-- It is safe to run more than once.

create extension if not exists pgcrypto with schema extensions;

----------------------------------------------------------------------
-- 1. Usernames: one per account, no duplicates (ignoring capitals),
--    and some names reserved so nobody can sign up with them.
----------------------------------------------------------------------

create table if not exists public.usernames (
  user_id  uuid primary key references auth.users (id) on delete cascade,
  username text not null
);
create unique index if not exists usernames_unique_lower
  on public.usernames (lower(username));
alter table public.usernames enable row level security;  -- no website access

create table if not exists public.reserved_usernames (
  username text primary key
);
alter table public.reserved_usernames enable row level security;  -- no website access
insert into public.reserved_usernames (username)
values ('adle'), ('lightbringer'), ('soultaker'), ('soultakers')
on conflict do nothing;

-- Runs whenever a new account is created. If the username is missing,
-- badly formed, reserved or already taken, the sign-up is refused.
create or replace function public.claim_username()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  wanted text := trim(new.raw_user_meta_data ->> 'username');
begin
  if wanted is null or wanted !~ '^[A-Za-z0-9_]{3,20}$' then
    raise exception 'USERNAME_INVALID';
  end if;
  if exists (select 1 from public.reserved_usernames r
             where r.username = lower(wanted)) then
    raise exception 'USERNAME_TAKEN';
  end if;
  insert into public.usernames (user_id, username) values (new.id, wanted);
  return new;
exception
  when unique_violation then
    raise exception 'USERNAME_TAKEN';
end;
$$;

drop trigger if exists claim_username on auth.users;
create trigger claim_username
  after insert on auth.users
  for each row execute function public.claim_username();

-- Add accounts that existed before this setup (e.g. Testing1).
insert into public.usernames (user_id, username)
select u.id, trim(u.raw_user_meta_data ->> 'username')
from auth.users u
where coalesce(trim(u.raw_user_meta_data ->> 'username'), '') <> ''
  and not exists (select 1 from public.usernames n where n.user_id = u.id)
  and not exists (select 1 from public.usernames n
                  where lower(n.username) = lower(trim(u.raw_user_meta_data ->> 'username')))
on conflict do nothing;

-- Lets the sign-up page say "that username is taken" before submitting.
create or replace function public.username_available(p_username text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select trim(p_username) ~ '^[A-Za-z0-9_]{3,20}$'
     and not exists (select 1 from public.reserved_usernames r
                     where r.username = lower(trim(p_username)))
     and not exists (select 1 from public.usernames n
                     where lower(n.username) = lower(trim(p_username)));
$$;
revoke all on function public.username_available(text) from public;
grant execute on function public.username_available(text) to anon, authenticated;

----------------------------------------------------------------------
-- 2. Contact messages.
----------------------------------------------------------------------

create table if not exists public.contact_messages (
  id            bigint generated always as identity primary key,
  created_at    timestamptz not null default now(),
  verified      boolean not null default false,  -- true = username and password checked
  user_id       uuid references auth.users (id) on delete set null,
  username      text,
  first_name    text check (char_length(first_name) <= 100),
  last_name     text check (char_length(last_name) <= 100),
  email         text check (char_length(email) <= 254),  -- account email if verified
  subject       text not null check (char_length(subject) between 1 and 200),
  message       text not null check (char_length(message) between 1 and 5000)
);
alter table public.contact_messages enable row level security;  -- no website access

-- Wrong-password tries, to stop people guessing passwords through the form.
create table if not exists public.contact_failed_checks (
  id         bigint generated always as identity primary key,
  username   text not null,
  created_at timestamptz not null default now()
);
alter table public.contact_failed_checks enable row level security;  -- no website access

-- The only way the website can send a message. For account holders it
-- checks the username and password (without logging them in) and records
-- the account it belongs to. Returns 'sent', 'wrong' or 'too_many'.
create or replace function public.send_contact_message(
  p_has_account boolean,
  p_first_name  text,
  p_last_name   text,
  p_email       text,
  p_username    text,
  p_password    text,
  p_subject     text,
  p_message     text
)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  found_id    uuid;
  found_name  text;
  found_email text;
begin
  delete from public.contact_failed_checks where created_at < now() - interval '1 day';

  if p_has_account then
    if (select count(*) from public.contact_failed_checks f
        where lower(f.username) = lower(trim(p_username))
          and f.created_at > now() - interval '15 minutes') >= 5 then
      return 'too_many';
    end if;

    select u.id, n.username, u.email
      into found_id, found_name, found_email
      from public.usernames n
      join auth.users u on u.id = n.user_id
     where lower(n.username) = lower(trim(p_username))
       and u.encrypted_password is not null
       and u.encrypted_password = extensions.crypt(p_password, u.encrypted_password);

    if found_id is null then
      insert into public.contact_failed_checks (username)
      values (left(trim(coalesce(p_username, '')), 50));
      return 'wrong';
    end if;

    insert into public.contact_messages
      (verified, user_id, username, email, subject, message)
    values
      (true, found_id, found_name, found_email, trim(p_subject), trim(p_message));
  else
    insert into public.contact_messages
      (verified, first_name, last_name, email, subject, message)
    values
      (false, trim(p_first_name), trim(p_last_name), trim(p_email),
       trim(p_subject), trim(p_message));
  end if;

  return 'sent';
end;
$$;
revoke all on function public.send_contact_message(boolean, text, text, text, text, text, text, text) from public;
grant execute on function public.send_contact_message(boolean, text, text, text, text, text, text, text) to anon, authenticated;

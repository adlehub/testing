-- Soultakers: table for Contact page messages.
-- Paste all of this into Supabase > SQL Editor > New query, then tap Run.
-- It is safe to run more than once.

create table if not exists public.contact_messages (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  verified   boolean not null default false,  -- true = sent while logged in
  user_id    uuid references auth.users (id) on delete set null,
  username   text check (char_length(username) <= 50),
  name       text check (char_length(name) <= 100),
  email      text check (char_length(email) <= 254),
  subject    text not null check (char_length(subject) between 1 and 200),
  message    text not null check (char_length(message) between 1 and 5000)
);

-- Row Level Security: the website can add messages but never read,
-- change or delete them. You read them in the Table Editor.
alter table public.contact_messages enable row level security;
grant insert on public.contact_messages to authenticated;

-- For now only logged-in players can send messages. Visitors who are
-- not logged in will be allowed once hCaptcha is set up.
drop policy if exists "Logged-in players can send messages" on public.contact_messages;
create policy "Logged-in players can send messages"
  on public.contact_messages for insert
  to authenticated
  with check (true);

-- The proof: whatever the browser sends, Supabase itself fills in who
-- sent it from their login, so nobody can pretend to be another player.
create or replace function public.contact_messages_fill_sender()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.created_at := now();
  new.user_id := auth.uid();
  new.verified := auth.uid() is not null;
  if new.verified then
    select u.raw_user_meta_data ->> 'username', u.email
      into new.username, new.email
      from auth.users u
     where u.id = auth.uid();
    new.name := null;
  else
    new.username := null;
  end if;
  return new;
end;
$$;

drop trigger if exists contact_messages_fill_sender on public.contact_messages;
create trigger contact_messages_fill_sender
  before insert on public.contact_messages
  for each row execute function public.contact_messages_fill_sender();

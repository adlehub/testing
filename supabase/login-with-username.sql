-- Soultakers: let players log in with their username as well as their email.
-- Run usernames-and-contact.sql first (it creates the usernames table).
-- Paste all of this into Supabase > SQL Editor > New query, then tap Run.
-- It is safe to run more than once.

-- Supabase logs people in by email. This looks up the email for a
-- username, but ONLY if the password is also right, so nobody can use it
-- to collect other players' emails. Wrong tries count towards the same
-- 5-tries-per-15-minutes limit as the Contact form.
-- Returns the email, null (wrong username or password) or 'too_many'.
create or replace function public.email_for_login(p_username text, p_password text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  found_email text;
begin
  if (select count(*) from public.contact_failed_checks f
      where lower(f.username) = lower(trim(p_username))
        and f.created_at > now() - interval '15 minutes') >= 5 then
    return 'too_many';
  end if;

  select u.email
    into found_email
    from public.usernames n
    join auth.users u on u.id = n.user_id
   where lower(n.username) = lower(trim(p_username))
     and u.encrypted_password is not null
     and u.encrypted_password = extensions.crypt(p_password, u.encrypted_password);

  if found_email is null then
    insert into public.contact_failed_checks (username)
    values (left(trim(coalesce(p_username, '')), 50));
  end if;

  return found_email;
end;
$$;
revoke all on function public.email_for_login(text, text) from public;
grant execute on function public.email_for_login(text, text) to anon, authenticated;

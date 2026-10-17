create extension if not exists pgcrypto with schema extensions;
create table public.recipes (
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id) on delete cascade,
 payload jsonb not null check(jsonb_typeof(payload)='object' and octet_length(payload::text)<1000000),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.recipe_members (
 recipe_id uuid references public.recipes(id) on delete cascade, user_id uuid references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(recipe_id,user_id)
);
create table public.recipe_gifts (
 id uuid primary key default gen_random_uuid(), recipe_id uuid not null references public.recipes(id) on delete cascade,
 sender_id uuid not null references auth.users(id) on delete cascade, recipient_id uuid references auth.users(id),
 recipient_email text, token_hash text not null unique, message text not null default '' check(length(message)<=2000),
 greeting_path text, expires_at timestamptz not null default now()+interval '7 days', accepted_at timestamptz, revoked_at timestamptz,
 created_at timestamptz not null default now()
);
create table public.recipe_messages (
 id uuid primary key default gen_random_uuid(), recipe_id uuid not null references public.recipes(id) on delete cascade,
 sender_id uuid not null references auth.users(id), body text not null check(length(body)<=4000), photo_path text, audio_path text,
 created_at timestamptz not null default now()
);
create table public.import_usage (user_id uuid references auth.users(id) on delete cascade, day date not null, count integer not null, primary key(user_id,day));
create index on public.recipes(owner_id);create index on public.recipe_members(user_id);create index on public.recipe_gifts(recipient_id);create index on public.recipe_messages(recipe_id,created_at);
create function public.owns_recipe(r uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.recipes where id=r and owner_id=auth.uid()) $$;
create function public.can_read_recipe(r uuid) returns boolean language sql stable security definer set search_path='' as $$ select public.owns_recipe(r) or exists(select 1 from public.recipe_members where recipe_id=r and user_id=auth.uid()) $$;
create function public.touch_recipe() returns trigger language plpgsql set search_path='' as $$ begin new.updated_at=now();return new;end $$;
create trigger recipe_updated before update on public.recipes for each row execute function public.touch_recipe();
alter table public.recipes enable row level security;alter table public.recipe_members enable row level security;alter table public.recipe_gifts enable row level security;alter table public.recipe_messages enable row level security;alter table public.import_usage enable row level security;
create policy recipe_read on public.recipes for select to authenticated using(public.can_read_recipe(id));
create policy recipe_create on public.recipes for insert to authenticated with check(owner_id=auth.uid());
create policy recipe_edit on public.recipes for update to authenticated using(owner_id=auth.uid()) with check(owner_id=auth.uid());
create policy recipe_delete on public.recipes for delete to authenticated using(owner_id=auth.uid());
create policy member_read on public.recipe_members for select to authenticated using(user_id=auth.uid() or public.owns_recipe(recipe_id));
create policy member_remove on public.recipe_members for delete to authenticated using(public.owns_recipe(recipe_id) or user_id=auth.uid());
create policy gift_read on public.recipe_gifts for select to authenticated using(sender_id=auth.uid() or recipient_id=auth.uid());
create policy message_read on public.recipe_messages for select to authenticated using(public.can_read_recipe(recipe_id));
create policy message_send on public.recipe_messages for insert to authenticated with check(sender_id=auth.uid() and public.can_read_recipe(recipe_id) and (photo_path is null or photo_path like 'recipes/'||recipe_id::text||'/'||auth.uid()::text||'/%') and (audio_path is null or audio_path like 'recipes/'||recipe_id::text||'/'||auth.uid()::text||'/%'));
create function public.create_recipe_gift(recipe uuid, recipient text default null, greeting text default '') returns jsonb language plpgsql security definer set search_path='' as $$
declare t text;g uuid;begin
 if not public.owns_recipe(recipe) then raise exception 'Only the recipe owner can gift it';end if;
 if length(greeting)>2000 then raise exception 'Greeting too long';end if;
 t=encode(extensions.gen_random_bytes(32),'hex');
 insert into public.recipe_gifts(recipe_id,sender_id,recipient_email,token_hash,message) values(recipe,auth.uid(),nullif(lower(trim(recipient)),''),encode(extensions.digest(t,'sha256'),'hex'),greeting) returning id into g;
 return jsonb_build_object('id',g,'token',t);end $$;
create function public.accept_recipe_gift(token text) returns uuid language plpgsql security definer set search_path='' as $$
declare g public.recipe_gifts;begin
 if auth.uid() is null then raise exception 'Sign in first';end if;
 select * into g from public.recipe_gifts where token_hash=encode(extensions.digest(token,'sha256'),'hex') for update;
 if g.id is null or g.revoked_at is not null or g.expires_at<now() then raise exception 'Invitation is invalid or expired';end if;
 if g.recipient_email is not null and (g.recipient_email<>lower(coalesce(auth.jwt()->>'email','')) or not exists(select 1 from auth.users where id=auth.uid() and email_confirmed_at is not null)) then raise exception 'This invitation is for another email';end if;
 if g.recipient_id is not null and g.recipient_id<>auth.uid() then raise exception 'Invitation already accepted';end if;
 insert into public.recipe_members(recipe_id,user_id) values(g.recipe_id,auth.uid()) on conflict do nothing;
 update public.recipe_gifts set recipient_id=auth.uid(),accepted_at=coalesce(accepted_at,now()) where id=g.id;
 return g.recipe_id;end $$;
create function public.set_gift_greeting(gift uuid, path text) returns void language plpgsql security definer set search_path='' as $$ begin
 if path not like 'gifts/'||gift::text||'/%' then raise exception 'Invalid greeting path';end if;
 update public.recipe_gifts set greeting_path=path where id=gift and sender_id=auth.uid();
 if not found then raise exception 'Gift not found';end if;end $$;
create function public.revoke_recipe_gift(gift uuid) returns void language plpgsql security definer set search_path='' as $$ declare g public.recipe_gifts;begin
 select * into g from public.recipe_gifts where id=gift and sender_id=auth.uid() for update;
 if g.id is null then raise exception 'Gift not found';end if;
 update public.recipe_gifts set revoked_at=now() where id=gift;
 if g.recipient_id is not null then delete from public.recipe_members where recipe_id=g.recipe_id and user_id=g.recipient_id;end if;end $$;
create function public.claim_recipe_import() returns boolean language plpgsql security definer set search_path='' as $$ declare c integer;begin
 if auth.uid() is null then raise exception 'Sign in first';end if;
 insert into public.import_usage(user_id,day,count) values(auth.uid(),current_date,1) on conflict(user_id,day) do update set count=public.import_usage.count+1 where public.import_usage.count<20 returning count into c;
 if c is null then raise exception 'Daily import limit reached';end if; return true;end $$;
create function public.media_recipe_id(path text) returns uuid language plpgsql immutable set search_path='' as $$ begin return split_part(path,'/',2)::uuid; exception when invalid_text_representation then return null;end $$;
create function public.can_read_media(path text) returns boolean language sql stable security definer set search_path='' as $$
 select case when split_part(path,'/',1)='recipes' then public.can_read_recipe(public.media_recipe_id(path))
 when split_part(path,'/',1)='gifts' then exists(select 1 from public.recipe_gifts where id=public.media_recipe_id(path) and revoked_at is null and (sender_id=auth.uid() or recipient_id=auth.uid())) else false end $$;
create function public.can_write_media(path text) returns boolean language sql stable security definer set search_path='' as $$
 select case when split_part(path,'/',1)='recipes' then split_part(path,'/',3)=auth.uid()::text and public.can_read_recipe(public.media_recipe_id(path))
 when split_part(path,'/',1)='gifts' then exists(select 1 from public.recipe_gifts where id=public.media_recipe_id(path) and sender_id=auth.uid() and revoked_at is null) else false end $$;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('recipe-media','recipe-media',false,10485760,array['image/jpeg','image/png','audio/mp4','audio/x-m4a','application/json']);
create policy media_read on storage.objects for select to authenticated using(bucket_id='recipe-media' and public.can_read_media(name));
create policy media_create on storage.objects for insert to authenticated with check(bucket_id='recipe-media' and public.can_write_media(name));
create policy media_delete on storage.objects for delete to authenticated using(bucket_id='recipe-media' and owner_id=auth.uid()::text);
revoke all on all functions in schema public from public,anon;
grant execute on function public.owns_recipe(uuid),public.can_read_recipe(uuid),public.can_read_media(text),public.can_write_media(text),public.media_recipe_id(text),public.create_recipe_gift(uuid,text,text),public.accept_recipe_gift(text),public.set_gift_greeting(uuid,text),public.revoke_recipe_gift(uuid),public.claim_recipe_import() to authenticated;
grant select,insert,update,delete on public.recipes to authenticated;
grant select,delete on public.recipe_members to authenticated;
grant select on public.recipe_gifts to authenticated;
grant select,insert on public.recipe_messages to authenticated;

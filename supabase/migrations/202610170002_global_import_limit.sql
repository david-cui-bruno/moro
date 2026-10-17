create table public.global_import_usage(day date primary key,count integer not null);
alter table public.global_import_usage enable row level security;
create or replace function public.claim_recipe_import() returns boolean language plpgsql security definer set search_path='' as $$ declare c integer;begin
 if auth.uid() is null then raise exception 'Sign in first';end if;
 insert into public.import_usage(user_id,day,count) values(auth.uid(),current_date,1) on conflict(user_id,day) do update set count=public.import_usage.count+1 where public.import_usage.count<20 returning count into c;
 if c is null then raise exception 'Daily import limit reached';end if;
 c=null;
 insert into public.global_import_usage(day,count) values(current_date,1) on conflict(day) do update set count=public.global_import_usage.count+1 where public.global_import_usage.count<100 returning count into c;
 if c is null then raise exception 'Project daily import limit reached';end if;
 return true;end $$;

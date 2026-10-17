-- Direct owner check also works for INSERT ... RETURNING in the inserting statement.
drop policy recipe_read on public.recipes;
create policy recipe_read on public.recipes for select to authenticated using(owner_id=auth.uid() or public.can_read_recipe(id));

-- Выполните целиком в Supabase: SQL Editor -> New query -> Run
create table public.reviews (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name text not null check (char_length(name) between 1 and 60),
  project text check (project is null or char_length(project) <= 80),
  text text not null check (char_length(text) between 10 and 1000),
  rating int not null check (rating between 1 and 5),
  status text not null default 'pending' check (status in ('pending','approved','rejected'))
);
alter table public.reviews enable row level security;

-- Любой посетитель может только отправить отзыв на проверку
create policy "visitors can submit" on public.reviews for insert to anon with check (status = 'pending');
-- Посетители видят только одобренные отзывы
create policy "visitors read approved" on public.reviews for select to anon using (status = 'approved');
-- Администратор (вошедший пользователь) управляет всеми отзывами
create policy "admin manages all" on public.reviews for all to authenticated using (true) with check (true);

grant insert, select on public.reviews to anon;
grant all on public.reviews to authenticated;
grant usage, select on all sequences in schema public to anon, authenticated;

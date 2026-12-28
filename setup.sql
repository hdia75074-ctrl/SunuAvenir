-- À exécuter une fois dans Supabase > SQL Editor
create table admins (email text primary key);
alter table admins enable row level security;
insert into admins values ('sunuavenir@gmail.com'); -- e-mail de l'administrateur, en minuscules

create function is_admin() returns boolean language sql security definer set search_path = public
as $$ select exists (select 1 from admins where email = auth.jwt()->>'email') $$;

create table evenements (id bigint generated always as identity primary key, created_at timestamptz default now(),
  titre text not null, date text default '', heure text default '', format text default '',
  intervenants text default '', description text default '', lien text default '', archive boolean not null default false);
create table equipe (id bigint generated always as identity primary key, created_at timestamptz default now(),
  nom text not null check (nom <> ''), fonction text default '', bio text default '', photo text default '');
create table ressources (id bigint generated always as identity primary key, created_at timestamptz default now(),
  titre text not null, cat text default '', texte text default '', lien text default '', source text default '', maj text default '');
create table videos (id bigint generated always as identity primary key, created_at timestamptz default now(),
  titre text not null, url text not null, description text default '');

do $$ declare t text; begin
  foreach t in array array['evenements','equipe','ressources','videos'] loop
    execute format('alter table %I enable row level security', t);
    execute format('create policy lecture on %I for select using (true)', t);
    execute format('create policy gestion on %I for all to authenticated using (is_admin()) with check (is_admin())', t);
  end loop;
end $$;

insert into storage.buckets (id, name, public) values ('photos', 'photos', true);
create policy photos_gestion on storage.objects for all to authenticated
  using (bucket_id = 'photos' and public.is_admin()) with check (bucket_id = 'photos' and public.is_admin());

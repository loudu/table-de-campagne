-- Table de campagne : base Supabase de la version autonome.
-- À coller une seule fois dans Supabase > SQL Editor > New query, puis « Run ».
-- AVANT : remplacez les DEUX occurrences de adresse-du-mj@exemple.fr par l'e-mail du MJ (en minuscules).

-- 1. Une seule table qui range tous les documents (fiches, lancers, scènes, PNJ, invités…)
create table if not exists public.docs (
  path  text primary key,          -- ex. pj/abc123, session/combat, invites/reli@exemple.fr
  col   text not null,             -- collection parente, ex. pj, session, mj/data/pnj
  owner text,
  t     bigint,
  data  jsonb not null default '{}'::jsonb
);
create index if not exists docs_col_t on public.docs (col, t);
alter table public.docs enable row level security;
-- Accès de la page à la table (les droits fins sont dans les règles plus bas).
-- Nécessaire : les nouveaux projets Supabase ne donnent plus ces droits automatiquement.
grant select, insert, update, delete on public.docs to authenticated;

-- 2. Qui est MJ, qui est invité
create or replace function public.mj() returns boolean
language sql stable as $$
  select lower(coalesce(auth.jwt() ->> 'email', '')) = any (array['adresse-du-mj@exemple.fr'])
$$;

grant execute on function public.mj() to authenticated;  -- la page demande « suis-je MJ ? »

create or replace function public.est_invite(e text) returns boolean
language sql stable security definer set search_path = public as $$
  select lower(e) = any (array['adresse-du-mj@exemple.fr'])
      or exists (select 1 from public.docs where path = 'invites/' || lower(e))
$$;
grant execute on function public.est_invite(text) to anon, authenticated;

create or replace function public.membre() returns boolean
language sql stable as $$
  select public.est_invite(coalesce(auth.jwt() ->> 'email', ''))
$$;

-- 3. Droits (mêmes règles que la version Claude)
drop policy if exists lire on public.docs;
create policy lire on public.docs for select to authenticated using (
  public.mj()
  or (public.membre() and col in ('pj', 'cnotes', 'rolls', 'session', 'codex'))
  or (col = 'joueurs' and owner = auth.uid()::text)
);
drop policy if exists creer on public.docs;
create policy creer on public.docs for insert to authenticated with check (
  public.mj()
  or (public.membre() and col in ('pj', 'cnotes', 'rolls'))
  or (public.membre() and path = 'joueurs/' || auth.uid()::text and owner = auth.uid()::text)
);
drop policy if exists modifier on public.docs;
create policy modifier on public.docs for update to authenticated
  using (
    public.mj()
    or (public.membre() and col in ('pj', 'cnotes'))
    or (public.membre() and path = 'joueurs/' || auth.uid()::text)
  )
  with check (
    public.mj()
    or (public.membre() and col in ('pj', 'cnotes'))
    or (public.membre() and path = 'joueurs/' || auth.uid()::text and owner = auth.uid()::text)
  );
drop policy if exists supprimer on public.docs;
create policy supprimer on public.docs for delete to authenticated using (
  public.mj() or (public.membre() and col in ('pj', 'cnotes'))
);

-- 3 bis. Lettres scellées (Révélations, version 61) : chaque joueur ne lit et n'ouvre que ses propres lettres.
drop policy if exists lire_lettres on public.docs;
create policy lire_lettres on public.docs for select to authenticated using (
  col like 'lettres/%' and path like 'lettres/' || auth.uid()::text || '/l/%' and owner = auth.uid()::text
);
drop policy if exists ouvrir_lettres on public.docs;
create policy ouvrir_lettres on public.docs for update to authenticated
  using (col like 'lettres/%' and path like 'lettres/' || auth.uid()::text || '/l/%' and owner = auth.uid()::text)
  with check (col like 'lettres/%' and path like 'lettres/' || auth.uid()::text || '/l/%' and owner = auth.uid()::text);

-- 4. Temps réel (la table se met à jour chez tout le monde)
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null; end $$;

-- 5. Inscription réservée aux invités : un compte ne peut être créé que pour une adresse invitée
create or replace function public.bloque_non_invites() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not public.est_invite(new.email) then
    raise exception 'Adresse non invitée';
  end if;
  return new;
end $$;
drop trigger if exists inscription_sur_invitation on auth.users;
create trigger inscription_sur_invitation before insert on auth.users
  for each row execute function public.bloque_non_invites();

-- 6. Images (cartes, portraits) : dossier public en lecture, seul le MJ envoie et supprime
insert into storage.buckets (id, name, public) values ('images', 'images', true)
  on conflict (id) do nothing;
drop policy if exists "MJ envoie des images" on storage.objects;
create policy "MJ envoie des images" on storage.objects for insert to authenticated
  with check (bucket_id = 'images' and public.mj());
drop policy if exists "MJ supprime des images" on storage.objects;
create policy "MJ supprime des images" on storage.objects for delete to authenticated
  using (bucket_id = 'images' and public.mj());

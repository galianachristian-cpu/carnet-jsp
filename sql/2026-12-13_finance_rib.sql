-- Finance : RIB de la section (et plus tard d'autres documents de l'association).
-- Coordonnées bancaires : JAMAIS dans le dépôt (public) ni dans un espace de stockage public.
-- Table fermée (RLS sans politique) : lecture uniquement via les fonctions ci-dessous,
-- réservées à l'admin et aux comptes spéciaux ayant l'accès « finance ».
-- Seul l'admin peut déposer ou remplacer un document (évite qu'un RIB soit remplacé par un faux).
-- Aucune donnée existante n'est modifiée : nouvelle table + 5 nouvelles fonctions.
create table if not exists carnet_docs_finance (
  cle text primary key,                -- ex. 'rib'
  nom text not null,
  mime text not null,
  taille int not null,
  contenu bytea not null,
  ajoute_le timestamptz not null default now(),
  ajoute_par text
);
alter table carnet_docs_finance enable row level security;
revoke all on carnet_docs_finance from anon, authenticated;

-- Contrôle d'accès : renvoie l'utilisateur, ou null si refusé
create or replace function carnet_docs_finance_acces(p_login text, p_pass text, p_admin boolean default false)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb;
begin
  begin u := carnet_verifier(p_login, p_pass);
  exception when sqlstate 'P0001' then return null; end;
  if u is null then return null; end if;
  if u->>'role' = 'admin' then return u; end if;
  if not p_admin and u->>'role' = 'special' and coalesce((u->'acces'->>'finance')::boolean, false) then return u; end if;
  return null;
end $$;
revoke execute on function carnet_docs_finance_acces(text, text, boolean) from public, anon, authenticated;

-- Liste (sans le contenu)
create or replace function carnet_docs_finance_liste(p_login text, p_pass text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if carnet_docs_finance_acces(p_login, p_pass) is null then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  return jsonb_build_object('ok', true, 'docs', (select coalesce(jsonb_agg(jsonb_build_object(
      'cle', cle, 'nom', nom, 'mime', mime, 'taille', taille, 'le', ajoute_le, 'par', ajoute_par)), '[]'::jsonb)
    from carnet_docs_finance));
end $$;

create or replace function carnet_docs_finance_lire(p_login text, p_pass text, p_cle text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare r carnet_docs_finance;
begin
  if carnet_docs_finance_acces(p_login, p_pass) is null then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  select * into r from carnet_docs_finance where cle = p_cle;
  if r.cle is null then return jsonb_build_object('ok', false, 'erreur', 'introuvable'); end if;
  return jsonb_build_object('ok', true, 'nom', r.nom, 'mime', r.mime, 'b64', encode(r.contenu, 'base64'));
end $$;

create or replace function carnet_docs_finance_deposer(p_login text, p_pass text, p_cle text, p_nom text, p_mime text, p_b64 text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb; b bytea;
begin
  u := carnet_docs_finance_acces(p_login, p_pass, true);
  if u is null then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  if p_cle not in ('rib') then return jsonb_build_object('ok', false, 'erreur', 'cle'); end if;
  if p_mime not in ('application/pdf', 'image/jpeg', 'image/png') then
    return jsonb_build_object('ok', false, 'erreur', 'format'); end if;
  b := decode(p_b64, 'base64');
  if octet_length(b) > 5 * 1024 * 1024 then return jsonb_build_object('ok', false, 'erreur', 'taille'); end if;
  insert into carnet_docs_finance(cle, nom, mime, taille, contenu, ajoute_le, ajoute_par)
  values (p_cle, left(coalesce(nullif(p_nom, ''), 'document'), 150), p_mime, octet_length(b), b, now(), u->>'login')
  on conflict (cle) do update set nom = excluded.nom, mime = excluded.mime, taille = excluded.taille,
    contenu = excluded.contenu, ajoute_le = now(), ajoute_par = excluded.ajoute_par;
  return jsonb_build_object('ok', true);
end $$;

create or replace function carnet_docs_finance_supprimer(p_login text, p_pass text, p_cle text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if carnet_docs_finance_acces(p_login, p_pass, true) is null then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  delete from carnet_docs_finance where cle = p_cle;
  return jsonb_build_object('ok', true);
end $$;

-- Retour arrière :
-- drop function carnet_docs_finance_supprimer(text,text,text), carnet_docs_finance_deposer(text,text,text,text,text,text),
--   carnet_docs_finance_lire(text,text,text), carnet_docs_finance_liste(text,text), carnet_docs_finance_acces(text,text,boolean);
-- drop table carnet_docs_finance;

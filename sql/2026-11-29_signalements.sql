-- Signalements des animateurs sur les JSP (mineurs) : notes internes, rangées HORS du carnet,
-- car carnet_lire envoie tout le carnet aux comptes spéciaux.
-- Table fermée (RLS sans politique). Ajouter : admin ou accès « signalements ».
-- Lire, modifier, supprimer : admin seulement. Jamais transmis aux familles : seule la copie que
-- l'admin publie dans « comportements » (sans le nom du signalant) leur est visible.
create table if not exists carnet_signalements (
  id uuid primary key,
  jsp_id bigint not null,
  motif text not null,
  gravite text not null default '',
  faits text not null,
  signale_par text not null,
  compte text,
  cree_le timestamptz not null default now(),
  statut text not null default 'nouveau',
  suite text not null default '',
  modifie_le timestamptz
);
create index if not exists carnet_signalements_jsp on carnet_signalements(jsp_id);
alter table carnet_signalements enable row level security;
revoke all on carnet_signalements from public, anon, authenticated;

-- Contrôle d'accès commun : renvoie l'utilisateur, ou null si refusé.
-- p_droit : accès spécial qui suffit en plus de l'admin (null = admin seulement).
create or replace function carnet_signalements_acces(p_login text, p_pass text, p_droit text default null)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb;
begin
  begin u := carnet_verifier(p_login, p_pass);
  exception when sqlstate 'P0001' then return null; end;
  if u is null or coalesce(carnet_doit_changer(u), false) then return null; end if;
  if u->>'role' = 'admin'
     or (p_droit is not null and u->>'role' = 'special' and coalesce(u->'acces'->>p_droit, '') = 'true') then return u; end if;
  return null;
end $$;
revoke execute on function carnet_signalements_acces(text, text, text) from public, anon, authenticated;

-- p_items = [{ "id": uuid créé par la tablette, "jsp": 12 }, ...]. Un renvoi après coupure réseau
-- ne crée pas de doublon ; il ne peut corriger qu'un signalement encore « nouveau » du même compte.
create or replace function carnet_signalements_ajouter(p_login text, p_pass text, p_items jsonb, p_motif text, p_gravite text, p_faits text, p_par text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb; x jsonb; g text;
begin
  u := carnet_signalements_acces(p_login, p_pass, 'signalements');
  if u is null then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  if p_motif is null or p_motif not in ('comportement', 'respect', 'engagement', 'tenue', 'securite', 'materiel', 'positif') then
    return jsonb_build_object('ok', false, 'erreur', 'motif'); end if;
  g := case when p_motif = 'positif' then '' else coalesce(p_gravite, '') end;
  if p_motif <> 'positif' and g not in ('surveiller', 'important', 'urgent') then
    return jsonb_build_object('ok', false, 'erreur', 'gravite'); end if;
  if btrim(coalesce(p_faits, ''), E' \t\r\n') = '' then return jsonb_build_object('ok', false, 'erreur', 'faits'); end if;
  if btrim(coalesce(p_par, '')) = '' then return jsonb_build_object('ok', false, 'erreur', 'nom'); end if;
  if p_items is null or jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) not between 1 and 40 then
    return jsonb_build_object('ok', false, 'erreur', 'jsp'); end if;
  if exists (select 1 from jsonb_array_elements(p_items) i where not exists (
       select 1 from carnet_jsp_data c, jsonb_array_elements(c.data->'jsps') j where c.id = 'main' and j->>'id' = i->>'jsp')) then
    return jsonb_build_object('ok', false, 'erreur', 'jsp'); end if;
  if (select count(*) from carnet_signalements where cree_le > now() - interval '1 day') >= 200 then
    return jsonb_build_object('ok', false, 'erreur', 'trop'); end if;
  for x in select * from jsonb_array_elements(p_items) loop
    insert into carnet_signalements as s (id, jsp_id, motif, gravite, faits, signale_par, compte)
    values ((x->>'id')::uuid, (x->>'jsp')::bigint, p_motif, g, left(btrim(p_faits, E' \t\r\n'), 1500), left(btrim(p_par), 100), u->>'login')
    on conflict (id) do update set motif = excluded.motif, gravite = excluded.gravite, faits = excluded.faits, signale_par = excluded.signale_par
      where s.statut = 'nouveau' and s.compte = excluded.compte and s.jsp_id = excluded.jsp_id;
  end loop;
  return jsonb_build_object('ok', true, 'nb', jsonb_array_length(p_items));
end $$;

create or replace function carnet_signalements_liste(p_login text, p_pass text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if carnet_signalements_acces(p_login, p_pass) is null then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  return jsonb_build_object('ok', true, 'signalements', (select coalesce(jsonb_agg(jsonb_build_object(
      'id', id, 'jsp', jsp_id, 'motif', motif, 'gravite', gravite, 'faits', faits, 'par', signale_par,
      'le', cree_le, 'statut', statut, 'suite', suite) order by cree_le desc), '[]'::jsonb)
    from carnet_signalements));
end $$;

create or replace function carnet_signalements_modifier(p_login text, p_pass text, p_id uuid, p_statut text, p_suite text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if carnet_signalements_acces(p_login, p_pass) is null then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  if p_statut is null or p_statut not in ('nouveau', 'vu', 'en_cours', 'clos') then return jsonb_build_object('ok', false, 'erreur', 'statut'); end if;
  update carnet_signalements set statut = p_statut, suite = left(coalesce(p_suite, ''), 1500), modifie_le = now() where id = p_id;
  if not found then return jsonb_build_object('ok', false, 'erreur', 'introuvable'); end if;
  return jsonb_build_object('ok', true);
end $$;

create or replace function carnet_signalements_supprimer(p_login text, p_pass text, p_id uuid)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if carnet_signalements_acces(p_login, p_pass) is null then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  delete from carnet_signalements where id = p_id;
  return jsonb_build_object('ok', true);
end $$;

-- Départ d'un JSP : ses signalements sont effacés avec sa fiche
create or replace function carnet_signalements_purger(p_login text, p_pass text, p_jsp bigint)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if carnet_signalements_acces(p_login, p_pass, 'jsps') is null then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  delete from carnet_signalements where jsp_id = p_jsp;
  return jsonb_build_object('ok', true);
end $$;

-- Retour arrière :
-- drop function carnet_signalements_purger(text,text,bigint), carnet_signalements_supprimer(text,text,uuid),
--   carnet_signalements_modifier(text,text,uuid,text,text), carnet_signalements_liste(text,text),
--   carnet_signalements_ajouter(text,text,jsonb,text,text,text,text), carnet_signalements_acces(text,text,text);
-- drop table carnet_signalements;

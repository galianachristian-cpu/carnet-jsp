-- Sorties : réponses présent / absent et covoiturage.
-- À exécuter une fois dans Supabase (SQL Editor). Retour arrière en bas du fichier.
-- Table fermée (RLS sans politique) : accès uniquement par les trois fonctions ci-dessous.
-- Aucune fonction existante ni aucune donnée existante n'est modifiée.
create table if not exists carnet_sorties_reponses (
  code text not null,                  -- code tiré au hasard, porté par l'événement du planning
  jsp_id text not null,
  presence boolean not null,
  transport text not null default '' check (transport in ('', 'offre', 'demande')),
  places int not null default 0,
  tel text not null default '',
  maj timestamptz not null default now(),
  par text,
  primary key (code, jsp_id)
);
alter table carnet_sorties_reponses enable row level security;
revoke all on carnet_sorties_reponses from anon, authenticated;

-- Utilisateur vérifié, ou {"erreur": …}
create or replace function carnet_sorties_compte(p_login text, p_pass text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb;
begin
  begin u := carnet_verifier(p_login, p_pass);
  exception when sqlstate 'P0001' then return jsonb_build_object('erreur', 'bloque'); end;
  if u is null then return jsonb_build_object('erreur', 'identifiants'); end if;
  if coalesce(carnet_doit_changer(u), false) then return jsonb_build_object('erreur', 'mdp_a_changer'); end if;
  return u;
end $$;
revoke execute on function carnet_sorties_compte(text, text) from public, anon, authenticated;

create or replace function carnet_sortie_repondre(p_login text, p_pass text, p_code text, p_presence boolean,
  p_transport text, p_places int, p_tel text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb; moi text; e jsonb; t text; n int; v_tel text;
begin
  u := carnet_sorties_compte(p_login, p_pass);
  if u ? 'erreur' then return jsonb_build_object('ok', false, 'erreur', u->>'erreur'); end if;
  moi := u->>'jspId';
  if u->>'role' is distinct from 'parent' or coalesce(moi, '') = '' then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  select x into e from carnet_jsp_data d, jsonb_array_elements(coalesce(d.data->'planning', '[]')) x
    where d.id = 'main' and x->'reponse'->>'code' = p_code limit 1;
  if e is null then return jsonb_build_object('ok', false, 'erreur', 'introuvable'); end if;
  if (now() at time zone 'Europe/Paris')::date::text > coalesce(e->'reponse'->>'limite', e->>'date') then
    return jsonb_build_object('ok', false, 'erreur', 'cloturee'); end if;
  if p_presence is null then return jsonb_build_object('ok', false, 'erreur', 'format'); end if;
  t := case when p_presence then coalesce(p_transport, '') else '' end;
  n := case when t = '' then 0 else coalesce(p_places, 0) end;
  v_tel := case when t = '' then '' else trim(coalesce(p_tel, '')) end;
  if t not in ('', 'offre', 'demande') or (t <> '' and n not between 1 and 8) or v_tel !~ '^[0-9+ .-]{0,20}$' then
    return jsonb_build_object('ok', false, 'erreur', 'format'); end if;
  insert into carnet_sorties_reponses(code, jsp_id, presence, transport, places, tel, maj, par)
  values (p_code, moi, p_presence, t, n, v_tel, now(), u->>'login')
  on conflict (code, jsp_id) do update set presence = excluded.presence, transport = excluded.transport,
    places = excluded.places, tel = excluded.tel, maj = now(), par = excluded.par;
  return jsonb_build_object('ok', true);
end $$;

-- Famille : ses réponses, et pour les sorties où elle vient, les offres et demandes des autres (prénom seulement)
create or replace function carnet_sorties_famille(p_login text, p_pass text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb; moi text; d jsonb; mes jsonb; autres jsonb;
begin
  u := carnet_sorties_compte(p_login, p_pass);
  if u ? 'erreur' then return jsonb_build_object('ok', false, 'erreur', u->>'erreur'); end if;
  moi := u->>'jspId';
  if u->>'role' is distinct from 'parent' or coalesce(moi, '') = '' then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  select data into d from carnet_jsp_data where id = 'main';
  select coalesce(jsonb_object_agg(r.code, jsonb_build_object('presence', r.presence, 'transport', r.transport, 'places', r.places, 'tel', r.tel)), '{}'::jsonb)
    into mes from carnet_sorties_reponses r where r.jsp_id = moi;
  select coalesce(jsonb_object_agg(code, liste), '{}'::jsonb) into autres from (
    select r.code, jsonb_agg(jsonb_build_object('prenom', j->>'prenom', 'transport', r.transport, 'places', r.places, 'tel', r.tel) order by j->>'prenom') as liste
    from carnet_sorties_reponses r
    join carnet_sorties_reponses m on m.code = r.code and m.jsp_id = moi and m.presence
    join jsonb_array_elements(coalesce(d->'jsps', '[]')) j on j->>'id' = r.jsp_id
    where r.jsp_id <> moi and r.presence and r.transport <> ''
      and exists (select 1 from jsonb_array_elements(coalesce(d->'planning', '[]')) e where e->'reponse'->>'code' = r.code)
    group by r.code) s;
  return jsonb_build_object('ok', true, 'reponses', mes, 'autres', autres);
end $$;

-- Encadrement : admin, ou compte spécial ayant l'accès « planning »
create or replace function carnet_sorties_admin(p_login text, p_pass text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb;
begin
  u := carnet_sorties_compte(p_login, p_pass);
  if u ? 'erreur' then return jsonb_build_object('ok', false, 'erreur', u->>'erreur'); end if;
  if not (u->>'role' = 'admin' or (u->>'role' = 'special' and coalesce((u->'acces'->>'planning')::boolean, false))) then
    return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  return jsonb_build_object('ok', true, 'reponses', (select coalesce(jsonb_agg(jsonb_build_object('code', code, 'jspId', jsp_id,
      'presence', presence, 'transport', transport, 'places', places, 'tel', tel, 'maj', maj)), '[]'::jsonb) from carnet_sorties_reponses));
end $$;

-- Retour arrière :
-- drop function carnet_sorties_admin(text,text), carnet_sorties_famille(text,text),
--   carnet_sortie_repondre(text,text,text,boolean,text,int,text), carnet_sorties_compte(text,text);
-- drop table carnet_sorties_reponses;

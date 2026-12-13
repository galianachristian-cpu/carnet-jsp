-- Sauvegarde automatique complète + restauration depuis l'appli (2026-12-13).
--
-- Existant (inchangé) : chaque dimanche à 3 h 17 (UTC), la tâche « sauvegarde-hebdo » appelle
-- sauvegarde.prendre_instantane(), qui garde les 8 dernières semaines dans sauvegarde.instantanes
-- (schéma fermé, inaccessible depuis le site).
--
-- Ce script :
--  1. ajoute à la copie ce qui manquait : documents RH scannés, RIB (Finance), suivi numérique,
--     signalements, liste des fichiers du stockage. Ancienne version : sql/sauvegarde_sauvegarde_contenu_avant_2026-12-13.sql
--  2. ajoute un 9e emplacement (n° 8) pour une copie « à la demande », faite aussi juste avant chaque restauration ;
--  3. ajoute 4 fonctions réservées aux comptes admin : liste des copies, lecture (sans aucun mot de passe),
--     copie immédiate, remise des documents supprimés depuis une copie.
--
-- Impact sur les données existantes : aucune donnée n'est modifiée ni supprimée par ce script.
-- Taille : environ 12 Mo par copie (surtout les documents RH), soit environ 110 Mo pour les 9 copies.

-- 1. Contenu de la copie --------------------------------------------------------------------
create or replace function sauvegarde.contenu()
returns jsonb language sql stable security definer set search_path to 'public' as $$
  select jsonb_build_object(
    'date', now(),
    'version', 2,
    'pompiers', (select coalesce(jsonb_agg(to_jsonb(p) order by p.id), '[]') from public.pompiers p),
    'comptes_app', (select coalesce(jsonb_agg(to_jsonb(c) order by c.email), '[]') from public.comptes_app c),
    'historique_reference', (select coalesce(jsonb_agg(to_jsonb(h) order by h.campagne), '[]') from public.historique_reference h),
    'carnet_seances', (select coalesce(jsonb_agg(to_jsonb(s) order by s.id), '[]') from public.carnet_seances s),
    'sessions_icp', (select coalesce(jsonb_agg(to_jsonb(x) order by x.date), '[]') from public.sessions_icp x),
    'carnet_jsp_data', (select coalesce(jsonb_agg(to_jsonb(c)), '[]') from public.carnet_jsp_data c),
    'jsp_cruzy_data', (select coalesce(jsonb_agg(to_jsonb(j)), '[]') from public.jsp_cruzy_data j),
    'inscriptions', (select coalesce(jsonb_agg(to_jsonb(i) order by i.created_at), '[]') from public.inscriptions i),
    'inscriptions_config', (select coalesce(jsonb_agg(to_jsonb(ic)), '[]') from public.inscriptions_config ic),
    -- ajouts du 2026-12-13 (fichiers en base64, plus compact que le format par défaut)
    'carnet_docs_rh', (select coalesce(jsonb_agg(to_jsonb(d) - 'contenu' || jsonb_build_object('b64', encode(d.contenu, 'base64')) order by d.ajoute_le), '[]') from public.carnet_docs_rh d),
    'carnet_docs_finance', (select coalesce(jsonb_agg(to_jsonb(f) - 'contenu' || jsonb_build_object('b64', encode(f.contenu, 'base64'))), '[]') from public.carnet_docs_finance f),
    'carnet_suivi_mensuel', (select coalesce(jsonb_agg(to_jsonb(m)), '[]') from public.carnet_suivi_mensuel m),
    'carnet_suivi_cours', (select coalesce(jsonb_agg(to_jsonb(sc) order by sc.id), '[]') from public.carnet_suivi_cours sc),
    'carnet_signalements', (select coalesce(jsonb_agg(to_jsonb(sg) order by sg.cree_le), '[]') from public.carnet_signalements sg),
    'stockage', (select coalesce(jsonb_agg(jsonb_build_object('bucket', o.bucket_id, 'nom', o.name, 'taille', o.metadata->>'size') order by o.bucket_id, o.name), '[]') from storage.objects o)
  );
$$;

-- 2. Copie à la demande (emplacement 8, à part des 8 copies du dimanche) ---------------------
alter table sauvegarde.instantanes drop constraint if exists instantanes_emplacement_check;
alter table sauvegarde.instantanes add constraint instantanes_emplacement_check check (emplacement between 0 and 8);
create or replace function sauvegarde.prendre_instantane_manuel()
returns void language sql security definer set search_path to 'public' as $$
  insert into sauvegarde.instantanes (emplacement, pris_le, contenu)
  values (8, now(), sauvegarde.contenu())
  on conflict (emplacement) do update set pris_le = excluded.pris_le, contenu = excluded.contenu;
$$;

-- 3. Fonctions de l'appli (admin uniquement) -------------------------------------------------
create or replace function carnet_sauvegarde_admin(p_login text, p_pass text)
returns boolean language plpgsql security definer set search_path to 'public' as $$
declare u jsonb;
begin
  begin u := carnet_verifier(p_login, p_pass);
  exception when sqlstate 'P0001' then return false; end;
  return u is not null and u->>'role' = 'admin';
end $$;
revoke execute on function carnet_sauvegarde_admin(text, text) from public, anon, authenticated;

-- Liste des copies avec un résumé (sans contenu)
create or replace function carnet_sauvegardes_liste(p_login text, p_pass text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if not carnet_sauvegarde_admin(p_login, p_pass) then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  return jsonb_build_object('ok', true, 'copies', (select coalesce(jsonb_agg(jsonb_build_object(
      'emplacement', i.emplacement,
      'le', i.pris_le,
      'manuelle', i.emplacement = 8,
      'taille', pg_column_size(i.contenu),
      'jsp', jsonb_array_length(coalesce(i.contenu->'carnet_jsp_data'->0->'data'->'jsps', '[]')),
      'absences', jsonb_array_length(coalesce(i.contenu->'carnet_jsp_data'->0->'data'->'absences', '[]')),
      'documents', case when i.contenu ? 'carnet_docs_rh' then jsonb_array_length(i.contenu->'carnet_docs_rh') end,
      -- questionsCulture = { niveau: { cours: [questions] } }
      'questions', jsonb_array_length(jsonb_path_query_array(coalesce(i.contenu->'carnet_jsp_data'->0->'data'->'questionsCulture', '{}'), '$.*.*[*]'))
    ) order by i.pris_le desc), '[]'::jsonb) from sauvegarde.instantanes i));
end $$;

-- Lecture d'une copie. Les mots de passe des comptes ne sont jamais renvoyés.
-- p_complet = false : seulement le carnet (pour restaurer) ; true : toute la copie (pour la télécharger).
create or replace function carnet_sauvegarde_lire(p_login text, p_pass text, p_emplacement int, p_complet boolean default false)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare c jsonb; ts timestamptz; d jsonb;
begin
  if not carnet_sauvegarde_admin(p_login, p_pass) then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  select contenu, pris_le into c, ts from sauvegarde.instantanes where emplacement = p_emplacement;
  if c is null then return jsonb_build_object('ok', false, 'erreur', 'introuvable'); end if;
  d := c->'carnet_jsp_data'->0->'data';
  if d is not null and d ? 'users' then
    d := jsonb_set(d, '{users}', coalesce((select jsonb_agg(x - 'pass') from jsonb_array_elements(d->'users') x), '[]'::jsonb));
  end if;
  if not p_complet then return jsonb_build_object('ok', true, 'le', ts, 'carnet', d); end if;
  c := jsonb_set(c, '{carnet_jsp_data}', jsonb_build_array(jsonb_build_object('id', 'main', 'data', d)));
  return jsonb_build_object('ok', true, 'le', ts, 'copie', c);
end $$;

-- Copie immédiate (emplacement 8)
create or replace function carnet_sauvegarde_maintenant(p_login text, p_pass text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if not carnet_sauvegarde_admin(p_login, p_pass) then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  perform sauvegarde.prendre_instantane_manuel();
  return jsonb_build_object('ok', true, 'le', now());
end $$;

-- Remet les documents (RH, RIB), le suivi et les signalements SUPPRIMÉS depuis la copie.
-- N'écrase ni ne supprime rien : seuls les éléments absents aujourd'hui sont remis.
create or replace function carnet_sauvegarde_remettre_docs(p_login text, p_pass text, p_emplacement int)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare c jsonb; n_rh int := 0; n_fin int := 0; n_sig int := 0; n_sm int := 0; n_sc int := 0;
begin
  if not carnet_sauvegarde_admin(p_login, p_pass) then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  select contenu into c from sauvegarde.instantanes where emplacement = p_emplacement;
  if c is null then return jsonb_build_object('ok', false, 'erreur', 'introuvable'); end if;
  if not c ? 'carnet_docs_rh' then return jsonb_build_object('ok', true, 'ancienne', true); end if;

  insert into carnet_docs_rh (id, jsp_id, type, nom, mime, taille, contenu, ajoute_le, ajoute_par)
  select (x->>'id')::uuid, (x->>'jsp_id')::bigint, x->>'type', x->>'nom', x->>'mime', (x->>'taille')::int,
         decode(x->>'b64', 'base64'), (x->>'ajoute_le')::timestamptz, x->>'ajoute_par'
    from jsonb_array_elements(c->'carnet_docs_rh') x
   on conflict (id) do nothing;
  get diagnostics n_rh = row_count;

  insert into carnet_docs_finance (cle, nom, mime, taille, contenu, ajoute_le, ajoute_par)
  select x->>'cle', x->>'nom', x->>'mime', (x->>'taille')::int, decode(x->>'b64', 'base64'),
         (x->>'ajoute_le')::timestamptz, x->>'ajoute_par'
    from jsonb_array_elements(c->'carnet_docs_finance') x
   on conflict (cle) do nothing;
  get diagnostics n_fin = row_count;

  insert into carnet_signalements select * from jsonb_populate_recordset(null::carnet_signalements, c->'carnet_signalements')
   on conflict (id) do nothing;
  get diagnostics n_sig = row_count;

  insert into carnet_suivi_mensuel select * from jsonb_populate_recordset(null::carnet_suivi_mensuel, c->'carnet_suivi_mensuel')
   on conflict do nothing;
  get diagnostics n_sm = row_count;

  insert into carnet_suivi_cours select * from jsonb_populate_recordset(null::carnet_suivi_cours, c->'carnet_suivi_cours')
   on conflict do nothing;
  get diagnostics n_sc = row_count;

  return jsonb_build_object('ok', true, 'documents', n_rh, 'finance', n_fin, 'signalements', n_sig, 'suivi', n_sm + n_sc);
end $$;

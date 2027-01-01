-- Sauvegarde du dimanche : complément pour Gestion ICP (2027-01-01).
-- Ajoute le ménage de la caserne, les pannes, la boîte à idées, les réglages et les records de rame.
-- Seule la fonction sauvegarde.contenu() change : aucune donnée n'est modifiée.
-- Retour arrière : sql/sauvegarde_sauvegarde_contenu_avant_2027-01-01_icp.sql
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
    -- ajouts du 2027-01-01 : défis, « Mon sport » (Gestion ICP) et réponses aux sorties (Carnet)
    'defis', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.defis t),
    'defis_contrib', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.defis_contrib t),
    'defis_bravos', (select coalesce(jsonb_agg(to_jsonb(t) order by t.contrib_id, t.pompier_id), '[]') from public.defis_bravos t),
    'defis_binomes', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.defis_binomes t),
    'duels', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.duels t),
    'defis_tours', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.defis_tours t),
    'defis_propositions', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.defis_propositions t),
    'defis_votes', (select coalesce(jsonb_agg(to_jsonb(t) order by t.tour_id, t.pompier_id), '[]') from public.defis_votes t),
    'photos_seances', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.photos_seances t),
    'sport_docs', (select coalesce(jsonb_agg(to_jsonb(t) order by t.coll, t.doc_id), '[]') from public.sport_docs t),
    'sport_activite', (select coalesce(jsonb_agg(to_jsonb(t) order by t.pompier_id, t.jour), '[]') from public.sport_activite t),
    'flamme_pauses', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.flamme_pauses t),
    'carnet_sorties_reponses', (select coalesce(jsonb_agg(to_jsonb(t) order by t.code, t.jsp_id), '[]') from public.carnet_sorties_reponses t),
    -- complément du 2027-01-01 : ménage de la caserne, pannes, boîte à idées, réglages, records de rame (Gestion ICP)
    'menage_taches', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.menage_taches t),
    'pannes', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.pannes t),
    'idees_boite', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.idees_boite t),
    'reglages_icp', (select coalesce(jsonb_agg(to_jsonb(t) order by t.cle), '[]') from public.reglages_icp t),
    'rame_resultats', (select coalesce(jsonb_agg(to_jsonb(t) order by t.id), '[]') from public.rame_resultats t),
    'stockage', (select coalesce(jsonb_agg(jsonb_build_object('bucket', o.bucket_id, 'nom', o.name, 'taille', o.metadata->>'size') order by o.bucket_id, o.name), '[]') from storage.objects o)
  );
$$;

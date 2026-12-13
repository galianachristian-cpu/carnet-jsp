-- Version de sauvegarde.contenu() AVANT l'ajout des documents RH, du RIB et du suivi (2026-12-13).
-- Pour revenir en arrière : exécuter ce fichier dans Supabase (SQL Editor).
CREATE OR REPLACE FUNCTION sauvegarde.contenu()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select jsonb_build_object(
    'date', now(),
    'pompiers', (select coalesce(jsonb_agg(to_jsonb(p) order by p.id), '[]') from public.pompiers p),
    'comptes_app', (select coalesce(jsonb_agg(to_jsonb(c) order by c.email), '[]') from public.comptes_app c),
    'historique_reference', (select coalesce(jsonb_agg(to_jsonb(h) order by h.campagne), '[]') from public.historique_reference h),
    'carnet_seances', (select coalesce(jsonb_agg(to_jsonb(s) order by s.id), '[]') from public.carnet_seances s),
    'sessions_icp', (select coalesce(jsonb_agg(to_jsonb(x) order by x.date), '[]') from public.sessions_icp x),
    'carnet_jsp_data', (select coalesce(jsonb_agg(to_jsonb(c)), '[]') from public.carnet_jsp_data c),
    'jsp_cruzy_data', (select coalesce(jsonb_agg(to_jsonb(j)), '[]') from public.jsp_cruzy_data j),
    'inscriptions', (select coalesce(jsonb_agg(to_jsonb(i) order by i.created_at), '[]') from public.inscriptions i),
    'inscriptions_config', (select coalesce(jsonb_agg(to_jsonb(ic)), '[]') from public.inscriptions_config ic)
  );
$function$;

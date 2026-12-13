-- Excuses d'absence des familles : motifs resserrés et certificat médical obligatoire pour « Maladie / blessure ».
-- À exécuter une fois dans Supabase (SQL Editor). Retour arrière en bas du fichier.
--
-- 1. carnet_fusion_famille : une demande « Maladie / blessure » est marquée certificatRequis par le serveur,
--    et une famille ne peut pas écrire elle-même le champ « certificat ».
-- 2. carnet_certificat_absence : la famille dépose le certificat (photo ou PDF) pour UNE de ses demandes.
--    Le fichier va dans carnet_docs_rh (type « certifAbsence ») : lisible seulement par l'admin et les comptes
--    spéciaux qui ont l'accès « fiche-rh ». Jamais visible des autres familles.
--    Si l'absence de ce jour était déjà comptée non excusée (appel fait sans certificat), elle passe en excusée.
-- Données existantes : rien n'est modifié. Les anciennes demandes et absences gardent leur motif d'origine.

CREATE OR REPLACE FUNCTION public.carnet_fusion_famille(ancien jsonb, recu jsonb, u jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
declare
  moi text := u->>'jspId';
  promo text;
  jsp jsonb;
  r jsonb := ancien;
  x jsonb; a jsonb; m jsonb; i int; nid numeric;
  liste jsonb;
begin
  liste := '[]'::jsonb;
  if coalesce(moi, '') = '' then return jsonb_set(r, '{users}', coalesce(recu->'users', '[]')); end if;
  select x2 into jsp from jsonb_array_elements(coalesce(r->'jsps', '[]')) x2 where x2->>'id' = moi limit 1;
  promo := jsp->>'promotion';

  for x in select * from jsonb_array_elements(case when jsonb_typeof(recu->'demandesAbsence') = 'array' then recu->'demandesAbsence' else '[]' end) loop
    if x->>'jspId' = moi and x ? 'id'
       and not exists (select 1 from jsonb_array_elements(coalesce(r->'demandesAbsence', '[]')) y where y->>'id' = x->>'id') then
      -- Le certificat n'est jamais écrit par la famille ici : seulement par carnet_certificat_absence.
      -- « certificatRequis » est décidé par le serveur d'après le motif.
      x := (x - 'certificat' - 'certificatRequis') || jsonb_build_object('statut', 'en_attente', 'prenom', jsp->'prenom', 'nom', jsp->'nom', 'promotion', jsp->'promotion',
                                   'motif', left(coalesce(x->>'motif', ''), 100), 'commentaire', left(coalesce(x->>'commentaire', ''), 300),
                                   'certificatRequis', coalesce(x->>'motif', '') = 'Maladie / blessure');
      r := jsonb_set(r, '{demandesAbsence}', coalesce(r->'demandesAbsence', '[]') || jsonb_build_array(x));
    end if;
  end loop;

  for x in select * from jsonb_array_elements(case when jsonb_typeof(recu->'demandesAttestation') = 'array' then recu->'demandesAttestation' else '[]' end) loop
    if jsonb_typeof(x) = 'object' and x->>'jspId' = moi and x ? 'id'
       and not exists (select 1 from jsonb_array_elements(coalesce(r->'demandesAttestation', '[]')) y where y->>'id' = x->>'id')
       and (select count(*) from jsonb_array_elements(coalesce(r->'demandesAttestation', '[]')) y
             where y->>'jspId' = moi and y->>'statut' = 'en_attente') < 30 then
      x := jsonb_build_object('id', x->'id', 'jspId', x->'jspId', 'ts', x->'ts', 'statut', 'en_attente',
                              'prenom', jsp->'prenom', 'nom', jsp->'nom', 'promotion', jsp->'promotion',
                              'activite', left(coalesce(x->>'activite', ''), 120),
                              'date', left(coalesce(x->>'date', ''), 10),
                              'organisme', left(coalesce(x->>'organisme', ''), 120),
                              'commentaire', left(coalesce(x->>'commentaire', ''), 300));
      r := jsonb_set(r, '{demandesAttestation}', coalesce(r->'demandesAttestation', '[]') || jsonb_build_array(x));
    end if;
  end loop;

  for x in select * from jsonb_array_elements(case when jsonb_typeof(recu->'validationsReglement') = 'array' then recu->'validationsReglement' else '[]' end) loop
    if x->>'jspId' = moi
       and not exists (select 1 from jsonb_array_elements(coalesce(r->'validationsReglement', '[]')) y where y->>'jspId' = moi and y->>'version' is not distinct from x->>'version') then
      r := jsonb_set(r, '{validationsReglement}', coalesce(r->'validationsReglement', '[]') || jsonb_build_array(
        jsonb_build_object('jspId', x->'jspId', 'date', x->'date', 'login', u->'login', 'version', x->'version')));
    end if;
  end loop;

  for x in select * from jsonb_array_elements(case when jsonb_typeof(recu->'questionnaireReponses') = 'array' then recu->'questionnaireReponses' else '[]' end) loop
    if x->>'jspId' = moi
       and not exists (select 1 from jsonb_array_elements(coalesce(r->'questionnaireReponses', '[]')) y
                       where y->>'jspId' = moi and y->>'niveau' is not distinct from x->>'niveau' and y->>'rang' is not distinct from x->>'rang'
                         and y->>'date' is not distinct from x->>'date' and y->>'annuel' is not distinct from x->>'annuel') then
      select coalesce(max((y->>'id')::numeric), 0) + 1 into nid from jsonb_array_elements(coalesce(r->'questionnaireReponses', '[]')) y where (y->>'id') ~ '^[0-9.]+$';
      r := jsonb_set(r, '{questionnaireReponses}', coalesce(r->'questionnaireReponses', '[]') || jsonb_build_array(x || jsonb_build_object('id', nid)));
    end if;
  end loop;

  for x in select * from jsonb_array_elements(case when jsonb_typeof(recu->'questionnairesAssignes') = 'array' then recu->'questionnairesAssignes' else '[]' end) loop
    if x->>'jspId' = moi and (x->>'fait') = 'true' then
      i := null;
      select ord - 1 into i from jsonb_array_elements(coalesce(r->'questionnairesAssignes', '[]')) with ordinality t(y, ord)
        where y->>'id' = x->>'id' and y->>'jspId' = moi limit 1;
      if i is not null then r := jsonb_set(r, array['questionnairesAssignes', i::text, 'fait'], 'true'::jsonb); end if;
    end if;
  end loop;

  for m in select * from jsonb_array_elements(case when jsonb_typeof(recu->'messages') = 'array' then recu->'messages' else '[]' end) loop
    for a in select * from jsonb_array_elements(case when jsonb_typeof(m->'accuses') = 'array' then m->'accuses' else '[]' end) loop
      if a->>'jspId' = moi then
        i := null;
        select ord - 1 into i from jsonb_array_elements(coalesce(r->'messages', '[]')) with ordinality t(y, ord)
          where y->>'id' = m->>'id' and y->>'jspId' in ('tous', moi, 'niveau:' || coalesce(promo, '?'))
            and not exists (select 1 from jsonb_array_elements(case when jsonb_typeof(y->'accuses') = 'array' then y->'accuses' else '[]' end) z where z->>'jspId' = moi)
          limit 1;
        if i is not null then
          r := jsonb_set(r, array['messages', i::text, 'accuses'],
                 (case when jsonb_typeof(r->'messages'->i->'accuses') = 'array' then r->'messages'->i->'accuses' else '[]' end)
                 || jsonb_build_array(jsonb_build_object('jspId', a->'jspId', 'ts', a->'ts')));
          r := jsonb_set(r, array['messages', i::text, 'lu'], 'true'::jsonb);
        end if;
      end if;
    end loop;
  end loop;

  for x in select * from jsonb_array_elements(case when jsonb_typeof(recu->'connexionsLog') = 'array' then recu->'connexionsLog' else '[]' end) loop
    if x->>'login' = u->>'login'
       and not exists (select 1 from jsonb_array_elements(coalesce(r->'connexionsLog', '[]')) y where y->>'login' = x->>'login' and y->>'date' = x->>'date') then
      liste := liste || jsonb_build_array(jsonb_build_object('login', u->'login', 'nom', u->'nom', 'role', 'parent', 'date', x->'date'));
    end if;
  end loop;
  if jsonb_array_length(liste) > 0 then
    liste := coalesce(r->'connexionsLog', '[]') || liste;
    select coalesce(jsonb_agg(e order by ord), '[]'::jsonb) into liste
      from jsonb_array_elements(liste) with ordinality t(e, ord) where ord > jsonb_array_length(liste) - 500;
    r := jsonb_set(r, '{connexionsLog}', liste);
  end if;

  return jsonb_set(r, '{users}', coalesce(recu->'users', '[]'));
end $function$;

create or replace function carnet_certificat_absence(p_login text, p_pass text, p_demande text, p_nom text, p_mime text, p_b64 text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb; moi text; d jsonb; data0 jsonb; i int; k int; b bytea; nid uuid; ancien_id text; a jsonb;
begin
  begin u := carnet_verifier(p_login, p_pass);
  exception when sqlstate 'P0001' then return jsonb_build_object('ok', false, 'erreur', 'bloque'); end;
  if u is null then return jsonb_build_object('ok', false, 'erreur', 'identifiants'); end if;
  if carnet_doit_changer(u) then return jsonb_build_object('ok', false, 'erreur', 'mdp_a_changer'); end if;
  moi := u->>'jspId';
  if u->>'role' <> 'parent' or coalesce(moi, '') = '' then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  if p_mime not in ('application/pdf', 'image/jpeg', 'image/png', 'image/webp') then
    return jsonb_build_object('ok', false, 'erreur', 'format'); end if;
  b := decode(p_b64, 'base64');
  if octet_length(b) > 5 * 1024 * 1024 then return jsonb_build_object('ok', false, 'erreur', 'taille'); end if;

  select data into data0 from carnet_jsp_data where id = 'main' for update;
  select ord - 1, y into i, d from jsonb_array_elements(coalesce(data0->'demandesAbsence', '[]')) with ordinality t(y, ord)
    where y->>'id' = p_demande and y->>'jspId' = moi limit 1;
  if i is null then return jsonb_build_object('ok', false, 'erreur', 'introuvable'); end if;
  if coalesce((d->>'certificatRequis')::boolean, false) is not true then return jsonb_build_object('ok', false, 'erreur', 'inutile'); end if;
  if (select count(*) from carnet_docs_rh where jsp_id = moi::bigint) >= 40 then
    return jsonb_build_object('ok', false, 'erreur', 'trop'); end if;

  -- Un nouveau certificat remplace le précédent pour cette demande
  ancien_id := d->'certificat'->>'id';
  if ancien_id is not null then delete from carnet_docs_rh where id::text = ancien_id and jsp_id = moi::bigint and type = 'certifAbsence'; end if;
  insert into carnet_docs_rh(jsp_id, type, nom, mime, taille, contenu, ajoute_par)
  values (moi::bigint, 'certifAbsence',
          left('Certificat absence du ' || coalesce(d->>'date', '?') || case when p_mime = 'application/pdf' then '.pdf' else '.jpg' end, 150),
          p_mime, octet_length(b), b, u->>'login')
  returning id into nid;

  d := d || jsonb_build_object('certificat', jsonb_build_object('id', nid, 'le', to_char(now() at time zone 'Europe/Paris', 'YYYY-MM-DD"T"HH24:MI:SS')));
  -- L'appel avait refusé la demande faute de certificat : elle est validée maintenant
  if d->>'statut' = 'refusee' and d->>'traitePar' = 'appel' then
    d := d || jsonb_build_object('statut', 'validee', 'tsTraitement', (extract(epoch from now()) * 1000)::bigint);
  end if;
  data0 := jsonb_set(data0, array['demandesAbsence', i::text], d);

  -- Absence du même jour encore non excusée : elle devient excusée
  for k, a in select ord - 1, y from jsonb_array_elements(coalesce(data0->'absences', '[]')) with ordinality t(y, ord)
      where y->>'jspId' = moi and left(y->>'date', 10) = left(d->>'date', 10)
        and coalesce(y->>'statut', '') not in ('retard', 'excuse_retard')
        and coalesce((y->>'excusee')::boolean, false) is not true loop
    data0 := jsonb_set(data0, array['absences', k::text], a || jsonb_build_object(
      'excusee', true, 'excuse', true, 'statut', 'excuse', 'motif', d->'motif',
      -- (origine : l'appli d'appel ne la considère plus comme « son » absence et ne la remet pas en non excusée)
      'origine', 'certificat', 'demandeId', d->'id',
      'remarque', left(coalesce(nullif(a->>'remarque', ''), 'Absence') || ' · Certificat médical reçu', 500)));
  end loop;

  update carnet_jsp_data set data = data0, updated_at = clock_timestamp() where id = 'main';
  return jsonb_build_object('ok', true, 'id', nid);
end $$;
revoke execute on function carnet_certificat_absence(text, text, text, text, text, text) from public;
grant execute on function carnet_certificat_absence(text, text, text, text, text, text) to anon, authenticated;

-- Retour arrière :
-- 1. exécuter sql/sauvegarde_carnet_fusion_famille_avant_2026-12-13.sql
-- 2. drop function carnet_certificat_absence(text, text, text, text, text, text);

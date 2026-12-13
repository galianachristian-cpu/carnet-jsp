-- Familles : envoi des pièces manquantes de la Fiche RH et propositions de mise à jour du profil du JSP.
-- À exécuter une fois dans Supabase (SQL Editor). Retour arrière en bas du fichier.
--
-- Trois NOUVELLES fonctions. Aucune fonction existante n'est modifiée, aucune table n'est modifiée,
-- aucune donnée existante n'est changée.
--
-- 1. carnet_docs_famille_ajouter : une famille envoie UNE pièce (photo ou PDF) pour SON enfant.
--    Le fichier va dans carnet_docs_rh (comme les certificats d'absence) : lisible seulement par l'admin et
--    les comptes spéciaux qui ont l'accès « fiche-rh ». La famille ne peut jamais le relire.
--    L'envoi est noté dans le carnet (docsFamille, statut « a_verifier ») : le chef de section le valide ou le refuse.
--    Un nouvel envoi du même type remplace l'envoi précédent encore « à vérifier » ou « refusé ».
-- 2. carnet_docs_famille_etat : la famille voit seulement QUELS types de pièces sont au dossier (jamais les fichiers).
-- 3. carnet_profil_proposer : la famille propose des corrections du profil (coordonnées, contacts d'urgence, tailles).
--    Rien n'est appliqué : la proposition est notée dans le carnet (demandesProfil, « en_attente »)
--    et le chef de section l'accepte (champ par champ) ou la refuse.

create or replace function carnet_docs_famille_ajouter(p_login text, p_pass text, p_type text, p_nom text, p_mime text, p_b64 text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb; moi text; jid jsonb; b bytea; nid uuid; data0 jsonb; x jsonb; garde jsonb := '[]'::jsonb;
  types text[] := array['identite', 'secu', 'autorisation', 'droitImage', 'contratEngagement', 'certificat', 'vaccins',
                        'psc1', 'natation', 'aptitudeSP', 'ficheRH', 'hepb', 'pv'];
begin
  begin u := carnet_verifier(p_login, p_pass);
  exception when sqlstate 'P0001' then return jsonb_build_object('ok', false, 'erreur', 'bloque'); end;
  if u is null then return jsonb_build_object('ok', false, 'erreur', 'identifiants'); end if;
  if carnet_doit_changer(u) then return jsonb_build_object('ok', false, 'erreur', 'mdp_a_changer'); end if;
  moi := u->>'jspId';
  if u->>'role' <> 'parent' or coalesce(moi, '') = '' then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  if not (coalesce(p_type, '') = any(types)) then return jsonb_build_object('ok', false, 'erreur', 'type'); end if;
  if p_mime not in ('application/pdf', 'image/jpeg', 'image/png', 'image/webp') then
    return jsonb_build_object('ok', false, 'erreur', 'format'); end if;
  b := decode(p_b64, 'base64');
  if octet_length(b) > 5 * 1024 * 1024 then return jsonb_build_object('ok', false, 'erreur', 'taille'); end if;

  select data into data0 from carnet_jsp_data where id = 'main' for update;
  select y->'id' into jid from jsonb_array_elements(coalesce(data0->'jsps', '[]')) y where y->>'id' = moi limit 1;
  if jid is null then return jsonb_build_object('ok', false, 'erreur', 'introuvable'); end if;

  -- L'envoi précédent du même type, encore à vérifier ou refusé, est remplacé
  for x in select * from jsonb_array_elements(case when jsonb_typeof(data0->'docsFamille') = 'array' then data0->'docsFamille' else '[]' end) loop
    if x->>'jspId' = moi and x->>'type' = p_type and x->>'statut' in ('a_verifier', 'refuse') then
      if x->>'statut' = 'a_verifier' then
        delete from carnet_docs_rh where id::text = x->>'id' and jsp_id = moi::bigint;
      end if;
    else
      garde := garde || jsonb_build_array(x);
    end if;
  end loop;
  if (select count(*) from carnet_docs_rh where jsp_id = moi::bigint) >= 40 then
    return jsonb_build_object('ok', false, 'erreur', 'trop'); end if;

  insert into carnet_docs_rh(jsp_id, type, nom, mime, taille, contenu, ajoute_par)
  values (moi::bigint, p_type, left(coalesce(nullif(p_nom, ''), 'document'), 150), p_mime, octet_length(b), b, u->>'login')
  returning id into nid;

  garde := garde || jsonb_build_array(jsonb_build_object('id', nid, 'jspId', jid, 'type', p_type, 'statut', 'a_verifier',
             'le', to_char(now() at time zone 'Europe/Paris', 'YYYY-MM-DD"T"HH24:MI:SS'), 'par', u->>'login'));
  update carnet_jsp_data set data = jsonb_set(data0, '{docsFamille}', garde), updated_at = clock_timestamp() where id = 'main';
  return jsonb_build_object('ok', true, 'id', nid);
end $$;
revoke execute on function carnet_docs_famille_ajouter(text, text, text, text, text, text) from public;
grant execute on function carnet_docs_famille_ajouter(text, text, text, text, text, text) to anon, authenticated;

create or replace function carnet_docs_famille_etat(p_login text, p_pass text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb; moi text; data0 jsonb;
begin
  begin u := carnet_verifier(p_login, p_pass);
  exception when sqlstate 'P0001' then return jsonb_build_object('ok', false, 'erreur', 'bloque'); end;
  if u is null then return jsonb_build_object('ok', false, 'erreur', 'identifiants'); end if;
  moi := u->>'jspId';
  if u->>'role' <> 'parent' or coalesce(moi, '') = '' then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  select data into data0 from carnet_jsp_data where id = 'main';
  return jsonb_build_object('ok', true,
    'types', coalesce((select jsonb_agg(distinct type) from carnet_docs_rh where jsp_id = moi::bigint), '[]'::jsonb),
    'envois', coalesce((select jsonb_agg(x) from jsonb_array_elements(case when jsonb_typeof(data0->'docsFamille') = 'array' then data0->'docsFamille' else '[]' end) x
                        where x->>'jspId' = moi), '[]'::jsonb),
    'profil', coalesce((select jsonb_agg(x - 'champs') from jsonb_array_elements(case when jsonb_typeof(data0->'demandesProfil') = 'array' then data0->'demandesProfil' else '[]' end) x
                        where x->>'jspId' = moi), '[]'::jsonb));
end $$;
revoke execute on function carnet_docs_famille_etat(text, text) from public;
grant execute on function carnet_docs_famille_etat(text, text) to anon, authenticated;

create or replace function carnet_profil_proposer(p_login text, p_pass text, p_champs jsonb)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare u jsonb; moi text; jid jsonb; data0 jsonb; propre jsonb := '{}'::jsonb; t jsonb := '{}'::jsonb; c jsonb; k text; n text; x jsonb;
  garde jsonb := '[]'::jsonb;
  textes text[] := array['dateNaissance', 'lieuNaissance', 'adresse', 'codePostal', 'ville', 'numSecu', 'telPere', 'telMere', 'telJSP', 'email'];
  contacts text[] := array['nom', 'prenom', 'lien', 'tel1', 'tel2'];
  tailles text[] := array['veste', 'poloTsi', 'pantalon', 'pantalonLongueur', 'casque', 'gants', 'chaussures', 'ceinture', 'parka',
                          'tshirtSport', 'vesteSport', 'pantalonSport', 'pantalonSportLongueur'];
begin
  begin u := carnet_verifier(p_login, p_pass);
  exception when sqlstate 'P0001' then return jsonb_build_object('ok', false, 'erreur', 'bloque'); end;
  if u is null then return jsonb_build_object('ok', false, 'erreur', 'identifiants'); end if;
  if carnet_doit_changer(u) then return jsonb_build_object('ok', false, 'erreur', 'mdp_a_changer'); end if;
  moi := u->>'jspId';
  if u->>'role' <> 'parent' or coalesce(moi, '') = '' then return jsonb_build_object('ok', false, 'erreur', 'acces'); end if;
  if p_champs is null or jsonb_typeof(p_champs) <> 'object' then return jsonb_build_object('ok', false, 'erreur', 'vide'); end if;

  -- Seuls les champs prévus passent, en texte court
  foreach k in array textes loop
    if jsonb_typeof(p_champs->k) = 'string' then propre := propre || jsonb_build_object(k, left(p_champs->>k, 200)); end if;
  end loop;
  foreach n in array array['contact1', 'contact2'] loop
    if jsonb_typeof(p_champs->n) = 'object' then
      c := '{}'::jsonb;
      foreach k in array contacts loop
        if jsonb_typeof(p_champs->n->k) = 'string' then c := c || jsonb_build_object(k, left(p_champs->n->>k, 100)); end if;
      end loop;
      if c <> '{}'::jsonb then propre := propre || jsonb_build_object(n, c); end if;
    end if;
  end loop;
  if jsonb_typeof(p_champs->'tailles') = 'object' then
    foreach k in array tailles loop
      if jsonb_typeof(p_champs->'tailles'->k) = 'string' then t := t || jsonb_build_object(k, left(p_champs->'tailles'->>k, 20)); end if;
    end loop;
    if t <> '{}'::jsonb then propre := propre || jsonb_build_object('tailles', t); end if;
  end if;
  if propre = '{}'::jsonb then return jsonb_build_object('ok', false, 'erreur', 'vide'); end if;

  select data into data0 from carnet_jsp_data where id = 'main' for update;
  select y->'id' into jid from jsonb_array_elements(coalesce(data0->'jsps', '[]')) y where y->>'id' = moi limit 1;
  if jid is null then return jsonb_build_object('ok', false, 'erreur', 'introuvable'); end if;

  -- Une nouvelle proposition remplace celle encore en attente
  for x in select * from jsonb_array_elements(case when jsonb_typeof(data0->'demandesProfil') = 'array' then data0->'demandesProfil' else '[]' end) loop
    if not (x->>'jspId' = moi and x->>'statut' = 'en_attente') then garde := garde || jsonb_build_array(x); end if;
  end loop;
  garde := garde || jsonb_build_array(jsonb_build_object('id', gen_random_uuid()::text, 'jspId', jid, 'statut', 'en_attente',
             'ts', (extract(epoch from now()) * 1000)::bigint, 'par', u->>'login', 'champs', propre));
  update carnet_jsp_data set data = jsonb_set(data0, '{demandesProfil}', garde), updated_at = clock_timestamp() where id = 'main';
  return jsonb_build_object('ok', true);
end $$;
revoke execute on function carnet_profil_proposer(text, text, jsonb) from public;
grant execute on function carnet_profil_proposer(text, text, jsonb) to anon, authenticated;

-- ── Retour arrière (si besoin) ──
-- drop function if exists carnet_docs_famille_ajouter(text, text, text, text, text, text);
-- drop function if exists carnet_docs_famille_etat(text, text);
-- drop function if exists carnet_profil_proposer(text, text, jsonb);
-- (les pièces déjà envoyées restent dans la Fiche RH ; les listes docsFamille et demandesProfil du carnet sont sans effet sans l'appli)

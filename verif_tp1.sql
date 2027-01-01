-- =====================================================================
--  verif_tp1.sql — Autocontrôle du TP 1 (à lancer quand vous voulez)
--    Docker ou Codespaces :   \i /workspace/tp1/verif_tp1.sql
--    Installation directe :   \i tp1/verif_tp1.sql
--  Chaque ligne affiche [OK] ou [A FAIRE]. Ce script ne modifie rien.
--  Lignes 1 à 7 : exercice guidé (G4, G5). Lignes 8 à 10 : A1.
-- =====================================================================

\pset footer off
SELECT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'novadistrib') AS base_ok \gset

\if :base_ok
\c novadistrib
\echo ''
\echo '=== Autocontrôle du TP 1 ==='
WITH t AS (
    SELECT count(*) FILTER (WHERE to_regclass('public.' || n) IS NOT NULL) AS nb_tables
    FROM unnest(ARRAY['categorie', 'produit', 'client', 'employe',
                      'commande', 'ligne_commande']) AS n
), nb AS (
    -- nombre de lignes d'une table, ou -1 si elle n'existe pas
    SELECT n,
           CASE WHEN to_regclass('public.' || n) IS NULL THEN -1
                ELSE (xpath('/row/c/text()',
                        query_to_xml('SELECT count(*) AS c FROM ' || n, false, true, '')))[1]::text::int
           END AS c
    FROM unnest(ARRAY['categorie', 'produit', 'client', 'employe', 'commande',
                      'ligne_commande', 'fournisseur', 'fournit']) AS n
)
SELECT etape AS "Étape", CASE WHEN ok THEN '[OK]' ELSE '[A FAIRE]' END AS "État"
FROM t, LATERAL (VALUES
    (1, '1. Les 6 tables du schéma existent', nb_tables = 6),
    (2, '2. employe.poste a un CHECK',
        EXISTS (SELECT 1 FROM pg_constraint
                WHERE conrelid = to_regclass('public.employe') AND contype = 'c'
                  AND pg_get_constraintdef(oid) LIKE '%poste%')),
    (3, '3. employe.id_chef est une clé étrangère vers employe',
        EXISTS (SELECT 1 FROM pg_constraint
                WHERE conrelid = to_regclass('public.employe') AND contype = 'f'
                  AND confrelid = to_regclass('public.employe'))),
    (4, '4. ligne_commande.id_prod est une clé étrangère vers produit',
        EXISTS (SELECT 1 FROM pg_constraint
                WHERE conrelid = to_regclass('public.ligne_commande') AND contype = 'f'
                  AND confrelid = to_regclass('public.produit'))),
    (5, '5. La clé primaire de ligne_commande est (id_cmd, num_ligne)',
        EXISTS (SELECT 1 FROM pg_constraint
                WHERE conrelid = to_regclass('public.ligne_commande') AND contype = 'p'
                  AND pg_get_constraintdef(oid) = 'PRIMARY KEY (id_cmd, num_ligne)')),
    (6, '6. Données : 3 catégories, 6 produits, 6 clients',
        (SELECT c FROM nb WHERE n = 'categorie') = 3
        AND (SELECT c FROM nb WHERE n = 'produit') = 6
        AND (SELECT c FROM nb WHERE n = 'client') = 6),
    (7, '7. Données : 4 employés, 4 commandes, 6 lignes',
        (SELECT c FROM nb WHERE n = 'employe') = 4
        AND (SELECT c FROM nb WHERE n = 'commande') = 4
        AND (SELECT c FROM nb WHERE n = 'ligne_commande') = 6),
    (8, '8. A1 : fournisseur existe, avec une clé primaire',
        EXISTS (SELECT 1 FROM pg_constraint
                WHERE conrelid = to_regclass('public.fournisseur') AND contype = 'p')),
    (9, '9. A1 : fournit a une clé primaire à 2 colonnes, 2 clés étrangères et fournit_prix_positif',
        EXISTS (SELECT 1 FROM pg_constraint
                WHERE conrelid = to_regclass('public.fournit') AND contype = 'p'
                  AND cardinality(conkey) = 2)
        AND (SELECT count(*) FROM pg_constraint
             WHERE conrelid = to_regclass('public.fournit') AND contype = 'f') = 2
        AND EXISTS (SELECT 1 FROM pg_constraint
                    WHERE conrelid = to_regclass('public.fournit') AND contype = 'c'
                      AND conname = 'fournit_prix_positif')),
    (10, '10. A1 : 3 fournisseurs et 4 lignes dans fournit',
        (SELECT c FROM nb WHERE n = 'fournisseur') = 3
        AND (SELECT c FROM nb WHERE n = 'fournit') = 4)
) AS v(num, etape, ok)
ORDER BY num;
\else
\echo ''
\echo '[A FAIRE] La base novadistrib n''existe pas.'
\echo '          Depuis bdr=# tapez :  CREATE DATABASE novadistrib;   puis relancez schema.sql.'
\endif
\pset footer on

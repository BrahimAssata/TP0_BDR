# TP 1 — Git et premier SQL (BDR · INPT 1A)

Dépôt de votre binôme. Clonez-le **dans** votre dossier `bdr` :

```
cd C:\bdr                 (macOS, Linux : cd ~/bdr)
git clone <lien de votre dépôt> tp1
```

| Fichier | Rôle |
|---|---|
| `schema.sql` | les `CREATE TABLE` (4 trous à compléter, puis vos 2 tables) |
| `donnees.sql` | les `INSERT` (29 lignes, puis les vôtres) |
| `verif_tp1.sql` | l'autocontrôle (ne pas modifier) |
| `requetes.sql` | vos requêtes Q1 à Q7 |
| `papier/` | la photo de votre feuille : `partie3.jpg` |
| `CR.md` | votre compte rendu |

**Règle du TP** : les requêtes Q1 à Q6 s'écrivent d'abord **sur papier**. La photo de la
feuille est commitée **avant** la première exécution : `git log` en garde la preuve.

Dans `psql` : `\i /workspace/tp1/schema.sql`, puis `\i /workspace/tp1/donnees.sql`.
L'énoncé complet est `TP1_Git_SQL.pdf`.

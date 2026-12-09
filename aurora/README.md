# Serveur Vanilla — fichiers personnalisés (branche `aurora`)

## Mise à jour en une commande (Git Bash)

```
cd /c/Servers/Sources/Eluna-CMaNGOS-Classic
./aurora/update.sh            # récupère core + Eluna + classic-db, vérifie les révisions, pousse sur le fork
./aurora/update.sh --build    # idem + compile + installe dans C:\Servers\Vanilla + recopie aurora/lua_scripts
```

Fermer `mangosd` et `realmd` avant `--build`.

## Contenu

- `update.sh` : script de mise à jour.
- `lua_scripts/extensions/ObjectVariables.ext` : version corrigée (ignore les objets déjà invalidés par CMaNGOS). Recopiée automatiquement par `--build`.
- `sql/frFR_from_tbc.sql` : copie les traductions françaises de `tbcmangos` vers `classicmangos`.
- `sql/fix_db_revision_z2839.sql` : réaligne `classicmangos` sur la révision du core quand classic-db est en avance (colonne `ImmunityFlags`).

## Mettre à jour la base monde

1. `./aurora/update.sh` et lire l'avertissement de révision.
2. Dans `classic-db` : `./InstallFullDB.sh`, option **2** (réinstalle uniquement `classicmangos`, comptes et personnages conservés).
3. Si `update.sh` indique que la base est en avance sur le core, appliquer le correctif adapté (le mot de passe est demandé) :
   ```
   "C:\Program Files\MariaDB 10.5\bin\mysql.exe" -u root -p -P 3309 classicmangos < aurora\sql\fix_db_revision_z2839.sql
   ```
   À adapter si la révision en avance n'est plus la même.
4. Réimporter les traductions françaises (la réinstallation les efface) :
   ```
   "C:\Program Files\MariaDB 10.5\bin\mysql.exe" -u root -p -P 3309 < aurora\sql\frFR_from_tbc.sql
   ```
5. Supprimer le dossier `WDB` du client.

Aucun mot de passe ni fichier `.conf` ne doit être commité dans ce dépôt.

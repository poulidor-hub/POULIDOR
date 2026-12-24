---
name: hub-mcp-usage
description: Use when you need to pilot, observe, or administer the Hub via the MCP server — list apps, check Hub health, discover services, manage users, inspect messages, trigger backups, or make raw API calls. Le savoir-faire (profils d'outils everyday / support / full, modèle de permissions SA/standalone, MCP vs code direct, sécurité) vit ici ; le catalogue exhaustif des 66 outils `hub_*` vit dans `HUBapp_TEMPLATE_base/docs/HUB_MCP.md` (copié dans `<app>/docs/HUB_MCP.md` par le générateur). Triggers on: "hubctl", "lister les apps du Hub", "état du Hub", "hub_app", "hub_user", "hub_message", "hub_backup", "MCP hub", "approuver une app", "hub_health", "profil MCP", "Tool inconnu".
argument-hint: 'What Hub operation to perform (list apps, check health, send message, discover services, audit logs, etc.)'
---

# Hub MCP Usage

Le serveur MCP `hub` dispose de **66 outils** (`hub_*`, paquet `hub-mcp` 0.17.x) et n'en expose qu'**un profil** à la fois (ci-dessous). Ils délèguent 100% des appels au Hub via `call_hub_endpoint(path, method, json)` ; chaque outil mappe vers un endpoint réel — pas de `curl`/`fetch` manuels. Pour la liste exhaustive des outils et signatures, voir **Catalogue complet** ci-dessous.

## Profils d'outils (`everyday` / `support` / `full`)

Depuis hub-mcp 0.17.0, le serveur n'expose qu'**un profil** de son registre ; un outil hors profil n'a pas non plus de handler dispatché. Résolution : `--profile <nom>` (argv, forme `--profile=<nom>` acceptée) > `HUB_MCP_PROFILE` (env) > défaut `everyday` ; profil inconnu → message clair, exit 2.

| Profil | Outils | Contenu |
|---|---|---|
| `everyday` (défaut) | 21 | Observer et communiquer : santé et config du Hub, docs et changelog, apps et utilisateurs en lecture, messages, découverte et appel de services, état du parc |
| `support` | 46 | `everyday` + diagnostiquer et réparer : audit, backups, enregistrement, atelier, diagnostic auth |
| `full` | 66 | Tout : écritures admin (apps, utilisateurs), appels bruts et opérations destructrices |

Un outil qui répond `Tool inconnu: …` est presque toujours hors du profil courant. Dans le parc, la bascule est explicite et jamais implicite : `<méta>/scripts/parc-mcp-profile` affiche l'état ; `<profil>` écrit `HUB_MCP_PROFILE` dans le `.secrets` du méta (sourcé par `mcp-hub.sh` au lancement) ; `<profil> --apps` l'écrit aussi dans l'entrée MCP `hub` du `opencode.json` des apps. Effective au redémarrage du serveur MCP.

## ⚠️ Modèle de permissions — mode app (SA) vs standalone (admin)

Le Hub sépare `get_current_user` (rejette les **Service Accounts** → `403 "Endpoint réservé aux utilisateurs"`) de `get_current_entity` (accepte USER **et** SA). Le MCP dispose de **deux modes** (`_LazyHubClient`) :

| Mode | Token utilisé | Endpoints accessibles | Quand l'utiliser |
|------|---------------|----------------------|------------------|
| **App** (dans une app générée) | Service Account (M2M) | Publics + M2M + backups per-app + discovery | Depuis une app (le SA ne peut **pas** se faire passer pour un utilisateur) |
| **Standalone** (méta-repo) | Utilisateur admin (`HUB_ADMIN_USERNAME/PASSWORD`) | **Tous** les endpoints | Piloter le Hub en admin depuis POULIDOR (apps/users/audit/messages admin) |

- En **mode app**, les outils admin/user (`hub_app_list`, `hub_user_*`, `hub_audit_*`, `hub_message_send`, etc.) renvoient `403`. C'est **attendu**, pas un bug.
- Pour débloquer ces outils, passer en **mode standalone** : définir `HUB_BASE_URL`, `HUB_ADMIN_USERNAME`, `HUB_ADMIN_PASSWORD` (ex: dans `.secrets` sourcé par `~/.bashrc`) et lancer le MCP depuis le méta-repo.
- Utilisables en mode app (jeton de Service Account), **selon le profil exposé** :
  - `everyday` : `hub_health`, `hub_system_time`, `hub_config`, `hub_docs_get`, `hub_docs_sections`, `hub_changelog_get`, `hub_changelog_diff`, `hub_discover_services`, `hub_call_service`, et `hub_parc_state` en mode dégradé (seuls `hub.health` et `hub.time` sont renseignés) ;
  - `support` : en plus `hub_app_register`, `hub_message_m2m_send`, `hub_auth_get_jwks`, `hub_backup_list`, `hub_backup_get_latest` ;
  - `full` : en plus `hub_app_get_credentials`, `hub_app_regenerate_secret`, `hub_auth_get_m2m_token`, `hub_raw_call`.

  Les autres outils du profil (`hub_app_list`, `hub_app_get`, `hub_user_*`, `hub_auth_me`, `hub_message_*` hors M2M…) exigent un utilisateur.
- `hub_backup_download` (profil `support`) appelle `GET …/backup/{id}/export`, chemin que le Hub ne sert qu'en `POST` (le téléchargement est `GET …/download`) : outil à considérer en défaut tant que `hub-mcp` ne l'a pas corrigé (constaté sur 0.17.2).
- Le mode app suppose le client `backend.hub_client` importable (apps fork). Une app fine générée ne l'a plus : `mcp-hub.sh` lance le serveur sans ce module, qui retombe en mode standalone si `HUB_BASE_URL` + `HUB_ADMIN_USERNAME` + `HUB_ADMIN_PASSWORD` sont fournis (`.secrets`), et échoue sinon au premier appel d'outil (« aucun backend utilisable »).

## Sécurité — rétrogradation `ask`

Les outils **destructeurs** sont rétrogradés en mode `ask` par le plugin `.opencode/plugins/hub.ts` : l'agent **doit obtenir une confirmation explicite** avant exécution. Concerne notamment :
- `hub_app_delete`, `hub_app_approve`, `hub_app_toggle_active`
- `hub_backup_restore`, `hub_backup_delete`, `hub_app_regenerate_secret` (révoque l'ancien secret)

Toute commande shell destructrice (`rm -rf`, `docker compose down -v`, `DELETE_DATA`, `drop database`, `git push --force`, `clean-all`) est également rétrogradée. Liste exhaustive et mécanisme dans `.opencode/plugins/hub.ts`.

## MCP vs code direct

| Situation | Utiliser | Raison |
|-----------|----------|--------|
| Observer l'état (lister, vérifier, diagnostiquer) | MCP `hub_*` | Plus rapide, pas besoin d'écrire du code |
| Appeler un service dans une route backend | `hub_client.call_discovered_service()` | Code applicatif, doit vivre dans le fichier |
| Envoyer une notification | `hub_client.send_user_message()` | Code applicatif |
| Faire un appel brut non couvert | `hub_raw_call` | Flexibilité max |
| Tâche admin ponctuelle | MCP `hub_*` (mode standalone) | Pas besoin de persister du code |

## Catalogue complet

Le catalogue exhaustif (outils par domaine, signatures, badges 🔓/🔒 de permissions, outils retirés, cas d'usage typiques) vit dans le gabarit : `HUBapp_TEMPLATE_base/docs/HUB_MCP.md` — le générateur le copie dans chaque app générée (`<app>/docs/HUB_MCP.md`), le socle n'en garde pas de copie. C'est un miroir du dépôt `hub-mcp` ; en cas de doute, la liste réelle est celle exposée par le serveur MCP actif.

## Références

| Réf | Chemin |
|-----|--------|
| Catalogue des outils | `HUBapp_TEMPLATE_base/docs/HUB_MCP.md` (copié dans `<app>/docs/HUB_MCP.md`) |
| Serveur MCP (source canonique) | dépôt `hub-mcp` (`hub_mcp/tools.py`, 66 outils) — consommé comme **paquet** |
| Installation / version (gabarit et apps) | `mcp-hub.sh` + `HUB_MCP_VERSION` (`.env`, défaut 0.17.2) ; venv partagé `~/.local/share/poulidor/hub-mcp/venv` ; vérif : `make hub-mcp-check` |
| Client standalone (admin) | installé dans le venv : `~/.local/share/poulidor/hub-mcp/venv/bin/python -m hub_mcp.standalone_client` (mode `HUB_ADMIN_*`) |
| Plugin sécurité | `.opencode/plugins/hub.ts` (rétrogradation des ops destructrices) |
| hub_client (mode app) | `backend/hub_client.py` (apps fork — importé par le MCP en mode app ; dans le socle : `backend/hub_socle/hub_client.py`) |
| Profils d'outils | dépôt `hub-mcp` (`hub_mcp/tools.py` : `PROFILE_*_IDS`, `resolve_profile`) ; bascule parc : `<méta>/scripts/parc-mcp-profile` |
| Déclaration MCP | `opencode.json` (entrée du serveur `hub`) |

---
name: hub-ecosystem
description: 'Use when working on the POULIDOR HUB application ecosystem. Covers the full architecture: the seven repositories of the park and where the source of truth of each version lives, the application model (socle, create_app(), thin apps, fork apps, the two hybrids), and the Hub-app integration contract as implemented in the code (auth, refresh, M2M, JWT validation, SSE — one file path per claim), plus how an app joins the park. Use this to understand how the entire stack fits together before touching any app.'
---

# HUB Ecosystem — carte vérifiée du parc

Aperçu de POULIDOR pour une session racine, vérifié dans le code le 23 décembre 2026. Chaque
affirmation renvoie à un fichier : **en cas de doute, le fichier gagne**, et un chemin qui
n'existe plus est le signal que cette carte a vieilli. Aucun numéro de version n'est écrit
ici : ils se lisent dans les fichiers du §1. Les chemins sont relatifs à la racine du parc.

## 1. Les sept dépôts, et le fichier qui fait foi pour leur version

| Dépôt (dossier du parc) | Rôle | Source de vérité de la version | Dérivés, outillage |
|---|---|---|---|
| **POULIDOR** (méta, ce dépôt) | documentation, runbooks, scripts transverses | `VERSION` | affichage : `scripts/sync-parc-version.sh` |
| `HUB_base` — le Hub | SSO, registre des apps, messagerie, sauvegardes | `HUB_base/VERSION` | bump : `HUB_base/sync_version.py` ; dérivés `HUB_base/INTEGRATION.md`, `HUB_base/frontend/public/index.html` |
| `HUBsocle` — le socle | code de base mutualisé et versionné des apps | `HUBsocle/VERSION` | `HUBsocle/scripts/sync_version.py` → `HUBsocle/backend/hub_socle/__version.py`, `HUBsocle/frontend/package.json` |
| `HUBapp_TEMPLATE_base` — le gabarit | moule des apps (FastAPI + React) | `HUBapp_TEMPLATE_base/VERSION` | `HUBapp_TEMPLATE_base/scripts/bump_version.py` (cibles `bump-*` du `HUBapp_TEMPLATE_base/Makefile`) |
| `HUBCSS` | design system servi aux apps | `HUBCSS/package.json` | — |
| `hubctl_src` — hubctl | CLI d'administration du parc | `hubctl_src/VERSION` | `hubctl_src/hubctl_cli/pyproject.toml` |
| `hub-mcp` | serveur MCP : piloter le Hub depuis un assistant | `hub-mcp/pyproject.toml` | — |

- Les six composants sont des sous-modules du méta (`.gitmodules`) ; chacun des sept dépôts a
  son `CHANGELOG.md` à sa racine.
- `scripts/parc-meta-check` signale un sous-module dont le checkout diverge du pointeur
  commité par le méta. Bump, dérivés, CHANGELOG de release : skill `release-on-main`.
- `docs/IA_RESSOURCES.md` pose la règle « aucune app n'embarque sa propre IA ».

## 2. Modèle applicatif

- **Socle** (`HUBsocle/`) : le transverse mutualisé — paquet pip `hub-socle` (factory
  `create_app()`, auth, client Hub, modules transverses), paquet npm `@poulidor/hub-socle`
  côté front, images de base, crate Rust `hub-client` — `HUBsocle/README.md`,
  `HUBsocle/backend/hub_socle/app.py`.
- **App fine** : le backend se réduit à `create_app()` plus les routers métier, et l'image
  dérive de `poulidor/socle-api` ; le gabarit lui-même est une app fine —
  `HUBapp_TEMPLATE_base/backend/main.py`, `HUBapp_TEMPLATE_base/Dockerfile.backend`.
- **Variante Rust** (`--backend rust`) : même contrat, backend en crate axum avec la crate
  `hub-client` embarquée — `HUBsocle/docs/REFERENCE-APP-FINE.md` (§9), `HUBsocle/rust/`.
- **App fork** : née avant la conversion du gabarit, elle embarque encore sa copie du
  transverse (`hub_auth`, `hub_client`, `outbox`…) ; la conversion se fait app par app —
  `docs/guide-developpement-template.md` (§3.1), `HUBsocle/README.md`, skill `migrate-app-to-socle`.
- **Les deux hybrides** : des apps fines qui ont gardé un reste de transverse forké — l'une
  côté backend, avec `backend/hub_auth.py` et `backend/hub_client.py` dans l'app, l'autre
  côté frontend, avec `frontend/src/context/AuthContext.jsx`. Deux au 23 décembre 2026, à
  revérifier par `ls APPS/*/backend/hub_auth.py APPS/*/frontend/src/context/AuthContext.jsx`.
  Elles relèvent de `migrate-app-to-socle`.

## 3. Contrat app ↔ Hub, tel que le code l'implémente

L'API du Hub vit dans `HUB_base/hub/app/`. Côté app, le contrat est porté par le socle.
Le jeton passe dans l'URL (`?token=`) partout où `EventSource` est utilisé.

- **Authentification utilisateur.** Depuis le dashboard,
  `POST /api/auth/apps/{app_slug}/launch` rend un `access_token`, un `refresh_token` et
  l'URL d'entrée de l'app — `HUB_base/hub/app/routes/auth.py`. Le front de l'app lit ces
  deux jetons dans l'URL de retour ; sans jeton, il renvoie vers le Hub avec l'adresse de
  retour en paramètre `callback` — `HUBsocle/frontend/src/context/AuthContext.jsx`.
- **Refresh.** `POST /api/auth/token/refresh`, refresh token dans le corps de la requête,
  roté à chaque appel — `HUB_base/hub/app/routes/auth.py`. Le front renouvelle 120 s avant
  l'expiration — `HUBsocle/frontend/src/context/AuthContext.jsx`.
- **M2M.** `POST /api/apps/register`, appelé depuis le réseau Docker, rend `client_id` et
  `client_secret` ; l'app reste `pending` jusqu'à approbation admin
  (`POST /api/apps/{slug}/approve`) — `HUB_base/hub/app/routes/apps.py`. Côté app :
  `register()`, jeton obtenu par `POST /api/auth/token` (`grant_type=client_credentials`),
  credentials gardés dans un fichier local en mode `0600`, `depends.yaml` envoyé au Hub,
  appels inter-apps par `call_discovered_service` — `HUBsocle/backend/hub_socle/hub_client.py`.
- **Validation JWT.** Le Hub publie ses clés : `GET /api/auth/.well-known/jwks.json` —
  `HUB_base/hub/app/routes/auth.py`. L'app décode en `RS256` avec vérification de
  l'expiration, clé prise du JWKS du Hub (cache local, repli sur la clé PEM) ; le rôle de
  l'utilisateur dans l'app vient du claim `apps` du jeton, gardes `require_role`,
  `require_role_or_service`, `require_service_account` — `HUBsocle/backend/hub_socle/auth.py`.
- **SSE.** Notifications du Hub vers les fronts : `GET /api/events/stream`, avec le jeton et
  le slug de l'app en paramètres — `HUB_base/hub/app/routes/events.py`,
  `HUBsocle/frontend/src/context/AuthContext.jsx`. Temps réel propre à l'app :
  `GET /api/events/stream`, alimenté par `emit_event` —
  `HUBsocle/backend/hub_socle/routes/events.py`, `HUBsocle/backend/hub_socle/events.py`,
  `HUBsocle/frontend/src/hooks/useLiveEvents.js`. Message d'une app vers une autre :
  `POST /api/messages/m2m/send` — `HUB_base/hub/app/routes/messages.py`.

## 4. Comment une app rejoint le parc

1. **Naître ou arriver.** App neuve : `bash scripts/create_app.sh <slug> [--backend rust]`,
   depuis la racine du méta, crée `APPS/<slug>/` (Python : gabarit copié puis
   `HUBapp_TEMPLATE_base/ACTIONS/PYTHON/INITIALISE.py` ; Rust : `HUBsocle/INITIALISE.py`) —
   skill `create-hub-app`. App existante : `./hubctl app install <url-git>` —
   `hubctl_src/hubctl_cli/actions.py`.
2. **Se décrire.** Deux manifestes à la racine de l'app : `hub-app.yaml` (certificat,
   schéma `hub.poulidor/v1`) et `depends.yaml` (dépendances inter-apps) —
   `HUBapp_TEMPLATE_base/hub-app.yaml`, `HUBapp_TEMPLATE_base/depends.yaml`, lus côté Hub
   par `HUB_base/hub/app/hub_app_manifest.py`.
3. **Prendre sa place.** `make sync-env && make up` :
   `HUBapp_TEMPLATE_base/ACTIONS/PYTHON/allocate_ports.py` obtient ports et sous-réseau du
   Hub (`POST /api/apps/allocate-ports`) ; au boot le backend s'enregistre (§3, M2M).
   Variables d'une app : `HUBapp_TEMPLATE_base/.env.example`.
4. **S'appuyer sur le socle.** Les images se construisent en local
   (`./hubctl socle build`, `hubctl_src/hubctl_cli/socle.py`) ; l'app épingle la sienne par
   `APP_SOCLE_VERSION` (`HUBapp_TEMPLATE_base/docker-compose.yml`) ; `./hubctl socle status`
   signale la dérive de la flotte.

## 5. Affirmations à ne plus répéter

Elles circulent encore ; le code ne les porte plus :

- Un échange de code par `POST /api/auth/exchange` : aucune route de ce nom dans
  `HUB_base/hub/app/routes/auth.py` ; les jetons arrivent dans l'URL de retour (§3).
- `jwt.decode(..., audience=<slug>, issuer="hub")` : `HUBsocle/backend/hub_socle/auth.py`
  ne passe ni `audience` ni `issuer`.
- Un refresh token dans un cookie HttpOnly : `HUBsocle/frontend/src/context/AuthContext.jsx`
  l'envoie dans le corps de la requête.
- Un jeton d'amorçage (`X-Hub-Bootstrap-Token`) et les réglages « strict / legacy » :
  plus aucune occurrence dans `HUB_base/hub/app/` ; seul `HUB_base/docker-compose.yml`
  passe encore `LEGACY_COMPAT_ENABLED` au conteneur, que le code ne lit plus.
- `HUB_base/INTEGRATION.md` reste la référence vue du Hub, mais il ne parle pas du socle :
  les modules qu'il décrit viennent de `HUBsocle/` dans une app fine.

## 6. Où lire la suite

| Besoin | Où lire |
|---|---|
| Qui fait quoi dans le parc | `README.md`, `docs/guide-hub/architecture.html`, `docs/guide-hub/presentation.html` |
| Installer, ajouter une app, piloter | `docs/guide-hub/installation.html`, `docs/guide-hub/attention-ajouter-app.html`, `docs/guide-hub/hubctl.html` |
| Contrat d'intégration vu du Hub | `HUB_base/INTEGRATION.md` |
| Anatomie d'une app fine, variante Rust | `HUBsocle/docs/REFERENCE-APP-FINE.md`, `HUBsocle/README.md` |
| Développer dans une app | `docs/guide-developpement-template.md` |
| IA : ressources partagées du parc | `docs/IA_RESSOURCES.md` |
| Mettre à jour | `docs/ops/mise-a-jour.md` |

Skills voisins : `create-hub-app` (créer), `migrate-app-template` (aligner une app sur le
gabarit), `migrate-app-to-socle` (convertir une app fork), `hub-oidc-manager` (SSO d'une app
externe par OIDC), `app-workshop-mover` (atelier), `deploy-troubleshoot` (diagnostiquer un
déploiement), `agent-isolation-git` et `release-on-main` (git), `vm-lab` (reproduire sur VM).

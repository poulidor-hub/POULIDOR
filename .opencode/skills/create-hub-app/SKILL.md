---
name: create-hub-app
description: Use when the user wants to create or scaffold a new application on the HUB. Full workflow: ask ONE question (Python or Rust), derive slug and display name from the request, run create_app.sh (seul point d'entrée — une commande, les deux backends : INITIALISE.py est lancé par le script côté Python), first boot with health check (make sync-env && make up), and review backend conventions. Triggers on any request involving "créer une app", "nouvelle application", "scaffold une app", "démarrer une app Hub", or "générer une app depuis le template". Also covers the Rust backend variant (`--backend rust` — routé vers le générateur v2 `HUBsocle/INITIALISE.py`, crate axum avec hub-client embarquée, pour proxy/dataplane/haut débit).
argument-hint: 'App to create (what it is for, and python or rust — default python ; slug and display name are derived from the request)'
---

# Create Hub App

Workflow complet pour créer/scaffolder une nouvelle application sur le Hub POULIDOR depuis le template canonique `HUBapp_TEMPLATE_base`. Hybride : **autonome** sur les phases mécaniques (scaffold, INITIALISE, make, tests), **collaboratif** sur les choix métier (modèles, routes, intégration spécifique).

**Une seule question, une seule commande.** L'utilisateur répond « Python ou Rust ? » ; le slug et le nom se déduisent de sa demande. Puis `bash scripts/create_app.sh <slug> [--backend rust] [--name "Nom affiché"]` produit une app **prête** — backend **Python** (défaut) : copie du template puis `INITIALISE.py`, tous deux lancés **par le script** (zéro question) ; backend **Rust** : générateur v2 `HUBsocle/INITIALISE.py`, qui crée l'app clé en main. Plus de type, de fiche client ni de ports à choisir : les deux chemins livrent une application `business` au certificat Hub valide ; la seule étape suivante est `make sync-env && make up` (Phase B → D), qui crée ou complète le `.env` (côté Python il existe déjà, overrides de chemin inclus ; côté Rust il n'existe pas avant `make sync-env`).

## Checklist

| Phase | Étape | Autonomie |
|-------|-------|-----------|
| **A** | Une seule question : Python ou Rust ? (slug et nom dérivés de la demande) | Guide le user, propose valeurs |
| **B** | Créer avec `create_app.sh` — une commande, les deux chemins (Python : template + INITIALISE inclus ; Rust : générateur v2) | Autonome |
| **C** | Options avancées (`--tool`, `--profile`, `--interactive`) — à ne pas proposer | Information |
| **D** | Premier boot et healthcheck | Autonome |
| **E** | Vérifier les conventions backend | Information |
| **F** | Transition vers l'intégration métier | Information |

## Phase A — Une seule question : Python ou Rust ?

**La seule question à poser** : « Python ou Rust ? » (défaut : **Python**). Si l'utilisateur hésite, rappeler les critères en trois lignes :

| Profil | Backend |
|--------|---------|
| Proxy, dataplane, transfert haut débit, taux de requêtes élevé | **Rust** (`--backend rust`) — mémoire prévisible, CPU maîtrisé, footprint < 100 Mo |
| CRUD métier, apps à forte intégration socle, vélocité dev prioritaire | **Python** (défaut) — goulot = DB/réseau, accès natif au socle, écosystème de skills existant |
| Engine externe wrappé (Gotenberg, Nominatim…) | **Python** — pattern historique inchangé |

En cas de doute : **Python** (défaut). Seuils à réévaluer après quelques mois d'apps Rust en usage réel (spéc « Variante Rust » §9). Détails : `HUBsocle/docs/REFERENCE-APP-FINE.md` §9.

**Le reste se déduit de la demande — sans question supplémentaire :**

1. **Slug** : identifiant unique de l'app, dérivé du nom demandé (`^[a-z][a-z0-9-]*[a-z0-9]$`, 3 caractères min, les deux backends — contrat Hub, pas de souligné). Exemples : `mon-app`, `factures`, `exemple-app`. Si la demande ne permet pas d'en déduire un, en proposer un et confirmer en une phrase — jamais de formulaire.
2. **Nom affiché** : le nom lisible donné par l'utilisateur, transmis via `--name "Nom affiché"` (ex. « Facturation », « Gestion documentaire ») ; sans `--name`, défaut = slug humanisé (`mon-app` → « Mon App »).
3. **Type** : rien à demander — l'app est une application métier (`business`, type par défaut du certificat Hub). `tool` (outil interne) est une option avancée, sur demande explicite uniquement (Phase C).
4. **Ports** : rien à demander — laissés vides, le Hub les alloue au `make sync-env` (Phase D).
5. **Fiche client, licence** : pas demandés à la création (option avancée `--profile`, Phase C ; la description par défaut vaut « Application <nom> »).

Si le user n'a pas de préférence explicite : backend=`python`, ports=auto.

## Phase B — Une commande : `create_app.sh`

```bash
bash scripts/create_app.sh <slug> [--backend rust] [--name "Nom affiché"]
```

**Une commande, deux chemins** — le script route par backend (défaut : `python`) et, sur les deux, l'app est **prête** pour la Phase D :

| | Backend Python (défaut) | Backend Rust (`--backend rust`) |
|---|---|---|
| Générateur | Template canonique `HUBapp_TEMPLATE_base` copié dans `APPS/<slug>` (sans `.git` ni artefacts locaux), puis **`INITIALISE.py` lancé par le script** (mode auto, `--yes --force-slug <slug>`, zéro question) | Générateur v2 `HUBsocle/INITIALISE.py` (via `exec` : code de sortie propagé tel quel) |
| Slug | `^[a-z][a-z0-9-]*[a-z0-9]$`, 3 caractères min — une seule règle pour les deux chemins | idem |
| Garde-fous | submodule `HUBapp_TEMPLATE_base` initialisé (`Makefile` + `backend/` + `ACTIONS/PYTHON/INITIALISE.py`) + `python3` | `HUBsocle/INITIALISE.py` présent + `python3` |
| Résultat | **app prête** : personnalisée (`.env` réécrit, puis overrides de chemin), certificat `hub-app.yaml` **`type: business`**, `INITIALISE.py` auto-supprimé, scripts d'action générés. Pas de git (copie sans `.git`) | app complète : **git init** (branche `main`) + commit **0.1.0**, ports API/frontend **détectés libres dans le pool d'allocation du Hub** (9000-9499 / 4200-4699) et subnet détecté libre, `hub-app.yaml` + `depends.yaml` générés |
| Ensuite | Phase D (`make sync-env && make up`) | Phase D (`make sync-env && make up`) |

Commun aux deux chemins, **avant tout effet de bord** : exactement un argument positionnel (le slug) ; refuse si `APPS/<slug>` existe déjà (exit 1) ; `-h`/`--help` → usage, exit 0 ; toute autre option, backend inconnu ou slug invalide → usage/erreur, exit 1 — **rien n'est jamais avalé en silence**. `--name` est accepté sur les deux chemins et doit être suivi d'une valeur **non vide**, ne commençant pas par `-` et sans guillemet double, antislash ni saut de ligne (refusés de même) : `--name ""`, `--name=` ou `--name` sans valeur → usage, exit 1, **avant tout effet de bord** (jamais remplacé par le slug humanisé) ; seul un `--name` absent déclenche le nom par défaut. `--tool` et `--no-init` sont réservés au backend Python (refusés avec `--backend rust`). Test de régression : `scripts/tests/test_create_app.sh`.

**Chemin Python (défaut) — ce que fait le script** (`scripts/create_app.sh`) :
- Valide le slug (même règle que Rust, contrat Hub) et refuse si `APPS/<slug>` existe déjà.
- **Garde-fous** : vérifie que le submodule `HUBapp_TEMPLATE_base` est initialisé (`Makefile` + `backend/` + `ACTIONS/PYTHON/INITIALISE.py`) et que `python3` est présent. Sinon, suggère :
  ```bash
  git submodule update --init HUBapp_TEMPLATE_base
  ```
- Copie le template vers `APPS/<slug>` **sans `.git`** (rsync avec exclusions, ou `cp -r` + nettoyage) ni les artefacts locaux du poste (`.worktrees`, `__pycache__`, `.pytest_cache`, `node_modules`, `dist`).
- Lance `INITIALISE.py "<nom>" --yes --force-slug <slug>` (mode auto, zéro question). **Retour arrière** : si INITIALISE échoue (code ≠ 0 ou script non auto-supprimé), le dossier `APPS/<slug>` est supprimé et le code de sortie propagé — corriger la cause puis relancer la même commande (l'indice de relance la rejoue telle que fournie). Retour arrière aussi si le certificat ne reflète pas la demande (`hub-app.yaml` doit déclarer `type: business`, `tool` avec `--tool`) : un template < 2.41.0 livre `tool` en mode auto → message « template ≥ 2.41.0 requis ».
- Ajoute **ensuite** aux `.env` les overrides de chemin (car le Makefile est un niveau plus profond ; INITIALISE réécrit `.env`, ils doivent venir après) :
  ```
  HUB_STACK_DIR=../..
  HUB_MCP_SRC=../../hub-mcp/hub_mcp
  ```
- Affiche l'étape suivante : `cd APPS/<slug> && make sync-env && make up`.

**Chemin Rust (`--backend rust`)** : le script exécute `python3 HUBsocle/INITIALISE.py --slug <slug> --name "<nom>" --backend rust --target APPS/<slug>`. Le générateur v2 crée l'app lui-même (arborescence, crate, manifestes Hub, git init + commit `0.1.0`) puis affiche ses NEXT STEPS (`make sync-env && make up`) ; le backend Python du template n'est **pas** copié (pas de `backend/` FastAPI, pas de wrapper `INITIALISE.*`) — seule l'infra commune est reprise (Makefile, nginx, scripts, `ACTIONS`, `.opencode`). Nom affiché : `--name`, sinon le slug humanisé (`mon-app` → « Mon App »). Détail : sous-section « Backend Rust » de la Phase C.

**Points d'attention :**
- Le script est toujours exécuté depuis la racine du méta-repo.
- Si le submodule n'est pas initialisé, `create_app.sh` échoue avec un message clair — ne pas contourner.
- Le script crée `APPS/` si absent (`mkdir -p`).
- Backend Rust : ne lance **pas** `python INITIALISE.py` dans l'app générée — elle est déjà complète, et le `INITIALISE.py` du template rejette de toute façon `--backend`.

**Mode atelier (dev)** : une app se crée toujours dans `APPS/<slug>`. Le bac à sable est un cycle séparé, créé après coup : `./hubctl atelier <slug>` (ou la vue Santé du Hub) démarre un 2e projet compose `<slug>-ws` avec un clone de la DB, piloté par `APPS/<slug>/.workshop.env`. Voir le skill `app-workshop-mover`.

## Phase C — Options avancées (ne pas proposer)

Le flux par défaut (Phase B) n'en a pas besoin : ne les mentionner que si l'utilisateur les demande explicitement.

- **`--tool`** — outil interne (certificat Hub `spec.type: tool` au lieu de `business`) : `bash scripts/create_app.sh <slug> --tool` (Python uniquement ; template ≥ 2.41.0).
- **`--profile fiche.json`** (livraison client : fiche client + licence) ou **`--interactive`** (questions guidées) : `bash scripts/create_app.sh <slug> --no-init`, puis `cd APPS/<slug> && python3 INITIALISE.py --profile fiche.json --yes` (ou `--interactive`). ⚠ `INITIALISE.py` réécrit `.env` et efface les overrides de chemin ajoutés par `--no-init` : ré-ajouter ensuite `HUB_STACK_DIR=../..` et `HUB_MCP_SRC=../../hub-mcp/hub_mcp` si besoin (le Makefile les détecte sinon).

### Pour information — ce que fait INITIALISE (backend Python)

**Ce script est celui du template : backend Python uniquement.** Toute option hors `--profile`, `-y`/`--yes`, `--interactive`, `--force-slug`, `--tool`, `--clean`, `--demo` et le nom positionnel (ou fichier `.json`) est **rejetée** (exit 1) — jamais avalée en silence. En particulier `--backend rust` (ainsi que `--be`, `--api`, `--frontend`, `--fe`) affiche un message qui oriente vers `bash scripts/create_app.sh <slug> --backend rust` / `HUBsocle/INITIALISE.py` ; `--help` affiche l'usage (exit 0). Une app backend Rust **ne passe pas par ici** : elle est entièrement générée en Phase B (cf. « Backend Rust » ci-dessous).

Le script exécute **12 étapes** séquentielles (`HUBapp_TEMPLATE_base/ACTIONS/PYTHON/INITIALISE.py` — un wrapper racine `INITIALISE.py` délègue via `os.execv`) :

| # | Étape | Fichier cible |
|---|-------|---------------|
| 1 | Création `.env` | `.env` (depuis `.env.example`, `APP_VERSION=0.0.1`) |
| 2 | MAJ `.env.example` | `.env.example` |
| 3 | MAJ `docker-compose.yml` | slug, ports fallback |
| 4 | MAJ `Dockerfile.frontend` | ARGs `VITE_*` |
| 5 | MAJ `frontend/index.html` | titre HTML |
| 6 | MAJ `frontend/package.json` | `name` + `version=0.0.1` |
| 7 | **Personnalisation des tests backend** | `backend/tests/*.py` — `APP_SLUG` conftest + motifs `mon-app`/`Mon Application` ; `EXPECTED_TYPE` du test certificat mappé sur le kind |
| 8 | Réinit `VERSION` | `VERSION` → `0.0.1` |
| 9 | Réinit doc | `CHANGELOG.md` + `README.md` |
| 10 | Nettoyage obsolètes | supprime `frontend/config.js` vestige + `__pycache__` |
| 11 | **Certificat Hub** | `hub-app.yaml` — name/slug/description substitués ; kind `tool` → `spec.type: tool`, sinon `business` |
| 12 | Génération `LICENSE.md` | propriétaire client ou générique |

> **Historique** : les étapes ciblant l'ancienne génération (`backend/config.py`,
> `Header.jsx`, `src/config.js`) ont été retirées en 2.38.0 — depuis 2.35.0
> (app fine sur socle) ces fichiers n'existent plus dans le gabarit, et leur
> absence faisait échouer tout scaffold (exit 1, pas de scripts d'action ni
> de self-destruct) pendant 18 jours. Filet E2E ajouté : `backend/tests/test_initialise_e2e.py`.

**Flags importants :**
- Mode auto (défaut) : `python INITIALISE.py "<Nom>"` (nom positionnel) — crée l'app **sans questions**, type **`business`** par défaut (template ≥ 2.41.0), slug dérivé du nom. C'est le mode que `create_app.sh` lance pour vous : ne pas l'exécuter à la main dans le flux par défaut.
- `--yes` / `-y` : saute la confirmation du récapitulatif — indispensable en non-interactif (sans `--yes`, stdin fermé ⇒ annulation).
- `--force-slug <slug>` : **mode auto uniquement** — impose le slug au lieu de le dériver du nom (c'est ce que passe `create_app.sh`) ; sans effet avec `--profile` ou `--interactive`.
- `--profile fichier.json` : lit les infos depuis un profil client JSON (format `HUBapp_TEMPLATE_base/docs/client-profile.example.json`). ⚠️ **Seul ne suffit pas** : le récap `confirm_settings()` attend quand même une confirmation stdin → pour un flux réellement non-interactif (agent), ajouter `--yes`.
- `--interactive` : force le mode guidé (type, slug, nom, ports, Hub, licence).
- `--tool` : mode auto uniquement — outil interne (type `tool` au lieu de `business`) ; refusé avec `--profile`/`--interactive` ou sans nom positionnel.
- `--clean` (défaut) : nettoie le contenu de démonstration (modèles `Item`/`TestData`, routes `items.py`/`test_data.py`, composants frontend de démo). Produit un squelette minimal prêt à développer.
- `--demo` : garde le contenu de démo pour explorer/exemple.
- ⚠️ `--backend` (quel que soit le backend) : **rejeté** (exit 1) — le backend se choisit à la création, pas ici : `bash scripts/create_app.sh <slug> --backend rust` (cf. sous-section ci-dessous).

### Backend Rust (`--backend rust`) — générateur v2

Une app backend Rust **ne passe pas par le `INITIALISE.py` du template** : les
12 étapes ci-dessus décrivent le backend **Python**. Elle est créée en une
seule commande, en Phase B :

```bash
bash scripts/create_app.sh <slug> --backend rust [--name "Nom affiché"]
```

`create_app.sh` route (`exec`) vers le **générateur v2** —
`HUBsocle/INITIALISE.py` — qui crée l'app lui-même dans `APPS/<slug>` puis
rend la main : **aucune Phase C**, enchaîner directement sur la Phase D
(`make sync-env && make up`). Ce que produit le générateur :

- **Manifestes Hub générés à la racine** (l'app naît visible du catalogue
  « Apps GitHub » du Hub et déployable via l'UI Hub) :
  - `hub-app.yaml` — certificat Hub (schéma `hub.poulidor/v1`) :
    `name`/`slug`/`description`, `spec.type: business`,
    `spec.healthCheck: /api/health`. `metadata.repository` est généré en
    commentaire : le renseigner après création du dépôt GitHub (cross-checké
    par le Hub).
  - `depends.yaml` — dépendances inter-apps (`depends_on: []`), poussé au Hub
    à l'enregistrement ; y déclarer les apps appelées.
- **`.env`** : non généré — créé par `make sync-env` depuis `.env.example`
  (ports, subnet), puis build et démarrage par `make up`. Variables
  spécifiques au backend Rust : `BACKEND_KIND=rust`, `APP_HUB_CLIENT_VERSION`
  (version de la crate embarquée), `APP_SOCLE_TARGET` (version socle visée).
- **Git** : `git init -b main` + commit `0.1.0`. **Ports** : API, frontend
  (+ HTTPS) et subnet détectés libres à la génération (aucun réseau) — les ports
  restent dans le **pool d'allocation du Hub** (API 9000-9499, frontend 4200-4699) :
  `make sync-env` les réconcilie avec le Hub (hors pool ⇒ 409 bloquant).
- **`backend/`** : crate Rust (`main.rs` + routes métier) dépendant de
  `backend/hub-client/` — la crate `hub-client` (contrat Hub, parité stricte
  `hub_socle`) est **embarquée par copie** + `Cargo.lock` committé (build
  reproductible). Squelette de référence : `HUBsocle/rust/app-skeleton`.
- **`Dockerfile.backend`** : multi-stage (`rust:1-slim` builder →
  `bookworm-slim` runtime, binaire strippé) au lieu de
  `FROM poulidor/socle-api` ; contexte de build = racine de l'app,
  `depends.yaml` embarqué dans l'image.
- **Makefile patché** : `make sync-env` appelle d'abord
  `scripts/sync_hub_client.py` (aligne `APP_HUB_CLIENT_VERSION` sur la crate
  embarquée — divergence → première commande en échec avec message
  actionnable, rebuild image requis, la suivante passe) ; `make test` →
  `cargo test` — **toolchain Rust requise sur le poste** (l'image runtime ne
  contient pas de toolchain de test : pas de pytest Docker, pas de couverture
  v1). Référence des tests : les tests miroir de
  `HUBsocle/rust/app-skeleton`.
- **Identique au backend Python** : infra (compose durci, nginx, scripts,
  ACTIONS), frontend React (`@poulidor/hub-socle` + HUBCSS), migrations SQL
  (auto-appliquées, `schema_migrations` partagée), contrat Hub (register,
  JWKS, M2M, outbox, backup format coffre). Limites v1 : pas de `cert_sync`,
  pas de runner de validation canari — cf. `HUBsocle/docs/REFERENCE-APP-FINE.md` §9.
- **Filet de parité** : suite de contrat `HUBsocle/tests/contract/`
  (`make test-contract` dans HUBsocle, `CONTRACT_BASE_URL` +
  `CONTRACT_ADMIN_TOKEN`) ; matrice de compatibilité
  `HUBsocle/rust/CHANGELOG.md`. La mise à jour d'une app Rust passe par
  `sync_hub_client.py` + matrice (pas par `migrate-app-to-socle`).
- Les conventions **Phase E** ci-dessous sont spécifiques au backend Python ;
  une app Rust suit les conventions du workspace `HUBsocle/rust/` (tests
  miroir `app-skeleton`).

Après succès du `INITIALISE.py` (backend Python), `INITIALISE.{py,sh,bat}` est **auto-supprimé** (self-destruct) ainsi que les scripts d'initialisation dans `ACTIONS/`. Les scripts d'action (`START`, `STOP`, `RESTART`, `LOGS`, etc.) sont générés dans `ACTIONS/PYTHON/`, `ACTIONS/LINUX/`, `ACTIONS/WINDOWS/`. `create_app.sh` vérifie cette auto-suppression : un `INITIALISE.py` encore présent après l'appel est traité comme un échec (retour arrière). Côté générateur v2 (backend Rust), aucun wrapper `INITIALISE.*` ni `MAJ.sh` n'est copié : rien à auto-supprimer — et surtout **ne pas relancer le `INITIALISE.py` du template sur une app v2**.

**Certificat Hub (étape 11)** : l'app générée naît avec un `hub-app.yaml` valide à sa racine (schéma `hub.poulidor/v1`) — c'est lui qui rend l'app **visible dans le catalogue « Apps GitHub » du Hub** (Hub_base ≥ 3.94 ; sans manifeste valide, le repo est masqué et refusé à l'ajout, sauf bypass admin). Après création du dépôt GitHub, renseigner le champ optionnel `metadata.repository` (cross-checké par le Hub). Contrat détaillé : `HUB_base/docs/superpowers/specs/2026-11-16-github-apps-certification-design.md`.

**Environnement opencode embarqué** : l'app scaffoldée est immédiatement un environnement Jellycode autonome — `opencode.json` (`default_agent: jellycode`, plugin `superpowers` pinné, MCP `hub`), `.opencode/agent/jellycode.md` et les **skills app** (`.opencode/skills/`) sont copiés tels quels du template par `create_app.sh`. `INITIALISE.py` ne les modifie pas (aucun conflit). Pour le mettre à jour plus tard : `make sync-hub-tooling` (MCP + plugin) et le skill `migrate-app-template` (skills + persona).

## Phase D — Premier boot

```bash
cd APPS/<slug>
make sync-env        # Crée/complète le .env (depuis .env.example) et alloue les ports via le Hub
make up              # Build + démarrage en mode prod
make health          # Vérifie GET /api/health
```

- **App backend Rust (générateur v2)** : `make sync-env && make up`, puis `make health`. Le `.env` n'existe pas après la génération — c'est `make sync-env` qui le crée depuis `.env.example`. `make dev` est cassé sur les apps v2 (dette connue) : utiliser `make up`.
- **App backend Python (template + INITIALISE)** : idem, ou `make dev` à la place de `make up` pour développer avec hot-reload. Le `.env` existe dès la création (INITIALISE) ; `make sync-env` y alloue les ports et le subnet.

**Étape D.1 — Allocation des ports** (`make sync-env`)
La cible Makefile orchestre plusieurs scripts :
1. `ACTIONS/PYTHON/sync_hub_host.py` — découverte/synchro du `HUB_HOST`.
2. `ACTIONS/PYTHON/allocate_ports.py` (97 lignes) :
   - Si `API_PORT`/`FRONTEND_PORT`/`APP_SUBNET` sont vides dans `.env`, fait `POST http://{HUB_HOST}:{HUB_API_PORT}/api/apps/allocate-ports` avec `{slug, host}`.
   - Écrit dans `.env` les valeurs **reçues du Hub** : `API_PORT`, `FRONTEND_PORT`, `FRONTEND_HTTPS_PORT`, `APP_SUBNET`.
   - Idempotent : même slug+host = mêmes valeurs (skip seulement si `API_PORT`, `FRONTEND_PORT` **et** `APP_SUBNET` sont déjà définis).
3. La cible Makefile calcule ensuite les **dérivés locaux** :
   - `FRONTEND_HTTPS_PORT = FRONTEND_PORT + 1` (si absent — c'est le Makefile qui le recalcule, pas `allocate_ports.py`).
   - `APP_VERSION` depuis `VERSION`.

**Étape D.2 — Démarrage**
```bash
make dev     # docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build -d
             # Rebuild + hot-reload + HMR, logs foreground
make up      # mode prod — bascule HTTPS selon HTTPS_ENABLED :
             #   HTTPS_ENABLED != "false" → generate-ssl.sh + docker-compose.https.yml up -d (défaut flotte)
             #   HTTPS_ENABLED = "false"  → docker compose up -d (HTTP pur)
```
Choix : `make dev` (backend Python) pour développer avec hot-reload, `make up` pour un démarrage en mode prod (seul choix sur une app générée par le v2). (Le bac à sable atelier est un cycle séparé : `./hubctl atelier <slug>`, cf. skill `app-workshop-mover`.)

**Étape D.3 — Healthcheck**
```bash
make health             # UN SEUL curl /api/health (pas de retry intégré) — relancer à la main
                        # tant que le boot n'est pas terminé, ou surveiller `make logs-api`
make logs-api           # Vérifie "Application startup complete"
```

Signatures d'échec au boot (tableau de diagnostic `verify-feature SKILL.md:50-57`) :

| Log fragment | Cause probable | Action |
|--------------|----------------|--------|
| `bind: address already in use` | Collision port | Changer `API_PORT`/`FRONTEND_PORT` dans `.env` |
| `psycopg.OperationalError` | Postgres pas prêt | Vérifier `POSTGRES_*`, `make logs-db` |
| `relation "..." does not exist` | Migration non exécutée | Voir `backend/migrations/` |
| `ImportError` | Dépendance manquante | Ajouter à `backend/requirements.txt`, rebuild |
| Pydantic `ValidationError` | Schéma/modèle mismatch | Réconcilier `models.py` et `schemas.py` |
| `RuntimeError: Hub auth ...` | `HUB_*` env manquant ou Hub injoignable | Vérifier `.env`, `HUB_HOST` |

**Ne pas avancer si le healthcheck échoue.** Le boot doit être 100% propre avant de passer à la suite.

## Phase E — Conventions backend critiques

Rappeler au développeur ces conventions **obligatoires** du template. Sources de vérité (le README ne les documente plus) :

| Règle | Détail | Référence |
|-------|--------|-----------|
| `DateTime(timezone=True)` | Obligatoire côté SQLAlchemy ORM | `backend/models.py` |
| `TIMESTAMPTZ` | Obligatoire dans les migrations SQL | `backend/migrations/001_fix_datetime_timezone.sql` |
| `TZ=UTC` | Obligatoire dans le conteneur Postgres | `docker-compose.yml` |
| `datetime.now(timezone.utc)` | Obligatoire en Python (jamais `datetime.utcnow()`) | `backend/hub_auth.py`, `backend/main.py` |
| SSE `?token=JWT` | Obligatoire — `EventSource` ne supporte pas les headers HTTP | `frontend/src/context/AuthContext.jsx` |
| Refresh proactif | 2 min avant expiration (`expiresIn - 120`, TTL 15 min) | `frontend/src/context/AuthContext.jsx` |
| `ExpiredSignatureError` | Jamais avalé dans `hub_auth` (re-raise) | `backend/hub_auth.py` |
| Convention temps réel | Toute donnée qui change côté serveur = 1 `emit_event` + 1 mapping `useLiveEvents` + 1 test — check à chaque feature | Skill `realtime-live-events` de l'app |

**Migrations SQL** : convention `NNN_description.sql`, exécutées par le runner dans `backend/database.py` (enregistre le préfixe dans `schema_migrations`, savepoint par statement). Documentation : `.github/instructions/migrations-sql.instructions.md`.

**Temps réel** : à chaque feature, vérifier la convention temps réel du socle — chaque donnée qui change côté serveur a son `emit_event` backend, sa ligne de mapping `useLiveEvents` (mémoïisée `useMemo`) et son test d'événement. Procédure complète : skill `realtime-live-events` de l'app (copié par la Phase F.1 de `migrate-app-template`).

## Phase F — Transition vers l'intégration métier

L'app tourne. Pour la suite du développement :

| Besoin | Skill à charger |
|--------|-----------------|
| Faire communiquer deux apps | `hub-m2m-communication` |
| Envoyer des notifications aux utilisateurs | `hub-notifications` |
| Piloter/observer le Hub | `hub-mcp-usage` |
| Créer une page CRUD React | `frontend-crud-page` |
| Vérifier après une modif | `verify-feature` (skill app) |
| Rétrofitter la messagerie sur une app existante | `hub-notifications` (couvre le rétrofit) + `HUBapp_TEMPLATE_base/docs/HUB_MESSAGES.md` |

## Références

| Réf | Chemin |
|-----|--------|
| Template | `HUBapp_TEMPLATE_base/` |
| Version template | `HUBapp_TEMPLATE_base/VERSION` (à lire, ne jamais coder en dur) |
| Script création (seul point d'entrée, une commande — route par backend) | `scripts/create_app.sh` · test `scripts/tests/test_create_app.sh` |
| INITIALISE (template — backend Python uniquement, lancé par `create_app.sh`) | `HUBapp_TEMPLATE_base/ACTIONS/PYTHON/INITIALISE.py` |
| INITIALISE v2 (backend Rust, apps fines sur socle) | `HUBsocle/INITIALISE.py` |
| Profil client exemple (option avancée `--profile`) | `HUBapp_TEMPLATE_base/docs/client-profile.example.json` |
| README template | `HUBapp_TEMPLATE_base/README.md` |
| Conventions backend | fichiers sources du tableau Phase E (models, migrations, compose, AuthContext, hub_auth) |
| Messagerie Hub | `HUBapp_TEMPLATE_base/docs/HUB_MESSAGES.md` |
| Migrations SQL | `HUBapp_TEMPLATE_base/.github/instructions/migrations-sql.instructions.md` |
| Variante Rust | `HUBsocle/docs/REFERENCE-APP-FINE.md` (§9) · `HUBsocle/rust/CHANGELOG.md` (matrice de compat) · `HUBsocle/tests/contract/` (suite de contrat) |
| Workshop mover | `.opencode/skills/app-workshop-mover/SKILL.md` |

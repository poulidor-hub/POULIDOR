---
name: migrate-app-template
description: Use when une app déjà construite sur le socle doit rattraper ce qui a changé dans HUBapp_TEMPLATE_base depuis son scaffold, sans toucher à son code métier — diagnostiquer l'écart (socle épinglé, clés de .env.example, cibles Makefile, scripts, skills .opencode, seed HUBCSS, paquet hub-mcp), l'appliquer avec les outils du gabarit, vérifier. Triggers on "aligner l'app sur le gabarit", "rattraper le template", "clés .env manquantes", ".env obsolète", "récupérer les skills et l'outillage du gabarit", "supprimer la copie hub_mcp". Ne couvre ni la conversion d'une app forkée en app fine (migrate-app-to-socle), ni la création d'une app (create-hub-app).
argument-hint: 'Path of the app to realign (e.g., APPS/mon-app)'
---

# Aligner une app sur le gabarit actuel

Recette courte : **diagnostiquer l'écart, appliquer ce que les outils du gabarit savent
faire, vérifier.** Aucune copie de code transverse : depuis le passage en app fine, le
gabarit n'en contient plus (entrée « Conversion en app fine » du `CHANGELOG.md` du gabarit).
L'ancienne recette — 979 lignes décrivant la copie de fichiers disparus — n'est pas
archivée : `git show aa6260a:.opencode/skills/migrate-app-template/SKILL.md`.

## 1. Ce que « à niveau » signifie aujourd'hui

- Une app est **fine** : `backend/main.py` appelle `create_app()` du socle et l'image api
  part de `FROM poulidor/socle-api:${SOCLE_VERSION}` (`Dockerfile.backend`). Le transverse
  (auth, client Hub, outbox, sauvegardes, SSE) vient de l'**image du socle** : le gabarit
  ne livre ni `backend/hub_client.py`, `backend/hub_auth.py`, `backend/config.py`, ni
  `frontend/src/context/` ou `frontend/src/hooks/`
  (`git -C HUBapp_TEMPLATE_base ls-files backend frontend/src`).
- L'app garde en **copie** l'outillage et l'infra du gabarit : `Makefile`, `scripts/`, `ACTIONS/PYTHON/`,
  `.opencode/`, `opencode.json`, `mcp-hub.sh`, Dockerfiles, nginx, compose, `.github/instructions/`.
- La configuration se **fusionne**, elle ne se régénère jamais (`scripts/update_env.py`).

« Mettre à niveau » = quatre alignements, dans cet ordre : **socle** → **configuration**
→ **outillage recopié** → **hub-mcp**.

**Hors périmètre**

- App **hybride** — du transverse forké subsiste (`backend/hub_client.py`,
  `backend/hub_auth.py` ou `frontend/src/context/AuthContext.jsx` présent) : c'est une
  conversion à `create_app()`, pas un alignement → skill `migrate-app-to-socle`.
- Créer une app → `create-hub-app`.
- Déployer une mise à jour sur un serveur : moteur `hubctl update app <slug>`
  (`docs/ops/mise-a-jour.md`), qui fusionne lui-même le `.env`. Ici on agit sur le **dépôt** de l'app.

## 2. Préalables

1. **Gabarit de référence** : sous-module du méta. S'il est vide, `git submodule update --init
   HUBapp_TEMPLATE_base`. Sa version se lit dans `HUBapp_TEMPLATE_base/VERSION` — jamais en dur.
   Ci-dessous `META` = racine du parc (checkout principal, en lecture seule) et `APP` = l'arbre de
   travail de l'app. Chemins **absolus** obligatoires : depuis un worktree d'agent,
   `../../HUBapp_TEMPLATE_base` et `../../HUBsocle` n'existent pas.
2. **Isoler** l'app : `bash <META>/scripts/parc-isolate <branche> "<intitulé>"` depuis le
   dépôt de l'app (skill `agent-isolation-git`). Rien dans son checkout principal.
3. **Ne pas afficher le `.env`** : les diagnostics ci-dessous ne rendent que des noms de
   clés ou des valeurs de l'exemple.

## 3. Diagnostiquer (lecture seule)

```bash
TPL=$META/HUBapp_TEMPLATE_base

# a. Socle épinglé : cible du parc, puis version annoncée par l'app en service
cat "$META/HUBsocle/VERSION"      # cible
make health                       # depuis l'arbre d'où l'app tourne → champ "socle_version"

# b. Clés : noms seulement
comm -13 <(grep -oE '^[A-Z_][A-Z0-9_]*' "$APP/.env.example" | sort -u) \
         <(grep -oE '^[A-Z_][A-Z0-9_]*' "$TPL/.env.example" | sort -u)   # clés du gabarit absentes
(cd "$APP" && python3 scripts/update_env.py --dry-run --example "$TPL/.env.example")  # .env, sans écrire

# c. Cibles Makefile : celles du gabarit absentes de l'app
comm -13 <(grep -oE '^[a-z][a-z-]*:' "$APP/Makefile" | sort -u) \
         <(grep -oE '^[a-z][a-z-]*:' "$TPL/Makefile" | sort -u)

# d. Outillage recopié : fichiers absents ou différents
for p in Makefile mcp-hub.sh opencode.json .dockerignore .opencode .github/instructions \
         scripts ACTIONS/PYTHON frontend/scripts Dockerfile.backend Dockerfile.frontend \
         Dockerfile.frontend.dev nginx.conf nginx-ssl.conf security-headers.conf \
         docker-compose.yml docker-compose.dev.yml docker-compose.https.yml; do
  diff -rq "$TPL/$p" "$APP/$p" 2>&1 | grep -v __pycache__
done
```

Lecture : `No such file` = à recopier ; `differ` = ouvrir le diff (`diff -u`) avant de
juger — l'identité de l'app (slug, nom, description) et ses ajouts propres restent côté
app ; `Only in` l'app = spécifique, à conserver. `scripts/update_env.py` absent de l'app
est en soi un écart (4.3). Un `hub_mcp/` suivi dans l'app est un résidu (4.4).

## 4. Appliquer (un commit = une intention, `git add` ciblé)

**4.1 Socle** — aucun fichier à copier. Le pin vit dans le `.env` (`APP_SOCLE_VERSION`,
exigé par le compose) : `make sync-env` lance `scripts/sync_socle_version.py`, qui
l'aligne sur `HUBsocle/VERSION`, puis `make build` reconstruit l'image api. Si l'image du
socle n'existe pas encore localement, le script sort en 1 et réclame `./hubctl socle
build` : ne pas contourner.

**4.2 Configuration** — ajouter à l'`.env.example` de l'app (fichier suivi) les clés
nouvelles du gabarit, en gardant son identité (`APP_SLUG`, `APP_NAME`, `APP_DESCRIPTION`)
et ses clés métier ; puis fusionner le `.env` de l'arbre où l'app est lancée :

```bash
cd "$APP"
python3 scripts/update_env.py --example "$TPL/.env.example"   # tant que l'.env.example de l'app n'est pas à jour
make update-env                                                # ensuite (= python3 scripts/update_env.py)
```

Le script sauvegarde (`.env.pre-update-<stamp>`), ajoute les clés manquantes, préserve
les valeurs existantes et sort en 1 si une variable `${VAR:?}` reste vide : ne pas
continuer tant qu'il n'est pas à 0. **Jamais** `cp .env.example .env`. Le `.env` n'est
pas suivi par git : le commit porte l'`.env.example` et l'outillage, pas le `.env`.

**4.3 Outillage** — recopier depuis le gabarit ce que 3d a montré en retard : `scripts/`
(dont `update_env.py`, `sync_socle_version.py`, `update_design_system.py`, `git-hooks/`),
`ACTIONS/PYTHON/` (`allocate_ports.py`, `sync_hub_host.py`, `check_image_freshness.py`),
`mcp-hub.sh`, `opencode.json`, `.opencode/` (`agent/`, `plugins/`, `command/`, `skills/`),
`.github/instructions/`, `frontend/scripts/`, Dockerfiles, nginx, compose, `.dockerignore` ;
et reporter dans le `Makefile` les cibles manquantes de 3c (`update-env`, `hub-mcp-check`,
`update-ds`…).

- **Fusion, pas remplacement** : `Makefile` et `docker-compose.yml` gardent ce qui est
  propre à l'app (cibles, noms de volumes historiques).
- `.opencode/plugins/hub.ts` a pour source de vérité le gabarit : la copie du méta-repo
  ne doit jamais l'écraser.
- **Ne pas toucher** à l'identité de l'app : `hub-app.yaml`, `depends.yaml`,
  `.env.example` (fusion), `LICENSE*`, `VERSION`, `CHANGELOG.md`, `README.md`, `docs/API.md`.
- **Ne jamais recopier** les wrappers `INITIALISE.*` ni leurs tests `test_init_*`. App
  backend Rust : ni le `Makefile` ni `scripts/sync_hub_client.py` (produits par le
  générateur v2).
- Seed HUBCSS : `make update-ds` (copie depuis le `HUBCSS` du stack, sha256 vérifiés) ;
  les surcharges restent dans `frontend/src/styles/app.css`.

**4.4 hub-mcp** — le gabarit ne livre plus de copie `hub_mcp/` : le serveur MCP est un
**paquet** installé par `mcp-hub.sh`, épinglé par `HUB_MCP_VERSION` dans l'`.env.example`
(entrée « hub-mcp consommé comme paquet » du `CHANGELOG.md` du gabarit). Une app qui porte
encore un `hub_mcp/` suivi le retire, récupère `mcp-hub.sh`, l'entrée `mcp.hub`
d'`opencode.json`, la clé `HUB_MCP_VERSION` et la cible `hub-mcp-check`, puis purge ses
références à la copie (`grep -rn hub_mcp` dans le `Makefile`, la CI, les tests).

## 5. Vérifier

Depuis l'app : `python3 scripts/update_env.py --dry-run` → « Aucune clé manquante » ·
`make hub-mcp-check` → exit 0 · la commande de 3c ne rend plus rien ·
`python3 scripts/bump_version.py --check` → exit 0 après le bump. Le cycle Docker
(rebuild, `make health` avec le `socle_version` attendu, tests) suit `verify-feature` ;
la release suit `release-on-main`.

## 6. Pièges

| Piège | Effet | Parade |
|---|---|---|
| Croire que `make sync-env` fusionne les clés | il ne crée le `.env` que s'il est absent et ne réécrit que la liaison à l'environnement (Hub, ports, subnet, `APP_SOCLE_VERSION`, `APP_VERSION`) | les autres clés passent par `update_env.py` |
| Lire une variable après `make sync-env` dans l'environnement de make | valeurs figées au parsing, donc périmées | relire le `.env` (en-tête du `Makefile` du gabarit) |
| Lancer `make sync-env` depuis un worktree d'agent | `sync_socle_version.py` cherche `../../HUBsocle`, ne le trouve pas et **ne fait rien** | exporter `HUBSOCLE_DIR=$META/HUBsocle`, ou n'appliquer le pin que sur un arbre où le parc est réel |
| Socle plus récent mais image absente | `make sync-env` sort en 1 | `./hubctl socle build` d'abord |
| Recopier `Makefile` ou compose du gabarit en bloc | cibles et volumes propres à l'app perdus | fusion ciblée (4.3) |

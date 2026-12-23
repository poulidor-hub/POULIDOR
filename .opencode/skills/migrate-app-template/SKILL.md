---
name: migrate-app-template
description: Use when une app du parc doit rattraper le principal à la demande (UNE app par opération, jamais de passe de flotte) — resynchroniser ses skills d'app depuis HUBsocle (source de vérité, version APP_SOCLE_VERSION), utiliser le MCP du projet principal plutôt qu'une copie hub_mcp locale, aligner le pin du socle, les clés de .env.example et les cibles Makefile. Triggers on "mettre à jour l'app", "resynchroniser les skills", "rattraper le socle", "clés .env manquantes", ".env obsolète", "supprimer la copie hub_mcp", "MCP du principal". Ne couvre ni la conversion d'une app forkée en app fine (migrate-app-to-socle), ni la création d'une app (create-hub-app), ni la diffusion aux autres apps.
argument-hint: 'Path of the app to update (e.g., APPS/mon-app)'
---

# Mettre à jour une app depuis le principal (à la demande)

**Où vit ce skill.** Depuis le T2 (23/12/2026), la **source de vérité des skills d'app** est
`HUBsocle/.opencode/skills/` — un seul axe de version : les skills suivent `APP_SOCLE_VERSION`.
Une **copie parc** existe dans `<méta>/.opencode/skills/` : c'est elle qu'une session lancée depuis
`POULIDOR/APPS/<app>` trouve par **découverte des ancêtres**. Une correction se fait dans le socle
et descend ensuite vers la copie parc (`bash scripts/sync-app-skills.sh`, §3) ; éditer la copie parc
directement est une dérive. Réciproquement, la mise à jour d'une app se fait **à la demande, une app
à la fois** — jamais une passe de flotte.

## 1. Ce que « à niveau » signifie aujourd'hui

- Une app est **fine** : `backend/main.py` appelle `create_app()` du socle et l'image api part de
  `FROM poulidor/socle-api:${SOCLE_VERSION}` (`Dockerfile.backend`). Le transverse (auth, client
  Hub, outbox, sauvegardes, SSE) vient de l'**image du socle**.
- Les **15 skills d'app** (`verify-feature`, `frontend-crud-page`, `react-list-rendering`,
  `badge-search-system`, `backup-restore-ops`, `deploy-troubleshoot`, `cache-busting-deployment`,
  `app-dependencies`, `bulk-operations`, `data-generate`, `hub-m2m-communication`, `hub-mcp-usage`,
  `hub-notifications`, `realtime-live-events`, `release-sync`) vivent dans le socle ; l'app en garde
  une copie sous `.opencode/skills/`, resynchronisée à la demande (§3).
- Le **MCP Hub** est celui du **projet principal** : depuis un checkout parc (POULIDOR, « le
  principal »), la session OpenCode expose `mcp.servers.hub` (`bash mcp-hub.sh` à la racine du méta).
  **Jamais** une copie `hub_mcp/` locale d'app — toute copie suivie est un résidu à retirer (§6).
- L'app garde en **copie** son outillage : `Makefile`, `scripts/`, `ACTIONS/PYTHON/`, `mcp-hub.sh`,
  `opencode.json`, Dockerfiles, nginx, compose, `.github/instructions/`. La configuration se
  **fusionne**, elle ne se régénère jamais (`scripts/update_env.py`).

« Mettre à niveau » = quatre alignements, dans cet ordre : **skills** → **socle** → **configuration**
→ **hub-mcp**.

**Hors périmètre**

- App **hybride** (transverse forké subsistant : `backend/hub_client.py`, `backend/hub_auth.py`,
  `frontend/src/context/AuthContext.jsx`) → conversion à `create_app()`, skill `migrate-app-to-socle`.
- Créer une app → `create-hub-app`. Déployer une mise à jour sur un serveur → moteur
  `hubctl update app <slug>` (`docs/ops/mise-a-jour.md`) ; ici on agit sur le **dépôt** de l'app.
- Resynchroniser **plusieurs apps d'un coup** (« tant qu'à faire, la flotte ») → refusé : la
  diffusion est à la demande ; chaque app demande sa mise à jour quand elle en a besoin.

## 2. Préalables

1. **Checkout parc « le principal »** : `META` = racine du checkout principal de POULIDOR (pas un
   worktree d'agent pour la source) ; `APP` = l'arbre de travail **isolé** de l'app. Chemins
   **absolus** obligatoires : depuis un worktree d'agent, `../../HUBsocle` n'existe pas.
2. **Isoler** l'app : `bash "$META/scripts/parc-isolate" <branche> "<intitulé>"` depuis le dépôt de
   l'app (skill `agent-isolation-git`). Rien dans son checkout principal.
3. **MCP du projet principal** : les lectures d'état (santé du Hub, API) passent par
   `mcp.servers.hub` exposé par le méta — pas par un serveur lancé depuis l'app, pas par une copie
   `hub_mcp/`.
4. **Ne pas afficher le `.env`** : les diagnostics ne rendent que des noms de clés ou des valeurs de
   l'exemple.

## 3. Aligner les skills (le cœur T2)

```bash
cd "$META"
bash scripts/sync-app-skills.sh --check     # état de la copie parc (à zéro écriture)
APP_SKILLS_DEST="$APP/.opencode/skills" \
  bash scripts/sync-app-skills.sh           # resynchronise les skills de l'app ciblée depuis la source
```

État de l'outillage (23/12/2026) : le script suit **7 des 15 skills** (liste `SKILLS=` en tête) et
lit sa source par défaut dans `HUBapp_TEMPLATE_base/.opencode/skills/` (variable historique
`HUBAPP_TEMPLATE_DIR`, surchargeable). Depuis la bascule T2, la copie gabarit et la copie socle sont
**verbatim identiques** (parité vérifiée à la release socle 2.51.0) : la resynchronisation produit
les mêmes octets quelle que soit la source. Repointer la source par défaut du script vers
`HUBsocle/` est un chantier méta à part — ne pas le faire à la main dans une session d'app.

- **Cohérence** après resync : si l'app porte un `skills.lock.json` (empreintes des `SKILL.md`),
  vérifier qu'il colle après copie ; sinon `diff -rq "$META/HUBsocle/.opencode/skills/<skill>"
  "$APP/.opencode/skills/<skill>"` sur chaque skill, puis relancer `--check` (doit rendre 0).
- **Un seul destinataire** : `APP_SKILLS_DEST` pointe l'app demanderesse, rien d'autre. Ne pas
  boucler sur `APPS/*`.
- Le reste de `.opencode/` (`.opencode/agent/`, `.opencode/plugins/hub.ts`, `.opencode/command/`)
  est hors du périmètre du script : `plugins/hub.ts` a pour source de vérité le gabarit, sa copie
  ne s'édite pas localement.

## 4. Socle épinglé

Aucun fichier à copier. Le pin vit dans le `.env` (`APP_SOCLE_VERSION`, exigé par le compose) :
`make sync-env` lance `scripts/sync_socle_version.py`, qui l'aligne sur `HUBsocle/VERSION`, puis
`make build` reconstruit l'image api. Si l'image du socle n'existe pas encore localement, le script
sort en 1 et réclame `./hubctl socle build` : ne pas contourner. Les skills recopiés en §3 portent
la même version que l'image : un seul axe, `APP_SOCLE_VERSION`.

## 5. Configuration

Ajouter à l'`.env.example` de l'app (fichier suivi) les clés nouvelles, en gardant son identité
(`APP_SLUG`, `APP_NAME`, `APP_DESCRIPTION`) et ses clés métier ; puis fusionner le `.env` de l'arbre
où l'app est lancée :

```bash
cd "$APP"
python3 scripts/update_env.py --example "$META/HUBapp_TEMPLATE_base/.env.example"
make update-env       # ensuite (= python3 scripts/update_env.py)
```

Le script sauvegarde (`.env.pre-update-<stamp>`), ajoute les clés manquantes, préserve les valeurs
existantes et sort en 1 si une variable `${VAR:?}` reste vide : ne pas continuer tant qu'il n'est pas
à 0. **Jamais** `cp .env.example .env`. Le commit porte l'`.env.example` et l'outillage, pas le `.env`.

## 6. hub-mcp — retirer une copie locale

Le gabarit ne livre plus de copie `hub_mcp/` : le serveur MCP est un **paquet** installé par
`mcp-hub.sh`, épinglé par `HUB_MCP_VERSION` dans l'`.env.example`, déclaré `mcp.hub` dans
`opencode.json` — et côté session de travail, c'est `mcp.servers.hub` du **principal** qui fait foi.
Une app qui porte encore un `hub_mcp/` **suivi** le retire : supprimer le dossier, récupérer
`mcp-hub.sh`, l'entrée `mcp.hub` d'`opencode.json`, la clé `HUB_MCP_VERSION` et la cible
`hub-mcp-check`, puis purger les références à la copie (`grep -rn hub_mcp` dans le `Makefile`, la
CI, les tests).

## 7. Outillage et diagnostics

Écarts d'outillage (lecture seule, depuis `$APP`) :

```bash
for p in Makefile mcp-hub.sh opencode.json scripts ACTIONS/PYTHON frontend/scripts \
         Dockerfile.backend Dockerfile.frontend nginx.conf docker-compose.yml; do
  diff -rq "$META/HUBapp_TEMPLATE_base/$p" "$APP/$p" 2>&1 | grep -v __pycache__
done
comm -13 <(grep -oE '^[a-z][a-z-]*:' "$APP/Makefile" | sort -u) \
         <(grep -oE '^[a-z][a-z-]*:' "$META/HUBapp_TEMPLATE_base/Makefile" | sort -u)   # cibles manquantes
```

Règles d'application (inchangées) :

- **Fusion, pas remplacement** : `Makefile` et `docker-compose.yml` gardent ce qui est propre à
  l'app (cibles, noms de volumes historiques).
- **Ne pas toucher** à l'identité de l'app : `hub-app.yaml`, `depends.yaml`, `LICENSE*`, `VERSION`,
  `CHANGELOG.md`, `README.md`, `docs/API.md`.
- **Ne jamais recopier** les wrappers `INITIALISE.*` ni leurs tests `test_init_*`. App backend
  Rust : ni le `Makefile` ni `scripts/sync_hub_client.py` (produits par le générateur v2).
- Seed HUBCSS : `make update-ds` ; les surcharges restent dans `frontend/src/styles/app.css`.
- Un commit = une intention, `git add` ciblé.

## 8. Vérifier

Depuis l'app : `python3 scripts/update_env.py --dry-run` → « Aucune clé manquante » ·
`make hub-mcp-check` → exit 0 · `diff -rq` skills socle → app vide (§3) ·
`bash "$META/scripts/sync-app-skills.sh" --check` → 0 · `python3 scripts/bump_version.py --check`
→ 0 après le bump. Le cycle Docker (rebuild, `make health` avec le `socle_version` attendu, tests)
suit `verify-feature` ; la release suit `release-on-main`.

## 9. Pièges

| Piège | Effet | Parade |
|---|---|---|
| Traiter plusieurs apps d'un coup | passe de flotte, exactement ce que T2 exclut | une demande = une app (`APP_SKILLS_DEST` unique) |
| Croire que `sync-app-skills.sh` couvre les 15 skills | 7 suivis seulement, les 8 autres passent au travers | `diff -rq` socle → app pour la liste complète (§3) |
| Éditer la copie parc des skills | dérive que `--check` signale | corriger dans `HUBsocle/.opencode/skills/`, puis resynchroniser |
| Croire que `make sync-env` fusionne les clés | il ne crée le `.env` que s'il est absent et ne réécrit que la liaison à l'environnement | les autres clés passent par `update_env.py` |
| Lire une variable après `make sync-env` dans l'environnement de make | valeurs figées au parsing, périmées | relire le `.env` (en-tête du `Makefile` du gabarit) |
| Lancer `make sync-env` depuis un worktree d'agent | `sync_socle_version.py` cherche `../../HUBsocle`, ne le trouve pas, **ne fait rien** | exporter `HUBSOCLE_DIR=$META/HUBsocle`, ou n'appliquer le pin que sur un arbre où le parc est réel |
| Socle plus récent mais image absente | `make sync-env` sort en 1 | `./hubctl socle build` d'abord |
| Recopier `Makefile` ou compose du gabarit en bloc | cibles et volumes propres à l'app perdus | fusion ciblée (§7) |
| Utiliser un serveur MCP lancé depuis l'app ou une copie `hub_mcp/` | version dérivée, dérive du principal | `mcp.servers.hub` du checkout principal (§2) |

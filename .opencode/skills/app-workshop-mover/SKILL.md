---
name: app-workshop-mover
description: Utiliser pour le cycle Workshop (mode DEV) : mettre une app en atelier (sandbox clone DB via 2e projet compose -p X-ws + APPS/X/.workshop.env), tester une montée de version (--maj), déployer en prod (--prod), supprimer l'atelier. Triggers : "mettre en atelier", "tester une montée de version", "déployer en prod", "mode dev".
---

# app-workshop-mover

## Overview

Le Workshop (mode DEV uniquement) fait tourner une **sandbox à côté de la prod**
sans déplacer les fichiers. L'app de production `APPS/X` reste **en place**
(jamais supprimée) pendant qu'un 2e projet docker compose nommé `X-ws`
tourne avec un clone de sa DB.

- **[→] Mettre en atelier** : `./hubctl atelier X` (X = nom de dossier **ou** slug
  prod) — monte **l'app seule** (défaut depuis le 2026-12-24 ; avertissement M2M non
  bloquant si l'app déclare des contacts). `--groupe` ajoute la **bulle groupée** de
  X (deps + consommateurs, cf. « Atelier groupé »). Chaque app montée clone sa DB de
  prod (`X-postgres-data` → `X-ws-postgres-data`), alloue 2 ports libres (API
  `[10000-10499]`, frontend `[5200-5699]`) + un subnet `/24` dédié (pool
  `10.210.0.0/24` ×64), écrit `APPS/X/.workshop.env`, démarre le projet `X-ws`.
- **[↻] MAJ de l'atelier** : `./hubctl atelier X --maj [--ref R]` — teste une montée
  de version sur le clone (git fetch + checkout + rebuild `-ws`, migrations
  rejouées au boot).
- **[⇧] Déployer en prod** : `./hubctl atelier X --prod` — déploie `origin/main`
  validé en atelier, puis supprime l'atelier.
- **[×] Supprimer l'atelier** : re-`./hubctl atelier X` (menu 4 choix) → choix 3 —
  `docker compose -p X-ws down -v` + garde anti-zombie + suppression de `.workshop.env`
  + purge de la fiche Hub `{slug}-ws` (best-effort — cf. « Action [×] » plus bas).
  Racine d'un groupe → fermeture groupée des satellites montés (cf. « Atelier groupé »).
- **[××] Fermer TOUS les ateliers** : `./hubctl atelier --close-all [--yes]` —
  récapitulatif des ateliers actifs, confirmation globale unique, puis suppression
  de chacun via `_remove_workshop` (rc 0 = ok, 1 = échecs partiels, 2 = refus sans
  `--yes` en non-interactif) ; sur succès complet, purge du manifeste des groupes
  (`APPS/.workshop-groups.json`).

**Règle d'or** : la prod `APPS/X` n'est jamais supprimée, et sa DB
(`X-postgres-data`) jamais touchée. Le code de l'atelier vit dans le même dossier
`APPS/X/` (working tree **partagé** avec la prod) : il n'est modifié que via
`./hubctl atelier X --maj` (tracé `WS_REF`/`WS_COMMIT` + rollback git), jamais
par des `git pull`/`git checkout` manuels. Seule la DB est clonée ; ports et
subnet diffèrent.

## When to Use

- "Mets APP_EXEMPLE en atelier pour travailler dessus" → `./hubctl atelier APP_EXEMPLE`
- "Teste la montée en version d'APP_EXEMPLE" → `./hubctl atelier APP_EXEMPLE --maj`
- "Déploie APP_EXEMPLE en prod après validation atelier" → `./hubctl atelier APP_EXEMPLE --prod`
- "Supprime l'atelier d'APP_EXEMPLE" → re-`./hubctl atelier APP_EXEMPLE` puis choix 3
- "Ferme tous les ateliers, je veux une base propre" → `./hubctl atelier --close-all` (+ `--yes` pour scripter)
- Implémenter des évolutions du cycle atelier dans `hubctl` (`actions.py`)

**Ne PAS utiliser pour :**
- Créer une nouvelle app → `scripts/create_app.sh` / skill `create-hub-app`
- Déployer une MAJ code-only en prod (hors atelier) → `./hubctl update "*"` (tout le parc) ou `./hubctl update <slug>` (une app)
- Redémarrer une app → `make restart` dans `APPS/X`

## État de l'implémentation (important)

| Fonctionnalité | Statut | Commande réelle |
|---|---|---|
| Mettre en atelier (clone DB) | ✅ Implémenté | `./hubctl atelier X` |
| Atelier groupé (bulle par dépendances) | ✅ Implémenté | `./hubctl atelier X --groupe` (opt-in ; défaut : app seule) |
| MAJ de l'atelier (test montée de version) | ✅ Implémenté | `./hubctl atelier X --maj [--ref R]` |
| Déploiement atelier → prod (`ship`) | ✅ Implémenté | `./hubctl atelier X --prod` |
| Supprimer l'atelier | ✅ Implémenté (menu) | `./hubctl atelier X` → choix 3 |
| Fermer tous les ateliers | ✅ Implémenté (hubctl ≥ 0.13.1) | `./hubctl atelier --close-all [--yes]` |
| Pilotage UI vue santé | ✅ Implémenté | vue Santé (admin) ou API `/api/apps/{slug}/workshop*` |
| Copie DB atelier → prod (`--copy-db`) | ❌ Non implémenté (non voulu) | — |
| Multi-slug (`work X,Y,Z`) | ❌ Non implémenté | un seul slug à la fois |
| Blue-green deploy (`deploy`) | ❌ Non implémenté | — |

> Les anciennes documentations (specs `docs/superpowers/specs/2026-07-*`, plans
> historiques, anciens README) référencent les commandes `work`, `ship`,
> `deploy`, multi-slug, `--copy-db` et blue-green. **Aucune de ces commandes
> n'existe dans le parser actuel** (`hubctl_src/hubctl_cli/__main__.py`) :
> le cycle complet est porté par le subparser `atelier` (création, `--maj`,
> `--prod`, suppression via menu). Les specs sont conservées comme archives
> de design.

## Prérequis (non négociables)

| Prérequis | Vérification |
|-----------|-------------|
| Docker running | `docker info > /dev/null 2>&1` |
| `APPS/X` existe | `test -d APPS/X` |
| Hub opérationnel | `./hubctl health` ou `curl http://localhost:8000/api/health` |
| Pour supprimer : `APPS/X/.workshop.env` existe | `test -f APPS/X/.workshop.env` |

## Action `[→]` Mettre en atelier

Implémentée par `_create_workshop` (`actions.py`), appelée une fois par app via
`action_atelier` quand `APPS/X/.workshop.env` est absent (et sans flags) : le
chemin par défaut est le **montage mono-app** (app seule — défaut depuis le
2026-12-24, précédé de l'avertissement M2M non bloquant `_warn_solo_m2m` si
l'app déclare des contacts) ; `--groupe` route vers la **bulle groupée**
(`_atelier_group_mount`, cf. « Atelier groupé » ci-dessous) ; `--solo` = no-op
historique (identique au défaut).

```
1. CHECK    Docker + Hub + APPS/X existe
2. PORTS    Alloue API_PORT dans [10000-10499], FRONTEND_PORT dans [5200-5699]
3. SUBNET   Alloue le 1er /24 libre du pool 10.210.0.0/24 ×64
            (_WS_SUBNET_BASE="10.210", _WS_SUBNET_COUNT=64 → 10.210.0.0/24 …
            10.210.63.0/24) — overlap vérifié contre les réseaux docker
            existants + ateliers.
            FAIL-HARD : docker injoignable ou pool épuisé → création REFUSÉE
            (plus de repli sur le subnet prod)
4. ENV      Écrit APPS/X/.workshop.env : APP_SLUG, API_PORT, FRONTEND_PORT,
            FRONTEND_HTTPS_PORT, HTTPS_ENABLED=true, WS_REF, WS_COMMIT,
            APP_SUBNET (8 clés, APP_SUBNET toujours écrit)
5. VOLUME   docker volume create X-ws-postgres-data
            + alpine cp -a /from/. /to/ depuis X-postgres-data
6. BUILD-UP docker compose -p X-ws -f <fichiers de _ws_compose_files> build (timeout 600 s)
            — docker-compose.yml + docker-compose.https.yml si HTTPS actif (miroir prod)
            + up -d — .workshop.env injecté dans l'environnement,
            APP_VERSION injectée depuis APPS/X/VERSION
7. HEALTH   curl http://localhost:{API_PORT_atelier}/api/health (timeout 30 s)
            └ échec → down atelier + rm .workshop.env + rm volume (rollback)
```

La prod `APPS/X` **n'est pas stoppée** : grâce au subnet dédié (`APP_SUBNET`),
prod et atelier **cohabitent** sur les apps du template courant (subnet épinglé
dans leur compose). `WS_REF`/`WS_COMMIT` tracent le code testé ; si `APPS/X`
n'a pas de remote git, l'atelier est créé avec `WS_REF=n/a` (`--maj`/`--prod`
seront refusés — recréer l'atelier après mise en place du remote).

## Action `[×]` Supprimer l'atelier

Implémentée par `_remove_workshop` (`actions.py`), atteinte via le **menu 4 choix**
de `action_atelier` (choix 3) quand `APPS/X/.workshop.env` existe — ou appelée
automatiquement par `_ship_workshop` à la fin d'un `--prod` réussi.

```
1. MENU     ./hubctl atelier X → 4 choix : 1) mettre à jour  2) déployer en prod
            3) supprimer  4) annuler — précédé de l'état :
            « teste WS_REF @ WS_COMMIT[:8] (code VERSION) »
2. DOWN-V   docker compose -p X-ws down -v   ← SEUL usage légitime de -v dans le cycle
3. ANTI-Z   conteneurs restants ? détection par LABEL compose
            (docker ps -a --filter label=com.docker.compose.project=X-ws --format {{.ID}},
            JAMAIS --filter name= : match sous-chaîne, faux positifs).
            Restants → 1 docker stop + re-check ; encore restants → ÉCHEC explicite :
            PAS d'unlink, .workshop.env conservé (l'atelier reste gérable, jamais orphelin).
4. UNLINK   rm APPS/X/.workshop.env — seulement si ZÉRO conteneur du projet subsiste.
5. VOLUMES  purge des volumes externes `{slug}-ws-*` résiduels (best-effort — le clone
            DB créé hors compose survit au down -v)
6. PURGE    DELETE /api/apps/workshop-registry/X-ws (endpoint interne Hub, accès réseau
            Docker — même modèle que /register, pas de bearer). Best-effort : verdict
            non-200 (Hub injoignable / ancien / whitelist IP) → simple WARNING avec les
            deux remèdes (« purgée automatiquement à la prochaine création de cet
            atelier ; sinon suppression via l'UI Hub ») — JAMAIS bloquant.
```

C'est le **seul** endroit du cycle où `down -v` est permis (destruction
explicite du volume cloné de la sandbox). Partout ailleurs, `down -v` est
INTERDIT ( risquerait de destroy la DB prod `X-postgres-data`).

**Pourquoi la purge registre (28/11/2026)** : la fiche Hub `{slug}-ws` (et son
SA owner) ne sont créées qu'à la première inscription. Sans purge, un atelier
recréé du même slug s'inscrit sans credentials M2M valides → réinscription
refusée (401) en boucle → flood d'audit (incident du 28/11/2026 : 3 270
erreurs d'un atelier zombie). La purge est donc systématique des deux côtés :
à la suppression (best-effort, ci-dessus) ET en tête de **création**
(`_create_workshop` purge idempotente du fantôme, verdicts **fail-hard** —
Hub injoignable, ancien (404) ou whitelist IP (403) refusent la création).
`_ship_workshop` capte le retour de `_remove_workshop` : cleanup incomplet →
bilan « prod déployée ✓ / suppression d'atelier incomplète — atelier conservé
pour diagnostic » et échec explicite (rc non-zéro).

## Cycle de test de mise à jour (implémenté)

```bash
./hubctl atelier X                # 1. créer l'atelier (clone DB + 2e instance -ws, build 600 s)
./hubctl atelier X --maj          # 2. tester origin/main sur le clone (migrations rejouées, build 600 s)
./hubctl atelier X --maj --ref feat/xyz   # (option) tester une branche candidate avant merge
# …validation manuelle de l'app sur les ports atelier…
./hubctl atelier X --prod         # 3. déployer origin/main validé + supprimer l'atelier

./hubctl --dry-run atelier X --maj   # (option) simuler — --dry-run est un flag GLOBAL,
                                      # il se place AVANT le subcommand (la forme
                                      # « atelier X --dry-run » est rejetée par argparse)
```

- `--maj` exige un working tree propre (`git status` vide, pas de commits non poussés).
- `--prod` déploie UNIQUEMENT `origin/main` : refuse si l'atelier teste un autre ref
  (mergez via release-on-main d'abord), ou si main a avancé depuis le test
  (relancez `--maj` et revalidez).
- Échec `--maj` : rollback git (l'atelier reste sur l'ancien commit) ; la DB du clone
  peut être migrée → recréer l'atelier pour repartir du clone propre.
- Échec `--prod` : rollback prod, **atelier conservé** pour diagnostic.
- Interruption (Ctrl-C) : rollback best-effort ; récupération manuelle via `git reflog`
  et `WS_COMMIT` dans `.workshop.env`.

> **DB préservée** : ce cycle ne touche jamais au volume `X-postgres-data` de prod.
> Les migrations sont rejouées sur le clone au boot (alembic via `make up`) ;
> c'est `--prod` qui redémarre ensuite la prod sur le nouveau code.

> **Garde grossière** : le health check du ship (`/api/health`) ne vérifie pas la DB
> sur le template courant (répond « healthy » même DB down). La validation manuelle
> sur l'atelier reste donc la vraie porte de qualité avant `--prod`.

## Slug renaming

Le slug atelier est `{slug}-ws`. Il est piloté par `APP_SLUG` dans `.workshop.env`
(et NON dans `.env` — `.env` reste `{slug}` pour la prod). ⚠️ Le slug est
**slugifié** (lowercase, `_` → `-`) : `APP_EXEMPLE` donne le projet `app-exemple-ws`.
Le `-ws` pilote :
- `container_name` (nginx, db, api ont `-ws` en suffixe)
- nom du volume (`X-ws-postgres-data`)
- entrypoint du conteneur DB

`APP_SUBNET` (8e clé, toujours écrite) épingle le subnet `/24` du réseau du
projet `-ws` : c'est ce qui permet à prod et atelier de cohabiter sur les apps
du template courant. Les ateliers créés avant l'allocation systématique peuvent
ne pas l'avoir — le menu `atelier` les signale (« sans subnet dédié »),
recréer l'atelier pour en bénéficier. Si le compose de l'app n'utilise pas
`APP_SUBNET` (apps legacy), le réseau atelier reçoit un subnet dynamique Docker
(non contrôlé) — warning affiché à la création, migration template recommandée.

## Atelier groupé (« bulle ws » — hubctl ≥ 0.28.0)

Avec `--groupe`, la création `./hubctl atelier X --groupe` monte la **bulle des
contacts directs** de X : ses dépendances directes **ET** ses consommateurs
directs (les apps qui l'appellent) — **sans expansion transitive** (directive du
01/12/2026 : sur ce parc, la bulle transitive de l'app centrale de l'inventaire
montait 25 ateliers ; ses contacts directs n'en montent que 4). **Le défaut est
l'app seule** (2026-12-24, spec 2026-12-24-atelier-solo-defaut) : `./hubctl
atelier X` monte le mono-app historique, précédé d'un avertissement M2M non
bloquant (`_warn_solo_m2m`) si l'app déclare des contacts. La bulle est
calculée offline par **lecture disque** des `depends.yaml` (racine ou variante
`backend/`) — `hubctl_cli/dependencies.py`, voisinage à 1 saut.
Pourquoi la bulle existe : depuis l'isolation M2M **AN-2** (10/09/2026), un atelier
ne voit que les ateliers — une app en atelier **seule** ne peut plus joindre ses
deps prod (cf. skill `app-dependencies`, § « Dépendances et atelier ») ; pour
tester le M2M inter-apps, monter la bulle avec `--groupe`.

| Élément | Comportement |
|---|---|
| Cible `X` | nom de dossier `APPS/X` **ou** slug prod (`APP_SLUG` du `.env`) — dossier exact prioritaire ; slug ambigu (>1 dossier) → **refus explicite** listant les dossiers, jamais de choix « premier trié » |
| État de la bulle | membres ayant déjà un `.workshop.env` → **réutilisés** tels quels (jamais touchés) ; les autres → à monter via `_create_workshop` inchangée |
| Garde capacité | **avant tout montage** : N ports API libres `[10000-10499]` + N ports FE `[5200-5699]` + N subnets libres (pool `10.210.0.0/24` ×64) ; état docker inconnu → refus (jamais d'allocation à l'aveugle) ; insuffisant → refus, rien de monté |
| Confirmation | récap O/N : déps directes / consommateurs / à monter / réutilisées / warnings (deps fantômes exclues, slugs ambigus) + coût (« N clones DB, builds jusqu'à 600 s/app ») |
| Échec en série | premier échec de création → rollback (ordre inverse) des **seuls** ateliers montés par cette opération ; réutilisées conservées |
| Manifeste | succès complet → écriture de `APPS/.workshop-groups.json` (ci-dessous) ; jamais en `--dry-run` |

```bash
./hubctl atelier X --groupe           # bulle groupée : récap puis « Monter le groupe ? [o/N] »
./hubctl atelier salarie --groupe     # X = slug prod aussi (résolu vers son dossier, ex. app-dep-v3)
./hubctl atelier X                    # défaut : app seule (avertissement M2M non bloquant si contacts)
./hubctl atelier X --solo             # accepté, no-op : identique au défaut (historique, no-op depuis 2026-12-24)
./hubctl atelier X --groupe --yes     # confirmer le groupe sans prompt ; hors TTY sans --yes → REFUS rc 2
./hubctl --dry-run atelier X --groupe # plan du groupe seul — --dry-run est GLOBAL (avant le subcommand)
```

### Manifeste des groupes : `APPS/.workshop-groups.json`

État runtime du parc (même nature que `.workshop.env` : non commité), écrit par
hubctl uniquement — le Hub le **lit** (vue ateliers), jamais l'inverse :

```json
{
  "groups": [
    {
      "root": "app-exemple",
      "created_at": "2026-12-01T10:00:00.123456+00:00",
      "mounted": ["app-cpta", "app-dep-v3"],
      "reused": [],
      "edges": [["app-cpta", "app-exemple"], ["app-exemple", "salarie"]]
    }
  ]
}
```

- `root`, `mounted`, `reused` = **noms de dossiers** `APPS/` (pas les slugs) ;
  `edges` = paires de **slugs prod** non orientées (dédupliquées, triées) — la vue
  ateliers du Hub affiche les liens sans relire les YAML.
- Manifeste absent/corrompu → aucun groupe connu : le cycle mono-app existant
  continue de fonctionner, `--close-all` n'en dépend pas.

### Fermeture groupée

| Geste | Effet |
|---|---|
| Supprimer la **racine** (menu choix 3) | ferme chaque app `mounted` du groupe via `_remove_workshop` (idempotent : app déjà fermée → skip) ; les `reused` sont **conservées** + warning « laissées ouvertes » ; puis le groupe sort du manifeste |
| `./hubctl atelier X --prod` (racine) | ship réussi → referme le groupe monté (même bilan manifeste, après l'atelier racine) |
| Supprimer un **satellite** seul | simple detach : le dossier sort du manifeste (`mounted`/`reused`), le reste du groupe vit |
| `./hubctl atelier --close-all` | ferme tout, puis **purge le manifeste** si tout est fermé (rc 0) — l'épuisette de secours, ne dépend pas du manifeste |

Échec partiel à la fermeture : les apps réellement fermées sortent du groupe, les
autres y restent → rc 1 + bilan explicite ; le groupe reste closable en relançant.

**Codes retour du chemin création-groupe** (`atelier X --groupe`, atelier
inexistant) : `0` = monté / annulé par l'utilisateur / dry-run ; `1` = échec
(rollback partiel effectué) ; `2` = **refusé** — capacité insuffisante ou
confirmation hors TTY sans `--yes`, rien de monté. Le slug ambigu/inconnu est
lui aussi refusé avant toute action : rc 2 côté `_atelier_group_mount`, message
+ sortie 0 quand la résolution amont du CLI (`_resolve_atelier_target`)
l'intercepte. Les autres chemins (défaut app seule, menu, `--maj`, `--prod`)
gardent le comportement historique (exit 0) ; `--solo`, no-op, suit le défaut.

**Règle d'or inchangée** : la prod n'est jamais touchée, et `down -v` reste le seul
usage légitime de destruction de volume — dans `_remove_workshop` uniquement, que
la suppression mono-app, la fermeture de groupe et `--close-all` empruntent toutes.

## Pilotage UI (HUB_base ≥ 3.38.0)

Les 4 opérations du cycle (créer / mettre à jour / déployer / supprimer) sont
pilotables depuis la vue **« Santé des Applications »** du HUB (admin), en plus
de `hubctl` :

| Voie | Usage |
|------|-------|
| UI HUB (admin) | Bloc atelier des cartes santé — endpoints `GET\|POST\|DELETE /api/apps/{slug}/workshop[...]` |
| CLI `hubctl` | `./hubctl atelier X` — reste **l'outil de secours** quand le HUB est down |

- **Exécution** : par `hub-api` (`hub/app/workshop_service.py`), sur le pattern
  `deploy_service` : **une opération atelier à la fois** (garde-fou global, 409),
  suivi pas-à-pas en DB (table `workshop_operations`), purge de l'historique
  après 30 j, opérations en vol annulées au shutdown de l'API.
- **Dualité UI/CLI** : `APPS/X/.workshop.env` (8 clés dont `APP_SUBNET`) est le **contrat partagé**
  entre hubctl et `workshop_service` — figé par des contract tests des deux côtés.
- **Garde-fous identiques à hubctl v0.6.1** : ship = `origin/main` uniquement
  (refusé si l'atelier teste autre chose), commit testé exigé, **atelier conservé**
  si le déploiement prod échoue.
- **Warning mtime** : si `.workshop.env` a été modifié il y a **moins de 60 s**,
  l'opération journalise un warning (« hubctl a peut-être agi récemment »).
- **PAS de lockfile inter-outils en v1** : ne jamais lancer hubctl et l'UI
  simultanément sur la même app.

## Configurer le dépôt git d'une app (HUB_base ≥ 3.39.0)

Pour une app **sans remote git** (avec ou sans atelier) : bouton **« Configurer
le dépôt git »** dans la vue Santé (admin), ou `POST /api/apps/{slug}/git-config`.

- **Effet** : enregistre l'URL en DB, configure `origin` du repo local
  `APPS/X/`, puis **teste immédiatement** la connexion (`ls-remote`) — verdict
  OK / échec (cause git conservée) affiché dans la modale.
- **HTTPS uniquement** : les URLs SSH sont refusées (400).
- **Repos privés** : PAT GitHub **déjà enregistré** requis (`github_token` en
  DB settings — jamais affiché/rappelé par l'API). Sans PAT : verdict d'échec
  auth sur le test.
- **Form admin** : l'enregistrement d'une app y synchronise aussi le remote
  local **best-effort** (`git_sync` dans la réponse — warning non bloquant si
  le repo local est absent ou cassé).

## Quick Reference

| Ressource | Emplacement |
|-----------|------------|
| Code prod | `APPS/X/` |
| Override atelier | `APPS/X/.workshop.env` (généré par `hubctl atelier`) |
| Projet docker compose atelier | `X-ws` (via `-p X-ws`) |
| Slug atelier | `{slug}-ws` |
| Subnet atelier | 1er `/24` libre du pool `10.210.0.0/24` ×64 (`_WS_SUBNET_BASE="10.210"`, `_WS_SUBNET_COUNT=64` — clé `APP_SUBNET`, overlap-check) ; fail-hard si pool épuisé ou docker injoignable |
| Volume DB prod | `X-postgres-data` |
| Volume DB atelier | `X-ws-postgres-data` |
| Ports atelier | API `[10000-10499]`, frontend `[5200-5699]` |
| Ref testé en atelier | `WS_REF` + `WS_COMMIT` dans `.workshop.env` (lignes d'état du menu et garde-fous `--prod`) |
| Marqueur atelier actif | `APPS/X/.workshop.env` existe |
| Manifeste des groupes atelier | `APPS/.workshop-groups.json` (écrit par hubctl, lu en lecture seule par la vue ateliers du Hub — cf. « Atelier groupé ») |
| Health endpoint | `http://localhost:{API_PORT}/api/health` |
| Code hubctl | `hubctl_src/hubctl_cli/actions.py::_create_workshop`, `_update_workshop`, `_ship_workshop`, `_remove_workshop`, `action_atelier`, `_atelier_group_mount`, `_close_group`, `_after_remove_bookkeeping`, `_warn_solo_m2m` ; bulle : `hubctl_cli/dependencies.py` ; manifeste : `hubctl_cli/ws_groups.py` |

### Variables `.workshop.env` (8 clés max)

| Clé | Rôle |
|-----|------|
| `APP_SLUG` | `{slug}-ws` — pilote le projet compose, les conteneurs et le volume |
| `API_PORT` / `FRONTEND_PORT` / `FRONTEND_HTTPS_PORT` | ports atelier alloués dans les plages dédiées |
| `HTTPS_ENABLED` | `true` — atelier = miroir prod (spec 2026-09-19) ; pilote l'ajout de `docker-compose.https.yml` aux `-f` du compose atelier (`_ws_compose_files`) |
| `WS_REF` / `WS_COMMIT` | ref + commit du code testé (tracing du cycle `--maj`/`--prod`) ; `n/a` si `APPS/X` n'a pas de remote git |
| `APP_SUBNET` | subnet `/24` dédié du réseau `-ws` (pool `10.210.x`) — toujours écrit ; pool épuisé ou docker injoignable → création refusée (fail-hard, parité voie UI). Ateliers legacy sans cette clé : signalés au menu, recréer |

### Overrides atelier par app : `.workshop.overrides.env` (hubctl ≥ 0.17.0, HUB_base ≥ 3.83.0)

Fichier optionnel `APPS/X/.workshop.overrides.env` (dotenv, **committé par l'app**), fusionné dans l'env de tout `docker compose -p X-ws` (create/maj/ship/remove, voies hubctl ET UI). Précédence : `.env` prod < **overrides** < `.workshop.env` (les clés de l'allocateur gagnent toujours). Cas d'usage : apps qui bindent des ports host métier depuis leur `.env` prod (ex. exemple-app `PHILIA_NG_PORT`) — sans lui, l'atelier retente le port prod → conflit → restart loop (bug « Task 0 », 07/11/2026). Clés réservées (les 8 du contrat) présentes dans le fichier → ignorées avec warning ; fichier absent → comportement identique ; fichier modifié non commité → bloque `--maj` (check working tree). Premier exemple : `APPS/exemple-app/.workshop.overrides.env` (5290/5291).

### Commandes

```bash
./hubctl atelier X                  # [→] créer l'atelier — X = nom de dossier APPS/ OU slug prod
                                    # (défaut : app seule — avertissement M2M non bloquant si contacts)
./hubctl atelier X --groupe         # [→] bulle groupée deps + consommateurs : récap + confirmation O/N
./hubctl atelier X --solo           # accepté, no-op — identique au défaut (historique, no-op depuis 2026-12-24)
./hubctl atelier X --groupe --yes   # confirmer le montage du groupe sans prompt
                                    # (script/CI : hors TTY sans --yes = refus rc 2)
./hubctl atelier X --maj [--ref R]  # MAJ atelier : git fetch + checkout origin/main (ou R) + rebuild -ws
./hubctl atelier X --prod           # déployer origin/main validé en prod + supprimer l'atelier
                                    # (racine d'un groupe → referme le groupe monté)
./hubctl atelier X --prod --yes     # script/CI sur la RACINE d'un groupe : --yes requis, sinon
                                    # la fermeture groupée est REFUSÉE (ship OK, satellites
                                    # laissés ouverts — reclosables via choix 3 / --close-all)
./hubctl atelier --close-all      # fermer TOUS les ateliers actifs (confirmation globale O/N)
./hubctl atelier --close-all --yes # idem, sans confirmation (scriptable ; rc 1 = échecs partiels)
./hubctl --dry-run atelier X --maj  # simuler — --dry-run est GLOBAL (avant le subcommand)
```

> **Noms de dossiers uniquement** pour `--maj` et `--prod` : ces chemins
> historiques n'acceptent que le nom de dossier `APPS/X` — la résolution par
> slug prod (`APP_SLUG`) s'applique au chemin création, défaut solo **et**
> `--groupe` (depuis le 2026-12-24, cf. « Atelier groupé »).

### Commandes Docker brutes (debug)

```bash
# Lister les ateliers actifs
for f in APPS/*/.workshop.env; do echo "→ $(dirname "$f")"; done

# Voir les conteneurs atelier
docker ps --filter "name=-ws" --format "{{.Names}}\t{{.Status}}"

# Stop un atelier sans le supprimer (compose files = _ws_compose_files :
# docker-compose.yml + docker-compose.https.yml si HTTPS actif)
docker compose -p X-ws -f APPS/X/docker-compose.yml -f APPS/X/docker-compose.https.yml stop

# Cloner un volume manuellement (debug)
docker volume create X-ws-postgres-data
docker run --rm -v X-postgres-data:/from:ro -v X-ws-postgres-data:/to alpine cp -a /from/. /to/
```

## Implémentation dans hubctl

### Point d'entrée

`hubctl_src/hubctl_cli/__main__.py` — le subparser `atelier` déclare :
```python
atelier_parser = sub.add_parser("atelier", help="Creer, mettre a jour, deployer en prod ou supprimer l'atelier d'une app")
atelier_parser.add_argument("app", nargs="?", default=None,
                            help="Slug de l'app (omettre avec --close-all)")
# groupe mutuellement exclusif : --maj / --prod / --close-all / --serve
# + --ref REF (avec --maj seulement), --solo (historique no-op) /
# --groupe (bulle atelier opt-in) et --yes (sans confirmation : montage
# de groupe --groupe, fermeture de groupe, --close-all)
# --dry-run est un flag GLOBAL du parser principal (pas du subparser atelier)
```

### Fonctions helpers dans `actions.py`

- `_ws_project(app_slug) -> str` → `"X-ws"` (slugifié : lowercase, `_` → `-`)
- `_ws_env_path(app_slug) -> Path` → `APPS/X/.workshop.env`
- `_ws_exists(app_slug) -> bool`, `_ws_read_env`, `_ws_compose_env`
- `_ws_compose_files(app_dir, ws_env)` → fichiers `-f` du compose atelier (yml + https.yml si HTTPS actif)
- Allocation : `_ws_used_ports()`, `_ws_used_subnets()`, `_find_free_subnet()` (pool `10.210.x.0/24`)
- Git (cycle maj/ship) : `_ws_git_state`, `_ws_resolve_ref`, `_ws_git_restore`
- `_create_workshop(console, app_slug, *, dry_run=False) -> bool`
- `_update_workshop(console, app_slug, ref="main", *, dry_run=False) -> bool`
- `_ship_workshop(console, app_slug, *, dry_run=False, oui=False) -> bool`
- `_remove_workshop(console, app_slug, *, dry_run=False) -> bool`
- `action_atelier(console, app_slug, *, dry_run=False, maj=False, prod=False, ref=None, solo=False, groupe=False, oui=False) -> int | None` : dispatch flags → défaut **mono-app** (app seule, avertissement M2M `_warn_solo_m2m`) ; `--groupe` → création **groupée** (bulle, rc 0/1/2) ; `--solo` no-op (compat scripts) → menu 4 choix
- Atelier groupé : `dependencies.py` (graphe disque, `resolve_group` = contacts directs (1 saut)), `ws_groups.py` (manifeste `.workshop-groups.json`), et dans `actions.py` : `_resolve_atelier_target` (dossier ou slug — les deux chemins de création), `_ws_group_capacity_check`, `_atelier_group_mount`, `_close_group`, `_after_remove_bookkeeping`, `_warn_solo_m2m` (avertissement M2M non bloquant du défaut solo)

> Les numéros de ligne sont volontairement omis : ils dérivent à chaque évolution
> d'`actions.py`. Localiser par nom de fonction (`grep -n "^def _create_workshop"`).

### Réutilisation de l'existant

| Besoin | Code existant |
|--------|--------------|
| Shell + dry-run | `utils.run_shell()` |
| Health check | `_health_check(target, console, timeout, port_override)` |
| `.env` read/write | `env_manager.read_env()` / `write_env()` |
| Liste apps | `hub_state.get_apps()` / `get_workshop_apps()` |
| Détection mode dev | `hub_state.auto_detect_mode()` (dev si au moins 1 `.workshop.env`) |
| Confirmation TUI | `input()` — le menu atelier lit le choix via `input("Choix [1-4] : ")` (pas `widgets.confirm`) |

## Common Mistakes

| Erreur | Conséquence | Correction |
|--------|-------------|------------|
| `docker compose down -v` sur la prod | **Destruction irréversible de la DB prod** | `-v` UNIQUEMENT via `./hubctl atelier X` (menu → supprimer) ; jamais sur le projet default |
| Éditer `.env` au lieu de `.workshop.env` pour l'atelier | L'atelier écrase la config prod | L'atelier lit `.env` (commun) + override par `.workshop.env` (spécifique atelier) |
| Lancer `git pull`/`git checkout` manuels dans `APPS/X` pendant que l'atelier tourne | Code modifié à chaud pour l'atelier ET la prod (working tree partagé), sans tracing | Utiliser `./hubctl atelier X --maj` (hygiène + rollback + tracing `WS_REF`/`WS_COMMIT`) |
| Confondre "atelier actif" et "mode dev" | Le mode dev est global au parc, l'atelier est par-app | Mode dev = `auto_detect_mode()` retourne "dev" si ≥1 atelier actif |
| Supprimer `APPS/X/.workshop.env` à la main | Fiche fantôme au registre Hub (`{slug}-ws` sans SA utilisable) et atelier ingérable | **Reste interdit.** Toujours passer par `./hubctl atelier X` : depuis le 28/11/2026, le zombie (conteneurs subsistants) est auto-détecté (label compose) — l'unlink n'a lieu que si zéro conteneur subsiste, et la fiche Hub est purgée (fail-hard à la création, best-effort à la suppression) |
| Ignorer l'échec « suppression d'atelier incomplète » d'un `--prod` | État silencieusement partiel (prod ✓, atelier zombie) | Le ship échoue explicitement : diagnostiquer (`docker ps -a --filter label=com.docker.compose.project=X-ws`), relancer la suppression |

## Red Flags — STOP et corriger

- "Le déploiement atelier→prod se fait via la commande `ship`" → **Faux.** `ship` n'existe pas (archive de spec). Le déploiement implémenté est `./hubctl atelier X --prod` (déploie `origin/main` validé puis supprime l'atelier ; rollback prod avec atelier conservé en cas d'échec).
- "L'atelier copie la DB prod par défaut" → **Faux.** L'atelier clone la DB dans un nouveau volume `X-ws-postgres-data`. La prod `X-postgres-data` n'est jamais touchée.
- "`down -v` pour être sûr de nettoyer" → **Faux.** Sauf dans `_remove_workshop`, c'est une destruction de volume. Sur la prod = perte de DB.
- "On peut lancer plusieurs ateliers en une commande (`work X,Y,Z`)" → **Faux.** Un slug à la fois. Le multi-slug est documenté dans les specs historiques mais pas implémenté.
- "L'atelier déplace les fichiers vers un dossier dédié (schéma legacy)" → **Faux.** Schéma legacy abandonné. L'atelier vit dans `APPS/X/` avec override `.workshop.env`.

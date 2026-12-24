# Mise à jour du parc — la routine officielle

> Plan « unification des mises à jour » (oct. 2026) — remplace toutes les
> procédures antérieures. Spec : `docs/superpowers/specs/2026-10-27-unification-updates-design.md`.

## La routine par serveur (dans l'ordre)

```bash
cd <racine-du-parc>                # le méta-repo POULIDOR

hubctl doctor                      # 1. diagnostic (rapport seul, exit 1 si problème)
hubctl doctor --fix                #    si besoin : réalignements sûrs (confirmation, ou --yes)
hubctl --prod update hub           # 2. le Hub d'abord — BLOQUANT
hubctl --prod update all           #    ou d'un coup : hub + toutes les apps (hub d'abord)
./hub.sh status                    # 3. état + version déployée
```

`--dev` / `--prod` n'ont plus d'effet sur `update` : la bascule du moteur fait
l'équivalent de `make up` (branche HTTPS et overlay compris). `--dry-run`
existe partout : `hubctl --dry-run update hub`, `hubctl --dry-run update app
<slug> --yes`, `./hub.sh update --dry-run`.

## Rôles (qui fait quoi)

| Outil | Rôle |
|---|---|
| `hubctl update <hub\|app <slug>\|all>`, `hubctl app install` | **LA** commande de mise à jour et d'installation — un client du moteur transactionnel (pré-checks, point de restauration, retour arrière base comprise) |
| `hubctl update apps-scan` | Rapport d'adoption du parc, en lecture seule (apps gérées, non gérées, ateliers, arbres modifiés) |
| `hubctl app rebuild <slug>`, `hubctl rollback <hub\|slug> --confirm` | reconstruire une app sur le code en place, revenir au dernier point de restauration — les deux par le même moteur transactionnel |
| `hubctl doctor [--fix] [--yes]` | diagnostic des clones + réalignements sûrs |
| `hub.sh` | exploitation infra : start/stop/restart/logs/status/selftest/rebuild |
| `hub.sh update` | simple délégation → `hubctl update hub` |
| `update-hub.sh` | **déprécié** (warning), suppression prévue |
| `make build` / `make up` | build/exécution locale — ne mettent jamais à jour |

## Sémantique de `update hub`

Depuis la livraison 1 du moteur, `hubctl update hub` ne met plus le Hub à jour
lui-même : la CLI est un **client du moteur de mise à jour** — le démon hôte
`hubctl-update` (port 8778, posé par `install.sh` / `hubctl init`). Elle soumet
un job, affiche le plan, demande l'approbation, suit l'exécution et traduit le
verdict en code de retour. L'interface Hub et la CLI passent par le **même
moteur** (un seul chemin de code) ; moteur injoignable → message + consigne
(`sudo systemctl status hubctl-update`), jamais d'exécution locale parallèle.
Le méta-repo POULIDOR reste la source de vérité : la mise à jour avance le
méta et aligne les sous-modules aux **SHA figés par le plan**.

### La transaction (six étapes)

| Étape | Ce qui se passe |
|---|---|
| 1. Préparer | fetch de la cible (HTTPS + PAT, URL explicite) dans un espace à part ; étiquettes de retour arrière `:rollback-<version>` posées sur l'image **en service**, **avant** le build ; images pré-construites ; `.env` final calculé une seule fois ; détection des étapes hôte — **rien de vivant n'est touché** (un job non appliqué — plan à sec, échec avant la bascule — rend `:latest` à l'image en service et retire ses étiquettes) |
| 2. Contrôler | plan en attente d'approbation (`awaiting_approval`) : versions de→à, clés `.env` ajoutées/retirées, valeurs obligatoires manquantes demandées ; étape hôte requise → `blocked_host_step` (voir plus bas) |
| 3. Point de restauration | étiquettes de retour arrière vérifiées (posées à la préparation sur l'image que les conteneurs lancent réellement), dump de la base (à chaud), copie du `.env` — dans `journal/<id>/restore/` |
| 4. Bascule courte | arrêt propre, méta avancé au SHA figé (fast-forward **local**, plus de pull réseau), `.env` final écrit tel quel, `up -d` depuis des images **déjà construites** — la bascule ne build pas |
| 5. Porte de santé | `/api/health` sain **et** version attendue |
| 6. Verdict | `succeeded` ; sinon **retour arrière automatique** (`rolled_back`) : base restaurée proprement (attente que la base réponde, connexions terminées, `DROP`/`CREATE` + replay du dump vérifié), `.env` et images d'origine, porte de santé rejouée. Retour arrière lui-même en échec → `rollback_failed` : point conservé + procédure manuelle |

La file est **sérielle** : un seul job à la fois (les demandes concurrentes
sont refusées — « un job est déjà en cours »). Une approbation en attente
expire au bout de 24 h. Après une coupure (démon, Hub, reboot), la reprise est
automatique au retour du démon : bascule attestée → retour arrière ; sinon le
job passe `interrupted` (artefacts conservés) et reprend d'une relance.
`--dry-run` (option globale : `hubctl --dry-run update hub`) fait toute la
préparation, affiche le plan puis le verdict `dry_run` — rien d'appliqué. Parc
déjà à la cible → verdict `already_up_to_date`.

### Où lire un journal

Tout vit **sur l'hôte**, dans `~/.config/hubctl/journal/<id>/` (source de
vérité, jamais dans la base du Hub) :

| Fichier | Contenu |
|---|---|
| `job.json` | état courant du job, plan, verdict, versions |
| `events.jsonl` | chronologie append-only (début/fin/résultat de chaque étape) |
| `plan.json` | le plan soumis à approbation |
| `logs/<étape>.log` | sorties complètes (prechecks, fetch, build, switch, up, health, rollback…) |
| `restore/` | point de restauration : manifeste, dump de base, `.env` d'avant |

Purge : les jobs terminaux les plus anciens partent au-delà des 20 derniers
(ou 200 Mo au total) ; un job non terminal n'est jamais supprimé.

### Étape hôte requise : `blocked_host_step`

Si l'installation hôte exige une action root (unités systemd à jour, paquets…),
le job s'arrête **avant toute modification du parc en service** avec la liste
des écarts et une **seule consigne** (les images de la nouvelle version sont
déjà construites dans l'espace de travail : la reprise n'a rien à reconstruire) :

```bash
sudo ./install.sh   # idempotent, relançable sans risque
```

Relancez ensuite la mise à jour : elle reprend après recontrôle — jamais un
second « sudo » à côté. Le moteur lui-même n'a **aucun droit sudo**.

> Un **plan à sec** (`--dry-run`) bloqué par une étape hôte reste un plan à
> sec : après « recontrôler », il se termine par le verdict `dry_run`, rien
> n'est appliqué. Relancez sans `--dry-run` pour mettre à jour.

### Refus « lance une image que le démon ne connaît plus »

Le moteur pose ses étiquettes de retour arrière sur l'image que les
conteneurs lancent **réellement** — c'est elle qu'un retour arrière remet en
service. Sur le magasin d'images containerd (installations récentes, Docker
29), un `docker compose build` — même entièrement en cache, même sans
changement de source — donne à `:latest` une **nouvelle identité** : les
conteneurs déjà lancés gardent l'ancienne, que le démon ne sait plus désigner.
Un `make build`, un `docker compose build` sans `up -d`, ou un plan à sec sous
le moteur 0.29.0 suffisent.

Le moteur ne promet pas un retour arrière qu'il ne pourrait pas tenir : la
mise à jour (le plan à sec compris) est **refusée avant le build**, sans rien
toucher, en nommant les services en cause :

```
impossible de poser l'étiquette de retour arrière : le conteneur de « hub-api »
lance une image que le démon ne connaît plus (sha256:…) …
recréer ces conteneurs depuis les images en cours (ils redémarrent), puis
relancer : cd ~/POULIDOR/HUB_base && docker compose -p hub_base up -d --force-recreate hub-api
```

Appliquez la commande affichée **telle quelle** — `--force-recreate` est
nécessaire : quand `:latest` contient le même contenu que le conteneur, un
simple `up -d` rend 0 sans rien recréer — puis relancez la mise à jour. Seuls
les services nommés redémarrent (pas la base). À savoir : ces conteneurs
tournent ensuite sur l'image que `:latest` désigne — le plus souvent le même
contenu rebuild ; si le build était parti d'une autre source, c'est cette
version-là qui démarre.

### Source des mises à jour

Par défaut : l'`origin` du méta vivant, **normalisée en HTTPS** — le dépôt
public sur une installation standard, le fork client sinon (jamais de downgrade
de lignée, jamais l'origin SSH). Pour la changer (fork → public, dépôt nu
local…) :

```bash
hubctl update --set-source https://github.com/<org>/POULIDOR.git
printf '%s' "$PAT" | hubctl update --set-source https://github.com/<org>/POULIDOR.git --set-source-pat-stdin
hubctl update --show-source   # n'affiche JAMAIS la valeur du PAT
```

La source vit dans `~/.config/hubctl/update_source.json` ; le PAT dans
`update_source.pat` (mode 0600, lu sur stdin — jamais en argv ni dans un
journal). Sur un dépôt public, aucun PAT n'est envoyé (usage anonyme).

### Budgets par étape (`HUBCTL_ENGINE_BUDGET_*`)

Chaque étape a un budget en secondes ; au-delà, **tout son groupe de
processus** est tué (aucun fil orphelin). Défauts :

| Variable | Étape | Défaut |
|---|---|---|
| `HUBCTL_ENGINE_BUDGET_FETCH` | fetch git | 600 s (10 min) |
| `HUBCTL_ENGINE_BUDGET_BUILD` | build des images | 2700 s (45 min) |
| `HUBCTL_ENGINE_BUDGET_UP` | `up -d` | 300 s (5 min) |
| `HUBCTL_ENGINE_BUDGET_HEALTH` | porte de santé | 300 s (5 min) |
| `HUBCTL_ENGINE_BUDGET_DUMP` | dump de base | 600 s (10 min) |
| `HUBCTL_ENGINE_BUDGET_HOST_CHECK` | `install.sh --check` | 60 s |

### Codes de retour de `hubctl update hub`

| Code | Signification |
|---|---|
| `0` | `succeeded` — mise à jour faite, déjà à la cible, ou dry-run |
| `1` | échec : pré-checks, build, `blocked_host_step` (consigne affichée), job déjà en cours, refus/annulation |
| `2` | confirmation impossible : pas de terminal interactif sans `--yes` (ou valeurs obligatoires manquantes hors terminal) — rien n'est approuvé ni annulé |
| `3` | `rolled_back` — retour arrière automatique effectué, parc à l'état d'avant |
| `4` | moteur injoignable, ou ancien démon encore en service (consigne affichée) |

> Couverture des builds : le moteur reconstruit les images du compose du Hub
> (`docker compose build` dans l'espace de travail) ; `hubctl` reste un script
> bash (aucun build). Une release qui avance **HUBsocle** (images
> `poulidor/socle-api|web`) exige le même complément qu'avant : `hubctl socle
> build` puis rebuild des apps consommatrices — hors flux `update hub` en
> livraison 1.

## Apps : mise à jour et installation par le moteur (livraison 2)

Depuis la livraison 2, les applications passent par le **même moteur** que le
Hub. La CLI est un client : elle soumet un job `kind=app` au démon
`hubctl-update`, affiche le plan, demande la confirmation et suit l'exécution.
L'ancien chemin (git pull + rebuild, en parallèle) est retiré.

### Mettre à jour une app

```bash
hubctl update apps-scan                   # état du parc : gérées, non gérées, ateliers, arbres modifiés
hubctl --dry-run update app <slug> --yes  # le plan seul, rien n'est touché
hubctl update app <slug>                  # plan → confirmation → transaction
```

Le slug est la valeur de `APP_SLUG` dans le `.env` de l'app. Il est résolu à
la soumission en **dossier réel** (qui peut différer du slug), **projet
compose réel** (lu sur les conteneurs vivants — jamais un projet
`-p <slug>` fantôme) et **source** (l'`origin` du clone, normalisé en HTTPS,
jamais modifié). Un slug déclaré par plusieurs dossiers est refusé
(`duplicate-slug`) : corrigez l'un des `.env`. Le moteur valide l'identité
reçue contre le disque — il ne devine jamais.

Refus avant toute soumission : un **atelier actif** sur l'app (marqueur
`.workshop.env` — le fermer d'abord : `hubctl atelier <slug> --prod` ou
`hubctl atelier --close-all`) ; une app **non gérée** (sans dépôt git, sans
`VERSION` ni `Makefile` : listée par `apps-scan`, jamais touchée).

La transaction est celle du Hub (six étapes, cf. « Sémantique de `update hub` ») :

- **préparation** : fetch de la cible sur la branche `main` ; work space
  `APPS/<dossier>/` posé à côté d'un `HUBsocle/` checkout à la version du pin
  `APP_SOCLE_VERSION` (pin introuvable → refus, remède `./hubctl socle
  build` ; sans pin, tête du socle du parc) ; `.env` final calculé une fois ;
  étiquettes de retour arrière `:rollback-<version>` posées sur l'image en
  service **avant** le build (le build reprend le nom `:latest`) ; build des
  images dans le work space — l'app vivante n'est pas touchée ;
- **plan** : versions de → à, dossier et projet compose réels, fusion du
  `.env`, étapes hôte, avertissements ;
- **point de restauration** : étiquettes de retour arrière `:rollback-<version>`
  vérifiées, `pg_dump` de la base postgres de l'app, copie du `.env` — sur un
  compose qui porte **plusieurs** services postgres (une app enveloppant un
  outil externe muni de sa propre base), la base dumpée est celle du service
  qui suit la convention du gabarit (`container_name: ${APP_SLUG}-postgres`) ;
  à défaut, le premier service à image postgres du fichier ;
- **bascule courte** : arrêt du projet, avancement du dépôt au SHA figé,
  `.env` final, `up -d` depuis des images déjà construites — jamais
  `sync-env`, jamais `make` ;
- **porte de santé** : `/api/health` doit annoncer la **version attendue** ;
- **verdict**, ou retour arrière automatique : base restaurée (`DROP`, replay
  du dump), `.env` restauré, images précédentes, ancienne version vérifiée
  par son numéro.

Le `.env` : les valeurs existantes gagnent toujours (`APP_SLUG`, ports,
`HUB_HOST`, `APP_SUBNET`, mots de passe, clé de chiffrement) ; les nouvelles
clés de l'`.env.example` sont ajoutées ; `APP_VERSION` est aligné sur la
version cible (ce que `make sync-env` faisait) ; les variables obligatoires
`${VAR:?}` manquantes sont demandées à la confirmation. Une variable
obligatoire **au nom de secret** (mot de passe, jeton) ne peut pas être saisie
à la confirmation — le moteur refuse tout secret dans un job : écrivez-la
dans le `.env` de l'app, puis relancez.

Un seul point de restauration par app. Une base **non postgres** (autre
dépôt de données) n'est pas couverte : le plan l'annonce (« retour arrière
sans restauration de données »).

Plusieurs cibles : `hubctl update hub <slug> <slug>` fait le Hub d'abord puis
les apps l'une après l'autre (le moteur est sériel) ; `*` / `all` = le Hub et
les apps gérées ; la série s'arrête sur un code `2` ou `4`.

### Codes de sortie de `hubctl update app`

**Une app seule** (`hubctl update app <slug>` ou `hubctl update <slug>`) : le
code du moteur, comme `update hub` — `0` succès (ou plan à sec, ou déjà à la
cible), `1` échec (y compris `rollback_failed` : le point de restauration est
conservé et la procédure manuelle est affichée), `2` confirmation refusée,
`3` retour arrière automatique effectué (l'app est à l'état d'avant, base
comprise), `4` moteur injoignable ou ancien démon.

**Plusieurs cibles** (`hubctl update <slug> <slug>`, `*`, `all`) : le
**nombre d'échecs** de la série — un retour arrière compte pour un échec ;
lorsque la liste ou le joker ne couvre qu'**une seule** app, le code du moteur
est rendu, comme pour une app seule. Les codes `2` et `4` sont rendus tels
quels et arrêtent la série. Le motif précis de chaque app se lit dans le
verdict affiché à la fin du suivi et dans le journal du moteur.

### Reconstruire une app (rebuild)

Cas d'usage : la vue **Mises à jour** du Hub signale « ⚠ tourne vX — rebuild
requis » — le dépôt de l'app est à la cible, mais ses conteneurs tournent
sur un build antérieur. Une mise à jour ordinaire conclurait
`already_up_to_date` sans rien reconstruire ; le rebuild, lui, refait la
transaction **sur le code en place** :

```bash
hubctl app rebuild <slug> [--yes]     # dans le Hub : bouton Rebuild de la ligne « rebuild requis »
```

- **Même transaction que la mise à jour** (six étapes, point de restauration
  compris) : le moteur reçoit un job `update` portant le drapeau `rebuild` —
  le court-circuit « déjà à jour » est sauté ; workspace, `.env` final, build,
  bascule courte, porte de santé et retour arrière automatique sont rejoués
  à l'identique. Dans le Hub, le bouton suit le même flux que « Mettre à
  jour » (plan, approbation, suivi, historique, rollback).
- **Socle** : le build utilise les images du socle épinglé
  (`APP_SOCLE_VERSION`) ; si elles sont absentes de l'hôte, le **socle
  courant** est employé et `APP_SOCLE_VERSION` du `.env` final ré-épinglé à
  sa version — le plan l'annonce (« réaligné par rebuild (images de <pin>
  absentes) »).
- **Refus avant soumission** : un atelier actif sur l'app (le fermer d'abord).
- **Prérequis** : le moteur (`hubctl-update`) en **0.37.0 minimum**. Un démon
  plus ancien ne connaît pas le drapeau : le Hub répond alors 502 « démon hôte
  trop ancien pour le rebuild — mettez à jour hubctl puis redémarrez
  hubctl-update » — jamais une acceptation muette ; le 409 « un job est déjà
  en cours » reste rendu tel quel.
- **Codes de sortie** : ceux de `update app` — `0` reconstruite et saine,
  `1` échec, `2` confirmation refusée, `3` retour arrière automatique,
  `4` moteur injoignable ou ancien démon.

### Installer une app

```bash
hubctl --dry-run app install <url-git>    # simulation pure : aucun clone, aucune fiche, aucun job
hubctl app install <url-git> [--no-deps]  # installation
```

Dans cet ordre :

- **côté Hub** — ports alloués, fiche créée **et approuvée** au registre du
  Hub (mot de passe admin : `HUBCTL_ADMIN_PASSWORD`, sinon `ADMIN_PASSWORD` de
  `HUB_base/.env`, sinon saisie masquée ; sans mot de passe l'installation
  s'arrête avant toute fiche) ;
- **côté moteur** — un job d'installation : clone de la source, `.env` généré
  (les secrets sont générés par le moteur, jamais demandés ni affichés),
  images du socle garanties, build, démarrage, porte de santé ; plan affiché
  puis confirmé ;
- **après le verdict** — certificat signé par la CA du Hub, synchronisation
  du coffre.

Les dépendances de `depends.yaml` sont installées d'abord, chacune par son
propre job. Un échec après le démarrage **défait** l'installation
(conteneurs arrêtés, volumes conservés, dossier retiré) : il n'y a pas
d'état antérieur à restaurer. Codes : `0` ; `1` (Hub, job ou dépendance) ;
`2` (confirmation refusée) ; `4` (moteur injoignable).

### Source et PAT

Un **seul** PAT hôte : `~/.config/hubctl/update_source.pat` (0600), déposé
par `hubctl update --set-source <url> [--set-source-pat-stdin]`. Il sert au
méta **et** aux dépôts d'apps privés ; un dépôt public reste en usage
anonyme. L'URL de `update_source.json` est celle du **méta** : elle ne
s'applique jamais aux apps (une app a pour source l'`origin` de son clone).
Le remote SSH d'un clone n'est jamais utilisé ni modifié par le moteur. Le
PAT ne figure jamais dans un journal, un `job.json` ni une ligne de commande.

### Correctifs de sûreté (Hub et apps)

- une **reprise** (`resume`) dont la cible a changé exige une **nouvelle
  approbation** : l'admin a approuvé un plan, pas un autre ;
- un job **non appliqué** (plan à sec, échec avant la bascule, **annulation**
  — par un clic, par une nouvelle demande qui le remplace, ou par expiration à
  24 h —) laisse le parc exactement comme avant : `:latest` est rendu à
  l'image en service, les étiquettes de retour arrière sont retirées ;
- un **plan à sec ne s'applique jamais**, y compris derrière une étape hôte ;
- le retour arrière **attend que la base accepte les connexions** avant de la
  restaurer (elle vient d'être relancée) ; au bout de 120 s sans réponse,
  `rollback_failed` avec la cause ;
- les images attendues sont **re-vérifiées avant le point de restauration** :
  une image disparue pendant l'attente donne un échec propre, rien n'est
  modifié ;
- un **retour arrière dont l'ancienne version ne repasse pas la porte de
  santé** se termine en `rollback_failed` : le point de restauration est
  **conservé** et la procédure manuelle est affichée — jamais un « retour
  arrière réussi » mensonger ;
- `resume` et `recheck` sont refusés hors de leur état d'attente et consommés
  une seule fois.

### Limites de la livraison 2 — toutes levées depuis

À la livraison 2, l'interface Hub soumettait encore les apps par l'ancien
chemin, sans notification ni audit du verdict, sans identité d'app sur la
fiche, et sans retour arrière manuel. Ce n'est plus le cas : l'onglet
**Mises à jour** soumet les apps au même moteur que la CLI (job, miroir SQL
et audit), notifie les admins du verdict, enregistre l'identité de l'app sur
sa fiche à la soumission, et le retour arrière manuel existe dans le Hub
(bouton — cf. « le centre de mises à jour ») comme en CLI (`hubctl rollback
<hub|slug> --confirm`, livraison 5).

## Mise à jour via l'interface Hub — le centre de mises à jour (livraison 4)

Pour les administrateurs, l'onglet **Mises à jour** du Hub est le **centre** :
carte Hub (version → cible du parc, état git), liste des apps avec badges,
panneau de suivi partagé (étapes, durées, journal en direct), historique.
La documentation utilisateur détaillée vit dans `HUB_base/docs/GUIDE_ADMIN.md`
(section « Le centre de mises à jour »).

- **Plan puis confirmation pour tout déclenchement, Hub compris** : le bouton
  « Mettre à jour le Hub » suit le même flux que les apps — plan lisible,
  approbation explicite d'un admin, jamais d'auto-approbation.
- **Retour manuel** : bouton par composant quand un point de restauration
  existe (dernière mise à jour réussie). La confirmation rappelle le texte
  réglementaire : la base et la configuration reviennent à l'état d'avant la
  mise à jour, ce qui a été écrit depuis est perdu, indisponibilité ~1-2 min.
  Opération audité avec le point choisi ; le point d'origine est conservé
  après un retour réussi (remplacé par la prochaine mise à jour réussie) et
  un rollback ne peut pas être annulé.
- **Rebuild** : la ligne d'une app dont les conteneurs tournent sur un build
  antérieur à son dépôt porte le chip « ⚠ tourne vX — rebuild requis » et un
  bouton **Rebuild** à la place de « Mettre à jour » — même flux que la mise
  à jour (plan, approbation, suivi, historique, rollback). Exige le moteur en
  0.37.0 minimum ; cf. « Reconstruire une app (rebuild) ».
- **Notifications** : chaque verdict et chaque « étape hôte requise » notifie
  une fois les admins actifs (message + temps réel), avec lien vers la vue.
- **Badge navbar** : signale une mise à jour disponible ; disparaît quand
  il n'y en a plus.
- Le suivi **continue pendant la recréation de `hub-api`** : la mise à jour
  du Hub recrée son propre conteneur en plein job, le front se rattache
  automatiquement.

- **Prérequis** : le service hôte `hubctl-update` doit tourner **et être le
  moteur en 0.32.0 minimum** (`kind=rollback`) — vérification :
  `curl -H "X-Atelier-Token: $(cat ~/.config/hubctl/atelier_token)" http://172.17.0.1:8778/health`
  → la réponse porte la clé `engine`.
- **Journal** : l'état des jobs vit dans `~/.config/hubctl/journal/<id>/`
  (avec `restore/` = point de restauration : manifeste, dump, `.env`).
- **Réparation nocturne** : le cycle automatique (`hubctl-repair.timer`)
  **refuse de tourner pendant un job moteur actif** (refus journalisé) — un
  cycle de réparation n'est jamais parallèle à une mise à jour.
- **Arrêt manuel** : `systemctl stop hubctl-update` (le process spawn un enfant —
  ne pas tuer le PID nohup à la main, passer par systemd).
- **Voie de secours** : si l'UI est en échec, la CLI reste la voie documentée —
  `hubctl update hub` (plan, confirmation explicite, verdict détaillé),
  `hubctl rollback <app|hub> --confirm` pour le retour arrière (livraison 5) et,
  pour le retour arrière d'urgence, la procédure manuelle affichée par le
  verdict `rollback_failed`.

## Migration des stations (une fois par serveur)

> La montée du démon (`hubctl-update`) vers le moteur actuel ne demande
> **aucun `install.sh` ni étape root** : le moteur arrive par une mise à jour
> ordinaire du parc (pull du méta), et le job de mise à jour du Hub « tend la
> main » au démon neuf en fin de course — état terminal écrit au journal, arrêt
> de l'ancien démon, `Restart=on-failure` relance le code neuf qui rattache le
> journal. On migre **une station à la fois**, la suivante seulement après des
> points de contrôle verts.

1. **Précheck (avant de toucher quoi que ce soit)** :
   - `hubctl doctor` — rapport seul, exit 1 si problème ; applique les remèdes
     affichés (« remède : … ») avant de continuer. Un arbre sale, un sous-module
     dérivé ou un pointeur HUB_base non aligné sont **bloquants** ;
   - vérifier que **chaque app du serveur est locale** : `GET /api/apps`
     (admin) → toutes les fiches `is_remote: false`. Une fiche
     `is_remote: true` avec une `api_url` en IP Docker interne (10.42.x) est
     une fiche « poissée » par l'installation via le catalogue (corrigé en
     HUB_base 3.127.1) — la réparer **avant** la migration (§ ci-dessous) ;
   - git propre sur le méta, HUB_base et chaque app (le doctor le couvre).
2. **Migrer** : mise à jour ordinaire via le centre (plan → confirmation) ou
   `hubctl update hub`. Le démon neuf arrive avec le parc ; aucune étape
   manuelle n'est requise pendant la bascule.
3. **Contrôler après la bascule** :
   - `curl -H "X-Atelier-Token: $(cat ~/.config/hubctl/atelier_token)" http://172.17.0.1:8778/health`
     → `"engine"` ≥ `0.32.0` (requis pour `kind=rollback`) ;
   - `/api/health` du Hub : 200 ;
   - chaque app : `hub_connected: true` (le register de re-boot ne repart pas
     — c'est normal, le token M2M prend le relais) ;
   - le journal du job montre la **passation** : le job a continué côté démon
     neuf après l'arrêt de l'ancien ;
   - **en secours seulement** (démon qui ne revient pas) :
     `sudo systemctl restart hubctl-update`.
4. **Station suivante** : seulement une fois tous les points de contrôle verts.

### Réparer une fiche « poissée » (install catalogue < HUB_base 3.127.1)

Une app installée depuis le catalogue avant la correction terminait avec
`is_remote: true` et une `api_url` en IP Docker interne (10.42.x) : **le centre
refuse toute mise à jour (422 `remote_app`)**. Réparation, dans l'ordre :

1. `APP_HOST=<hub host>` dans le `.env` de l'app (l'IP LAN du Hub, la même que
   le `HUB_HOST` du Hub) ;
2. `docker compose -p <projet> up -d --force-recreate` depuis le dossier de
   l'app (`--force-recreate` est obligatoire : `up -d` seul ne détecte pas
   toujours un changement de `.env`) ;
3. `POST /api/apps/auto-register` (admin) — corrige `api_url` et `frontend_url`
   sur le hub host (l'auto-register ignore `custom_host`) ;
4. `UPDATE applications SET is_remote=false WHERE slug='<slug>';` en DB du Hub —
   **aucune voie admin ne touche ce flag** (l'app ne re-poste pas son register
   tant que ses credentials existent : register = premier boot seulement) ;
5. re-vérifier `GET /api/apps` : `is_remote: false` et `api_url` sur le hub host.

## Réécriture d'historique : migration du déploiement (méta 0.80.14+)

> Chaque réécriture de l'historique du parc — la purge open source du
> **4 novembre 2026**, puis la réécriture qui précède son passage en public —
> met dans ce cas tout déploiement créé **avant** elle : la routine ci-dessus
> ne marche plus directement. Votre clone n'a plus d'ancêtre commun avec le
> remote ; `hubctl --prod update hub` échouera (« histories divergentes »,
> sous-modules introuvables). **Le hub en production n'est pas impacté** : les
> conteneurs tournent indépendamment de git, et vos données (`.env*`, `APPS/`,
> `storage/`, `secrets/`, coffre, volumes) sont hors git.

Migration (une fois par serveur et par réécriture, ~15 min, données préservées) :

**1. Récupérer le script** — un `git pull` est impossible (historiques sans
ancêtre commun), mais `git fetch` seul fonctionne :

```bash
cd <racine-du-parc>
git fetch origin
mkdir -p scripts
git show origin/main:scripts/migration-oss.sh > scripts/migration-oss.sh
```

**2. Lancer la migration** — l'URL SSH/auth de votre déploiement est réutilisée
(toute erreur restaure automatiquement votre dépôt git d'origine). Les
sous-modules étant en HTTPS dans le `.gitmodules`, un déploiement par clé de
déploiement (origin en SSH) les fait passer par la même clé :

```bash
bash scripts/migration-oss.sh
```

**3. Avant de relancer le Hub** — l'ancienne variable de domaine du Hub (une
ligne `*_DOMAIN` de votre `.env`) n'existe plus dans cette version : le vhost
nginx codé en dur qui servait un service externe sur le port 443 du Hub a été
supprimé au profit du routage générique par noms (vue admin « Routage »).
Si votre `.env` la définit encore, elle devient
simplement sans effet — suivez l'étape 4 ci-dessous pour re-servir le domaine
via le mécanisme générique.

```bash
./hub.sh rebuild                     # build + up -d, sans git pull : recrée les conteneurs dont l'image a changé
./hubctl doctor                      # vérification complète
```

**4. Après le redémarrage : re-servir le domaine via le routage générique**
(une fois, seulement si votre déploiement servait un domaine public via
l'ancien vhost dédié) :

1. UI admin, vue **Routage** : renseigner la zone DNS si elle est vide
   (`hub_dns_zone`, ex. `hub.example.lan`) — c'est elle qui active le
   routage par noms.
2. Toujours dans la vue **Routage**, créer un **service routé** : nom
   libre (ex. le nom du service externe), `dns_name` = le domaine que
   servait l'ancien vhost — le domaine figurant dans cette variable de
   votre `.env` (FQDN complet, il peut être
   hors zone), `target_url` = la cible HTTPS du proxy (ex.
   `https://host.docker.internal:4443`, port HTTPS publié par l'application
   proxy du parc).
3. Le certificat dédié (CN/SAN = domaine exact, signé par la CA interne du
   Hub) est émis automatiquement à la première publication du routage —
   aucun `certs/server/…` à créer à la main.

Équivalent via l'API admin : `PUT /api/routing/zone` puis
`POST /api/routing/services` (champs `name`, `dns_name`, `target_url`,
`is_enabled`). Tant que ce service n'est pas créé, le domaine public n'est
plus servi sur le 443 du Hub ; l'application reste joignable sur son port
publié et via son nom de routage d'app (`<dns_name>.<zone>`).

Le script renomme l'ancien `.git` (rollback trivial possible) et conserve
tous vos fichiers locaux. Après migration, la routine officielle ci-dessus
redevient la norme. Les apps de `APPS/` ne sont pas concernées : leurs dépôts
ne sont pas réécrits.


## Forks de déploiement : tirer SES propres mises à jour

> Le tooling (`hubctl update`, `update-submodules.sh`, `hubctl doctor`) tire tout
> du remote `origin` du méta et des sous-modules. Un fork de déploiement doit donc
> avoir **origin = son propre fork** (c'est lui qui porte ses updates) et
> **upstream = l'org officielle** (l'org d'origine du méta, celle de l'ancienne
> `origin` — canal public `poulidor-hub` ; rapatriement volontaire contrôlé).
> Modèle déjà en place sur `HUB_base`.

### Bascule d'un serveur (une fois par déploiement)

```bash
cd <racine-du-parc>                                  # branche main, arbre propre
scripts/fork-remotes.sh --fork-url git@github.com:<org>/POULIDOR.git --check
scripts/fork-remotes.sh --fork-url git@github.com:<org>/POULIDOR.git --dry-run
scripts/fork-remotes.sh --fork-url git@github.com:<org>/POULIDOR.git --yes
```

Le script :

- bascule `origin` du méta vers le fork et met l'**ancienne** origin en `upstream` ;
- bascule chaque sous-module forké (détection d'existence par `git ls-remote` ;
  un fork absent est **conservé sur l'officiel** avec un warning) ; l'URL du fork
  reprend le schéma de `--fork-url` (SSH ou HTTPS) — le `.gitmodules` officiel
  est en HTTPS, un fork privé reste donc accessible par clé ;
- pose une **surcharge locale** `submodule.<nom>.url` dans `.git/config` du méta :
  le `.gitmodules` versionné reste identique à l'officiel → **zéro conflit** au
  rapatriement amont ;
- affiche le récap des apps `APPS/*` (info : chaque app est un cas par déploiement,
  gérée par `app install` / le coffre).

Si un sous-module forké porte un **autre nom de repo** (ex. `HUB_base` forké en
`<org>/HUB`), passe le mapping explicite (répétable) :

```bash
scripts/fork-remotes.sh --fork-url git@github.com:<org>/POULIDOR.git \
  --sub HUB_base=git@github.com:<org>/HUB.git --yes
```

La routine de mise à jour reste **strictement identique** ensuite : `hubctl update
hub` tire désormais de ton origin, c'est-à-dire ton fork.

### Suivre l'amont officiel (rapatriement volontaire)

```bash
scripts/fork-remotes.sh --fork-url git@github.com:<org>/POULIDOR.git --pull-upstream
./hubctl update hub            # appliquer (build + health)
```

`--pull-upstream` fait, dans cet ordre imposé : fast-forward de chaque sous-module
forké depuis `upstream/main` **puis** fast-forward du méta — les pointeurs du méta
doivent exister dans les forks avant d'être avancés. Pushes **vers le fork
uniquement** ; toute divergence (WIP, historique divergent) est sautée avec un
warning, jamais fusionnée automatiquement.

### Garde-fous des forks

1. **Jamais de `git push` vers `upstream`** (l'org officielle) depuis un fork —
   `--pull-upstream` ne pousse que vers origin.
2. **Jamais de `git submodule sync`** après la bascule : il réécrirait les URLs
   officielles du `.gitmodules` par-dessus les surcharges du fork.
3. **`.git/config` n'est pas versionné** : après un re-clone du méta (PRA,
   migration OSS), **relancer le script** de bascule.
4. Après bascule, resynchroniser le coffre (`hubctl vault sync`) pour que les
   `git_url` des apps récapitulent les bons remotes.

## Les interdits

1. **Jamais de `git push` depuis un clone dont l'historique diverge** —
   cela ressusciterait un ancien historique purgé sur les remotes.
2. **Jamais de `git pull` manuel dans un sous-module** (HUB_base, HUBCSS…) :
   passez par le méta (`hubctl update hub` / `git pull --ff-only` au méta).
3. **Jamais `docker compose down -v`** : détruire les volumes = détruire les données.
4. **Jamais de `doctor --fix` sur une branche non mergée** : le tooling refuse,
   ne forcez pas (`-D` manuel = perte possible de travail).
5. **Jamais de `git pull` ni de `make build` / `make up` manuels dans une app
   pour la mettre à jour** : `hubctl update app <slug>` (ou `update all`).
   Le moteur calcule le `.env` final, construit hors du parc vivant et garde
   un point de restauration ; l'ancien chemin de mise à jour des apps est
   retiré.

## Cas « historique réécrit » (ex. purge du 26/10/2026)

Symptôme : `update hub` échoue au pré-check `hub_base.aligned_origin`
(« historique divergent »), ou `git pull` refuse de fusionner.

Remède (par clone concerné) :

```bash
git -C HUB_base fetch origin --prune
git -C HUB_base checkout main
git -C HUB_base reset --hard origin/main
```

Un re-clone dans un dossier neuf fonctionne aussi (recopier alors `.env`,
`secrets/`, `certs/`, `storage/` — les données ne sont pas suivies par Git).

## Lien avec les releases

Toute release d'un composant (HUB_base, hubctl, HUBCSS…) passe par
`release-on-main` : bump VERSION + CHANGELOG, puis bump du **pointeur** dans
le méta-repo. C'est ce pointeur que `hubctl update hub` applique — la règle
« une release composant = une release méta » garantit que la mise à jour du
Hub est toujours reproductible côté serveur.

### Les gardes de version

Rien ne s'appuie sur la discipline seule — un contrôle refuse une release
incohérente avant qu'elle ne parte :

- **`hubctl release check`** (lecture seule) : cohérence de la source de
  version, de la tête du CHANGELOG, des dérivés, du badge README, de la
  version affichée et des pointeurs de sous-modules ; `--all` couvre le méta
  et ses sous-modules, `--staged` juge en plus le périmètre du commit de
  release. Les sous-commandes `bump`, `pointer` et `archive` écrivent (bump
  gardé, pointeur de sous-module, archivage du CHANGELOG) mais ne committent,
  ne poussent et ne taggent jamais : la release reste un geste du mainteneur.
- **Hook `pre-push`** (`bash scripts/install-version-guard.sh`, depuis la
  racine du dépôt) : refuse toute régression de `VERSION`, sur n'importe
  quelle branche ; un push vers `main` qui change `VERSION` est un push de
  release — il lance `hubctl release check` et refuse le push si le contrôle
  échoue ou ne peut pas analyser.
- **CI du méta** (job `coherence-release`) : `VERSION` == badge du README ==
  première entrée du CHANGELOG.
- **`bash scripts/sync-parc-version.sh --check`** : la version affichée
  (badge README, pages du guide) ne dérive pas de `VERSION`.

### Publier sur le canal public (mainteneurs)

Les mains privées des sept dépôts sont publiées vers l'org publique
`poulidor-hub` par `scripts/publish-public.sh` — sans rebase, le méta en
dernier (ses sous-modules référencent des commits qui doivent déjà être
publics). Sans option, le script est un **dry-run** : il exécute tout le
pré-vol et ne pousse rien ; `--yes` publie, `--verify` reclone anonymement le
méta public pour contrôler le résultat. Le pré-vol refuse — et un refus
signifie **aucun push nulle part** — un dépôt public qui porte des commits
étrangers, un dépôt injoignable, une valeur interdite trouvée par la garde
`oss-guard` dans la plage à publier, une garde inutilisable, ou une
incohérence de version (`hubctl release check --all`). Détail, options et
codes de sortie : en-tête du script.

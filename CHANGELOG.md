## [0.107.72] - 24 décembre 2026

### ⚡ install.sh pose hubctl-verify.service + timer (parcours public réparé)
- Constat labo public-zero (24/12/2026, VM Debian 12 neuve, install publique
  0.107.71) : `hubctl app install` échouait d'office à l'étape moteur
  `host_steps` — `unit:hubctl-verify.service absente` — et la consigne de repli
  « sudo ./install.sh » ne pouvait jamais la lever : l'installeur ne rendait ni
  ne posait cette unité (test hebdo de restaurabilité, chantier C4), alors que
  la détection scanne tous les gabarits `packaging/*.service`+`*.timer`.
- `install.sh` (phase 3c) : `install_host_service verify --no-start` +
  `install_host_service verify.timer` — la consigne auto-diagnostiquée du
  moteur redevient vraie.
- `scripts/lib/install-lib.sh` : `render_unit` substitue désormais
  `@VERIFY_ONCALENDAR@` (nouveau helper `verify_oncalendar`, miroir bash de
  `_verify_oncalendar` hubctl : clé `VERIFY_TIMER_ONELINER`, défaut
  `Sun *-*-* 03:30`). Sans lui, le garde-fou anti-unité-cassée refusait de
  poser le timer (placeholder non substitué) et l'installeur sortait en erreur.
- Validé rouge→vert dans le labo : état rouge (unités retirées) → relance
  `sudo ./install.sh` → unités posées et activées, exit 0, `.env` inchangé
  (réinstallation idempotente), Hub sain, app publique installée bout-en-bout.

## [0.107.71] - 24 décembre 2026

### ⚡ Pointeur hubctl_src 0.39.2 — badge README aligné
- Pointeur `hubctl_src` → 0.39.2 : badge de version du README hubctl aligné
  (dérive détectée par `hubctl release check` au pré-vol de publication
  publique) ; les prochains `hubctl release bump` synchronisent ce badge.
- Détails : CHANGELOG hubctl 0.39.2.

## [0.107.70] - 24 décembre 2026

### ⚡ Pointeur hubctl_src 0.39.1 — finitions atelier post-merge
- Pointeur `hubctl_src` → 0.39.1 : warning M2M du montage solo filtré aux
  contacts réels (les slugs fantômes n'y figurent plus) ; `--groupe` combiné à
  `--maj`/`--prod` avertit explicitement (« --groupe ignoré ») ; refus de slug
  ambigu désormais asserté sur le message ; docstrings de tests à jour ;
  README hubctl_cli documente `--groupe` et les règles de routage.
- Détails : CHANGELOG hubctl 0.39.1.

## [0.107.69] - 24 décembre 2026

### ⚡ Pointeur hubctl_src 0.39.0 — atelier : app seule par défaut, bulle opt-in
- Pointeur `hubctl_src` → 0.39.0 : `./hubctl atelier X` monte désormais **l'app seule**
  (l'ancien `--solo`, no-op daté) ; la bulle des contacts directs (déps + consommateurs)
  devient opt-in via `./hubctl atelier X --groupe` (comportement bulle inchangé, rc 0/1/2).
- Avertissement M2M non bloquant au montage solo (`_warn_solo_m2m`, lecture disque des
  `depends.yaml`) ; résolution par slug prod étendue aux deux chemins de création ;
  `--maj`/`--prod` restent dossier-exact ; docs skill parc `app-workshop-mover` à jour
  (commit `5070fde` sur la même branche, mergé dans ce flux).
- Détails : CHANGELOG hubctl 0.39.0 (6 commits, 2164 tests verts, revue de branche).

## [0.107.68] - 24 décembre 2026

### ⚡ Pointeur HUB_base 3.161.1 — fin des erreurs de reload au boot à froid
- Pointeur `HUB_base` → 3.161.1 : les reloads routing (dnsmasq, nginx) ne
  s'exécutent que sur conteneur running — sinon skip et succès (la config est
  chargée au démarrage du conteneur) : plus d'erreur persistée dans le bandeau
  à chaque boot à froid du Hub (depends_on `hub-frontend` → `hub-api` healthy ;
  suivi du 409 « reloads impossibles après 4 tentatives » du matin). Détail :
  `HUB_base/CHANGELOG.md` [3.161.1].

## [0.107.67] - 24 décembre 2026

### ⚡ Pointeur HUB_base 3.161.0 — catégorie admin « Sécurité » + reloads routing par condition
- Pointeur `HUB_base` → 3.161.0 : nouvelle carte admin « Sécurité » (pilules Firewall ·
  Connexions déléguant aux modules existants, route `#admin/security`), « Accès & routage »
  allégé à trois onglets (Applications · Services tiers · Ports — lecture seule) et
  publication routing en attente par condition sur l'état des conteneurs (deadline 60 s,
  erreur actionnable — remplace le budget fixe 4×5 s à l'origine des « reloads impossibles
  après 4 tentatives » observés au boot). Détail : `HUB_base/CHANGELOG.md` [3.161.0].

## [0.107.66] - 24 décembre 2026

### ⚡ Pointeur HUB_base 3.160.0 — vues admin « Connexions » et « Firewall »
- Pointeur `HUB_base` → 3.160.0 : cinq sous-onglets dans « Accès & routage » (Applications ·
  Services tiers · Ports · **Firewall** · **Connexions**), correction de présence (segments
  d'usage fermés sans preuve depuis 20 minutes, preuves OIDC), cinq routes admin en lecture
  seule (connections, network/counters, firewall/ports, firewall/rules, firewall/host) et
  deux panneaux admin (Firewall : règles iptables lues via le conteneur VPN, ufw, ports
  publiés, écoutes, débits ; Connexions : schéma live par canal et application, lecture
  Débits). Détail : `HUB_base/CHANGELOG.md` [3.160.0].

## [0.107.65] - 24 décembre 2026

### ⚡ Pointeur sous-module — hubctl 0.38.1
- `hubctl_src` 0.38.1 — release hygiene : le badge README suit `release bump` (contrôlé par `release check`), chiffre de tests de la 0.38.0 corrigé, fixture de routes anonymisée avant publication. Détails : CHANGELOG hubctl 0.38.1.

## [0.107.64] - 24 décembre 2026

### ⚡ Pointeur sous-module — badge HUBsocle
- `HUBsocle` 2.52.2 — le badge README du socle suit VERSION (sync/bump, contrôle `--check`) ; rattrapage du badge resté à 2.52.0 lors de la 2.52.1. Détails : CHANGELOG HUBsocle 2.52.2.
## [0.107.63] - 24 décembre 2026

### ⚡ Pointeur hubctl 0.38.0 — routes hôte pour les vues admin Connexions et Firewall
- Pointeur `hubctl_src` → 0.38.0 : `GET /interfaces` (compteurs et préfixes réseau de
  l'hôte, sans commande netlink) et `GET /host-state` (unités systemd du parc, état ufw,
  faits noyau) — lectures en lecture seule pour les vues admin « Connexions » et
  « Firewall » du Hub (livraison en cours côté HUB_base ; le Hub tolère les agents hôte
  plus anciens). Détail : `hubctl_src/CHANGELOG.md` [0.38.0].

## [0.107.62] - 24 décembre 2026

### ⚡ Pointeurs sous-modules — corrections avant publication publique
- `HUB_base` 3.159.1 — garde « démon trop ancien » du rebuild réellement effective (202 muet refusé et job annulé ; 502 limité aux refus de validation), valeurs par défaut du calque de personnalisation générées à l'image + `/branding/*` en 404 net avec cache 7 j, session résiliente du Hub bornée au contrat (7 essais de refresh, file de rejeu 2 min, 429 transitoire, déconnexion canonique au retry), pile de test Docker isolée des secrets de production, cause racine du test SSE instable, badge README synchronisé et contrôlé par sync_version.py. Détails : CHANGELOG HUB_base 3.159.1.
- `HUBsocle` 2.52.1 — contrat de session : un refus du lancement HUB ne déconnecte plus (403 → retour au Hub sans `action=logout`), expiration au chargement passée par le refresh token, renouvellement proactif pour les onglets sans refresh token, multi-onglets et timers corrigés, et suite versionnée du contrat (47 scénarios, `node --test`, job CI `frontend-session`). Détails : CHANGELOG HUBsocle 2.52.1.
- `HUBCSS` 0.6.1 — le calque client n'écrase plus le thème sombre (bloc clair sous `:root:not([data-theme="dark"])`), 26 tests (11 avant), `npm test` en CI avec contrôle du manifest, doc BRANDING.md/HOW2USE.md et note de montée de version pour les apps. Détails : CHANGELOG HUBCSS 0.6.1.
- `hubctl_src` 0.37.2 — `pg_service` sans `APP_SLUG` (convention du compose, deux écritures), secrets du compose résolu jamais journalisés (`config --no-interpolate --no-env-resolution`, stdout privé), dumps 0600 et dossiers 0700, `hubctl --version`. Détails : CHANGELOG hubctl 0.37.2.
- `HUBapp_TEMPLATE_base` 2.46.1 — **rattrapage du pointeur** (l'entrée 0.107.60 annonçait 2.46.0, le pointeur était resté à 2.45.0) : vérité du CHANGELOG, `sync-skills` élargi au cas `APPS/<app>`, test de pin socle dynamique, miroir des skills resynchronisé, catalogue `docs/HUB_MCP.md` complet 66/66, badge README synchronisé par bump_version.py, lockfile npm régénéré. Détails : CHANGELOG gabarit 2.46.1.
- **Documentation du parc alignée sur les composants et la publication** : guide hubctl (menu, synopsis, rebuild, rollback, release), cibles make (gabarit et Hub), runbook ops (reconstruire une app, gardes de version, publier sur le canal public), guide de développement (session résiliente, skills d'app depuis le socle), pages Présentation/Architecture/Installation, SECURITY.md liée aux dépôts publics, cheatsheet dev.
- Skills du méta resynchronisés depuis le socle : `resilient-session`, `hub-mcp-usage` (catalogue réel et profils everyday/support/full), `migrate-app-template`.
- `sync-app-skills.sh` et son test alignés sur les 17 skills du socle (`resilient-session` manquait — test rouge sur main) ; test oss-guard-workflow aligné sur le job CI actuel.
- Lib `scripts/lib/official-org.sh` : l'organisation GitHub officielle se dérive du checkout (contournement `POULIDOR_OFFICIAL_ORG`) — fork-remotes, migration-oss, install_runner_ci et check-import utilisables tels quels sur un clone public.
- `release check` contrôle le dépôt visé : `--root` explicite dans le pré-vol de `publish-public.sh` (les 7 dépôts au lieu de hubctl_src seul) et dans le hook pre-push version-guard.
- Guide public : slug de l'app pilote retiré, décompte d'applications véridique, cible `make test-front` du Hub documentée.

## [0.107.61] - 24 décembre 2026

### ⚡ Pointeur sous-module — echarts à la demande
- `HUB_base` 3.159.0 — retrait du tag echarts.min.js (333 Ko gzip) : loader conditionnel mémoïsé à l'ouverture d'Audit, gardes `typeof`, rendus après chargement ; invariant « aucun chargement hors Audit » testé.

## [0.107.60] - 24 décembre 2026

### ⚡ Pointeur sous-module — gabarit aligné sur socle 2.52.0
- `HUBapp_TEMPLATE_base` 2.46.0 — `APP_SOCLE_VERSION` → 2.52.0 (contrat session résiliente hérité par les apps) + bandeau « Reconnexion en cours… » optionnel dans le template + skills miroir resynchronisés.

## [0.107.59] - 24 décembre 2026

### ⚡ Pointeur sous-module — tranche 5
- `HUB_base` 3.158.0 — forme source d'index.html réduite au chrome (squelette 1 070 → 321 lignes, 30 fragments + 12 imbriqués) ; page assemblée servie octet-identique (preuves indépendantes).

## [0.107.58] - 24 décembre 2026

### ⚡ Pointeur sous-module + contrat session résiliente au socle
- `HUBsocle` 2.52.0 — contrat « session résiliente » implémenté dans `AuthContext` (échec réseau ≠ déconnexion : backoff, single-flight, état reconnecting, file de rejeu ; seuls 401/403 explicites déconnectent) + nouveau skill `resilient-session` (17ᵉ) + `migrate-app-template` à jour. Les apps héritent via la dépendance socle (adoption à la demande).
- `sync-app-skills.sh` : `resilient-session` ajouté à la liste ; copie parc resynchronisée (17 skills).

## [0.107.57] - 24 décembre 2026

### ⚡ Pointeur sous-module — sessions résilientes
- `HUB_base` 3.157.0 — un échec réseau du refresh ne déconnecte plus (backoff + file de rejeu, événements hub:reconnecting/reconnected) ; seuls les 401/403 explicites déconnectent. Contrat identique au socle (HUBsocle 2.52.0 à venir).

## [0.107.56] - 24 décembre 2026

### ⚡ Pointeur sous-module — logo client + AA §3.1
- `HUB_base` 3.156.0 — logo client dans la navbar (si `branding/logo.svg` déployé) + correction des 3 couples AA préexistants (7,35/7,35/5,59:1, tokens existants, ratios verrouillés).

## [0.107.55] - 24 décembre 2026

### ⚡ Pointeur sous-module — textes de marque
- `HUB_base` 3.155.0 — textes de marque via `branding/branding.json` (`name` navbar + `title` page) : copié par `scripts/build-branding.sh`, appliqué au boot par un fetch silencieux borné (textes d'origine sinon) ; e2e vérifié en prod de dev (navbar « HubDev » + titre, puis retour défaut).

## [0.107.54] - 24 décembre 2026

### ⚡ Pointeurs sous-modules — calque de branding client
- `HUB_base` 3.154.0 — calque de branding client (option A) : dossier `branding/` gitigné, `scripts/build-branding.sh` (tokens.client.css / favicon / logo avec replis défaut), `css/tokens.client.css` lié entre tokens et style ; e2e vérifié en prod de dev (écrasement bleu puis retour défaut, git resté propre).
- `HUBCSS` 0.6.0 — calque client généré : `branding.example.json` + `tools/build-client-tokens.mjs` (garde de famille `--hub-color-*` + valeurs = couleurs CSS uniquement) + `npm run build:client` + `docs/BRANDING.md`.

## [0.107.53] - 24 décembre 2026

### ⚡ Pointeurs sous-modules — T5 suite et fin
- `HUB_base` 3.153.0 — HUBCSS 0.5.0 vendorisé ; les 3 dernières variables (`vpn-purple`, `vpn-purple-bg`, `vpn-gray-light`) adoptent leurs tokens — plus aucune variable hors tokens sur les écrans VPN et Apps GitHub.
- `HUBCSS` 0.5.0 — tokens `purple`/`purple-soft`/`muted-light` (valeurs = littéraux Hub) + consommation strong par 6 composants (badges 1,55→5,19 etc.).

## [0.107.52] - 23 décembre 2026

### ⚡ Pointeur sous-module — vague B T5
- `HUB_base` 3.152.0 — T5 niveau B : les variables Hub adoptent les tokens HUBCSS 0.4.0 écran par écran (carte de migration : Applications → cockpit → mises à jour → VPN partiel → GitHub sauf violet), tokens strong vendorisés ; 2 non-adoptions sélectives après relecture indépendante (couples texte maintenus ≥ 4,5:1, verrous de test) ; prod redéployée (port 444).

## [0.107.51] - 23 décembre 2026

### ⚡ Pointeurs sous-modules — vague A T4/T5
- `HUB_base` 3.151.0 — tranches 2-3 du découpage `index.html` (20 modales + `admin.html` et ses 12 panneaux en fragments imbriqués) ; `build_index.py` : sous-commande `collapse` + preuve de cohérence partials ↔ page dans `check` à l'état assemblé ; épinglage sha256 du test rendu dynamique. Page servie identique, prod redéployée (port 444).
- `HUBCSS` 0.4.0 — tokens `success/warning/danger-strong` (AA ≥ 4,5:1 sur blanc et fonds soft, surcharges sombres) ; les 3 blocages WCAG du doc T5 levés.

## [0.107.50] - 23 décembre 2026

### ⚡ Pointeur de sous-module
- `hubctl_src` 0.37.1 — correction `pg_service` : sur un compose multi-postgres (app enveloppant un outil externe), le dump du point de restauration visait la base de l'outil au lieu de celle du service admin ; le service portant `container_name: ${APP_SLUG}-postgres` est désormais préféré.

## [0.107.49] - 23 décembre 2026

### ⚡ Pointeurs sous-modules — bouton « Rebuild » de la vue Mises à jour
- `hubctl_src` 0.37.0 — mode rebuild du moteur : flag `rebuild` sur `POST /jobs` (court-circuit déjà-à-jour sauté), repli socle courant si les images du pin sont absentes (`APP_SOCLE_VERSION` ré-épinglé, plan marqué « réaligné par rebuild »), CLI `hubctl app rebuild <slug>`. Rétro-compatibilité socle courant validée en atelier (3/3 apps épinglées 2.48.1 reconstruites sur 2.51.0, healthy).
- `HUB_base` 3.150.0 — route `POST /api/admin/updates/apps/{slug}/rebuild` (miroir update, 502 verbalisé si démon ancien) + bouton **Rebuild** sur les lignes « rebuild requis » (même flux plan/appro bation/SSE/rollback). Requiert hubctl ≥ 0.37.0.

## [0.107.48] - 23 décembre 2026

### ⚡ Pointeur de sous-module (vague 2, suite T2)
- Gabarit `HUBapp_TEMPLATE_base` 2.45.0 — cibles `sync-skills` / `sync-skills-check` depuis le socle (source de vérité des skills d'app), `migrate-app-template` aux sémantiques T2 dans le miroir.

## [0.107.47] - 23 décembre 2026

### ⚡ Skills T2 : la source des skills d'app devient le socle
- `sync-app-skills.sh` : source basculée gabarit → `HUBsocle/.opencode/skills` (`HUBSOCLE_SKILLS_DIR`, alias `HUBAPP_TEMPLATE_DIR` conservé) ; liste alignée sur les 16 skills du socle.
- Copie parc resynchronisée depuis le socle 2.51.0 (16 skills, `migrate-app-template` aux sémantiques T2 : MCP principal, pas de flotte).
- Le pointeur HUBsocle 2.51.0 est porté dans cette release.

## [0.107.46] - 23 décembre 2026

### ⚡ Pointeur de sous-module
- `HUBCSS` 0.3.11 — dépendances de l'exemple de démo installées en CI ; la gate `demo:build` tourne à nouveau sur le runner (exit 127 corrigé).

## [0.107.45] - 23 décembre 2026

### ⚡ Pointeur de sous-module
- `hubctl` — badge README 0.36.1 (réparation de la confusion de sessions ; le pointeur 965a862 n'avait pas porté ce commit de documentation).

## [0.107.44] - 23 décembre 2026

### ⚡ Pointeurs de sous-modules (vague 2, fin)
- `HUBsocle` 2.50.3 — badge README aligné.
- `HUBCSS` 0.3.10 — gate de démo conditionnelle dans la CI (l'exemple vit hors du dépôt ; le runner saute avec un message clair).

## [0.107.43] - 23 décembre 2026

### ⚡ Branchement des gardes de version (vague 2, suite T3)
- Hook pre-push : `hubctl release check` sur les pushs de release vers `main` (repli explicite si `hubctl` indisponible).
- CI du méta : le contrôle approximatif `head -40` cède la place à `hubctl release check --all` (informationnel, sorties visibles dans les logs).
- `publish-public.sh` : pré-vol refusant la publication si les versions du parc sont incohérentes.
- Test `publish-public` cas 6 réparé (rouge sur `main` avant le branchement).

## [0.107.42] - 23 décembre 2026

### ⚡ Pointeurs de sous-modules (vague 2, branchement des gardes)
- `HUB_base` 3.149.7, gabarit 2.44.6, `hubctl` 0.36.1 — job `version-sync` dans les CI des trois dépôts : cohérence VERSION/CHANGELOG/badge bloquante, ordre informationnel.

## [0.107.41] - 23 décembre 2026

### ⚡ Pointeur de sous-module (vague 2, chantier T3)
- `hubctl` 0.36.0 — nouvelle commande `hubctl release` (check, bump, pointer, archive) : gardes C1 à C11 par type de dépôt (7 types), écritures atomiques (temp + os.replace), contrôle d'ordre CHANGELOG informationnel par défaut et bloquant avec `--strict`, 90 tests TDD dédiés. Suite complète : 2 101 tests verts, CI hermétique verte.

## [0.107.40] - 23 décembre 2026

### ⚡ Pointeurs de sous-modules (vague 2 de l'audit)
- `HUB_base` 3.149.6 — vue Audit assemblée par fragments (sha256 vérifié), tokens HUBCSS vendorisés et 6 alias sans changement de rendu, test SSE VPN rendu indépendant de `wg`, `sync_version.py` insère en tête et entrées réordonnées, `copyToClipboard` dédoublonnée.
- Gabarit `HUBapp_TEMPLATE_base` 2.44.5 — workflow de tests partiel, règle `.env.bak*`, commandes `/hub-on` `/hub-off` corrigées, épingles `hub-mcp` 0.17.2 et `APP_SOCLE_VERSION` 2.50.2.
- `HUBCSS` 0.3.9 — artefact `tokens.css` seul, produit vers `dist/`.

### ⚡ Outil de publication des versions
- Complément de 0.107.39 : badges README/guide/profil resynchronisés sur 0.107.40 (0.107.39 n'avait pas exécuté `sync-parc-version.sh`).

## [0.107.39] - 23 décembre 2026

### ⚡ Pointeurs
- `hubctl_src` → **0.35.7** (`1aebca7`) : CI `main` hubctl rede verte
  (run 51247694874) — la suite de tests est hermétique à l'hôte :
  toolchain docker (`compose`/`buildx`) simulée à sa source (0.35.6),
  config git globale de test (`GIT_CONFIG_GLOBAL`, commits et
  `submodule update` déterministes) et sonde `systemctl is-active`
  simulée (0.35.7) ; badge gabarit resynchronisé (2.44.4, dérive
  préexistante).

## [0.107.38] - 23 décembre 2026

### ⚡ Sécurité et hygiène du méta-dépôt
- `.gitignore` : `/data/` et `/APPS_archives/` ignorés, règles dupliquées retirées.
- Skill `agent-isolation-git` : contrôle local de la garde OSS avant push.

### ⚡ Consignes des agents
- `/hub-on` et `/hub-off` écrivent la bonne clé (`mcp.servers.hub.disabled`) ; commande inexistante corrigée dans `docs/ops/mise-a-jour.md` et `scripts/migration-oss.sh`.
- Index des documents suivis : `docs/README.md`, relié depuis le README.
- Skills `migrate-app-template` (979 → 149 lignes, plus aucun chemin cassé) et `create-hub-app` corrigés ; description de `migrate-app-to-socle` sans recouvrement.
- `hub-ecosystem` réécrit (134 lignes vérifiées) ; copie parc des 7 skills d'app depuis le gabarit ; `scripts/sync-app-skills.sh` avec tests et contrôle de dérive.

### ⚡ Pointeurs de sous-modules
- `HUB_base` 3.149.4 — workflow de tests à chaque push.
- `hubctl` 0.35.5 — `mcp` épinglé sous 2.0, purge des espaces `debug-*`, CI, retrait d'`animations/`.
- `hub-mcp` 0.17.2 — `httpx` déclaré.
- Gabarit `HUBapp_TEMPLATE_base` 2.44.4 — workflow de tests partiel (60 tests sans le socle), règle `.env.bak*`.

## [0.107.37] - 22 décembre 2026

### ⚡ Pointeur HUB_base 3.149.3 — chip Socle : lecture .env en repli sans host_path
- Sous-module `HUB_base` : 2356037 → 5831766 (3.149.2 → 3.149.3) — fix page santé : le chip « Socle » d'une app n'exige plus `host_path` en base (les fiches jamais passées par une mise à jour moteur ni par le scan d'adoption restaient sur « Socle ? » alors que leur `.env` déclare `APP_SOCLE_VERSION`). Repli en lecture seule sur le scan `APPS/` par `APP_SLUG` avec garde anti-dossier-étranger (un `.env` déclarant une autre app est rejeté) ; `host_path` garde la priorité, exclusions système/atelier/distante/non gérée inchangées, aucune écriture DB dans la route santé. 3 nouveaux tests + ancien contrat réécrit (TDD rouge→vert), suite HUB_base 2914 passed. Détails : CHANGELOG HUB_base [3.149.3].

---

## [0.107.36] - 22 décembre 2026

### ⚡ Pointeur HUB_base 3.149.2 — miroir des jobs : réconciliation des attentes disparues du moteur
- Sous-module `HUB_base` : e88c915 → 2356037 (3.149.1 → 3.149.2) — fix miroir des jobs de mise à jour : le moteur expire les attentes à 24 h (`awaiting_approval` / `blocked_host_step` / `interrupted`) et leur journal peut ensuite disparaître du disque (sujet supprimé, purge) ; la ligne du miroir restait alors `awaiting_approval` pour toujours et la file « Plans en attente d'approbation » du centre Admin › Mises à jour devenait **invidable** (l'approbation renvoie 404 « job inconnu », toast « Erreur serveur » générique). `sync_once` conclut désormais toute ligne d'attente absente du listing moteur au-delà de 26 h : `cancelled` « expiré », `refused=False`, verdict `expired` lisible, audit + notification une fois, event temps réel — la file se vide automatiquement au premier tour de miroir après déploiement. Jamais pour un job récent (< seuil) ni un état actif (`recover_jobs` moteur). 5 nouveaux tests (TDD rouge→vert), suite HUB_base 2911 passed. Détails : CHANGELOG HUB_base [3.149.2].

---

## [0.107.35] - 22 décembre 2026

### ⚡ Pointeur HUB_base 3.149.1 — claim admin : apps désactivées exclues du fallback viewer
- Sous-module `HUB_base` : ae9c81a → e88c915 (3.149.0 → 3.149.1) — fix auth : le fallback « viewer » du claim admin JWT n'injecte plus les apps `is_active=false` dans le claim `apps` (alignement sur le filtrage AN-2 du claim des service accounts ; le `/launch` les refuse de toute façon en 403 « Application désactivée »). Token admin allégé, aucune migration, effet au prochain refresh de token. Détails : CHANGELOG HUB_base [3.149.1].
- Rattrapage du bump méta manquant : le pointeur 3.149.1 avait été poussé sur HUB_base sans commit méta, laissant le gitlink divergent — les prechecks du moteur de mise à jour refusaient tout update du Hub (`meta.gitlink_clean`, `hub_base.pointer`, branches mergées restantes → « mise à jour en échec · 3 s » au centre Admin › Mises à jour). Cette release réaligne le méta sur le checkout et débloque le cycle d'update du Hub.

---

## [0.107.34] - 22 décembre 2026

### ⚡ Pointeur HUB_base 3.149.0 — masquer le bruit du cycle auth des logs d'erreurs
- Sous-module `HUB_base` : 97875b1 → ae9c81a (3.148.1 → 3.149.0) — feature « bruit du cycle auth » : les 401 bénins d'expiration/refresh reçoivent `error_type="auth_cycle"` et sont masqués par défaut de la page « Logs d'erreurs HTTP » (bandeau compteur + toggle persistant, plus d'event SSE `audit_updated` pour le bruit), paramètre `exclude_noise` + `noise_count` sur les 4 endpoints d'audit, exclusion du 404 exact `/api/version`. Rien de masqué côté sécurité (tokens révoqués, échecs M2M, réutilisation de refresh post-grâce restent tracés) ; 2905 tests verts, vérification intégrée sur instances jetables. Détails : CHANGELOG HUB_base [3.149.0].
- Rattrapage badge README `HUB` : 3.148.0 → 3.149.0 (dérivé oublié de la release 0.107.33, détecté et corrigé via `sync-parc-version.sh` au moment du bump).

---

## [0.107.33] - 21 décembre 2026

### ⚡ Pointeur HUB_base 3.148.1 — fix vue admin VPN figée (poll 10 s au cycle de vie de la vue)
- Sous-module `HUB_base` : 97764e5 → 97875b1 (3.148.0 → 3.148.1) — dans Administration › VPN, le statut de connexion des peers ne se mettait pas à jour en direct (F5 obligatoire) : une connexion peer (handshake WireGuard) n'est pas une mutation donc aucun event `vpn_changed` SSE, et le poll 10 s n'était démarré que par init serveur/toggle ON pendant la session. Fix : `loadAdminHubTool('vpn')` démarre le poll à l'ouverture, `leaveAdminHubView()` l'arrête à la sortie (pattern cockpit). Détails : CHANGELOG HUB_base [3.148.1].

---

## [0.107.32] - 21 décembre 2026

### ⚡ Pointeur HUB_base 3.148.0 — vue « Dépendances inter-apps » en 70/30
- Sous-module `HUB_base` : 4be52bb → 97764e5 (3.147.0 → 3.148.0) — la vue Administration › Dépendances inter-apps passe en 70/30 : graphe élargi à 70 % de la largeur (les couloirs du graphe SVG s'étalent sur la largeur réelle, pills à taille constante au lieu d'un zoom viewBox), tableau compact à 30 % avec police 0,8rem, cellules resserrées et `table-layout: fixed` (colonne Note protégée de l'écrasement par l'auto-layout). Empilement < 1200 px inchangé. Détails techniques : CHANGELOG HUB_base [3.148.0].

---

## [0.107.31] - 21 décembre 2026

### ⚡ Règle « ressources IA communes » + registre de documentation
- Nouveau `docs/IA_RESSOURCES.md` : la règle parc (aucune IA embarquée hors
  services partagés — appel M2M avec découverte Hub + `depends.yaml`), le
  registre des ressources IA (service documentaire partagé `doc-ia` en
  Qwen2.5-VL vision `IS_SHARED=true` ; LLM généraliste `qwen3:8b` de la
  console IA, moteur interne assumé ; dictée faster-whisper ; OCR navigateur),
  le nommage officiel (citer Qwen2.5-VL, pas le tag Ollama `docia-llm`) et
  l'option « moteur Ollama unique piloté par la console IA » documentée comme
  non retenue à ce jour (statu quo assumé, deux moteurs : vision vs généraliste).
- `AGENTS.md` : section « Ressources IA communes (règle parc) » pointant vers
  le registre — à charger avant toute nouvelle intégration IA.
- Apps internes désignées par rôle uniquement (pare-feu oss-guard).
## [0.107.30] - 21 décembre 2026

### ⚡ Pointeur HUB_base 3.147.0 — pagination 15/page de la liste des applications
- `HUB_base` épinglé **4be52bb** (3.147.0) : Admin › Gestion des Applications —
  pagination client de la liste compacte (colonne gauche du split 30/70),
  15 applications/page, pager compact « ‹ Précédent | Page X/Y | Suivant › »,
  compteur « affichage X–Y ». Page préservée/clampée lors des re-rendus
  (SSE), retour page 1 sur filtre/recherche, pager masqué si ≤ 15 résultats.
  Aucun changement d'API. ~15 lignes DOM au lieu de N.

## [0.107.29] - 21 décembre 2026

### ⚡ Pointeur HUB_base 3.146.2 — empty state apps épinglé en haut de colonne
- `HUB_base` épinglé **151727d** (3.146.2) : Admin › Gestion des Applications —
  l'indicateur « Sélectionnez une application » (empty state du split 30/70)
  est épinglé en haut de la colonne fiche au lieu d'être centré verticalement
  dans une cellule étirée à la hauteur de la liste (grand vide au-dessus).
  Carte compacte hauteur contenu (suppression de `height: 100%`,
  `min-height: 420px`, `justify-content: center`). Aucun changement JS/DOM,
  aucun listener. Cache-busting `?v=3.146.2` sur les assets de `index.html`.

## [0.107.28] - 21 décembre 2026

### ⚡ Pointeur HUBsocle 2.50.2 — fix packaging `__version.py` (drift 2.50.0)
- `HUBsocle` épinglé **f28615a** (2.50.2) : l'image `poulidor/socle-api:2.50.1`
  embarquait le paquet incrusté `hub_socle.__version__ = 2.50.0` (bump VERSION
  sans `sync_version.py` à la release 2.50.1) — le `/api/health` des apps
  pinnées 2.50.1 rapportait un faux `socle_version` (piège REFERENCE-APP-FINE
  §8, déjà payé 2.30.2 → 2.30.4). La 2.50.2 = même contenu + version incrustée
  correcte (code fix M2M 2xx inclus). Badges et versions affichées
  resynchronisés sur 0.107.28.

## [0.107.27] - 20 décembre 2026

### ⚡ Pointeur HUB_base 3.146.1 — fix 500 au ré-enregistrement rotatif des apps
- `register_app` : `ServiceAccount.applications` (relation `lazy='raise'`) lue sans eager-load lors de la rotation M2M quand le SA choisi n'est pas celui du jeton → `InvalidRequestError` → 500 sur `POST /api/apps/register`, app en mode dégradé (incident du 20/12/2026 après bump de version d'une app). Fix : `selectinload` chaîné couvrant tous les SA de la collection.
- Tests Hub : exécution parallèle par défaut (`pytest-xdist -n auto`) — 2849 tests en 2min56 contre 20+ min séquentiel ; 2 tests de reproduction du 500 ajoutés.

---
## [0.107.26] - 20 décembre 2026

### ⚡ Pointeur HUB_base 3.146.0 — indicateur empty state apps
- Pointeur **HUB_base 3.146.0** : la colonne fiche du split 30/70 affiche
  « Sélectionnez une application » quand aucune fiche n'est ouverte
  (plus de zone blanche sur la vue admin Applications).

## [0.107.25] - 20 décembre 2026

### ⚡ Pointeur HUB_base 3.145.3 — fix crash menu admin
- Pointeur **HUB_base 3.145.3** : correctif du crash « page unresponsive »
  sur #admin/apps — MutationObserver auto-réactif du split remplacé par des
  appels explicites de synchronisation.

## [0.107.24] - 20 décembre 2026

### ⚡ Pointeur HUB_base 3.145.2 — purge CSS mini-monitor
- Pointeur **HUB_base 3.145.2** : retrait des règles CSS mortes
  (`.mini-monitor`/`.mini*`, `#appDetailUptimeNote`), remplacées par les
  chips d'en-tête compact depuis 3.145.1.

## [0.107.23] - 20 décembre 2026

### ⚡ Skill agent-isolation-git : garde anti-merge vide (étape 4)
- Le merge `origin/<branche>` est refusé si le tip local de la branche
  n'y est pas (commit non pushé = merge vide sans contenu) — suite des
  incidents HUB_base 3.144.0/3.145.0. Piège + red flag documentés.

## [0.107.22] - 20 décembre 2026

### ⚡ Pointeur HUB_base 3.145.1 — contenu effectif du split 30/70
- Pointeur **HUB_base 3.145.1** : le contenu annoncé en 3.145.0 (branche non
  repoussée avant merge) est récupéré et servi — split 30/70, fiche enrichie,
  journaux réparés, config cartée.

## [0.107.21] - 20 décembre 2026

### ⚡ Pointeur HUB_base 3.145.0 — Applications en split 30/70 + fiche enrichie
- Pointeur **HUB_base 3.145.0** : vue Applications en maître-détail 30/70,
  fiche enrichie (état conteneur réel, image/ports, dépendances, sauvegarde,
  OIDC, atelier, dernier déploiement), journaux réparés (contrat lines en
  liste), Configuration en sections cartées + Enregistrer sticky.

## [0.107.20] - 20 décembre 2026

### ⚡ Pointeur HUB_base 3.144.1 — pagination effective du tableau dépendances
- Pointeur **HUB_base 3.144.1** : le contenu pagination annoncé en 3.144.0
  (commit non repoussé avant merge) est récupéré et servi — 10 lignes/page,
  fenêtre ‹ 1 … 4 5 6 … N ›, reset page 1 sur filtre.

## [0.107.19] - 20 décembre 2026

### ⚡ Pointeur HUB_base 3.144.0 — pagination du tableau des dépendances
- Pointeur **HUB_base 3.144.0** : pagination du tableau du panneau droit de
  la vue Dépendances (10 lignes/page, fenêtre ‹ 1 … 4 5 6 … N ›, retour
  page 1 sur changement de filtre, pager masqué sur page unique).

## [0.107.17] - 20 décembre 2026

### ⚡ Pointeur HUBsocle 2.50.1 — M2M 2xx (201 Created = succès)

- Pointeur HUBsocle 2.50.0 → **2.50.1** : `call_discovered_service` /
  `call_hub_endpoint` acceptent tout 2xx — un `201 Created` (écritures via
  outils d'agent du parc) était traité en erreur et renvoyé `None` à
  l'appelant. +5 tests (suite socle 535 passed).
- Contexte : campagne de validation d'une console IA du parc — découverte
  sur la chaîne outils d'apps (pilotage inter-apps) : les écritures
  réussissaient côté cible mais remontaient en échec à l'agent.

## [0.107.18] - 20 décembre 2026

### ⚡ Pointeur HUB_base 3.143.0 — vue dépendances 2 colonnes + graphe « schéma d'archi »
- Pointeur **HUB_base 3.143.0** : vue Dépendances en 2 colonnes (graphe
  compact 38% à gauche, recherche + badges + tableau 62% à droite, repli
  < 1200px) et graphe restylé « schéma d'archi » (couloirs bandés, pills,
  arêtes orthogonales à coins arrondis) — zéro animation, harnais étendu.

## [0.107.16] - 19 décembre 2026

### ⚡ Pointeur template 2.44.3 + doc TTL token 15 min
- Pointeur **HUBapp_TEMPLATE_base 2.44.3** — nouvelle doc `docs/HUB_RECOGNITION.md`
  (mécanismes de reconnaissance Hub : `hub-app.yaml`, `depends.yaml`, register,
  VERSION/update) + entrée README.
- Merge `feat/c2-docs-15min` : TTL de l'access token porté à 15 min dans
  `docs/guide-developpement-template.md` (chantier tokens courts C2).

## [0.107.15] - 19 décembre 2026

### ⚡ Pointeur HUB_base 3.142.0 — écart de socle (vue santé) + action make build

- **HUB_base 3.142.0** (8 commits dont merge, branche
  `feat/socle-indicator-build-action`) : chip socle dans le footer des
  vignettes santé (« Socle 2.48.1 → 2.50.0 » ambré si l'app est en retard
  sur le socle du serveur — référence `/code/hubsocle/VERSION` via le
  montage ro, version app lue dans `APP_SOCLE_VERSION` du `.env`, caches
  TTL) ; opération `build` async dans le dispatch atelier (make build sans
  `up -d`, SSE `workshop_op_changed`, `POST /api/apps/{slug}/build`, 409)
  — l'action qui aligne une app sur le socle serveur ; module
  `socle-model.js` + tests mjs ; échappement `escapeAttr` + regex semver
  resserré (review).
- Tests : 2836 pass backend, 22/22 front. Cycle Docker complet et contrôle
  visuel différés au déploiement post-merge (Hub de prod sur la station).

## [0.107.14] - 19 décembre 2026

### 📝 Pointeur HUBapp_TEMPLATE_base 2.44.2 — correction d'audit-trail CHANGELOG

- **HUBapp_TEMPLATE_base 2.44.2** (branche `fix/changelog-audit-trail`,
  commit de suivi à la review) : l'entrée [2.44.1] attribuait « 36 → 16
  alertes par la seule régénération » du lock — inexact, la resynchronisation
  ne modifie aucune version vulnérable (métadonnées racine + entrée socle) ;
  les 30 alertes Dependabot ont été soldées par `vite ^6.4.6` + `npm audit
  fix`. Entrée corrigée in situ, conseil de propagation affiné (`npm update`
  / `npm audit fix` plutôt que `npm install` nu pour les apps existantes).
- Vérifié : API GitHub Dependabot `state=open` = 0 alerte (0 dismissed).

## [0.107.13] - 19 décembre 2026

### 🔒 Pointeur HUBapp_TEMPLATE_base 2.44.1 — fix 36 vulnérabilités Dependabot (npm)

- **HUBapp_TEMPLATE_base 2.44.1** (5 commits dont merge, branche
  `feat/fix-dependabot-security`) : `frontend/package-lock.json` régénéré
  (stale depuis template 2.35.2), `vite` ^5.0.0 → ^6.4.6 (CVE-2026-140097,
  critical — aucun fix en 5.x, entraîne `esbuild` 0.25.12), `seroval` 1.6.12
  (critical 9.8, seule vulnérabilité runtime, via `@tanstack/router-core`),
  transitives bumped par `npm audit fix` sans override ni exception
  (`cross-spawn` 7.1.2, `postcss`, `nanoid`, `browserslist`, `source-map-js`,
  `zod`, `minimatch` 11.x, `semver`, `@babel/core`,
  `baseline-browser-mapping`). Vérifié : `npm audit` 0 vulnérabilité (prod
  et dev), build vite 6, eslint, smoke import, `docker build`
  Dockerfile.frontend (node:20-alpine).
- Propagation : les nouvelles apps naissent avec le lock corrigé
  (`create_app.sh`) ; les apps existantes régénèrent leur lock au prochain
  `npm install` + migration template (`migrate-app-template`) — à lancer
  ensuite.

## [0.107.12] - 19 décembre 2026

### ⚡ Pointeurs HUBsocle 2.50.0 + HUBapp_TEMPLATE_base 2.44.0 — temps réel interne des apps fines

- **HUBsocle 2.50.0** (7 commits dont merge, branche `feat/temps-reel-socle`) :
  couche temps réel interne des apps fines — `emit_event` + endpoint SSE
  interne `/api/events/stream` (Python ET Rust, mêmes format et auth),
  hook front `useLiveEvents` (événement → invalidation TanStack, recovery
  token-aware), nginx `/api/events/` SSE-safe (image web), 530 pytest +
  rust-check vert + nginx -t. Plan : `docs/superpowers/plans/`.
- **HUBapp_TEMPLATE_base 2.44.0** (5 commits dont merge, branche
  `feat/temps-reel-template`) : nginx `/api/events/` (HTTP+HTTPS, proxy_pass
  sans URI), skill nouveau `realtime-live-events` (copié dans chaque nouvelle
  app), convention ancrée dans `frontend-crud-page`, `verify-feature` (Step F
  realtime + DoD 6), `docs/DATA_FETCHING.md`, instructions frontend/backend,
  `HUB_MESSAGES.md` (cross-ref flux Hub ≠ flux interne).
- **Skills méta** : `migrate-app-template` F.1 (15 skills réels, nouveau skill
  en « skills critiques »), `create-hub-app` Phase E (check convention temps
  réel).
- Le temps réel est désormais end-to-end Hub (HUB_base 3.141.0, cf. 0.107.11)
  ↔ socle ↔ apps générées : toute donnée qui change côté serveur = 1
  `emit_event` + 1 mapping `useLiveEvents` + 1 test.

## [0.107.11] - 19 décembre 2026

### ⚡ Pointeur HUB_base 3.141.0 — temps réel complet (SSE étendu + bus HubEvents)

- **HUB_base 3.141.0** (10 commits dont merge, branche
  `feat/temps-reel-hub`) : contrat SSE complété — 9 nouveaux événements
  (jobs d'update avec verdicts instantanés, workshop, routage, fraîcheur
  des dépendances, groupes, scan manifest, VPN, progression des snapshots,
  audit), dispatch front via le bus pub/sub HubEvents (dormant jusqu'ici),
  polls remplacés par des abonnements à fallback conditionné (routage 5 s,
  workshop 2 s×20 min, scan 2 s, snapshots 2 s ; jobs 5 s → secours 15 s),
  consommation de `m2m_heal`, garde socket-proxy immunisé aux commentaires
  du compose. Suites : 21 harnais front verts, **2820 tests hub verts**.

---

## [0.107.10] - 19 décembre 2026

### ⚡ Pointeurs HUB_base 3.140.0 + HUBsocle 2.49.0 — vue dépendances utile

- **HUB_base 3.140.0** (branche `feat/deps-fraicheur-recherche`) : vue
  Dépendances inter-apps refondue — recherche à badges « Trouvé dans »
  (exclusion par champ, invariant multi-champs, compteur), fraîcheur
  honnête 4 états partout (Jamais signalé = neutre, distinct du Périmé),
  parse UTC des timestamps naïfs, refetch à l'ouverture de l'onglet.
- **HUBsocle 2.49.0** (branche `feat/auto-report-sync`) : auto-report de
  fraîcheur — tout appel M2M réussi vers une dépendance déclarée met à
  jour `last_sync_at` (3 chemins : synchrone, outbox livré, transfert de
  fichiers ; throttle 30 min, fire-and-forget, garde atelier `-ws`) ;
  `report_sync` force le token M2M (le piggyback utilisateur provoquait
  des 403 silencieux). 523 tests verts.

---

## [0.107.9] - 18 décembre 2026

### ⚡ Pointeur HUB_base 3.139.0 — fiche app en onglets + fiabilisation temps réel

- **HUB_base 3.139.0** (7 commits dont merge, branche
  `fix/fiche-app-onglets-temps-reel`) : fiche app réorganisée en onglets
  Aperçu / Configuration / Journaux (aucune réécriture automatique de la
  zone éditable ; cockpit suspendu sur Configuration, logs en lazy),
  modale de suivi de job sans réécriture DOM quand cachée, carte « Plan
  en attente » retirée dès la décision + centre rechargé au verdict de
  tout job (pont `withCenterFinishBridge`), ré-attachement du suivi à
  tout job actif (`pickReattachCandidate`), badge offline des groupes
  recalculé même sans carte individuelle. 3 nouveaux harnais front +
  suite 18 fichiers verte ; smoke navigateur 14/14.

---


## [0.107.8] - 18 décembre 2026

### ⚡ Pointeur HUB_base 3.138.0 — plans d'approbation visibles et ré-ouvrables

- **HUB_base 3.138.0** (11 commits, `feat/plan-approbation-updates`) :
  notification d'attente d'approbation à tous les admins (UserMessage + SSE,
  drapeau dédié `approval_notified`, migration 080), carte « Plan en
  attente d'approbation » + historique des refusés dans le centre de mises
  à jour, modale de plan ré-ouvrable par tout admin (Fermer, 409 →
  fermeture + refresh), marquage `refused`/`awaiting_since` dérivé du
  miroir (contrat hubctl : marqueur d'expiration « expiré après 24 h »),
  suivi silencieux ré-attaché au chargement (cap 2 h levé pendant
  l'attente, fenêtre ré-armée à la reprise d'exécution).

---

## [0.107.7] - 18 décembre 2026

### 🔗 Pointeur HUBsocle 2.48.3

- **HUBsocle 2.48.3** : bumps crypto Rust — zip 9.10.0 (3 CVE dont une critical),
  jsonwebtoken 10.4.0 (bypass d'autorisation potentiel), rsa 0.10 (Marvin attack).
  12 alertes dependabot traitées ; `make rust-check` vert (adaptations API
  `file_names()`, FromRow manuels, tests rand 0.10). Pointeur :
  e265f799663e6ed52d890a8d7df1cb96b0fd555f.

## [0.107.6] - 18 décembre 2026

### 🔗 Pointeur HUBsocle 2.48.2

- **HUBsocle 2.48.2** : `useApiMutation` envoie un `FormData` tel quel (multipart,
  boundary généré par le navigateur) au lieu de le sérialiser en JSON — les uploads
  de fichiers via le hook socle renvoyaient 422 « field required » sur les endpoints
  FastAPI en `File(...)`. Dérivés 2.48.2 synchronisés (package.json front, badges
  README). Pointeur : d3b56c93ba69645258545c140b0166d6a600a387.

## [0.107.5] - 19 décembre 2026

### 🔗 Pointeurs vague hygiène (C1/C2/C3/C4-bis soldés)

- **hub-mcp 0.17.1** : hygiène source (VIA_HEADER figé, signature `headers`
  explicite, pin `mcp>=1,<2`) — release publique avec wheels.
- **HUB_base 3.137.2** : checksum `pg_dump` dans le manifest snapshot
  (consommé par `hubctl vault verify` 0.35.4), fragment `#` du callback SSO
  corrigé (auth-navigation + openApp), CHANGELOG dédoublonné.
- **HUBapp_TEMPLATE_base 2.43.1** : hygiène en-têtes wrapper/plugin + pin
  `HUB_MCP_VERSION=0.17.1` + CHANGELOG 2.43.1 (paquet).
- **hubctl 0.35.4** : `vault verify` lit et vérifie `checksums.pg_dump` du
  manifest (mismatch → fail, absent → skipped).
- Scripts flotte : re-login sur expiration (locaux, gitignés).

---
## [0.107.3] - 18 décembre 2026

### 🔗 Pointeur hubctl 0.35.2 (PRA — credentials admin)

- **hubctl 0.35.2** : `pra-restore` lit le mot de passe admin dans le `.env`
  restauré du kit et l'affiche à l'opérateur (plus de prompt) ; override
  `ADMIN_PASSWORD` conservé pour le scripting ; PRA-README du kit à jour.

---
## [0.107.2] - 18 décembre 2026

### 📝 Docs guide (paquet hub-mcp)

- guide-developpement-template.md (méta) : section MCP alignée sur la
  consommation paquet (mcp-hub.sh v2, HUB_MCP_VERSION).

---
## [0.107.1] - 18 décembre 2026

### 🔗 Pointeur template 2.43.0 (hub-mcp consommé comme paquet)

- **HUBapp_TEMPLATE_base 2.43.0** : `mcp-hub.sh` v2 (venv partagé parc, cache
  local, `HUB_MCP_VERSION` épinglée, offline après premier download),
  retrait des copies `hub_mcp/` (fin du re-stamp MIT), `hub-mcp-check`,
  bascule `opencode.json`.

---
## [0.107.0] - 18 décembre 2026

### 🧰 Script interim de resync hub-mcp des apps (chantier 3)

- **`scripts/parc-sync-hub-tooling-apps`** : resync des copies `hub_mcp/` des
  apps sur la version publiée de hub-mcp (durcissement profiles) via la cible
  `make sync-hub-tooling` de chaque app. Détection : `APPS/*/` avec `hub_mcp/`
  + cible sync au Makefile (trash/, archives et apps à wrapper legacy sans
  cible sync exclus d'office). Par app : worktree parc-isolate
  (`feat/sync-hub-tooling-<slug>`) → sync avec `HUB_MCP_SRC` explicite (source
  publiée garantie depuis la profondeur du worktree, partie plugin en no-op
  self-first) → bump patch + ligne CHANGELOG → commit (allowlist de chemins) →
  merge sous lock local de l'app → push → cleanup. Flags `--dry-run`
  (listing + plan, zéro écriture), `--only <slug>`, `--skip <slug>` ; l'échec
  d'une app est listé au récap sans bloquer les autres.
- **skill `migrate-app-template`** : section MCP (F.3) réécrite vers la
  consommation en **paquet** — retrait de la copie `hub_mcp/` + `HUB_MCP_VERSION`
  épinglée dans `.env.example`, pas de re-sync de copies template ; la cible
  `sync-hub-tooling` est documentée comme interim (cf. cible `hub-mcp-check`
  du template 2.43.0).

---
## [0.106.2] - 17 décembre 2026

### 🔗 Pointeur HUB_base (docs BACKUP.md)

- HUB_base : corrections du tableau de verdicts du test de restaurabilité
  (ligne `skipped`, exemple de sortie `vault status`, lecture du marker
  avant bare-metal) — commit 0f33167.

---
## [0.106.1] - 17 décembre 2026

### 🔗 Pointeurs post-run réel (fix image 17-alpine + docs)

- **hubctl 0.35.1** : image du conteneur de vérification **postgres:17-alpine**
  (le pgdump produit par hub-api est en format 1.16 — client 17 ; un
  pg_restore 16 ne sait pas le lire). Premier run réel : **FAIL puis
  remédiation → PASS** (2 régressions réelles détectées et corrigées :
  snapshot_cron vide, dérive de format).
- **HUB_base 3.137.1** : docs du test de restaurabilité (+ fixups).

---
## [0.106.0] - 17 décembre 2026

### 🔐 Pointeurs HUB_base 3.137.1 + hubctl 0.35.0 (test de restaurabilité)

- **hubctl 0.35.0** : `hubctl vault verify` — test automatisé de
  restaurabilité (déchiffrement snapshot + coffre, restore full + replay
  data-only dans un PostgreSQL éphémère, jamais hub-db) + timer systemd
  hebdo `hubctl-verify.timer` (dimanche 03:30, OnCalendar modifiable) ;
  verdict `pass|fail|error|skipped` visible dans `hubctl vault status`.
- **HUB_base 3.137.1** : docs du test de restaurabilité (BACKUP.md,
  GUIDE_ADMIN).

---
## [0.105.1] - 17 décembre 2026

### 🔗 Pointeur HUB_base (docs changelog)

- HUB_base : dédoublonnage des séparateurs `---` du CHANGELOG autour de
  l'entrée 3.137.0 (docs only, commit 43a025b).

---
## [0.105.0] - 17 décembre 2026

### 🔐 Chantier tokens courts : pointeurs 3.137.0 / 0.34.3 / 2.42.1

- **HUB_base 3.137.0** : access token parc **480 → 15 minutes** (fenêtre de
  révocation ≤ 15 min ; M2M 60 min, OIDC 15 min et cookie session 8 h
  intouchés) ; flux pendingCallback avec mint **dédié** access+refresh (le
  refresh de session du dashboard n'est jamais transmis à une app) ;
  invariant M2M > user×60 verrouillé par test.
- **hubctl 0.34.3** : pra-restore résistant à l'expiration (re-login
  transparent, retry unique, jamais d'écrasement d'un PRA en cours) ;
  template `hubctl init` aligné sur 15 min ; fallback `expires_at` absent
  durci (0.0 = re-login).
- **HUBapp_TEMPLATE_base 2.42.1** : docs TTL 15 min (guide + skill
  hub-notifications canonique ; les copies apps hériteront à leur vague).
- Scripts flotte (locaux, gitignés) : re-login sur expiration/401 appliqué
  in-situ (miroir pra_restore).
- **Bascule effectuée en production locale** : `.env` à 15 + restart,
  vérifié live (login 900 s, rotation, nouvelle paire).

---
## [0.104.2] - 17 décembre 2026

### 🔗 Pointeur HUB_base 3.136.1 + doc limite marquage

- **HUB_base 3.136.1** : entrée `mcp_request` produite même quand le handler
  lève une exception (status 500, exception re-levée) — plus de crash
  hub-mcp sans trace d'origine.
- Doc `docs/hub-mcp-profils.md` : section « Limites du marquage en mode app »
  (`register`/`discover_services` non marqués aujourd'hui ; fix de fond
  ContextVar socle en C1-bis ; standalone 100 % marqué).

---
## [0.104.1] - 17 décembre 2026

### 🔗 Pointeur template 2.42.0

- **HUBapp_TEMPLATE_base 2.42.0** : sync hub-mcp 0.17.0 (3 profils, 3 outils
  full-only, marqueur `X-Hub-Via`), re-stamp MIT des copies `hub_mcp/*.py`,
  `sync-hub-tooling-check` tolérant aux en-têtes et strict sur le code,
  plugin template durci (`hub_atelier_close_all`, `hub_raw_call` → ask).

---
## [0.104.0] - 17 décembre 2026

### 🔒 Durcissement hub-mcp + traçabilité d'origine (chantier 1 sécurité)

- Pointeurs sous-modules : **hub-mcp 0.17.0** (main) et **HUB_base 3.136.0** (main).
- hub-mcp 0.17.0 (BREAKING) : `hub_raw_call`, `hub_backup_restore` et
  `hub_atelier_close_all` deviennent **full-only** — le profil support perd ces 3
  outils (support 49→46, everyday 21, full 66) ; bascule via `--profile full` ou
  `HUB_MCP_PROFILE=full`. Marqueur `X-Hub-Via: hub-mcp` émis en mode app et standalone.
- Plugin `.opencode/plugins/hub.ts` : `hub_atelier_close_all` et `hub_raw_call`
  rétrogradés en « ask » par le hook de permission (défense en profondeur).
- Nouveau script `scripts/parc-mcp-profile` : affichage et bascule explicite du
  profil (persistance `.secrets`, confirmation pour `full`, option `--apps`).
- Doc `docs/hub-mcp-profils.md` (profils, bascule, audit `origin`).
- HUB_base 3.136.0 : colonne `audit_logs.origin` + entrées `mcp_request` pour toute
  requête portant `X-Hub-Via` (migration 079), filtre/badge dans le portail audit.

---
## [0.103.17] - 14 décembre 2026

### 🔧 Pointeur HUB_base 3.135.3 — détection TLS du portail + install sudo-safe

- **Pointeur HUB_base → 3.135.3**, suite de la série incident 14/12 (3.135.2
  = réparation des permissions) :
  - healthcheck du hub-frontend **HTTPS-aware** (`docker-compose.override.yml`)
    : le mode promis doit être servi — un portail TLS mort apparaît désormais
    « unhealthy » en ~2 min au lieu de rester vert (signal absent de
    l'incident du 14/12, où le conteneur restait « healthy » sur son test
    `:80` aveugle au TLS) ;
  - `install.sh` sudo-safe : `HOST_UID`/`HOST_GID` = uid/gid du réel
    utilisateur (`SUDO_UID`/`SUDO_GID`, fallback `id -u`/`id -g`) — l'ancien
    code écrivait 0 sous sudo, et le défaut fixe `1000` du `.env.example` ne
    suit pas un premier utilisateur ≠ 1000 (le cœur de l'incident).
  Détails et recettes dans le CHANGELOG HUB_base 3.135.3.

---

## [0.103.16] - 14 décembre 2026

### 🔧 MCP hub robuste au contexte de lancement + pointeur HUB_base 3.135.2

- **`opencode.json`** : le serveur MCP hub est lancé via le wrapper
  `mcp-hub.sh` (`["bash", "mcp-hub.sh"]`) au lieu de la commande directe
  `bash -c "cd hub-mcp && exec python3 -m hub_mcp.server"`. La commande
  directe hérite l'environnement du shell appelant : hors shell interactif
  (IDE, lanceur graphique), HUB_BASE_URL / HUB_ADMIN_USERNAME /
  HUB_ADMIN_PASSWORD (fournis par `.secrets`, gitigné) n'arrivent jamais au
  process → chaque appel d'outil MCP échouait (« hub_mcp: aucun backend
  utilisable »). Le wrapper (v0.40.2) documentait ce câblage dans son
  en-tête sans que `opencode.json` ne le suive. Validé par test rouge/vert
  sous environnement minimal : ancien câblage → erreur backend à chaque
  tool ; nouveau câblage → réponses normales.
- **Pointeur HUB_base → 3.135.2** : les certificats du hub (chaîne
  `certs/` → `certs/server/hub/`) sont désormais posés en 0755 et la clé
  serveur chgrpée à `${HOST_GID}` par l'entrypoint de hub-api — répare le
  portail HTTPS mort avec le frontend non-privilégié de 3.135.1 (nginx
  uid 101, CapEff=0, no-new-privileges : incapable de traverser des dirs
  0710 ou de lire une clé 0640 d'un groupe non porté → vhost TLS jamais
  monté, 443 muet, conteneur « healthy » sur son healthcheck :80).
  Détails et recette dans le CHANGELOG HUB_base 3.135.2.

---

## [0.103.15] - 14 décembre 2026

### 🖼️ Page org en images + README org synchronisé automatiquement

- **Profil org** (`poulidor-hub/.github`, géré à la main jusqu'ici — 25+
  versions de retard constatées le 14/12) : versions à jour et section
  « La stack en images » (captures servies par le dépôt POULIDOR, zéro
  duplication).
- **`sync-parc-version.sh` couvre le README org** : si le dépôt `.github`
  est cloné à côté du parc (`../poulidor-hub.github`, surcharge
  `README_ORG_DIR`), la même commande resynchronise ses 7 badges — POULIDOR
  compris, identifié par son lien — avec la même garantie collecte-avant-
  écriture et un `--check` étendu ; absent → ignoré silencieusement.
- **Galerie du README méta** : retrait des 2 captures basse résolution
  (connexion SSO, portail d'install de test) — galerie 2×2 : cockpit,
  mises à jour, sessions actives, design system ; JPG supprimés du dépôt.
- Test de régression étendu à la cible org (6/6).

---

## [0.103.14] - 13 décembre 2026

### ⚡ Pointeur hubctl 0.34.2 — retrait du print DEBUG résiduel dans `_ensure_unit`

- Sous-module `hubctl_src` : `b24d81e` → `703a65e` (**0.34.2**) —
  `fix(actions)`: retrait du print `DEBUG ensure_unit: …` dans `_ensure_unit`
  (pollution des sorties CLI et des journaux à chaque (re)pose d'unit
  systemd : hubctl-update, hubctl-atelier).
- Fix reporté de l'host d'origine (commit `17d26e0`, branche jamais poussée) :
  même diff exact re-déroulé sur le main courant ; tests `_ensure*` 264/266
  verts, 2 échecs pré-existants prouvés par cycle stash.

## [0.103.13] - 13 décembre 2026

### 📚 README public : badges sous-modules automatiques + aperçu de la stack

- `scripts/sync-parc-version.sh` resynchronise désormais les badges de version
  des **sous-modules** du tableau README sur les versions **aux pointeurs
  commités** (lecture `VERSION` → `pyproject.toml` → `package.json`, refus net
  sur sous-module non initialisé ou ligne manquante — collecte avant écriture).
  Le `--check` étendu est déjà branché dans `publish-public.sh` : une release
  dont l'affichage dérive n'est plus publiable.
- Badges corrigés (édition manuelle en retard) : HUB 3.135.1, hubctl 0.34.1,
  hub-mcp 0.16.5.
- Aperçu de l'accueil en galerie thématique (3×2) : connexion SSO, portail,
  cockpit d'administration, centre de mises à jour, sessions actives, design
  system — les 4 vues d'administration proviennent d'un parc en production
  (données anonymisées) ; le guide technique illustre la section Documentation.

---

## [0.103.12] - 13 décembre 2026

### ⚡ Pointeur hub-mcp 0.16.5 — licence déclarée du paquet : AGPL-3.0-or-later

- `hub-mcp` → `92aa63a` (0.16.5) : `pyproject.toml` déclarait
  `license = Proprietary` à contretemps du `LICENSE` AGPLv3 livré — le
  runbook `publish-public.sh --verify` refusait la publication publique
  (dérive historique de l'audit du 12/12/2026). La correction locale de
  mainteneur du 12/12 est intégrée ; la release apporte le bump 0.16.5 et
  le changelog.
- Publication publique déclenchée dans la foulée : HUB 3.135.1, hubctl
  0.34.1, méta 0.103.12, licence hub-mcp conforme.

---

## [0.103.11] - 13 décembre 2026

### ⚡ Pointeur HUB_base 3.135.1 — interface : fin du refresh auto destructeur + diagnostic 403

- `HUB_base` → `52dc43b` (3.135.1) : release d'interface déclenchée par la
  vérification pré-release du parc.
  - **Fiche app** : suppression du refresh auto des déploiements (poll 2 s
    qui réécrivait la carte et refermait l'historique en pleine lecture) +
    dirty-check du formulaire (les saisies non sauvegardées ne sont plus
    écrasées par un re-préfill).
  - **Page Mises à jour** : suivi de job espacé à 5 s (plafond 2 h et
    suspension onglet caché inchangés), suppression du tick 2 s du bandeau
    de suivi (rendu aux événements réels du job uniquement).
  - **403** : toast explicite dédoublonné, détection du token de service
    account dans le navigateur (retour propre à la connexion), arrêt
    définitif de tous les polls admin sur 403 (fin du martèlement de
    l'ErrorLog — 5×/endpoint/60 s mesuré avant fix, 1× puis silence
    après), message d'état dégradé du cockpit cohérent.
- Vérifié en conditions réelles : navigation admin/non-admin, rétrogradation
  admin en cours de session, harnais sur modules cuits (5/5 assertions
  dirty-check), 13/13 suites front `.mjs`.

---

## [0.103.10] - 13 décembre 2026

### ⚡ Pointeur hubctl 0.34.1 — images attendues d'une app lues résolues par compose

- `hubctl_src` → `b24d81e` (0.34.1) : `_app_build_images` lisait la clé
  `image:` du compose brut du work space — un `image:` déclaré avec des
  variables compose passait littéral à `docker image inspect` (référence
  invalide côté démon) → échec `image_missing` d'une installation ou mise
  à jour alors que le build avait correctement taggé. Les tags attendus
  viennent désormais de `docker compose config` (moteur du build, `.env`
  final), avec repli d'expansion locale.

---

## [0.103.9] - 13 décembre 2026

### ⚡ Pointeur HUB_base 3.135.0 — badge « Échec déploiement » admin-only + acquittement

- `HUB_base` → `ae1a34d` (3.135.0) : le badge « Échec déploiement » du
  dashboard n'est visible que des admins, acquittable en un clic (endpoint
  admin `dismiss-deploy-alert`, colonne `deploy_alert_dismissed_job_id`
  VARCHAR(80), migration 078 idempotente) ; réapparaît uniquement sur un
  NOUVEL échec (clé = id de job). Miroir et journal hôte intacts.

---

## [0.103.8] - 13 décembre 2026

### ⚡ Pointeur : HUB_base 3.134.0 (indicateur « build en retard »)

- **Pointeur** : `HUB_base` 3.133.1 → **3.134.0** — le centre de mises à jour
  affiche « ⚠ tourne vX — rebuild requis » quand une app « à jour » (verdict
  git) tourne encore sur un build antérieur : `running_version` (sonde
  `/api/health`, VERSION cuit au build) ajoutée au `update-check` moteur,
  chip HUBCSS warning côté front, informatif uniquement.

## [0.103.7] - 13 décembre 2026

### ⚡ Pointeur : hubctl 0.34.0 (doctor parallèle + ciblage CLI)

- **Pointeur** : `hubctl_src` 0.33.3 → **0.34.0** — les fetchs apps de
  `doctor` sont parallélisés (ThreadPool borné, ~10-20 s pour 40 apps au
  lieu de 2-5 min, pire cas réseau borné) et le diagnostic se cible
  (`--app SLUG` répétable, `--apps-only`) ; `run_checks` reste
  rétrocompatible (`include_static`, défaut inchangé).
- Inclut les travaux de publication déjà présents sur main (licences
  vérifiées contre les fichiers LICENSE livrés, canal stable en tête de
  README).

## [0.103.6] - 11 décembre 2026

### ⚡ Pointeur : HUB_base 3.133.1 (test routage blindé)

- **Pointeur** : `HUB_base` 3.133.0 → **3.133.1** — la suite in-container
  n'est plus sensible à l'état `certs/` du host : fixture `no_wildcard_cert`
  isole `pki._server_paths` dans un répertoire vide pour
  `test_state_shows_app_with_fallback` (le wildcard réel de la prod monté
  dans `pouly-test` faisait échouer le test sans rapport avec le code).

## [0.103.5] - 11 décembre 2026

### ⚡ Pointeur : HUB_base 3.133.0 (certification GitHub honnête)

- **Pointeur** : `HUB_base` 3.132.0 → **3.133.0** — la certification
  `hub-app.yaml` distingue désormais un dépôt inaccessible (token GitHub
  invalide : 404 raw sur privé même authentifié, confirmé par sonde API) d'un
  manifeste réellement absent (`manifest_unverifiable`, jamais une fausse
  décertification) ; re-certification automatique de tout le cache au
  changement de token (save setting + transition `→valid` du moniteur) ;
  vue Apps GitHub honnête (badges Certifié / À vérifier / Non certifié avec
  ancienneté, bannière « Token refusé » avec action de renouvellement).

## [0.103.4] - 11 décembre 2026

### ⚡ Pointeur : HUB_base 3.132.0 (cache de session de la santé des apps)

- **Pointeur** : `HUB_base` 3.131.1 → **3.132.0** — la vue santé conserve un
  cache de session des dernières valeurs connues (TTL 10 min) : plus de
  « clignotement » au rechargement de la page — valeurs affichées immédiatement
  puis mises à jour en place par le sondage ; dernières valeurs conservées
  affichées en cas de sondage en échec.

## [0.103.3] - 11 décembre 2026

### ⚡ Pointeur : HUB_base 3.131.1 (centre de mises à jour : compteurs cohérents + scroll préservé)

- **Pointeur** : `HUB_base` 3.131.0 → **3.131.1** — deux corrections de la vue
  « Mises à jour » refondée : (1) le KPI « Apps à mettre à jour » de la carte
  Hub et le badge de la liste sortent des mêmes données mais les sweeps ne
  re-rendaient que la liste — compteurs désalignés (ex. « 0 / 38 » face à
  « 1 à mettre à jour ») ; les sweeps re-rendent désormais les deux cartes via
  `ucQueueCenterRender()`. (2) Le re-rendu de la liste recréait `.uc-scroll`
  et les pools parallèles de checks (6 + 4) faisaient sauter la liste en haut
  pendant le chargement des statuts — position de lecture capturée/restaurée
  et re-rendus coalescés (1 rendu / 150 ms). Tests front dédiés (rouge/vert
  vérifié), 13/13 scripts verts.


### ⚡ Pointeur : HUB_base 3.131.0 (vue santé = santé + atelier, cartes verrouillées)

- **Pointeur** : `HUB_base` 3.130.0 → **3.131.0** — la vue santé des applications
  est recentrée sur la santé et l'atelier : retrait du chip « GH », du bandeau de
  mise à jour ambré, du bouton « Mettre à jour » et du module changelog de la vue
  (doublons du centre Mises à jour, qui reste la surface unique des mises à jour
  moteur). Taille des cartes verrouillée (dimensions calées sur mesures runtime)
  avec squelettes de premier chargement : plus aucun déplacement de mise en page
  pendant le chargement. Vérifié par harnais navigateur sur les modules servis
  (16/16) et tests front (13/13).

## [0.103.1] - 11 décembre 2026

### ⚡ Pointeur : hubctl 0.33.3 (overlay HTTPS des bascules d'app)

- **Pointeur** : `hubctl` 0.33.2 → **0.33.3** — le `up -d` vivant des
  bascules moteur (mise à jour, installation, retour arrière d'app)
  reproduit désormais la sélection `make up` : base puis overlay
  `docker-compose.https.yml` quand `HTTPS_ENABLED != false` et overlay
  présent. Sans lui, chaque mise à jour d'app faisait disparaître le port
  443 publié (frontend injoignable en https, liens Hub morts) — constaté et
  reproduit en VM labo « pub-check » du 11/12/2026, corrigé puis
  revalidé bout-en-bout en VM (maj app 0.0.2 → 0.0.3, https restauré).
  1894 tests hubctl verts (dont 3 régressions nouvelles).

## [0.103.0] - 10 décembre 2026

### ⚡ Pointeur : HUB_base 3.130.0 (cache TTL des mises à jour)

- **Pointeur** : `HUB_base` 3.129.0 → **3.130.0** — cache mémoire TTL côté
  Hub pour l'admin « Mises à jour » : statut du parc 5 min, checks par app
  15 min (single-flight par clé, erreurs moteur jamais cachées,
  `X-Updates-Cache: hit|miss|refresh`), paramètre `?refresh=1` sur
  update-check, front à refresh ciblé (« Vérifier maintenant » et post-job).
  Ouverture de page instantanée à caches chauds. 115 tests backend ciblés +
  13/13 suites front.

---

## [0.102.1] - 10 décembre 2026

### ⚡ Pointeur : hubctl 0.33.2 (close-all du serveur hôte réparé)

- **Pointeur** : `hubctl_src` 0.33.1 → **0.33.2** — fix EROFS sur
  `POST /atelier/close-all` : l'unit `hubctl-atelier.service` (durcie
  `ProtectSystem=strict`) n'ouvrait l'écriture que sur le coffre, alors que
  la fermeture d'atelier doit supprimer `APPS/X/.workshop.env` et le
  manifeste `APPS/.workshop-groups.json` → `Errno 30` (atelier « toujours
  présent », HTTP 207, incidents 07/11 et 10/12/2026). `ReadWritePaths`
  couvre désormais `APPS/` ; contract test anti-régression ajouté.
  Après mise à jour, reposer l'unit (`sudo hubctl` / repair) et redémarrer
  `hubctl-atelier.service`.

---

## [0.102.0] - 10 décembre 2026

### ⚡ Pointeur : HUB_base 3.129.0 (centre de mises à jour en style cockpit)

- **Pointeur** : `HUB_base` 3.128.0 → **3.129.0** — refonte visuelle du centre
  de mises à jour admin dans le langage cockpit-v3 de la page Administration :
  grille 2 colonnes (carte cockpit Hub + listes en rangées), tuiles KPI,
  badges pilules, bandeau de suivi en étapes réelles avec durées, listes à
  scroll confiné (jamais de layout cassé quelle que soit la taille du parc),
  modales rollback/journal re-habillées. Modèle pur, suivi partagé et backend
  intacts ; 13 suites de tests front vertes + vérification runtime sur image
  construite depuis la branche (39 vérifications DOM PASS, 100 pytest).

---

## [0.101.0] - 10 décembre 2026

### ⚡ Pointeur : HUB_base 3.128.0 (sonde daemon + favori requis)

- **Pointeur** : `HUB_base` 3.127.2 → **3.128.0** — sonde de vivacité du démon
  hubctl (`GET /api/admin/system/daemon`, badge Cockpit « Daemon opérationnel /
  hors ligne » piloté par la sonde dédiée dans le tick 10 s existant, panne
  verbalisée jamais inventée) ; page « Mes préférences » : mention
  « Choisissez un favori ★ pour enregistrer » + autosave suspendu tant qu'un
  favori requis manque, reprise automatique au choix ; suites hôte 2691 passed
  / Docker 2612 passed, smoke navigateur 22 assertions sur modules cuits.

---

## [0.100.1] - 10 décembre 2026

### 🔧 Pointeurs : hubctl 0.33.1 + HUB_base 3.127.2 (cible du centre sur origin/main)

- **Pointeurs** : `hubctl_src` 0.33.0 → **0.33.1** (`GET /update/app-status?slug=` :
  cible origin/main d'une app gérée exposée par le démon) ; `HUB_base`
  3.127.1 → **3.127.2** (update-check consulte le moteur pour les apps gérées
  — échec = état inconnu, jamais les tags GitHub — ; gardes front jamais de
  cible ≤ courante ; checks périmés ignorés par `fetched_at`).
- Contexte : la source « tags GitHub » était structurellement désalignée de la
  pratique du parc (main non taggé) — la cible des apps gérées vient désormais
  de ce que le moteur applique réellement. Démon ancien (< 0.33.1) : état
  « inconnu », jamais de badge faux.

## [0.100.0] - 10 décembre 2026

### 📣 Pour les utilisateurs
- **Ajouté** : la documentation ops contient désormais la check-list de
  migration des stations (une fois par serveur : précheck `hubctl doctor`,
  mise à jour ordinaire via le centre, points de contrôle après la bascule)
  et la procédure de réparation d'une fiche « poissée » par une installation
  depuis le catalogue.
- **Corrigé** : les applications installées depuis le catalogue ne sont plus
  enregistrées comme « distantes » — le centre accepte de nouveau leur mise à
  jour (HUB_base 3.127.1).

### ⚡ Livraison 5 du système de mise à jour — durcissement, CLI rollback, migration

- **Pointeurs** : `HUB_base` 3.127.0 → **3.127.1** (fix du défaut
  install-catalogue → fiche `is_remote=true` : `HOST_IP` des values
  d'installation = hub host ; masquage de la valeur des réglages secrets dans
  la réponse du `PUT /api/settings/{key}` ; wording de la notification de
  retour arrière du Hub ; test de contrat `loadUpdatesCenter`) ;
  `hubctl_src` 0.32.0 → **0.33.0** (CLI `hubctl rollback <app|hub> --confirm`
  — retour manuel depuis le dernier point conservé, même UX que `update` ;
  durées par étape agrégées au verdict et exposées au centre — `timings`
  remplis, §15).
- Documentation : ops `docs/ops/mise-a-jour.md` — nouvelle section
  « Migration des stations (une fois par serveur) » (précheck `hubctl
  doctor`, contrôle `is_remote` par app, bascule par mise à jour ordinaire
  sans étape root, points de contrôle post-bascule, réparation des fiches
  poissées) ; la section interface renvoie à `hubctl rollback` comme voie de
  secours.
- Le démon des stations passe à 0.33.0 par la mise à jour ordinaire du parc —
  la check-list ci-dessus décrit la migration de la flotte.

## [0.99.0] - 9 décembre 2026

### ⚡ Livraison 4 du système de mise à jour — centre, notifications, retour manuel

- **Pointeurs** : `HUB_base` 3.126.1 → **3.127.0** (centre de mises à jour,
  notifications de verdict aux admins, retour manuel avec confirmation
  explicite, retrait de l'interface legacy) ; `hubctl_src` 0.30.0 → **0.32.0**
  (kind=rollback : retour manuel depuis le point conservé, gardes strictes à
  la soumission ; 0.31.0 intercalée : réglage Source, post-verdict
  d'installation).
- La station doit redémarrer le démon après avoir reçu hubctl 0.32.0 :
  `sudo systemctl restart hubctl-update` (le `/health` porte alors
  `"engine": "0.32.0"`).
- Documentation : GUIDE_ADMIN « Le centre de mises à jour » ; ops
  `docs/ops/mise-a-jour.md` — section interface réécrite (centre, retour
  manuel, notifications ; l'auto-approbation historique disparaît).

## [0.98.1] - 9 décembre 2026

### 🔧 Pointeur HUB_base 3.126.1 — consolidation des mineurs de la livraison 3

- `HUB_base` 3.126.0 → **3.126.1** : consolidation des mineurs parqués de la
  livraison 3 (miroir, réparation M2M, garde-fou atelier, identité, UI).
  Détail dans le CHANGELOG de HUB_base.

## [0.98.0] - 9 décembre 2026

### ⚡ Pointeur HUB_base 3.126.0 — les apps passent par le moteur depuis le Hub (livraison 3)

- `HUB_base` 3.125.1 → **3.126.0** : le bouton « Mettre à jour » d'une app et
  l'ajout depuis le catalogue pilotent le moteur de mise à jour de la station
  (plan, confirmation, suivi des étapes, verdict) ; routes admin du proxy,
  table miroir `update_jobs`, identité des apps sur la fiche, garde-fou
  atelier, réglage Source, retrait de l'ancien moteur de déploiement.
- Détail dans le CHANGELOG de HUB_base 3.126.0.

## [0.97.1] - 9 décembre 2026

### 🔧 Pointeur HUB_base 3.125.1 — consolidation de la réparation M2M

- `HUB_base` 3.125.0 → **3.125.1** : redémarrage du conteneur aussi sur la
  reprise d'une attente d'adoption (`M2M_AUTOHEAL_RESTART`), cadence de
  réparation robuste aux horodatages *aware*, tests de réparation rendus
  indépendants de l'environnement du poste. Détail dans le CHANGELOG de HUB_base.

## [0.97.0] - 9 décembre 2026

### ⚡ Pointeur HUB_base 3.125.0 — réparation automatique des identifiants M2M orphelins (livraison 3)

- `HUB_base` 3.124.0 → **3.125.0** : quand une app approuvée est en impasse
  M2M, le Hub répare seul — rotation du secret du compte propriétaire,
  poussée des identifiants dans le conteneur, attente d'adoption, restart
  optionnel. Déclenchement automatique (`M2M_AUTOHEAL_ENABLED`) ou endpoint
  admin (`m2m-heal` / `m2m-heal-reset`). Garde-fous : rotation unique,
  cadences, espacement concurrent, secret jamais en clair, propriétaire
  canonique unique. Détail dans le CHANGELOG de HUB_base 3.125.0.

## [0.96.0] - 8 décembre 2026

### 📣 Pour les utilisateurs
- **Ajouté** : la mise à jour et l'installation des applications passent par
  l'outil de mise à jour sécurisé : le plan est affiché avant d'agir, une
  confirmation est demandée, une sauvegarde complète est prise, et si la
  nouvelle version ne fonctionne pas, l'ancienne revient automatiquement,
  base de données comprise.
- **Ajouté** : `hubctl update apps-scan` fait le point sur les applications
  du parc : à jour, en retard, ou non gérables — et pourquoi.
- **Amélioré** : à l'installation d'une application, les mots de passe et
  clés sont générés automatiquement — plus rien à inventer ni à noter.
- **Corrigé** : la sauvegarde de sécurité est prise avant la construction
  des nouvelles images ; la restauration de la base est fiable ; un message
  clair explique quoi faire quand une image de service n'est plus reconnue
  par le système.

### ⚡ Pointeur hubctl 0.30.0 — apps par le moteur transactionnel (livraison 2)
- `hubctl_src` 0.29.0 → **0.30.0** : mise à jour et installation des apps par
  le moteur de jobs (identité résolue à la soumission — dossier réel et projet
  compose réels —, adoption par scan, secrets d'app générés par le moteur),
  avec les correctifs de sûreté trouvés en recette sur installation fraîche
  (détail dans le CHANGELOG de hubctl).
- **`docs/ops/mise-a-jour.md`** : nouvelle section « Apps : mise à jour et
  installation par le moteur » (transaction en six étapes, codes de sortie,
  budgets, correctifs de sûreté, diagnostics « image que le démon ne connaît
  plus » et étape hôte), README de hubctl alignés sur le moteur.

## [0.95.0] - 7 décembre 2026

### 📣 Pour les utilisateurs
- **Ajouté** : la mise à jour du Hub s'appuie sur un nouveau mécanisme sûr :
  le plan des opérations est affiché et confirmé avant toute modification,
  une sauvegarde complète est prise, et si la nouvelle version ne repasse
  pas les contrôles de santé, l'ancienne est restaurée automatiquement,
  base de données comprise. Une opération interrompue (coupure, reboot)
  reprend où elle s'était arrêtée.

### ⚡ Pointeur hubctl 0.29.0 — moteur transactionnel de mise à jour du Hub (livraison 1)
- `hubctl_src` 0.28.2 → **0.29.0** : moteur de mise à jour du Hub journalisé,
  repris après coupure, avec retour arrière base comprise (détail dans le
  CHANGELOG de hubctl). Aucun changement de `HUB_base` : le bouton actuel du
  Hub fonctionne via les adaptateurs du démon.
- **`install.sh --check`** : nouveau mode **sans root**, en lecture seule, qui
  liste en une ligne JSON les étapes hôte qu'une installation à jour
  exigerait (paquets des listes d'installation, unités systemd dérivantes,
  plancher Compose, groupe docker, pools d'adresses du démon). C'est l'unique
  source de vérité des étapes hôte pour le moteur de mise à jour. Listes de
  paquets et plancher compose désormais partagés entre l'installation et le
  contrôle (`scripts/lib/install-lib.sh`).
- **`install.sh` pose les quatre unités hôtes** (atelier, update, repair,
  repair.timer) : le remède `sudo ./install.sh` couvre tout ce que `--check`
  détecte. Le service de réparation (one-shot) est activé **sans être
  démarré** : `enable --now` attendait la fin du premier cycle de réparation et
  propageait son code de sortie (1 = remède en attente), tuant `install.sh` en
  silence sous `set -e`. Aucune activation d'unité n'est plus fatale.
  `render_unit` substitue `@REPAIR_ONCALENDAR@` (`REPAIR_TIMER_ONELINER` du
  `.env` du Hub, sinon `*-*-* 04:30:00`). Tests : 27 cas
  (`scripts/tests/test_install_sh.sh`).
- Harnais d'installation fraîche (`scripts/test-fresh-install.sh`) : check
  `update-plan` — le moteur répond sur une installation de zéro (méta renommé
  `main`, `--dry-run` en option globale).
- `docs/ops/mise-a-jour.md` : la mise à jour du Hub par le moteur
  transactionnel (journal, étapes hôte, source, budgets, codes de retour,
  transition).
- **Transition unique par station** : après le `git pull` qui apporte le
  moteur, `sudo systemctl restart hubctl-update` — sinon la commande
  `update hub` signale l'ancien démon et donne la consigne.
## [0.94.0] - 6 décembre 2026

### ⚡ Pointeur HUB_base 3.124.0 — livraison 2 des impasses M2M
- `HUB_base` 3.123.3 → **3.124.0** : le Hub mémorise les refus « jeton absent » de la porte de
  ré-inscription dans une table persistante (`m2m_heal_state`, migration 073), émet l'alerte
  « Identifiants M2M orphelins » après 10 minutes d'impasse, efface les impasses résolues par un
  tick d'une minute, journalise le nom de l'app dans les lignes d'erreur 401, et nomme le fichier
  de secrets d'après l'app propriétaire sans jamais écraser celui d'un autre compte. Réglages
  `M2M_AUTOHEAL_*` transmis au conteneur. Aucun accès Docker : la réparation automatique est la
  livraison 3.
- **Suite de tests du Hub — incident du 06/12/2026** : un test (`test_vpn.py::TestVpnToggle::
  test_toggle_enable`) atteignait le vrai démon Docker et redémarrait le conteneur VPN à chaque
  suite complète. Une fixture `autouse` (`_docker_daemon_unreachable`) ferme le défaut dans
  HUB_base 3.124.0 ; sur toute version antérieure, préfixer chaque commande `pytest` de
  `DOCKER_HOST=tcp://127.0.0.1:1`.

## [0.93.6] - 6 décembre 2026

### ⚡ Pointeur HUBsocle 2.48.1 et règle Clippy pour le code Rust
- `HUBsocle` 2.48.0 → **2.48.1**, caisse `hub-client` 0.4.1 : Clippy entre dans la chaîne
  d'outils Rust du socle — `rust/rust-toolchain.toml` (stable, `rustfmt`, `clippy`), job de CI
  `rust` (formatage, `clippy -D warnings`, tests), cibles `make rust-fmt` / `rust-clippy` /
  `rust-test` / `rust-check`. Les 39 avertissements existants sont corrigés sans changement de
  comportement.
- Skill `git-test-hygiene` : pour le code Rust (`HUBsocle/rust`, apps à backend Rust), formatage
  et `clippy -D warnings` passent avant tout commit ; un contrôle rouge bloque le commit **et**
  le push, quelle que soit la consigne — on corrige, ou on s'arrête et on rend compte.
  Règle testée sur des agents neufs avant diffusion : sans elle, un agent sur trois poussait
  sur un contrôle rouge ; avec elle, trois sur trois corrigent avant de pousser.
- L'image de base `poulidor/socle-api:2.48.1` se construit par `./hubctl socle build`.

## [0.93.5] - 6 décembre 2026

### ⚡ Pointeur HUBsocle 2.48.0 (mineurs du coupe-circuit M2M, voie publique fermée)
- `HUBsocle` 2.47.0 → **2.48.0** : l'épisode d'impasse des identifiants M2M se conclut pareil
  sur toutes les voies — un seul `ERROR` informatif (cause réelle, délai armé), un seul
  armement, boucle relancée même après une voie 404 ; garde contre la course entre une
  adoption et une récupération en vol.
- Parité stricte de la crate `hub-client` **0.4.0** (rupture d'API annoncée : plus aucune
  voie de resync publique ne contourne le coupe-circuit). Aucun appelant du parc n'utilisait
  les fonctions devenues internes.
- L'image de base `poulidor/socle-api:2.48.0` se construit par `./hubctl socle build` ; les
  apps l'adoptent à leur reconstruction.

## [0.93.4] - 6 décembre 2026

### ⚡ Pointeur HUBsocle 2.47.0 (coupe-circuit de l'impasse M2M)
- `HUBsocle` 2.46.0 → **2.47.0** : coupe-circuit de l'impasse des identifiants M2M (jeton 401
  puis ré-inscription refusée : cooldown 15 s → 1 800 s, au lieu d'un appel toutes les 15 s),
  un seul `ERROR` par épisode, adoption locale d'un fichier d'identifiants corrigé en 15 s,
  boucle de reconnexion relancée à l'armement ; parité stricte de la crate `hub-client` 0.3.0.
- Livraison 1 sur 3 du mécanisme d'auto-réparation des identifiants M2M orphelins (les deux
  suivantes portent sur le Hub).
- L'image de base `poulidor/socle-api:2.47.0` se construit par `./hubctl socle build` ; les
  apps l'adoptent à leur reconstruction.

## [0.93.3] - 6 décembre 2026

### ⚡ Asset social preview de l'organisation
- Ajout de `docs/screenshots/social-preview-org.png` (1200×630, 68 Ko) : le visuel de partage de la page vitrine (logo POULIDOR, « Vos applications métier tournent sur vos serveurs. ») — destiné au social preview de l'organisation GitHub `poulidor-hub` (upload manuel : Settings → Social preview ; l'API GitHub n'expose pas cet endpoint pour les orgs).

## [0.93.2] - 5 décembre 2026

### ⚡ README : badges de versions des composants alignés sur la publication publique
- Le tableau des 7 dépôts du README (section open source) affichait des versions périmées — aucun script ne les mettait à jour (seul le badge POULIDOR suit `sync-parc-version.sh`) : HUB 3.106.2 → **3.123.3**, HUBsocle 2.40.2 → **2.46.0**, HUBapp-template 2.40.3 → **2.41.0**, hubctl 0.20.6 → **0.28.2** ; HUBCSS 0.3.8 et hub-mcp 0.16.4 inchangés (aucune release).
- Alignement sur ce qui a été publié publiquement le 05/12/2026 (`publish-public.sh --yes --verify`, VERSION publique 0.93.1).

## [0.93.1] - 5 décembre 2026

### ⚡ Guide installation : corrections issues de la validation banc (16 commandes testées)
- **Correction** : la commande de dépannage `./hubctl app status` n'existe pas (hubctl n'offre que `app install`/`app remove`) — remplacée par `./hubctl doctor` (état par app, validé banc).
- **Précision** : `make logs` d'une app est un flux temps réel (`logs -f`, sortie Ctrl+C) — documenté.
- **Ajout** : ligne de dépannage « port is already allocated » (projet Compose fantôme — cas réel rencontré sur banc) + ligne de timing `hubctl app install` ≈ 30 s par app (mesuré : 2 apps installées en 57 s).
- Validation banc du 05/12/2026 (Linux Mint 22.3, parc vivant : Hub 3.123.3 + 37 apps) : les 16 commandes du guide testées une à une — clone, `install.sh` ré-entrant (RC=0, idempotent), doctor, health, CA, credentials, `app install` multi-URL, `create_app.sh` une commande (INITIALISE auto), `hub.sh status`, logs, `start prod` (37 apps), routine officielle `update hub` / `update all` (36 apps à jour ; les 3 signalements = états réels du banc, remèdes affichés).

## [0.93.0] - 5 décembre 2026

### ⚡ Guide admin « Installer le Hub » + temps d'installation mesurés
- Nouvelle page `docs/guide-hub/installation.html` : parcours complet d'installation autonome pour un administrateur — prérequis machine, les 2 commandes (clone org publique + `install.sh`), vérifications post-install, installer une app, timings mesurés, dépannage rapide, renvois. Validé bout-en-bout le 05/12/2026 sur VM Debian 12 vierge (4 Go, 2 vCPU) en suivant le parcours admin réel (clone HTTPS anonyme dépôt public 0.89.26, `install.sh` non interactif, 2 apps créées/démarrées/approuvées, frontends HTTPS 200, `hubctl doctor` parc sain).
- Navigation : lien « Installation » ajouté dans la nav des 12 pages existantes du guide, card en tête du sommaire (`index.html`), renvoi depuis la section « Guides d'installation » de `presentation.html`.
- `README.md` : encadré « Temps mesurés » (clone ~10 s · `install.sh` 6 min 45 s, Hub sain ≈ 7 min · socle 5 min · 1ʳᵉ app ≈ 1 min · **Hub + 1 app opérationnelle ≈ 13 min**) + correction du chiffre périmé « 17 vérifications » → « 22 (23 avec `--branch`) ».
- Mesures consolidées du test : clone 6 s · `install.sh` 405 s · `hubctl socle build` 296 s · `sync-env` + `make up` 59 s (1ʳᵉ app) / 34 s (2ᵉ app, images en cache) · total clone → 2 apps approuvées ≈ 12 min. Cohérent avec le bench du 16/11/2026 (`docs/performance/`). Détail : journal du labo VM `admin-install`.
- Note technique constatée en labo : la version publique 0.89.26 de `create_app.sh` copie le template sans lancer `INITIALISE.py` (flux « une commande » des versions privées récentes non encore publié) — rebond documenté via la fiche `profile.json` + `INITIALISE.py --profile … --yes`.

## [0.92.4] - 4 décembre 2026

### ⚡ Pointeur HUBsocle 2.46.0 : `useAuth().renewFromHub()` — re-délivrance silencieuse du token via le lancement HUB
- Pointeur **HUBsocle 2.45.2 → 2.46.0** : nouvelle API publique `renewFromHub()` dans l'AuthContext — à l'expiration du jeton, re-délivrance silencieuse via `POST /api/auth/apps/{slug}/launch` (access + refresh frais) **avant** le `logout()` de repli ; la session OIDC du Hub (~8 h) n'est plus tuée en plein travail (jetons d'app à 30 min, longs traitements). Porté de l'app Contrôle-TG (prod 04/12/2026). Détail : CHANGELOG HUBsocle.

## [0.92.3] - 4 décembre 2026

### ⚡ Pointeurs HUBsocle 2.45.2 + HUB_base 3.123.3 : fin du mint M2M 401 post ré-enregistrement + fin des 500 telemetry sur les apps rebuildées
- Pointeur **HUBsocle 2.45.2** : pin `opentelemetry-api==1.45.3` — otel-api **1.46.0** (dep transitive flottante `>=1.44.0` de fastapi, résolue à chaque build) a passé `version`/`logger_provider` en keyword-only sur `opentelemetry._logs.get_logger` → `TypeError` à **chaque requête** (middleware telemetry de fastapi), avec fastapi 0.162.4 comme 0.165.1. Une app du parc rebuildée le 04/12/2026 a servi 500 sur `/`, `/api/health` et `/docs` dès le boot (Hub « hors ligne ») ; les images construites avant otel 1.46 restaient saines. Détail : CHANGELOG HUBsocle.
- Pointeur **HUB_base 3.123.3** : la rotation du secret M2M du register (jeton propriétaire sans marqueur idempotent) mettait à jour `client_secret_hash` en DB **sans réécrire** `secrets/service_accounts/sa_<slug>.env` — secret fichier ≠ hash DB, `verify_password` False, mint 401 en boucle, app « hors ligne » malgré le Hub (fix : `save_service_account_credentials` après le commit, parité T1/regenerate-secret ; RED prouvé, backend 2348 passed). Détail : CHANGELOG HUB_base.
- Contexte incident 04/12/2026 : app rebuildée → 500 telemetry (otel 1.46) → re-déploiements et ré-enregistrements en cascade → deadlock credentials (bug rotation) → app « hors ligne » sur le Hub ~2 h. App rétablie en 0.40.8 + réinscription saine ; les deux fixes composants empêchent la récurrence.

| Pointeur | Version | Contenu |
|----------|---------|---------|
| **HUBsocle** | 2.45.1 → 2.45.2 | Pin opentelemetry-api==1.45.3 (telemetry fastapi + otel 1.46 = 500 par requête) |
| **HUB_base** | 3.123.2 → 3.123.3 | Rotation du secret M2M : le fichier secrets est resynchronisé (fin du mint 401 post ré-enregistrement) |

## [0.92.2] - 3 décembre 2026

### ⚡ VPN : durée de dernière connexion compacte — pointeur HUB_base 3.123.2
- Pointeur **HUB_base 3.123.2** : sur la page d'administration VPN, la chaîne `latest handshake` brute de `wg show` (« 2 days, 3 hours, 4 minutes, 59 seconds ago »), affichée telle quelle dans une colonne méta `nowrap; flex-shrink:0`, écrasait la colonne info de la ligne device jusqu'à empiler les chiffres de l'IP verticalement. Fix : backend `_handshake_timestamp()` (epoch absolu, champ `last_handshake_ts` dans `/vpn/peers`, chaîne brute conservée), front `formatHandshakeAge()` (durée compacte FR « il y a 2 j 3 h » + tooltip date absolue, repli sur la chaîne brute), CSS défensif (IP `nowrap` + `ellipsis`, méta bornée à 45 % avec troncature). Tests `TestHandshakeTimestamp` ; suite `test_vpn.py` 47 passed. Détail : CHANGELOG HUB_base.

| Fonctionnalité | Description |
|----------------|-------------|
| **Pointeur HUB_base** | 3.123.1 → 3.123.2 (fix affichage durée VPN, IP du device protégée) |

## [0.92.1] - 3 décembre 2026

### ⚡ Perf page « Mises à jour » : ~11 s → ~2 s — pointeurs HUB_base 3.123.1 + hubctl_src 0.28.2
- L'ouverture de l'onglet Mises à jour du Hub prenait ~11 s à s'afficher : le front forçait `?refresh=1` à chaque affichage et la collecte hôte enchaînait 7 `git fetch` réseau **séquentiels** (~1,7 s chacun) + ~48 subprocess git.
- Pointeur **hubctl_src 0.28.2** : `collect_update_status` parallélisée (`ThreadPoolExecutor` borné, contrats et shape inchangés) — cache froid et `refresh=1` mesurés à **1,87 s** (×5,9), cache chaud 6 ms ; test de concurrence `test_status_collect_parallel` (TDD, suite 1132 passed).
- Pointeur **HUB_base 3.123.1** : l'ouverture de l'onglet (et le point navbar) est servie par le cache hôte TTL 60 s ; `refresh=1` réservé à « Vérifier maintenant » et au post-job ; cache-busting `?v=3.123.1` resynchronisé, front reconstruit et vérifié servi.
- Détail : CHANGELOG de chaque composant.

## [0.92.0] - 3 décembre 2026

### ⚡ Création d'app : « Python ou Rust ? » puis une seule commande — pointeurs template 2.41.0 + HUBsocle 2.45.1
- `bash scripts/create_app.sh <slug> [--backend rust] [--name "Nom"] [--tool] [--no-init]` : le chemin **Python** lance lui-même `INITIALISE.py` (zéro question, type `business`) ; retour arrière si échec ; overrides `.env` ajoutés après succès ; post-condition sur le certificat (`business` par défaut, `tool` avec `--tool`, sinon « template ≥ 2.41.0 requis ») ; slug unifié et conforme au Hub (`^[a-z][a-z0-9-]*[a-z0-9]$`, min 3, insensible à la locale, les deux backends) ; `--name` sans guillemet double, antislash ni saut de ligne ; copie sans artefacts locaux (`node_modules`, `dist`, `.worktrees`, caches). `--no-init` (Python) : copie seule, pour les modes avancés `--profile`/`--interactive`. Test `scripts/tests/test_create_app.sh` : 50 vérifications, shellcheck propre.
- Skill parc `create-hub-app` : Phase A = **« Python ou Rust ? »** (défaut Python) — plus de type, fiche client ni ports à choisir ; Phase B = la commande unique ; options avancées en section dédiée. Recette vm-lab et guides (`attention-ajouter-app`, `guide-developpement-template`, `make`, `architecture`, `presentation`, `visualDev`) alignés.
- Harness fresh-install : `app-create` en une commande, `app-init` = assertions d'état (certificat `business`, `.env`, `INITIALISE.py` auto-supprimé, route de démo retirée du `router.js` — garde-fou de l'écran blanc corrigé en template 2.41.0). `test_flux_complet.sh`, banc et `check-import.sh` adaptés. `apply_license_headers.py` ignore `design-system/` (le DS vendored reste identique à HUBCSS).
- Pointeur HUBapp_TEMPLATE_base **2.41.0** : **écran blanc du mode clean corrigé** (bug depuis 2.39.1 — toute app Python scaffoldée en mode clean), mode auto `business` (`--tool` en opt-in), certificat échappé, DS vendored intègre (HUBCSS 0.3.8). Pointeur HUBsocle **2.45.1** : coquille v2 conforme HUBCSS, `make up` (HTTPS) et `make lint-classes` opérationnels. Détail : CHANGELOG de chaque composant.
- Labo VM (`template-audit-3`, Chromium dans la VM, flux SSO réel) : les deux chemins en une commande → app rendue et **stylée HUBCSS** (header, contenu, clair/sombre), contre-épreuve concluante — 46 checks + 2/2 apps au visuel. Harness fresh-install : **23/23**.

## [0.91.0] - 3 décembre 2026

### ⚡ Création d'app : un seul point d'entrée par backend (`create_app.sh --backend rust`) — pointeurs template 2.40.7 + HUBsocle 2.45.0
- `scripts/create_app.sh <slug> [--backend python|rust] [--name "Nom affiché"]` : chemin Python strictement inchangé (copie du template + overrides `.env`) ; `--backend rust` route vers le générateur v2 `HUBsocle/INITIALISE.py` (git init + commit 0.1.0). Options inconnues, `--name` vide ou sans valeur → usage, exit 1, aucun effet de bord. Nouveau test `scripts/tests/test_create_app.sh` (21 cas, shellcheck propre).
- Skill parc `create-hub-app` réécrit sur les flux réels : Phase B (routage par backend), Phase C (INITIALISE du template = Python uniquement, liste blanche stricte), sous-section Rust (générateur v2 : `hub-app.yaml` + `depends.yaml`, `.env` via `make sync-env`, `make test` = `cargo test`). Guide « attention-ajouter-app » : ligne Backend Rust.
- Pointeur HUBapp_TEMPLATE_base **2.40.7** : INITIALISE applique une liste blanche stricte — `--backend rust` n'est plus avalé (il produisait une app Python, voire une app nommée « rust ») et oriente vers le générateur Rust ; `--help` affiche l'usage ; dérivés de version resynchronisés.
- Pointeur HUBsocle **2.45.0** : INITIALISE v2 génère `hub-app.yaml` (validé par le schéma du Hub) + `depends.yaml` (dans l'image), ports détectés dans le pool d'allocation du Hub (fin du 409 au `make sync-env`), contexte de build Rust à la racine, sortie sans wrappers. Détail : CHANGELOG de chaque composant.
- Audit templates du 03/12/2026 (labo VM `template-audit-2`, 4 passes) : `create_app.sh --backend rust` → manifeste validé par le parseur du Hub, `make sync-env` alloue les ports, boot, approbation, rétablissement M2M ≈ 60 s sans intervention ; chemin Python intact ; rejet explicite. Harness fresh-install : **23/23**.

## [0.90.2] - 3 décembre 2026

### ⚡ Correctif Hub strict : pointeur HUBsocle 2.44.0 + assertion M2M au harness fresh-install
- Pointeur HUBsocle **2.44.0** (crate `hub-client` **0.2.0**) : fin du deadlock post-approbation des nouvelles apps sur Hub strict (mint `403 « SA désactivé »` → purge des credentials → réinscription `401` → canal M2M mort même après approbation admin). Credentials conservées, cooldown plafonné à 300 s, `hub_connected` véridique, reprise automatique après approbation (≈ 61 s en labo, ≤ 5 min après approbation différée) avec re-poussée de l'état déclaré (`depends.yaml`, `is_shared`). Détail : CHANGELOG HUBsocle 2.44.0.
- `scripts/test-fresh-install.sh` : nouveau check `app-m2m-connected` (22 assertions, 23 avec `--branch`) — sonde M2M **réelle** app→Hub après approbation (`GET {app}/api/apps/discover?force_refresh=true` → `cached_at` non nul), `curl --max-time 10`, diagnostic de fin d'échec. Contrôle négatif : échoue sur un socle sans correctif (22/1), 23/23 avec.
- Audit templates du 03/12/2026 (labo VM `template-audit`, apps Python + Rust scaffoldées bout-en-bout) — constats et chantiers restants dans le plan `docs/superpowers/plans/2026-12-03-m2m-403-conserver-credentials.md` (P0-2 : générateur v2 sans `hub-app.yaml`/`depends.yaml` ; P0-3 : deux générateurs divergents).

## [0.90.1] - 1 décembre 2026

### ⚡ Pointeurs + bulle d'atelier = contacts directs
- Pointeur hubctl **0.28.1** : la bulle d'un atelier groupé se limite aux contacts directs de l'app (déps directes + consommateurs directs, sans expansion transitive — la bulle transitive de l'app centrale de l'inventaire montait 25 ateliers).
- Pointeur HUBapp_TEMPLATE_base **2.40.6** : doc skill app-dependencies alignée.
- Doc skill parc `app-workshop-mover` : § Atelier groupé aligné (contacts directs, voisinage à 1 saut).

## [0.90.0] - 1 décembre 2026

### ⚡ Atelier groupé par dépendances — la bulle ws (deps + consommateurs) traverse hubctl, HUB_base et le template
- **hubctl → 0.28.0** : atelier groupé — `./hubctl atelier X` monte la bulle transitive 2 directions lue sur disque (`depends.yaml` racine ou `backend/`) : dépendances ET consommateurs (`dependencies.py`), manifeste des groupes `APPS/.workshop-groups.json` (`ws_groups.py`), garde de capacité avant tout montage, rollback partiel au premier échec, fermeture groupée pilotée par le manifeste (racine, `--prod`, `--close-all`), `_resolve_atelier_target` dossier+slug, `--solo` pour l'ancien montage mono-app, rc de refus propagé jusqu'à l'exit process ; suite **1120 passed, 7 skipped** (7 failed = baseline préexistante). Détail : CHANGELOG hubctl 0.28.0.
- **HUB_base → 3.123.0** : graphe des dépendances prod-only (filtre `is_workshop` + suffixe `-ws`), purge cascade `AppDependency` dans `delete_app_cascade`, `GET /api/admin/atelier` enrichi (`groups`/`warnings`/`missing_deps` lus depuis le manifeste hubctl, jamais 500), front bloc « Ateliers groupés » + badge missing_deps, cache-busting `?v=` resynchronisé. Détail : CHANGELOG HUB_base 3.123.0.
- **HUBapp_TEMPLATE_base → 2.40.5** : skill `app-dependencies` — section « Dépendances et atelier » alignée sur l'isolation M2M AN-2 et le montage groupé automatique (documentation seule). Détail : CHANGELOG template 2.40.5.
- **Skills parc** : `app-workshop-mover` (méta, § « Atelier groupé » : cycle complet, manifeste, fermeture groupée) et `app-dependencies` (template) mis à jour.
- Pointeurs : HUB_base 3.123.0, hubctl 0.28.0, HUBapp_TEMPLATE_base 2.40.5 (atelier groupé par dépendances — bulle ws)

## [0.89.28] - 1 décembre 2026

### ⚡ Pointeur HUB_base 3.122.1 — contraste des badges « apps concernées »
- **HUB_base → 3.122.1** : les badges d'applications ciblées des Préférences (table Groupes, modales Groupe/Catégorie/Utilisateur) rendaient un texte blanc sur fond blanc — `.badge` Bootstrap impose `color:#fff` et `bg-white` est `!important`. Retrait de `bg-white` sur les 3 sites de rendu et couple fond+texte theme-aware (`--bs-secondary-bg`/`--bs-body-color`) porté par `.pref-grp-app`. Détail : CHANGELOG HUB_base 3.122.1.

## [0.89.27] - 30 novembre 2026

### ⚡ Skill vm-lab : pièges du labo du 30/11 + Recette 2bis
- **`vm-lab` (`.opencode/skills/vm-lab/SKILL.md`)** : cinq pièges capitalisés issus de la validation SSE en labo (groupe docker effectif seulement à la nouvelle session SSH, `hubctl socle build` avant `make sync-env`, slash final sur les collections de l'API Hub, injection via `vm-lab.sh inject` + `wc -c`, piège bash `grep -c … || echo 0`) et Recette 2bis — flux complet éprouvé d'installation parc + app de test dans le labo (séquencement + profile.json minimal).

## [0.89.26] - 30 novembre 2026

### ⚡ Pointeur HUBsocle 2.43.1 + fix harness vm_push_branch
- **HUBsocle → 2.43.1** : réaction aux événements SSE ciblés réparée dans le shell généré — les gardes `force_logout` / `user_permissions_changed` comparaient encore `username` (claim `sub` du JWT) contre des payloads post-refonte qui ne portent plus que `user_id` (assainissement HUB_base 3.122.0). Les apps socle reçoivent les événements mais ne réagissaient plus (pas de logout auto, pas de refresh de token). Détail : CHANGELOG HUBsocle 2.43.1.
- **`scripts/lib/vm-debian12.sh`** : `vm_push_branch` étape 5 sans recours réseau — `git fetch --no-recurse-submodules` du bundle (fin du fetch on-demand des gitlinks anciens, « not our ref ») et `submodule update --no-fetch` (les sous-modules sont déjà posés au bon commit par les bundles). Fix du FAIL `checkout-branch` du harness fresh-install depuis que les SHA de sous-modules locaux ne sont pas poussés sur GitHub ; validé en VM (run 20261130 : 22 PASS / 0 FAIL sur le main local).

## [0.89.25] - 30 novembre 2026

### ⚡ Pointeurs sous-modules : HUB_base 3.122.0 + HUBsocle 2.43.0
- **HUB_base → 3.122.0** : refonte flux SSE — suppression à la source de la télémétrie (audit_updated, active_users_changed, stats_updated, snapshot_*, profiles_updated, users_updated), ciblage serveur des événements personnels (force_logout, user_permissions_changed, user_tags_changed, backup_*, errors_acknowledged), fan-out admins (send_to_admins), assainissement du payload apps_updated, purge front 6 handlers morts + fin du refresh token global, doc contractuelle INTEGRATION.md.
- **HUBsocle → 2.43.0** : fin du refresh token global à l'approbation d'app (re-connexion SSE générale) + mémoïsation de la value du AuthContext (fin des re-renders en cascade).

## [0.89.24] - 30 novembre 2026

### ⚡ Pointeur HUB_base 3.121.0 — grisage des apps offline sur le portail Mes Applications

- `HUB_base` → **3.121.0** : les applications arrêtées ou hors ligne sont de
  nouveau grisées et non cliquables sur le portail « Mes Applications » (état
  runtime `health_status` servi instantanément par `GET /api/apps/` depuis le
  cache health 10 s, badge d'état, toast explicatif au clic, badges
  « X/Y indisponibles » sur les tuiles de groupe, grisage des modales de
  groupe, SSE réaligné). Détail technique : CHANGELOG HUB_base 3.121.0.

---

## [0.89.23] - 29 novembre 2026

### ⚡ Pointeur HUB_base 3.120.0 — garantie images socle du déploiement UI

- `HUB_base` → **3.120.0** : sur une VM cliente sans image socle locale, le
  déploiement UI d'une app fine (35/38 héritent de `FROM
  poulidor/socle-api:${SOCLE_VERSION}`) échouait sans remède exploitable.
  Le pipeline détecte désormais l'image absente PUIS la construit
  localement depuis la copie HUBsocle montée dans hub-api (`SOCLE_HOST_PATH`,
  défaut `../HUBsocle`) — doctrine offline-first inchangée, jamais de pull,
  drift de version refusé avant build (échec nommant les deux versions).
  Ferme le constat pipeline UI vs registre privé du 29/11 ; l'arbitrage
  « publier les images vers un registry » reste une décision mainteneur
  distincte.
- Les resyncs d'apps conservent à gérer la migration de projet compose
  d'une app du parc (renommage de projet `_v2` → nom canonique ; détails
  dans la note projet du 29/11).

## [0.89.22] - 29 novembre 2026

### ⚡ Pointeur HUBsocle 2.42.1 — reconnexion SSE recovery-aware (storm 401)

- `HUBsocle` → **2.42.1** : correctif du storm 401 SSE constaté après un
  redémarrage hub-api (714 échecs 401/h pendant 3 h). Le `onerror` SSE des
  frontends ne replanifie plus la connexion avec le token JWT figé dans la
  closure : chaque reprise re-lecte le token stocké (adoption si roté par un
  autre onglet), refresh AVANT reconnexion s'il est expiré, re-login s'il est
  absent, et retry recovery 30 s tant que le Hub reste injoignable. Le
  refresh proactif pré-expiration gagne un rattrapage 30 s sur échec
  transitoire (le succès silencieux avalait l'échec réseau). La même copie
  fautive avait déjà été corrigée et livrée côté dépôt client (hors périmètre).
- Les apps fines ramassent le fix à leur prochain build (le socle distribue
  ses sources via `@poulidor/hub-socle`) — resynchronisation des apps à
  planifier séparément.

## [0.89.21] - 29 novembre 2026

### ⚡ Pointeur HUBsocle 2.42.0 — shell frontend généré (Header version/dark mode/déconnexion)

- `HUBsocle` → **2.42.0** : l'app générée par `INITIALISE.py` (variantes
  python ET rust) embarque désormais le shell complet — `Header` socle
  (badge version, statut Hub, dark mode persisté, Déconnexion),
  `MessageArchive`, import du contrat CSS des composants socle (§5.7) et
  barre header app-side en tokens `--hub-*` (recette hub-shell HUBCSS).
  Parité avec HUBapp_TEMPLATE_base ; nouveau test de contrat
  `test_generated_front_shell`. Applications du parc resynchronisées dans la foulée
  (0.4.0 / 0.3.0 / 0.12.0 — hors sous-modules).

## [0.89.20] - 29 novembre 2026

### ⚡ Pointeur HUB_base 3.119.0 — « Groupes concernés » dans la modale catégorie

- `HUB_base` → **3.119.0** : la modale d'une préférence mode Droit liste désormais les groupes qui accordent le droit et permet de les lier/détacher avec leurs valeurs (application via les endpoints groupes existants, validation/audit/SSE conservés) ; badge « · M groupes » ; état vide de la modale Groupe clarifié ; test de contrat front étendu, E2E navigateur validé.

## [0.89.19] - 29 novembre 2026

### ⚡ Pointeur HUB_base 3.118.0 — préférence « ignorable » (onboarding optional)

- `HUB_base` → **3.118.0** : nouveau switch admin par catégorie (« Popup de bienvenue : ne pas déclencher ») — une catégorie optionnelle ne déclenche plus la popup d'onboarding (`newcat`/`onboarding`) tout en restant remplissable dans « Mes préférences » ; migration 072 idempotente, garde serveur `mandatory` (plus de popup à vide pour un user ne voyant que des droits), badge « Optionnelle » table admin ; 10 tests nouveaux + test de contrat front étendu ; E2E navigateur validé.

## [0.89.18] - 29 novembre 2026

### ⚡ Pointeur HUB_base 3.117.2 — toggles préférences muets + force R1 après bascule

- `HUB_base` → **3.117.2** : correctif UI préférences — les toggles Libre/Droit et Unique/Multiples de la modale, le sélecteur « Lier une application », la pagination et le tri de l'onglet Utilisateurs étaient muets (convention data-action : valeur passée en `data-arg1` au lieu de `$el` + valeur en `data-arg2`, handlers `(el, val)` recevaient `val=undefined`) ; correctif backend `PATCH /api/tags/categories/{slug}` — la force R1 s'applique désormais sur l'état final d'assignment (bascule Droit→Libre + Unique/★ en une seule sauvegarde) ; tests contrat front + pytest dédié.

## [0.89.17] - 28 novembre 2026

### ⚡ Pointeurs hubctl 0.27.1 + HUB_base 3.117.1 — purge des volumes externes d'atelier

- `hubctl_src` → **0.27.1** : purge des volumes externes `{slug}-ws-*` à la suppression d'atelier (le clone DB créé hors compose s'accumulait — observé en E2E 28/11) ; consolide aussi la purge registre + anti-zombie initialement préparés en 0.27.0 (jamais publiée — un refus de garde OSS sur un autre dépôt avait interrompu la séquence de push) ;
- `HUB_base` → **3.117.1** : parité UI de la purge volumes (`_op_remove`/`_op_ship`, best-effort non bloquant, bilan `🧹`) ; suite 2286 passed ;
- skill `app-workshop-mover` : flux de suppression documenté avec l'étape volumes.

## [0.89.16] - 28 novembre 2026

### ⚡ Cycle atelier sans fantôme — pointeurs hubctl 0.27.0 + HUB_base 3.117.0 + socle 2.41.0
- **pointeurs épinglés (cette release méta)** :
  * `hubctl_src` → 0.27.0 (purge registre CLI + anti-zombie + ship explicite, détail ci-dessous) ;
  * `HUB_base` → 3.117.0 : endpoint interne `DELETE /api/apps/workshop-registry/{ws_slug}` (réseau Docker, garde `is_workshop=True` + suffixe `-ws`, idempotent — même modèle que `/register`) + parité UI (`_op_create` purge fantôme fail-hard, `_op_remove`/`_op_ship` anti-zombie, statut cleanup ≠ déploiement) ; suite 2282 passed ;
  * `HUBsocle` → 2.41.0 : backoff d'enregistrement `15→30→60→120→300 s` (reset au succès) + log 401 de réinscription unique (ERROR une fois, puis DEBUG) ; suite 446 passed.

- **`hubctl` (C1→C4, ce cycle)** : la classe d'incident « atelier recyclé sans
  credentials M2M » (3 270 × 401 `POST /api/apps/register` d'un atelier zombie
  d'une app du parc, diagnostic 28/11/2026) devient impossible côté CLI :
  * **helper `_ws_purge_registry(ws_slug)`** : `DELETE /api/apps/workshop-registry/{ws_slug}`
    (endpoint interne HUB_base, accès réseau Docker — même modèle que `/register`,
    pas de bearer ; timeout 10 s), table de verdicts fermée `ok` / `injoignable` /
    `403-whitelist` / `404-hub-ancien` / `http-<code>`, ne lève jamais ;
  * **suppression** (`_remove_workshop`) : après `down -v`, garde **anti-zombie** par
    **label compose** (`com.docker.compose.project={ws_slug}`, jamais `--filter name=`
    — match sous-chaîne) : `docker stop` de rattrapage puis, si des conteneurs
    subsistent, échec explicite SANS unlink (`.workshop.env` reste la vérité,
    atelier gérable ; état docker inconnu = refus prudent) ; sinon unlink puis
    purge **best-effort** — verdict non-200 → WARNING avec les deux remèdes
    (« purgée automatiquement à la prochaine création de cet atelier ; sinon
    suppression via l'UI Hub »), la purge ne fait JAMAIS échouer une suppression ;
  * **création** (`_create_workshop`) : purge idempotente du fantôme registre en
    tête (après préchecks, avant allocation ports/subnet), verdicts **fail-hard** —
    Hub injoignable → « Hub injoignable », 404 → « Hub trop ancien : endpoint de
    purge absent, mettre à jour HUB_base », 403 → whitelist
    (`APP_WHITELIST_NETWORKS`) nommée ; dry-run sans effet de bord (pas de DELETE) ;
  * **ship** (`_ship_workshop`) : capte le retour de `_remove_workshop` — cleanup
    incomplet → bilan « prod déployée ✓ / suppression d'atelier incomplète —
    atelier conservé pour diagnostic » et retour False (jamais un
    « ✓ Atelier supprimé » trompeur) ; `--close-all` inchangé (compte déjà les False).
- **Docs** : skill `app-workshop-mover` — flux [×] en 5 étapes (DOWN-V → ANTI-Z →
  UNLINK → PURGE), « pourquoi » de l'incident 28/11/2026, Common Mistakes
  (suppression manuelle de `.workshop.env` toujours interdite ; zombie désormais
  auto-détecté ; échec ship ≠ succès prod).
- **Companions (branches dédiées, autres repos)** : HUB_base — endpoint
  `DELETE /api/apps/workshop-registry/{ws_slug}` (`require_direct_entry`, gardes
  `is_workshop` + suffixe `-ws`, cascade SA owner) + parité UI ; HUBsocle — backoff
  d'enregistrement 15→300 s + log 401 unique.
- **Tests** : 16 nouveaux (`test_workshop_purge.py` — verdicts du helper, purge à la
  suppression, anti-zombie label compose, fail-hard création × 3 + log « purge
  fantôme », dry-run, ship cleanup échoué) ; tests atelier existants rendus
  hermétiques (mock de la purge — plus aucun DELETE réel vers le Hub en test).
  Suite hubctl complète : **1084 passed, 7 skipped**.
- NB release : le code vit dans le sous-module Hubctl (branche
  `feat/hubctl-workshop-purge`, base efbd15a) — le pointeur sera épinglé au merge
  via `release-on-main` (bump minor hubctl attendu).

## [0.89.15] - 28 novembre 2026

### ⚡ Pointeur hubctl 0.26.1 — 11 minors des reviews (défense en profondeur)
- **`hubctl` 0.26.0 → 0.26.1** : fixes des minors relevés par les reviews des chantiers
  auto-réparation et désinstallation — wording fetch du doctor porté par constante
  partagée, apps sur branche non-main passées en « pending » (plus de fast-forward
  silencieux d'une branche épinglée), constante stale importée, rotation de
  `history.jsonl` à 1 Mo, merge d'état du daemon gardé par `generated_at`, garde
  `rmtree` pathologique (`/`, `$HOME`, cwd), scan des unités `hubctl-*.bak-*`,
  sonde docker unique (inventaire réutilisé par le garde), bashrc chirurgical incluant
  la ligne vide, mapping flags→niveaux testé, `hubctl-repair.service` gagne
  `After=docker.service` (jamais de `Requires=`). Aucun garde-fou métier modifié.
  Suite complète : 1068 passed, 7 skipped.

## [0.89.14] - 28 novembre 2026

### ⚡ Pointeur hubctl 0.26.0 — auto-désinstallation propre · 🗑️ `install.sh --uninstall`
- **`hubctl` 0.25.0 → 0.26.0** : `hubctl uninstall [--yes] [--force] [--units|--state|--shell]`
  retire la dette système de l'installation par niveaux confirmés — unités systemd
  `hubctl-*` (disable --now + rm + daemon-reload), état `~/.config/hubctl/` (token,
  logs, journal repair), marker shell (`~/.bashrc` + `~/.config/poulidor/`) — avec
  garde-fous : refus si conteneurs Hub actifs (sauf `--force`), **jamais** les volumes
  docker (données), **jamais** `/etc/docker/daemon.json` ; codes de sortie structurés
  (`cancelled`/`failed` — rc 1 sur annulé/échec, aligné `app remove`) ; idempotent.
- **`install.sh --uninstall`** : orchestration complète côté root — confirmation
  explicite (les données/volumes ne sont PAS supprimées, export recommandé), arrêt des
  conteneurs (jamais `-v`), retrait des unités en root (`uninstall_host_services`),
  délégation état/marker à `hubctl uninstall`, rappel de la purge volontaire
  (`scripts/parc-docker-maintenance.sh`). Runner CI GitHub laissé (retrait via son
  propre uninstaller).

## [0.89.13] - 28 novembre 2026

### ⚡ Skills parc : leçons du cycle App Santé 3.112→3.116
- **`release-on-main`** : garde OSS (jamais de nom d'app/client protégé dans le
  CHANGELOG/commits — refus pré-push avec extrait rédigé) ; interdiction des pipes
  masquant un code de sortie à l'étape 4 (`| tail` a déjà masqué un refus de push →
  registre « merged » sans merge réel) ; pointeur de sous-module = SHA complet
  résolu par `rev-parse` + `cat-file -t` côté sous-module + `parc-meta-check`
  (un préfixe collé à la main a déjà créé un drift) ; tête du CHANGELOG variable
  selon les dépôts ; la version cible peut avancer sous vos pieds (sessions
  parallèles).
- **`agent-isolation-git`** : snippet étape 4 durci (`set -e -o pipefail`),
  marquage registre « merged » uniquement après push réussi, ligne de pièges
  ajoutée. Validé par scénario piégé (subagent) : les 4 pièges navigués sans faute.

## [0.89.12] - 28 novembre 2026

### ⚡ Pointeur HUB_base 3.116.1 — fix auto-tag (URL HTTPS explicite)
- **`HUB_base` 3.116.0 → 3.116.1** : l'auto-tag passait par le remote `origin` des
  clones, parfois en SSH alors que le conteneur hub-api n'a pas de binaire ssh →
  tagging sauté. Désormais `repo_url` HTTPS explicite côté deploy, avec conversion
  scp-like → HTTPS en repli. Backend seul, aucune migration.

## [0.89.11] - 28 novembre 2026

### ⚡ Pointeur hubctl 0.25.0 — auto-réparation du parc (repair one-shot, timer 04:30, `/repair/*`)
- **`hubctl` 0.24.0 → 0.25.0** : `hubctl repair [--yes]` applique seul les remèdes sûrs du
  `doctor` — branches locales mergées, submodules sur déploiement (HEAD détaché uniquement),
  apps propres en fast-forward — et laisse les cas ambigus en « pending » (état
  `~/.config/hubctl/repair/state.json` + `history.jsonl`). Jamais de `reset --hard`, jamais
  d'app divergente/sale/atelier, exécution par actions structurées (whitelist, test
  d'injection présent). L'agent update expose `GET /repair/status`, `POST /repair/run`,
  `POST /repair/apply` (port 8778, token atelier) pour le pilotage Hub. Planification
  `hubctl-repair.timer` (04:30, `Persistent=true`, horaire surchargeable via
  `REPAIR_TIMER_ONELINER` dans le `.env` parc), units posées aussi à l'`init`/bootstrap.
  Phase 2 (propositions IA locale Ollama/Granite) à venir. Suite complète : 1041 passed.

## [0.89.10] - 28 novembre 2026

### ⚡ Pointeur HUB_base 3.116.0 — auto-tag sémantique après déploiement
- **`HUB_base` 3.115.0 → 3.116.0** : après chaque déploiement réussi (mise à jour
  directe ou ship atelier→prod), le HUB pose et pousse automatiquement le tag
  `vX.Y.Z` sur le commit déployé — version lue dans le fichier `VERSION` de l'app,
  fallback dernier tag semver + 0.0.1, idempotent (jamais de retag), non bloquant.
  Complète le chip `GH …` des vignettes (3.115.0) : les apps passeront de `GH ?` à
  `GH =` / `GH vX` dès leur première mise à jour. Backend seul, aucune migration.

## [0.89.9] - 28 novembre 2026

### ⚡ Correctif pointeur HUB_base 3.115.0 (SHA complet)
- **`HUB_base`** : le pointeur épinglé par 0.89.8 référençait un SHA erroné (préfixe
  ambigu collé à la main au lieu du SHA complet résolu — `update-index --cacheinfo`
  ne valide pas l'existence de l'objet côté méta). Réépinglé sur le vrai HEAD
  `main` de HUB_base (a32e002aaa32…), contenu du merge 3.115.0 inchangé. Détecté par
  `parc-meta-check`.

## [0.89.8] - 28 novembre 2026

### ⚡ Pointeur HUB_base 3.115.0 — version GitHub sur les vignettes App Santé
- **`HUB_base` 3.114.0 → 3.115.0** : la vue App Santé affiche désormais la **version GitHub à côté de la version du parc** sur chaque vignette — chip à 3 états : ambre `GH vX` (MAJ disponible, avec le bandeau et son bouton « Mettre à jour »), vert `GH =` (à jour), gris `GH ?` (dépôt non configuré ou pas de tag sémantique — le diagnostic devient visible). La détection retombe sur le **dernier tag sémantique** du repo quand il n'y a pas de release GitHub (cas de tous les repos du parc, jusqu'ici 404 silencieux) ; les instances d'atelier (`-ws`) sont exclues du contrôle. Frontend + backend du check, aucune migration.

## [0.89.7] - 28 novembre 2026

### ⚡ Pointeur HUB_base 3.114.0 — clarification de l'auth par token dans la récupération de mot de passe
- **`HUB_base` 3.113.1 → 3.114.0** : la fenêtre « Récupération du mot de passe » s'ouvre désormais directement sur l'onglet **« Code de reset »** (la voie qui fonctionne pour tout le monde, code remis par un administrateur), l'onglet TOTP devient **« Code TOTP (si activé) »** avec des aides explicites — le code d'authentificateur n'existe que si l'auth par token a été activée au préalable —, une aide actionnable s'affiche même en cas d'erreur de saisie, et l'onglet « Authentification par token » de « Changer le mot de passe » explique enfin **à quoi sert l'activation** (réinitialiser soi-même son mot de passe sans administrateur) et ce que l'on fait sans token. Frontend pur (2 fichiers), anti-énumération inchangée, suite hôte 2242 passed, parcours navigateur des deux modales vérifié.

## [0.89.4] - 28 novembre 2026

### ⚡ Pointeur HUB_base 3.112.0 — bandeaux MAJ + activité sur les vignettes App Santé
- **`HUB_base` 3.111.0 → 3.112.0** : la vue App Santé affiche maintenant un **bandeau ambre « ⬆ MAJ DISPONIBLE · vX → vY » avec bouton « Mettre à jour »** directement sur la vignette (plus besoin du menu ⋯), et un **bandeau bleu d'activité en direct** (démarrage/arrêt/redémarrage, mise à jour avec étape courante type « Build des images 3/5 » + barre de progression, création/màj/suppression d'atelier, déploiement de branche). Détection des MAJ parallélisée (concurrence 5 — le badge n'apparaît plus en retard), correction de l'absence d'indicateur pendant une MAJ (refs mortes `updateBtn_`), version du footer masquée quand le bandeau la montre déjà, cache-busting `?v=3.112.0` sur tous les assets (cache navigateur à 7 jours). Frontend pur : aucun changement backend, aucune migration.

## [0.89.3] - 28 novembre 2026

### ⚡ Pointeur HUB_base 3.111.0 — alertes admin : brute-force par identité + recalibrage anti-spam
- **`HUB_base` 3.110.0 → 3.111.0** : les admins ne sont plus spammés par les warnings « Échecs d'authentification en rafale » (seuil global 20→150 / 10 min) et « Pic d'erreurs Hub » (30→200 / 10 min) — le bruit normal d'un parc ~150 users (20 échecs/1 h, 37 erreurs/10 min) ne déclenche plus rien. Nouvelle détection **brute-force par identité en priorité Urgente** nommant le coupable : login visé (`audit_logs` login_failed groupé par target, ≥10/60 s — attrape les attaques multi-IP distribuées), IP source (401+429 cumulés sur `/api/auth/login`, ≥15/60 s — marteau-pilon mono-IP, deeplink Audit filtré sur l'IP) et service account M2M (`attempted_client_id` sur `/api/auth/token`, ≥15/60 s) ; cooldown indépendant par coupable, tout ajustable via `ALERT_BF_*`. Rate limiters et frontend inchangés, aucune migration.
## ## [0.89.2] - 27 novembre 2026

### ⚡ Pointeur HUB_base 3.110.0 — routage générique, retrait du bloc app-spécifique codé en dur
- **`HUB_base` 3.109.0 → 3.110.0** : retrait du bloc app-spécifique codé en dur du Hub (variable de domaine historique, vhost nginx dédié, script de rendu, bootstrap du cert, tests associés — ~600 lignes) : zéro code app-spécifique dans le Hub. Le routage par noms gagne le **certificat TLS dédié** pour tout service routé dont le `dns_name` est hors zone (`routed_service`, émission idempotente par la CA interne à la publication ; wildcard `*.<zone>` inchangé pour les entrées in zone). Un domaine public externe se déclare désormais dans la vue admin **Routage** comme service routé — voir `docs/ops/mise-a-jour.md`, étape 4 (migration post-upgrade) ; une variable de domaine résiduelle dans un `.env` devient sans effet.
- **Docs** : consigne OSS de `docs/ops/mise-a-jour.md` réécrite (la variable historique n'existe plus ; procédure zone DNS + service routé + cert auto-émis, via UI admin ou `PUT /api/routing/zone` + `POST /api/routing/services`).
## [0.89.1] - 27 novembre 2026

### ⚡ Pointeur HUB_base 3.109.0 — groupes d'utilisateurs et droits métiers dans le jeton
- **`HUB_base` 3.108.2 → 3.109.0** : droits métiers (préférences attribuées par les administrateurs, invisibles pour les utilisateurs) et groupes d'utilisateurs (tag + droits + membres) gérés dans la page Préférences du Hub et transmis aux applications dans le claim `tags` du jeton de login (`hub:groupes` pour les tags de groupes). Durcissement de `GET /api/tags/user/{username}` (soi-même / admin / compte de service) ; audit des préférences, droits et groupes. Migration Hub 071 (appliquée automatiquement au démarrage).
## [0.89.0] - 27 novembre 2026

### ⚡ Retrait du système seed (non utilisé) — pointeurs hubctl 0.24.0 + HUB_base 3.108.2
- **`hubctl` 0.23.2 → 0.24.0** : retrait de `./hubctl seed`, `seed export` et de la variante `app install <seed.yaml>` (non utilisés, remplacés par `app install <url1> <url2> …` — dépendances résolues au registre du Hub seul). **Ajout : `hubctl app remove <slug>`** (backup tar.gz + `compose down -v` + retrait du dossier, confirmation/`--yes`/`--dry-run`) — le seul filet est le backup, les volumes sont détruits. 16 tests dédiés, suite complète 1001 verts. pyproject resynchronisé (désynchro héritée 0.22.2).
- **`HUB_base` 3.108.1 → 3.108.2** : GUIDE_INSTALLATION sans l'option seed YAML (doc seule).
- Docs : guide-parc (§ seed supprimé, reprise de flotte = `app install` multi-URLs, suppression d'app = `app remove`), guide-hub (usage sans seed, page « Supprimer une app » réécrite sur le contrat réel), cheatsheet banc, seed-apps.yaml + export supprimés.
- Reprise de flotte après perte d'APPS/ : `./hubctl app install <url1> <url2> …` (les URLs viennent du registre du Hub ou des dépôts).
## [0.88.18] - 27 novembre 2026

### ⚡ Pointeurs hubctl 0.23.2 + HUBsocle 2.40.4 — plancher compose ≥ 5.7.0 (docker 29)
- **`hubctl` 0.23.1 → 0.23.2** : `doctor` et le précheck d'`hubctl app install` détectent le combo bloquant compose < 5.7.0 + buildx ≥ 0.37.2 (entitlements fs.read — CVE-2026-93325) : ⚠ + remède « upgrade docker-compose-plugin » ; info ℹ préventive sinon ; docker absent = silencieux. 16 tests.
- **`install.sh`** : contrôle du plancher compose ≥ 5.7.0 en fin de phase Docker — upgrade automatique par la voie installée (repo Docker ou Debian), sinon blocage explicite avant toute configuration. L'install fraîche ne peut plus tomber dans la fenêtre.
- **`HUBsocle` 2.40.3 → 2.40.4** : note REFERENCE-APP-FINE §5 (plancher toolchain du build frontend d'app fine).
- guide-hub : callout compose ≥ 5.7 dans make.html. Cadrage complet : docs/superpowers/specs/2026-11-27-cadrage-apps-fines-docker29.md.
## [0.88.17] - 27 novembre 2026

### ⚡ Restes « installation sans friction » : docs réécrites, install silencieuse, UI mises à jour honnête
- **`hubctl` 0.22.2 → 0.23.1** : la page « Mises à jour » de l'UI ne marque plus HUB_base « à mettre à jour » sur un déploiement entre deux releases du méta (nouveau champ `deployment`, lecture alignée sur `doctor` — l'avance sur origin/main devient une information ℹ, plus un faux warning) ; `hubctl app install` n'affiche plus la rafale Extracting/Pulling (`COMPOSE_PROGRESS=quiet`, erreurs préservées) ; verrouillage de tests du complément « unités re-rendues par `update hub ».
- **`HUB_base` 3.108.0 → 3.108.1** : badge info « N commit(s) d'avance — en attente de release du méta » au lieu du warning trompeur ; `docs/GUIDE_INSTALLATION.md` réécrite sur le parcours réel (`sudo ./install.sh`, `hubctl app install`, approbation UI, certificat CA) — BOOTSTRAP_TOKEN et PKI manuelle supprimés.
- **`HUBsocle` 2.40.2 → 2.40.3** : builds apt silencieux (`ENV DEBIAN_FRONTEND=noninteractive` dans les deux stages de l'image api + template Rust d'INITIALISE) — 27 lignes `debconf:` → 0 au build du socle.
- **Docs guide-hub réécrites** : « Ajouter une app » distingue enfin installer (`hubctl app install` — voie reine) de créer (template/INITIALISE socle/assistant IA) ; seed documenté en simple liste d'URLs ; usage hubctl complet (18 sous-commandes) ; 5 pages retouchées (« INITIALISE v2 à venir » supprimé).
- **Labo** : `vm_push_branch` retape l'origin des sous-modules sur `.gitmodules` après le transfert (plus de ℹ « fetch impossible » sur un chemin de bundle mort) et peut retyper l'origin du méta ; harnais étendu (13 cas).
## [0.88.16] - 27 novembre 2026

### ⚡ Pointeur hubctl 0.22.2 — les unités hôtes suivent les montées de version
- **`hubctl` 0.23.0 → 0.22.2 (complément 0.23.0)** : `./hubctl update hub` re-rend et
  re-pose les unités système hubctl-atelier / hubctl-update quand le gabarit change —
  plus d'unit périmée après une montée de version (retour utilisateur du 27/11).
- `hubctl init` crée le dossier du coffre avant le service atelier (le service ne
  boucle plus en 226/NAMESPACE sur un déploiement neuf — verdict VM).
- `app install` : dépendance absente = avertissement + app autonome (plus de
  `seed-apps.yaml` dans la mise en place) ; `depends_on: []` du gabarit silencieux ;
  sans coffre encore créé : information.
- Lot validé en VM : installation neuve sans erreur, deux services hôtes actifs dès le
  premier démarrage, `hubctl app install` d'une app du gabarit, approuvée, certificat
  de la CA du Hub en service.
## [0.88.15] - 27 novembre 2026

### ⚡ Pointeur hubctl 0.23.0 — une dépendance absente ne bloque plus l'installation d'app
- **`hubctl` 0.22.1 → 0.23.0** : retour utilisateur — pour la mise en place d'un Hub, `hubctl
  app install` doit fonctionner même quand les apps déclarées dans `depends.yaml` ne sont pas
  encore présentes. Dépendance absente du registre du Hub → avertissement explicite et l'app
  s'installe seule ; plus aucune consultation de `seed-apps.yaml` (outil de reprise d'une
  flotte sauvegardée, hors mise en place). `seed` garde son rôle de reprise, inchangé.
- README : « Installer une application » aligné (autonomie des dépendances).
- Pointeur hubctl uniquement ; HUB_base reste à 3.108.0.

## [0.88.14] - 26 novembre 2026

### 🐛 install.sh : les services hôtes sont rendus depuis le gabarit, plus depuis un cache
- Verdict VM d'une montée de version : `install_host_service` préférait l'unit rendue en cache
  par `hubctl init` (`packaging/.rendered/`), cache non re-rendu à la montée de version — il
  déclarait le service atelier « déjà à jour » alors que l'unit posée était l'ancienne.
- L'installeur calcule lui-même la passerelle docker0 et rend le gabarit ; le cache n'est
  qu'un repli. Passerelle indéterminable sans repli : refus explicite, rien posé (le rendu
  produisait auparavant une unit `--host` vide).
- `scripts/tests/test_install_sh.sh` : 12 cas, hermétiques au Docker du poste.

## [0.88.13] - 26 novembre 2026

### ⚡ Pointeur hubctl 0.22.1 — validation VM d'une installation neuve (phases 1 à 4)
- **`hubctl` 0.22.0 → 0.22.1**. Lot validé de bout en bout sur VM vierge avec ce méta : installation
  sans erreur ni bruit (zéro ✗, zéro debconf, aucun prompt, les deux services hôtes posés,
  guidance en 4 étapes), reprise sans `--force`, puis **`./hubctl app install <dépôt>`** : clone,
  socle construit automatiquement, app pré-créée approuvée, démarrage, certificat signé par la
  CA du Hub en service (HTTPS 200 sous vérification stricte) — une commande.
- Correctifs issus de cette validation : `hubctl-atelier` démarré en boucle sur tout déploiement
  neuf (dossier du coffre absent → 226/NAMESPACE) ; `doctor` ne signe plus une configuration
  comme « non appliquée » après un `restart` ; `app install` sans avertissement sur le
  `depends.yaml` du gabarit ni sur l'absence de coffre.

## [0.88.12] - 26 novembre 2026

### ⚡ Installation sans friction (phases 2, 3 et 4) : `hubctl app install`, publication scriptée, outillage lab
- **`hubctl` 0.21.0 → 0.22.0** : nouvelle commande **`hubctl app install <url-git>`** — clone, dépendances
  d'abord (`depends.yaml`), `.env` avec secrets par défaut neutralisés, images et contexte de build
  du socle garantis, `sync-env`, build, app pré-créée approuvée au Hub (mot de passe admin :
  `HUBCTL_ADMIN_PASSWORD`, puis `.env`, puis saisie masquée ; sans mot de passe l'app reste « en
  attente »), démarrage, certificat de la CA du Hub, résumé avec l'URL. Budgets de premier
  démarrage 1800 / 600 / 300 s. Menu PROD (touche 5). 981 tests verts.
- **`HUB_base` 3.107.2 → 3.108.0** : précheck « image socle » dans le pipeline de déploiement —
  l'image manquante est nommée avec son remède (`./hubctl socle build`) avant tout build, au lieu
  d'un échec muet plus loin.
- **`install.sh`** : 4e étape de la guidance de fin — « installer une application :
  `./hubctl app install <url-git-du-depot>` » (annoncée maintenant qu'elle existe).
- **README** : section « Installer une application » ; bloc « Installer » sans no-op ;
  rechargement du `.env` par `./hubctl restart` ; note `doctor` honnête ; bloc « Mettre à jour »
  avec `./hubctl update hub` (débloqué en 0.21.0 sur un déploiement).
- **`scripts/publish-public.sh`** : publication privée → publique idempotente et testée
  (`scripts/tests/test_publish_public.sh`, 25 mutations tuées). Sans `--yes` : dry-run qui
  vérifie tout (commits étrangers, garde OSS en fail-closed, adaptation du méta régénérée dans un
  worktree jetable) sans rien pousser ; `--verify` : clone anonyme de contrôle. Remplace la
  routine manuelle du runbook.
- **Outillage lab** : `vm_push_branch` bundle TOUS les sous-modules (découverte dans
  `.gitmodules` — HUBsocle était oublié) et amorce `~/POULIDOR` sur une VM neuve ; les échecs
  remontent au lieu d'être avalés (`scripts/tests/test_vm_push_branch.sh`, commandes « VM »
  réellement exécutées en local). Harnais `test-fresh-install.sh` : check `app-frontend` en
  HTTPS (le gabarit est HTTPS par défaut), clone de l'org publique par défaut (`--private`
  pour l'org privée).

## [0.88.11] - 26 novembre 2026

### ⚡ Installation sans friction (phase 1, réellement) : install.sh + hubctl 0.21.0 + HUB_base 3.107.2
- **Correction de l'entrée 0.88.10** : le volet `install.sh` qu'elle décrit n'était PAS sur `main`
  — la branche avait été « mergée » depuis `origin/…` sans être poussée au préalable (merge
  « déjà à jour », non vérifié). Seul le pointeur hubctl y était. Constaté par la validation VM
  du lot ; le volet arrive ici, complété, et les merges sont désormais vérifiés (2 parents,
  contenu contrôlé) avant tout push.
- **`install.sh`** : runner CI GitHub en **opt-in** (`--runner` ; plus aucun prompt ni résolution
  d'origin par défaut — le message citait `GITHUB_TOKEN`, la variable lue est `GH_PAT` ;
  `--no-runner` reste accepté) ; `DEBIAN_FRONTEND=noninteractive` ; « Prochaines étapes » réduit
  à ce qui existe (URL, mot de passe admin, CA du Hub) ; **l'installeur pose les deux services
  hôtes** (`hubctl-atelier` ET `hubctl-update` — ce dernier n'était installé par personne : le
  cockpit Admin restait sur « Relance automatique suspendue ») via `install_host_service`
  (préfère l'unit rendue par `hubctl init`, refuse tout placeholder non substitué) ; il signale
  sa présence par `HUBCTL_INSTALLER=1` (plus de rappel « à lancer à la main » dans ce flux) ;
  home utilisateur par `getent`. Fonctions dans `scripts/lib/install-lib.sh`, 10 cas de test.
- **`hubctl` 0.20.8 → 0.21.0** : `doctor` honnête sur un déploiement (plus de ✗ sur un clone
  frais : « mise à jour disponible » est une ℹ, `--fix` idempotent, remède « méta d'abord ») ;
  `update hub` non bloqué par les informations ; nouvelle commande **`hubctl restart`**
  (recreate — recharge le `.env`) ; ℹ si un `.env` modifié n'est pas appliqué ; `init --help`
  dit la reprise ; plus de rappel manuel des services hôtes sous l'installeur. 821 tests verts.
- **`HUB_base` 3.107.1 → 3.107.2** : `DEBIAN_FRONTEND=noninteractive` dans le `Dockerfile` du
  Hub (18 lignes de bruit debconf au premier boot).

## [0.88.10] - 26 novembre 2026

### ⚡ Installation sans friction (phase 1) : install.sh idempotent et silencieux + hubctl 0.20.8
- **`install.sh`** : runner CI GitHub en **opt-in** (`--runner` ; par défaut plus aucun prompt
  ni résolution d'origin — le message citait `GITHUB_TOKEN`, la variable lue est `GH_PAT` ;
  `--no-runner` reste accepté) ; `DEBIAN_FRONTEND=noninteractive` (fin du bruit debconf sans
  TTY) ; « Prochaines étapes » réduit à ce qui existe — URL, changement du mot de passe admin,
  CA du Hub (`GET /api/pki/ca.crt`) — au lieu d'un menu hubctl inexistant et d'un assistant
  IA que rien n'installe. Fonctions extraites dans `scripts/lib/install-lib.sh`, verrouillées
  par `scripts/tests/test_install_sh.sh` (5 cas). README : `sudo ./install.sh` sans flag.
- **`hubctl` 0.20.7 → 0.20.8** : `hubctl init` est relançable sans risque — si le `.env`
  existe déjà il **reprend** (rien n'est régénéré, aucun prompt même avec TTY, `up-prod` +
  health) ; `--force` régénère après un avertissement explicite. `install.sh` relancé Hub
  arrêté ne sort plus en « ✗ L'initialisation du Hub a échoué ». 784 tests verts.
## [0.88.9] - 26 novembre 2026

### ⚡ Pointeurs alignés sur les têtes des composants : HUBCSS 0.3.8, HUBsocle 2.40.2, hub-mcp 0.16.4
- Releases déjà publiées de chaque composant (README publics, URLs `poulidor-hub`), dont
  le pointeur méta n'avait pas suivi : **`HUBCSS` 0.3.7 → 0.3.8**, **`HUBsocle` 2.40.1 →
  2.40.2**, **`hub-mcp` 0.16.3 → 0.16.4**. Aucun changement fonctionnel.
- Conséquence visée : sur un clone frais, les gitlinks du méta pointent exactement sur les
  têtes `main` des composants — `hubctl doctor` ne signale plus de « retard sur
  origin/main » tant que les composants n'ont pas avancé (préalable à la publication
  publique, plan « installation sans friction » phase 0).
## [0.88.8] - 26 novembre 2026

### ⚡ Pointeur hubctl 0.20.7 (le premier boot ne doit plus échouer à 120 s)
- **`hubctl` 0.20.6 → 0.20.7** : E2E VM 26/11 (×2) — sur VM 2 vCPU, le 1ᵉʳ
  `make up-prod` de `hubctl init` build les images Hub (> 120 s) et le défaut
  générique tuait le build → « ✗ Échec du build/démarrage » pour le nouvel
  utilisateur, pile saine derrière.
  `hub_make` applique désormais un budget généreux (1800 s,
  `HUBCTL_BUILD_TIMEOUT`) aux cibles de build ; health check d'init à 600 s
  (`HUBCTL_HEALTH_TIMEOUT`) ; timeout de build → guidance actionable
  (« Relancez ./hubctl init : il convergera »). 775 tests verts.
## [0.88.7] - 26 novembre 2026

### ⚡ Pointeur HUB_base 3.107.1 (fix 409 auto-bloquant sur ports souhaités)
- **`HUB_base` 3.107.0 → 3.107.1** : bug E2E VM du 26/11 — le scan flotte
  (`fleet_env_scan_enabled=true` par défaut) comptait le `.env` de l'app demanderesse
  parmi les ports occupés : `allocate-ports` rejetait en **409 ses propres ports
  souhaités** (table vide au moment du refus), cassant `make sync-env` sur tout
  fresh-install. `read_env_claims_by_slug()` + `fleet_env_occupied(exclude_slug=…)` :
  le claim du demandeur est exclu dans le chemin desired uniquement (chemin historique
  inchangé, claims des autres apps toujours bloquants). 48 + 137 tests verts.
- Pointeur méta du gabarit inchangé (2.40.4, déjà en 0.88.6).
## [0.88.6] - 26 novembre 2026

### ⚡ Pointeurs : HUB_base 3.107.0 + gabarit 2.40.4 (réconciliation sync-env)
- **`HUB_base` 3.106.2 → 3.107.0** : `POST /api/apps/allocate-ports` accepte des ports
  souhaités optionnels (`api_port`/`frontend_port`) — enregistrement exact des ports figés
  par le sync-env des apps, `PortAllocationConflict` → 409 explicite, rétro-compatible
  (2134 tests verts).
- **`HUBapp_TEMPLATE_base` 2.40.3 → 2.40.4** : le pré-vol `make sync-env` consulte le Hub
  même quand les ports sont figés (fin de l'allocation locale 10.220.0.0/16, dernier recours
  uniquement), subnet depuis le pool Hub `10.50.0.0/16`, dégradation gracieuse sur Hub
  ancien (45 tests verts). Corrige le signalement du 26/11 (« sync-env ne prend pas en
  compte les numéros de port ni la plage ») ; le « buildID » cité n'existe nulle part dans
  le parc (aucun champ build_id : Hub, template, Makefile) — évolution à cadrer à part.
- Ces pointeurs portent aussi les mises à jour README des dépôts composants fusionnées
  aujourd'hui (fix/readme-public).
## [0.88.5] - 26 novembre 2026
### ⚡ README public : installation de zéro validée en VM + captures d'écran
- **Section « Aperçu »** : 4 captures d'une installation de zéro (VM Debian 12, labo `oss-readme`) —
  login SSO, portail « Mes Applications », cockpit d'administration, registre des apps.
- **Bloc installation corrigé après test verbatim en VM** (chaque étape sensible échouait sur serveur neuf) :
  - `sudo ./install.sh --no-runner` (racine) remplace `cd HUB_base && sudo ./install.sh` : seul
    l'installateur racine installe Docker et génère `HUB_base/.env` (57 clés : admin, JWT, OIDC, PKI,
    ports, whitelist) ; `HUB_base/install.sh` exige Docker préinstallé et sortait en erreur immédiate.
  - étape `cp .env.example .env` supprimée : le fichier n'existe pas au méta-racine et aucun code
    n'y lit de `.env` ; la configuration vit dans `HUB_base/.env` (recreate `hub-api` après édition,
    un `restart` ne recharge pas le `.env`).
  - `bash hub.sh up-prod` → `./hubctl start prod` (hub.sh n'a pas de sous-commande `up-prod`),
    dans « Installer un déploiement complet » et « Mettre à jour un déploiement ».
  - note `doctor` : décalage informatif des pointeurs de sous-modules sur clone public.
- **Badges README** : retour aux versions réelles des composants pinnées (HUB 3.106.2, HUBsocle
  2.40.2, template 2.40.3, HUBCSS 0.3.8, hubctl 0.20.6, hub-mcp 0.16.4) au lieu de la version
  méta uniforme (0.88.4 partout) qui faisait perdre l'information.
- **`scripts/sync-parc-version.sh`** : le bump n'écrase plus tous les badges README (sed global) —
  ancre sur la ligne « **POULIDOR** (ce dépôt) » uniquement ; `--check` aligné.
- guide-hub : version affichée resynchronisée (`guide.js`, footers `data-parc-version`).

## [0.88.4] - 26 novembre 2026
### ⚡ README public du méta créé
- Création du README à la racine : présentation du parc open source, tableau des sept
  dépôts publics (poulidor-hub) avec versions, installation d'un déploiement complet
  (clone méta + upstream/origin + .env + APPS + install.sh), mise à jour d'un déploiement
  (fetch upstream + ff-only + sous-modules — le dépôt public étant en lecture seule pour
  les clients), documentation et licences (AGPLv3 / MIT).
## [0.88.3] - 26 novembre 2026
### ⚡ .gitleaksignore régénéré sur l'histoire réécrite
- Les empreintes gitleaks intègrent les sha de commits : après la réécriture d'historique
  (T6), les 16 empreintes d'ignorance des fixtures ne correspondaient plus. Régénération
  complète (1 fixture de référence : `scripts/test_flux_complet.sh`), vérification :
  0 finding sur `--all --full-history`.
## [0.88.2] - 26 novembre 2026
### ⚡ garde d'identité : le committer générique des fusions web est autorisé
- `scripts/hooks/allowed-authors.txt` : ajout de `^noreply@github\.com$` — l'identité
  de committer des fusions faites via l'interface GitHub (présente dans l'historique
  réécrit) ; aucun auteur n'utilise cette adresse. `check-author.sh` n'aurait jamais
  refusé de commit réel (aucun nouveau commit n'utilise cette adresse) : c'est la
  cohérence de la liste avec l'historique qui est rétablie avant l'installation des hooks.
## [0.88.1] - 26 novembre 2026
### ⚡ migration-oss.sh : les sous-modules initialisés ne bloquent plus la migration
- **Symptôme** : un déploiement client réel (sous-modules initialisés — le cas général,
  les applications tournent) voyait l'étape 3/5 échouer sur « could not get a repository
  handle » : le déplacement du `.git` (étape 1/5) laissait les `.git` internes des
  sous-modules pointer dans le vide.
- **Fix** : `git submodule deinit --all --force` avant le déplacement — le working tree
  d'un sous-module est re-cloné à l'étape 3/5 et les données client (`.env`, `APPS/`…)
  sont hors sous-modules, rien n'est perdu. Les deux essais du banc (HTTPS et clé de
  déploiement SSH) passent avec sous-modules initialisés.
- **Banc étendu** : le scénario testé est désormais celui d'un vrai client — méta ancien
  avec `.gitmodules` et gitlinks, déploiements à sous-modules initialisés.
## [0.88.0] - 25 novembre 2026
### ⚡ Neutralisation open source de l'arbre — valeurs d'exemple, HTTPS absolu, garde étendue, captures neutres
- **Arbre du méta** : valeurs réelles (adresses IP, noms d'hôtes, identifiants de clients,
  noms d'applications et d'outils privés) remplacées par des valeurs d'exemple ;
  `.gitmodules`/`manifest.json` en HTTPS absolu ; `opencode.json` passe à `share: disabled` ;
  une sauvegarde suivie quitte l'arbre ; 7 captures refaites sur banc neutre (noms d'exemple).
- **Garde** : `scripts/oss-guard.sh` (scan insensible à la casse des motifs interdits, examen
  des chemins et des messages, exceptions par `.oss-guard-allow`) ; workflow `oss-guard.yml`
  réécrit (motifs servis par la variable de dépôt `OSS_FORBIDDEN_PATTERNS`) ;
  `scripts/lib/url-scheme.sh` ; `scripts/migration-oss.sh` (surcharge `submodule.<nom>.url`
  en SSH pour les déploiements par clé de déploiement) + banc de test.
- **Pointeurs** : HUB_base 3.106.0, HUBsocle 2.40.1, HUBapp_TEMPLATE_base 2.40.2,
  hubctl_src 0.20.5, hub-mcp 0.16.3 — passe de neutralisation « valeurs d'exemple »
  dans les cinq sous-modules.
## [0.87.0] - 25 novembre 2026

### ⚡ Filet de sécurité du dépôt — hooks bloquants, garde d'identité, garde des valeurs interdites

- **Hook de commit (`scripts/hooks/pre-commit-gitleaks.sh`)** : le commit est refusé quand
  `gitleaks` est absent du poste, au lieu de passer en silence (contournement explicite :
  `GITLEAKS_SKIP=1`). Appel à gitleaks corrigé pour la 8.30.1 (l'option `-q` n'existe plus
  et faisait croire à un secret).
- **Installateur (`scripts/hooks/install-hooks.sh [--all]`)** : idempotent, il chaîne son
  bloc derrière un hook existant sans jamais l'écraser (l'ancienne version écrasait un hook
  déjà chaîné quand on la relançait), refuse sept situations à risque avant toute écriture,
  et avec `--all` couvre le méta et ses 6 sous-modules.
- **Garde d'identité (`scripts/hooks/check-author.sh` + `allowed-authors.txt`)** : un commit
  signé avec une adresse non autorisée est refusé (`OSS_AUTHOR_SKIP=1` pour passer outre).
- **Garde des valeurs interdites (`scripts/oss-guard.sh`, `scripts/hooks/pre-push-oss-guard.sh`)** :
  `scan-tree` et `scan-range` cherchent des motifs lus dans un fichier local, hors dépôt
  (`~/.config/poulidor/oss-forbidden.txt` par défaut, jamais affiché) ; le hook `pre-push`
  refuse un push qui apporte une valeur interdite dans un fichier suivi, un chemin ajouté
  ou un message de commit.
- **Faux positifs de référence** : `.gitleaksignore` (1 empreinte de fixture de test) ;
  `gitleaks git --log-opts="main --full-history"` rend 0 finding. Les empreintes contiennent
  le sha du commit : à régénérer après toute réécriture d'historique.
- **Tests** : `scripts/tests/test_pre_commit_gitleaks.sh`, `test_install_hooks.sh`,
  `test_check_author.sh`, `test_oss_guard.sh` — fixtures temporaires, avec de vrais
  `git commit` et `git push` sur des dépôts locaux.

- **Pointeurs** | `HUB_base` → **3.105.1** (filet de sécurité du dépôt : hook gitleaks bloquant, `.gitleaksignore`).

## [0.86.6] - 25 novembre 2026

### ⚡ Pointeur template 2.40.1 — Makefile : compose relit `.env` à chaud (fin du build sur la version de socle précédente)

- Pointeur sous-module `HUBapp_TEMPLATE_base` : bdadcfba → 8a855864 (release 2.40.1, patch).
- Contenu : à chaque montée de socle, `make build` construisait l'API sur
  `poulidor/socle-api:<version précédente>` alors que `sync-env` venait d'aligner
  `APP_SOCLE_VERSION` — il fallait lancer le build deux fois. Cause racine :
  `include .env` + `export` figent les valeurs au parsing de make, `sync-env`
  réécrit le `.env` pendant la même invocation, et l'environnement exporté
  (périmé) prime sur le `.env` pour l'interpolation compose. Même classe que le
  contournement hubctl 0.25.1 sur `FRONTEND_HTTPS_PORT`.
- Correctif dans le template : `COMPOSE`/`COMPOSE_DEV` retirent de l'environnement
  de compose les clés du `.env` (format canonique `CLE=…`), qui relit alors le
  fichier à chaud. Couvre aussi le régime « clés d'allocation vides »
  (`API_PORT=`, `APP_SUBNET=` → « APP_SUBNET manquant » au build). Inchangé :
  surcharge `make … CLE=valeur`, configuration du CLI et de compose
  (`COMPOSE_*`, `DOCKER_*`), export des autres recettes.
- Tests : 11 tests de régression exécutent le vrai Makefile (rouge sur 2.40.0) ;
  vrai `docker compose build` vérifié.
- **Apps existantes non couvertes** : les 38 Makefiles d'apps portent le bloc
  `include .env` + `export` et le même défaut. Le Makefile n'est pas en
  remplacement automatique (`migrate-app-template`, B.2 : comparer et fusionner) :
  le correctif n'atteint une app qu'à sa prochaine migration template. D'ici là,
  un `make build` doit être relancé après une montée de socle.

## [0.86.5] - 25 novembre 2026

### ⚡ Pointeur HUB_base 3.105.0 — sécurité : inscription des applications fermée à toute entrée publique, jeton du propriétaire requis

- Pointeur sous-module `HUB_base` : 8dd5ad16 → e19b3444 (release 3.105.0, minor).
- Contenu : correctifs de sécurité du Hub sur l'inscription des applications —
  - les cinq routes d'inscription sont refusées par toute entrée publique, celle du Hub
    comme celle des applications (dont les frontaux proxifient `/hub/`) : blocs nginx et
    garde côté Hub indépendante de la configuration nginx ;
  - réinscrire une application existante exige le jeton de son compte de service
    propriétaire (règle jusqu'ici réservée au mode `enforced`) ; le compte propriétaire
    suit le nom de l'application ; le partage et la spécification OpenAPI exigent aussi
    un jeton ;
  - une application non approuvée n'est plus publiée par le routage ; l'approbation et
    le rejet le republient ;
  - la suite de tests du Hub est devenue déterministe (course du limiteur de statistiques SSE).
- Branches fusionnées dans `HUB_base` : `fix/tests-orphan-stats-task`, `fix/entry-public-closed`,
  `fix/register-owner-token`, `fix/routing-pending-apps` (intégration `secu/inscription-integration`).
- Aucun autre pointeur ne bouge (HUBsocle, HUBapp_TEMPLATE_base, HUBCSS, Hubctl, hub-mcp).
- **Avant de mettre à jour un serveur** : cette version requiert un socle d'application 2.36.0 ou
  plus récent. Relever, dans l'audit du Hub, les applications dont la dernière ré-inscription
  sans jeton a abouti par réparation (`legacy_reregistration`) : elles recevront désormais 401
  et demandent le parcours de récupération (`HUB_base/docs/GUIDE_INSTALLATION.md`).
- **Limite connue** : le compte de service d'une application est identifié par son nom ; une
  application homonyme d'un service partagé, une fois approuvée, peut se faire passer pour lui.
  Un lien de propriété explicite est au programme d'un chantier dédié.

---
## [0.86.4] - 25 novembre 2026

### ⚡ Pointeur HUB_base 3.104.3 — sécurité : jeton GitHub non journalisé ni diffusé, hôte des applications validé

- Pointeur sous-module `HUB_base` : d7fca418 → 8dd5ad16 (release 3.104.3, patch).
- Contenu : deux correctifs de sécurité du Hub —
  - la valeur d'un réglage sensible (jeton GitHub) n'est plus journalisée en clair
    ni diffusée par SSE à tous les utilisateurs connectés ; la vérification TLS est
    réactivée sur les cinq appels vers l'API GitHub ;
  - l'hôte déclaré par une application (`custom_host`, allocation de ports) passe par
    un validateur unique (422 si mal formé), et une `proxy_pass` non conforme ne produit
    plus de vhost dans la configuration nginx générée.
- Branches fusionnées dans `HUB_base` : `fix/settings-secret-leak`, `fix/routing-host-injection`.
- Aucun autre pointeur ne bouge (HUBsocle, HUBapp_TEMPLATE_base, HUBCSS, Hubctl, hub-mcp).
- **Action après mise à jour** : faire tourner le jeton d'accès GitHub, qui a pu être
  journalisé ou diffusé avant cette version.

---
## [0.86.3] - 24 novembre 2026

### ⚡ Pointeur HUB_base 3.104.2 — launcher : chip « Désactivées », apps désactivées masquées par défaut

- Pointeur sous-module `HUB_base` : 1f38bf52 → d7fca418 (release 3.104.2, patch).
- Contenu : le launcher « Mes Applications » masque désormais les 22 apps
  désactivées (`is_active=false`, cartes grisées « En maintenance ») par
  défaut — la vue principale ne montre que les apps utilisables. Chip
  « Désactivées » dans la barre de filtres pour les afficher à la demande
  (préférence mémorisée).

---
## [0.86.2] - 24 novembre 2026

### ⚡ Pointeur HUB_base 3.104.1 — vue santé : périmètre du rendu d'attente aligné sur /apps/health

- Pointeur sous-module `HUB_base` : 1f38bf52 (release 3.104.1, patch, au-dessus
  de 3.104.0 « register idempotent M2M » de la session parallèle).
- Contenu : fix du flash au chargement de la vue santé — la vague d'attente
  (`GET /apps/all`) filtre désormais sur le même périmètre que le sondage
  (`is_active && !is_unmanaged`) : plus d'affichage de 37 apps qui se réduisaient
  à 16 au rendu final.

---
## [0.86.1] - 24 novembre 2026

### 📣 Pour les utilisateurs

- **Amélioré** : les applications du parc lançant plusieurs instances (API + workers) démarrent
  désormais sans se disputer leurs identifiants — plus de fausses alertes « secret invalide »
  au lancement, des logs de boot silencieux.

### ⚡ Pointeurs sous-modules

- HUBsocle 2.40.0 — registry multi-instances : écritures atomiques (credentials + JWKS, tmp
  unique inter-conteneurs), resync sous flock avec adoption du fichier partagé, register
  idempotent (`X-Hub-Register-Idempotent` / `secret_rotated:false`), env
  `HUB_CLIENT_STORAGE_DIR` ; parité Rust/Python complète (139 tests Rust + 442 Python).
- HUB_base 3.104.0 — register idempotent : sur preuve M2M valide du SA owner, réinscription
  sans rotation du secret (`secret_rotated:false`) ; tous les autres chemins inchangés ;
  5 tests idempotents à effets réels.
- GED 0.7.0 (hors sous-modules) — volume partagé `hub_shared_state`, crate socle 2.40.0
  re-vendorée, config app migrée côté app, fusion avec l'auto-scaling vague 2.1 (161 tests).

## [0.86.0] - 23 novembre 2026

### ⚡ Règle « petit nombre d'abord » pour tests/benchmarks — pointeur template 2.40.0

- Skill `vm-lab` : nouvelle règle 6 — tout run en volume (injection de
  données, restore, run de perf, génération en masse) démarre par un run
  réduit (5 items / 1 table / 1 itération) pour valider le workflow
  bout-en-bout avant montée au volume cible ; ligne « pièges » associée
  (run massif lancé d'emblée → échec en pleine exécution).
- Pointeur `HUBapp_TEMPLATE_base` 2.39.2 → 2.40.0 : même règle appliquée au
  skill `data-generate` (voie A.2 : seed à n=5 avant le volume cible +
  anti-pattern).
- Validé par micro-test subagents (contrôle sans règle : seed 200k direct ;
  avec règle : run réduit 5/5 avant montée).

## [0.85.38] - 23 novembre 2026

### ⚡ Pointeur HUB_base 3.103.1 — vue santé : fix latences (états Docker batchés en thread)

- Pointeur sous-module `HUB_base` : 25e97f82 → 17e37a8a (release 3.103.1, patch).
- Contenu : fix de la régression latence introduite par le Docker-first de la
  3.103.0 — `get_container_state` (synchrone) appelé par chaque probe bloquait
  l'event loop et gonflait les latences affichées en cascade (gradient 1277 →
  36 ms selon l'ordre alphabétique). Désormais un unique appel Docker batché
  (`get_container_states_batch`, UNE liste pour tous les slugs) est exécuté en
  thread par la route ; les probes lisent un dict en O(1). Garde structurelle
  anti-régression + tests migrés.

---
## [0.85.37] - 23 novembre 2026

### ⚡ Pointeur HUB_base 3.103.0 — vue santé : sondage Docker-first, atelier agrégé, chargement unifié

- Pointeur sous-module `HUB_base` : b0ad3a67 → 25e97f82 (release 3.103.0, minor).
- Contenu : sonde de santé Docker-first (une app arrêtée n'est plus sondée en
  HTTP — fin des timeouts jusqu'à 15 s par app off) ; état atelier agrégé dans
  la réponse `/api/apps/health` (`workshop: {exists, ws_ref, ws_commit,
  git_ok}`) — le front rend la grille complète en un seul fetch/rendu, plus de
  vague de N × `GET /{slug}/workshop` ; chips MàJ toujours async (non
  bloquants). 3 nouveaux tests + durcissement des tests HTTP existants.

---
## [0.85.36] - 23 novembre 2026

### ⚡ Benchmark GED v0.4.0 — validation réelle & stress (38/0, 15k docs)

- Nouveau doc `docs/performance/bench-ged-2026-11-23.md` : campagne complète sur labo VM
  type client (Hub 3.100.1 + GED 0.4.0 auto-enregistrée, données 100 % synthétiques seed 42).
- Phase 1 fonctionnelle : **38 PASS / 0 FAIL** — cycle document complet (extraction, OCR,
  versioning, soft delete), Meili + repli SQL dégradé, garde-fous (SHA-256, bornes 50 Mo/10
  fichiers, metadata), cloisonnement RH/médico-social fail-closed, échéances J-30, purge RGPD.
- Stress S1-S5 à 15 238 docs : search plat ~700 rps (p95 24-28 ms, 0 erreur à c=200),
  upload 80-100 Mo/s (borne 50 Mo appliquée proprement), rebuild Meili 2,1 s @15k,
  OCR 12,8 scans/min (texte indexé vérifié), repli dégradé ×7,7 mais 200 OK partout,
  charge mixte 0 erreur à c=200.
- Découvertes documentées : **BUG-01** (type_code avec underscore accepté à la création mais
  refusé au stockage → 422 uploads), knob `GED_WORKER_POLL_MS` documenté mais absent du
  compose (inerte), ingestion worker bornée par le poll (défaut 2 000 ms ≈ 0,5 job/s).

---
## [0.85.35] - 23 novembre 2026

### ⚡ Pointeur HUB_base 3.102.0 — vue santé : vignettes à hauteur stable, menu ⋯ ancré au coin, confirmation Redémarrer

- Pointeur sous-module `HUB_base` : 6694a183 → b0ad3a67 (release 3.102.0, minor).
- Contenu : fix UX du menu d'actions ⋯ de la vue santé — les vignettes ont
  désormais une hauteur constante dès le premier rendu (slots cachés pour
  version/conteneurs/chip atelier + min-heights corps/footer), le bouton ⋯ est
  ancré au coin bas-droit de la carte (plus jamais wrappé seul sur une ligne),
  le menu s'ouvre au-dessus du bouton (flip inversé) : les vagues de chargement
  ne font plus glisser la liste sous le curseur (fin des misclicks
  « Logs → Redémarrer »). « Redémarrer » demande confirmation comme « Arrêter ».

---
## [0.85.34] - 23 novembre 2026

### ⚡ Pointeur HUB_base 3.101.0 — audit : heatmap bornée à now + recherche uptime + paginations

- Pointeur sous-module `HUB_base` : f6015423 → 6694a183 (release 3.101.0, minor).
- Contenu : fix heatmap « Activité du parc » de la page Audit — les sessions
  ouvertes ne remplissent plus les cellules futures du jour courant (clamp à
  `now` + cleanup stale dans `/api/audit/usage/heatmap`, tests déterministes) ;
  onglet « Uptime utilisateurs » : recherche filtrée triée alphabétiquement à la
  place du select non trié ; onglet « Sessions » : deux cartes séparées paginées
  (50/page, plus d'ascenseur commun, code mort supprimé) ; liste « En ce moment »
  paginée par 8 (compteur total inchangé).

---
## [0.85.33] - 22 novembre 2026

### ⚡ Pointeur HUB_base 3.100.1 — vue santé : filtre au re-rendu + fixes responsive mobile

- Pointeur sous-module `HUB_base` : 7a7fcc08 → e3f0d683+release 3.100.1 (patch).
- Contenu : filtre actif réappliqué au re-rendu complet du sondage (la grille
  n'apparaît plus non filtrée avec un filtre actif) ; responsive mobile de la
  vue santé — pill atelier ellipsée (elle élargissait toute la page), boutons
  du panneau atelier en icônes 28 px (⬆/▸/🗑, aria-label + title), recherche
  flexible. Valide en maquette mobile avant/après (companion).

---
## [0.85.32] - 22 novembre 2026

### ⚡ Pointeur HUB_base 3.100.0 — vue santé apps : cartes compactes + actions multi-conteneurs fiables + live SSE

- Pointeur sous-module `HUB_base` : 7788a1da → 7a7fcc08 (release 3.100.0, minor).
- Contenu : fix racine du bug « Arrêter ne ferme pas l'app » — stop/start/restart
  ne coupaient qu'UN conteneur par app (ordre arbitraire du daemon sur 2-3
  conteneurs partageant `APP_SLUG`) → actions sur le **groupe compose complet**
  (dérivation du project depuis les conteneurs matchés, exclusion `hub_base`),
  résultat par conteneur (`containers[]`), « Stoppée » group-aware (tous les
  conteneurs off), `containers_count` dans `GET /api/apps/health`. Front :
  cartes compactes 6/ligne, pastille statut, menu d'actions ⋯ unique (items
  selon statut), feedback spinner + toast « n/n conteneurs », re-sonde
  immédiate + +5 s, mise à jour live des cartes via SSE. Tests : +24 health
  (1890 verts hôte ×3) ; test-docker : 3 échecs préexistants environnementaux
  (preuve A/B sur base + cause `certs/` réels documentés dans le CHANGELOG
  HUB_base, branche « tests-env » à venir).

---
## [0.85.31] - 21 novembre 2026

### ⚡ Pointeur HUB_base 3.99.0 — refonte admin Préférences + Secteur principal exposé

- Pointeur sous-module `HUB_base` : 603620d8 → 7788a1da (release 3.99.0, minor).
- Contenu : page admin « Préférences » refondue (style dense « pro » validé en
  maquette) — onglet Utilisateurs (recherche + filtres ★/prefs, colonne Secteur
  principal, tri, pagination 50), onglet Catégories (stats fondues dans la
  toolbar, colonnes ★ Principal / Source M2M·app), modals « sections empilées »
  (slug live, segmenté Unique/Multiples, switch ★, CSV/M2M) ; API tags :
  `GET /users` expose `primary` (1 requête groupée, zéro N+1) et les catégories
  exposent `source_app_name` ; passerelle ★ dans l'édition admin d'un user
  (envoi `{tags, primary}`). Tests : +6 tags (1793 verts en conteneur).


## [0.85.30] - 21 novembre 2026

### ⚡ Pointeurs HUBapp_TEMPLATE_base 2.39.2 + HUBsocle 2.39.0 — contrat CSS socle explicite

- Pointeur sous-module `HUBapp_TEMPLATE_base` : 3f3e5d7d → 5ba1d5d0
  (release 2.39.2). Contenu : définitions des noms legacy émis par
  `@poulidor/hub-socle` dans `app.css` (`.card`, `.btn*`, `.role-badge`,
  `.category-badge`, `.empty-state`, `.card-intro/.card-actions`,
  `.example-list-footer`) — la purge `715946f` les avait retirées en
  supposant une migration `hub-*` jamais portée dans le socle :
  `LoginPrompt` rendait son bouton non stylé dans toute app du template
  (même cause racine que exemple-app-14 0.4.1).
- Pointeur sous-module `HUBsocle` : 00ee8bd7 → 4f7439d0 (release 2.39.0,
  minor). Contenu : `frontend/src/styles.css` — le socle LIVRE désormais
  la feuille de style de ses composants (contrat CSS explicite,
  `import '@poulidor/hub-socle/styles.css'`, tokens `--hub-*` only,
  couverture 100 % des classes émises) ; contrat documenté dans
  `docs/REFERENCE-APP-FINE.md` §5.7.
- Stratégie : court terme les définitions existent en triple (template +
  apps concernées + socle) — sans conflit (règles identiques) ; les
  vagues `migrate-app-template` déduplicqueront côté apps en important
  la feuille socle.


## [0.85.29] - 21 novembre 2026

### ⚡ pointeur HUB_base 3.98.0 — notifications : fin du spam « App offline »

- Pointeur sous-module `HUB_base` : 094d629d → 603620d8 (release 3.98.0).
- Contenu : classification Docker des apps (arrêt volontaire ≠ panne), alerte
  unique `warning` par épisode avec ré-armement, dashboard santé « Stoppée »
  neutre + `summary.stopped`, sonde `/apps/status` docker-aware. Détails dans
  le CHANGELOG HUB_base 3.98.0.


## [0.85.28] - 20 novembre 2026

### ⚡ scripts — status du firewall VPN lisible

- `hub-vpn-firewall.sh status` : ajout de `-v` au listing INPUT — sans lui,
  `iptables -L -n` masque la colonne « in » et le filtre `grep wg0` ne
  montrait AUCUNE règle INPUT alors qu'elles étaient appliquées (constat
  prod 20/11). Les compteurs de paquets sont désormais visibles aussi.


## [0.85.27] - 20 novembre 2026

### ⚡ scripts — hub-vpn-firewall.sh exécutable (mode git 100755)

- Le `cp` du runbook d'installation ne pose pas le bit +x : systemd échouait en
  **203/EXEC** et sudo déclarait le script « command not found ». Mode git
  100644 → **100755** (aligné sur `hub-vpn-boot-sync.sh`). Commentaire
  d'installation corrigé : le passage par install.sh (Phase 2f) n'existe pas,
  runbook manuel complet documenté en tête de script (avec chmod +x explicite).


## [0.85.26] - 20 novembre 2026

### ⚡ Pointeur sous-module — HUB_base 3.97.4 (fix persistance VPN WireGuard)

- **HUB_base 3.97.4** : persistance robuste du serveur VPN WireGuard (incident
  20/11 — `wg0.conf` disparue du volume avec `vpn_enabled=true`, VPN mort
  silencieux au redémarrage suivant). Toggle OFF arrêtant réellement le
  conteneur (conf préservée), auto-réparation de la conf au boot de hub-api,
  restart du conteneur si l'interface wg0 est absente. 44 tests VPN verts
  (hôte + image runtime). Voir CHANGELOG HUB_base 3.97.4 pour le détail.

## [0.85.25] - 18 novembre 2026

### ⚡ Pointeurs sous-modules — HUBsocle 2.38.0 + HUBapp_TEMPLATE_base 2.39.1

- **HUBsocle 2.38.0** : header paramétrable — `app_name` consommé depuis
  `GET /api/config` (+ sync `document.title`), prop `title` en override ;
  fin du titre « Template App - Hub Auth » affiché par toutes les apps fines
  (visible sur horaires). Images socle-api/socle-web 2.38.0 construites
  localement, APP_SOCLE_VERSION des apps alignées au prochain `make sync-env`.
- **HUBapp_TEMPLATE_base 2.39.1** : route `/callback` SSO déclarée avant le
  splat (`redirect /`) — fin de la 404 « Page introuvable » au lancement
  d'une app depuis le dashboard Hub (pattern exemple-app-9 généralisé au
  template). Validé sur horaires 0.2.1.

## [0.85.24] - 18 novembre 2026

### ⚡ Pointeur sous-module — HUBsocle 2.37.2 (diagnostic cert_sync)

- **HUBsocle 2.37.2** : `cert_sync` logue désormais explicitement une
  `PermissionError` sur ssl/ (« non inscriptible par l'UID de l'API » :
  UID courant, répertoire, propriétaire/mode, remède) au lieu d'un
  traceback générique toutes les 6h. Cause racine de l'incident exemple-app-2 :
  certs générés en root par l'entrypoint frontend dans le bind partagé —
  correctif app-side dans exemple-app-2 1.63.1. Prendra effet dans les apps au
  prochain bump de leur APP_SOCLE_VERSION.

## [0.85.23] - 18 novembre 2026

### ⚡ Pointeur sous-module — HUB_base 3.97.3 (garde-fou migrations)

- **HUB_base 3.97.3** : test `test_migrations_split_guard.py` — simule le découpage du runner (`split(';')` + strip commentaires) sur toutes les migrations et échoue sur tout fragment non-SQL ; épingle l'incident 3.97.1. La classe de bug « `;` dans un commentaire SQL » est maintenant attrapée avant le push.

## [0.85.22] - 18 novembre 2026

### ⚡ Pointeur sous-module — HUB_base 3.97.2 (hotfix migration 070)

- **HUB_base 3.97.2** : la 3.97.1 ne démarrait pas — le runner `apply_migrations()` découpe les fichiers SQL sur `;` sans respecter les commentaires (fragment orphelin exécuté, `MigrationError` fail-fast). Migration 070 réécrite sans point-virgule en commentaire, appliquée et vérifiée en prod locale (2 index créés, `ix_applications_id` supprimé, EXPLAIN : Index Only Scan au lieu de Seq Scan).

## [0.85.21] - 18 novembre 2026

### ⚡ Pointeur sous-module — HUB_base 3.97.1 (index service_account_app_access)

- **HUB_base 3.97.1** : migration `070` — index sur `service_account_app_access (service_account_id)` et `(app_id)` (la requête dominante du Hub filtrait en Seq Scan, 2755 ms cumulés/h) + drop de l'index PK redondant `ix_applications_id` + modèles alignés. Requiert le rebuild de l'image `hub-api` (models.py modifié) et le restart (migration appliquée au boot).

## [0.85.20] - 18 novembre 2026

### ⚡ Pointeurs sous-modules — tuning PostgreSQL du parc

- **HUB_base 3.97.0** : profil mémoire hub-db calibré sur mem_limit 1g (shared_buffers 256MB, work_mem 8MB, maintenance_work_mem 128MB) + `shm_size: 256m` + préchargement `pg_stat_statements` (`make db-pgss-enable` pour les déploiements existants).
- **HUBapp_TEMPLATE_base 2.39.0** : profil mémoire PG explicite surchargeable du template (`PG_SHARED_BUFFERS`/`PG_EFFECTIVE_CACHE_SIZE`/`PG_WORK_MEM`/`PG_MAINTENANCE_WORK_MEM`/`PG_SHM_SIZE`), hérité par les apps scaffoldées.
- Contexte : solutions 1 & 3 de l'analyse « optimisations PostgreSQL » (mémoire ciblée + instrumentation requêtes) ; les restores batchés d'exemple-app-2 (1.62.1) et VaultWarden (0.4.1) ne sont pas des sous-modules (APPS/* gitigné).

## [0.85.19] - 18 novembre 2026

### ⚡ Docs skill create-hub-app — section Backend Rust restaurée

- Restauration de la sous-section « Backend Rust (`--backend rust`) » dans
  `.opencode/skills/create-hub-app/SKILL.md` (portage manuel du commit
  `02bfe0f0` de `feat/template-rust-variant`, perdu des rewrites 0.85.11/0.85.13) :
  critères de choix backend par profil (Phase A point 7), flag `--backend` dans la
  ligne INITIALISE, différences post-génération (crate + hub-client embarqué,
  Dockerfile multi-stage, Makefile patché sync-env/test, filet de parité), ligne
  « Variante Rust » dans les références. Motivation : scaffolding de
  `APPS/exemple-app-14` (0.2.0, première app Rust du parc).

---

## [0.89.6] - 28 novembre 2026

### ⚡ Pointeur HUB_base 3.113.1 — suite de test verte en conteneur
- **`HUB_base` 3.113.0 → 3.113.1** : les 4 échecs résiduels de `make test-docker` (aucun changement produit) sont corrigés — secret d'exemple TOTP conforme à la politique pyotp ≥ 2.9 (≥ 112 bits ; l'image embarque 2.12.2), confs nginx frontend copiées vers `/code/frontend/` par le Makefile de test (hors contexte image), et contrat « fichier illisible → warning + no-op » des overrides d'atelier testé par monkeypatch (chmod 000 n'empêche pas root de lire). Suite complète : 2170 passed, 0 failed.

## [0.89.5] - 28 novembre 2026

### ⚡ Pointeur HUB_base 3.113.0 — infos de MAJ + changelog automatiques (backfill git_repo_url)
- **`HUB_base` 3.112.0 → 3.113.0** : plus besoin de saisir l'adresse GitHub d'une application pour voir son bandeau « MAJ DISPONIBLE » et son changelog — le Hub déduit désormais `git_repo_url` tout seul depuis le remote `origin` du clone local `APPS/<slug>`, au register comme au déploiement (une URL saisie manuellement n'est jamais écrasée ; normalisation SSH→HTTPS conservée). Nouvelle route admin `POST /api/apps/sync-git-urls` pour activer d'un coup les apps déjà installées sans URL renseignée. Aucune migration BDD, frontend inchangé, `hubctl update` inchangé ; update-check/changelog continuent de passer par l'API GitHub (PAT).



---


## [0.85.18] - 18 novembre 2026

### ⚡ Docs skill create-hub-app — section Backend Rust restaurée

- Restauration de la sous-section « Backend Rust (`--backend rust`) » dans
  `.opencode/skills/create-hub-app/SKILL.md` (portage manuel du commit
  `02bfe0f0` de `feat/template-rust-variant`, perdu des rewrites 0.85.11/0.85.13) :
  critères de choix backend par profil (Phase A point 7), flag `--backend` dans la
  ligne INITIALISE, différences post-génération (crate + hub-client embarqué,
  Dockerfile multi-stage, Makefile patché sync-env/test, filet de parité), ligne
  « Variante Rust » dans les références. Motivation : scaffolding de
  `APPS/exemple-app-14` (0.2.0, première app Rust du parc).

---

## [0.85.17] - 18 novembre 2026

### ⚡ Pointeur HUB_base 3.96.0 — fiche app v6 (mini-cockpit, réglages inline, mode création)

- **HUB_base 3.96.0** *(agent fiche-v6-cockpit ; inclut 3.95.3)* : page Applications ▸ fiche réorganisée en grille 2 colonnes — **mini-cockpit conteneur dans l'en-tête** (CPU/RAM/débit réseau ↓↑/latence, sparklines, poll 10 s borné à la fiche ouverte ; `docker-info` étendu `net_rx_bytes`/`net_tx_bytes`), **réglages éditables inline** (modale d'édition supprimée), **mode création via la même fiche** (`#admin/apps/new`), zones longues plafonnées, bouton ✏️ du tableau retiré.
- Réconciliation de releases croisées : 3.95.3 (certification-receipts, autre session) + 3.96.0 (fiche) fusionnées sous lock ; CHANGELOG HUB_base réordonné (placeholders oubliés supprimés, entrée 3.95.2 restaurée).

---

## [0.85.16] - 18 novembre 2026

### ⚡ Pointeur HUB_base 3.95.3 — messages : course concurrente sur les accusés de lecture absorbée

- **HUB_base 3.95.3** : `POST /api/messages/{id}/read` et `POST /api/messages/read-all` répondaient **500** (`UniqueViolationError` sur `uq_message_read_receipts_message_user`) quand une requête concurrente — auto-delivery du `GET /me` d'un autre onglet/refresh, ou second `POST /read` sur une autre occurrence du groupe dédupliqué — commite le même receipt `(message_id, user_id)` dans la fenêtre SELECT→commit (incident 18/11/2026 03:04). L'`IntegrityError` est désormais absorbée par rollback best-effort (réponse `already_read` / `marked_read: 0`), même remédiation que le `GET /me` (incident 10/11 02:56). Tests de course ajoutés (`test_messages_read_race.py`).

---

## [0.85.14] - 17 novembre 2026

### ⚡ Pointeur HUB_base 3.95.1

- **Pointeur `HUB_base` → 3.95.1** : ajout du rapport de benchmarks POULIDOR
  (novembre 2026) dans `docs/RAPPORT-BENCHMARKS-POULIDOR-2026-11.html` —
  templates Rust/Python (×10 métier), installation (~6 min), PRA (374 ms),
  charge Hub (800 SSE, 200 logins en 11 s) et table de dimensionnement.
  Détail : CHANGELOG HUB_base 3.95.1. Le fix PRA hubctl 0.20.4 (replay DB
  silencieux, Hubctl#1) est déjà couvert par les pointeurs 0.85.x précédents.
## [0.85.13] - 17 novembre 2026

### 🔧 Skill create-hub-app — séquence INITIALISE 12 étapes app fine (template 2.38.0)

- **SKILL.md** : tableau Phase C aligné sur la séquence **12 étapes** du template
  2.38.0 — retrait des étapes mortes de l'ancienne génération (backend/config.py,
  Header.jsx, src/config.js — plus dans le gabarit depuis 2.35.0 app fine), étape 7
  « Personnalisation des tests backend », certificat Hub en étape 11, note
  historique sur la casse du scaffolding (18 jours, 2.35.0 → 2.37.0) et le filet
  E2E `backend/tests/test_initialise_e2e.py`.
- Pointeur sous-module : `HUBapp_TEMPLATE_base → 3cbb66d` (2.38.0, port INITIALISE
  app fine, scaffold refonctionne). `HUB_base` inchangé (9ffc024b / 3.95.0).
- ⚠️ Ordre de push : 1. `HUBapp_TEMPLATE_base` main (`3cbb66d`) · 2. `POULIDOR`
  main (0.85.13). (`HUB_base` déjà à jour sur origin.)

---

## [0.85.15] - 17 novembre 2026

### ⚡ Pointeur HUB_base 3.95.2 — fiche app : sections longues plafonnées

- **HUB_base 3.95.2** : l'historique des déploiements et le changelog de la fiche app sont plafonnés en hauteur (ascenseur natif `.appdetail-scroll`, overscroll contenu) — les apps à historique très long ne débordent plus ; smoke front étendu.
- **Réparation docs** : structure du CHANGELOG HUB_base réparée (l'entrée 3.95.1 avait été insérée au-dessus de l'en-tête du fichier).

---

## [0.85.14] - 17 novembre 2026

### ⚡ Pointeur HUB_base 3.95.1

- **Pointeur `HUB_base` → 3.95.1** : ajout du rapport de benchmarks POULIDOR
  (novembre 2026) dans `docs/RAPPORT-BENCHMARKS-POULIDOR-2026-11.html` —
  templates Rust/Python (×10 métier), installation (~6 min), PRA (374 ms),
  charge Hub (800 SSE, 200 logins en 11 s) et table de dimensionnement.
  Détail : CHANGELOG HUB_base 3.95.1. Le fix PRA hubctl 0.20.4 (replay DB
  silencieux, Hubctl#1) est déjà couvert par les pointeurs 0.85.x précédents.
## [0.85.13] - 17 novembre 2026

### 🔧 Skill create-hub-app — séquence INITIALISE 12 étapes app fine (template 2.38.0)

- **SKILL.md** : tableau Phase C aligné sur la séquence **12 étapes** du template
  2.38.0 — retrait des étapes mortes de l'ancienne génération (backend/config.py,
  Header.jsx, src/config.js — plus dans le gabarit depuis 2.35.0 app fine), étape 7
  « Personnalisation des tests backend », certificat Hub en étape 11, note
  historique sur la casse du scaffolding (18 jours, 2.35.0 → 2.37.0) et le filet
  E2E `backend/tests/test_initialise_e2e.py`.
- Pointeur sous-module : `HUBapp_TEMPLATE_base → 3cbb66d` (2.38.0, port INITIALISE
  app fine, scaffold refonctionne). `HUB_base` inchangé (9ffc024b / 3.95.0).
- ⚠️ Ordre de push : 1. `HUBapp_TEMPLATE_base` main (`3cbb66d`) · 2. `POULIDOR`
  main (0.85.13). (`HUB_base` déjà à jour sur origin.)

---

## [0.85.12] - 17 novembre 2026

### ⚡ Pointeur HUB_base 3.95.0 — certification apps GitHub (3.94.0) + fiche app Applications

- **HUB_base 3.94.0** *(agent certification)* : certificat `hub-app.yaml` obligatoire pour le catalogue GitHub — validation Pydantic `hub.poulidor/v1`, cache `github_repo_cache` (migration 069), scan de fond, catalogue filtré fail-closed, bypass admin journalisé ; +30 tests.
- **Pointeur final `HUB_base → 9ffc024b`** : consolide le 6474a326 noté en 0.85.11 (l'ordre de push y est remplacé par ce pointeur unique, descendant des deux séries).
- **HUB_base 3.95.0** *(agent apps-page-rework)* : page Administration ▸ Applications refondue — tableau 5 colonnes (Version, état composite) + **fiche app** (`#admin/apps/<slug>` : état, historique des déploiements, changelog, logs, Docker), fin du polling connectivité 30 s (SSE + test manuel), fix `/apps/all` (version + is_workshop/is_unmanaged transmis) ; fusion des deux séries dans le même merge (croisement de releases résolu sous lock).

---


## [0.85.11] - 17 novembre 2026

### 🏷️ Skill create-hub-app — certificat hub-app.yaml (compagnon Hub_base 3.94 / template 2.37)

- **SKILL.md** : Phase C mise à jour — séquence INITIALISE en **15 étapes** (nouvelle
  étape 14 « Certificat Hub » : `hub-app.yaml` personnalisé, kind `tool` →
  `spec.type: tool`, sinon `business` ; ligne de code INITIALISE.py rafraîchie à
  2466), tableau des étapes complété, et pont C→D documentant le contrat : l'app
  générée naît **certifiée** (visible dans le catalogue « Apps GitHub » du Hub,
  Hub_base ≥ 3.94 ; sans manifeste valide → masquée + refus à l'ajout sauf bypass
  admin), champ optionnel `metadata.repository` à renseigner après création du
  dépôt GitHub, référence vers la spec du 16/11.
- Pointeurs sous-modules alignés sur les releases du jour : `HUB_base → 6474a326`
  (3.94.0, certification du catalogue) et `HUBapp_TEMPLATE_base → c5c6762`
  (2.37.0, certificat + étape INITIALISE).
- ⚠️ Ordre de push (pointeurs → commits non encore poussés sur origin) :
  1. `HUB_base` main (`6474a326`) · 2. `HUBapp_TEMPLATE_base` main (`c5c6762`) ·
  3. `POULIDOR` main (0.85.11).

---

## [0.85.6] - 16 novembre 2026

### ⚡ Pointeurs : HUB_base 3.93.0 + hubctl 0.20.0 — hub « cockpit » Administration

- **HUB_base 3.93.0** : page Administration réorganisée en hub « cockpit » — cockpit système live (CPU/RAM/disque/charge/uptime via hubctl) à gauche, outils regroupés par thèmes à droite avec statuts réels, navigation par hash d'URL, pseudo-onglet Configuration supprimé, sprite Lucide HUBCSS vendored, code mort nettoyé. Proxy admin `GET /api/admin/system/stats`.
- **hubctl 0.20.0** : nouvelle route `GET /stats` sur l'agent hôte (CPU par différentiel `/proc/stat`, mémoire, disque, charge, uptime) — contrat JSON consommé par le cockpit du Hub ; `pyproject.toml` resynchronisé (0.16.7 → 0.20.0).
- Vérifié en sandbox Docker isolée (projet `pouly-verify`) : chaîne complète API hub → agent hôte → `/proc` réel, 11/11 tests ciblés en conteneur, rendu navigateur.

---

## [0.85.5] - 16 novembre 2026

### ⚡ Harness fresh-install : build socle in-VM

- `test-fresh-install.sh` : nouveau step `socle-build` (`./hubctl socle build`
  dans la VM) avant la chaîne app — l'image `poulidor/socle-api` doit exister
  dans le Docker de la VM pour que `make sync-env` d'une app Python passe.
  Sans ce step, la phase app-E2E échouait systématiquement sur hôte propre
  (l'image n'existe ni sur le Hub Docker Hub ni dans le docker de la VM neuve).
  (Ré-émis en 0.85.5 après collision de numérotation avec 0.85.4.)
## [0.85.4] - 16 novembre 2026

### ⚡ CHANGELOG : répare le doublon [0.85.2]

- Les releases du 16/11 (pointeurs `HUB_base` 3.92.1 et `HUBsocle` 2.37.1,
  poussées par deux sessions parallèles) avaient créé deux entrées
  distinctes au même numéro `[0.85.2]`. Fusionnées en une seule entrée
  « Pointeurs HUB_base 3.92.1 + HUBsocle 2.37.1 » — aucune version
  réellement rééditée, correction documentaire pure.

## [0.85.3] - 16 novembre 2026

### ⚡ Pointeur HUB_base 3.92.2 — sonde badge update navbar réservée aux admins

- **Pointeur `HUB_base` → 3.92.2** : le probe `/api/admin/system/update-status`
  (badge navbar « mise à jour disponible ») ne part plus au `DOMContentLoaded`
  mais depuis `showDashboard()`, après le chargement de `currentUser`, avec
  garde `is_admin` — les non-admins ne contactent plus jamais l'endpoint.
  Fin des 401/403 récurrents qui polluaient le journal d'erreurs à chaque
  chargement de dashboard (18 entrées le 13/11). Détail : CHANGELOG
  HUB_base 3.92.2.

## [0.85.2] - 16 novembre 2026

### ⚡ Pointeurs HUB_base 3.92.1 + HUBsocle 2.37.1

- **Pointeur `HUB_base` → 3.92.1** : réinscription sans token autorisée en
  mode enforced quand le SA owner d'une app a été supprimé (IP Docker
  trusted déjà vérifiée par l'endpoint, branche `m2m_sa_recreated`
  atteignable — fin du chicken-and-egg observé sur transmission côté
  serveur distant) ; audit des mutations de service accounts (bascule
  `is_active` → `sa_deactivated`/`sa_reactivated`, DELETE → `sa_deleted`,
  regenerate-secret → `sa_secret_regenerated`).
- Tests : 5 nouveaux (cycle rouge/vert), suite complète 1771 passed,
  0 failed.
- Incidents racines : SA - Impayé désactivé sans trace le 16/11
  (auto-réparé par self-healing), SA transmission supprimé côté serveur
  distant (fix manuel sa_b5d4d85).
- **Pointeur `HUBsocle` → 2.37.1** : fix générateur `--backend rust` —
  `uuid` manquant au Cargo.toml des apps rust générées (E0433 au build —
  régression 2.37.0, détectée au bench labo). Détail : CHANGELOG
  HUBsocle 2.37.1.

## [0.85.1] - 16 novembre 2026

### ⚡ vm-lab : RAM/vCPU de la VM paramétrables

- `scripts/lib/vm-lab.sh` : la VM de labo démarre avec `VM_LAB_RAM` et
  `VM_LAB_SMP` (défauts inchangés : 4096 Mo / 2 vCPU) — un labo Hub + 2 apps
  a besoin de plus que le défaut pour des benchmarks sans contention.
## [0.85.0] - 16 novembre 2026

### ⚡ Variante Rust du template + pointeur HUBsocle 2.37.0

- **Pointeur `HUBsocle` → 2.37.0** : workspace Cargo `hub-client` 0.1.0
  (contrat Hub en Rust paritaire : registry/self-heal, M2M/discovery/outbox,
  auth JWKS/RS256, sqlx + migrations, routes core, backup format coffre 3.0),
  squelette `app-skeleton`, `INITIALISE --backend rust` (Dockerfile
  multi-stage pattern dataplane, compose durci + `APP_SOCLE_TARGET`,
  `sync_hub_client.py`, Makefile patché), suite de contrat backend-agnostique
  `tests/contract/` + `make test-contract` (verte canary-rust + canary-socle,
  32 passed / 0 skipped), docs REFERENCE-APP-FINE §9. Détail : CHANGELOG
  HUBsocle 2.37.0. Python/Hub/hubctl/coffre inchangés.
- **Skill `create-hub-app`** : option `--backend {python,rust}` + critères de
  choix de backend (spec §9 : Rust pour proxy/dataplane/haut débit/footprint ;
  Python défaut pour CRUD métier).
- Canary `canary-rust` généré et validé en réel (register → approbation →
  `hub_connected:true`) ; app sous `APPS/canary-rust` (gitigné méta).
# Changelog — POULIDOR (méta-repo)

> Une entrée par release : bump de version, pointeur(s) de composant(s)
> et/ou outillage. Ordre décroissant, séparé par `---`.

## [0.84.21] - 16 novembre 2026

### ⚡ Pointeurs HUB_base 3.92.0 + hubctl_src 0.19.0 — PKI auto-réparation + coffre certs/ca

- **HUB_base → `469b378` (3.92.0)** : `/api/apps/cert/issue` détecte un cert signé par une **ancienne CA** (rotation 3 nov 2026) et le réémet avec la CA courante — règle fail-safe, fallback `cryptography < 40`, cert corrompu ne provoque plus de 500. Les apps se réparent au cycle `cert_sync` (≤ 6 h) après toute rotation de CA. Déployé sur le hub (3.92.0 healthy).
- **hubctl_src → `d9e4d93` (0.19.0)** : le coffre sauvegarde et restaure `certs/ca/` (ca.crt 0644 / ca.key 0600 / dossier 0700) via le chemin commun `Vault.restore()` (`restore_all` + kit PRA) — préserve la confiance des navigateurs après une reprise de sinistre. Sorties CLI/TUI/`/vault/status` enrichies (`entries.ca_certs`).
- Contexte incident : rotation CA du 3 nov → flotte en `SEC_ERROR_BAD_SIGNATURE` ; réparation manuelle de 8 points d'entrée HTTPS + purge de 26 certs obsolètes dans `certs/server/` (archive `exports/certs-server-purge-20261116.tar.gz`). Suite : procédure de rotation documentée dans `scripts/https-flotte/PROCEDURE-CA.md` (gitigné).

---

## [0.84.20] - 15 novembre 2026

### ⚡ Pointeur hubctl_src 0.18.6 — units hôte bind passerelle docker0 réelle

- **hubctl_src → `1b97af0` (0.18.6)** : fix packaging — les gabarits `packaging/*.service` (atelier 8777 / update 8778) bindent sur la **passerelle docker0 réelle** (`@DOCKER_GATEWAY@` substitué au rendu) au lieu de l'IP en dur `172.17.0.1` (Admin → Mises à jour « service injoignable » quand docker0 est déplacé — bug prod 15/11/2026).
- Clôture le drift signalé au sync 0.84.19 : le commit `5af8b2e` pointé par le méta n'était **pas sur origin** — `main` de hubctl_src est désormais poussée et le pointeur méta résout correctement pour toute instance (`submodule update` fonctionnel).

---

## [0.84.19] - 15 novembre 2026

### ⚡ Sync pointeurs — HUB_base 3.91.6 + HUBapp_TEMPLATE_base 2.36.1

- **HUB_base → `309a456` (3.91.6)** : merge `fix/sa-owner-exact-match` — heuristique SA propriétaire en égalité exacte.
- **HUBapp_TEMPLATE_base → `01361f4` (2.36.1)** : CSP `img-src https:` (tuiles Leaflet).
- Contexte : sync général du parc (26 dépôts derrière `origin` pullés en fast-forward) — les submodules avaient avancé sur disque sans que le méta ne fige les pointeurs. Seuls ces deux pointeurs sont embarqués ; `hubctl_src` reste à `5af8b2e` (commit non poussé, à traiter séparément).

---

## [0.84.18] - 15 novembre 2026

### ⚡ Pointeur HUBapp_TEMPLATE_base 2.36.0 — socle 2.36.1 + /app/storage persistant

Pointeur du template → 2.36.0 (`f9ac86d`, branche
`chore/socle-2.36.1-storage`) : toute **nouvelle application** créée depuis
le template démarre sur le **socle 2.36.1** (register M2M authentifié +
claims JWT `tags`/`tags_primary` — préférences du portail) avec le volume
**`/app/storage` persistant** (credentials M2M + cache JWKS — fin du gap
déploiement exemple-app-8 0.5.9). L'overlay `docker-compose.https.yml` (déjà
présent) sert des certificats signés par la PKI du HUB via `cert_sync`.

---

## [0.84.17] - 15 novembre 2026

### ⚡ Pointeur sous-module — HUB_base 3.91.3 (select-all notifications toutes pages)

- **HUB_base 3.91.3** (`8e759514`) : fix console « Mes notifications » — le checkbox « tout sélectionner » ne sélectionnait que la page affichée (et la sélection était vidée à chaque changement de page) ; il sélectionne désormais **toutes les notifications matchant les filtres courants, toutes pages confondues** (fetch paginé au page_size max backend 100), avec persistance de la sélection à la navigation, état `indeterminate` du header, et actions en masse graduées (lots ≤ 500 IDs — cap backend `delete-batch`/`batch` — et « Marquer lu » par lots de 50). Test de régression autonome `frontend/tests/test_notifications_select_all.mjs` (9 scénarios, rouge sur l'ancien code). Aucun changement backend.

---

## [0.84.16] - 15 novembre 2026

### ⚡ Pointeurs sous-modules — fix sécurité headers nginx (CSP effectivement appliquée)

- **HUB_base 3.91.2** (`94cfe12a`) : include factorisé des headers de sécurité nginx — les réponses HTML/assets du Hub partaient sans CSP/XFO/nosniff depuis la création (héritage `add_header` cassé par les locations de cache). Déployé en prod et vérifié (curl + rendu navigateur sous CSP active).
- **HUBapp_TEMPLATE_base 2.35.12** (`682759c`) : même fix sur les confs nginx + `Dockerfile.frontend` du template (futures apps corrigées à la création).
- **HUBsocle 2.36.1** (`8a661f0`) : image socle-web + `INITIALISE.py` (`INFRA_FILES` + `DOCKERFILE_FRONTEND`) ; dérivés de version resynchronisés (2.35.2 → 2.36.1, CI `version-sync` verte) ; image publiée via tag `v2.36.1`.
- **HUBCSS 0.3.6** (`54ceac0`) : nosniff répété dans les 4 locations de `design-system.conf` (préventif — conf non déployée).
- Apps déjà déployées : conf nginx cuite dans leurs images → migration ultérieure via `migrate-app-template`.

---
`.

## [0.84.15] - 14 novembre 2026

### ⚡ Pointeurs HUB_base 3.91.0 + HUBsocle 2.36.0 — refonte préférences (secteurs gérés + secteur principal)

Pointeurs poussés dans la même foulée (feature portail + socle associé) :

- **HUB_base → 3.91.0** (`4fb5ef7d`, branche `feat/preferences-refonte`) :
  refonte du système de préférences — secteurs gérés (renfort/binôme inclus)
  + secteur principal (« 1er favori ») par l'utilisateur, migration 068
  (`user_tags.is_primary` + `tag_categories.primary_enabled`, index partiel
  unique), `PUT /my` en upsert diff avec valeurs obsolètes filtrées en 200
  (`ignored`), résolveur valeurs live exemple-app-16 (cache TTL 60 s +
  negative-cache 15 s en panne, fallback snapshot), `onboarding_reason`
  calculée serveur (modale supprimée du sessionStorage — plus de réaffichage
  une fois le choix complet posé), nouveau claim JWT `tags_primary` émis sur
  les 7 points d'émission user, endpoint M2M enrichi, frontend modale 2 temps
  + page Mes préférences + case admin `primary_enabled`. +34 tests, suite
  1741 passed ; review indépendante : 1 Important fixé (negative-cache),
  5 Minor (2 fixés, 3 différés documentés).
- **HUBsocle → 2.36.0** (`6b7dc16`, branche `feat/preferences-tags-claim`) :
  le socle lit enfin les claims JWT `tags` / `tags_primary` —
  `TokenPayload.tags`/`.tags_primary` (extraction tolérante, tokens anciens →
  `None`) + dépendance `get_current_user_tags()` pour toutes les apps du
  socle, sans appel réseau. +5 tests, suite 420 passed.

---

## [0.84.14] - 14 novembre 2026

### ⚡ Pointeur HUB_base 3.90.3 — tri alphabétique des profils utilisateur

Pointeur HUB_base → 3.90.3 (`c4f46010`, branche `fix/tri-profils-alpha`) : la
colonne « Profil » de la vue utilisateurs du Hub affichait les profils dans
l'ordre d'attribution des droits (ordre d'insertion `user_profiles`) —
lisibilité corrigée par `order_by="Profile.name"` sur la relation SQLAlchemy
`User.profiles` (liste, détail, PATCH, création triés en SQL, ce qui couvre
aussi la modal « Appliquer un profil ») + `.order_by(User.username,
Profile.name)` sur le endpoint M2M bulk-roles (cohérence apps consommatrices).
2 tests de régression (cycle rouge/vert) ; suite verte : 1708 passed (hôte),
1641 passed (Docker pouly-test ; 1 échec préexistant root/chmod hors périmètre).

---

## [0.84.13] - 14 novembre 2026

### ⚡ Pointeur HUB_base 3.90.2 — front HTTPS aligné (cache versionné, fix 404, CSP)

Pointeur HUB_base → 3.90.2 (`37b05615`, branche `fix/ssl-cache-harmonization`) :
`nginx-ssl.conf` n'avait reçu aucune des optimisations frontend de la 3.90.0
(le front réel des utilisateurs est en HTTPS) — harmonisé avec `nginx.conf` :
cache 7 jours des assets versionnés `?v=`, aucun header de cache sur les 404
(`always` retiré, y compris sur la location hashed-assets), `location ^~ /api/`,
CSP sans `cdn.jsdelivr.net` (bibliothèques vendored localement).
> Note : le commit 876d920 a poussé un bump VERSION 0.84.12 sans entrée
> CHANGELOG (numéro déjà pris par 48dc844) — réparation par la présente
> entrée complète ; à retenir : re-pull origin avant tout bump méta.

---
## [0.84.12] - 14 novembre 2026

### ⚡ Pointeurs HUB_base 3.90.1 + HUBapp_TEMPLATE_base 2.35.11 + Hubctl 0.18.5 — triage 3 bugs (gitignore SSL / openssl.cnf / clé 600)

- **HUB_base → 3.90.1** (`13ab794`) : `secrets/atelier_token` gitigné versionné
  (token runtime `hubctl init` masqué jusqu'ici par un contournement local
  `info/exclude` perdu au re-clone) — fin du statut « arbre sale » permanent
  pour HUB_base côté update hub.
- **HUBapp_TEMPLATE_base → 2.35.11** (`80dd82e`) : `ssl/openssl.cnf` détracké +
  gitigné (fichier généré par station : IP LAN `hostname -I` → re-sel du dépôt à
  chaque régénération de certs, vécu sur 28/31 apps) ; doc alignée (`.gitkeep`,
  `HTTPS.md`, skill deploy-troubleshoot).
- **Hubctl → 0.18.5** (`82e6930`) : statut « sale » = fichiers **suivis** modifiés
  (`update_serve.py`, `hub_state.py` alignés sur `park_checks._dirty_tracked`) —
  badge d'update qui ne s'allume plus sur un secret runtime ; garde atelier
  `_ws_worktree_clean` volontairement inchangée (fail-closed). 43 tests ciblés
  verts, 3 nouveaux.
- **Skills** : variante SSL de l'incident B.6 documentée dans
  `migrate-app-template` (durcissement `821a3c3` : `USER nginx` uid 101 + mount
  `./ssl:ro` vs `generate-ssl.sh` hérité `chmod 600` → EACCES → crash boot
  frontend ; remède : `chmod 644` ref `20f8615`) + item miroir checklist G.2.
- **Apps affectées (hors submodules)** : patch ciblé poussé sur 6 dépôts
  indépendants — clé SSL 644 : exemple-app-22, exemple-app-15 ; détrack
  openssl.cnf : exemple-app-10, exemple-app-13, exemple-app-19,
  exemple-app-23.

---
## [0.84.11] - 14 novembre 2026

### ⚡ Pointeurs HUB_base 3.90.0 + HUBsocle 2.35.3 — performance d'ouverture des apps en heure de pointe

- **HUB_base → 3.90.0** (`a916edd8`, branche `perf/hub-base-peak-hour`, 7 commits) : fin du goulot CPU sérialisé du hub-api à l'ouverture des apps (80+ utilisateurs) — cache mémoire de la clé privée RSA (~250 ms/mint récupérés), bcrypt/secret en thread pool, migration 067 (purge OAuth + 4 index hot-path), rotation refresh token en une seule transaction, throttle 5 s des broadcasts SSE `stats_updated`, vendoring local bootstrap/bootstrap-icons/echarts + cache 7 j des assets versionnés `?v=` (sans header de cache sur les 404) + `^~ /api/`. Vérifié en stack de test : jwks cold 40 ms → warm 1 ms, launch 30 ms, burst 20 refreshes mean 14,9 ms, 1639 tests passed.
- **HUBsocle → 2.35.3** (`dd970c8`, branche `perf/socle-polling-light`, 2 commits) : polling du statut Hub `/api/health/detailed` 15 s → 60 s (charge permanente par onglet ouvert ÷ 4 sur le hub-api) + test d'amortissement (1 seul live call pour 3 polls, ≤ 1 mint M2M). Schéma d'API inchangé. 2.35.2 ayant été pris par la release register-M2M (`fb1e0f3`) sur main pendant le développement, la version a été renumérotée 2.35.3 au merge.
- **Docs** : 2 plans d'implémentation ajoutés (`docs/superpowers/plans/2026-11-14-hub-base-perf-optimisation.md`, `2026-11-14-socle-polling-light.md`).
- **Déploiement** : au prochain déploiement Hub, rebuild `hub-api` ET `hub-frontend` (nginx.conf + `/vendor/` vivent dans l'image frontend) ; vérifier la durée de la migration 067 au boot et la première exécution du nettoyage OAuth (backlog jamais purgé).

---
## [0.84.10] - 14 novembre 2026

### ⚡ Pointeur HUBsocle 2.35.2 — register M2M authentifié (mode enforced)

Le socle minte désormais un token SA avant `POST /api/apps/register`
(_do_register + self-healing) : le Hub bascule `m2m_enforcement_mode`
de `compat` vers `enforced` au lieu de journaliser `legacy_reregistration`.
Constat déclencheur : exemple-app-8 réinscrite en legacy (14/11/2026),
32 apps du parc en compat, aucune en enforced. Les apps basculeront
à leur prochain ré-enregistrement authentifié (montée de version,
self-healing) après adoption du socle ≥ 2.35.2.

---
## [0.84.9] - 14 novembre 2026

### ⚡ Pointeur HUB_base 3.89.0 — graphe des dépendances inter-apps lisible

Feat UI admin Hub : ordre des nœuds par barycentre (88 → 39 croisements sur
les 30 deps actuelles, rendu déterministe), points d'ancrage des arêtes
étalés le long des nœuds, épaisseur/opacité par fraîcheur, et bascule
Graphe / Matrice (matrice d'adjacence, tooltip réutilisé). Front uniquement,
sans lib ni animation. Détails : CHANGELOG HUB_base v3.89.0.

---

## [0.84.8] - 14 novembre 2026

### ⚡ Pointeur HUB_base 3.88.3 — VPN WireGuard : restart unless-stopped

Incident 13/11 : restart du daemon docker → `hub-wireguard` (policy "no")
jamais relancé, tunnel mort 30 h, accès mobile impossible. Policy passée à
`unless-stopped` (honore `hubctl vpn down`, relance après restart daemon
ou reboot) ; le boot hook systemd ne couvrait que les boots. Fix du
commentaire de port (51821/udp réel).

---

## [0.84.7] - 14 novembre 2026

### ⚡ Pointeur HUB_base 3.88.2 — hygiène tests : fin des `cache_clear` résiduels

`test_vpn.py` patche désormais le singleton Settings via monkeypatch au lieu
de `get_settings.cache_clear()` (4 sites). La suppression du pansement
accidentel a révélé une fuite masquée : `settings.github_token` muté par
`test_github_catalog` sans snapshot (faisait gagner `_get_github_token` sur
la DB de `test_workshop_service`) — champ ajouté au snapshot du conftest.
`get_instance_id.cache_clear()` vérifié sans risque. Suite : 1685 tests OK.

---

## [0.84.6] - 14 novembre 2026

### ⚡ Pointeur HUB_base 3.88.1 — suite de tests 100 % verte

Correction des 6 échecs pré-existants de la suite backend (1685 tests OK) :
allocation app_deploy ancrée sur le host courant, override `hub_host`
dans vpn_dns + snapshot de la fixture (champ jamais restauré), suppression
du `get_settings.cache_clear()` qui désynchronisait les singletons Settings
capturés à l'import (polluait oidc/slo). Tests uniquement — zéro code runtime.

---

## [0.84.5] - 14 novembre 2026

### ⚡ Pointeur HUB_base 3.88.0 — audit erreurs : `attempted_client_id`

`error_logs` trace désormais le `client_id` tenté sur les échecs d'auth M2M
de `/api/auth/token` (401 identifiants invalides, 403 SA désactivé, 429
rate-limit — migration 066). L'API d'audit l'expose et la colonne
« Utilisateur » affiche un badge « M2M tenté ». Motivé par la boucle de
186 × 403 du 10-13/11, non attribuable depuis les logs.

---

## [0.84.4] - 14 novembre 2026

### ⚡ Pointeur HUB_base 3.87.9 — fix UI collision `renderPagination`

`admin-vpn.js` redéfinissait `renderPagination` (chargé en dernier dans
`index.html`, écrasait `audit.js`) sans rien retourner : les paginations
des onglets Erreurs, Logs détaillés, détail d'app et profils utilisateurs
écrivaient la chaîne `"undefined"` dans le DOM. Renommage de la variante
VPN en `updateVpnPagination` — une seule définition globale subsiste.

---

## [0.84.3] - 14 novembre 2026

### ⚡ Pointeur HUB_base 3.87.8 — allocateur : épinglage pools daemon tracé (F15)

`reconcile_subnet_with_docker` trace désormais en warning tout subnet
d'app épinglé dans les pools PAR DÉFAUT du daemon Docker (172.16/12,
192.168/16) — chevauchement avec les pools de la machine hôte, constaté
en production (claims 172.20-23/16, 192.168.x/20). Suite du test PRA
et du fix pools Docker 0.84.2 / Hubctl 0.18.4.

---

## [0.84.2] - 14 novembre 2026

### ⚡ install.sh : pools d'adresses Docker configurés au premier install

Un serveur neuf installait Docker avec ses pools d'adresses par défaut
(≈31 sous-réseaux) — saturés dès l'installation de la flotte de 33 apps
(« invalid pool request: Pool overlaps » au démarrage des apps).

`install.sh` configure désormais `default-address-pools` (172.16.0.0/12
et 10.200.0.0/14 en /24 — ~5100 réseaux) dans /etc/docker/daemon.json
avant le démarrage du daemon, en préservant dns/runtimes existants.
Complément de hubctl 0.18.4 (`hubctl docker setup-pools` pour les
machines déjà installées) — pointeur hubctl_src 0.18.4 inclus
(poussé dans la foulée du test PRA).

---

## [0.84.1] - 14 novembre 2026

### ⚡ Pointeurs composants — release test PRA (restore snapshot multi-Go + pra-restore apps)

- **HUB_base 3.87.7** : restore snapshot en streaming — déchiffrement chunked
  (fin du dépassement int32 openssl), pipeline zstd→tar sans intermédiaire
  (fin des OOM memcg), extraction tar tolérante aux symlinks absolus et aux
  résidus read-only. Validé par un test PRA réel sur VM Debian vierge
  (snapshot 3,5 Go restauré : hub + 17 apps avec données réinjectées).
- **hubctl_src 0.18.3** : pra-restore opérationnel bout en bout — login admin
  sur /api/auth/token, réinjection sur backups 'success' uniquement, timeouts
  couverts pour gros restores, dossier d'app résolu par APP_SLUG du .env.

Contexte : premier test PRA complet (kit USB → VM Debian vierge → restore).
13 findings documentés au journal `build/vm-lab/pra-restore/journal.md`.

---

## [0.84.0] - 13 novembre 2026

### 📣 Pour les utilisateurs
- **Ajouté** : un serveur installé depuis votre propre fork (dépôt client) reçoit désormais **ses** mises à jour — fini de récupérer celles du dépôt principal POULIDOR sans le vouloir. Un nouveau script (`scripts/fork-remotes.sh`) configure tout en une commande.
- **Amélioré** : vous gardez la main sur les nouveautés du dépôt principal : une seule commande (`fork-remotes.sh --pull-upstream`) les rapatrie dans votre fork quand vous le décidez, sans jamais y pousser vos spécificités.
- **Amélioré** : la routine de mise à jour (`hubctl update`) ne change pas — c'est simplement la source qui pointe désormais vers votre fork.

### ⚡ Outillage forks de déploiement — origin du fork = source des mises à jour, org officielle en upstream

Le tooling du parc (`hubctl update`, `update-submodules.sh`, `hubctl doctor`) tire tout du remote `origin` du méta et des sous-modules ; un fork de déploiement dont `origin` pointe encore l'org officielle reçoit donc les updates de POULIDOR principal. Bascule des remotes, sans toucher au code hubctl :

| Élément | Détail |
|---------|--------|
| **Ajouté** | `scripts/fork-remotes.sh` — bascule idempotente `origin` = fork / `upstream` = org officielle sur le méta et chaque sous-module ; surcharge locale `submodule.<nom>.url` dans `.git/config` (le `.gitmodules` versionné reste identique à l'officiel → zéro conflit au rapatriement amont) |
| **Options** | `--check` / `--dry-run` (rapports), `--sub <nom>=<url>` répétable (forks renommés, ex. `HUB_base` → `<org>/HUB`), `--skip-submodules`, `--pull-upstream` (rapatriement amont : sous-modules d'abord, méta ensuite, fast-forward seul, pushes vers le fork uniquement) |
| **Gardes** | fork de sous-module absent → conservé sur l'officiel avec warning ; WIP/divergence → sautés ; rattachement `main` des sous-modules détachés (comme `_ensure_branch_attached` de hubctl) ; jamais de `git submodule sync` après bascule (écraserait les surcharges) ; relance nécessaire après re-clone (PRA/migration, `.git/config` non versionné) |
| **Doc** | `docs/ops/mise-a-jour.md` : nouvelle section « Forks de déploiement » (bascule, suivi amont, garde-fous) |
| **Tests** | intégration sur repos factices (bare officiel + forks + déploiement cloné) : 5 scénarios — `--check`, `--dry-run`, bascule réelle, surcharge effective au re-init (`git submodule update --init` clone depuis le fork), `--pull-upstream` complet (push fork HUB renommé + méta) |

---

## [0.83.0] - 13 novembre 2026

### ⚡ Pointeur HUB_base 3.87.3 + outillage maintenance Docker — diagnostic remplissage disque

Diagnostic disque (13/11/2026) sur un serveur du parc : 606GB utilisés dont ~168GB de déchets Docker (build cache 137,9GB jamais purgé, images inutilisées 66,8GB, 169 volumes orphelins ~19GB) et une fuite de logs (`hub-docker-socket-proxy` : 1,7GB en 5 jours sans rotation). Aucun mécanisme de purge Docker n'existait dans le parc.

| Élément | Détail |
|---------|--------|
| **Pointeur** | `HUB_base` : `a407a5b6` → `e9558ee6` (**3.87.2** → **3.87.3**) — rotation logs json-file sur tous les services du compose (compose + compose.test) et snapshot `apps_code` filtré (exclusion artefacts de build + fichiers > 50MB ; snapshot complet ~3,5GB → ~0,5GB attendu) |
| **Ajouté** | `scripts/parc-docker-maintenance.sh` — entretien Docker récurrent (dry-run par défaut) : purge build cache (`--keep-cache`, défaut 20GB), images inutilisées, volumes orphelins classés CACHE/DATA/INCONNUE (DATA et volumes inconnus derrière `--include-vol-data`), df avant/après |
| **Ajouté** | `docs/DOCKER-MAINTENANCE.md` — usage, classification, cron suggéré |
| **Rotation logs apps** | Pointeurs apps non concernés (gitignorés) — branches `fix/log-rotation` mergées dans les 4 repos : Gotenberg 0.7.4, exemple-app-12 0.26.5, exemple-app-5 0.22.8, exemple-app-15 0.14.4 |

---

## [0.82.30] - 12 novembre 2026

### ⚡ Pointeur HUB_base 3.87.2 — fix deadlocks PostgreSQL sur les fermetures SSE (ordre de verrouillage sessions → segments)

| Élément | Détail |
|---------|--------|
| **Pointeur** | `HUB_base` : `6b87a6b3` → `a407a5b6` (**3.87.1** → **3.87.2**) |

- **Fix backend** (`hub/app/routes/audit.py`, `events.py`, `usage_tracking.py`) :
  31 deadlocks PostgreSQL en 33 h en prod (hub 60) sur les fermetures SSE —
  AB-BA entre `handle_app_disconnect` (flush au commit, tri des mappers
  SQLAlchemy émettant `app_usage_segments` avant `user_sessions`) et
  `end_session` (autoflush émettant `user_sessions` avant les segments).
  Correctif : ordre de verrouillage global unique — `SELECT ... FOR UPDATE`
  sur la ligne `user_sessions` avant toute écriture session/segments
  (nouveau helper `lock_session_for_close`), fermetures de segments dans
  `no_autoflush`, filet `ORDER BY id`, fermeture idempotente sous verrou.
  Preuve sur PostgreSQL réel : pré-fix `DeadlockDetectedError` + session non
  fermée dès l'itération 3 ; post-fix 20 itérations concurrentes, 0 erreur.
  Détails : CHANGELOG HUB_base 3.87.2 (tests TDD inclus).

---

## [0.82.29] - 12 novembre 2026

### ⚡ Pointeur HUB_base 3.87.1 — dashboard : modale de groupe 2 colonnes + groupe à 1 app = carte directe

| Élément | Détail |
|---------|--------|
| **Pointeur** | `HUB_base` : `5a87b774` → `6b87a6b3` (**3.87.0** → **3.87.1**) |

- **Fix dashboard** (`frontend/public/js/modules/dashboard.js`) : (1) les cartes
  d'apps de la modale de groupe étaient écrasées en 4 colonnes de ~180 px
  (breakpoints Bootstrap appliqués au viewport, pas à la modale `modal-lg`) →
  `col-12 col-sm-6` en contexte modale, 2 colonnes de ~390 px quel que soit le
  viewport ; (2) un groupe ne comptant qu'une seule app visible pour
  l'utilisateur est éclaté — la carte de l'app rejoint la grille (tri
  alphabétique) avec le badge du groupe conservé. Aucun changement backend ni
  CSS. Détails : CHANGELOG HUB_base 3.87.1.
- Vérifié en runtime sur la station (conteneur `hub-frontend` rebuildé depuis
  `main`, cache-busting `?v=3.87.1`).

---

### ⚡ Pointeur template 2.35.10 — COPY scripts/ dans l'image api, make test-docker vert

| Élément | Détail |
|---------|--------|
| **Pointeur** | `HUBapp_TEMPLATE_base` : `e09943cb` → `834341f4` (**2.35.9** → **2.35.10**) |

- **`Dockerfile.backend`** : `COPY scripts/ /app/scripts/` — les tests backend
  qui importent les scripts du template (`test_sync_socle_version`,
  `test_update_design_system`) cherchent `/app/scripts` en conteneur, jamais
  copié → `ModuleNotFoundError` en collecte, `make test-docker` rouge depuis
  l'introduction des tests. **7 passed / 2 errors → 22 passed / 0 error.**
- Note ops : HUBsocle **2.35.1** (pointée en 0.82.27) exige un build d'image
  local (`./hubctl socle build`) avant tout rebuild d'app — fait sur cette
  station le 12/11 ; les autres stations la rencontreront à leur prochain
  socle build (échec actionnable du détecteur, remède officiel).

## [0.82.27] - 12 novembre 2026

### ⚡ Pointeurs template 2.35.9 + HUBsocle 2.35.1 — détection socle par compose + hints `make update-env`

| Élément | Détail |
|---------|--------|
| **Pointeur** | `HUBapp_TEMPLATE_base` : `ca2e9b86` → `e09943cb` (**2.35.6** → **2.35.9**, embarque la 2.35.7 du 11/11 restée non pointée) |
| **Pointeur** | `HUBsocle` : `b4ea9e87` → `bf6b3ddc` (**2.35.0** → **2.35.1**) |

- **Template 2.35.8** : `sync_socle_version.py` juge une app « liée au socle »
  via le compose (`compose_requires_socle()`, scan `docker-compose*.yml`) et
  non plus la seule clé `APP_SOCLE_VERSION` du `.env` — une app héritée dont
  le compose exige la clé mais dont le `.env` pré-socle ne l'a pas obtenait un
  no-op silencieux puis un échec d'interpolation au build (incident station
  2026-11-11 : 5 apps legacy bloquées, pin ajouté à la main). Clé ajoutée
  automatiquement si l'image socle est construite localement, échec
  actionnable (`./hubctl socle build`) sinon. Suite dédiée 5/5, backend
  hôte 29/29.
- **Template 2.35.9 + HUBsocle 2.35.1** : le hint `${APP_SOCLE_VERSION:?}` du
  compose (et son équivalent dans `INITIALISE.py`) pointe vers `make
  update-env` (fusion `.env.example` → `.env`, crée les clés manquantes) —
  `make sync-env` n'aligne qu'une clé déjà présente. Apps existantes : les
  deux fixes arriveront par la prochaine vague `migrate-app-template` (les
  `.env` réparés à la main le 11/11 restent valides).

## [0.82.26] - 11 novembre 2026

### ⚡ Pointeur HUB_base 3.87.0 — onglet « Dépendances » (graphe inter-apps) dans le dashboard admin

| Élément | Détail |
|---------|--------|
| **Pointeur** | `HUB_base` : `655176d2` → `5a87b774` (v3.86.0 → **v3.87.0**), merge `feature/dashboard-deps-graph` + release |
| **Contenu** | Nouvel onglet admin « Dépendances » : graphe SVG statique des dépendances `app_dependencies` (depends.yaml poussé au register), statut hors registre visible, fraîcheur par `last_sync_at`, tableau compact. `GET /api/apps/dependencies` réutilisé tel quel. Détail complet : CHANGELOG HUB_base 3.87.0 |
| **Déploiement** | hub-frontend rebuildé + hub-api redémarrés, vérifié en live (badge v3.87.0, onglet fonctionnel) |

> ⚠️ Drift restant volontaire : pointeur `HUBapp_TEMPLATE_base` (`ca2e9b8` → `ff450d5`, v2.35.7 du 11/11) non embarqué ici — release du template à finaliser par son flux propre (ne pas embarquer silencieusement un pointeur étranger).

---

## [0.82.25] - 11 novembre 2026

### ✨ Pointeur HUB_base 3.86.0

- `HUB_base` → `655176d` (3.86.0) : notifications actionnables — aperçu du
  body en liste (1 ligne tronquée) et lien d'action direct dans les lignes ;
  alertes système (pic d'erreurs, échecs auth) → deeplink Audit in-app avec
  filtres pré-remplis ; apps → leur `action_url` existante en nouvel onglet.
  Traiter = lire : tracking clic + mark-read automatique. Fix mobile 3.85.9
  inclus dans la foulée (table à scroll horizontal, déjà déployé).
  Déployé sur l'instance locale, notif de démo injectée pour validation.

---

## [0.82.24] - 11 novembre 2026

### ⚡ Outil parc : scripts/resync-flotte-i1.sh

- Passe flotte du fix I1 (access logs nginx sans query string — JWT SSO
  `?token=`/`refresh_token=`) sur les apps de `APPS/` : worktree
  parc-isolate par app, patch `log_format noquery` (nginx.conf +
  nginx-ssl.conf), patch `.env.example` (`HTTPS_ENABLED=true`,
  `IS_SHARED=true` — défauts, `.env` déployés inchangés), bump patch +
  CHANGELOG, merge sous lock, push, rebuild prod si l'app tourne, sonde
  token factice non loggée (port réel du `.env` de l'app). Skips : apps
  déjà patchées, dirty, sans nginx.conf/socle. Piloté : exports 0.5.2,
  exemple-app-12 0.26.2.

---

## [0.82.24] - 11 novembre 2026

### 🐛 Pointeur HUB_base 3.85.9

- `HUB_base` → `bde2752` (3.85.9) : console notifications lisible en
  mobile — `.notif-table { min-width: 46rem }` : la colonne Titre
  (`text-break`) s'écrasait en pile verticale caractère par caractère
  sur mobile (modes « Ma boîte » et « Gestion »), les colonnes latérales
  à largeur fixe (~34 rem) empêchant `.table-responsive` de déclencher
  jamais son scroll. En dessous de 46 rem, scroll horizontal natif
  (charte HUBCSS) ; desktop inchangé. Déployé et vérifié sur l'instance
  locale (CSS servi avec le correctif, footer v3.85.9).

---

## [0.82.23] - 11 novembre 2026

### ✨ Pointeur HUBapp_TEMPLATE_base 2.35.6

- `HUBapp_TEMPLATE_base` → `ca2e9b8` (2.35.6) : `/callback` SSO hors des
  access logs nginx — les app fines socle reçoivent le JWT et le
  refresh_token en query param au callback SSO ; nginx les loggait en
  clair dans les logs persistants du conteneur (ticket I1, review
  migration exemple-app-12 0.26.0). Fix déployé et vérifié en prod sur
  exemple-app-12 0.26.1 ; le template protège désormais les futures apps
  générées.

## [0.82.22] - 11 novembre 2026

### ✨ Pointeur HUBsocle 2.35.0

- `HUBsocle` → `b4ea9e8` (2.35.0) : upstream des extensions génériques
  d'exemple-app-12 avant sa migration app fine — `authenticate_websocket`
  (auth WS query param), piggyback utilisateur (`HUB_USER_TOKEN` +
  `user_token_context`, précédence explicite > ContextVar > M2M dans
  `call_hub_endpoint`), `MaskTokenQueryParamFilter` (JWT en query param
  jamais en clair dans les logs), fix front merge nested/flat
  `queryOptions`/`mutationOptions`, pont CustomEvent
  `open-message-archive`, dep runtime `faster-whisper>=1.0.3,<2.0`
  (dictée). 14 tests socle ajoutés (408 verts).
- Résidu release absorbé : badge README 0.82.21 (sync oublié du commit
  0.82.21, motif ff7ec5a) écrasé par le sync 0.82.22.

## [0.82.21] - 10 novembre 2026

### ✨ Pointeur HUBsocle 2.34.12

- `HUBsocle` → `c7af144` (2.34.12) : dep `shapely` (polygones GeoJSON
  secteurs/communes — exemple-app-16-api-v3, vague 6). Offline-first :
  la dep migre en runtime du socle, aucune app fine ne pip-installe
  au build.

## [0.82.20] - 10 novembre 2026

### Changed

- Pointeur **HUBsocle 2.34.11** — fix release : `sync_version.py` oublié au
  bump 2.34.10, fichiers dérivés (`backend/hub_socle/__version.py`,
  `frontend/package.json`) restés à 2.34.9 — toute image
  `poulidor/socle-api:2.34.10` construite rapportait `socle_version: 2.34.9`
  (constaté côté exemple-app-7 : `/api/health` sur pin 2.34.10).
  Entrée 2.34.10 du CHANGELOG socle également replacée sous le header.

## [0.82.19] - 10 novembre 2026

### Changed

- Pointeur **HUBsocle 2.34.10** — pin exact de la stack web :
  `fastapi==0.162.4` + `starlette==1.10.0` (dépendance directe déclarée).
  Motif : la fourchelle large faisait résoudre une version de fastapi
  différente à chaque build d'image socle (2.34.8 → 0.162.2, 2.34.9 →
  0.162.4) avec un changement de comportement d'inclusion des routers entre
  les deux — divergence silencieuse apps/envs de test vs prod (incident
  exemple-app-11 1.14.1). Toute montée fastapi/starlette passe désormais
  par une release socle explicite.

## [0.82.18] - 10 novembre 2026

### ✨ Pointeur HUBsocle 2.34.9

- `HUBsocle` → `e6e8230` (2.34.9) : dep `xlwt` (export XLS Excel
  97-2003 — exemple-app-17-v3, vague 5). Offline-first : la dep migre en
  runtime du socle, aucune app fine ne pip-installe au build.

## [0.82.17] - 10 novembre 2026

### ✨ Pointeur HUBsocle 2.34.8

- `HUBsocle` → `17eaa08` (2.34.8) : dep `reportlab` (génération PDF
  courriers devis/contrat — exemple-app-24-V2, vague 4) ; PyPDF2 obsolète
  migré vers `pypdf` côté app.

## [0.82.16] - 10 novembre 2026

### ✨ Pointeur HUBsocle 2.34.7

- `HUBsocle` → `282385d` (2.34.7) : deps métier apps fines offline-first
  vague 3 — `Pillow`, `Jinja2`, `weasyprint` (+ libs système
  Pango/Cairo/fontes dans l'image) pour exemple-app-1 ; `redis[hiredis]`,
  `deepdiff` pour le cadrage du proxy transparent.

## [0.82.15] - 10 novembre 2026

### ✨ Pointeur HUBsocle 2.34.6

- `HUBsocle` → `f03eae4` (2.34.6) : deps métier apps fines offline-first
  vague 2 — `numpy`, `scipy>=1.13,<1.18` (pin kstest), `odfpy`
  (exemple-app-9) et `pypdf` (exemple-app-23).

## [0.82.14] - 10 novembre 2026

### ✨ Pointeur HUBsocle 2.34.5

- `HUBsocle` → `2760329` (2.34.5) : deps métier apps fines offline-first —
  `extract-msg` (parsing .msg, migration exemple-app-26) et `lxml`
  (structure DOCX, migration exemple-app-8).

## [0.82.8] - 10 novembre 2026

### ✨ Pointeur HUB_base 3.85.3

- `HUB_base` → `77c4cc8e` (3.85.3) : rechargement automatique de la page admin
  après une mise à jour (verdict visible, compte à rebours 8 s, retour direct
  sur la vue admin ; en cas d'échec, journal + remède avant rechargement
  manuel).

## [0.82.9] - 10 novembre 2026
## [0.82.9] - 10 novembre 2026

### ⚡ Release de validation du centre de mises à jour

Aucun changement de contenu : cette release existe pour valider le flux complet
du bouton « Mettre à jour le Hub et le socle » en conditions réelles
(badge → clic → coupure → reconnexion → verdict).

## [0.82.6] - 10 novembre 2026
## [0.82.10] - 10 novembre 2026

### 🐛 Pointeur HUB_base 3.85.5 — GET /me livraison auto tolérante aux courses

- `HUB_base` → `2051ee7c` (3.85.5) : la livraison auto de l'inbox
  (`GET /api/messages/me`) absorbe l'`IntegrityError` de course
  (receipt créé par une requête simultanée entre le SELECT de page et le
  commit → UniqueViolation, 500 sur l'inbox — 1 occurrence 10/11 02:56).
  Rollback + réponse 200 ; le prochain GET refera proprement. +1 test,
  domaine messages 74 vert, suite hôte 1621 vert.

## [0.82.9] - 10 novembre 2026

### 🐛 Pointeurs HUB_base 3.85.4 + HUBsocle 2.34.4 — fin de l'incident nocturne (boucle d'atelier)

- `HUB_base` → `0b00e3f2` (3.85.4) : auto-approbation atelier par **fallback
  nom** d'app approuvée non-atelier — l'atelier `exemple-app-11-ws` ne
  trouvait jamais sa base (`exemple-app-11`, slug ≠ préfixe dérivé) et
  restait pending à vie (2019 réinscriptions legacy + 2523×403 +
  257×429 cette nuit). Renuméroté 3.85.4 : deux 3.85.3 sorties
  simultanément (conflit CHANGELOG résolu, les deux contenus conservés).
- `HUBsocle` → `d252ab9` (2.34.4) : **cooldown M2M** après 403
  persistants (60 s → 30 min exponentiel entre cycles applicatifs, levé
  au premier mint 200) — plus aucun martèlement register/token même en
  cas de futur cas imprévu.
- Résidus DB purgés (app `exemple-app-11-ws` + SA désactivé).

## [0.82.6] - 9 novembre 2026

### 🐛 Pointeur HUBsocle 2.34.3 — outbox skip GET

- `HUBsocle` → `9cef06a` (2.34.3) : la garantie outbox ne couvre plus que
  les écritures — un GET en échec (5xx / erreur réseau) n'est plus enfilé
  (le replay ne transporte pas les query params : incident 422 m2m/sync
  en boucle dans l'audit du Hub, cf. pointeur HUB_base 3.85.2 du même
  jour). +5 tests, suite backend 390 vert. Propagation aux apps à leur
  prochaine migration template.

## [0.82.5] - 9 novembre 2026

### 🐛 Pointeur HUB_base 3.85.2 — fix rate limit M2M par client_id

- `HUB_base` → `1d797028` (3.85.2) : fin des 429 en cascade sur `POST /api/auth/token`
  (incident 09/11, 84 erreurs visibles dans l'audit) — le compteur M2M interne
  est désormais keyé par **client_id** (20/60 s par service account) pour les
  IP de la whitelist Docker, les apps ne se bloquent plus entre elles ;
  compteur par IP 5/60 s inchangé pour l'externe. +2 tests, suite hôte 1618 vert.

## [0.82.4] - 9 novembre 2026

### 🐛 Pointeur hubctl 0.18.2

- `hubctl_src` → `c034f01` (0.18.2) : unit systemd update — `~/.docker` ajouté
  aux `ReadWritePaths` (le client docker buildx écrit son activité, bloqué par
  `ProtectHome=read-only` ⇒ build échoué au premier job réel, rollback propre).

## [0.82.3] - 9 novembre 2026
## [0.82.3] - 9 novembre 2026

### 🐛 Pointeur HUB_base 3.85.1 (dérivés de bump)

- `HUB_base` → `df896173` (3.85.1) : badge « divergé » corrigé + dérivés de bump
  (VERSION, INTEGRATION.md, index.html `?v=`, CHANGELOG) committés — le commit
  initial 3.85.1 n'avait embarqué que le fix (dérivés manqués, incident type
  ff7ec5a : `git add -A ':!secrets'` pathspec invalide sans interruption).

## [0.82.2] - 9 novembre 2026
## [0.82.2] - 9 novembre 2026

### 🐛 Pointeur HUB_base 3.85.1

- `HUB_base` → `f7e32407` (3.85.1) : badge « divergé » de l'onglet Mises à jour
  affiché à tort sur le méta aligné (tableau `[]` truthy en JavaScript).
  Constaté sur le déploiement réel 0.82.1.

## [0.82.1] - 9 novembre 2026
## [0.82.1] - 9 novembre 2026

### 🐛 Pointeur hubctl 0.18.1

- `hubctl_src` → `4b14b00` (0.18.1) : fix unit systemd `hubctl-update.service` —
  la home réelle dans `ReadWritePaths` (le raccourci home de systemd se résout
  à `/root` dans une unit système ⇒ crash 226/NAMESPACE au premier démarrage
  en prod). Bloquant pour le déploiement du centre de mises à jour.

## [0.82.0] - 9 novembre 2026
## [0.82.0] - 9 novembre 2026

### ⚡ Centre de mises à jour : pointeurs hubctl 0.18.0 + HUB_base 3.85.0

- `hubctl_src` → `d582078` (0.18.0) : **service hôte de mise à jour** `hubctl update --serve`
  (port 8778, pattern atelier : statut git par composant avec cache TTL, job persistant
  `~/.config/hubctl/update_state.json` exécutant strictement `hubctl update hub` —
  mêmes pré-checks et rollback CLI —, unit systemd `hubctl-update.service` installée
  via `hubctl init`, refus de cibles avec `--serve`, garde job obsolète, fix dry-run
  argparse). +28 tests.
- `HUB_base` → `e9e3f82b` (3.85.0) : **centre de mises à jour dans l'interface** —
  routes admin `/api/admin/system/*` (passthrough strict/tolérant, audit), badge
  navbar orange (admin), onglet « Mises à jour » (statut par composant, bouton unique
  « Mettre à jour le Hub et le socle », suivi live du log, reconnexion automatique
  pendant le redémarrage du Hub). +9 tests.
- `docs/ops/mise-a-jour.md` : section « Mise à jour via l'interface Hub »
  (prérequis `hubctl-update`, périmètre, arrêt systemd, voie de secours CLI) ;
  note couverture builds (une release HUBsocle/image exige `hubctl socle build`).

## [0.81.11] - 9 novembre 2026
## [0.81.11] - 9 novembre 2026

### ⚡ Pointeur HUB_base 3.84.0

- `HUB_base` → `4a5b7f29` (3.84.0) : **console notifications unifiée** — une seule
  page « Notifications » adaptée au rôle (Ma boîte pour tous / Gestion pour les
  admins, l'ancienne page admin Messages est absorbée). Suppression réelle côté
  destinataire (`hidden_at`, migration **065**), `/api/messages/me` paginé + filtré +
  regroupement SQL des alertes identiques ×N, purge avec comptage avant action
  (`purge-preview`, garde urgent non lu, scope actifs), actions rapides et bulk
  partout, fini le localStorage. Breaking assumé : `/me` répond désormais paginé
  (front du Hub migré dans la même release, contrat M2M intact). Déployé et
  vérifié : migration 065 en base, API servie en 3.84.0, front `?v=3.84.0`.

## [0.81.11] - 9 novembre 2026

### ⚡ Pointeur HUBsocle 2.34.2

- `HUBsocle` → `5271fbc` (2.34.2) : front socle — bandeau de messages
  non-lus réparé (normalisation de la réponse paginée du Hub
  `GET /api/messages/me`) ; détecté par l'E2E prod de exemple-app-18 1.1.2,
  impactait toutes les apps fines (TypeError console, MessageBanner vide).

## [0.81.10] - 9 novembre 2026

### ⚡ Pointeur HUBsocle 2.34.1

- `HUBsocle` → `2a98bcc` (2.34.1) : **splitter SQL des migrations conscient
  des blocs dollar-quoted** (plpgsql `$$…$$` / `$tag$…$tag$`) — un
  `CREATE FUNCTION` n'est plus tronqué au premier `;` de son corps
  (asyncpg « unterminated dollar-quoted string », migration jamais
  appliquée, re-jouée en échec à chaque boot). Exposé et validé par la
  migration full-text `005` de exemple-app-18 1.1.0 (première migration
  plpgsql app-side du parc) ; image `poulidor/socle-api:2.34.1` reconstruite
  et vérifiée in-image (`import hub_socle` = 2.34.1).

## [0.81.9] - 9 novembre 2026

### ⚡ Scrub des données privées résiduelles + auto-exclusion du scan

- Premier passage réel du job `no-private-data` (checkout réparé en
  0.81.8) : fuite détectée dans le CHANGELOG lui-même — l'entrée
  documentant l'opération de scrub citait les valeurs réelles (IP
  privées et publiques, un domaine client, un nom de client), dont deux
  vieilles entrées historiques (0.58.0, 0.33.0). 5 mentions scrubées,
  sens historique conservé (placeholders génériques).
- `oss-guard.yml` : exclusion du fichier du scan (`--exclude`) — le
  scan « données clients » matchait ses propres patterns (la regex cite
  littéralement une des données recherchées) et aurait échoué à jamais
  sur lui-même.
- Vérifié avant push : clone local sans submodules, les 4 checks du
  workflow exécutés à l'identique → verts.

## [0.81.8] - 9 novembre 2026

### ⚡ CI oss-guard sans clonage des submodules privés

- Job `no-private-data` : retrait de `submodules: recursive` — le
  `GITHUB_TOKEN` est scopé au méta-repo et ne peut pas cloner les dépôts
  privés de l'org (« Repository not found » au checkout : CI jamais verte
  depuis la création du workflow). Le scan « aucune donnée privée
  trackée » porte sur le contenu tracké du méta-repo ; les submodules
  n'y sont que des pointeurs (gitlinks), leur contenu n'est pas tracké
  ici.
- Job `coherence-release` : le check de présence des sous-modules vérifie
  désormais les gitlinks dans l'index (`git ls-files --stage`, mode
  160000) au lieu de `test -d` sur les répertoires, qui échouait sur un
  checkout sans initialisation des submodules.

## [0.81.7] - 9 novembre 2026

### ⚡ Pointeur HUB_base 3.83.3 — fix pic d'erreurs messages (payload alertes + unicité receipts)

- Sous-module `HUB_base` → `3.83.3` (`cfc21e7a`) : incident 09/11/2026
  (pic d'erreurs Hub, 42 erreurs/10 min sur `POST /api/messages/{id}/read`),
  deux causes racines : payload SSE des alertes admin sans `id` (le front
  rappelait /read avec `Date.now()` → overflow int32 asyncpg) et unicité
  (message_id, user_id) des read receipts jamais effective (create_all avant
  apply_migrations → doublons réels → « Multiple rows were found » en boucle).
  Fix : id du message persisté dans le payload SSE + index unique nommé
  (migration 064, dédoublonnage) + routes read/delivered/click tolérantes +
  garde front anti-ids invalides. Vérifié en prod dev : 43 erreurs/min au pic
  → 0 après déploiement. Détail : CHANGELOG HUB_base 3.83.3.

## [0.81.6] - 8 novembre 2026

### ⚡ Pointeur HUBsocle 2.34.0 + garde-fou anti-drift sous-modules

- Sous-module `HUBsocle` → `2.34.0` (`6b807f3`) : dép runtime `python-docx`
  du socle (rendu Word des apps fines, exemple-app-6). Release sous-module
  du 06/11/2026 (poussée vers origin) dont le pointeur méta n'avait pas suivi —
  régularisé.
- Nouveau garde-fou `scripts/parc-meta-check` : détecte drift de pointeur,
  WIP non commité dans un sous-module, agents actifs dans les registres
  (exit 1 = anomalie). À lancer en début de session et avant toute release méta.
- Skill `release-on-main` §5 durci : le bump méta après push d'un sous-module
  passe de « peut regrouper » à **OBLIGATOIRE et immédiat** (même session) —
  réponse à l'incident ci-dessus (drift resté invisible 2 jours).

## [0.81.5] - 8 novembre 2026

### ⚡ Pointeur HUB_base 3.83.2 — post-audit SSE (logs, alertes, M2M, hygiène DB)

- Sous-module `HUB_base` → `3.83.2` (`0eaa05a0`) : scrub token/beacon_token des
  access logs + rotation Docker (50 Mo × 3) ; compteur mémoire des 401 SSE
  (fin du trou noir de visibilité) ; rate limit `client_credentials` + TTL M2M
  60 min ; purge `user_sessions` 180 j + index `login_at` (migration 063) ;
  alertes admin sur seuils poussées via le canal messages (erreurs, auth,
  deadlocks, capacité SSE, apps offline — cooldown 30 min). Détail :
  CHANGELOG HUB_base 3.83.2.

## [0.81.4] - 8 novembre 2026

### ⚡ Pointeur HUB_base 3.83.1 — SSE anti-churn (présence en mémoire)

- Sous-module `HUB_base` → `3.83.1` (`d80525b4`) : instrumentation du flux SSE
  (cause de sortie + contexte de connexion), heartbeat en mémoire avec flush
  batché par le sweeper (1 tx/120 s), session réutilisée au reconnect
  (grâce 300 s). Le churn navigateur (~60 s, erratique) ne coûte plus aucune
  écriture DB — fin des deadlocks `user_sessions`/`app_usage_segments`
  (1 583 fermetures/24 h constatées pour 1 utilisateur). Détail :
  CHANGELOG HUB_base 3.83.1.

## [0.81.3] - 8 novembre 2026

### ⚡ Pointeurs HUB_base 3.83.0 + hubctl 0.17.0 — overrides atelier par app (fix durable Task 0)

- Sous-module `HUB_base` → `3.83.0` (`067c946a`) : fichier optionnel
  `APPS/X/.workshop.overrides.env` (committé par l'app) fusionné dans l'env compose
  `-ws` (create/maj/ship/remove) ; précédence `.env` prod < overrides < 8 clés
  contrat ; absent no-op, illisible warning, clés réservées ignorées. Fix durable
  du bug Task 0 (exemple-app : port prod 42690 re-tenté par l'atelier → restart
  loop). Détail : CHANGELOG HUB_base 3.83.0.
- Sous-module `hubctl_src` → `0.17.0` (`89171da`) : parité CLI du même mécanisme
  (`_ws_override_env`/`_ws_merge_env`) + correction au passage : `_create_workshop`
  passait `os.environ` complet au compose (contraire à la politique
  `_COMPOSE_ENV_ALLOWLIST`, incident 2026-09) → allowlist strict. Détail :
  CHANGELOG hubctl 0.17.0.
- App consumatrice : `exemple-app` 3.5.2 (hors sous-modules) — overrides committés
  5290/5291.
- Doc : skill parc `app-workshop-mover` — section « Overrides atelier par app ».

## [0.81.2] - 7 novembre 2026

### ⚡ Pointeur HUB_base 3.82.0 — unlink atelier protégé (EROFS), réconciliation fantômes/orphelins

- Sous-module `HUB_base` → `3.82.0` (merge `fix/atelier-ghost-cleanup`, release `f1f96b8f`) :
  fix des compteurs atelier incohérents (diagnostic 2026-11-07 : disque 1 / DB 11 / admin 0) —
  unlink `.workshop.env` protégé OSError (purge DB de la fiche `-ws` toujours exécutée),
  `GET /api/admin/atelier` expose `ghosts`/`orphans`, `POST /api/admin/atelier/reconcile`
  (purge cascade garde `is_workshop`), UI onglet Ateliers (purge fantômes + projets
  orphelins), sélecteur Mode admin en re-fetch serveur. Détail : CHANGELOG HUB_base 3.82.0.

## [0.81.1] - 6 novembre 2026

### ⚡ Pointeur HUB_base 3.81.0 — rôle par défaut viewer admin Hub + héritage atelier

- Sous-module `HUB_base` → `3.81.0` (merge `feat/role-defaut-admin-viewer`, release `0968631e`) :
  admin Hub sans rôle explicite → `viewer` par défaut (fini le « aucun rôle » au
  login/refresh et l'`admin` implicite divergent de `/launch`//sso) ; atelier `{X}-ws`
  hérite du rôle résolu de l'app de base (admin sans barrière d'accès ; non-admin avec
  activation `user_workshop_access`, défaut `user`) ; dashboard `list_apps` aligné.
  Détail : CHANGELOG HUB_base 3.81.0.

## [0.81.0] - 6 novembre 2026

### ⚙️ Charte Jellycode — mode natif avec regroupement des tâches logiques via subagents

- Point 7 de la charte (`.opencode/agent/jellycode.md`) : « Inline vs subagent » devient
  « Native, avec regroupement des tâches logiques via subagents » — après validation d'un
  plan, le mode natif regroupe les tâches logiques (même intention, mêmes fichiers, ou
  indépendantes) et les dispatche à des subagents (parallèle si indépendantes, séquence
  sinon) ; restent en inline : pilotage d'ensemble, décisions, intégration finale,
  vérification.
- Ligne miroir du persona synchronisée dans `AGENTS.md` ; description front-matter alignée.
- Les copies locales `APPS/*/.opencode/agent/jellycode.md` (gitignorées, versions anciennes
  du persona) seront réalignées lors des prochaines migrations d'app — choix utilisateur
  du 06/11/2026.
## [0.80.17] - 5 novembre 2026

### ⚙️ scripts/migration-oss.sh v3 — collisions untracked gérées

- `git checkout -f` lors du remplacement du dépôt : les fichiers non versionnés
  qui collident avec le nouvel arbre (ex. le script de migration récupéré à
  l'étape 1, `opencode.json` local) sont écrasés par la version du dépôt ;
  les données hors arbre (`.env*`, `APPS/`, `storage/`, `secrets/`, coffre,
  volumes) restent intacts.

## [0.80.16] - 5 novembre 2026

### ⚙️ scripts/migration-oss.sh v2 — auth client préservée + rollback automatique

| Élément | Détail |
|---------|--------|
| **Auth** | l'URL origin **existante** du déploiement est réutilisée (SSH/clé de déploiement) au lieu d'imposer HTTPS — l'ancienne version cassait l'authentification des clients |
| **Rollback** | tout échec (fetch, checkout, sous-modules) restaure automatiquement le `.git` d'origine (`.git.pre-oss-*`) |
| **Sous-modules** | checkout forcé puis réalignement sur `main` de chaque sous-module |
| **docs/ops/mise-a-jour.md** | étape 1 ajoutée : récupération du script par `git fetch` + `git show` (sans merge), ce qui fonctionne même sur les déploiements pré-purge |

## [0.80.15] - 5 novembre 2026

### ⚡ Hook gitleaks + runbook de migration clients post-purge OSS

| Élément | Détail |
|---------|--------|
| **scripts/hooks/** | `pre-commit-gitleaks.sh` (bloque les secrets stagés) + `install-hooks.sh` (chaînage sans casser les hooks existants) — activation : `./scripts/hooks/install-hooks.sh` |
| **scripts/migration-oss.sh** | assistant de migration unique pour les déploiements créés avant la purge OSS : remplace le dépôt git par un clone frais en préservant `.env*`, `APPS/`, `storage/`, `secrets/`, coffre, volumes (rollback trivial par `.git.pre-oss-*`) |
| **docs/ops/mise-a-jour.md** | section « Transition purge open source » : pourquoi `update hub` échoue sur les vieux déploiements, procédure en 5 étapes, rollbacks |
| **Pointeurs** | HUB_base **3.80.5** (hook gitleaks chaînable), HUBapp_TEMPLATE_base **2.35.6** (hub_mcp vendu 66 outils + hook gitleaks) |

> ℹ️ Les clients avec un hub déjà déployé : voir la section « Transition purge
> open source » de `docs/ops/mise-a-jour.md` — migration unique obligatoire
> avant le prochain `update hub` (le service en cours n'est pas impacté).

## [0.80.14] - 5 novembre 2026

### ⚡ Purge round 2 de l'historique (docs internes + IPs) + pointeurs

| Élément | Détail |
|---------|--------|
| **Historique réécrit** | 14 chemins internes purgés de toutes les branches (docs/superpowers, plans, specs, seed, campagnes, https-flotte, migration-legacy, guide-parc-poulidor…) — conservés localement (gitignore) |
| **IPs scrubées** | 4 IP privées réelles (plage 192.168.1.x) → RFC 5737 dans tout l'historique de HUB_base / HUBsocle / TEMPLATE / hub-mcp |
| **Branches accidentelles** | branches exotiques contenant du code d'apps privées supprimées des remotes (HUB_base, exemple-app-7, exemple-app-29…) |
| **Pointeurs** | HUB_base **3.80.4**, HUBsocle **2.33.3**, HUBapp_TEMPLATE_base **2.35.5**, HUBCSS **0.3.5**, hubctl_src **0.16.7**, hub-mcp **0.16.2** |

## [0.80.13] - 5 novembre 2026

### ⚡ Documentation open source — scrub final + community files + CI neutre

| Élément | Détail |
|---------|--------|
| **SECURITY.md + CODE_OF_CONDUCT.md** | politiques FR ajoutées à la racine (signalement privé, divulgation coordonnée, Contributor Covenant adapté) |
| **CI** | `.github/workflows/ci.yml` (runner self-hosted, clone SSH, sonde hub de prod) remplacée par `oss-guard.yml` neutre : pas d'IP privée trackée, pas de donnée client, cohérence VERSION/CHANGELOG, sous-modules présents |
| **README** | badge licence AGPLv3 (fini « projet interne »), table des composants à jour (3.80.x / 2.33.x / 2.35.x / 0.16.x / 0.3.x / 0.16.x), compteur MCP harmonisé à 66 (source : AST `hub_mcp/tools.py`), clone en HTTPS, APPS/ annoté « vide dans la distribution publique » |
| **skills .opencode** | noms d'applications clientes et de clients remplacés par des valeurs génériques ; domaine et IP réels remplacés par des placeholders ; liens morts vers specs purgées neutralisés |
| **CHANGELOG** | mentions du nom d'un client / chemin personnel scrubées |
| **Pointeurs** | HUB_base **3.80.4**, HUBsocle **2.33.3**, HUBapp_TEMPLATE_base **2.35.5**, HUBCSS **0.3.5**, hubctl_src **0.16.7**, hub-mcp **0.16.2** |

## [0.80.12] - 4 novembre 2026

### ⚙️ Scrub final plans VPN

- `docs/superpowers/plans/2026-06-28-vpn-wireguard-simplification.md` : assertions référençant le préfixe de l'ancienne clé d'exemple réécrites sur la clé dummy (le reste de l'historique déjà purgé en 0.80.11)

## [0.80.11] - 4 novembre 2026

### ⚡ Purge open source de l'historique (filter-repo) + pointeurs

| Élément | Détail |
|---------|--------|
| **Historique réécrit** | sessions agent (`.superpowers/`), rapports de migration client (`docs/migrationv1_rapport/`, `docs/handover/`, runbook local) et export d'environnement du Hub retirés de tout l'historique — conservés localement uniquement (gitignore) |
| **IPs internes scrubées** | IP du serveur et réseaux clients remplacés par les plages de documentation RFC 5737 (192.0.2.x / 198.51.100.x / 203.0.113.x) dans tout l'historique |
| **Clés des plans** | clés d'exemple des plans VPN/bastion remplacées par des paires/clés dummy générées |
| **Pointeurs** | `HUB_base` → **3.80.3** (scrub secrets SA + fixtures), `HUBapp_TEMPLATE_base` → **2.35.4** (token_preview générique) |

## [0.80.10] - 4 novembre 2026

### ⚡ Pointeur hubctl 0.16.6 — doctor tolérant liens lents / HTTPS sans identifiants

| Élément | Détail |
|---------|--------|
| **Pointeur** | `hubctl_src` → **0.16.6** : timeout git configurable (`HUBCTL_GIT_TIMEOUT`, défaut relevé 30 s → 120 s), `TimeoutExpired` converti en Finding explicite (fini le crash `Command [...] timed out`), fetch non interactif (`GIT_TERMINAL_PROMPT=0`) et remède SSH/credential helper sur remote HTTPS sans identifiants — retours serveur client (production) |
| **Livrable client** | après `git pull` + `./hubctl update hub`, `./hubctl doctor` ne bloque plus sur connexion lente et diagnostique proprement les remotes HTTPS sans credentials |

## [0.80.9] - 4 novembre 2026

### ⚡ sync-parc-version.sh — le bump méta resynchronise la version affichée (release-on-main)

- **Nouveau script `scripts/sync-parc-version.sh`** (méta-repo) : `sync <version>`
  écrit la version dans le badge README, `PARC_VERSION` (`guide.js`) et les footers
  `data-parc-version` des pages `docs/guide-hub/` ; `--check [<version>]` compare à
  `VERSION` et sort 1 avec le détail fichier/fichier en cas de drift. Idempotent,
  tolérant aux fichiers absents, exit 2 sur usage invalide.
- **Skill `release-on-main` (cas 4, méta-repo)** : le resync de la version affichée
  devient une étape du bump — fichiers dérivés à inclure au commit de release —
  avec une entrée garde-fou documentant le drift réel (0.66.9 affiché pour un parc
  en 0.80.x, 14 versions de retard, constaté le 2026-11-04 ; éditions manuelles
  proscrites pendant une release).
- **Rattrapage du drift** : version affichée resynchronisée 0.80.6 → 0.80.8
  (commit `1a3aa5a`), puis 0.80.9 par ce release via le script — première
  exécution du flux complet. Tests : rouge (drift détecté sur 14 fichiers),
  vert (sync + `--check` sain), idempotence, usages invalides.

## [0.80.8] - 4 novembre 2026

### ⚡ Conformité juridique open source (double licence) + pointeurs

Préparation de la publication publique du parc — aucune logique métier modifiée :

| Élément | Détail |
|---------|--------|
| **Double licence** | `LICENSE` (**AGPLv3**, cœur du HUB) + `LICENSE-TEMPLATE` (**MIT**, gabarit `HUBapp_TEMPLATE_base` et design system HUBCSS — les apps créées avec le gabarit restent 100 % la propriété du développeur) |
| **Marque** | `TRADEMARK.md` : noms (« Le HUB », « POULIDOR Hub »), logos et identité visuelle réservés — tout fork public doit changer de nom et retirer les logos |
| **Contributions** | `CLA.md` (double licensing AGPLv3/commercial) + `CONTRIBUTING.md` (signature du CLA obligatoire dans chaque PR) |
| **En-têtes SPDX** | AGPLv3 sur les 98 sources du méta-repo ; script réutilisable `scripts/apply_license_headers.py` (insertion octets, shebang/coding préservés, dry-run par défaut) |
| **README** | Section « ⚖️ Licence & Modèle Open Source » (remplace la mention « projet interne ») |
| **Pointeurs** | HUB_base **3.80.1** · HUBsocle **2.33.2** · hub-mcp **0.16.1** · Hubctl **0.16.5** · HUBapp_TEMPLATE_base **2.35.3** · HUBCSS **0.3.4** — licences AGPLv3/MIT + en-têtes SPDX appliquées dans chaque repo |

## [0.80.7] - 4 novembre 2026

### 📚 Doc — routine de mise à jour par version (README) + captures du Hub + guides d'installation

- **README « Mise à jour du parc » réécrit** autour de la routine officielle
  (`hubctl doctor [--fix]` → `update hub` (bloquant) → `update all` → `./hub.sh status`,
  cf. 0.74.10) avec un tableau **« selon l'ancienneté de votre installation »** :
  ≥ 0.74.10 → routine directe ; hubctl présent < 0.74.10 → pull méta+submodules puis
  routine ; pré-hubctl (< 0.10.0, été 2026) → `sudo ./install.sh` puis bascule ;
  cas « historique réécrit » (purge 26/10/2026) → réalignement du clone. Renvoi vers
  `docs/ops/mise-a-jour.md` (interdits, sémantique `update hub`). `update-hub.sh`
  rappelé déprécié.
- **`docs/guide-hub/presentation.html` enrichie** : 8 captures d'écran du Hub
  (portail de connexion, Mes Applications, Santé des Applications, admin
  Applications/Configuration, Ateliers, Coffre hubctl, Audit) intégrées aux sections
  via `figure.shot` (statique, aucune animation) + nouvelle section
  **« Guides d'installation »** (install.sh tout-en-un, `hubctl init`, installation
  manuelle, ajout d'app seed/create_app/IA, mise à jour d'une installation existante)
  + renvoi `docs/ops/mise-a-jour.md` dans la table doc. Captures prises sur le Hub
  local v3.79.3 (1440×900 JPEG, 576 Ko au total, `assets/screenshots/`).
- **Resync de la version affichée** : badge README + `PARC_VERSION` (`guide.js`) +
  fallbacks `data-parc-version` des 12 pages guide-hub, 0.66.9 → 0.80.6 (mécanisme
  toujours manuel — à resynchroniser à chaque release).
- **`.gitignore`** : `.openchamber/` (artefacts locaux OpenChamber : captures, état).

## [0.80.6] - 4 novembre 2026

### 🔧 Pointeur hub-mcp 0.16.0 — profils MCP everyday/support/full + hub_parc_state

- **`hub-mcp` → 0.16.0** : profils d'exposition MCP (`everyday` 21 outils par défaut,
  `support` 49, `full` 66 ; `--profile` / `HUB_MCP_PROFILE`, bascule à chaud via
  `opencode.json`) et nouvel outil `hub_parc_state` (état compact du parc en 1 appel,
  dégradation gracieuse, formats réels du Hub). Détail : CHANGELOG hub-mcp 0.16.0.
- Breaking assumé côté consommateurs MCP : défaut `full` → `everyday` ; les apps
  basculent à la prochaine sync de leur copie `hub_mcp/` (`make sync-hub-tooling`).

---

## [0.82.13] - 10 novembre 2026

### 🐛 Pointeur HUB_base 3.85.8 — résolution structurelle du groupe dédupliqué

- `HUB_base` → `ac5eb0d5` (3.85.8) : l'archivage, la restauration et la
  suppression (définitive ou en masse) d'une notification groupée (×N)
  traitent désormais la pile entière — même défaut que le mark-read/suppression
  destinataire de 3.85.6, corrigé structurellement : source unique de la clé de
  déduplication (`_group_partition`/`_group_key_conditions`), résolveur
  générique `_resolve_group` à deux périmètres (destinataire/admin), toutes
  les actions destinataires et admin passent dessus. Front Gestion : toasts au
  compte réel. +4 tests, domaine messages 66 vert (hôte), suite docker
  1564 vert.

---

## [0.82.12] - 10 novembre 2026

### ✨ Pointeur HUB_base 3.85.7 — retrait de l'onglet « Messages » de la navbar du Hub

- `HUB_base` → `a7f4bded` (3.85.7) : l'onglet « Messages » de la navbar du Hub
  est retiré — la console notifications unifiée (Ma boîte / Gestion) reste
  accessible depuis la cloche 🔔. Badge cloche conservé, fetch de stats mort
  supprimé ; la préférence « badge navbar par priorité » ne pilote plus
  d'affichage (retrait à décider séparément).

---

## [0.82.11] - 10 novembre 2026

### 🐛 Pointeur HUB_base 3.85.6 — actions groupées sur les notifications dédupliquées

- `HUB_base` → `039b84af` (3.85.6) : « Marquer lu » et « Supprimer » sur les
  notifications groupées (×N) propagent désormais à toute la pile (propagation
  au groupe dédupliqué titre+priorité+expéditeur, strictement per-user) — fin
  des badges « Non lu » persistants et des lignes réapparaissant après
  suppression ; toasts comptant les occurrences réellement traitées.
  +5 tests ; domaine messages 62 vert (hôte, main fusionné avec 3.85.5) ;
  suite docker 1555 vert (échecs préexistants vpn_dns/workshop_overrides
  documentés : env hôte, non liés).

---

## [0.80.5] - 4 novembre 2026

### 🔧 Pointeur hubctl_src 0.16.4 — fix doctor (NameError)

- **`hubctl_src` → 0.16.4** : `hubctl doctor` plantait systématiquement
  depuis son introduction (0.12.0) avec `name 'action_doctor' is not
  defined` — la fonction existait dans `actions.py` mais l'import nommé
  de `__main__.py` ne la listait pas. La première étape de la routine de
  mise à jour (`doctor` → `update hub` → `update all`) est de nouveau
  opérationnelle ; test de régression sur le câblage CLI inclus.

---

## [0.79.1] - 2 novembre 2026

### 📚 Skill migrate-app-to-socle — bascule auth front (pièges exemple-app-2 1.60.0)

- **`.opencode/skills/migrate-app-to-socle/SKILL.md`** (étape 5 + table
  « Pièges payés » + Verification) : la recette ne couvrait pas la
  bascule auth du front — l'app exemple-app-2 1.60.0 a déployé un crash
  généralisé (« useAuth must be used within an AuthProvider ») malgré
  les gates existants.
- **Nouvelle règle : cohérence auth binaire** — un composant socle qui
  appelle `useAuth` ne fonctionne jamais avec un `AuthProvider` forké
  (deux `createContext` distincts) ; si le fork est conservé, les
  composants auth-socle (`MessageBanner`, `MessageArchive`,
  `LoginPrompt`) restent des copies fork locale.
- `user` socle = payload JWT (`sub`/`apps`/`exp`), pas la réponse
  `/auth/me` du fork (`role`/`roles[]`) → grep d'audit + conversion
  `hasMinRole`/`getAppRole` (régression de droits silencieuse).
- Pattern couche de compat `useAppAuth` (mappe `isAdmin()`/`canWrite()`
  /`isViewer()`/`loading` sur les primitives socle) pour les apps à
  fork diffus ; front axios conservé : alignement clé `hub_token` +
  refresh JSON `/api/auth/token/refresh` + garde d'adoption.
- **Verification renforcée** : « page HTTPS 200 + rendu vérifié » (une
  SPA crashée au boot répond 200 — c'est exactement ce qui a filtré) +
  technique du smoke JWT factice (`dist/` statique + `?token=`).
- Skill validé par test d'application subagent fresh-context (GREEN) sur
  le scénario réel de l'incident (RED documenté : exemple-app-2 1.60.0).

---

## [0.80.4] - 3 novembre 2026

### 🔧 Pointeur HUB_base 3.79.3 — fix data-args vue routage

- **`HUB_base` → 3.79.3** : `data-args="$el"` sur les handlers de la vue
  routage (TypeError au clic — sélection d'app et actions inertes) + bump
  cache-busting des assets.

---

## [0.80.3] - 3 novembre 2026

### 🔧 Pointeur HUB_base 3.79.2 — hotfix retry des reloads au boot

- **`HUB_base` → 3.79.2** : hub-api peut finir son boot avant
  hub-frontend/hub-dns → les reloads de publication sont retentés au lieu de
  poser une erreur 409 persistante dans la vue routage.

---

## [0.80.2] - 3 novembre 2026

### 🔧 Pointeur HUB_base — fix pass review indépendant (chantier B)

- **`HUB_base` → 3.79.1** : correctifs du review indépendant — refs DOM
  mortes après retrait des vues ports/réseau (création d'app et init admin
  refonctionnent), validation 400 des collisions slug/routage à la création,
  dnsmasq `local-service` (pas de résolveur ouvert) + `bind-dynamic`
  (hot-plug wg0), dossiers de publication trackés (install fresh),
  `routing_last_error` complet, opérations bloquantes hors event loop.

---

## [0.80.1] - 3 novembre 2026

### 🔧 Pointeur HUB_base — zone DNS en format hosts (addn-hosts)

- **`HUB_base` → 3.79.1** (`cf347cd`) : la zone DNS générée passe en format
  hosts (`addn-hosts`) — le `conf-dir=<dir>,*` de la build alpine ne chargeait
  pas les fichiers (résolution inopérante sur le banc) ; résolution
  host→IP pour les lignes address (host.docker.internal, noms LAN).
- Vérifié live après re-apply : résolution des noms du parc + forward externe,
  SNI 200.

---

## [0.80.0] - 3 novembre 2026

### 🌐 Pointeur HUB_base 3.79.0 — routage par noms DNS + vue « Accès & routage » (chantier B)

- **`HUB_base` → 3.79.0** (`c4b68ae`) : les apps deviennent joignables en
  `https://<slug>.<zone>` (dnsmasq `hub-dns` + vhosts SNI générés + wildcard
  PKI) ; nouvelle vue admin « Accès & routage » (remplace l'onglet Réseau et la
  modal Pool de ports ; ports en lecture seule) ; création d'app sans saisie de
  ports ; WireGuard pousse le DNS du hub ; services tiers visibles (application métier
  migrée) ; création sans ports = allocation automatique.
- Vérification live : résolution 42 noms via le résolveur (VPN), SNI cert
  wildcard « Verification OK » → app 200, renommage live régénéré.
- Voir le CHANGELOG HUB_base v3.79.0 pour le détail complet.

---

## [0.79.0] - 2 novembre 2026

### 🔒 Pointeur HUB_base 3.78.0 — accès Docker via proxy filtré (chantier A 1a)

- **`HUB_base` → 3.78.0** (`a04e86e`) : plus aucun montage direct de
  `/var/run/docker.sock` sur `hub-api` — nouveau service `docker-socket-proxy`
  (tecnativa `v0.5.0`), whitelist issue d'un audit des appels réels
  (familles secrets/swarm/services/tasks/nodes/plugins/commit/configs/
  distribution/auth fermées), garde-fou pytest anti-régression, doc
  `HUB_base/docs/DOCKER_SOCKET_PROXY.md`. `HOST_DOCKER_GID` obsolète.
- Voir le CHANGELOG HUB_base v3.78.0 pour le détail complet (vérification
  live incluse : matrice 403/200, scan, exec VPN, build buildx, `down -v`).

---

## [0.78.12] - 2 novembre 2026

### 📄 Docs développeur à jour — hubctl 0.16.3, Hub 3.77.6, template 2.35 (app fine)

- **`docs/guide-parc-poulidor.md`** (revue intégrale) : snapshot versions au
  2 novembre 2026 (parc 0.78.11, hubctl 0.16.3, Hub 3.77.6, socle 2.33.0,
  template 2.35.2) ; conversion du template en app fine (2.35.0) encadrée
  (§1.1, §4) ; hubctl 15 sous-commandes — `doctor` (0.12.0),
  `atelier --close-all / --serve / --host / --port / --token-file`
  (0.13-0.15), service hôte `hubctl-atelier` auto-installé
  (0.16.0/0.16.3), `update` ciblé + mode explicite `--dev/--prod`
  (0.11/0.12) ; PRA : voie scriptable
  `ADMIN_PASSWORD=… pra-restore --yes --force --apps all` + fiabilisations
  0.16.1/0.16.2 + **prérequis `./hubctl socle build`** sur machine
  reconstruite (apps fines, offline-first) ; Hub : évolutions 3.62→3.77.6
  (ateliers pilotés admin 3.75.0, coffre piloté UI 3.77.0, ateliers exclus
  des sauvegardes 3.77.6), 31 routeurs ; `hub.sh update` délègue à
  `hubctl update hub` (`update-hub.sh` déprécié) ; Makefile template :
  40 cibles (`pull`, `update-ds` remplace `refresh-design-seed`) ; renvois
  ajoutés (notice-coffre-hubctl.md, ops/mise-a-jour.md,
  HUBsocle/docs/REFERENCE-APP-FINE.md, skill migrate-app-to-socle).
- **`docs/visualDev_guide.html`** : mêmes mises à jour en version illustrée
  (hubctl 0.16.3, atelier --close-all, PRA + socle build).
- **`docs/guide-developpement-template.md`** : synchronisation template
  2.35.2 — bannière app fine, modes INITIALISE réels, structure backend
  app fine, plages migrations (app 001-08x / socle 090+),
  `APP_SOCLE_VERSION`, Makefile (build = sync-env + socle build, `pull`,
  `update-ds`), suite de tests réelle (5 fichiers + suite socle).
- **`docs/notice-coffre-hubctl.md`** : voie scriptable `pra-restore`
  (hubctl 0.16.1).
- `docs/ops/mise-a-jour.md` : déjà à jour (aucun changement).

## [0.78.9] - 1er novembre 2026

### 📄 Pointeur HUBsocle 2.30.7 — endpoint /api/migrations + index outbox target_slug

- **HUBsocle 2.30.7** : `GET /api/migrations` (admin, contenu de
  `schema_migrations`) + migration socle `091_outbox_index_target_slug.sql`
  (index `outbox(target_slug)`, diagnostic M2M « qui appelle quel slug »).
- **Banc de confiance parc** : première montée de socle testée en rollout sur
  les **7 apps fines** (canary-socle, exemple-app-13, exemple-app-19,
  exemple-app-11 2.29.0→2.30.7, exports, exemple-app-10, exemple-app-5) —
  7/7 healthy, `socle_version` 2.30.7, migration 091 appliquée exactement une
  fois par app, hub reconnecté. Détail : quirk Makefile exemple-app-5
  (l'alignement socle est appelé par la cible `help`, pas `sync-env`).

## [0.78.8] - 1er novembre 2026

### 📄 Skill `migrate-app-to-socle` — REX exports + exemple-app-5 · pointeur HUBsocle 2.30.6

- **HUBsocle 2.30.6** (docs) : `REFERENCE-APP-FINE.md` enrichi du REX des
  migrations exports 0.5.x et exemple-app-5 0.22.0 (tâche asyncio métier dans
  `lifespan_extra`, stratégie proportionnée flush/commit pour gros métier,
  8 nouveaux pièges §8).
- **Skill `migrate-app-to-socle`** : étape 2 (sync_version.py socle
  obligatoire — image avec `__version.py` en retard payée 2.30.2→2.30.4 ;
  deps de TEST en runtime du socle), étape 3 (tâche asyncio dans
  `lifespan_extra`, extraction endpoint métier d'un router socle forké,
  `utils.py` hybride, stratégie proportionnée flush/commit, verdict « champ
  Settings mort » par usage runtime), étape 4 (chown `USER root`,
  `XDIST_DOCKER_WORKERS ?= 2`, overlay dev à créer si absent), étape 7
  (sonde des contrats exposés aux consommateurs), + 7 nouveaux pièges.

## [0.78.7] - 31 octobre 2026
## [0.78.7] - 31 octobre 2026

### 📄 Skill `migrate-app-to-socle` — capitalisation REX exemple-app-13 · pointeur HUBsocle 2.30.2

- **HUBsocle 2.30.2** (docs-only) : `REFERENCE-APP-FINE.md` enrichi du retour
  d'expérience de la migration exemple-app-13 0.17.0 — migrations app
  auto-appliquées depuis `/app/migrations` (jamais dans `migration_hooks`,
  qui tournent avant `init_db` ; seeds → `lifespan_extra`), audit `flush()`
  sans `commit()` des handlers fork (§3), 5 nouveaux pièges §8 (volumes
  d'app migrée sous noms historiques, `APP_SLUG` réel ≠ slug déduit du fork,
  slugs M2M renommés, mocks de tests métier).
- **Skill `migrate-app-to-socle`** aligné sur le même REX : étape 3
  (migrations SQL vs hooks, seeds, purge `entrypoint.sh`, audit commit),
  étape 4 (volumes historiques préservés, overlay dev avec contexte socle,
  `.dockerignore`), étape 7 (sonde M2M sortante dans le conteneur),
  6 nouveaux pièges au tableau, vérification étendue (sonde M2M +
  `schema_migrations`).

## [0.78.6] - 31 octobre 2026

### 🔐 Pointeur HUB_base 3.77.5 — le Hub redirige HTTP → HTTPS

- **HUB_base 3.77.5** (37734c4) : le bloc `:80` de `nginx-ssl.conf` ne sert
  plus le Hub en clair — simple `return 301` vers `https://$host:$HUB_HTTPS_PORT`
  (substitué par l'entrypoint ; `HUB_HTTPS_PORT` désormais passé au conteneur
  `hub-frontend`). Front, `/api/`, SSE et uploads restent intégralement servis
  en :443 ; les flux machine (:8000 interne, ALLOWED_ORIGINS https) ne cassent
  pas. Vérifié live : 301 sur localhost + LAN IP, 200/health/SSE en HTTPS.
- Cohérence parc : socle (canari) et template (exemple-app-2) redirigeaient déjà
  (`return 301` + `HTTPS_ENABLED=true`) — le Hub était le dernier maillon.

---

## [0.78.12] - 2 novembre 2026

### 📄 Pointeur HUBsocle 2.33.1 — storage save_bytes_at_path

- **HUBsocle 2.33.1** : `StorageManager.save_bytes_at_path` (écriture à
  chemin relatif exact, anti-traversée) — restauration backup des fichiers
  métier exemple-app-2 à leur emplacement d'origine. Image vérifiée 2.33.1.

## [0.78.11] - 1er novembre 2026

### 📄 Pointeur HUBsocle 2.33.0 — deps métier apps fines + peerDeps React 19

- **HUBsocle 2.33.0** : dependencies runtime `sqlmodel`, `pandas`,
  `openpyxl`, `xlrd`, `typer`, `passlib[bcrypt]`, `bcrypt` (offline-first,
  apps fines migrées — vague B8, exemple-app-2) + peerDeps front en bornes basses
  (`react >=18.2.0` accepte React 19, `lucide-react >=0.460.0`).
- Image vérifiée : `hub_socle 2.33.0`, imports OK dans
  `poulidor/socle-api:2.33.0`.

## [0.78.10] - 1er novembre 2026

### 📄 Pointeur HUB_base 3.77.6 — exclusion des ateliers -ws des sauvegardes

- **HUB_base 3.77.6** : les ateliers (`{slug}-ws`) ne sont plus sauvegardés ni
  listés — GET /api/admin/backups (liste + totaux), GET /api/admin/backups/stats,
  gardes 400 sur trigger et push M2M, choke-point `perform_app_backup`, filtres
  SQL scheduler cron + snapshots. 6 tests TDD, suite verte (1463 hôte / 1419+1 Docker).

---

## [0.78.5] - 31 octobre 2026

### ⚡ install.sh : rendu de l'unit hubctl-atelier (placeholders user/parc)

- **Corrigé** : la section 3c de `install.sh` copiait verbatim le gabarit
  `hubctl-atelier.service` (User=admin + chemin canonique `%h` en dur → unit
  non démarrable sur les hôtes où le parc n'appartient pas à « admin » ; menu
  Coffre du Hub resté en « service injoignable »). Elle rend désormais l'unit
  (`sed` `@REAL_USER@`→`$REAL_USER`, `@PARC_ROOT@`→`$ROOT_DIR`) avant
  install+enable, la met à jour si le rendu diffère (cmp), et reste
  idempotente/jamais fatale (mktemp/sed gardés sous `set -euo pipefail`).
- **Pointeur hubctl 0.16.3** (7e0c381) : même correction côté `hubctl init`
  (gabarit à placeholders `@REAL_USER@`/`@PARC_ROOT@`, rendu persistant
  `packaging/.rendered/`, README « Serveur hôte » réécrit, 13 tests dont un
  garde-fou anti-régression sur le gabarit livré).

---

## [0.78.4] - 31 octobre 2026

### ⚡ Pointeur HUBsocle 2.29.2 → 2.30.1

- Canari prod rebâti sur le socle 2.30.1 (inclut 2.29.3 : restauration
  silencieuse de session + auto-SSO au boot — la page sentinelle ne
  re-demande plus de login quand une session Hub existe) + hygiène de
  release (rattrapages CHANGELOG, lap de version corrigé).

---
## [0.78.4] - 31 octobre 2026

### ⚡ Pointeurs sous-modules — hygiène de versions

- **HUBsocle 2.30.1** (04bdb89) : correction d'un lap de version (la release
  docs 2.29.4 était bumpée depuis une base pré-2.30.0 → VERSION en retrait sur
  main) + entrées CHANGELOG rétroactives pour 2.30.0 (INITIALISE --github /
  --adopt) et 2.29.2 (backup sync-from-hub JSON body, 422 Hub), badge README
  aligné.
- **HUBapp_TEMPLATE_base 2.35.2** (7228e66) : `frontend/package-lock.json`
  resté en 2.34.0 → aligné sur la version courante (plus de diff parasite au
  `npm install`), badge README aligné.
- **Répare le doublon 0.78.3** : le gitlink HUBsocle 2.30.0 annoncé par la
  seconde 0.78.3 (ad618ef) avait été oublié du commit (CHANGELOG seul modifié) —
  il est porté ici via HUBsocle 2.30.1 (⊇ 2.30.0). Entrées [0.78.3] fusionnées.

## [0.78.3] - 31 octobre 2026

### ⚡ Pointeurs sous-modules — deux releases le même jour (collision sessions)

Deux releases distinctes ont porté le numéro 0.78.3 :

- **27f52c6** : **HUBsocle 2.29.3** (44f9ba9) — restauration silencieuse de
  session au boot (refresh_token stocké) + auto-SSO gardé (anti-boucle, sonde
  health/detailed) : ouvrir une app sans écran « Se connecter » quand la
  session est valide ; plus d'éjection ?action=logout en cas de refresh mort.
  + **HUBapp_TEMPLATE_base 2.35.1** (60cfa65) — accueil à un seul en-tête (fin
  du PageHeader doublant la barre app) + état « Connexion au Hub... » pendant
  le boot d'auth. Requiert socle 2.29.3.
- **ad618ef** : **HUBsocle 2.29.2 → 2.30.0** — INITIALISE v2 : `--github <org>`
  (création repo distant + push) et `--adopt` (reprendre un clone « Use this
  template ») ; HUBapp_TEMPLATE_base marqué Template repository. ⚠️ Le gitlink
  2.30.0 annoncé a été oublié du commit (CHANGELOG seul modifié) — porté par
  0.78.4 (2.30.1 ⊇ 2.30.0).

---
## [0.78.2] - 31 octobre 2026

### ⚡ HubCanari dans le fleet seed

- **seed-apps.yaml** : ajout de `HubCanari.git` — l'app canari de validation
  du socle (20 checks, v0.2.0, déployée en sentinelle `profile=safe` sur le
  Hub de prod) devient gérable par `hubctl seed`.

---
## [0.78.1] - 30 octobre 2026

### ⚡ App canari `canary-socle` — validation du socle en conditions réelles

- **Spec + plans** : `docs/superpowers/specs/2026-10-30-canary-socle-validation-design.md`
  (+ 2 plans) — l'app canari de validation du socle est créée et verte.
- **Pointeur HUBsocle 2.29.1** (docs-only : référence app fine mise à jour —
  le canari existe de nouveau). Pins des apps inchangés (2.29.0).
- **APPS/canary-socle** (repo dédié, v0.1.0) : module `validation/` 12 checks
  (JWT crypto réelle via JWKS, SSE réel, notifications M2M, backup round-trip,
  outbox, certs PKI, discovery…), endpoints `/api/validation/*` (profils
  safe/full), banc E2E isolé `pouly-banc` (exit code CI) — **E2E 9 pass ·
  0 fail · 3 warn attendus**. Suite 45/45.

---
## [0.78.0] - 30 octobre 2026

### ⚡ Nouveau skill `migrate-app-to-socle` — recette de conversion app fine (vague B8)

- **Ajouté** : skill parc `.opencode/skills/migrate-app-to-socle/` — la recette de migration d'une app fork vers l'app fine (audit d'entrées create_app, purge transverses, migrations inline → hooks, infra socle, frontend @poulidor/hub-socle, conftest hermétique §4 + canari, release + banc), avec la table des **12 pièges payés** pendant les conversions réelles (slug de test codé en dur, MagicMock awaité, dérivés de bump, add -A relatif, project name compose en worktree, symlink npm, extensions d'imports Rollup, opt-in réparation volumes…)
- **Source** : capitalisation des conversions réelles de la session (template 2.35.0, exemple-app-19 T1-T4, socle 2.28/2.29) — la vérification GREEN continue se fera sur exemple-app-10 (G1-G3)

---
## [0.77.7] - 30 octobre 2026

### ⚡ Pointeur HUBsocle 2.28.0 → 2.29.0 — upstream extensions de l'app exemple-app-25 + exemple-app-10

- **Pointeur HUBsocle 2.29.0** (pré-requis vague B8-1) : restore clear_existing FK-safe (ordre topologique inverse + savepoint par DELETE — bugs 06/09 et 24/10), `require_role_or_service` + claim JWT `roles`, `hub_client.resolve_service_slug` (slugs suffixés lab), credentials M2M depuis l'env. Suite 323 → 342 tests. Banc HFT vert (1.9.3 sur socle 2.29.0, 295 tests).

---
## [0.77.6] - 30 octobre 2026

### ⚡ Pointeur HUBapp_TEMPLATE_base 2.34.0 → 2.35.0 — le template devient app fine (fin de la duplication à la source)

- **Pointeur template 2.35.0** : conversion app fine sur HUBsocle 2.28 — `Dockerfile.backend` `FROM poulidor/socle-api`, `main.py` = `create_app()`, −16 540 lignes (+365), frontend sur `@poulidor/hub-socle`, conftest hermétique + canari 7 tests. Toute app créée depuis ce template naît synchronisée au socle (`APP_SOCLE_VERSION`, alignée par `make sync-env`). Smoke create_app validé : app neuve boot du premier coup (ports Hub, health OK).
- Suite template 27 tests (le reste vit au socle : 323). Prochaine étape : migration par vagues des apps existantes (exemple-app-26, exemple-app-8, exports).

---
## [0.77.5] - 30 octobre 2026

### ⚡ Pointeur HUBsocle 2.28.0 (+1) — dérivés VERSION oubliés au bump

- **Correctif release** : `__version.py` et `frontend/package.json` du socle restaient à 2.27.0 après le bump 2.28.0 (dérivés `sync_version.py` non relancés — incident-type `ff7ec5a`) → l'image `poulidor/socle-api:2.28.0` initiale embarquait le paquet 2.27.0. Rebuild `--force` sur la base corrigée ; banc HFT relancé.

---
## [0.77.4] - 30 octobre 2026

### ⚡ Pointeur HUBsocle 2.27.0 → 2.28.0 — absorption des durcissements template (phase A conversion app fine)

- **Pointeur HUBsocle 2.28.0** : le socle absorbe 8 durcissements du template en un seul exemplaire — auth JWKS async-safe (cache kid:PEM, fetch hors loop, retry unique, `require_role` fail-closed), migrations strictes (splitter apostrophes/chaînes, échec partiel = non marquée), storage confiné (anti-traversée get/delete), outbox crash-safe (claims expirés repris 600 s, SKIP LOCKED), hub_client version-aware (ré-enregistrement si version changée), backup download FileResponse (fin du ZIP en RAM), allowlist IA `m2m_share` câblée au catalogue (défaut fermé), entrypoint `/app/DATA`, pydantic v2
- Suite socle 256 → **323 tests** ; revue de branche indépendante (verdict MERGE après fix, I-2 câblage corrigé) ; banc de qualification exemple-app-11 en cours (pin `APP_SOCLE_VERSION=2.28.0`)

---
## [0.77.2] - 29 octobre 2026

### ⚡ Pointeur hubctl 0.16.1 — pra-restore fiabilisé (validé sur VM Lab)

- **Pointeur hubctl 0.16.1** : fixes du pipeline `pra-restore` trouvés et validés par un test PRA réel sur VM Lab (restauration complète du kit sur serveur neuf) — ligne `hub_snapshots` insérée et vérifiée (checks psql en tuples-only : le faux « déjà présente » sur table vide est mort), échecs de restauration côté hub-api détectés (re-scan post-healthy, rc ≠ 0 au lieu d'un « PRA terminé. » mensonger), voie scriptable documentée (`--apps all` + `ADMIN_PASSWORD`)
- Test VM : install neuf → pra-restore → **users=7, applications=19, SA=23 restaurés, hub healthy 3.77.1, RC 0 honnête** ; un échec volontairement provoqué sort désormais rc ≠ 0 avec message clair

---
## [0.77.3] - 29 octobre 2026

### ⚡ Pointeur HUB_base 3.77.2 → 3.77.4 — snapshots streaming (anti-OOM)

- **HUB_base 3.77.2** : fix OOM kill du container hub-api (memcg 2 Go) pendant
  l'assemblage des snapshots — pipeline zstd / AES-GCM / sha256 passé en
  streaming (payload multi-Go jamais entier en RAM), assemble/encrypt/checksum
  hors event loop. Cause de l'incident du 29/10 17:52 : snapshot 26 apps
  (4,4 Go) → OOM kernel → redémarrage Hub → snapshot « interrompu ».
- **HUB_base 3.77.3 / 3.77.4** : gate `make test-docker` — gabarit mémoire du
  test de streaming compatible xdist 2 Go, `respx` ajouté aux requirements de
  l'image, `asyncio_default_fixture_loop_scope` posé (pytest 9.2 drift).

## [0.77.1] - 28 octobre 2026

### 📚 Docs — notice opérationnelle du coffre

- **Notice** `docs/notice-coffre-hubctl.md` : à quoi sert le coffre, architecture du pont UI → service hôte → coffre, installation du service `hubctl-atelier` (auto / `./hubctl init` / manuel), usage du workspace Admin → Sauvegardes → Coffre, périmètre CLI-only (restore/import/export/passphrase), modèle de sécurité, tableau de dépannage, références fichiers

---
## [0.77.0] - 28 octobre 2026

### ⚡ Service hôte hubctl-atelier automatique + pointeurs composants

- **Pointeur hubctl 0.16.0** : étape `_ensure_atelier_service` au `./hubctl init` — token atelier auto-généré (jamais écrasé ; `O_EXCL` 0600 ; fichier vide → régénéré), copie vers `HUB_base/secrets/` si absente, install/activation systemd si TTY (sudo interactif) sinon rappel des commandes — idempotent, jamais fatal
- **install.sh Phase 3c** : unit `hubctl-atelier` copiée dans `/etc/systemd/system/` + `daemon-reload` + `enable --now` automatiques (idempotent : réinstalle et redémarre si le gabarit évolue) — le service est désormais en place dès l'installation du hub
- **Pointeur HUB_base 3.77.1** : fix wave pilotage coffre — timeout backup frontend 130 s (opérations ~110 s), 409/500 du service réencapsulés en `detail` (toast « backup déjà en cours » restauré), GET /status vérifie le code HTTP (502 au lieu d'un faux état sain), échec PRA visible + refresh après échec

---
## [0.76.0] - 28 octobre 2026

### ⚡ Coffre hubctl pilotable depuis l'UI + pointeurs composants

- **Pointeur hubctl 0.15.0** : routes vault du mini-serveur atelier (`GET /vault/status`, `POST /vault/backup` — appel direct `VaultManager`, lock + 409, garde 110 s, auth `X-Atelier-Token`) + unit systemd `ReadWritePaths` sur le coffre + docs routes (README, aide CLI)
- **Pointeur HUB_base 3.77.0** : router `/api/admin/vault` (admin-only, proxy service hôte, audit `VAULT_BACKUP`, timeout `vault_backup_timeout` 120 s) + workspace « Coffre » dans Admin → Sauvegardes (état, divergences cliquables, répartition du contenu, sauvegarde avec confirmation + spinner, dégradations service hôte down / coffre verrouillé) — restauration, import et passphrase restent en CLI
- **Docs** : spec `docs/superpowers/specs/2026-10-28-coffre-web-ui-design.md` + plan `docs/superpowers/plans/2026-10-28-coffre-web.md`

---
## [0.75.4] - 28 octobre 2026

### ⚡ Pointeurs composants + spec ui-update-make-pull

- **Pointeur HUB_base 3.76.0** : bouton « ⬆ Mettre à jour » dans la vue santé apps (pipeline deploy existant : pull `--ff-only` + `.env` + `make build` + `make up` + health ; polling 2 s plafonné 600 s en tête de tick, garde `current.id`, 409 sans re-precheck, 422 via `/deploy/precheck` avec checks `fail` listés) — revue fraîche : 3 Important fixés (I-1 polling infini, I-2 422 muet, I-3 latence 409), harnais 26/26
- **Pointeur HUBapp_TEMPLATE_base 2.34.0** : cible `make pull` standard (stash auto → `--ff-only` → stash pop, fail-clean) + README ; propagation aux apps via migrate-app-template
- **Docs** : spec `docs/superpowers/specs/2026-10-28-ui-update-make-pull-design.md` + plan `docs/superpowers/plans/2026-10-28-ui-update-make-pull.md` (brainstorming architecturale, approches 1+3)

---## [0.75.3] - 28 octobre 2026

### ⚡ Pointeur HUBapp_TEMPLATE_base 2.33.3 — conseil de recréation make up

- **HUBapp_TEMPLATE_base 2.33.3** : le conseil de recréation de `sync_hub_host.py` recommandait `docker compose up -d --force-recreate` — un compose brut recrée les conteneurs sans l'overlay HTTPS de l'app (incident exemple-app-12 27-28/10/2026 : port 4231 perdu). Conseil aligné sur `make up` / ACTION UPDATE ; propagation aux 6 apps instanciées par patch ciblé (releases APPS du jour)
- Les pointeurs HUB_base / HUBsocle / hub-mcp / hubctl_src restent volontairement non commités (travail d'autres sessions)

## [0.75.2] - 28 octobre 2026

### ⚡ Pointeur HUB_base 3.75.3 — badge « apps en attente » explicable et actionnable

- **HUB_base 3.75.3** : badge de l'onglet Applications admin — compteur fantôme corrigé.
  Cause : un atelier enregistré avant son app de base (dérivation de slug divergente,
  ex. `exempleapp-5-ws` vs `exemple-app-5`) reste `pending` à vie et gonfle le badge sans
  jamais être visible (liste d'approbation retirée de l'HTML, ateliers masqués par défaut).
  Fix : badge cliquable → filtre « En attente » + ateliers visibles ; sémantique unifiée
  `updatePendingAppsBadge` (pending uniquement, plus de divergence SSE vs tableau) ;
  purge `loadPendingApps()` (code mort) ; bouton Supprimer sur les lignes pending
  (cascade audité déjà en place) pour nettoyer les fiches d'ateliers fantômes.

## [0.75.1] - 28 octobre 2026

### ⚡ Pointeur HUB_base 3.75.1 + spec ateliers amendée (retours E2E)

- **HUB_base 3.75.1** : 503 dédiés sur close-all — token manquant/illisible (message de resync) et timeout `down -v` (> 600 s : « fermeture toujours en cours », distinct du « service injoignable »)
- **Spec ateliers amendée (réalité recette)** : bind `--host 172.17.0.1` assumé (joignabilité hub-api, invisible LAN ; nftables en itération 2), 207 fait foi (pas de 500), token manuel documenté, divergence `containers_state` documentée (renommage `containers_map` en itération 2)
- E2E réelle validée bout en bout : liste verbale, barrière irreversible, confirmation admin → close-all réel (`closed: [exemple-app-9, exemple-app-2]`, zéro résidu)

## [0.75.0] - 27 octobre 2026

### ✨ Ateliers pilotables par l'agent exemple-app-12 + bouton admin Hub

- **Pointeur hubctl 0.14.0** : `hubctl atelier serve` — mini-serveur HTTP localhost (list/close-all authentifiés, unit systemd durcie) — la fermeture d'atelier devient scriptable et appelable par le Hub
- **Pointeur HUB_base 3.75.0** : `GET/POST /api/admin/atelier` (liste native socket :ro + proxy close-all 600 s, 503 verbalisable) + section admin **« Ateliers »** (tableau, fermeture globale confirmée)
- **Pointeur hub-mcp 0.15.0** : tools `hub_atelier_list` (read) + `hub_atelier_close_all` (irreversible côté apps) — catalogue 65 outils
- Conso : exemple-app-12 0.21.0 (registre 46 exposés, prompt v10) suit ; spec/plan : `docs/specs/2026-10-27-atelier-agent-design.md` + `docs/plans/2026-10-27-atelier-agent.md`

## [0.74.14] - 27 octobre 2026

### ⚡ Pointeur composant — hubctl 0.13.1 + doc skill à jour

- `hubctl_src` → `82b3112` (**0.13.1**) : les options de fermeture en masse des
  ateliers sont renommées en anglais — `./hubctl atelier --close-all [--yes]`
  (ex `--fermer-tous`/`--oui`, introduites puis renommées le jour même).
  Comportement et codes retour inchangés.
- Skill `app-workshop-mover` : syntaxe documentée mise à jour (`--close-all`/`--yes`).

## [0.74.13] - 27 octobre 2026

### ⚡ Pointeur composant — hubctl 0.13.0 + doc skill app-workshop-mover

- `hubctl_src` → `a389b82` (**0.13.0**) : nouvelle commande
  `./hubctl atelier --fermer-tous [--oui]` — fermeture en masse des ateliers
  actifs (récapitulatif `WS_REF @ WS_COMMIT`, confirmation globale unique,
  `_remove_workshop` par app via la seule voie légitime du `down -v` ;
  rc 0 = ok / 1 = échecs partiels / 2 = refus sans `--oui` en non-interactif ;
  `--dry-run` supporté ; +16 tests). La prod n'est jamais touchée.
- Skill `app-workshop-mover` : commande documentée (overview, When to Use,
  tableau d'implémentation, bloc commandes).

## [0.74.12] - 27 octobre 2026

### ⚡ Pointeur submodule HUBapp_TEMPLATE_base 2.33.2

- **Template 2.33.2** : resync artefact `hub_mcp/` sur hub-mcp v0.4.2 (77 → 63 outils — fix `hub_backup_trigger` 404 hérité par les apps scaffoldées, incident exemple-app-12 du 25/10) + `sync-hub-tooling` à chemins robustes (APPS/<slug> et worktrees — l'unique voie de mise à jour du catalogue était cassée en silence), `hub.ts` template protégé de la copie méta-repo en retard
- **exemple-app-12 v0.20.1** (app hors submodule, poussée séparément) : même correctif + registre IA adapté (44 exposés, read 26 / write 15 / irreversible 3) + prompt v9.1 — validé E2E : `hub_backup_trigger` exemple-app-2 → 202 puis backup success

## [0.74.11] - 27 octobre 2026

### ⚡ Pointeur composant — hubctl 0.12.1

- `hubctl_src` → `e0b9ae0` (**0.12.1**) : findings de la revue finale de
  l'unification des mises à jour — le rollback ne fait plus de `reset --hard`
  sur un méta portant des modifications tolérées (C1), diagnostic fail-closed
  si le fetch échoue (I2), pré-check app avant tout stop/pull (I3), mode
  d'`update` explicite défaut prod (I4), autres submodules dérivés bloquants
  (I5), `doctor --fix` répare le méta détaché (I6), détection des branches
  mergées (I1). +8 tests.

---

## [0.74.10] - 27 octobre 2026

### ⚡ Unification des mises à jour — hubctl 0.12.0, hub.sh délègue

- `hubctl_src` → `056aa6fe009195d4096861651cceef82063a1e77` (**0.12.0**) :
  **`update hub` passe par le méta** (pré-checks anti-divergence avec remède,
  `git pull --ff-only` + `submodule update`, rollback étendu pointeur
  méta + submodule + snapshot DB) ; nouveau `hubctl doctor [--fix] [--yes]`
  (diagnostic clones, réalignements sûrs) ; mode dev respecté par `update`
  (`make up-dev`) ; `update all` : Hub bloquant en premier. +20 tests.
- **`hub.sh update` ne fait plus de git** : délégation pure à
  `hubctl update hub` (méta = source de vérité, cohérent avec
  release-on-main). `update-hub.sh` déprécié (warning), suppression
  planifiée.
- **Nouvelle doc** : `docs/ops/mise-a-jour.md` — la routine officielle par
  serveur (`hubctl doctor` → `update hub` → `update all`), les rôles
  hub.sh/hubctl, les interdits (jamais de push depuis un clone divergent,
  jamais de `git pull` manuel dans un sous-module), le cas « historique
  réécrit ».

---

## [0.74.9] - 26 octobre 2026

### ⚡ Pointeur composant — HUB_base 3.74.3 (+ purge de l'historique)

- `HUB_base` → `43035b1ab149287aa1fe12f8acd0740e317ea11f` (**3.74.3**) : **durcissements P0
  de l'audit de sécurité d'octobre 2026** — `/api/admin/restore` réservé aux admins et au
  SA système interne (B-1 : un SA applicatif pouvait créer un compte admin ou écraser le
  mot de passe admin) ; `backup_id` validé avant toute écriture disque, fin du path
  traversal (B-2) ; `redirect_to` du login limité aux chemins relatifs même-origine, fin
  de l'open redirect avec access_token en query (B-3) ; `is_shared=true` n'auto-approuve
  plus une app pending (B-6/#6). 15 nouveaux tests (`test_audit_p0_hardening.py`),
  suite complète verte (1415 tests).
- **Purge de l'historique Git de HUB_base** : `.env` initial (mots de passe en clair),
  `secrets/service_accounts/hub_backup.json` (clé privée JWT, comptes) et 3 snapshots
  chiffrés retirés de **tout** l'historique (`git filter-repo`), force-push coordonné sur
  `origin` (POULIDOR-Audit-Developpement/HUB_base) et `Poutchouli` (Poutchouli/HUB).
  Les rotations de secrets avaient déjà été faites (clé JWT actuelle ≠ clé historique).
  ⚠️ Tout clone local de HUB_base doit être re-cloné ou réaligné sur `origin/main` ;
  les anciens SHA peuvent rester visibles dans les caches GitHub quelques temps.

---

## [0.74.8] - 24 octobre 2026

### ⚡ Pointeur composant — HUB_base 3.74.2

- `HUB_base` → `bfefa04ed777282184cf428503f77a153a8b8565` (**3.74.2**) : **build compose v5
  réparé à la source** — `network: host` retiré des sections `build:` de
  `docker-compose.yml` (hub-api, hub-frontend) : compose v5.6.1 + buildx 0.38.1 ne
  transmettent plus l'entitlement buildkit `network.host`, `make build` /
  `up --build` échouaient (« additional privileges requested »). Le `build: !override`
  de contournement dans `docker-compose.test.yml` (3.74.1) est supprimé (il masquait
  tout futur build arg du compose principal). Preuve : builds rouges reproduits puis
  verts sur les 4 images (hub-api, hub-frontend, et le même fix sur exemple-app-19
  1.14.5), fusion `docker-compose.test.yml` validée.

---

## [0.74.7] - 23 octobre 2026

### ⚡ Pointeur composant — HUB_base 3.74.1

- `HUB_base` → `8275345f70d2270106a18dab3a80f8102dccda5b` (**3.74.1**) : **make test-docker réparé** —
  l'environnement du conteneur de test est surchargé à `APPS_HOST_PATH=/data/apps`
  (le `.env` prod, qui pointe le vrai `APPS/`, polluait 3 tests dont la
  non-régression du défaut `apps_host_path` ; le reset par clé `!reset` est
  ignoré par compose v5) et le build de test est redéclaré sans
  `network: host` (compose v5 ne transmet pas l'entitlement buildkit
  `network.host` à `up --build`). Preuve : `make test-docker` complet vert
  (1358 passed, 1 skipped) avec le `.env` prod en place. Hygiène CHANGELOG :
  purge de la table placeholder orpheline du bump 3.72.0 OIDC et rejet du
  hunk non commité `[3.72.0] - 17 octobre` (doublon de l'entrée commitée).

---

## [0.74.6] - 23 octobre 2026

### ⚡ Pointeur composant — HUB_base 3.74.0

- `HUB_base` → `23f5bfef26e3bba0bc24c932d5bef2c5faafdb54` (**3.74.0**) : **launch apps — refresh_token dédié
  à la session de l'application**. `POST /api/auth/apps/{slug}/launch` crée
  désormais un refresh token utilisateur (7 j, rotation, grâce 60 s) en plus
  du JWT (`AppLaunchResponse.refresh_token`, optionnel) et le portail
  (`dashboard.js` `openApp`) l'ajoute à l'URL de lancement. Les apps du
  template le consomment déjà (`AuthContext` lit `?refresh_token=` puis purge
  l'URL) : un 401 « Token expiré » se résout par rotation silencieuse via
  `POST /api/auth/token/refresh`, sans relance depuis le portail. Flux SSO
  legacy inchangés (pas de refresh token transmis). Tests TDD (2 nouveaux
  `TestAppLaunch`), suite 1400 passed hôte / 1358 passed + 1 skipped Docker
  `pouly-test` ; `INTEGRATION.md` § launch à jour.

---

## [0.74.5] - 22 octobre 2026

### ⚡ Pointeur composant — HUB_base 3.73.0

- `HUB_base` → `e05d9ac` (**3.73.0**) : **reads M2M admin** — nouveau flag
  `service_accounts.can_admin_read` (défaut `false`, migration 060, deny par
  défaut) et dépendance `get_admin_or_admin_sa` (user admin OU SA flaggé,
  autorité DB, révocation à chaud) ; 12 routes GET admin-read ouvertes aux SA
  autorisés (apps, users, audit, messages, backups) avec payloads identiques à
  l'admin user et sémantique user préservée (`apps/`, `audit/logs`
  entity-based) ; grant/revoke via `PUT /api/service-accounts/{id}` audités
  (`sa_admin_read_granted`/`sa_admin_read_revoked`) ; au passage, correction
  du 500 sur `PUT /api/service-accounts/{id}` (refresh scopé vs
  `lazy="raise"`). Tests : 12 nouveaux (`test_m2m_admin_read_scope.py`),
  suite 1393 passed / 0 failed, migration vérifiée sur PostgreSQL 16 jetable.

---

## [0.74.4] - 22 octobre 2026

### ⚡ Pointeur composant — HUB_base 3.72.0

- `HUB_base` → `e6c518a` (**3.72.0**) : nouvel endpoint M2M
  `GET /api/users/m2m/list` (spec exemple-app-18 §5.5) — listing users pour
  Service Accounts (résolution user_id ↔ username pour l'affichage local des
  apps, ex. exemple-app-18) ; réservé SA (403 pour token humain), non filtré
  par app autorisée, users inactifs inclus (flag `is_active`). Tests TDD
  (2 nouveaux, suite 1382 passed hôte + runtime Docker `pouly-test`).
  Note : le pointeur est poussé alors que le WIP de la session parallèle
  `feat/oidc-sso-login-redirect` est restauré non commité dans le checkout —
  cette session re-bumpéra sa release en 3.73.0 (décision utilisateur,
  merge sérialisé sous lock).

## [0.74.3] - 21 octobre 2026

### ⚡ Pointeur composant — template 2.32.2

- `HUBapp_TEMPLATE_base` → `25e8ea9` (**2.32.2**) : skill app
  deploy-troubleshoot enrichi — diagnostic de l'échec de build
  « additional privileges requested: pass --allow=network.host »
  (buildx >= 0.37.2, GHSA-gwr2-q96m-6682) et remède APP_BUILD_NETWORK=default
  (apps interpolant build.network, référence exemple-app-7 >= 1.24.1) ;
  sinon pin buildx 0.37.1 en attendant la release compose corrigée.

## [0.74.2] - 21 octobre 2026

### ⚡ Pointeurs composants — template 2.32.1 + HUBCSS 0.3.3

- `HUBapp_TEMPLATE_base` → `e9948e0` (**2.32.1**) : `--clean` cohérent côté
  tests (5 fichiers démo-dépendants retirés — `make test` d'une app scaffoldée
  passe de 31 à 5 échecs, les 5 exigeant un Hub réel) ; migration
  `items`/`test_data` déplacée en `010` avec `ALTER TABLE IF EXISTS` (fin du
  warning « relation does not exist » au boot) ; revue 2.32.0 intégrée (F4
  manifest non-objet actionnable, F5 docstring) ; seed manifest HUBCSS 0.3.3.
- `HUBCSS` → `1d5bbf2` (**0.3.3**) : `npm audit` **0 vulnérabilités**
  (source-map-js 1.2.2 — dev-deps uniquement, assets runtime inchangés) ;
  `docs/LOCAL_ASSETS.md` aligné sur le mode vendor canonique.

## [0.74.1] - 21 octobre 2026

### ⚡ Pointeurs composants — template 2.32.0 + HUBCSS 0.3.2

- `HUBapp_TEMPLATE_base` → `d17bd21` (**2.32.0**) : vendor HUBCSS officiel
  (`make update-ds`, sha256 vérifiés, manifest tracé) ; INITIALISE `--clean`
  cohérent (accueil squelette sans API — fin des clics morts sur les apps
  scaffoldées) ; `sync_socle_version` no-op sans `APP_SOCLE_VERSION` ;
  `App.jsx` mort supprimé ; scripts embarqués dans l'image api ; revue de
  branche intégrée (traversal refusé, manifest comparé au contenu).
- `HUBCSS` → `46c25b1` (**0.3.2**) : HOW2USE — mode vendor canonique des apps
  du parc (sync Hub = extension future) ; `manifest.json` régénéré (sha
  périmés corrigés, build déterministe confirmé).

## [0.74.0] - 20 octobre 2026

### ⚡ Réactivation automatique du VPN WireGuard au boot (unité hub-vpn-sync)

- **Constat** : après une coupure/reboot de l'hôte, le conteneur
  `hub-wireguard` restait `Exited (255)` — il est volontairement en
  `restart: "no"` (cycle de vie géré par `hubctl vpn`) et le boot hook
  interne à `hubctl start hub` ne joue jamais sur un reboot nu : le VPN
  restait mort jusqu'à intervention manuelle (`hubctl vpn sync`).
- **Ajouté** `scripts/hub-vpn-boot-sync.sh` : attend que hub-db soit prêt
  (`pg_isready -U hubadmin`, 30 essais × 10 s — `vpn sync` abandonne sur
  DB injoignable) puis lance `./hubctl vpn sync`, qui réconcilie l'état du
  conteneur avec `vpn_enabled` (DB) : démarré si true, laissé arrêté si
  false. Idempotent, exit 0 sans Hub installé.
- **Ajouté** `scripts/systemd/hub-vpn-sync.service` (oneshot,
  `After=docker.service network-online.target`, `TimeoutStartSec=420`) :
  installation même procédure que `hub-vpn-firewall` — copie vers
  `/usr/local/sbin/` + `/etc/systemd/system/`, puis
  `systemctl daemon-reload && systemctl enable --now hub-vpn-sync`.
- Le toggle VPN OFF reste respecté au boot (sync lit la DB) ; la
  réconciliation d'intention via l'UI admin est inchangée.

---

## [0.73.1] - 17 octobre 2026

### ⚡ Docs vivantes — hubctl update ciblé (pointeur Hubctl 0.11.1)

- **hubctl_src 0.11.1** (8538a08 → 1c49412) : README — sous-commande `update`
  documentée avec sa cible obligatoire (`hub`, slug(s), `*`/`all`) ;
  documentation seule, aucun changement de code.
- Guide parc §3.2 : ligne `update` réécrite (cible obligatoire, cibles en
  parallèle, rc = nombre d'échecs) ; présentation HTML : « mise à jour du
  parc en une commande » → syntaxe ciblée `./hubctl update hub|<slug>|"*"`.

## [0.73.0] - 17 octobre 2026

### ⚡ Pointeur Hubctl 0.11.0 — `hubctl update` ciblé (rupture d'usage)

- **hubctl_src 0.11.0** (31a40e7 → 8538a08) :
  - **Rupture** : `hubctl update` sans cible n'exécute plus rien (usage affiché,
    code retour 1). La mise à jour globale devient `hubctl update "*"` (alias
    `all`) — quoter le `*` pour éviter l'expansion du shell.
  - Ciblage : `hub` (Hub seul), un ou plusieurs slugs d'app ; cible inconnue →
    erreur listant les cibles valides ; code retour = nombre d'échecs.
  - Menu TUI inchangé (« Mise à jour complète » = tout).
- Docs parc alignées sur la nouvelle syntaxe (README, guide parc, guide hubctl
  HTML, cheatsheet banc, skill app-workshop-mover, update-submodules.sh).

## [0.72.19] - 14 octobre 2026

### ⚡ Pointeur template 2.30.3 — cinq correctifs socle

- **HUBapp_TEMPLATE_base 2.30.3** (255c465 → 92524c6) :
  - **Migrations (bloquant fresh-install)** : `_strip_sql_comments` quote-aware
    (lignes entières + fins de ligne, `--` dans chaîne préservé) et strip **avant**
    le split — une apostrophe dans un commentaire (« Tables d'ingestion ») ouvrait
    une chaîne fantôme dans `_split_sql_statements` : tous les `;` avalés, migration
    fusionnée en 1 statement → asyncpg « cannot insert multiple commands » → jamais
    appliquée (cas exports 003/006, HUB 003/006). +4 tests.
  - **Shutdown** : `hub_client.close()` → `httpx.AsyncClient.aclose()` (httpx ≥ 0.28 :
    `close()` n'existe plus, AttributeError au shutdown). +2 tests.
  - **Tests** : mock ASGI `receive()` compatible Starlette ≥ 1.0 (`FileResponse`
    attend `http.disconnect` pendant le stream ; le mock bouclait à 100 % CPU en
    conteneur).
  - **Tests** : conftest `async_engine` sur SQLite fichier temporaire (SQLAlchemy
    2.1 : `:memory:`/StaticPool = connexion unique, IDs dupliqués en concurrence).
  - **Tooling** : `make test-docker` exécute pytest en appuser (`exec --user 1000`,
    fidèle à la prod) — root sans DAC_OVERRIDE ne pouvait pas créer le lock
    `/app/storage/.hub_register.lock`.
  - Vérifié : 272 passed hôte ; `make test-docker XDIST_WORKERS=4` → 268 passed /
    4 skipped en conteneur.

---

## [0.72.19] - 14 octobre 2026

### ⚡ Pointeur template 2.31.0

- **HUBapp_TEMPLATE_base 2.31.0** : `scripts/sync_socle_version.py` +
  ligne `sync-env` — `APP_SOCLE_VERSION` suit automatiquement le socle
  construit localement (apps fines sur image socle). Motivation :
  déploiement serveur exemple-app-11 (`.env` figé après 3 bumps
  socle → "pull access denied"). No-op pour les apps inline ; source
  copiée par INITIALISE v2 du socle (INFRA_DIRS). exemple-app-11
  1.9.0 l'a déjà (backport manuel effectué).

---

## [0.72.18] - 14 octobre 2026

### ⚡ Pointeur HUBsocle 2.27.0

- **HUBsocle 2.27.0** : setting `BACKUP_INCLUDE_FILES` (défaut True,
  inchangé) — `false` pour les apps stockage de fichiers : le backup ZIP
  ne contient que la base (transferts, préférences, table uploaded_files
  avec les chemins), pas les binaires. Motivation : exemple-app-11 —
  ses uploads SONT la donnée primaire (26 Go admissibles) ; ils restent
  dans leur volume, le backup ne porte que les métadonnées.
  Suite socle : 256 passed.

---

## [0.72.17] - 14 octobre 2026

### ⚡ Pointeurs HUBsocle 2.26.0 + template 2.30.2

- **HUBsocle 2.26.0** : backport template — backup/restore en streaming
  disque (fin du ZIP en RAM / OOM ~150 Mo), auto-réparation des volumes
  root opt-in (gosu, `USER appuser` conservé par défaut), pin
  SQLAlchemy `<2.1` (drift build). Motivation : migration exemple-app-11
  1.7.0 (26 Go admissibles → backup RAM risqué au backup_all du coffre ;
  volumes root sans réparation en mode strict). Suite socle : 254 passed.
- **HUBapp_TEMPLATE_base 2.30.2** : fix `allocate_ports` repli localhost
  (prérequis migration exemple-app-11).

---

## [0.72.16] - 13 octobre 2026

### ⚡ Resynchronisation du guide développement template (template 2.30.1)

- `docs/guide-developpement-template.md` aligné sur le template 2.30.1 /
  Hub 3.71.4 (dernière passe de fond : 15/09, template ~2.21).
- Corrections factuelles : TTL JWT 15 min → 8 h (`ACCESS_TOKEN_EXPIRE_MINUTES=480`,
  2.28.2) ; HTTPS par défaut `true` (2.23.7/2.26.0) ; fil rouge « feature de A à Z »
  réécrit — imports absolus, session par `Depends(get_db)` (l'ancien pattern
  `async with get_db()` documenté était précisément le bug corrigé en
  2.26.4→2.27.0), hooks TanStack signatures objet (`useApiQuery`/`useApiMutation`
  séparés, updates optimistes), composant canonique CSS-first
  (`PageHeader` → `hub-panel`, classes `hub-*` du seed HUBCSS 0.3.0) ;
  contenu réel de `ACTIONS/` (fin du « 12 scripts x3 OS »).
- Inventaires complétés : structure backend (`cert_sync`, `hub_transfert`,
  `logging_config`, `pytest.ini`, `entrypoint.sh`, routes `hub_data`/`docs`/
  `test_data`/`tests`) ; 27 fichiers de test + fixtures réelles
  (`client`, `authenticated_client`, `admin_client`, `viewer_client`,
  `m2m_client`, `asyncio_mode=auto`) ; Makefile (`help`, `test-seq`,
  `lint-classes`, `verify-ui`, `sync-hub-host`, `sync-hub-tooling-check`,
  `init` déprécié, `make test` xdist) ; `.env` (`LOG_LEVEL`,
  `HUB_TIME_SYNC_INTERVAL`, `HUB_INSTANCE_ID`) ; 11 features template
  2.22→2.30.1 ; annexes (nb de lignes à jour, ligne annuaire HUBCSS).
- En-tête du guide : date de synchronisation + versions de référence.

---

## [0.72.15] - 12 octobre 2026

### ⚡ Pointeur HUB_base 3.71.4 (téléchargements résilients)

- **HUB_base 3.71.4** : téléchargements résilients par tranches Range avec
  reprise — les exports chiffrés de backups, l'export ZIP d'environnement et
  les snapshots ne sont plus perdus en cas de coupure réseau (tranches 4 Mo,
  retry avec backoff exponentiel, timeout par requête, vérification de la
  taille finale, pastille de progression). Corrige l'incident
  « Failed to fetch » lors d'un export coupé à 12,6 Mo / 27 Mo.

---

## [0.72.14] - 12 octobre 2026

### ⚡ Pointeurs Hubctl 0.10.7 + HUB_base 3.71.3 (zéro action manuelle serveur)

- **Hubctl 0.10.7** : `ensure_hub_env()` — `APPS_HOST_PATH` (valeur =
  `APPS_DIR` réel du parc) est ajoutée automatiquement et de façon
  persistante au `.env` du Hub si absente/vide, avant toute invocation
  compose (update, start, cleanup, sync-db, vpn). Les serveurs installés
  avant HUB_base 3.71.1 se réparent seuls au prochain `hubctl
  update`/`start`.
- **HUB_base 3.71.3** : `install.sh` fusionne les clés manquantes dans un
  `.env` conservé au lieu de sortir sans rien faire (APPS_HOST_PATH ajoutée
  sans écrasement ; secrets manquants signalés explicitement).

---

## [0.72.13] - 12 octobre 2026

### ⚡ Pointeur HUB_base 3.71.2 (APPS_HOST_PATH auto via Makefile)

- **HUB_base 3.71.2** : fallback automatique `APPS_HOST_PATH` dans le
  Makefile — `hubctl update` corrige les serveurs installés avant la 3.71.1
  sans retouche manuelle du `.env` (calcul du voisin `../APPS` depuis
  l'emplacement du Makefile, priorité shell > .env > calcul).

---

## [0.72.12] - 12 octobre 2026

### ⚡ Pointeur HUB_base 3.71.1 (APPS_HOST_PATH dynamique)

- **HUB_base 3.71.1** : `APPS_HOST_PATH` dynamique — `install.sh` détecte et
  écrit le chemin réel de `APPS/` dans le `.env` généré (fin du chemin de
  machine de dev en dur dans compose/config/.env.example).
  Corrige le precheck « Écriture du dossier APPS » en fail (`PermissionError`)
  sur serveur distant : la variable devient obligatoire dans le compose
  (`${VAR:?}`), défaut backend neutre, tests de non-régression ajoutés.

---

## [0.72.11] - 12 octobre 2026

### ⚡ Pointeur hubctl 0.10.6 + doc skill atelier (subnet fail-hard)

- **hubctl 0.10.6** : atelier — subnet dédié garanti (fail-hard). La
  création d'un atelier est refusée si aucun /24 du pool `10.210.x`
  n'est libre ou si l'état Docker est inconnu ; fin du repli « subnet
  prod réutilisé » qui créait des ateliers en conflit réseau avec la
  prod. `APP_SUBNET` toujours écrit dans `.workshop.env` (parité voie
  UI) ; warning si le compose de l'app n'épingle pas `APP_SUBNET`
  (apps legacy, réseau atelier dynamique) ; ateliers legacy signalés au
  menu.
- Skill parc `app-workshop-mover` : documentation alignée (contrat
  8 clés, fail-hard, signalement des ateliers legacy).
- **Pointeur** : `hubctl_src` → `201b73e` (0.10.6).

---

## [0.72.10] - 11 octobre 2026

### ⚡ Pointeur HUB_base 3.71.0

- **HUB_base 3.71.0** : déploiement — precheck des prérequis avant la
  modale de mise en place (`GET /deploy/precheck` + garde 422 au POST) :
  git/PAT, Makefile (cibles build/up, sans clone), .env(.example),
  déploiement en cours, ports+subnet, outils conteneur (git/make/docker
  compose), démon Docker, écriture APPS_HOST_PATH. Bloquant strict sur
  l'API GitHub. Fin des déploiements lancés à l'aveugle sur des hubs mal
  montés (droits d'écriture) — la liste des manques est affichée à la
  place de la modale.

---

## [0.72.9] - 11 octobre 2026

### ⚡ Pointeurs HUB_base 3.70.2 + hubctl 0.10.5 + HUBsocle 2.25.2

- **HUB_base 3.70.2** : déploiement — réconciliation subnet Hub ↔ réseau
  Docker vivant avant l'écriture du `.env` (`get_project_network_subnets`
  + `reconcile_subnet_with_docker`, le réseau gagne) : Compose ne recrée
  plus jamais le réseau d'une app vivante, cause racine des échecs
  « Échec (2) de 'make' » (exemple-app-13) et « network not found »
  (exemple-app-9-test). Sous-réseaux d'allocation non plus scopés par host
  (démon Docker partagé, host instable) — fin des collisions cross-host.
- **hubctl_src 0.10.5 + HUBsocle 2.25.2** : releases documentées en
  0.72.8/0.72.7, pointeurs déjà alignés (leur statut « modifié » provenait
  du contenu non-tracké `.worktrees/` de leurs dépôts, pas d'un déplacement
  de pointeur) — clarifié ici.

---

## [0.72.8] - 10 octobre 2026

### ⚡ Pointeur hubctl 0.10.5

- hubctl 0.10.5 : atelier — le health check accepte désormais le format
  `{"status":"ok"}` des apps Node d'ancien template (ex. exemple-app-7),
  au lieu du seul `{"status":"healthy"}` du template courant. Cause
  racine des rollbacks systématiques à la création d'atelier sur ces
  apps, quel que soit le timeout.

## [0.72.7] - 10 octobre 2026

### ⚡ Pointeurs hubctl 0.10.4 + HUBsocle 2.25.2

- **hubctl_src 0.10.4** : atelier — le clone DB copie vers le volume
  réellement monté par le projet `-ws` (résolu depuis
  `docker compose config`, fallback convention historique) au lieu de la
  convention `<ws-slug>-postgres-data` jamais référencée ; timeout health
  de création 30 s → 90 s (surchageable
  `WORKSHOP_HEALTH_TIMEOUT_CREATE`) car un premier boot sur DB vierge
  (initdb + migrations + seed) dépasse régulièrement 30 s → faux échec +
  rollback systématique ; rollback health passe tous les fichiers compose.
- **HUBsocle v2.25.2** : merge fix/socle-2.25.2-derived (dérivés version,
  préexistant poussé sur origin HUBsocle — pointeur aligné).

## [0.72.6] - 10 octobre 2026

### ⚡ Pointeur HUBCSS 0.3.1 — roadmap directive simplicité

- HUBCSS 0.3.0 → 0.3.1 : ROADMAP consigne la direction 0.3.0 (étage
  structurel) et la règle d'expansion fixée par la directive simplicité du
  parc (le DS ne livre que ce qui retire du travail à l'IA) ; lock
  resynchronisée sur le package (react-dom peerDependency depuis 0.3.0) ;
  `.worktrees/` gitigné dans HUBCSS (infrastructure d'isolation agents
  poussée par erreur puis retirée de l'arbre).
## [0.72.5] - 8 octobre 2026

### ⚡ Pointeur HUBapp_TEMPLATE_base 2.30.1 — directive IA sèche

- Template 2.30.0 → 2.30.1 : `frontend/README.md` dématricé (la directive :
  « classes `hub-*` du seed, c'est tout » — la matrice seed/vendor/Verdaccio
  sort de la doc template) ; skills frontend resynchronisés
  (`frontend-crud-page` reçoit la directive « UI Directive — read first »,
  références `DataTable.jsx` → `ExampleList.jsx` dans `react-list-rendering`,
  `badge-search-system`, `bulk-operations`).
## [0.72.4] - 8 octobre 2026

### ⚡ Pointeur HUBapp_TEMPLATE_base 2.30.0 — Phase 2 template exemplaire CSS-first

- Template 2.29.5 → 2.30.0 : structure canonique (`components/PageHeader.jsx`,
  routes réécrites `PageHeader > toolbar unique > hub-panel`), purge de la
  duplication DS dans app.css (8 composants socle migrés hub-*), seed
  HUBCSS 0.3.0 livré, INITIALISE rebranding bruyant + regex h1 multiligne,
  frontend/README.md (recette + matrice de consommation HUBCSS).
- Exécuté en subagent-driven + e2e app fraîche (rebranding et structure
  canonique validés d'emblée). Détails dans le CHANGELOG du template.
## [0.72.4] - 8 octobre 2026

### ⚡ Pointeur HUB_base 3.70.1 — sync préférences M2M authentifiée

- HUB_base 3.70.0 → 3.70.1 : la synchronisation des préférences
  (tags) depuis une app source (ex. exemple-app-16-api-v3) échouait en
  401/502 — `routes/tags.py` appelle désormais les apps avec un token
  de service éphémère (Bearer) et `import_m2m` tolère le format
  `{"values": [...]}`. Détails dans le CHANGELOG HUB_base.

## [0.72.3] - 8 octobre 2026

### ⚡ Pointeur HUBapp_TEMPLATE_base 2.29.5 — fix TDZ logout AuthContext

- Template 2.29.4 → 2.29.5 : fix bloquant `frontend/src/context/AuthContext.jsx`
  (useEffect référençant `logout` avant sa définition — TDZ, crash de toute
  app neuve au premier render ; régression 05a2aff, détectée par le test e2e
  lab-hubcss). Détails dans le CHANGELOG du template.
## [0.72.2] - 8 octobre 2026

### ⚡ Pointeur HUBCSS 0.3.0 — étage structurel (PageHeader, Modal, panel--padded, scroll)

- HUBCSS 0.2.4 → 0.3.0 : composants structurels `PageHeader` (h1 unique, back,
  badge, pastille version dynamique, meta, actions wrap) et `Modal` (portal,
  Escape, focus trap, scroll-lock, tailles sm/md/lg, panneau bas mobile, fade
  scrim réel) + tokens z-index + `hub-panel--padded` + `100dvh` (fallback
  minifieur-proof) + `setIconSpriteHref()` (sprite surchargeable par app).
- Doc « Structure de page » (recette canonique + 4 règles anti page-dans-page)
  et démo PageHeader/Modal. Dérive manifest.json corrigée (0.2.1 → 0.3.0).
- Exécuté en subagent-driven (7 tâches reviewées) + validation e2e sur app
  neuve `lab-hubcss` (créée depuis le template, consommation paquet React +
  seed CSS) — findings reportés au template (TDZ AuthContext, Dockerfiles
  vendor, rebranding Header).
## [0.72.1] - 7 octobre 2026

### ⚡ Audit structurel HUBCSS + template — roadmap anti « page dans une page »

- Nouveau `docs/plans/2026-10-07-hubcss-template-audit-roadmap.md` : audit
  statique exhaustif de HUBCSS v0.2.4 (atomes sans étage structurel, Timeline-h
  = composant d'app dans la DS, double échelles espace/typo, z-index magiques,
  piège `@source` démo), du template (3 couches CSS, DataTable monolithe 410 l.,
  alias legacy) et des apps (exemple-app-2, exemple-app-9 : doubles retours, cartes dans
  cartes, scrolls imbriqués, 3 toolbars/page, 12 variantes de Header).
- 7 règles cibles de structure de page + roadmap en 3 phases (HUBCSS structurel,
  template exemplaire, socle partagé) avec critères de succès mesurables.
## [0.72.0] - 7 octobre 2026

### ⚡ Rapatriement sélectif d'un fork privé — fix https-flotte + outil migration legacy

- `scripts/https-flotte/activer.py` : rebuild frontend via un override
  jetable `docker-compose.build-host-tmp.yml` (`build.network: host`) —
  le DNS du bridge BuildKit peut faire échouer transitoirement le fetch
  des dépôts de paquets (registry.npmjs.org, dl-cdn.alpinelinux.org),
  là où le réseau host passe ; l'override est supprimé après le build.
  `test_activer.py` étendu (3 × `-f` attendus, suppression vérifiée) —
  suite complète : 95 passed.
- Nouveau `scripts/legacy-migration/import_to_stack.py` (v1) : import
  users / applications / rôles depuis l'export JSON du hub legacy
  (`export_env.py`) vers l'API admin du hub neuf — dry-run par
  défaut (`--apply` pour appliquer), mots de passe temporaires +
  `must_change_password`, URLs réécrites `localhost` →
  `host.docker.internal`, existants inchangés ; service_accounts en
  rapport-only (secrets Fernet legacy = chantier dédié). Stdlib only.
- Rapatrié d'un fork privé (84 commits
  d'avance) : le banc de test `scripts/bench-legacy/`, le suivi de
  campagne et les artefacts de session restent volontairement côté
  fork (périmètre prod = fixes et outils opérationnels uniquement).

## [0.71.25] - 7 octobre 2026

### ⚡ Pointeur HUB_base 3.70.0 — onglet « Environnement » dans la page Sauvegardes

- Pointeur `HUB_base` → 3.70.0 (197da6e).
- **3.70.0 — feature UI** : réactivation de l'écran d'export/import
  d'environnement (routes 3.69.0) en 3e onglet de la page Sauvegardes
  (Applications / Snapshots / **Environnement**), look « Ops Console »
  retenu via Visual Companion : avertissement sensibilité, résumé env
  en 4 stats, export JSON/ZIP à switches (clés JWT désactivées par
  défaut), import avec preview compteurs, catégories cochables, mode
  de conflit et carte de résultat. Contrôle croisé 37/37 IDs DOM,
  frontend de test rebuilde, déployé et vérifié (v=3.70.0 servie).


## [0.71.23] - 6 octobre 2026
### ⚡ Pointeur HUB_base 3.69.1 — `make test-docker` vert (script purge copié au conteneur)
- Pointeur `HUB_base` → 3.69.1 (930a1f8).
- **3.69.1 — fix tests** : depuis 3.67.0, la cible `test-docker` ne copiait
  pas `scripts/purge_orphan_backups.py` (contexte image `./hub` uniquement)
  → 6 tests échouaient en conteneur. La cible copie désormais le script
  sous `/code/scripts/` et le test résout son chemin en remontant les
  parents de `__file__`. `make test-docker` : 1306 passed, 1 skipped,
  0 failed.
## [0.71.22] - 6 octobre 2026
### ⚡ Pointeur HUB_base 3.69.0 — réimplémentation des routes export/import d'environnement
- Pointeur `HUB_base` → 3.69.0 (f18a251).
- **3.69.0 — feature** : les routes `/api/admin/backup/{export,export/download,
  import,import/upload,import/preview}` (supprimées par erreur en juin,
  remplacées par les snapshots) sont réimplémentées dans
  `hub/app/routes/admin_backup.py` — les outils MCP
  `hub_backup_export_env` / `hub_backup_import_env` et le module frontend
  `backup-import.js` refonctionnent. Le middleware anti-DoS élargit la
  limite de body (défaut 512 MB) aux 3 routes d'upload d'environnement :
  un fichier > 10 Mo recevait un 413 « max 10 MB » trompeur (le middleware
  court-circuitait avant le 404 des routes disparues). 22 tests dédiés,
  suite hôte 1342 passed, vérifié runtime en conteneur (upload 11 Mo → 200).
## [0.71.24] - 7 octobre 2026
### ⚡ Pointeur HUB_base 3.69.2 — compteur de connectivité sans les ateliers
- Pointeur `HUB_base` → 3.69.2 (b7346bb).
- **3.69.2 — fix** : le compteur « X/Y applications en ligne » de la vue
  admin n'inclut plus les ateliers (`-ws`, souvent arrêtés) — fini le
  « 14/20 » avec 6 ateliers éteints ; les entrées par app restent servies
  pour les icônes de la table. 2 tests dédiés.
## [0.71.21] - 6 octobre 2026
### ⚡ Pointeur HUB_base 3.68.0 — téléchargement de la CA racine depuis la page Hub
- Pointeur `HUB_base` → 3.68.0 (92c054b).
- **3.68.0 — feature** : bouton « Certificat » dans la navbar du Hub —
  téléchargement de la CA racine (`GET /api/pki/ca.crt`, public,
  `ca.key` jamais servi) + empreinte SHA-256/validité (`/api/pki/ca/info`)
  + guide d'installation par plateforme (Windows, macOS, Linux, Firefox,
  Android, iOS). Objectif : supprimer les avertissements « certificat
  auto-signé » sur les postes utilisateurs (CA installée une fois, Hub et
  apps HTTPS couverts). Tests dédiés (4), suite conteneur 12/12.
## [0.71.20] - 6 octobre 2026
### ⚡ Pointeur HUB_base 3.67.0 — purge one-shot des backups morts
- Pointeur `HUB_base` → 3.67.0 (bc84b36).
- **3.67.0 — ops** : `scripts/purge_orphan_backups.py` — purifie le
  stockage backup d'un Hub déployé en un geste (dry-run par défaut,
  `--apply` pour agir) : lignes `app_backups` d'apps supprimées + fichiers
  `*.zip`/`*.encrypted` orphelins + répertoires vides ; fichiers des
  lignes vivantes toujours intouchables, garde d'âge 7 j.
  6 tests dédiés, suite hôte 1320 passed.
## [0.71.19] - 6 octobre 2026
### ⚡ Pointeur HUB_base 3.66.0 — propagation IP en un geste
- Pointeur `HUB_base` → 3.66.0 (4654fd3).
- **3.66.0 — réseau** : `POST /api/config/network/propagation-plan/apply-and-recreate`
  (écrit l'IP dans les `.env` des apps validées puis recrée leurs conteneurs,
  opérations atelier tracées) ; résolution slug→répertoire par `APP_SLUG`
  (les apps `exemple-app-11`/`exemple-app-21`, jusque-là `no_env`, deviennent
  propageables) ; champ `env_dir` dans le plan ; UI onglet Réseau :
  « Propager et recréer (N) » + sélection des apps à propager + polling du lot.
  9 tests dédiés, suite hôte 1314 passed.
## [0.71.18] - 6 octobre 2026
### ⚡ Pointeur HUB_base 3.64.0 — acteur M2M exposé dans la liste/détail des erreurs (+ rattrapage pointeur)
- Pointeur `HUB_base` → 3.64.0 (9c9cdb6).
- **3.64.0 — audit erreurs** : `GET /api/audit/errors` renvoie désormais
  `service_account_id` + `service_account_client_id` (résolu comme
  l'export CSV) ; le détail `/api/audit/errors/{id}` expose aussi le
  `client_id`. UI Audit : helper `errorActorHtml()` — username (user),
  badge « M2M » + client_id tronqué (service account), repli id brut.
  4 tests dédiés, suite hôte 1296 passed.
- **⚠️ Rattrapage pointeur** : l'entrée 0.71.17 documentait « pointeur
  HUB_base 3.63.4 » mais le gitlink committé pointait en réalité sur
  3.61.1 (e7219c2, checkout sous-module périmé au moment du commit).
  Ce bump réaligne le pointeur sur 3.64.0 et embarque donc aussi les
  versions intermédiaires non pointées (3.62.x VPN flotte, 3.63.x VPN
  toggle hardening + TTL réservations ports, déjà documentées ici).
---
## [0.71.17] - 5 octobre 2026
### ⚡ Pointeur HUB_base 3.63.4 — TTL réservations ports (fuite prepare catalogue)
- Pointeur `HUB_base` → 3.63.4 (fbfe618) : une allocation de ports sans
  app associée (prepare catalogue GitHub, /allocate-ports orphelin)
  expire après `PORT_RESERVATION_TTL_MINUTES` (défaut 30 min, 0 =
  historique) — purge paresseuse, ports/subnet réattribuables. Fin de la
  fuite définitive des « Ajouter au HUB » abandonnés (constat 2026-10-05,
  3 réservations fantômes en prod). Suites : hôte 1292 passed, docker
  1252 passed.
---
## [0.71.16] - 5 octobre 2026
### ⚡ Pointeur HUBapp_TEMPLATE_base 2.29.4 — plugin hub API V2
- Pointeur `HUBapp_TEMPLATE_base` → 2.29.4 (d0386d2) : plugin
  `hub.ts` migré au format API V2 (sync plugin hub V2, alignement
  méta 0.70.7) + libellé changelog 2.29.4.
---
## [0.71.15] - 5 octobre 2026
### ⚡ Pointeur HUB_base 3.63.3 — minors revue finale VPN
- Pointeur `HUB_base` → 3.63.3 (c94722a) : réparation d'un
  `wg0.conf` préexistant en 0444 (500 → succès), bannière « conf
  absente » rafraîchie après enregistrement des réglages, purge
  `sync_version.py` dans `test-docker`, hygiène tests. Suites :
  hôte test_vpn 37 passed, docker 1246 passed.
---
## [0.71.14] - 5 octobre 2026
### ⚡ Pointeurs HUB_base 3.63.2 + hubctl_src 0.10.3
- Pointeur `HUB_base` → 3.63.2 (4dfcc10) : durcissement VPN toggle
  (status `conf_exists`, création wg0.conf en 0600, garde anti
  double-fire UI, bannière Réparer, docs GUIDE_ADMIN) + lane docker de
  tests reparée (cp sync_version.py). Suites : hôte 1285 passed,
  docker 1245 passed.
- Pointeur `hubctl_src` → 0.10.3 (ec9365e) : message `hubctl vpn`
  renvoie au toggle OFF→ON (auto-réparation) au lieu de l'init.
---
## [0.71.13] - 5 octobre 2026
### 📝 Correction — parc-isolate : contrat stale assumé (revue finale)
- Précision suite à revue : le cas `core.worktree` stale était déjà
  rejeté proprement par le `die` amont (`is-inside-work-tree`) — le
  CHANGELOG 0.71.12 annonçait à tort « crash bash brut avant ». La
  garde `cd` du script est conservée en défense en profondeur (races),
  commentaires du script et du test alignés sur ce contrat.
---
## [0.71.12] - 5 octobre 2026
### 🔧 parc-isolate : garde stale + tests fallback — doc VPN à jour
- **`scripts/parc-isolate`** : `die` explicite si `core.worktree` pointe
  un checkout déplacé (crash bash brut avant) ; test de régression
  étendu au chemin dépôt normal (isolate + `--list` + cleanup) et au
  cas stale (revue froide 05/10).
- **`docs/guide-parc-poulidor.md`** : `hubctl vpn` — « wg0.conf absente
  » renvoie désormais au toggle OFF→ON de l'UI (auto-régénération,
  HUB_base ≥ 3.62.4) au lieu de l'init.
---
## [0.71.11] - 5 octobre 2026
### ⚡ Pointeur `HUB_base` 3.62.10 → 3.63.0 — audit des échecs de login + rattachement utilisateur aux erreurs
- **Pointeur `HUB_base` 3.63.0** — nouvelles entrées `AuditLog(action="login_failed")`
  avec l'identifiant tenté (`target`) sur les deux endpoints de login, et
  `error_logs.user_id` / `service_account_id` désormais alimentés via décodage
  JWT Bearer (signature vérifiée, expiration ignorée). UI Audit : colonne
  « Utilisateur » dans la table Erreurs, label + badge « Connexion échouée »,
  filtre username élargi aux identifiants tentés, export CSV enrichi.
  12 tests d'intégration ; 1281 passed (hôte) / 1230 passed (Docker).
---
## [0.71.10] - 4 octobre 2026
### 🔧 Hotfix — `scripts/install-version-guard.sh` : chemin double `hooks/hooks/`
- L'installateur écrivait dans le hook chaîné le chemin
  `<GIT_DIR>/hooks/hooks/pre-push-version-guard.sh` (double `hooks/`) :
  chaque push échouait (`No such file or directory` → fail-closed, tous les
  pushs bloqués sur les clones où le hook est installé). Chemin corrigé ;
  hook files locaux réparés. Hotfix immédiat post-merge (fichier introduit
  en 0.71.9).
---
## [0.71.7] - 4 octobre 2026
### ⚡ Logging horodaté à l'heure du Hub — 3 pointeurs + guide
- **Convention parc** : tous les logs backend (hub, apps, socle) sont
  horodatés **ISO 8601 UTC à l'heure du Hub** (autorité temps du parc) —
  `2026-10-04T12:34:56.789Z | LEVEL | logger | message`. Apps : offset
  (heure hub − heure locale) synchronisé via `GET /api/system/time`
  (`epoch_ms`) au point médian request/réponse, au boot puis toutes les
  `HUB_TIME_SYNC_INTERVAL` s (défaut 300) ; fallback heure locale UTC
  (règle n°10). Nouveaux réglages : `LOG_LEVEL`, `HUB_TIME_SYNC_INTERVAL`.
- **Pointeur `HUB_base` 3.62.7 → 3.62.8** — `app/logging_config.py`
  (`setup_logging`, root + uvicorn) + **`epoch_ms`** dans
  `/api/system/time` (contrat de synchro, rétro-compatible frontend/MCP).
- **Pointeur `HUBapp_TEMPLATE_base` 2.29.2 → 2.29.3** —
  `backend/logging_config.py`, `hub_client.sync_hub_time()`, boucle de
  fond + lifespan, `.env.example`. (Suite : 266 passed.)
- **Pointeur `HUBsocle` 2.25.1 → 2.25.2** — miroir socle +
  `create_app(setup_logging=True)` (opt-out possible) ; dérivés version
  resynchronisés (`package.json`, `__version__.py`). (Suite : 246 passed.)
- **`docs/guide-developpement-template.md` §3.7** : convention
  documentée (mécanique, fallback, réglages, opt-out socle).
- Les apps existantes (`APPS/*`) hériteront à leur prochaine synchro
  template (`migrate-app-template`).
## [0.71.6] - 4 octobre 2026
### 🔧 Fix — plugins OpenCode V2 (superpowers + hub.ts) & pointeur template 2.29.2
- **Pin superpowers `896224c` (v6.0.3) → `8ca22db` (tag v6.4.2)** dans
  `opencode.json` — l'ancien pin n'exportait qu'un plugin format V1
  (`SuperpowersPlugin` nommé), rejeté par l'API plugin V2 d'OpenCode
  (`Plugin must export a default definition…`) : tous les skills
  superpowers (brainstorming, test-driven-development,
  systematic-debugging, verification-before-completion…) étaient absents.
  v6.4.2 est dual-compatible V1/V2 ; clé `plugin` renommée `plugins`
  (format canonique V2). Validé en runtime : chargement sans erreur.
- **`.opencode/plugins/hub.ts` migré au format plugin V2** — export
  `default { id: "poulidor-hub", setup(ctx) }` + hook
  `ctx.permission.hook("evaluate", …)` (remplace `permission.ask` V1).
  Garde-fou destructeurs inchangé (rétrogradation `allow` → `ask`).
- **Pointeur `HUBapp_TEMPLATE_base` 2.29.1 → 2.29.2** — même fix côté
  template (pin + copie hub.ts synchronisée, `make sync-hub-tooling-check`
  vert). Les apps `APPS/*` (gitignées, hors périmètre submodule) garderont
  leur ancien pin jusqu'à leur prochaine synchro template.
## [0.71.9] - 4 octobre 2026
### 🔧 Outillage release — garde-fous anti-écrasement croisé du méta-repo
- **Incident 2026-10-04** : double 0.71.6 (deux sessions bumpant patch en
  parallèle) puis régression VERSION (0.71.6 poussée après 0.71.7).
- **`scripts/hooks/pre-push-version-guard.sh`** (même hook que HUB_base) :
  refuse le push d'une VERSION strictement inférieure à celle de la branche
  distante — dernier rempart git, multi-hooks chaînables, partagé avec les
  worktrees via le common dir.
- **`scripts/check-release-guard.sh <version>`** : garde manuel à invoquer
  avant tout bump (le méta-repo n'a pas de sync_version.py) — origin pas en
  avance (fetch + comparaison, silencieux hors-ligne) + numéro CHANGELOG non
  déjà pris. Exit 1 avec la marche à suivre.
- **`scripts/install-version-guard.sh`** : installe le hook
  (`.git/hooks/pre-push`) — exécuté sur ce clone.
- Vérifié en conditions réelles : `check-release-guard 0.71.9` avant ce
  bump (origin 0.71.8 = local → passage) ; hook testé E2E sur repo simulé
  (régression refusée, avance autorisée).
---
## [0.71.8] - 4 octobre 2026
### 🔧 Fix — pointeur HUB_base 3.62.9 : badge « Échec déploiement » sur le menu principal
- **Pointeur `HUB_base` 3.62.8 → 3.62.9** :
  - **Scénario rapporté (cartes fantômes)** : une app créée depuis le front
    dont le déploiement échoue restait affichée sur le menu principal comme
    les autres — carte active, rien de fonctionnel derrière. Le dashboard
    affiche désormais un **badge rouge « Échec déploiement »** (date dans le
    tooltip, rappel du redéploiement admin) via `last_deployment` déjà
    exposé par `GET /api/apps`.
  - *(3.62.8, autre session : logging horodaté à l'heure du Hub + contrat
    `epoch_ms` sur `GET /api/system/time`.)*
- **Incident de release encaissé** : la release 3.62.8 a été poussée en
  parallèle par une autre session pendant le merge — bump décalé en 3.62.9
  automatiquement ; placeholder 3.62.9 poussé vide par erreur puis complété
  immédiatement (commit `0bc2d73`). CHANGELOG méta : en-têtes 0.71.3/0.71.4
  restaurés (`8f199f5`).
---
### 🔧 Fix — pointeur HUB_base 3.62.7 : 4 anomalies vue « Apps GitHub »
- **Pointeur `HUB_base` 3.62.6 → 3.62.7** — anomalies relevées par la
  campagne de tests fonctionnels de tous les contrôles de la vue :
  1. **Persistance du toggle cartes/table** (localStorage désormais réellement
     lu au boot — la valeur initiale le court-circuitait) ;
  2. **`fetched_at` global** : un filtrage sans résultat n'affiche plus
     « jamais synchronisé » ;
  3. **Timezone** : temps relatifs cohérents (timestamps naïfs traités en
     UTC — plus de « il y a 2 h » juste après une sync en UTC+2) ;
  4. **« Voir l'app »** : recherche sur le slug de l'APP liée
     (`integrated_app_slug` ajouté à `GET /api/apps/github/repos`) —
     `ExempleApp-2` trouve désormais l'app `exemple-app-2` ; POULIDOR pointe `hub`
     (app système, non listée dans l'onglet Applications).
- **Re-test E2E post-déploiement** : les 4 points vérifiés sur le Hub réel
  (v3.62.7) — table restaurée après reload, « sync il y a 6 h » conservé sur
  filtre vide, `exemple-app-2` affiché (1/13) après « Voir l'app ».
---
## [0.71.4] - 3 octobre 2026
### 🎨 UI — pointeur HUB_base 3.62.6 : refonte de la vue « Apps GitHub »
- **Pointeur `HUB_base` 3.62.5 → 3.62.6** — la vue admin « Apps GitHub »
  adopte le langage visuel du reste de l'admin : en-tête standard `h5` +
  `bi-github`, badge d'état du token, toolbar en card (recherche/owner/
  toggle), **toggle cartes/table** mémorisé (défaut cartes), modal Bootstrap
  pour le token, empty states en pattern `bi`, « Voir l'app » fonctionnel
  (onglet Applications + recherche préremplie). CSS dédié `.gh-*` sur tokens
  `:root` — zéro emoji, zéro style inline. Fix au passage : l'icône du bouton
  Synchroniser n'est plus écrasée au premier clic.
- **Validation** : maquettes approuvées (Visual Companion), parcours réel
  vérifié sur le Hub (vue cartes 3 colonnes, vue table, modal token, badge
  « token valide », exemple-app-9 marqué « Intégré » via le fix already_
  integrated), logs backend propres, `node --check` vert sur tout le front.
---
## [0.71.3] - 3 octobre 2026
### 🔧 Fix — pointeur HUB_base 3.62.5 : déploiement GitHub des apps réparé
- **Pointeur `HUB_base` 3.62.4 → 3.62.5** — trois causes d'échec du
  déploiement d'apps depuis le front-end corrigées et validées E2E
  (cobaye `exemple-app-9-test`, template v0.3.0) :
  1. `get_hub_host()` en exécution conteneurisée (critique) — l'IP interne
     Docker (`10.42.x.x`) était poussée aux apps déployées : health KO,
     `hub_connected=false`, aucun auto-enregistrement ;
  2. URLs SSH (`git@host:path`) jamais converties en HTTPS — le clone
     échouait sans binaire ssh (4 échecs exemple-app-11) ;
  3. catalogue GitHub : repo affiché « Dispo » alors que son slug était déjà
     pris par une app sans `git_repo_url` (409 au clic).
- **Validation E2E post-fix** : déploiement #10 `exemple-app-9-test` success,
  `hub_connected=true`, auto-enregistrement avec l'IP LAN
  (`http://192.0.2.10:9005`), 0 warning HUB_HOST, 299 tests verts.
---
## [0.71.2] - 3 octobre 2026
### 🔧 Fix — `parc-isolate` : opère sur le bon dépôt pour les submodules
- **Problème (constaté le 02/10/2026)** : `MAIN_ROOT` était dérivé de
  `dirname(git-common-dir)`. Pour un submodule (`HUB_base`…), le git dir vit
  dans `<super>/.git/modules/<nom>` → `MAIN_ROOT` pointait `<super>/.git/modules`
  et **toutes** les commandes `git -C` remontaient au superprojet : branche,
  push upstream, worktree et registre créés sur POULIDOR au lieu du submodule
  (worktree même créé dans `.git/modules/…`).
- **`scripts/parc-isolate`** : si le config commun porte `core.worktree`
  (layout submodule), la racine est résolue depuis cette clé ; sinon fallback
  `dirname` (dépôts normaux, comportement inchangé). Corrige aussi `--list`,
  `--cleanup` et `--release-lock` (même variable).
- **Test de régression** `scripts/tests/test_parc_isolate.sh` : fixture
  superprojet+submodule (remotes locaux), asserte branche/push/worktree/
  registre côté submodule + aucune fuite superprojet + cleanup. Rouge prouvé
  sur l'ancien code ; preuve live sur `HUB_base` (isolation + cleanup jetables).
---
## [0.71.1] - 2 octobre 2026
### ⚡ Pointeur HUB_base 3.62.4 — fix VPN toggle ON régénère wg0.conf
- Pointeur `HUB_base` → 3.62.4 (186db03) : fix auto-réparation VPN — le
  toggle ON régénère `wg0.conf` depuis la DB si le serveur est initialisé
  mais le fichier absent (incident 02/10/2026 : toggle OFF puis ON →
  conteneur wireguard sans config, « conf=ABSENTE » côté `hubctl vpn sync`).
  + tests rouge/vert du scénario incident ; suites hôte (1223 passed) et
  Docker (1183 passed) vertes.
---
## [0.71.0] - 1er octobre 2026
### ⚡ Charte Jellycode + pointeur template
- Charte Jellycode (`.opencode/agent/jellycode.md`) : `data-generate`
  ajouté à la liste des skills app — générer des données de test sans
  données réelles (synthétique, ou anonymisation via exemple-app-9).
- Pointeur `HUBapp_TEMPLATE_base` → 2.29.0 (679f42a) : nouveau skill socle
  `data-generate` (règle de parc : jamais de données réelles en dev/test ;
  voie A synthétique seedée, voie B anonymisation exemple-app-9 obligatoire)
  + charte template à jour.
---
## [0.70.0] - 30 septembre 2026
### ⚡ Docs design app exemple-app-9
- **Ajouté** : `docs/specs/2026-09-30-exemple-app-9-design.md` — spécification complète de la nouvelle app `exemple-app-9` (anonymisation de données CSV/XLSX/ODS, génération statistique ≤ 1M lignes, validation KS/Wasserstein/TVD)
- **Ajouté** : `docs/plans/2026-09-30-exemple-app-9-implementation.md` — plan d'implémentation en 17 tâches (exécuté intégralement, app livrée en v0.1.0 dans `APPS/exemple-app-9`)
---
## [0.70.1] - 1er octobre 2026
### ⚡ Pointeur HUBapp_TEMPLATE_base 2.28.4 — header responsive mobile
- Pointeur du sous-module `HUBapp_TEMPLATE_base` : `f073671` → `8cc990e` (v2.28.4).
- Au programme : media query ≤ 768px sur le `header` des apps instanciées — les
  groupes (titre / nav / actions) s'empilent en colonne au lieu de déborder
  horizontalement sur mobile ; `.header-actions` en `flex-wrap` width 100%.
- Réparation au passage : retire `56b8f1c` (screenshots poussés par erreur lors
  de la release du template — cf. `322b5f3`).
---
## [0.69.1] - 30 septembre 2026
### ⚡ Pointeur HUB_base 3.62.3 — auto-détection robuste du hub-host
- Pointeur du sous-module `HUB_base` : `a093220` → `1723926` (v3.62.3).
- Au programme : `get_hub_host()` ignore désormais une IP configurée absente
  des interfaces locales du poste (Hub déplacé/cloné/restauré PRA) — les apps
  ne resynchronisent plus en boucle l'ancienne IP via `GET /api/config/hub-host`.
  Correction au passage de la route qui lisait une référence `settings` figée
  à l'import de `main.py`. Détails complets dans le CHANGELOG de HUB_base.
---
## [0.69.0] - 30 septembre 2026
### ⚡ Wrapper parc-vcompanion — Visual Companion diffusé sur le LAN
- `scripts/parc-vcompanion` : enveloppe le `start-server.sh` du skill superpowers
  `brainstorming` avec `--host 0.0.0.0` + `--url-host <IP LAN>` (auto-détection
  `hostname -I`) — le serveur du Visual Companion est désormais joignable depuis
  les autres devices du LAN (validation multi-devices) au lieu de localhost seul.
- STDOUT reste le JSON pur du serveur (ligne d'info sur stderr) ; l'accès reste
  gated par la clé de session `?key=…` ; les flags passés après surchargent les
  défauts. Sélection de la copie superpowers la plus récente du cache npm par
  timestamp de chemin (plusieurs copies coexistent).
- Charte Jellycode (règle 1) : lancement du Visual Companion toujours via le
  wrapper, jamais via `start-server.sh` directement ; URL complète (avec clé)
  systématiquement transmise.
- Testé sur banc : écoute 0.0.0.0 confirmée (`ss`), URL joignable sur
  192.0.2.10, arrêt propre.
## [0.68.0] - 30 septembre 2026
### ⚡ Skill parc git-test-hygiene — hygiène git des cycles de test
- Nouveau skill `.opencode/skills/git-test-hygiene/` : état propre avant test
  (`git status` réflexe, `git stash -u`, cycle rouge/vert sans pollution WIP,
  stash nommé systématique, « le stash n'est pas une poubelle »), staging
  discipliné (`git add` ciblés, `add -p`, commits atomiques par intention,
  `reset --soft` avant push), boucle de test graduée (unitaires ciblés → scope
  élargi → `verify-feature` en fin de cycle ; stash pour comparer deux
  variantes ; bisect réservé aux régressions historiques).
- Câblage : règle 8 « Hygiène git des tests » dans la charte Jellycode
  (`.opencode/agent/jellycode.md`) ; lien croisé à l'étape 3 « Travail » et
  table Skills liés de `agent-isolation-git`.
## [0.66.14] - 29 septembre 2026
## [0.67.0] - 30 septembre 2026
### ⚡ Suite de tests campagne flotte — merge feat/maj-flotte-simulation-tests
- `scripts/campagne-flotte/` : inventaire de flotte, scénarios de mise à jour,
  tests de sync app↔hub — suite validée **75/75 sur banc** (run 4) pendant la
  préparation de la campagne de réintégration 26/09.
- Runner banc : rapports générés ignorés (`scripts/campagne-flotte/rapport-campagne.*`),
  union `.gitignore` (checkpoint/ conservé).
- Ledger SDD de la campagne intégré (`.superpowers/sdd/progress.md`).
### ⚡ Pointeur template 2.28.3 — réparation auto des permissions de volumes au boot
- `HUBapp_TEMPLATE_base` : f68d833 → f073671 (**2.28.3**) — l'entrypoint de
  l'api démarre en root, corrige la propriété des volumes de données
  (storage/uploads/certs/data) puis bascule en appuser via gosu ; caps
  CHOWN/SETUID/SETGID ajoutées au service api du compose.
- Motivation : incident prod app-exemple (site client) — volumes créés
  par root → app non-root en lecture seule (SQLite readonly, locks Hub) →
  500 sur toute création. Un simple redémarrage répare désormais tout.
## [0.66.13] - 28 septembre 2026
### ⚡ Guide technique visualDev_guide.html à jour (audit complet vs code)
- Audit ligne à ligne de `docs/visualDev_guide.html` contre le code réel (HUB_base
  3.62.2, hubctl 0.10.2, template 2.28.2) ; corrections factuelles :
  - Hub : 27 routeurs FastAPI (24 avant) ; access token JWT 8 h par défaut (30 min avant).
  - hubctl v0.10.2 : wrapper `./hubctl` + TUI documentés ; flags réels des
    sous-commandes (export `--no-encrypt`, debug `--model`/`--status`,
    pra-restore `--snapshot/--apps/--yes/--force`, seed `-o/--force`,
    socle build `--force`) ; vault : sous-commandes CLI réelles
    (backup/restore/status/export/import/app list/app set-url).
  - Template : import `from hub_auth import` (absolu) ; 25 fichiers pytest (15 avant) ;
    hiérarchie rôles viewer<user<manager<admin ; datation allocation ports
    (Hub depuis 2.13.0, propagation POSTGRES_PORT corrigée 2.18.2).
  - Makefile apps : 39 cibles (35 avant) + section enrichie (sync-env, health,
    db-shell, ssl, lint-classes, verify-ui, refresh-design-seed, clean) ;
    `make test` = SQLite en mémoire, parallèle.
  - Migrations : précision rejeu si échec réel (migration non marquée appliquée).
- Points vérifiés exacts, inchangés : 4 services Hub, ~36 tables, PG16 Hub/PG15 apps,
  endpoints SSO/M2M, OIDC 30 échecs/60 s, jwt overlap 24 h, pra-restore 7 étapes,
  PARKEV1, atelier ports 10000-10499 / subnet 10.210.x, 14 sous-commandes hubctl.
## [0.66.12] - 28 septembre 2026
### ⚡ parc-isolate : support submodules et repos imbriqués
- `MAIN_ROOT` résolu depuis le dépôt **courant** : cas dépôt classique (gitdir
  commun `<racine>/.git`, appel depuis le principal ou un worktree lié) et cas
  submodule/dépôt imbriqué (racine via `core.worktree` relative au gitdir
  commun, puis fichier `gitdir`, puis toplevel courant).
- **Garde-fou** : abort propre si la racine déduite ne partage pas le gitdir
  commun du dépôt courant — au lieu d'opérer silencieusement sur un autre dépôt.
- Contexte (incident 28/09/2026) : exécuté depuis HUB_base (submodule), le
  script résolvait `MAIN_ROOT=.git/modules` et créait branche poussée + worktree
  sur le méta-repo, avec registre écrit dans `.git/modules/.worktrees/_agents/`.
- Tests : `--list` depuis POULIDOR / HUB_base / HUBsocle / worktree lié ; E2E
  isolation + cleanup dans HUB_base (worktree au bon endroit, registre local,
  push sur le bon origin) ; garde-fou vérifié.
## [0.66.11] - 26 septembre 2026
### ⚡ Pointeur HUB_base 3.61.1 → 3.62.1 (rattrapage 3.62.0 inclus)
- **HUB_base 3.62.0** — Notifications temps réel sans refresh + badge messages
  filtrable : SSE `error_logged` enrichi + `active_users_changed` (cooldown 2 s) ;
  badge messages navbar filtrable par priorité (préférence globale instance,
  `GET/PUT /api/messages/badge-priorities`, roue crantée vue admin Messages) ;
  10 nouveaux tests, suite 1213 passed.
- **HUB_base 3.62.1** — Fix test flaky `test_app_deploy` (placeholder `?` hors
  alphabet token_urlsafe, ~1/64 de faux échec) + suppression de l'entrée
  CHANGELOG placeholder orpheline [3.61.1] du 20/09.
## [0.66.10] - 26 septembre 2026
### ⚡ Checklist campagne réintégration apps + guide de mise en place à jour
- **Checklist imprimable** : `docs/checklists/2026-09-26-campagne-reintegration.md` —
  Phase 0 pré-campagne (coffre, nettoyage disque, parasites, down global sans `-v`,
  vérif hub seul), 5 services d'appui, 10 apps parc en blocs phases A→E (verdict
  GO/NO-GO), 23 apps legacy MIGRATION (down + priorités de migration suggérées),
  carte des 10 pièges connus, mémo outils, journal de campagne.
- **Audit guide de mise en place (26/09)** : `install.sh`, `update-hub.sh`,
  `architecture.html` conformes ; dérives corrigées — `README.md` (badge 0.66.9,
  HUB_base 3.61.x, template 2.28.x, hubctl 0.10.x, 63 outils MCP, PG 15 apps / 16 hub,
  emplacement des versions HUBCSS/hub-mcp), `docs/guide-hub/` (version parc
  0.54.1 → 0.66.9 via `guide.js` + 12 footers ; `hubctl.html` : + sous-commande `jwt`
  [keys/rotate/revoke/cleanup] et TUI dashboard à accès direct 1-6/0 à la place de la
  navigation menu plat ; `make.html` : + cibles test/test-seq/test-cov/test-docker ;
  `presentation.html` : 14 sous-commandes), `docs/guide-parc-poulidor.md` (instantané
  versions 26/09, Makefile hub 6 cibles d'exploitation + 4 de test aux §2.3/§6.1,
  110 fichiers de tests), `install.sh` (usage avec `--no-runner`).
## [0.66.9] - 24 septembre 2026
### ⚡ TTL tokens : alignement docs + hubctl sur 8h LAN
- **Doc** : `migrate-app-template` §D.3.1 — le contexte « access tokens HUB 30 min » est
  marqué historique (TTL actuel 480 min = 8h en LAN ; refresh proactif du dashboard
  2 min avant expiration, `HUB_base/frontend/public/js/api.js`).
- **Pointeurs** : `hubctl_src` → 82fd01c (**v0.10.2** : `hubctl init` génère désormais
  `ACCESS_TOKEN_EXPIRE_MINUTES=480` au lieu de 30 — cause réelle des sessions 30 min
  sur les déploiements initialisés via hubctl) ; `HUBapp_TEMPLATE_base` → f68d833
  (**v2.28.2** : skill app `hub-notifications`, doc TTL JWT 15 min → 8h).
## [0.66.8] - 23 septembre 2026
### ⚡ Runbook : socle minimum 2.28.1 (garde HUB_HOST legacy)
- `docs/runbook-apps-socle.local.md` : socle requis passé de 2.28.0 à
  **2.28.1** — le garde `HUB_HOST` (sync_hub_host) est indispensable sur le
  banc legacy (sinon écrasement par l'IP docker interne du hub, register M2M
  en timeout). Cycle pilote validé : app `test-socle-228` scaffoldée depuis
  2.28.0, fallback subnet 198.51.100.20/24, register M2M 200 au hub legacy,
  hub_connected: true.
## [0.66.7] - 23 septembre 2026
### ⚡ Pointeur HUBapp_TEMPLATE_base → 2.28.1
- `HUBapp_TEMPLATE_base` 2.28.1 : sync_hub_host conserve `HUB_HOST` quand le
  Hub y répond déjà — le hub legacy annonce l'IP docker interne de son
  conteneur, qui écrasait l'IP LAN joignable à chaque `make sync-env`
  (register M2M en timeout). Découvert par le pilote `test-socle-228` sur le
  banc du hub legacy.
## [0.66.6] - 23 septembre 2026
### ⚡ Runbook du hub legacy + pointeur HUBapp_TEMPLATE_base → 2.28.0
- `HUBapp_TEMPLATE_base` 2.28.0 : les apps socle tournent désormais sur le hub
  `hub-legacy` (3.9.x, pré-H9) sans blocage de sous-réseau —
  `scripts/set_app_subnet.py` (écriture manuelle de `APP_SUBNET`, plage dédiée
  legacy `198.51.100.20/16`, disjonction réseaux Docker actifs + `.env`
  voisins, `--check`/`--force`/backup horodaté) + fallback local automatique
  dans `ACTIONS/PYTHON/allocate_ports.py` (hub sans `allocate-ports` →
  allocation locale ; hub neuf inchangé). +23 tests, smoke réel banc.
- **Ajouté** : `docs/runbook-apps-socle.local.md` — procédure de déploiement
  d'une app socle sur le hub legacy (propagation 2 fichiers, plage 198.51.100.20/16
  vs 10.50/16 hub neuf et 10.210.x ateliers, dégradations legacy acceptées :
  SSE, grâce refresh, PKI, deps/sync-report, et risque recovery M2M si le
  hub legacy est patché ≥ 3.9.5).
## [0.66.5] - 22 septembre 2026
### ⚡ Pointeur HUBapp_TEMPLATE_base → 2.27.1
- `HUBapp_TEMPLATE_base` 2.27.1 : suite d'audit du socle — backup streaming
  (data.json écrit sur disque par batchs, restore sans BytesIO du ZIP
  complet), PyJWKClient sorti de la boucle asyncio (fetchs en to_thread,
  décodage sans réseau, refresh + retry sur kid inconnu), snippets des
  skills badge-search/bulk-operations en async. +13 tests (249 verts).
## [0.66.4] - 22 septembre 2026
### ⚡ Pointeur HUBapp_TEMPLATE_base → 2.27.0
- `HUBapp_TEMPLATE_base` 2.27.0 : release d'audit du socle — correction des
  bloquants P0 (ports `make dev`, endpoints `/api/hub/data` cassés, messagerie
  SSE jamais câblée), sécurité/fiabilité P1 en TDD (path traversal du storage,
  crash-recovery et verrou outbox, `require_role` fail-closed, migrations
  partielles non marquées appliquées), cohérence P2 (MSW aligné sur l'API
  réelle, démo DEV-only, docs MCP à 77 outils, garde-fou plugin, skills
  réancrés) et hygiène P3 (Pydantic v2 natif, refs obsolètes, ESLint
  frontend). +36 tests (236 verts).
## [0.66.1] - 22 septembre 2026
### ⚡ Pointeur HUBapp_TEMPLATE_base → 2.26.4
- `HUBapp_TEMPLATE_base` 2.26.4 : le serveur MCP `hub` (~66 outils) est
  **désactivé par défaut** dans l'`opencode.json` du template, complété par les
  commandes `/hub-on` `/hub-off` pour la bascule à la demande (fichiers identiques
  au méta-repo 0.66.0 — parité de maintenance). Suite directe de l'allègement de
  contexte agent (~20K tokens/tour) opéré en 0.66.0 côté méta-repo.
## [0.66.0] - 22 septembre 2026
### ⚡ Allègement du contexte agent + fast-path isolation
- **`scripts/parc-isolate`** : fast-path du skill `agent-isolation-git` — registre
  (sous lock, collision détectée parmi les `active`), branche depuis `origin/main`,
  worktree et push upstream en 1 appel ; `--list`, `--cleanup <branche>`,
  `--release-lock` ; rollback registre+branche si échec `worktree add`. Validé en
  selftest (création → refus doublon → cleanup → registre propre).
- **Contexte opencode allégé (~20K tokens/tour)** : MCP `hub` (~66 outils) et
  `zai-mcp-server` (9 outils) désactivés par défaut dans `opencode.json` ;
  nouvelles commandes `/hub-on` et `/hub-off` pour basculer (redémarrage opencode
  requis ; en attendant, opérations Hub via `hubctl`/bash).
- **Seuils superpowers** (`AGENTS.md` + `jellycode.md`) : `brainstorming` réservé aux
  vraies features / changements de comportement notables ; TDD réservé à la logique
  métier/backend (UI → `verify-feature`) ; `verification-before-completion` et
  `systematic-debugging` toujours applicables.
- **Skill `agent-isolation-git`** : procédure fast-path scriptée documentée
  (politique stricte inchangée — worktree obligatoire sans exception).
- **Descriptions de skills parc resserrées** (migrate-app-template, proxy-transparent,
  hub-oidc-manager, app-workshop-mover) : triggers conservés, prose explicative
  coupée (chargées dans chaque prompt système).
## [0.65.1] - 21 septembre 2026
### ⚡ Guide de migration définitif — validé pas à pas sur banc neuf
- `docs/handover/2026-09-20-migration-legacy-hub-neuf-runbook.md` restructuré en
  **guide opérationnel définitif** : 4 phases (prérequis/inventaire, préparation cible,
  répétition sur cible, fenêtre jour J) + validation 48 h + rollback + incidents.
- Chaque étape : commande exacte, sortie attendue ligne à ligne, case à cocher,
  critère de succès — **exécutée dans cet ordre sur banc neuf** (VM `client-mig-gd`
  + banc legacy, zéro improvisation) : restore legacy complet, purge/rejeu
  fourche 027, comptages hub et données métier identiques, apps hub_connected zéro 403.
## [0.65.1] - 21 septembre 2026
### ⚡ Pointeur HUBapp_TEMPLATE_base → 2.26.3
- `HUBapp_TEMPLATE_base` 2.26.3 : le garde-fou d'instance Hub
  (`sync_hub_host.py`) documente désormais la procédure de bascule
  volontaire (corriger `HUB_HOST`, supprimer `HUB_INSTANCE_ID`, relancer
  `make sync-env`) — retour d'expérience exemple-app-20 1.1.2.
---
## [0.66.3] - 22 septembre 2026
### 🧪 Cheatsheet dev banc + scripts de reset
- **`docs/cheatsheet-dev-banc.md`** (nouveau, ~190 lignes) : l'outil de travail des
  devs disposant d'un parc complet en local — installer/réinstaller (install, seed,
  vm-lab), itérer sur le code du Hub (up-dev ⚠️ sans hot-reload depuis les incidents
  du 14/09, bascule de branche, tests), réinitialisations (scripts + version manuelle +
  re-registration FORCE_REPLACE_APP/.hub_credentials), comptes & tokens de test (login
  admin, user de test, approbation des pending en curl), M2M (discover, JWKS,
  socle-check), debug (psql, SQL utiles), pièges du banc.
- **`scripts/banc/reset-hub.sh`** : reset du Hub en 3 niveaux (`--db-only` défaut /
  `--full` secrets+certs / `--env` + hubctl init --force), confirmation tapée RESET,
  `--dry-run`, health check, rappel re-registration.
- **`scripts/banc/reset-app.sh`** : dé-enregistrement API admin (depuis .secrets),
  compose `down -v` prod + atelier, balayage des volumes **par label compose**
  (jamais par préfixe), purge .hub_credentials, `--full` = backup tar.gz + rm dossier.
- Guide : matrice §6.2 enrichie ; corrige « uvicorn --reload » (3 occurrences — le
  dev overlay n'a PAS de hot-reload API depuis le 14/09/2026) ; README : ligne cheatsheet.
## [0.66.2] - 22 septembre 2026
### 📖 Guides du parc mis à jour (0.66.1 → état réel) + Quick Actions
- **`docs/guide-parc-poulidor.md`** : versions actualisées (parc 0.66.1, Hub 3.61.1,
  hubctl 0.10.1, socle 2.25.1, template 2.26.4) ; **nouvelle §1.4 « Quick actions »** —
  ~30 commandes directes en 5 catégories (parc entier, Hub seul via `./hub.sh update`,
  app précise via atelier ou voie directe, résilience/PRA avec dry-run d'abord,
  sécurité/socle/HTTPS) ; §3.2 portée à **14 sous-commandes** (`jwt`, `socle`) + note
  `hub.sh` ; §4.3 à **39 cibles** Makefile (`update-env`, `test-seq`, `lint-classes`,
  `verify-ui`) ; §2.2 « Évolutions 3.51→3.61.1 » (cloisonnement M2M atelier/prod,
  socle-check, moniteur PAT GitHub, self-client OIDC, ajout d'app fiable, trousseau
  JWT multi-kid ⚠️ snapshots forward-only ≥ 3.59.0, PKI apps) ; §5.3 note forward-only ;
  cheat-sheet et matrice docs enrichies (PROCEDURE-CA, activer.py, runbook migration,
  outillage, migrationv1_rapport).
- **`docs/visualDev_guide.html`** : nouvelle section **« ⚡ Actions rapides »** (5 cartes
  copiables + nav) ; versions 5 composants ; 14 sous-commandes (lignes jwt/socle) ;
  caption PRA forward-only ; nav « Agent IA » restaurée.
- **`docs/migrationv1_rapport/`** commité (23 fichiers, bilan 35 apps sur 2 hubs —
  référencé par la matrice du guide).
- Passe du 15/09 (préexistante, non commitée) préservée dans un commit dédié (0c2e5b2).
## [0.65.0] - 21 septembre 2026
### ⚡ Outillage migration one-shot legacy → hub neuf (répété et validé en VM)
- **`scripts/migration-legacy/extract_legacy.sh`** : extraction à froid d'un serveur
  hub legacy → archive chiffrable au format park-export (modes `--inventory`/`--extract`,
  stop échelonné -t 30 + attente readiness pg, dumps via démarrage temporaire des seuls
  postgres, garde d'appartenance compose `working_dir`, trap EXIT de relance, manifest
  contractuel + self-check). Testé sur le banc legacy : 34/34 dumps, zéro PANIC.
- **`scripts/migration-legacy/encrypt_archive.py`** : chiffrement PARKEV1 (réutilise
  `park_export.encrypt_archive`) — round-trip déchiffrement `hubctl restore` prouvé.
- **`scripts/migration-legacy/rewrite_urls.py`** : réécriture idempotente des URLs hub
  après changement d'IP (`--dry-run`), prouvée avec psql réel.
- **Runbook jour J** `docs/handover/2026-09-20-migration-legacy-hub-neuf-runbook.md` :
  séquence complète enrichie des 7 leçons de la répétition VM (bootstrap admin →
  `compose down` hub avant restore, seed = conteneurs créés + slugs legacy, récupération
  DB hybride, approbation apps pending, re-pointage `.env`, URLs résiduelles + ZIP
  fichiers, durées : fenêtre 1 h–1 h 30).
- **Pointeur `hubctl_src` → 0.10.1** : reset DB hub avant `pg_restore` + réconciliation
  migrations fourchues 027 (fixes prouvés en répétition VM : restore legacy complet,
  027 purgée puis rejouée, comptages hub identiques, 3/3 apps hub_connected zéro 403).
- Spec : `docs/handover/2026-09-20-migration-legacy-hub-neuf-design.md` ;
  plan + journal VM : `build/vm-lab/client-mig-legacy/journal.md`.
bre 2026
### ✨ `scripts/update-submodules.sh` — filet de sécurité de mise à jour
- **Ajouté** : script autonome qui aligne TOUS les sous-modules sur les pointeurs
  du méta (`git submodule update --init --recursive`) — à utiliser quand
  `./hubctl update` ne fonctionne pas.
- Par défaut : fetch + fast-forward `origin/main` d'abord ; si le ff est refusé
  par un WIP local en conflit, aligne sur les pointeurs **locaux** avec
  avertissement explicite (non bloquant).
- Options : `--no-fetch` (pointeurs locaux), `--force` (écarte les modifications
  locales des sous-modules, confirmation requise sauf `--yes`), garde-fou
  branche `main`, état avant/après + versions des composants affichés.
## [0.63.5] - 20 septembre 2026
### ⚡ template → 2.26.2 (fix carte hub : version poussée au register)
- **HUBapp_TEMPLATE_base → 2.26.2** (depuis 2.26.1) : `register()` du socle
  app court-circuitait quand `.hub_credentials` existait déjà et ne poussait
  jamais la version — la carte des applications du hub restait figée sur
  l'ancienne version après chaque mise à jour d'app. Désormais, le fichier de
  credentials porte la version du dernier enregistrement ; si elle diffère de
  `APP_VERSION` (déploiement d'une montée de version), un register complet
  met la version du hub à jour. Détail : CHANGELOG template 2.26.2.
---
## [0.63.4] - 20 septembre 2026
### 📚 template → 2.26.1 (doc HUB_MCP alignée sur le MCP 0.4.2)
- **HUBapp_TEMPLATE_base → 2.26.1** (depuis 2.26.0) : `docs/HUB_MCP.md` ne liste
  plus `hub_auth_create_bootstrap_token` / `hub_auth_list_bootstrap_tokens`
  (supprimés du MCP v0.4.2). Catalogue doc : **63 outils**.
## [0.63.3] - 20 septembre 2026
### 🔌 hub-mcp → 0.4.2 (retrait des 2 outils bootstrap morts)
- **hub-mcp → 0.4.2** (depuis 0.4.1) : `hub_auth_create_bootstrap_token` et
  `hub_auth_list_bootstrap_tokens` supprimés — fonctionnalité jamais implémentée
  côté HUB (stubs d'erreur depuis v0.4.0). Catalogue : 65 → **63 outils**.
- Vérifié : aucun endpoint bootstrap dans `HUB_base/hub/app/routes/`.
## [0.63.2] - 20 septembre 2026
### 🤖 Persona `jellycode.md` — liste Skills app corrigée
- **Skill fantôme retiré** : `hub-messages-integration` (n'existe pas — ancien nom
  de `hub-notifications`).
- **Ajouts** : `bulk-operations`, `app-dependencies` — la liste couvre à nouveau
  les 13 skills du template.
- **MCP** : « ~85 outils » → « ~65 outils » (65 réellement exposés, comptés sur
  hubctl 0.10.0).
## [0.63.1] - 20 septembre 2026
### 🏷️ Skill du proxy transparent : `proxy-ia` renommé `proxy-transparent`
- Le skill suit le renommage de l'application de référence, dont le nom est
  neutralisé en open source (slug `exemple-app`, anciens noms retirés).
- Dossier `.opencode/skills/proxy-ia/` → `.opencode/skills/proxy-transparent/`,
  frontmatter `name`, titre et nom du pattern alignés. Aucune autre référence
  dans le repo (le persona `jellycode.md` ne cite pas le skill).
## [0.63.0] - 20 septembre 2026
### 📚 Resync des skills parc (audit vs code réel)
- **vault-manager** : réécrit — le coffre n'est plus « read-only » : `restore()`/`restore_all()`
  (coffre → disque : .env + secrets + DB + re-clone apps), passphrase auto-générée + clé locale
  `parc.vault.key`, dump DB (7 tables) + réplication PRA dans `backup_all`, purge `ws:`, CLI `hubctl vault`.
- **release-on-main** : cas `scripts/bump_version.py`/`make bump-*` (apps — gap constaté en release réelle),
  cas `pyproject.toml` (hub-mcp), dérivés HUB_base/HUBCSS, pointeur sous-module = release méta,
  garde-fou « git status avant bump » (incident 17/09).
- **create-hub-app** : 3 faits faux (`make health` sans retry, dérivés sync-env, ref README),
  skill fantôme `hub-messages-integration` retiré, flags non-interactifs, note env opencode, HTTPS par défaut.
- **migrate-app-template** : refs « 2.8.0 » → lecture dynamique de `HUBapp_TEMPLATE_base/VERSION`, G.1 aligné `release-on-main`.
- **app-workshop-mover** : atelier miroir prod (hubctl 0.10.0) — `HTTPS_ENABLED` (7+1 clés),
  `_ws_compose_files`, slugification, `input()`, numéros de ligne retirés (anti-drift).
- **proxy-transparent** : app de référence renommée (slug `exemple-app`, anciens noms neutralisés).
- **hub-oidc-manager** : espace parasite dans un trigger.
## [0.62.1] - 20 septembre 2026
### 🔧 Pointeur submodule — HUB_base 3.61.1 (SAN certs : localhost)
- **HUB_base → e7219c2 (3.61.1)** : le SAN des certs émis par `cert/issue`
  inclut `PKI_CERT_DOMAINS` (localhost) — `curl --cacert ca.crt
  https://localhost:<port>` passe la vérification. Ré-émission automatique
  par cert_sync (changement de SAN détecté).
---
## [0.62.0] - 19 septembre 2026
### 🔒 HTTPS par défaut sur la flotte — template 2.26.0, hubctl 0.10.0, HUB_base 3.61.0 (PKI apps)
- **Template → 2.26.0** (`HUBapp_TEMPLATE_base` f7572c1) : `HTTPS_ENABLED=true`
  par défaut (docker-compose api+frontend, docker-entrypoint.sh, config.py,
  Makefile `up` opt-out explicite `false`) ; docs/HTTPS.md ; fix `generate-ssl.sh`
  clé 644 (bug dormant 2.24.2 : `USER nginx` + mount `:ro` cassait le boot HTTPS).
- **hubctl → 0.10.0** (33c48a0) : `HTTPS_ENABLED=true` garanti dans le `.env`
  généré (choix app respecté) ; ateliers HTTPS (`.workshop.env` + override
  `docker-compose.https.yml` si embarqué).
- **HUB_base → 3.61.0** (2fb0e8d) : `POST /api/apps/cert/issue` — émission des
  certs apps par la PKI « Hub Local CA » (cherry-pick feat/apps-github-refonte,
  anti cross-slug inclus ; 7 tests).
- **Campagne flotte** : 22 apps activées en HTTPS (backup + checkpoint + vérifs,
  playbook `scripts/https-flotte/`), portail mis à jour automatiquement (re-register
  JIT), banc de campagne PASS 75/75. Reportées (socle sans mécanisme SSL, à leur
  migration) : exemple-app-22, exemple-app-27, exemple-app-25. Rapport : `scripts/https-flotte/rapport-https.md`.
- `PROCEDURE-CA.md` : import de la CA sur les postes (Windows + Firefox) — zéro
  avertissement navigateur une fois la CA importée.
---
## [0.61.2] - 19 septembre 2026
### ⚡ Pointeur submodule — complément release HUB_base 3.60.1
- **HUB_base → ff7ec5a** : commit manquant du bump (VERSION + fichiers
  dérivés INTEGRATION.md / index.html restés sur 3.60.0 dans le commit de
  release 3.60.1 — pattern incident du 17/09, rattrapé).
## [0.61.1] - 19 septembre 2026
### ⚡ Pointeurs submodules — fix backups volumineux (OOM) + nginx 1G
- **HUBapp_TEMPLATE_base → 2.25.0** (b1bb1e9) : création de backup en
  streaming disque (fin de l'OOM > 150 Mo, incident exemple-app-2 du 19/09),
  mem_limit api 1G, nginx client_max_body_size 1G. Détail : CHANGELOG du
  submodule.
- **HUB_base → 3.60.1** (02b6782) : nginx client_max_body_size 50M → 1G
  (imports de gros backups). À appliquer au hub au prochain redéploiement
  frontend. Rattrape aussi le pointeur 3.60.0 resté non commité.
- Nettoyage : suppression de `main` du template des 2 commits d'app
  instanciée par erreur (ctrl-tg 0.0.1, VBA) — lignée 2.x rétablie.
## [0.61.0] - 17 septembre 2026
### 🛠️ CI du parc — pointeurs submodules + health des hubs (runner self-hosted)
- **Nouveau workflow** `.github/workflows/ci.yml` (2 jobs, runner self-hosted
  `[POULIDOR]` — org GitHub gratuite, zéro minute facturée) :
  - `submodule-pointers` : chaque pointeur de submodule doit être **poussé ET mergé**
    sur l'`origin/main` de son dépôt — dynamique (`git ls-tree`), couvre les 6
    submodules actuels ; c'est le garde-fou de l'incident type du 17/09 ;
  - `hub-health` : health `/api/health` des hubs, ports via la variable de repo
    `HUB_PORTS` (défaut `8000` = prod) — hubv2/legacy se réajoutent via la variable.
- Scripts : `scripts/ci/check_submodule_pointers.sh` et `check_hub_health.sh`
  (verbatim de l'archive `hub-base-an1-an2`, tip `394ca32`) ; `install_runner_ci.sh`
  déjà sur main (identique).
- Adaptations du portage (spec `docs/superpowers/specs/2026-09-17-portage-ci-parc-design.md`,
  approche A) : déclencheurs `push main` + `pull_request` (au lieu de toutes les
  branches), et clone via `git fetch origin "$GITHUB_REF_NAME"` qui fonctionne aussi
  sur les évènements `pull_request` (le `--branch` d'origine cassait sur `N/merge`).
- **Runner à installer** (op, hors code) : `sudo DRY_RUN=true ./scripts/install_runner_ci.sh`
  puis installation réelle — la CI restera « queued » tant qu'aucun runner n'est enregistré.
- Consigne conservée de la source : pas d'`actions/checkout` (extraheaders GITHUB_TOKEN
  incompatibles avec les submodules privés), `GIT_CONFIG_GLOBAL=/dev/null`, SSH natif.
## [0.60.0] - 17 septembre 2026
### 🛡️ Politique — isolation worktree obligatoire (règle stricte du parc)
- **Nouvelle règle permanente** : toute intervention qui touche du code (ou la
  configuration des outils) dans un dépôt du parc passe par `agent-isolation-git`
  AVANT la moindre modification — 1 agent = 1 worktree = 1 branche, registre partagé,
  merge sérialisé sous lock. Aucune exception (questions et lecture hors périmètre).
- `AGENTS.md` : nouvelle section « Isolation git obligatoire (règle stricte) ».
- `.opencode/agent/jellycode.md` : nouveau point 6 de la Charte (non négociable).
- `.opencode/skills/agent-isolation-git/SKILL.md` : description et « When to Use »
  passent de « cas d'usage occasionnel » à « obligatoire, systématique ».
- **Motivation** : incident HUB_base du 17/09/2026 — une session parallèle active a
  failli entrer en collision sur VERSION/CHANGELOG (bump empilé sur une release non
  commitée) ; le critère « d'autres agents pourraient être actifs » est remplacé par
  « systématique ». Le présent re-pointeur dédoublonne aussi l'entrée [0.59.3]
  (doublon issu de la fusion avec l'entrée non commitée de la session parallèle).
- Appliqué immédiatement : cette politique elle-même a été développée, mergée et
  releasée via le cycle complet du skill (registre `jellycode-405a5f1b`, branche
  `feat/isolation-worktree-obligatoire`, merge `--no-ff` sous lock).
## [0.59.3] - 17 septembre 2026
### ⚡ Pointeur HUB_base → 3.59.3 (correctifs critiques portail + perf + docs compatibilité)
- **HUB_base → 3.59.3** (merge `fix/api-class-closing-brace`, `c0a262b`) :
  - accolade fermante `class HubAPI` perdue en 3.58.0 (`api.js`) — écran de
    chargement infini du portail (ni login ni dashboard) ;
  - `GET /api/users` 500 sur email legacy `@hub.local` (lecture tolérante,
    écriture toujours stricte) ;
  - cache `{kid: PEM public}` du trousseau JWT — ~250 ms gagnés sur chaque
    requête authentifiée (`auth/me` : 250 → 9 ms mesurés en prod) ;
  - access token 8 h aligné sur le cookie OIDC ;
  - test anti-régression `node --check` sur les 40 JS du frontend.
- **Inclus dans la release** (docs rédigés par session parallèle, intégrés au commit
  `d74024b`) : `docs/COMPATIBILITE.md` réécrit (instantané 17/09 — versions réelles
  des 6 composants, contrat app↔Hub factuel, OIDC one-shot+PKCE documenté) et
  `JWT_KEY_OVERLAP_HOURS=24` ajouté au `.env.example`.
- Détails complets : `HUB_base/CHANGELOG.md` [3.59.3].
## [0.59.2] - 17 septembre 2026
### 📖 Refonte des READMEs du parc (7 dépôts) + pointeurs composants
- **Mécanique** : refonte des READMEs selon le canevas commun (bannière + badge de
  version, rôle, place dans le parc avec Mermaid, démarrage vérifié, docs liées) —
  spec : `docs/superpowers/specs/2026-09-16-readmes-parc-design.md`.
- **README racine** : vitrine du parc — badges, diagramme d'architecture Mermaid,
  tableau des 6 composants avec versions, arborescence corrigée (HUBCSS et hub-mcp
  y manquaient), provider OIDC et snapshots ajoutés au résumé Hub SSO, sous-commande
  `jwt` ajoutée à la liste hubctl.
- **HUB_base → 3.59.2** : création du README (rôle, fonctionnalités des 23 routeurs,
  stack réelle vanilla JS, place dans le parc, démarrage, 9 docs liées).
- **HUBsocle → 2.25.1** : README réécrit (socle pip/npm, images, CI, versionnage).
- **Hubctl → 0.9.1** : README racine créé (13 sous-commandes à jour du parser) +
  bannière hubctl_cli.
- **hub-mcp → 0.4.1** : README complété (catalogue des 65 outils, place dans le parc).
- **HUBCSS → 0.2.4** : badge de version + section « Place In The POULIDOR Park » (EN) ;
  inclut aussi le commit distant 0.2.3 (`docs/CASCADE.md`) au pointeur.
- **HUBapp_TEMPLATE_base → 2.24.2** : bannière + place dans le parc + section
  « Commandes make » (~37 cibles) ; fichiers dérivés resynchronisés (2.23.7 → 2.24.2).
## [0.59.1] - 16 septembre 2026
### 📖 Pointeur HUB_base → 3.59.1 (cahier des charges — réponses aux points d'audit)
- **HUB_base 3.59.1** (`6ff26dc`) : cahier des charges porté à l'état de l'art v3.59.0 —
  rotation des clés documentée (trousseau multi-kid, JWKS dynamique, aucun redémarrage
  côté apps), SPOF assumé avec stratégie de reprise bare-metal explicite (§3.3/§7.6),
  quiesce clarifié (délégation à l'application, HUB sans accès aux volumes), chiffres
  réactualisés (tests ≈1050, 107 fichiers). Livrable HTML reconstruit + vitrine alignée.
## [0.59.0] - 16 septembre 2026
### ⚡ Pointeurs HUB_base → 3.59.1 (rotation multi-kid JWKS + cahier des charges) + hubctl → 0.9.0
- **HUB_base 3.59.1** (`6ff26dc`, incl. 3.59.0 `4a22e5e`) : rotation multi-kid du JWKS (trousseau `secrets/jwt_keys/`,
  overlap 24 h, révocation d'urgence, endpoints `/api/auth/keys*`, kid thumbprint RFC 7638)
  + découplage du chiffrement des snapshots sur la paire `backup_*.pem` (repli legacy intégral,
  PRA rehearsal validé sur VM lab ; 3.59.1 = cahier des charges (réponses audit rotation/SPOF/quiesce)). Forward-only : les snapshots créés en ≥ 3.59.0 exigent ≥ 3.59.0.
- **hubctl 0.9.0** (`eba23ff`) : sous-commande `hubctl jwt keys|rotate|revoke|cleanup` ;
  fix login admin (`/api/auth/token`, l'ancien `/api/token` est mort).
- Validé extivement sur VM lab (jwks-359 + jwks-359b, from scratch) : install propre,
  rotation sans rupture, compromission, PRA, repli legacy, coffre statique.
## [0.58.5] - 15 septembre 2026
### ⚡ Pointeur HUBapp_TEMPLATE_base → 2.24.1 (tests tolérants au slug instancié)
- HUBapp_TEMPLATE_base 2.24.1 (`32c510e`) : mocks de tests sur `settings.APP_SLUG`
  (38 échecs `test-docker` si slug d'app instanciée ≠ `mon-app`) + `test-seq` dans `.PHONY`.
- Les apps hériteront à leur prochaine migration template.
## [0.58.4] - 15 septembre 2026
### 🐛 install.sh — keyring Docker idempotent (2e run)
- **Corrigé** : `gpg --dearmor -o` refuse d'écraser `/etc/apt/keyrings/docker.gpg` existant
  → `curl (23)` au 2e run de install.sh → retombée fallback docker.io/docker-compose-v2
  (crash Debian). Prouvé et corrigé via validation fresh-install en VM labo Debian 12
  (`gpg --dearmor --yes`). Installation complète re-testée verte au 3e run.
## [0.58.3] - 15 septembre 2026
### 🐛 install.sh — dépôt Docker de la bonne distro (Debian 12 fresh install cassée)
- **Corrigé** : la détection Docker routait TOUJOURS vers `download.docker.com/linux/ubuntu`
  (codename `UBUNTU_CODENAME`→`VERSION_CODENAME`) — sur Debian 12 cela produisait une URL
  sans Release file → fallback `docker.io` + `docker-compose-v2` (inexistant côté Debian)
  → `set -e` tuait install.sh en phase 1. Trouvé par la validation fresh-install en VM labo.
- Désormais : route `debian` vs `ubuntu` (Mint/neon/pop remappés vers ubuntu) selon `ID`
  d'`/etc/os-release`, avec l'URL du dépôt et le gpg de la bonne distro.
## [0.58.2] - 15 septembre 2026
### 📖 HUB_base 3.58.1 — cahier des charges mis à jour v3.58.0
- Pointeur submodule `HUB_base` → b06f95f (release 3.58.1) : cahier des
  charges porté de v3.37.0 à **v3.58.0** — intégration du delta 3.38→3.57
  (self-service OIDC, socle-check, pilotage atelier depuis la vue Santé,
  moniteur jeton GitHub, changement d'IP propagé, backups par mot de passe,
  identité stable + renommage, atelier réécrit), retrait de la fonction
  « Droits de l'application métier » reflété (23 modules), chiffres réactualisés
  (tests ≈1020, tables 36, endpoints ≈270). Livrable HTML reconstruit.
## [0.58.1] - 15 septembre 2026
### ⚡ HUB_base 3.58.0 — retrait de la fonction « Droits de l'application métier » du portail
- Pointeur submodule `HUB_base` → f25628b (release 3.58.0) : la gestion des
  droits de l'application métier quitte l'admin du hub (UI + route proxy `/api/app-rights/*`
  + tests) pour vivre exclusivement dans l'app exemple-app (page
  `/users-rights`). Infra SNI/certs (domaine réel scrubé) inchangée.
## [0.58.0] - 15 septembre 2026
### ⚡ Outillage parc : gh, tests parallèles, Node.js, doctor enrichi
Spécification `docs/superpowers/specs/2026-09-15-outillage-parc-design.md` :
- **install.sh** : `gh` (repo officiel GitHub CLI en secours sur Debian) + `nodejs`/`npm` —
  fresh install complète ; vérifs post-install non bloquantes.
- **scripts/gh-auth.sh** (nouveau) : authentification gh par le token du parc (`.secrets`
  puis DB hub `app_settings.github_token`, mécanique identique à install.sh), fallback
  interactif device flow. Idempotent, `--check` non mutant.
- **scripts/check-import.sh** : sections S8 (gh présence + authentification), S9 (Node.js ≥ 18
  + npx), S10 (QEMU/KVM, optionnel labo vm-lab) — read-only, non bloquantes.
- **docs/outillage.md** (nouveau) : inventaire central des outils du parc + pointeur README.
- **Skill migrate-app-template** : note « test parallèle par défaut v2.24.0+ » (propagation apps).
- **Pointeurs submodules** : HUB_base → 3.57.0 (`10c3108`), HUBapp_TEMPLATE_base → 2.24.0
  (`a596a40`) — `make test` parallèle par défaut (pytest-xdist) dans les deux dépôts.
## [0.57.1] - 14 septembre 2026
### ⚡ HUB_base 3.56.0 — déploiement UI des apps aligné sur la voie manuelle
- Pointeur submodule `HUB_base` → e14e5e9 (release 3.56.0) : le déploiement
  déclenché depuis l'admin hub suit désormais strictement la voie manuelle
  (`make sync-env` → `make build` → `make up` via le Makefile de l'app).
- Correctifs : plus de fuite de l'env du hub-api dans le make/compose de
  l'app (env allowlistée, parité atelier/recreate) ; `.env` écrit en parité
  `hubctl _write_app_env` (`APP_SUBNET` dès le déploiement,
  `SECRETS_ENCRYPTION_KEY` réellement persistée, chmod 0600) ; échec
  explicite si l'app n'a pas de Makefile (fin du fallback `docker compose`
  nu) ; `git pull --ff-only`.
- Suite HUB_base : 1105 passed / 0 failed (7 nouveaux tests
  `test_app_deploy.py`, cycle TDD).
---
## [0.57.0] - 14 septembre 2026
### ⚡ HUB_base 3.55.0 — self-service OIDC M2M (/api/oidc/self-client)
- Pointeur submodule `HUB_base` → dddc824 (release 3.55.0) : une app
  enregistrée peut créer/régénérer SON client OIDC via token M2M
  (`POST|GET /api/oidc/self-client`, FK `oauth_clients.app_id` résolue
  serveur, secret une seule fois, SA multi-apps 409, JWT user 403).
- Finalité : premier déploiement d'app 100 % automatique — SSO Vikunja
  sans `HUB_ADMIN_PASSWORD` côté app (spec :
  `APPS/MIGRATION/exemple-app-15/docs/superpowers/specs/2026-09-14-oidc-self-provisioning-design.md`).
- Suite HUB_base : 1098 passed / 0 failed (10 nouveaux tests
  `test_oidc_self_client.py`).
---
## [0.56.1] - 14 septembre 2026
### ⚡ Docs : runbook de portage du fix socle jsonb (exemple-app-22, exemple-app-13)
- Nouveau `docs/runbook-portage-socle-jsonb.md` : procédure complète (TDD :
  test porté, RED, patch exact, GREEN ; release-on-main app ; déploiement
  prod ; vérifications ; rollback) pour publier le fix HUBsocle v2.23.4
  dans les releases futures de `exemple-app-22` et `exemple-app-13`
  (ces apps embarquent une copie historique de `routes/backup.py`).
- Procédure validée sur clone scratch (RED vérifié, 7/7 GREEN, patch depuis
  les extraits de la doc elle-même).
## [0.56.0] - 14 septembre 2026
### ⚡ Ajouté : `scripts/install_runner_ci.sh` — installation dédiée du runner CI
- Mini-script autonome extrait de la Phase 3.5 d'`install.sh` : installe le
  runner GitHub Actions self-hosted **sans relancer toute l'installation**.
- Résolution du PAT de parc (DB du hub → variable `GH_PAT` → prompt),
  auto-détection du repo depuis le remote, service systemd
  (`User=RUNNER_USER`, labels `POULIDOR`), idempotent.
- `DRY_RUN=true` prévisualise les commandes sans root ; options
  `--repo OWNER/NAME` et `--user USER`.
- Tester avant usage : `DRY_RUN=true bash scripts/install_runner_ci.sh`.
## [0.55.8] - 14 septembre 2026
### ⚡ Runner CI GitHub self-hosted intégré à l'installation
- `install.sh` : nouvelle **Phase 3.5** — installe un runner GitHub Actions
  self-hosted en service systemd (User=REAL_USER, labels `POULIDOR`), pour
  exécuter la CI du méta sans consommer de minutes Actions (org free) et
  permettre le job « Health des hubs » (LAN-only).
- Sources du PAT de parc : DB du hub (`app_settings.github_token`), variable
  `GH_PAT`, sinon prompt interactif ; `--no-runner` pour ignorer l'étape.
- Idempotent (skip si `.credentials` + service actif), mode `DRY_RUN=true`
  pour prévisualiser les commandes ; tests harness (positif, sans PAT, PAT DB).
- Runner version : dernière release `actions/runner` (fallback 2.337.0).
## [0.55.7] - 14 septembre 2026
### ⚡ Pointeur HUBsocle v2.23.4 — restore : colonnes jsonb/json rejetées par asyncpg
- HUBsocle v2.23.4 : `_import_table_data` passait aux requêtes les dict/list
  reconstruits par `_deserialize_value` (contenu JSON des colonnes jsonb) ;
  asyncpg exige une **chaîne JSON** pour ces types → DataError
  « invalid input for query argument $N: {} » → ligne rejetée et
  « importés: 0 » rapporté en succès par le restore.
- Corrigé dans le socle : `_normalize_db_value()` (dict/list → `json.dumps`,
  scalaires inchangés) branchée sur chaque valeur importée. TDD :
  `backend/tests/test_backup_jsonb_values.py` (7 tests), suite complète
  **203 passed**.
- Détecté par les tests de transfert des bancs isolés (13-14/09) :
  `exemple-app-22`, `exemple-app-13`, `exemple-app-11` ; image
  `poulidor/socle-api:2.23.4` construite, apps bancs reconstruites.
- Note : les apps embarquant une copie historique de `routes/backup.py`
  (exemple-app-22, exemple-app-13) devront porter le fix à leur
  prochaine release.
## [0.55.6] - 12 septembre 2026
### ⚡ Pointeur HUB_base v3.52.2 — passage en atelier depuis la vue santé (apps au dossier ≠ slug)
- HUB_base v3.52.2 : les routes atelier contrôlaient le dépôt git sur
  `APPS/{slug}/` — pour les apps dont le dossier diffère du slug
  (ex. dossier `exemple-app-11` → slug « mon-app »), le bouton « Créer l'atelier »
  de la vue Santé échouait en 400 « pas de repo git ». Tous les contrôles
  passent désormais par le résolveur `_app_dir(slug)` (v3.52.1) : le passage
  en atelier fonctionne de bout en bout pour ces applications.
- Voir le CHANGELOG HUB_base v3.52.2 pour le détail.
## [0.55.5] - 12 septembre 2026
### ⚡ Pointeur HUB_base v3.52.1 — bloc atelier visible pour les apps au dossier ≠ slug
- HUB_base v3.52.1 : le Hub résolvait le dossier d'une app par `APPS/{slug}/` ;
  pour les apps dont le dossier technique diffère du slug (ex. `APPS/exemple-app`
  pour le slug « mon-app »), l'atelier apparaissait inexistant dans la vue Santé
  (pas de bloc « Atelier : … », absent du filtre « Atelier actif ») et les
  opérations atelier depuis le Hub étaient vouées à l'échec. Nouveau résolveur
  `_app_dir` (scan des `APP_SLUG` des `.env`, repli historique), branché sur
  les 8 points d'appel du workshop_service. Tests workshop : 29 verts.
- Voir le CHANGELOG HUB_base v3.52.1 pour le détail.
## [0.55.4] - 11 septembre 2026
### ⚡ Pointeur HUBapp_TEMPLATE_base v2.21.2 — alignement socle 2.23.2
- HUBapp_TEMPLATE_base v2.21.2 : portage des fixes HUBsocle 2.21.1→2.23.2
  applicables au template monolithique — propagation IS_SHARED au register
  cache (AN-3) + deadlock flock ré-entrant, backup list triée/métadonnées
  cohérentes (AN-4), health/detailed discovery LIVE (AN-5), erreurs restore
  surfacées (AN-7), formatApiError front. Les futures apps créées depuis le
  template naissent avec le fix AN-3 ; suite template 165 tests verts.
- Voir le CHANGELOG HUBapp_TEMPLATE_base v2.21.2 pour le détail.
## [0.55.3] - 11 septembre 2026
### ⚡ Pointeur HUB_base v3.52.0 — fixes de sécurité M2M (AN-1/AN-2, banc 2026-09-10)
- HUB_base v3.52.0 : deux tickets 🔴 de la campagne de banc du socle traités.
  **AN-1** — `/api/apps/me/credentials` retourne désormais l'app propriétaire
  du service account (par `client_id` du token), plus jamais une app
  arbitraire de la relation N-N (409 en cas d'ambiguïté réelle).
  **AN-2** — périmètre M2M minimal : parité atelier↔prod systématique sur
  les partages `IS_SHARED`, claim JWT `apps` filtré (actives + approuvées +
  même contexte), purge one-shot des liens croisés existants (13 retirés sur
  l'instance). Impact parc : les SA d'ateliers n'ont plus d'accès M2M aux
  apps prod (et inversement) ; le discovery prod↔prod est préservé.
- Voir le CHANGELOG HUB_base v3.52.0 pour le détail technique.
## [0.55.2] - 11 septembre 2026
### ⚡ Pointeur HUB_base v3.51.0 — page admin « Droits de l'application métier » (phase 1)
- HUB_base v3.51.0 : nouvel onglet Admin > « Droits de l'application métier » — lecture des
  périmètres de l'application métier (habilitations mo + agences/groupes) et suppression
  d'un droit, exécutée via l'app exemple-app (proxy Hub→app authentifié par
  token de service TTL 90 s, audit des deux côtés).
- Voir le CHANGELOG HUB_base v3.51.0 pour le détail technique.
## [0.55.1] - 10 septembre 2026
### ⚡ Pointeur HUBsocle 2.23.2 — fixes de la campagne de banc
- **HUBsocle 2.23.2** (tag `v2.23.2`) : propagation `IS_SHARED` au register
  caché, fix deadlock flock M2M, liste backups triée/cohérente,
  `discovered_count` live, erreurs restore surfacées, conftest hermétique —
  191 tests. Campagne de banc : 24✅/0❌/4⚠️ (2 tickets 🔴 filés HUB_base).
- **exemple-app-11 1.4.2** en prod sur ce socle (pilote à jour).
## [0.55.0] - 10 septembre 2026
### ⚡ HUBsocle 2.23.0 — INITIALISE v2 (générateur d'apps fines)
- **HUBsocle 2.23.0** (tag `v2.23.0`) : `INITIALISE.py` génère une app fine
  nouvelle en une commande (pattern canari/pilote embarqué : ordre d'init
  settings, commits explicites, herméticité tests, frontend socle via
  `file:`/`additional_contexts`). `docs/REFERENCE-APP-FINE.md` = doc vivante
  du pattern. 188 tests.
- Pilote phase 2b déployé : exemple-app-11 1.4.1 (frontend socle + ticket
  get_db, socle 2.22.5).
## [0.54.4] - 11 septembre 2026
### ⚡ hub.sh selftest — validation réelle du cycle stop→start
- **Nouvelle sous-commande `./hub.sh selftest`** : état initial → stop (assertion :
  services cœur api/db/frontend arrêtés) → start (assertion : hub-api healthy) →
  verdict avec version déployée. En cas d'échec du start : récupération
  automatique (up -d --force-recreate + retry health), sinon logs d'erreur
  hub-api et verdict ÉCHEC explicite. Indisponibilité ~1 min, volumes
  préservés (jamais -v).
- Assertion stop ciblée sur les **services cœur** : le VPN (wireguard-server)
  est volontairement hors cycle (cycle de vie géré par hubctl vpn + boot hook)
  et reste up pendant un down.
- Testé en réel sur le hub de prod local : cycle complet stop→start validé,
  version 3.50.10 confirmée au health final.
## [0.54.3] - 11 septembre 2026
### ⚡ hub.sh — CLI d'exploitation du HUB depuis la racine POULIDOR
- **Nouveau `./hub.sh`** : sous-commandes `update` / `start` / `stop` / `restart` /
  `rebuild` / `logs` / `status` (+ `--dev`, `--dry-run`, `--help`) — plus besoin
  d'aller dans HUB_base pour piloter le hub.
- `stop` = compose down **jamais -v** (règle d'or : volumes préservés) ;
  `rebuild` = make build + up sans git pull ; `status` = conteneurs + health + version.
- **`update-hub.sh` devient un alias** rétrocompatible de `hub.sh update`.
- Fix au passage : le refactor initial exécutait compose depuis la racine du
  méta-repo (echec « no such file ») — le cd dans HUB_base est désormais global.
- Testé en réel : dry-runs (5 commandes), start, restart, rebuild, logs, status
  → HUB opérationnel v3.50.10 à chaque étape.
## [0.54.2] - 11 septembre 2026
### ⚡ update-hub.sh — mise à jour + déploiement du HUB en une commande
- **Nouveau script `./update-hub.sh`** (racine POULIDOR) : enchaîne `git pull --ff-only`
  + `git submodule update --init --recursive` + `make build` + déploiement du HUB
  (prod par défaut, `--dev` pour le stack DEV détaché ; `--dry-run` pour prévisualiser).
- Health check final `/api/health` avec comparaison version déployée ↔ VERSION du repo
  (prod : bloquant si KO) — cible le cycle exécuté manuellement après chaque release.
- Testé en réel : dry-run (prod/dev), config compose DEV validée (`config -q`),
  exécution complète prod → HUB opérationnel 3.50.10.
## [0.54.1] - 9 septembre 2026
### ⚡ Pointeur HUBsocle 2.22.1 — services_overrides storage câblé
- **HUBsocle 2.22.1** (tag `v2.22.1` publié) : `create_app(services_overrides=
  {"storage": impl})` fonctionnel (setattr module + registre) ;
  `routes/backup.py` résout `storage_manager` à l'appel via proxy lazy —
  8 sites d'usage inchangés. 175 tests. Pré-requis du pilote phase 2.
- **Pilote phase 2 déployé** : exemple-app-11 1.3.0 en prod sur le socle
  (`APP_SOCLE_VERSION=2.22.1`) — première app « à jour » de `hubctl socle status`.
## [0.54.0] - 9 septembre 2026
### ⚡ Sous-module HUBsocle + hubctl 0.8.0 — socle applicatif versionné (phase 1)
- **HUBsocle 2.22.0** (nouveau sous-module) : socle applicatif versionné du parc —
  factory `create_app()` (paquet pip `hub-socle`), paquet npm `@poulidor/hub-socle`,
  images de base `poulidor/socle-api` / `poulidor/socle-web`, pipeline offline-first
  (`hubctl socle build/status`). 171 tests verts, boot offline prouvé en conteneur.
  Spec : `docs/superpowers/specs/2026-09-09-socle-versionne-design.md`.
- **hubctl 0.8.0** (pointeur `hubctl_src` → `08189d4`) : commandes `socle build
  [--force]` (construction locale des images de base, cache par tag) et `socle
  status` (drift flotte `APP_SOCLE_VERSION` par app).
- Les apps existantes ne changent pas (forks template) ; les nouvelles apps
  naîtront « fines » via INITIALISE v2 (phase 3, à venir).
## [0.53.22] - 8 septembre 2026
### ⚡ Pointeur HUB_base 3.50.3 — suite de tests verte (1015/1015)
- **HUB_base 3.50.3** : les 11 échecs résiduels de la suite Hub sont corrigés —
  `croniter` installé dans l'env locale de dev (déjà dans `requirements.txt`,
  8 tests), chemins container `/code/*` rendus monkeypatchables dans
  `snapshot_engine` (constante `SNAPSHOT_STORAGE_DIR`, comportement inchangé),
  `test_oidc_launch` aligné sur la feature de purge de session Vikunja
  (`ff8d2a4`), `test_hub_host` déterministe hors container.
- **Validation** : suite complète Hub **1015 passed, 0 failed** (avant :
  1004 passed, 11 failed). Aucun changement de comportement runtime → pas de
  rebuild hub-api requis (la prochaine release déployée synchronisera).
## [0.53.21] - 8 septembre 2026
### ⚡ Pointeur HUB_base 3.50.2 — allocation de subnets : réseaux Docker épinglés manuellement exclus
- **HUB_base 3.50.2** : `POST /api/apps/allocate-ports` pouvait attribuer un
  sous-réseau déjà occupé par un réseau Docker créé hors Hub (épinglage
  manuel, stack tiers) — constaté sur exemple-app-25 : allocation de
  `198.51.100.41/24` alors que `exemple-app-8-network` l'occupe → `docker compose up`
  en échec « Pool overlaps with other one on this address space ». Les ports
  étaient déjà filtrés par scan Docker du réel ; ce n'était pas le cas des
  sous-réseaux (seule la table `port_allocations` était consultée).
- **Fix** : `DockerScanner.get_used_network_subnets()` (scan IPAM best-effort,
  symétrique de `get_used_host_ports`) + `docker_occupied_subnets()`
  (flag `subnet_scan_docker_enabled`, host local, thread) fusionné dans
  `allocate_ports_for_app` (allocation neuve **et** backfill paresseux).
  6 tests TDD, suite port_allocation 26/26.
- **Validation** : rebuild `hub-api` en prod locale — allocation exemple-app-25
  renvoie désormais `198.51.100.43/24` en sautant 10.50.5/.6/.7 épinglés
  manuellement ; allocations orphelines exemple-app-25 purgées du registre.
- **Nettoyage parc** : instance doublon `hubv2-exemple-app-25` (dépôt POULIDOR-lab)
  supprimée (containers + volumes + réseau 198.51.100.44/24) ; reliques de volumes
  `lab-exemple-app-25-*` supprimées ; exemple-app-25 ré-épinglée sur `198.51.100.42/24`
  (premier slot libre du pool au moment du fix).
## [0.53.20] - 7 septembre 2026
### 📣 Pour les utilisateurs
- **Corrigé** : le numéro de version affiché en haut à gauche du Hub (à côté du logo) est de nouveau fiable — il reste correct même après une mise à jour du Hub, sans avoir à recharger plusieurs fois la page.
### ⚡ Pointeur HUB_base 3.50.1 — badge de version navbar fiable (/api/health)
- **HUB_base 3.50.1** : le badge de version de la navbar fetchait `/health`,
  non proxifié par nginx (fallback SPA → `index.html` en 200 `text/html`) →
  `resp.json()` en SyntaxError, catch silencieux → badge figé sur le fallback
  statique baked au build, périmé après bump `VERSION` + restart API sans
  rebuild image frontend. Fix : `fetch('/api/health')` (même handler,
  proxifié nginx, convention `/api/*`) dans `init.js` (badge) et
  `admin-snapshots.js` (polling post-restore qui déclarait le Hub
  « opérationnel » même API down — nginx répondait 200 sur du HTML).
- **Validation** : en prod locale — `/api/health` 200 JSON `3.50.1`, badge
  statique servi `v3.50.1`, JS corrigé servi, conteneurs healthy.
## [0.53.19] - 7 septembre 2026
### ⚡ Pointeur HUBapp_TEMPLATE_base 2.21.1 — self-healing M2M compatible Hub legacy
- **hub_client (template 2.21.1)** : `_recover_credentials` gère les Hubs
  legacy sans rotation M2M au register (ex. hub-legacy pré-H9) — register 200 sans
  `client_secret` → fallback `POST /api/apps/me/regenerate-secret`
  (`X-Slug`/`X-Client-ID`, whitelist réseau Docker). Corrige la déconnexion
  Hub des apps à jour du template après perte de credentials sur un Hub
  legacy (log « Hub sans correctif T1 ? »).
- **Validation** : TDD (2 tests, suite template 157 passed) + E2E poulidor-lab
  contre le hub legacy du banc de test (recovery OK, token M2M réel) — voir
  `build/vm-lab/poulidor-lab/journal.md` session 3.
- **APPS/exemple-app-27 v0.4.0** (dépôt séparé, hors pointeurs) : hub_client
  synchronisé + release incluant rôles manager / édition conditionnelle.
## [0.53.18] - 7 septembre 2026
### 📣 Pour les utilisateurs
- **Corrigé** : après une mise à jour (`git pull`), la nouvelle version du Hub
  ne s'appliquait pas forcément — numéro de version absent du bandeau du Hub
  et nouveautés invisibles. L'installation (`sudo ./install.sh`) met désormais
  tout le monde d'accord : composants internes resynchronisés et Hub relancé
  avec la bonne version.
- **Amélioré** : la procédure de mise à jour est documentée pas à pas dans le
  README (les composants du parc sont des « sous-modules » : un simple
  `git pull` ne suffit plus).
### 🐛 Mise à jour du parc : synchro submodules + reconvergence install.sh
- **install.sh — synchro submodules (Phase 3a-prec)** : `git submodule
  update --init --recursive` avant toute initialisation — un simple
  `git pull` du méta-repo ne déplace pas le pointeur des submodules
  (HUB_base resté sur un vieux commit : badge de version absent de la
  navbar, commits « manquants »).
- **install.sh — reconvergence si hub déjà opérationnel (Phase 3b)** :
  au lieu de skipper entièrement, `make -C HUB_base build` + `up-prod`
  (cache Docker) — en prod les fichiers statiques du frontend sont cuits
  dans l'image (`COPY public/`), un restart sans rebuild sert l'ancienne
  version même avec le code à jour.
- **README.md** : nouvelle section « Mise à jour du parc » — procédure
  correcte (`git pull --recurse-submodules` → `git submodule update
  --init --recursive` → `./hubctl update`) et explication du piège
  pull/submodules + image frontend.
## [0.53.17] - 7 septembre 2026
### ✨ Pointeurs HUB_base → 3.50.0 + HUBapp_TEMPLATE_base → 2.21.0 — fin des fermetures d'onglets
- **HUB_base 3.50.0** (fc92c59..68be54c) : période de grâce 60 s sur la
  rotation des refresh tokens (migration 059 `replaced_by_token`) — un
  double refresh (course d'onglets, SSE `user_permissions_changed`) ne
  produit plus de 401 « Refresh token invalide ou expiré » ; access token
  porté à 8 h (LAN, aligné cookie OIDC). 6 tests dédiés + validation terrain
  (double refresh réel 200/200, post-grâce 401).
- **HUBapp_TEMPLATE_base 2.21.0** (7a1e2b4..dd123cf) : `refreshAccessToken`
  sous verrou Web Locks inter-onglets + adoption du token de l'onglet rival,
  synchronisation d'état via événement `storage`, re-lecture localStorage
  avant logout (désormais dernier recours).
## [0.53.16] - 7 septembre 2026
### ✨ Pointeur HUB_base 3.49.1 → 3.49.2 — modale droits : layout compact une ligne
- **HUB_base 3.49.2** (18bfd16..fc92c59) : lignes de la modale des droits en
  layout compact (variante B validée en companion visuel) — checkbox + nom
  (ellipsis, mini-badges profil/override en icônes) + reset + rôle + « Atelier »
  sur une seule ligne alignée, même avec profil + override.
## [0.53.15] - 7 septembre 2026
### 🐛 Pointeur HUB_base 3.49.0 → 3.49.1 — modale droits : ligne app/rôle/Atelier
- **HUB_base 3.49.1** (c47f9b7..18bfd16) : la colonne « Atelier » (3.48.3)
  faisait déborder `.app-role-row` dans la modale des droits — nom, rôle,
  Atelier, indice profil et badge « Modifié » se compressaient. Fix : flex-wrap
  structuré (2e ligne dédiée aux badges profil/override), nom shrinkable,
  rôle/Atelier fixes. Handlers insensibles à la nouvelle hiérarchie DOM.
## [0.53.14] - 7 septembre 2026
### ✨ Pointeur HUB_base 3.48.3 → 3.49.0 — onglets admin à 2 niveaux
- **HUB_base 3.49.0** (152e47b..c47f9b7) : la page Administration est
  réorganisée en 2 niveaux — 4 onglets principaux (Applications,
  Sauvegardes, VPN, Configuration) + 5 sous-onglets en pilules derrière
  « Configuration » (Groupes, Service Accounts, Clients OIDC, Apps GitHub,
  Réseau). Dernier sous-onglet utilisé mémorisé (localStorage
  `hub.admin.subtab`), badges et lazy-load intacts, aucune modification des
  modules métier. Design et plan dans
  `docs/superpowers/specs/2026-09-07-admin-tabs-regroupement-design.md`
  et `docs/superpowers/plans/2026-09-07-admin-tabs-regroupement.md`.
## [0.53.13] - 7 septembre 2026
### ✨ Pointeur HUB_base 3.48.2 → 3.48.3 — accès atelier par utilisateur
- **HUB_base 3.48.3** (c45149a..152e47b) : un admin peut activer, par
  utilisateur et par app de base, la visibilité de l'atelier `{slug}-ws`
  (table `user_workshop_access`, socle 3.48.0) — indépendamment du rôle sur
  la prod. Dynamique : l'atelier apparaît dès sa création (SSE), l'activation
  persiste après suppression. Tokens utilisateurs (7 sites) portent
  `{slug}-ws: "user"` ; gardes `/launch` et `/sso` étendus ; API admin
  `workshop_access` en full-sync ; checkbox « Atelier » dans la modale des
  droits. Opérations atelier toujours admin. 17 tests dédiés, suite
  intégrale 1000 passed.
## [0.53.12] - 7 septembre 2026
### 🔧 Pointeur HUB_base 3.48.1 → 3.48.2 — « Mon rôle » idempotent sous concurrence
- **HUB_base 3.48.2** (f340b5e..c45149a) : `update_my_role`
  (`PUT /api/apps/me/role/{slug}`) ne renvoie plus 500 sous concurrence —
  double-émission du sélecteur « Mon rôle » : le second PUT percute
  l'unicité `(user_id, app_id)` posée par le premier. Fix idempotent
  (rollback → reprise de la ligne concurrente → 200), course réelle couverte
  par test (2 connexions, INSERT pendant la fenêtre).
## [0.53.11] - 7 septembre 2026
### 🐛 Pointeur HUB_base 3.48.1 — fix envoi de messages avec `expires_at` timezone-aware
- **HUB_base 3.48.1** (89a7a7a..f340b5e) : `POST /api/messages/send` (admin) et
  `/api/messages/m2m/send` (apps) répondaient 500 (`asyncpg DataError: can't
  subtract offset-naive and offset-aware datetimes`) dès que `expires_at` ou
  `scheduled_at` était envoyé en ISO 8601 avec `Z`/offset — Pydantic v2 produit
  un datetime aware que asyncpg refuse pour les colonnes `TIMESTAMP WITHOUT
  TIME ZONE`. Tout broadcast/ciblage admin avec expiration était impossible.
- Fix à la source dans `schemas.py` : helper `to_naive_utc()` (vrai décalage
  `astimezone(UTC)`, pas un strip) + `field_validator` sur `MessageCreate`
  (`expires_at`, `scheduled_at`) et `MessageM2MCreate` (`expires_at`).
  Régression : `test_message_schemas_tz.py` 4 failed avant fix → 7 passed ;
  non-régression 62 tests messages/M2M. **Rebuild `hub-api` requis** (code
  copié dans l'image, non monté en volume).
## [0.53.10] - 6 septembre 2026
### 🔧 Pointeur HUBapp_TEMPLATE 2.20.7 → 2.20.8 — resync séquences robuste (validé terrain)
- **HUBapp_TEMPLATE 2.20.8** (0ce9319..7a1e2b4) : le resync des séquences
  abortait la transaction sur les tables sans colonne `id`
  (`schema_migrations`) → COMMIT d'une transaction abortée = rollback
  général des données restaurées. Structure corrigée : reset du rôle avant
  le resync, savepoint par table, pré-check colonne via
  `information_schema`. 155 tests passants.
- **exemple-app-25 1.12.4** (repo dédié) : même fix — backup b6d61ff0 restauré
  506/506 lignes (181 phone_users, 1 groupement, 2 voicemails, 313
  import_changes, 2 csv_imports), séquences resynchronisées. La migration
  de save exemple-app-25 fonctionne de bout en bout.
## [0.53.9] - 6 septembre 2026
### 🔧 Pointeurs HUBapp_TEMPLATE 2.20.7 (+ fix transaction abortée restore)
- **HUBapp_TEMPLATE 2.20.7** (4bd31fa..0ce9319) : pré-check
  `pg_get_serial_sequence` avant `setval` + reset
  `session_replication_role` tolérant — le restore des apps ne rollback
  plus générallement après l'import des données. Porté sur
  exemple-app-25 1.12.3 (parité).
## [0.53.8] - 6 septembre 2026
### ⚡ Skill migrate-app-template enrichi (retour d'expérience 8 migrations réelles)
- **Règle d'or documentée** : fusion « template d'abord, métier réinjecté » pour
  `main.py`/`config.py`/`schemas.py`/`conftest.py`/`config.js`/`vite.config.js`/compose
  (patcher l'original = worker outbox/cert_sync/items perdus silencieusement).
- **Table symptôme → cause → correction** (17 entrées réelles) : imports union manquants
  (`date`/`Union`/`timezone`/`JSON`…), doublons de modèles, helpers/constantes top-level
  ratés à l'extraction, mock `decode_token` écrasé en multi-clients, `require_any_role`
  avec liste, `@asynccontextmanager` orphelin, conflits de ports, `links: api:backend`
  perdu, validation `FRONTEND_HTTPS_PORT`, `.dockerignore` vs `CHANGELOG.md`.
- **Méthode de qualification A/B** (worktree + `docker cp` + `--force-recreate`) pour
  distinguer échec de test pré-existant vs régression de migration.
- **Compléments ciblés** : `cert_sync.py` ajouté aux copies C.2, `items.py`/`test_data.py`
  à C.4 (imports obligatoires du `main.py` template), dépendances ACTIONS/scripts du
  Makefile 2.20 en B.1, registre d'allocation ports/subnets en premier boot, checklist
  frontend en 6 points, bump final vérifié via `/api/health`.
# Changelog - POULIDOR (HUB stack)
> Historique des versions du méta-dépôt agrégeant le HUB et les applications du parc.
## [0.53.8] - 6 septembre 2026
### 🔧 Pointeur HUBapp_TEMPLATE 2.20.5 → 2.20.6 — restore : cycles FK + resync séquences
- **HUBapp_TEMPLATE 2.20.6** (ae57c00..4bd31fa) : suite du fix restore —
  `session_replication_role=replica` pendant l'import (cycles de FK non
  déferrables) + resynchronisation des séquences après import (ids
  explicites). 155 tests passants. Porté sur exemple-app-25 1.12.2.
## [0.53.7] - 6 septembre 2026
### 🔧 Pointeur HUB_base 3.47.5 → 3.48.0 — atelier : socle accès par utilisateur
- **HUB_base 3.48.0** (9c9f4ab..89a7a7a) : merge de `feat/atelier-user-access`
  (rebasée, 27 tests de l'état fusionné passants) — migration 058
  `user_workshop_access` (activation référencant l'app de base, survit aux
  cycles atelier), modèle + helpers de visibilité `-ws`, 9 tests. Spec :
  `docs/superpowers/specs/2026-09-06-atelier-user-access-design.md`.
  Lots suivants (endpoints + UI) à venir sur le même sillage.
## [0.53.6] - 6 septembre 2026
### 🔧 Pointeur HUB_base 3.47.4 → 3.47.5 — snapshots : exclusion auto-référence du dump
- **HUB_base 3.47.5** (e6fffd1..9c9f4ab) : `run_pg_dump` ajoute
  `--exclude-table=hub_snapshots` — la ligne du snapshot en cours (statut
  `running` au dump) n'embarque plus dans l'archive ; au restore, le
  kill-switch ne la requalifiait plus `failed`. Effet bord assumé :
  l'historique des snapshots ne transite plus par l'archive ; la ligne
  manuelle du runbook bare-metal survit au `pg_restore --clean`.
- **hub-legacy 3.9.1** (e8074a4..0562af8) : même fix porté au hub legacy.
## [0.53.5] - 6 septembre 2026
### 🔧 Pointeur HUB_base 3.47.3 → 3.47.4 — fix 413 imports backups + réconciliation snapshot legacy
- **HUB_base 3.47.4** (ccb208c..e6fffd1) :
  - **Fix 413 nginx** : `client_max_body_size 50M` sur les 3 server blocks
    (`nginx.conf` :80, `nginx-ssl.conf` :80/:443) — les imports de backups
    chiffrés > 1 Mo étaient rejetés par le reverse proxy (défaut nginx 1 Mio)
    avant d'atteindre l'API. Cohérent avec `nginx-philia-ng.conf`.
  - **Réconciliation snapshots legacy** : `_reconcile_forked_migrations()` dans
    `restore_snapshot.py` — purge de `schema_migrations` des migrations
    homonymes divergentes (fourche 027 : `add_port_allocations` vs
    normalisation de données legacy), détectées par l'absence de la table
    attendue ; no-op prouvé sur restore normal (3 tests SQLite). Requis pour
    la migration legacy → hub neuf.
  - Déployé et vérifié sur le hub de production locale (images rebâties).
## [0.53.4] - 6 septembre 2026
### 🔧 Pointeur hubctl_src 0.7.3 → 0.7.4 — atelier : allowlist env compose (parité hub-api 3.47.3)
- **hubctl 0.7.4** (dabf196..7572afe) : `_ws_compose_env` ne transmet plus
  l'env du shell hôte au `docker compose` atelier (allowlist PATH/HOME/
  locales + `DOCKER_*` + `.workshop.env`) ; les 4 fallbacks
  `dict(os.environ)` passent à `_compose_base_env()`. Même cause que le fix
  hub-api 3.47.3 : collision de nom `HUB_HTTPS_ENABLED` (deux sens opposés)
  → atelier en « Mode dégradé ». Actif immédiatement (CLI interprété via le
  symlink `./hubctl`). 492 tests hubctl passés.
## [0.53.3] - 6 septembre 2026
### 🔧 Pointeur HUB_base 3.47.2 → 3.47.3 — atelier : fuite d'env hub + fiches -ws fantômes
- **HUB_base 3.47.3** (fca45e5..ccb208c) : deux fixes du cycle atelier piloté
  depuis la vue Santé — (1) plus aucune variable d'environnement du conteneur
  hub-api ne fuite vers les apps (allowlist `env_base` dans `_run_cmd`) : la
  collision `HUB_HTTPS_ENABLED` (hub = « sert du HTTPS » ≠ app = « joindre
  l'API en HTTPS ») cassait l'enregistrement et l'auth des ateliers (« Mode
  dégradé », invisibles du hub) — couvre aussi `_op_recreate` vers les apps
  prod ; (2) la suppression d'atelier (remove/ship) supprime désormais la fiche
  `Application {slug}-ws` (fini les lignes fantômes qui ouvraient la mauvaise
  app après réattribution des ports). 10 nouveaux tests, 43/43 workshop.
## [0.53.2] - 5 septembre 2026
### 🔁 Pointeur HUB_base 3.47.1 → 3.47.2 — SLO poste partagé : revoke distant normalisé
- **HUB_base 3.47.2** (ed0449b..fca45e5) : `propagate_remote_revoke` résout
  l'identifiant du cookie (désormais un `oidc_sub` immuable) vers l'utilisateur et
  révoque par **username courant d'abord puis oidc_sub** (double appel best-effort
  dédupliqué). Pour un utilisateur renommé, la révocation des sessions distantes
  (traducteurs exemple-app-15) ne manque plus la session indexée sous le nouveau nom.
  Best-effort préservé : 404/500 loggés, jamais bloquants.
## [0.53.1] - 5 septembre 2026
### 🛡️ Pointeur HUB_base 3.47.0 → 3.47.1 — backup/restore des ancres identitaires
- **HUB_base 3.47.1** (9f29457..ed0449b) : `UserExport` porte désormais le quatuor
  identitaire (`uuid`, `oidc_sub`, `prenom`, `nom`). Un restore sur hub vide ne
  régénère plus d'identifiants : les liaisons exemple-app-16 (`user_uuid`) et les
  liaisons OIDC des renommés survivent à un disaster recovery, prénom/nom préservés.
  Backups legacy rétrocompatibles (fallback génération) ; branche update inchangée.
- Clôture du follow-up backup/restore du projet identité utilisateur + OIDC sub immuable.
## [0.53.0] - 5 septembre 2026
### 🔗 Pointeur HUB_base 3.46.0 → 3.47.0 — OIDC `sub` immuable (`oidc_sub`)
- **HUB_base 3.47.0** (9fcc77c..9f29457) : le `sub` OIDC devient un identifiant
  immuable (`users.oidc_sub`, backfill = username — les liaisons clients existantes
  restent valides, zéro bascule). Émission (`id_token`/`access_token`/`userinfo`)
  et résolutions (cookie session, authorize, back-channel logout, SLO poste partagé)
  basculées sur `oidc_sub` avec fallback username pour les sessions pré-déploiement.
  Email synthétique figé `{oidc_sub}@hub.internal`. **Le renommage d'un login est
  désormais invisible pour les clients OIDC (Vikunja…) — rattachement automatique,
  plus de réassociation manuelle.** Migration additive automatique, rollback trivial.
- Docs : `docs/superpowers/specs/2026-09-05-oidc-sub-immuable-design.md`,
  `docs/superpowers/plans/2026-09-05-oidc-sub-immuable.md`.
## [0.52.1] - 5 septembre 2026
### 📄 Handover — centralisation des synchronisations des apps
- Nouveau `docs/handover/2026-09-05-sync-centralisation.md` : transfert de connaissances
  de la session exemple-app-16_API_v3 (v1.12.0, incluse dans la 1.13.0 déployée) à
  destination du chantier d'orchestrateur central de synchronisation : topologie des
  flux (exemple-app-17 → exemple-app-19 / exemple-app-7 → exemple-app-16), invariants de
  sécurité (liaison matricule-only, fiabilité `match_confidence >= 100`, homonymes →
  refus, seuil de désactivation à 3 syncs), réconciliation assistée des matricules,
  purge admin avec dry-run, incident de format d'identifiant divergent (`000xxx` vs
  `S00xxx`) et détection d'un jeu de données de démo, état final prod vérifié, suivi
  planifié en place (rapport quotidien observation-only) et recommandations
  priorisées pour l'orchestrateur (P1 identifiant canonique / fiabilité / idempotence,
  P2 planification + outbox + observabilité, P3 détection démo, contract tests,
  sécurité M2M, cycle de vie des départs).
## [0.52.0] - 5 septembre 2026
### 🆔 Pointeur HUB_base 3.46.0 — identité utilisateur : UUID stable, nom éditable, renommage du login
- **HUB_base 3.46.0** (2b568d3..9fcc77c) : `users.uuid` (identifiant stable immuable,
  backfillé au démarrage) + `users.prenom`/`users.nom` éditables par les admins ;
  claims `uid`/`prenom`/`nom` dans les JWT applicatifs et OIDC (`sub` inchangé) ;
  endpoint `POST /api/users/{id}/rename` (409 unicité, révocation tokens applicatifs
  ET OAuth refresh tokens, audit, force_logout) ; UI admin (champs état civil +
  renommage d'identifiant avec suggestion `pnom`). Migration additive automatique —
  aucun action manuelle, rollback trivial.
- Apps du parc (hors submodules, releases indépendantes synchronisées sur la feature) :
  **exemple-app-16_API_v3 1.13.0** — matching contact par `user_uuid` (fallback legacy
  `sam_account_name` + backfill à la connexion), préférences immunes au renommage,
  nom hub priorisé à l'affichage ; **exemple-app-17_v3 0.3.0 → 0.3.1** — ré-import CSV :
  `nom_usuel`/`prenom` rafraîchis si fournis (propagation mariage depuis la paie).
- Specs + plan : `docs/superpowers/specs/2026-09-05-identite-utilisateur-rename-uuid-design.md`,
  `docs/superpowers/plans/2026-09-05-identite-utilisateur-rename-uuid.md`.
## [0.51.7] - 3 septembre 2026
### 🐛 Pointeur HUB_base 3.45.0 → 3.45.1 — dropdown rôle du dashboard + toggles checkboxes
- **HUB_base 3.45.1** : le délégué click global (`app.js`) ne dispatche plus les
  champs de formulaire (`SELECT`, `INPUT`, `TEXTAREA`, `OPTION`…) — un `<select>`
  natif émet un `click` à l'ouverture de sa liste, ce qui relançait
  `updateMyAppRole` + `loadApps()` sur le dashboard : le re-render remplaçait le
  `<select>` pendant que sa liste était ouverte (dropdown « refermé tout seul »,
  obligeant à maintenir le bouton enfoncé).
- Effet secondaire corrigé : le `preventDefault()` du délégué click bloquait le
  toggle natif des checkboxes `data-action` (sélection de messages, select-all
  docker, confirmations restore/import…) et déclenchait leurs actions sur un
  état périmé — toggle natif + `change` rétablis.
## [0.51.6] - 3 septembre 2026
### 🧪 Pointeur HUBapp_TEMPLATE_base 2.20.3 → 2.20.4 — tests « démarrage depuis zéro » `update_env.py`
- **Template 2.20.4** : suite portée à 10 cas — **8a** : `.env` inexistant → refus
  propre (exit 1, aucune création, aucun backup — règle « fusion, jamais
  régénération » verrouillée) ; **8b** : flow premier boot sanctionné
  (`cp .env.example .env` → `update-env` complète `FRONTEND_HTTPS_PORT` et
  `APP_SUBNET`, conserve les placeholders INITIALISE, zéro duplication).
## [0.51.5] - 3 septembre 2026
### ⚡ Doc POULIDOR resynchronisée + pointeur hubctl 0.7.3 (coffre retrouvé)
- **hubctl_src 0.7.2 → 0.7.3** : chemins runtime (`vault/`, `backups/`,
  `recovery/`) résolus depuis le paquet (`hubctl_src/hubctl_cli/`) avec repli
  legacy — la suppression du symlink racine `hubctl_cli` (0.51.0) rendait le
  coffre introuvable (traité comme neuf : prompt passphrase au lieu du
  déverrouillage par `parc.vault.key`, risque d'orphelinage au `vault backup`).
- **Doc guide-hub** : instantané de versions à jour (méta 0.51.4, Hub 3.45.0,
  template 2.20.0, hubctl 0.7.2), cible `make update-env` documentée
  (template 2.20.0), throttle anti-abus OIDC (HUB_base 3.45.0), slug atelier
  normalisé (hubctl 0.7.2), chemins `hubctl_src/hubctl_cli/…` après
  restructuration (coffre, backups, _trash, .venv), note « blue-green »
  résiduelle du guide visuel retirée (atelier = sandbox), `presentation.html`
  reliée depuis toutes les navs.
- **README** : création d'app documentée via seed/`create_app.sh` (l'entrée
  TUI « Apps → Ajouter » n'existe plus), tables Documentation et Skills
  complétées (`presentation.html`, guide-parc, guide-template, debug-agent,
  `migrate-app-template`, `hub-oidc-manager`).
## [0.51.4] - 3 septembre 2026
### 🧪 Pointeur HUBapp_TEMPLATE_base 2.20.2 → 2.20.3 — tests de non-duplication `update_env.py`
- **Template 2.20.3** : `scripts/test_update_env.py` — 8 cas autonomes (sans Docker
  ni pytest) verrouillant la fusion B.0 : clés existantes avec valeur intouchées,
  orphelines préservées, clé vide remplacée en place, clé absente ajoutée une seule
  fois (régression fix 2.20.2), détecteur réseau indisponible, idempotence
  (2ᵉ exécution = no-op), invariant « chaque clé exactement une fois ». 8/8 OK.
## [0.51.3] - 3 septembre 2026
### 🔧 Pointeur HUBapp_TEMPLATE_base 2.20.1 → 2.20.2 — fix `update_env.py`
- **Template 2.20.2** : `scripts/update_env.py` perdait silencieusement les clés
  dérivées (`FRONTEND_HTTPS_PORT`, `APP_SUBNET`) **absentes** (pas seulement vides)
  du `.env` — `re.sub` ne remplaçait aucune ligne mais le rapport annonçait
  « ✅ fusionné ». Correctif : `re.subn` + ajout en fin de fichier. Cas réel validé
  (exemple-app-7 : `APP_SUBNET` désormais écrit, valeurs critiques inchangées).
- **exemple-app-7 v1.15.0** (repo indépendant) : `make update-env` câblé (B.0),
  clé `FRONTEND_HTTPS_PORT` ajoutée au `.env.example` personnalisé, hygiène
  `.gitignore` `.env.pre-*` (backups = secrets).
## [0.51.2] - 2 septembre 2026
### 🔧 Pointeur HUBapp_TEMPLATE_base 2.20.0 → 2.20.1 — skill `app-dependencies` aligné sur l'atelier réel
- **Template 2.20.1** : skill `app-dependencies` resynchronisé sur le modèle atelier
  implémenté — retrait des références fictives (menu « APPS → Atelier » avec sélection
  `[→]`, groupe de deps emmené automatiquement, vérification dans `APP_Workshop/`,
  `resolve_group`, `hubctl_cli/dependencies.py::build_graph()`) ; la section devient
  « Dépendances et atelier » : l'atelier `-ws` tourne à côté de la prod (qui reste en
  place), les appels M2M résolvent vers les instances prod, pas de groupe à emmener.
  `report_sync` / `depends.yaml` / endpoints Hub (réels) inchangés.
- **Propagation aux copies d'apps** (repos indépendants, releases patch poussées) :
  exemple-app-27 0.3.1, exemple-app-13 0.12.1, exemple-app-1 0.9.1, exemple-app-19 1.10.1,
  exemple-app-15 0.10.1 (master) — cette dernière avec réparation du frontmatter YAML
  du skill (absent → skill non chargé). **Non propagé** : exemple-app-7 (atelier
  actif + working tree dirty — à resynchroniser après clôture de l'atelier) ;
  copie dans `hubctl_src/hubctl_cli/_trash/` ignorée (corbeille).
## [0.51.1] - 2 septembre 2026
### 🔧 Alignement doc/skills sur le modèle atelier implémenté (`hubctl atelier`)
La vague v0.51.0 avait introduit une régression documentaire : skills et README décrivaient
un modèle atelier **jamais implémenté** (copie physique `APP_Workshop/<slug>-ws`,
commandes `work`/`ship`/`deploy`, `--copy-db`, multi-slug, marqueur `.dev-mode`,
déploiement blue-green). Alignement de tous les documents sur le code réel
(`hubctl_src` v0.7.2, `actions.py` + `__main__.py`) et sur le contrat partagé avec le
Hub (`workshop_service`, `.workshop.env` 7 clés) :
- **Skill `app-workshop-mover`** : restauration de la version exacte — cycle
  `./hubctl atelier X` / `--maj [--ref R]` / `--prod` / suppression via menu, projet
  compose `-p X-ws`, override `APPS/X/.workshop.env`, working tree partagé (jamais de
  `git pull` manuel), Red Flags anti-`work`/`ship`/`--copy-db` rétablis.
- **Skill `create-hub-app`** : suppression du mode « copie vers `APP_Workshop/<slug>-ws` »
  et du marqueur fictif `.dev-mode` — une app se crée toujours dans `APPS/<slug>` ;
  l'atelier est un cycle séparé (`./hubctl atelier`). Étape D.2 rewordée (`make dev` =
  choix hot-reload, pas un marqueur).
- **Skill `vault-manager`** : entrée coffre `ws:<nom>` → `APPS/<nom>/.workshop.env`
  (aligné sur `_target_path` de `vault_manager.py`) ; note sur les entrées legacy
  `ws:` conservées mais plus restaurées par `export_recovery`.
- **`README.md`** : liste de commandes remplacée par les 12 sous-commandes réelles
  (`start stop update atelier init export restore pra-restore debug vpn vault seed`) ;
  suppression du blue-green fictif ; arborescence `hubctl_src/` (le symlink racine
  `hubctl` pointe vers `hubctl_src/hubctl`), retrait d'`APP_Workshop/`.
- **`docs/guide-parc-poulidor.md`** : retrait du terme « blue-green » (sections 3.4/5.2
  et entrée de glossaire) — l'atelier est une sandbox de test, pas une bascule de trafic.
  Les `make db-shell` (cible Makefile du template) restent valides.
- **`APP_Workshop/`** : dossier vide (héritage du schéma legacy) supprimé du disque,
  règles `.gitignore` associées retirées.
## [0.51.0] - 2 septembre 2026
### ⚙️ Restructuration repo + resynchronisation doc & skills + fix MCP z.ai
- **Restructuration hubctl** : le wrapper `hubctl` de la racine devient un symlink
  `hubctl → hubctl_src/hubctl` (résolution de symlinks gérée côté wrapper), le symlink
  `hubctl_cli` est supprimé (références doc migrées vers `hubctl_src/hubctl_cli`).
  Pointeur sous-module `hubctl_src` : v0.7.1 → **v0.7.2** (wrapper symlink-safe, `.secrets`
  lu depuis `PARC_ROOT`, slug atelier strict `_`→`-` pour la résolution des rôles JWT,
  subnet IPAM None-safe).
- **`install.sh` épuré** : support restreint à Ubuntu/Debian-like via repo Docker
  (Mint remappé sur `noble`), retrait de l'init des submodules et de l'installation du
  firewall VPN — la gestion VPN est prise en charge par `hubctl vpn` (volume
  `hub_base_vpn-config`, toggle `vpn_enabled` en DB).
- **`opencode.json`** :
  - MCP hub lancé en direct (`python3 -m hub_mcp.server` dans `hub-mcp/`).
  - **Corrigé** MCP `zai-mcp-server` : clé invalide `env` → `environment` (clé
    attendue par le schéma `McpLocalConfig`), placeholder `"your_api_key"` →
    interpolation `{env:Z_AI_API_KEY}` (la clé ne transite jamais dans git).
    Nouveau script `scripts/set-zai-key.sh` : persistance idempotente de la clé dans
    `~/.bashrc` (bloc marqué), modes `--show`/`--mode ZAI|GLM`.
- **`.gitignore`** : les seeds ne sont plus ignorés — `seed-apps.yaml` (déploiement
  déclaratif de 4 apps) et `seed-export-2026-07-31.yaml` (export de parc) sont
  committés, URLs git SSH uniquement (aucun secret).
- **Guide HTML (`docs/guide-hub/`)** : vague de resynchronisation (0.23.4 → 0.51.0) —
  nouvelle page `presentation.html` (liée depuis la nav de toutes les pages), hubctl
  0.7.x documenté fidèlement (touches par mode PROD/DEV, sous-commandes, atelier via
  `APPS/<slug>/.workshop.env` + projet compose `-p X-ws`, coffre/PRA), footers de
  version resynchronisés.
- **Docs parc** : `guide-parc-poulidor.md` (instantané à jour, 24 routeurs Hub),
  `guide-developpement-template.md` (modes `INITIALISE`, `APP_SUBNET`,
  `POSTGRES_PORT`), `README.md` (arborescence `APP_Workshop/`, CLI hubctl re-listé),
  `docs/debug-agent.md` (Ollama, 3 nouveaux outils MCP), archivage de
  `DEV_MODE_MIGRATION.md`.
- **Skills & charte agent** : `AGENTS.md` + `agent/jellycode.md` allégés (référentiel
  visuel migré vers HUBCSS, sections obsolètes retirées) ; réécriture
  `app-workshop-mover` (modèle sandbox `APP_Workshop/<slug>-ws` + déploiement
  code-only par défaut, `--copy-db` destructif CLI-only) ; `create-hub-app` (Phase E
  conventions backend, Phase F renvois skills) ; `hub-oidc-manager` autoportant
  (diagramme IdP, vars OIDC, endpoints) ; `release-on-main` (question patchnote
  systématique) ; `vault-manager` (entrée coffre `ws:<nom>`).
- **Journal SDD** (`.superpowers/sdd/`) : trace les 3 projets récents (refonte UI admin
  v1.7.0, banc lab coexistence v1/v2 + changement de port HUB, plan correctifs
  gestion IP/port).
- **`.secrets.example`** : retrait du bloc documentaire `HUB_BASE_URL`/`HUB_ADMIN_*`
  (placeholders, plus d'actualité).
## [0.50.0] - 2 septembre 2026
### 🔐 Skill migrate-app-template : fusion automatique du `.env` (B.0) + pointeur HUBapp_TEMPLATE_base v2.19.0 → v2.20.0
- **Skill `migrate-app-template`** : nouvelle étape **B.0 — Migration du `.env`** (obligatoire, avant tout rebuild). Le `.env` d'une app existante contient des valeurs absentes du `.env.example` (`HUB_INSTANCE_ID`…) et il lui manque les nouvelles clés du template ; `make sync-env` ne fusionne rien. Règle : **fusion, jamais régénération** (`cp .env.example .env` casse les identifiants DB du volume existant).
  - Voie automatisée : `scripts/update_env.py` (copié depuis le template) / `make update-env` — sauvegarde horodatée, ajout des clés manquantes, valeurs existantes et orphelines préservées, vérification des variables requises du compose (`${VAR:?}`) avec exit 1 explicite, dérivées recalculées (`FRONTEND_HTTPS_PORT`, `APP_SUBNET` relu sur le réseau Docker existant). Fonctionne sans Hub ni make (serveurs de déploiement).
  - Voie manuelle conservée en repli + table des valeurs critiques à ne jamais changer (`POSTGRES_*`, ports, `APP_SLUG`, `APP_SUBNET`, `HUB_INSTANCE_ID`).
  - Incident réel documenté (déploiement client) : compose neuf tiré par git + `.env` ancien → `APP_SUBNET` manquant, puis `cp .env.example .env` hasardeux.
  - Description du skill enrichie (triggers : `.env` obsolète, base inaccessible après migration).
- **2.20.0** : `scripts/update_env.py` + cible `make update-env` dans le template, `.gitignore` `.env.pre-*` (sauvegardes de `.env` = secrets).
- Application du parc migrée avec ce processus : **exemple-app-27** (UI HUBCSS 0.2.0, fix tables 0.2.1, update-env 0.3.0 — dépôt `exemple-org/exemple-app-27`, indépendant du méta-repo).
---
## [0.49.0] - 1er septembre 2026
### 🛡️ Pointeur sous-module HUB_base v3.44.4 → v3.45.0
- **3.45.0** : throttle anti-abus sur `/api/oidc/token` — après le retrait du
  rate-limit IP (3.44.4), frein posé sur les **échecs** (400/401) par
  `client_id` : 30 échecs / 60 s → 429 + `Retry-After`. Les succès ne sont
  jamais comptés (SSO légitime incapable d'être pénalisé), garbage sans
  client_id plafonné par IP, isolation par client, log WARNING d'observabilité.
  Motivé par l'audit du risque résiduel post-3.44.4 (hammering bcrypt/DB sans
  plafond).
---
## [0.48.2] - 1er septembre 2026
### 🐛 Pointeur sous-module HUB_base v3.44.3 → v3.44.4
- **3.44.4** : retrait du rate-limit IP sur `/api/oidc/token` — en SSO hub-only,
  l'échange code→token est server-to-server (une seule IP source pour tous les
  utilisateurs d'une app) ; le plafond 10 req/min/IP provoquait des
  `429 Too Many Requests` sur les connexions Vikunja rapprochées. Protection
  conservée : client secret, codes one-shot, PKCE + rate-limit 5/min/IP sur la
  saisie de mot de passe. Tests OIDC mis à jour, cahier des charges aligné.
---
## [0.48.1] - 31 août 2026
### 🔧 Pointeur sous-module HUB_base v3.44.0 → v3.44.3
- **3.44.1** : badge de version navbar dynamique (servi par `/health` — source
  unique de vérité), `sync_version.py` durci (attributs tolérés)
- **3.44.2** : détection de l'IP LAN du serveur (`GET /api/config/network/detect-host-ip`,
  conteneur jetable en réseau host + iproute2) — bouton « Détecter » de l'onglet Réseau
- **3.44.3** : hygiène — `secrets/hub_instance_id` retiré du dépôt (artefact runtime,
  gitignoré)
---
## [0.48.0] - 31 août 2026
### 🌐 Pointeur sous-module HUB_base v3.44.0 — changement d'IP validé par l'admin
- **HUB_base 3.43.0** : correctifs de la gestion des ports (injection compose des
  pools, `Settings.hub_api_port`, `instance_id` exposée, Makefile override, hygiène)
- **HUB_base 3.44.0** : changement d'IP du Hub validé par l'admin — état réseau,
  `PUT/DELETE /api/config/network/hub-host` (persistance + mutation à chaud +
  override boot), plan de propagation (`GET/POST propagation-plan`, validation par
  liste de slugs), `POST /api/apps/{slug}/recreate` (`--force-recreate` + health),
  onglet admin « Réseau »
- **HUBapp_TEMPLATE_base 2.19.0** : sync-env propage ports + garde `HUB_INSTANCE_ID`
- **hubctl 0.7.1** : `OIDC_ISSUER` réécrit au changement de port, résumé ports réels
- Source : diagnostic banc de coexistence — docs/superpowers/specs/2026-08-31-hub-port-change-lab-rapport.md
---
## [0.47.0] - 31 août 2026
### 🔧 Correctifs gestion des ports du HUB (diagnostic banc)
- HUB_base 3.43.0 : injection compose des pools, Settings hub_api_port,
  instance_id exposée, hub-host renvoie les ports, Makefile override, hygiène
- HUBapp_TEMPLATE_base 2.19.0 : sync-env propage les ports + garde d'instance
  (exit 1 sur hub différent, fini la validation silencieuse du mauvais hub)
- hubctl 0.7.1 : OIDC_ISSUER réécrit au changement de port, résumé ports réels
- Source : docs/superpowers/specs/2026-08-31-hub-port-change-lab-rapport.md
  (18 écarts du banc POULIDOR-lab)
## [0.46.2] - 31 août 2026
### ⚡ Pointeur sous-module HUBapp_TEMPLATE_base v2.18.2
- Audit complet de la chaîne des ports du template (.env → compose → backend →
  frontend/nginx) : plus aucun port hôte en dur. Fixes inclus (détail : CHANGELOG
  HUBapp_TEMPLATE_base [2.18.2]) :
  - certs PKI écrits dans `/app/ssl` (SSL_DIR) — atteignaient `/ssl` hors volume,
    nginx ne voyait jamais le renouvellement en prod ;
  - `POSTGRES_PORT` réellement dynamique (PGPORT sur le conteneur postgres) ;
  - actions générées `START`/`UPDATE` passent par sync-env (plus d'échec au
    premier démarrage avec ports vides) ;
  - `depends.yaml` résolu dans `backend/` (visible en conteneur).
## [0.46.1] - 30 août 2026
### ⚡ Pointeur sous-module HUBapp_TEMPLATE_base v2.18.1
- Fix boot apps sur hub legacy : `HUB_API_PORT`/`HUB_FRONTEND_PORT` vides → fallback
  8000/80 (validator pydantic + défauts docker compose) au lieu d'un crash uvicorn.
  Détail : CHANGELOG HUBapp_TEMPLATE_base [2.18.1].
## [0.46.0] - 27 août 2026
### 🚀 Configurer le dépôt git d'une app depuis l'UI (HUB_base v3.39.0)
- Bouton « Configurer le dépôt git » dans la vue Santé (apps sans remote, avec ou sans
  atelier) : modale configurer-**et-tester** — enregistre l'URL en DB, configure `origin`
  du repo local, teste `ls-remote` immédiat avec verdict (✓ N branches / ✗ cause git).
  HTTPS uniquement (SSH refusé). Le form admin synchronise le remote best-effort.
- **PAT GitHub branché dans les fetch du cycle atelier** : mises à jour/déploiements
  d'atelier fonctionnent désormais sur les repos **privés** (token `github_token`
  existant, jamais affiché). Validé en live contre un repo privé GitHub du parc.
- Fix verdict : la cause git utile est conservée (préfixe technique retiré).
## [0.45.2] - 27 août 2026
### ⚡ HUB_base → 3.38.2 (page Audit : heatmap quasi instantanée, plage limitée au mois)
- **HUB_base → 3.38.2** (depuis 3.38.1) : heatmap d'activité de la page Audit réécrite en
  O(sessions + heures couvertes) et exécutée hors event loop (`anyio.to_thread`) — mesuré
  sur la prod (~3 700 sessions) : **13,3 s → 5 ms** à 90 j. La vue d'ensemble
  (KPIs/alertes/sessions live) ne bloque plus sur le graphique (chargement découplé +
  garde anti-réponse-périmée). Bouton 90j retiré du sélecteur de période (plage
  24h/7j/30j), endpoint API inchangé. +2 tests backend : équivalence stricte vs
  référence naïve (propriété) et garde-fou perf 90 j / 4 000 sessions < 1 s.
## [0.45.1] - 27 août 2026
### 📖 Guide du parc — carte du territoire pour développeurs & admins
- **Nouveau `docs/guide-parc-poulidor.md`** (~1080 lignes, 6 sections) : démarcation
  HUB_base / hubctl / template, **toutes les commandes** (12 sous-commandes hubctl,
  6 cibles Makefile Hub, 35 cibles template, options exactes vérifiées dans le code),
  inventaire des fonctionnalités (21 routeurs en 8 blocs, 12 blocs clé-en-main du
  template, 13 skills), 4 cas d'usage pas-à-pas (créer une app, déployer via atelier,
  sinistre — arbre vault/restore/pra-restore, secrets), cheat-sheet 28 commandes,
  matrice « quel doc pour quel besoin », pièges classiques. 6 schémas conceptuels ASCII
  (architecture Hub, SSO/JWT, parc vu par hubctl, coffre & kit PRA, cycle atelier,
  anatomie d'une app). Construit tâche par tâche avec revues : 12 faits transversaux
  échantillonnés en revue finale — 0 erreur ; 21/21 liens validés.
- **Nouveau `docs/visualDev_guide.html`** (guide visuel compagnon, navigateur) :
  5 diagrammes **Mermaid** validés par parsing réel (séquences SSO/JWT et M2M,
  flowcharts atelier+rollbacks, décision sinistre, couches de résilience), table des
  12 sous-commandes, TUI réel (raccourcis PROD/DEV, garde UI 3.38.0), pools prod vs
  atelier, services du Hub, footer renvois. Correctifs factuels : PostgreSQL 15 (pas
  16) pour les apps, table `outbox`, deps pip → `make build` (pas restart-api),
  SAVEPOINT par statement, ports Nginx internes.
- **README** : section « Documentation » (fusionnée avec l'existante) ; corrections
  `--validate` fantôme → `atelier --maj/--prod`, TUI « Apps → Ajouter » obsolète →
  `create_app.sh` + INITIALISE.
- Note guide : pilotage atelier UI (Hub 3.38.0+) — ne pas lancer hubctl et l'UI
  simultanément sur la même app.
- **Submodule `HUB_base` → v3.38.1** (atelier UI + fixes retour terrain ; le pointeur
  0.45.0 avait été omis dans 8c5825f).
## [0.45.0] - 27 août 2026
### 🚀 Atelier pilotable depuis l'UI HUB (HUB_base v3.38.0)
- Le cycle atelier complet (créer / mettre à jour / déployer en prod / supprimer) est
  pilotable depuis la vue « Sante des Applications » (admin) : bloc d'état sur chaque carte
  (`main @ commit · version`), confirmations renforcées (ship / suppression), modal de
  progression avec polling 2 s. 6 endpoints admin `/api/apps/{slug}/workshop*` exécutés par
  `workshop_service` (pattern deploy : une opération à la fois, suivi en DB, purge 30 j).
- Dualité UI/CLI assumée : hubctl v0.6.1 reste l'outil de secours HUB-down ; `.workshop.env`
  (7 clés) = contrat partagé figé par contract tests. Garde-fous parité hubctl : ship
  `origin/main` uniquement, commit testé, atelier conservé si échec prod. Subnet atelier
  dédié (pool `10.210.x`, plages ports hubctl) → coexistence prod + atelier.
- Skill `app-workshop-mover` mis à jour (section Pilotage UI).
- Spec : `docs/superpowers/specs/2026-08-23-workshop-ui-sante-design.md` —
  plan : `docs/superpowers/plans/2026-08-23-workshop-ui-sante.md`.
## [0.44.0] - 25 août 2026
### 🤖 Persona Jellycode + template 2.18.0 (opencode)
- **HUBapp_TEMPLATE_base → 2.18.0** (depuis 2.17.0) : persona agent `jellycode`
  (`default_agent` + plugin `superpowers` pinné) ajouté au template — hérité par chaque
  app générée/migrée.
- **jellycode.md** : listes de skills complétées (5 parc + 1 app manquants), chemins
  corrigés (`styles/app.css`, `components/demo/FormDemo.jsx`), note d'auto-découverte ajoutée.
## [0.43.1] - 25 août 2026
### 📖 HUB_base → 3.37.1 (cahier des charges mis à jour)
- **HUB_base → 3.37.1** (depuis 3.37.0) : cahier des charges mis à jour à l'état de l'art
  v3.37.0 — nouveaux modules « Déploiement automatique des applications » (§7.7) et
  « Suivi d'usage et présence (uptime) » (§8.4), chiffres clés réactualisés (tests ≈726,
  tables ≈34, domaines 22).
## [0.43.0] - 24 août 2026
### 🔐 Fin de la saisie manuelle de la passphrase du coffre
- **hubctl_src → 0.7.0** (depuis 0.6.1) : la passphrase du coffre (`parc.vault.enc`) est désormais
  **générée automatiquement** (`secrets.token_urlsafe`) et conservée dans
  `hubctl_cli/vault/parc.vault.key` (chmod 0600, gitignoré) — plus aucune saisie à l'installation
  ni au démarrage : déverrouillage silencieux dans le TUI, le sous-menu Coffre et `hubctl vault …`.
- **Migration douce** : les coffres existants (passphrase saisie à la main) demandent la passphrase
  une dernière fois puis la mémorisent ; « 🔑 Changer la passphrase » resynchronise la clé.
- **Kit PRA** : `parc.vault.key` est répliqué avec le coffre sur l'emplacement secondaire (sans elle
  le kit serait indéchiffrable) ; `pra-restore` lit la clé du kit (repli saisie pour les kits anciens).
- **Sécurité (assumée)** : la clé vit en clair à côté du coffre — le coffre est une sauvegarde
  lecture-seule, pas une frontière (les `.env` sont déjà en clair sur disque). 479 tests (+19).
- **Docs** : skill agent `vault-manager` mis à jour (règle de cycle §1, API `unlock_stored` /
  `generate_passphrase`).
## [0.42.0] - 23 août 2026
### 🚀 Uptime utilisateur fiable + présence par application
- **HUB_base → 3.37.0** (depuis 3.35.0) : fiabilisation complète du suivi d'uptime — stabilisation
  sessions/segments (v3.35.1 : heartbeats perdus, fermetures SSE non committées, timestamps futurs,
  dédoublonnage, cleanup au boot), présence par application via le heartbeat SSE `?app=<slug>`
  (v3.36.0 : segments parallèles par couple (session, app), fermeture ciblée `disconnect`), traçage
  SSO OIDC (v3.37.0 : `ensure_session_presence` sur authorize/launch). E2E validé en prod.
- **HUBapp_TEMPLATE_base → 2.17.0** : l'URL SSE construite par les apps porte `&app=<slug>`
  (`VITE_APP_SLUG`) — rétrocompatible, déployable avant le HUB. **Rollout parc requis** pour
  activer la présence par app (14 stacks, phase 4 du plan — `docs/superpowers/plans/
  2026-08-23-uptime-utilisateur-fiable.md`, spec heatmap incluse).
- UI Audit : « Activité de la journée » refonte en heatmap app × tranches 3h (design validé),
  répartition une barre par app, KPI « Segments ».
## [0.41.0] - 23 août 2026
### 🚀 Atelier — test de mise à jour + déploiement prod (hubctl v0.6.1)
- L'atelier peut désormais **tester une montée de version** : `./hubctl atelier X --maj` récupère
  `origin/main` (ou `--ref <branche|tag>`) et la rebuild sur le clone de DB — migrations rejouées au
  boot, zéro risque prod. `./hubctl atelier X --prod` déploie le main validé (garde-fous : atelier
  sain, commit testé == origin/main) puis supprime l'atelier ; échec prod → rollback, atelier conservé.
- Subnet atelier dédié (pool `198.51.100.0/24` – `198.51.100.10/24`, overlap vérifié) : prod et atelier
  coexistent sur les apps du template actuel (subnet épinglé).
- Revue finale : sûreté dry-run (Ctrl-C ne déclenche plus de rollback réel), worktree fail-closed
  sans upstream, restore git sur échec SYNC, allocation subnet par élément.
- Skill `app-workshop-mover` mis à jour (cycle complet maj/ship, garde-fous, dry-run global,
  récupération post-interruption) + README hubctl.
- Spec : `docs/superpowers/specs/2026-08-23-workshop-update-ship-design.md` —
  plan : `docs/superpowers/plans/2026-08-23-workshop-update-ship.md`.
## [0.40.2] - 23 août 2026
### ⚡ MCP hub standalone robuste au contexte de lancement
- **Ajouté** : `mcp-hub.sh` (racine) — wrapper autonome du serveur MCP `hub` : chemins résolus depuis la position du script (insensible au cwd d'opencode), source `.secrets` avant lancement (`set -a`/`set +a`, même pattern que le wrapper `hubctl` → indépendant du shell appelant), avertissement stderr explicite dès le démarrage si `.secrets` est absent. Aucun secret committé (`.secrets` reste gitignoré).
- **Corrigé** : `opencode.json` — la commande MCP `hub` (`cd hub-mcp && python3 -m hub_mcp.server`, chemin relatif + creds hérités de `~/.bashrc`) listait bien les outils mais faisait échouer **chaque appel** quand opencode était lancé hors shell interactif bash (IDE, lanceur graphique, autre shell : `HUB_BASE_URL`/`HUB_ADMIN_USERNAME`/`HUB_ADMIN_PASSWORD` absents → `StandaloneHubClient` levait « variables d'environnement manquantes »). La commande devient `["bash", "mcp-hub.sh"]`.
- **Vérifié** : probe protocole MCP complet (initialize → tools/list → tools/call) lancé depuis un cwd étranger avec les 3 variables retirées de l'env → 65 outils exposés, `hub_health` et `hub_app_list` (login admin via `.secrets` sourcé par le wrapper) OK ; régression OK en conditions normales ; mode dégradé sans `.secrets` → avertissement stderr + erreur explicite à l'appel.
---
## [0.40.1] - 23 août 2026
### 🔺 Sous-modules
- **HUB_base v3.35.0** — refonte UI de la vue Préférences (visible par tous les utilisateurs) : composants de sélection à seuil automatique (chips ≤ 12 valeurs / sélecteur avec recherche insensible aux accents > 12), autosave avec indicateur d'état (debounce 600 ms, fin du bouton « Enregistrer mes choix »), sommaire sticky avec pastilles de progression, onglets admin-only (les non-admin voient le contenu directement). Fixes : toggle chips cassé par le `preventDefault` du délégateur `data-action`, SSE `tags_updated` bruyant à chaque autosave (refresh token silencieux — tags dans les claims JWT — + re-render limité aux actions `category_*`), création de catégorie CSV en 422 (`m2m_endpoint: null` refusé par le schéma depuis `211d622`). Aucun changement backend.
---
## [0.40.0] - 23 août 2026
### 🔺 Sous-modules
- **HUBapp_TEMPLATE_base v2.16.0** — garde de fraîcheur d'image pour `make test-docker` / `test-docker-cov` : script `ACTIONS/PYTHON/check_image_freshness.py` (stdlib, codes de sortie 0/1/2) + cible make interne `ensure-api-fresh` (auto-rebuild `sync-env` → `build api` → `up -d api` quand les sources sont plus récentes que l'image ; dry-run respecté ; mode dev ignoré sans jamais recréer le conteneur). Stamp `.api-image.stamp` corrigeant la boucle de rebuild infinie quand BuildKit réutilise le cache. Fix `backend/VERSION` parasite (mountpoint créé par le montage `./VERSION:/app/VERSION:ro` du compose dev, qui écrasait `/app/VERSION` au `COPY backend/` → crash FastAPI) : exclusion `.dockerignore` + `COPY VERSION` après `COPY backend/` + `.gitignore`.
---
## [0.39.5] - 23 août 2026
### 🔺 Sous-modules
- **HUB_base v3.34.3** — fix régression « opérations en masse » utilisateurs (data-args apostrophés, bouton Analyser CSV mort, handlers CSP-bloqués) ; complétion de la migration CSP `data-action` (156 handlers inline restants sur 25 fichiers, 176 attributs collés, retrait de l'escape-hatch `new Function`) avec support `data-arg1..9` dans le délégateur ; coercions `parseInt` sur 16 récepteurs d'ids (boutons Modifier muits) ; UX backups des apps lien only (badge + actions masquées, `is_unmanaged` exposé API) ; `js/window-close.js` CSP-safe pour les pages autonomes.
---
## [0.39.4] - 22 août 2026
### 🔺 Sous-modules
- **HUBapp_TEMPLATE_base v2.15.2** — conformité HUBCSS du template (audit complet) : badges `.role-*`/`.category-*` en tokens `*-soft` (fix illisibilité dark mode), suppression des overrides `[data-theme="dark"]` manuels, rgba/hex/radius/shadows/mono → tokens `--hub-*`, `alert()` éradiqué (MessageBanner + feedback inline), emojis UI → Lucide, styles inline M2MTests/FormDemo → classes.
---
## [0.39.3] - 22 août 2026
### 🔺 Sous-modules
- **HUB_base v3.34.2** — self-healing M2M : sélection du SA *propriétaire* au ré-enregistrement (corrige la rotation du secret d'un SA étranger pour les apps partagées) + recréation automatique du SA disparu (audit `m2m_sa_recreated`).
- **HUBapp_TEMPLATE_base v2.15.1** — client : `_recover_credentials` via register trusted (voie `regenerate-secret` morte post-H9), payload recover complet.
### 📦 Apps
- **exemple-app-7 v1.7.1** (repo dédié) — creds M2M persistés en volume + self-healing via register + fix slug d'accès frontend (ancien slug avec séparateur → slug officiel). Incident 401 du 20/08 clos : app sur l'identité officielle (9003/4206), données migrées.
- **exemple-app v2.15.4** (repo dédié) — alias réseau `backend` remplaçant le lien Docker legacy (crash-loop frontend à chaque recréation api).
---
## [0.39.2] - 21 août 2026
### 🔺 Sous-modules
- **HUB_base** → v3.34.1 : stabilité SSE — heartbeat serveur 30 s → 15 s (Firefox coupe une connexion SSE ~25-29 s après le dernier octet reçu ; les pings à 30 s arrivaient trop tard → déconnexions toutes les ~55 s en boucle). Frontend : polling de badges en repli uniquement pendant les coupures SSE, suppression de la double reconnexion post-coupure, et fix du TypeError au clic « Nouvelle préférence » (référence à `tagFormM2mEndpoint` disparue du modal). Test de régression sur la cadence du heartbeat ajouté.
---
## [0.39.1] - 20 août 2026
### 🔺 Sous-modules
- **HUBapp_TEMPLATE_base** → v2.15.0 : merge des deux branches en attente — `feat/sync-env-hub-host` (découverte auto de l'IP du Hub via `make sync-env`, cible dédiée `sync-hub-host`, bootstrap du `.env` au premier démarrage) et `feat/devtools-integration` (MSW, TanStack Router/Form, DevTools conditionnés à `import.meta.env.DEV`). Réalignement des fichiers dérivés de version (`package.json`, `APP_VERSION`), correction de variables CSS obsolètes (`--color-*` → alias actuels).
---
## [0.39.0] - 17 août 2026
### 🧪 Skill `vm-lab` — labos VM Debian 12 persistants (nouveau)
- **Ajouté** : `.opencode/skills/vm-lab/` — labos VM nommés et persistants pour reproduire des bugs en environnement propre, tester des branches sur VM vierge, et **simuler des serveurs clients réels** (diagnostic support) en injectant leurs données de restauration. 3 recettes documentées + 7 pièges capitalisés du test fresh-install.
- **Ajouté** : `scripts/lib/vm-lab.sh` — `create/start/ssh/push/inject/restore/list/destroy`, périmètre strict `build/vm-lab/` (l'archive de preuves `build/fresh-install/` est intouchable), image de base hardlinkée (0 Mo), port SSH persisté (`port.txt`), `journal.md` par labo, garde-fous (≤ 2 labos, ≥ 20 Go libres, destroy limité aux enfants directs).
- **Restauration** : kit PRA → `hubctl pra-restore --yes` ; archive `park-*.tar.gz` → `hubctl restore --passphrase-stdin` ; artefact non reconnu → injection + guidance. Passphrase toujours demandée à l'humain, pipée, jamais stockée.
- S'appuie sur `vm-debian12.sh` (FI_ROOT redirigé) — zéro duplication des primitives QEMU.
## [0.38.0] - 17 août 2026
### 🧪 Test fresh-install Debian 12 — validation, correctifs et harness
Première validation complète de l'installation de zéro sur Debian 12 pur (VM QEMU/KVM jetable) : **avant ces correctifs, `install.sh` échouait en Phase 1 sur Debian (exit 100)**. Cycle complet validé (installation → santé Hub → login admin → smoke hubctl → création d'app approuvée) et rejouable via le nouveau harness.
### 🔧 install.sh — installation sur Debian
- **Corrigé** : dépôt Docker ajouté via l'URL **Ubuntu** avec un codename Debian (`does not have a Release file`) → détection de distribution, `download.docker.com/linux/debian` sur Debian.
- **Corrigé** : fallback paquets système installait `docker-compose-v2` (paquet inexistant sur bookworm) → mort du script exit 100 **silencieux** → `docker-compose` sur Debian + message `err()` explicite en cas d'échec de paquet.
- **Corrigé** : non-idempotence de l'ajout du dépôt (`gpg --dearmor` refusait d'écraser un keyring existant → curl erreur 23 → bascule silencieuse docker.io) → `--dearmor --yes`.
### 🧰 Harness fresh-install (nouveau)
- **Ajouté** : `scripts/test-fresh-install.sh` — orchestrateur (VM Debian 12 jetable + 23 assertions A2→A8 : clone sous-modules, install, santé Hub, login admin, smoke hubctl, création d'app bout-en-bout) avec rapport pass/fail, `--keep`, `--branch`.
- **Ajouté** : `scripts/lib/vm-debian12.sh` — primitives VM (création QEMU/cloud-init, SSH agent-forwardé, push de branche par git bundle incluant les sous-modules, destruction).
### 🔺 Sous-modules
- **hubctl_src** → v0.5.2 : whitelist LAN réelle à l'init (fini le `192.0.2.0/24` magique → 403) ; URL API `http` exacte dans le résumé.
- **HUB_base** → v3.32.3 : `POST /api/auth/login` renvoie le vrai `must_change_password` ; GUIDE_INSTALLATION corrigé (`up -d` au lieu de `restart`, troubleshooting 403 whitelist, note HTTPS app).
- **HUBapp_TEMPLATE_base** → v2.14.0 : `INITIALISE.py --yes` (confirmation non-interactive du mode profil).
### 📖 Docs
- README : liste réelle des sous-commandes hubctl (les commandes `work`/`ship`/`deploy`/`logs`/`health`/`db-shell`/`status` n'existaient pas) ; prérequis SSH GitHub + note whitelist réseau au démarrage rapide.
## [0.37.1] - 16 août 2026
### 🔧 hubctl v0.5.1 — durcissements du kit PRA (revue finale)
- **hubctl_src** → v0.5.1 : pointeur de sous-module avancé sur `main`.
  - Badge `⚠ PRA` calculé par le poll worker (plus d'I/O montage dans le thread
    de rendu — un NFS mort ne gèle plus le dashboard).
  - `pra-restore` : preflight Docker (binaire + daemon) avant toute action ;
    `build_stack` s'arrête proprement sur échec `make build`/`make up-prod`.
  - Réplication : garde fraîcheur (mtime < 120 s) + vérif taille post-copie —
    un snapshot partiel ne peut plus être marqué synchronisé sur le kit.
  - Tests : 408 (12 nouveaux).
## [0.37.0] - 16 août 2026
### ⚡ hubctl v0.5.0 — kit PRA : emplacement secondaire automatique + pra-restore
- **hubctl_src** → v0.5.0 : pointeur de sous-module avancé sur `main`.
  - **Réplication PRA** : le coffre (`parc.vault.enc` + `.bak`) et le dernier snapshot
    du HUB sont répliqués automatiquement vers l'emplacement PRA à chaque sauvegarde
    du coffre — diff checksum, copie atomique, non-bloquant, clé `pra` dans le résumé
    `backup_all`.
  - **Emplacement générique** : clé USB, 2e disque ou montage réseau ; validation
    « ailleurs » en 2 niveaux (refus du disque serveur) ; marqueur `HUB-PRA-KIT.json`
    + `PRA-README.txt` embarqués dans le kit.
  - **Setup initial** : phase récurrente au 1er lancement de hubctl (configurer /
    plus tard / refus définitif), action **Coffre → 🔄 Emplacement PRA** (statut,
    changer, répliquer, retirer) et badge `⚠ PRA` sur le dashboard si l'emplacement
    est absent ou non synchronisé depuis 7+ jours.
  - **Assistant `pra-restore`** : `python -m hubctl_cli pra-restore` — localisation
    du kit, coffre restauré depuis le kit, build & start de la stack, injection du
    snapshot, attente du restore interne, sélection des apps à rebuilder/réinjecter.
    Idempotent/resumable ; arguments `kit` (positionnel, scan auto) et fanions
    `--snapshot`, `--apps all|none|a,b`, `--admin-user`, `--yes`, `--force`
    (garde-fou parc non vide), `--dry-run`. Documentation PRA dans `hubctl_cli/README.md`.
  - **Tests** : `test_pra_config` (24), `test_pra_replicate` (9), `test_pra_restore`
    (29), `test_setup_phase` (10), +2 hooks `vault_manager` — 396 au total.
## [0.36.0] - 16 août 2026
### 🔒 Cloisonnement réseau du VPN WireGuard (defense-in-depth)
- **Constat audit** : la restriction « HUB uniquement » des clients VPN ne reposait que
  sur le split tunnel côté client (`AllowedIPs = hub/32` dans les .conf générés par le
  HUB). Côté serveur, rien ne l'enforçait : `net.ipv4.ip_forward=1` et politique
  `FORWARD ACCEPT` avec `DOCKER-USER` vide — un client éditant son .conf (ex.
  `AllowedIPs = 198.51.100.30/16`) pouvait atteindre les réseaux Docker internes
  (`hub-db` :5432, bridges des apps) et tenter le LAN.
- **Ajouté** `scripts/hub-vpn-firewall.sh` : script firewall idempotent (règles marquées
  `-m comment`, purge + réinsertion ordonnée). Les clients `wg0` n'atteignent que le
  trafic **DNATé** par Docker (= HUB + apps via leurs ports publiés) ; tout le reste
  est droppé (LAN, réseaux internes, hôte/SSH). `INPUT` : seul `ESTABLISHED,RELATED`
  et ICMP echo (ping `198.51.100.50`, diagnostic) passent depuis `wg0`. IPv4 uniquement
  (`wg0` sans adressage IPv6).
- **Ajouté** `scripts/systemd/hub-vpn-firewall.service` (oneshot, `After=docker.service`,
  `RemainAfterExit=yes`) : réapplique les règles à chaque boot — la chaîne `DOCKER-USER`
  est recréée vide par Docker au démarrage. Inoffensif si le VPN est désactivé (aucun
  trafic ne matche `-i wg0`).
- **install.sh** (Phase 2f) : installe script + unit vers `/usr/local/sbin/` et
  `/etc/systemd/system/`, `systemctl enable --now`. Idempotent.
- **Tests** : script validé par harnais mock iptables (ordre des règles ACCEPT/DROP,
  idempotence sur 3 exécutions, création de la chaîne si absente).
## [0.35.12] - 16 août 2026
### ⚡ HUB_base v3.32.2 — tooltip « Répartition du temps par application » corrigé
- **HUB_base** → v3.32.2 : pointeur de sous-module avancé sur `main`.
  - **Fix audit** (`audit-charts.js`, `renderUserDayBreakdown`) : au survol/clic d'un segment
    de la barre empilée « Répartition du temps par application » (onglet Uptime utilisateurs),
    le tooltip affichait `— 20min (undefined%)` sans nom d'app. Cause : formatter basé sur
    `params.name` (vide — axe de catégorie masqué) et `params.percent` (propriété réservée
    aux séries pie). Correctif : nom via `params.seriesName`, pourcentage calculé sur le
    total du jour. Vérifié en production (tooltip « App — durée (x%) »).
## [0.35.11] - 16 août 2026
### ⚡ HUB_base v3.32.1 — fin du bruit 404 du health monitor dans le journal d'audit
- **HUB_base** → v3.32.1 : pointeur de sous-module avancé sur `main`.
  - **Fix supervision** (`routes/apps_health.py`) : le moniteur (`GET /api/apps/health`)
    ne sonde plus `/api/health/detailed` sur l'app système `hub` elle-même — le HUB
    n'expose pas cet endpoint, d'où un faux 404 auto-infligé (IP hub-api) journalisé
    dans l'audit à chaque affichage de la page de supervision. L'enrichissement local
    (version + uptime sans HTTP) reste inchangé, aucune perte dans l'UI.
## [0.35.10] - 16 août 2026
### ⚡ HUBapp_TEMPLATE_base v2.13.0 — épinglage du sous-réseau Docker des apps
- **HUBapp_TEMPLATE_base** → v2.13.0 : pointeur de sous-module avancé sur `main`.
  - **Réseau** : le réseau `app-network` du `docker-compose.yml` du template épingle son
    sous-réseau via IPAM (`APP_SUBNET`), alloué automatiquement par le Hub
    (`POST /api/apps/allocate-ports`, pool `APP_SUBNET_POOL`) à la première exécution de
    `make up`/`make build`. Complète la feature subnet de HUB_base v3.32.0.
  - **⚠ Migration** : les apps existantes syncées sur ce template doivent relancer
    `make sync-env` (allocation `APP_SUBNET` automatique et idempotente) avant
    `docker compose up`.
## [0.35.9] - 16 août 2026
### ⚡ HUB_base v3.32.0 — snapshots complets + allocation de sous-réseaux Docker
- **HUB_base** → v3.32.0 : pointeur de sous-module avancé sur `main`.
  - **Snapshots** : capture du code, de la config et de l'historique `.git` des apps
    (`APPS/`) dans `apps/apps_code.tar` ; restauration semi-automatique PRA bare-metal
    documentée dans `BACKUP.md` ; fix du scheduler cron qui ne déclenchait jamais les
    snapshots planifiés.
  - **Réseau** : allocation d'un sous-réseau Docker `/24` par application depuis le pool
    `APP_SUBNET_POOL` (défaut `198.51.100.40/16`) ; remplissage paresseux des allocations
    existantes ; champ `subnet` exposé dans `AllocatePortsResponse`,
    `GithubRepoPrepareResponse` et `PortsStatusResponse`.
- **Docs** : mise à jour des rapports Superpowers (`task-6-report.md`,
  `task-7-report.md`, `progress.md`) pour la livraison snapshot.
## [0.35.8] - 15 août 2026
### 🔒 Fin du spam du journal d'erreurs HUB — 401 SSE + fixes des 4 apps legacy
- **HUB_base** → v3.31.1 : merge de `feat/audit-usage-charts` sur `main` — embarque
  v3.28.5 (les 401 sur `/api/events/stream` ne sont plus enregistrés dans `error_logs`,
  ~14 000 entrées/jour observées le 2026-08-15 ; rejet côté client inchangé), v3.29.0
  (cert du proxy de l'application métier auto-généré), v3.30.0 (groupes d'applications), v3.31.0 (visualisations
  audit : uptime utilisateurs, heatmap parc, stats par application) et v3.31.1 (perf
  agrégats 90 j + filtre app sur `/usage/apps`). *(Pointeur sous-module avancé —
  réconciliation effectuée.)*
- **HUBapp_TEMPLATE_base** → v2.12.0 : re-synchro périodique (6 h) des certificats HTTPS
  depuis la PKI du HUB (`cert_sync.py`) — la rotation du cert du HUB se propage sans
  intervention manuelle. *(Pointeur sous-module avancé.)*
- **exemple-app-2** → v1.27.0 (dépôt indépendant, hors sous-modules) : vue groupée arborescente
  des contrats + correctifs recherche/filtres cumulatifs.
- **4 apps legacy corrigées** (SSE du Hub désormais authentifié via `?token=`, pattern
  template — notifications SSE fonctionnelles + fin de la boucle 401) :
  - **exemple-app-20** → v0.0.2
  - **exemple-app-16_API_v3** → v1.6.1
  - **exemple-app-17_v3** → v0.2.1 (package.json réaligné)
  - **exemple-app-19** → v1.0.6 (package.json réaligné ; **push GitHub bloqué** :
    droits d'écriture manquants sur `exemple-org/exemple-app-19` — commit prêt
    localement)
- **Purge** : 14 344 erreurs 401 SSE historiques supprimées de `error_logs`.
- **Skills** : `migrate-app-template` — nouvelle section **D.3.2** (SSE authentifié :
  détection, pattern correct, vérification post-migration) + item dédié dans la
  checklist **G.2**.
---
## [0.35.7] - 14 août 2026
### 🔒 Bug « onglet qui se referme » au lancement des apps — correctif + garde-fou migration
- **HUBapp_TEMPLATE_base** → v2.11.2 : `AuthContext.getInitialToken()` purge le refresh
  token localStorage quand un token de lancement arrive sans `refresh_token` associé —
  corrige la fermeture immédiate d'onglet au clic (refresh token consommé par la
  rotation du HUB → 401 → logout → `window.close()`), quasi systématique depuis les
  access tokens à 30 min.
- **exemple-app** (app) → v2.15.3 : même correctif **+ init URL-first synchrone** au mount
  (l'ancien état lisait uniquement le localStorage et pouvait `logout()` avant de
  traiter le token frais de l'URL). Déployé en production.
- **Skills** : `migrate-app-template` enrichi — section **D.3.1** documentant le bug
  legacy (mécanisme + 2 correctifs du template + vérification post-migration) et item
  dédié dans la checklist **G.2** : les apps legacy non migrées gardent le bug jusqu'à
  leur migration.
---
## [0.35.6] - 14 août 2026
### 🔒 Correctifs sécurité parc — audit du 10 mai 2026 (fin de chantier)
- **HUBapp_TEMPLATE_base** → v2.11.1 : durcissement des conteneurs (audit #21) — `no-new-privileges` + `cap_drop: ALL` sur les trois services compose (caps minimales pour postgres, zéro pour l'api, `NET_BIND_SERVICE` pour le frontend) ; frontend **100 % non-root** (`USER nginx`, pattern `HUB_base/frontend`). Non propagé aux apps existantes (effectif à la prochaine migration template).
- **exemple-app** (app, hors sous-modules) → v2.15.2 : SSE — fin du décodage JWT sans vérification de signature et du fallback anonyme par cookie (audit #12) ; token validé via `hub_auth.decode_token` (RS256), 401 sinon, + 5 tests de régression.
- **exemple-app-2** (app, hors sous-modules) → v1.26.1 : retrait de la publication du port Postgres 5432 sur l'hôte (recommandation audit « ne jamais publier la DB ») — accès réseau Docker interne uniquement.
---
## [0.35.5] - 14 août 2026
### ⚡ HUBapp_TEMPLATE_base v2.11.0 — Canevas de cahier des charges (100 % métier)
- **HUBapp_TEMPLATE_base** → v2.11.0 : ajout de `cahier-des-charges.html`, un canevas interactif autonome (HTML statique, `file://`, sans backend) pour décrire le besoin métier d'une nouvelle app en amont du code, à remplir en atelier (dev + métier).
- Canevas **100 % métier** (10 questions) : l'agent Jellycode dérive la couche technique (modèle de données, endpoints, écrans) depuis la spécification exportée. Exports Markdown + JSON round-trip + « Spécification agent » (manifest métier). Attribution POULIDOR, fiche d'identité (auteur/mainteneur), logigramme Mermaid, thème clair/sombre.
---
## [0.35.4] - 13 août 2026
### ⚡ HUB_base v3.28.4 — Retrait du « Guide de maintenance »
- **HUB_base** → v3.28.4 : suppression de la vue d'aide « Guide de maintenance » (bouton `?` de la navbar, modale `#guideModal` et logique `showGuideModal`). Vue jugée inutile.
---
## [0.35.3] - 12 août 2026
### 🔧 HUB_base v3.28.3 — SNI du proxy de l'application métier automatique
- **HUB_base** : `nginx-philia-ng.conf` utilise `host.docker.internal:4443` au lieu d'une IP hardcodée. Le HUB se déploie sur n'importe quel serveur sans modifier la config SNI du proxy.
- **HUB_base** : `docker-compose.yml` ajoute `extra_hosts: host.docker.internal:host-gateway` au service `hub-frontend`.
## [0.35.2] - 12 août 2026
### ⚡ Skills enrichis + submodules bumped + script check-import
- **HUB_base** → v3.28.2 : Docker GID configurable via `HOST_DOCKER_GID`, fix comment `is_workshop`.
- **hubctl_src** → v0.4.0 : shell marker portable (`_install_shell_marker`), auto-source `.secrets`, cleanup legacy `APP_Workshop/`.
- **Skills** : `app-workshop-mover`, `proxy-transparent` enrichis ; `create-hub-app`, `vault-manager` corrigés.
- **Manifest** : ajout de `hubctl_src` dans `manifest.json` pour la découverte complète du parc.
- **README** : suppression de la référence `APP_Workshop/` (obsolète depuis le nouveau schéma atelier).
- **`.secrets.example`** : mise à jour des variables d'exemple.
- **`scripts/check-import.sh`** : nouveau script utilitaire pour vérifier les imports.
- **`.superpowers/sdd/`** : rapports de tâches mis à jour.
## [0.35.1] - 11 août 2026
### ⚡ Fixes HUB_base + hubctl_src
- **HUB_base** → v3.28.1 : proxy nginx conditionnel — ne crash plus au boot
  si les certificats `certs/server/philia-ng/` sont absents (machine sans le proxy).
- **hubctl_src** → v0.3.2 : fix `_sync_db_password_if_needed()` — la commande
  `psql -d` utilisait `POSTGRES_USER` au lieu de `POSTGRES_DB`, empêchant la
  sync du mot de passe DB quand un volume existait.
## [0.35.0] - 11 août 2026
### ⚡ Nouveau skill proxy-transparent et correction release-on-main
- **Skills** : ajout du skill `proxy-transparent` — pattern générique de proxy transparent
  avec overlay JS, cache collectif L1/L2, piggyback du token utilisateur, et
  recherches backend dans le cache. Cas de référence : une application web tierce.
- **release-on-main** : correction du comportement par défaut — le CHANGELOG
  est désormais purement technique, le patchnote utilisateur n'est rédigé que
  sur demande explicite (plus de question automatique au push).
## [0.34.1] - 10 août 2026
### ⚡ Fix fresh clone : APPS/.gitkeep + hubctl_src PARC_ROOT
- **hubctl_src** → v0.3.1 : `_find_parc_root()` corrigé — ne requiert plus `APPS/`
  (seulement `manifest.json`). Sur un fresh clone sans apps, `APPS/` n'existe pas
  et la détection retombait sur `hubctl_src/`, empêchant `make -C HUB_base up-prod`.
- **POULIDOR** : ajout de `APPS/.gitkeep` tracké dans git (avec exception dans
  `.gitignore`) pour garantir que le dossier existe sur tout clone frais.
## [0.34.0] - 10 août 2026
### ⚡ Installation full-auto + .env enrichi OIDC/SLO/SA
- **HUB_base** → v3.28.0 : `install.sh` en mode `--auto` par défaut (zéro interaction),
  `.env` généré enrichi avec les variables OIDC, SLO, et Service Account interne.
  `.env.example` synchronisé avec les 5 variables manquantes.
- **hubctl_src** → v0.3.0 : `_generate_dotenv()` enrichi avec les mêmes variables
  OIDC/SLO/SA pour la cohérence entre `./install.sh` et `./hubctl init`.
## [0.33.0] - 10 août 2026
### ⚡ Mise à jour sous-modules + skill migrate-app-template
- **HUB_base** → v3.27.0 : routage SNI (domaine client scrubé) → proxy transparent de l'application métier (nginx-ssl.conf)
- **HUBapp_TEMPLATE_base** → v2.9.0 : affichage `APP_VERSION` dans le header de l'app
- **Skills** : ajout du skill `migrate-app-template` pour mettre à jour les apps vers la dernière version du template
## [0.32.0] - 3 août 2026
### ⚡ HUB_base v3.24.0 — Préférences utilisateur globales
- **HUB_base** : nouveau système de préférences utilisateur (tags globaux). Les admins
  définissent des catégories de préférences (ex: secteur, équipe), les utilisateurs
  sélectionnent leurs valeurs depuis leur dashboard, et les apps les consomment automatiquement
  via le claim JWT `tags`. API REST `/api/tags` (12 endpoints), migration 047, UI admin
  avec onglets (catégories, utilisateurs, mes préférences), widget dashboard, SSE temps réel.
- **Correctifs HUB_base** : proxy SSL redirect, grille VPN peers UI, healthcheck frontend.
---
## [0.31.0] - 2 août 2026
### 📣 Pour les développeurs
- **Amélioré** : Les skills parc sont allégés et consolidés — `agent-isolation-git` (333→135 lignes, + découvrable), `hub-oidc-manager` (462→387), `create-hub-app` (183→161).
- **Corrigé** : Incohérence cache nginx `jellycode.md` (expires 1d → immutable) résolue. Compteur MCP ~85→~65 corrigé. Skill `app-dependencies` désormais découvrable (front-matter ajouté). `hub-messages-integration` fusionné dans `hub-notifications`.
- **Mis à jour** : Submodule `HUBapp_TEMPLATE_base` → v2.8.0 (refactor massif des skills template : fusion, scission, allègement, nouvelle doc `docs/HUB_MCP.md`, nouveau skill `bulk-operations`).
### ⚡ Refactor du parc de skills — nettoyage et cohérence
- **Skills parc allégés** : `agent-isolation-git` 333→135 (condensé au noyau lock/registre, multi-agent occasionnel confirmé), `hub-oidc-manager` 462→387 (doc code coupée : vars OIDC, endpoints, tables DB, claims OIDC ; recettes terrain gardées), `create-hub-app` 183→161 (Phase E/F redondantes → pointeurs).
- **Corrections `jellycode.md`** : cache headers `expires 1d` → `public, max-age=31536000, immutable` (aligné sur `cache-busting-deployment`), compteur MCP ~85→~65, listing skills app à jour (+app-dependencies, -hub-messages-integration).
- **Corrections skills** : `app-dependencies` front-matter ajouté (était un zombie invisible sans découverte), `release-sync` pointe vers `release-on-main`.
- **Submodule `HUBapp_TEMPLATE_base`** → v2.8.0 : refactor complet des skills template (fusion hub-messages-integration→hub-notifications, scission badge-search→badge-search + bulk-operations, migration catalogue hub-mcp-usage→docs/HUB_MCP.md). Net -187 lignes.
## [0.30.0] - 2 août 2026
### ⚡ Skill agent-isolation-git : isolation multi-agent concurrents
- **Nouveau skill `agent-isolation-git`** : permet à plusieurs agents Jellycode de
  travailler en parallèle sur le même dépôt sans collision de commits ou de branches,
  via des worktrees isolés et un registre partagé.
- **Registre JSON** (`registry.json`) dans `.worktrees/_agents/` avec lock atomique
  (`mkdir`) pour éviter les collisions de branches et sérialiser les merges vers `main`.
- **Cycle de vie en 5 étapes** : enregistrement → création du worktree → travail →
  merge sérialisé (lock + `release-on-main`) → nettoyage.
- **Lock stale détecté** automatiquement après 60 secondes (crash d'un agent).
- **Périmètre git uniquement** (v1) — pas de Docker, DB, ou submodules.
- **AGENTS.md** : nouvelle section "Multi-agent — isolation git" qui documente
  l'obligation d'isolation avant toute modification de code.
## [0.29.0] - 2 août 2026
### ⚡ Guide développement + clarification agent + màj dépendances
- **`docs/guide-developpement-template.md`** : nouveau guide de référence (1021 lignes)
  pour créer, développer et maintenir une application HUB basée sur le template.
- **Agent Jellycode** : clarification du workflow de vérification — `verify-feature` pour
  les apps (Makefile app) vs rebuild manuel + curl pour le HUB core (`HUB_base/`).
- **Cleanup** : `APPS/README.md` et `APP_Workshop/README.md` supprimés (obsolètes
  après la migration des ateliers vers `APPS/` via `.workshop.env`).
- **HUB_base** `24d56a5` → `549f7b5` (v3.23.0) — 11 commits :
  - Guide de maintenance en modale Bootstrap
  - Apps santé : badge Système, masquage actions sur HUB
  - `/api/health` expose version + uptime
  - Audit : IP réelle derrière proxy (X-Forwarded-For)
  - App système `git_repo_url` persistant/modifiable
  - VPN : migration subprocess.run → API Docker, parsing handshake robuste, seuil 180s
- **hub-mcp** `8ffec6e` → `2bc3696` (v0.4.0) — client standalone enrichi (discover,
  JWKS, M2M), bootstrap tokens désactivés proprement, résolution slug→id
- **hubctl_src** `e67e72b` → `99b5e38` (v0.2.0) — migration ateliers `APP_Workshop/`
  → `APPS/` via `.workshop.env`, `PARC_ROOT` robuste face aux symlinks
## [0.28.2] - 2 août 2026
### ⚡ Mise à jour de dépendance — HUB_base v3.21.0
- **HUB_base** : `9ec9148` (v3.20.1) → `49f5549` (v3.21.0)
  - VPN WireGuard mode serveur : gestion peers, .conf, QR code, split tunnel
  - AllowedIPs dynamiques (accès apps via VPN, aucune IP en dur)
  - Fix : changement de port via l'UI réellement appliqué (redémarrage conteneur)
  - Fix : retrait du DNS imposé au client
## [0.28.1] - 2 août 2026
### ⚡ Correction des pointeurs de sous-modules
- **HUB_base** : `1393353` (orphelin) → `9ec9148` (origin/main, v3.20.1)
- **HUBapp_TEMPLATE_base** : `84f6878` (feature branch) → `98900db` (origin/main, v2.7.0)
- **hubctl_src** : `205a927` (orphelin) → `e67e72b` (origin/main, v0.1.0)
- Les trois sous-modules pointaient vers des commits jamais poussés sur leurs dépôts respectifs.
## [0.28.0] - 1 août 2026
### ⚡ Directive agent template-centrée (ex-HUBCSS)
- **`.opencode/agent/jellycode.md`** : les directives HUBCSS (package `@poutchouli/design-system`, docs `HOW2USE.md`/`PERFORMANCE.md`, classes `hub-button`/`hub-surface`/etc.) sont remplacées par une approche centrée sur le template. Le template devient la source de vérité visuelle pour l'agent.
- **Nouvelle section « Directives visuelles »** intégrée à la charte Jellycode : table des tokens CSS, conventions de classes, patterns composants de référence, garde-fous cache nginx / React Query / performance, et checklist des 8 anti-patterns.
- **Charte point 3** : « Cohérence visuelle = suivre le template » remplace « Harmonie visuelle HUBCSS ».
- **Suppressions** : références à `@poutchouli/design-system`, `HUBCSS/docs/HOW2USE.md`, `HUBCSS/docs/PERFORMANCE.md`. Les tokens `--hub-*` restent mentionnés comme variables CSS disponibles.
## [0.27.2] - 31 juillet 2026
### ⚡ Migration hubctl_cli → sous-module Hubctl
- **hubctl_cli** (59 fichiers) extrait en sous-module indépendant vers le repo
  `POULIDOR-Audit-Developpement/Hubctl` (v0.1.0). Historique complet préservé
  (502 commits via `git subtree split`). Sous-module dans `hubctl_src/`.
- **Compatibilité préservée** : symlinks `hubctl → hubctl_src/hubctl` et
  `hubctl_cli → hubctl_src/hubctl_cli`. Tous les chemins `./hubctl` et
  `hubctl_cli/` continuent de fonctionner sans modification.
- **`install.sh`** : ajout de `git submodule update --init --recursive` en
  phase 1, garantissant que `hubctl_src/` est initialisé même si le clone a
  été fait sans `--recurse-submodules`.
- **`git clone`** : nécessite `--recurse-submodules` pour initialiser `hubctl_src`.
  `install.sh` gère désormais ce cas automatiquement via `git submodule update --init`.
## [0.27.1] - 31 juillet 2026
### ⚡ Outillage MCP hub-mcp v0.3.1
- **hub-mcp** (sous-module) mis à jour vers v0.3.1 : correction du bug `"object dict
  can't be used in 'await' expression"` qui rendait tous les outils MCP du Hub
  inaccessibles depuis le méta-repo (mode standalone). Le client standalone
  `StandaloneHubClient.call_hub_endpoint` passe en `async def` pour respecter le
  contrat attendu par `call_tool()`.
## [0.27.0] - 30 juillet 2026
### ⚡ hubctl v0.27.0 — seed export
- **`hubctl seed export`** : nouvelle commande pour générer un fichier seed YAML à partir des apps installées dans `APPS/`. Utilise `-o <chemin>` pour spécifier la sortie (défaut : `seed-export-YYYY-MM-DD.yaml`), `--force` pour écraser un fichier existant. Compatible avec `hubctl seed <fichier.yaml>` (déploiement).
- **312 tests** (hubctl_cli), 5 tests unitaires dédiés à `action_seed_export`.
- Correction post-review : support de la syntaxe `seed export`, nettoyage du dead code, tests `--force` et nom de fichier par défaut.
## [0.26.0] - 30 juillet 2026
### 📣 Pour les utilisateurs
- **Ajouté** : le coffre (vue détaillée) est maintenant accessible depuis le dashboard (touche `4`/`6`). Il affiche les entrées du coffre, les badges `[MODIFIÉ]` quand le disque a divergé, et permet de consulter les secrets par entrée.
- **Corrigé** : les résultats des actions (✓/✗ démarrage, arrêt, mise à jour, sauvegarde coffre) étaient invisibles — seul « ↵ Entrée pour revenir au menu… » s'affichait. Le message de résultat est désormais composé avec l'invite.
- **Corrigé** : les erreurs lors de la sauvegarde / export / changement de passphrase du coffre étaient silencieuses. Elles sont maintenant affichées avec ✗ en rouge.
- **Amélioré** : le coffre ne sauvegarde plus inutilement quand aucun `.env` n'a changé depuis la dernière sauvegarde (« ✓ Coffre déjà à jour »).
- **Amélioré** : le démarrage/arrêt détecte désormais les apps déjà démarrées/arrêtées et les saute (« ✓ déjà démarré/arrêté »).
- **Amélioré** : la mise à jour détecte désormais si le dépôt git est déjà à jour et saute le cycle stop→pull→build→up (« ✓ déjà à jour »).
### ⚡ hubctl v0.26.0 — coffre visible + actions idempotentes
- **`view_coffre` branché dans `main_loop`** (`menu.py`) : l'écran complet du coffre (entrées, divergence, actions, révélation) était écrit mais jamais appelé — il remplace désormais `_coffre_submenu`.
- **`pause(canvas, message)`** (`menu.py`) : `pause` accepte un message optionnel composé AVEC l'invite Entrée (au lieu d'écraser le message précédent).
- **`_run_action`** (`menu.py`) : utilise `pause(canvas, message)` pour que le résultat ✓/✗ reste visible après `stream_command`.
- **`view_coffre` try/except** (`menu.py`) : les 3 actions (sauvegarder, export, changer passphrase) capturent et affichent les erreurs.
- **Coffre idempotent** (`menu.py:view_coffre`) : `check_divergence()` avant `backup_all()` — skip si rien n'a changé.
- **Helpers d'idempotence** (`actions.py`) : `_app_running()` (Docker API), `_hub_running()` (services Hub), `_git_up_to_date()` (git fetch + compare HEAD/@{u}).
- **Start/stop idempotents** (`actions.py`) : `_start_hub`, `_start_app`, `_stop_app` sautent les cibles déjà dans l'état voulu.
- **Update idempotent** (`actions.py:_update_target`) : si `HEAD == @{u}`, saute le cycle stop→pull→build→up.
- **Tests** : 307 (inclut `test_view_coffre_backup_already_up_to_date`).
---
### 🐛 HUB_base v3.19.1 — fix migrations fresh install
- **HUB_base → v3.19.1** : correctifs sur les migrations 026 (`INSERT` app système Hub manquait `is_workshop` et `is_unmanaged`) et 042 (`ALTER TABLE ADD COLUMN git_repo_url` manquait `IF NOT EXISTS`). Ces bugs empêchaient un boot sur base de données vierge (`NotNullViolation` / `DuplicateColumnError`). Nouveau test garde-fou empêchant cette classe de régression à la source.
---
## [0.25.5] - 29 juillet 2026
### 📣 Pour les utilisateurs
- **Corrigé** : la création d'un nouveau coffre avec une passphrase vide n'est plus autorisée.
- **Corrigé** : l'export de récupération protège désormais les permissions des fichiers secrets écrits (0o600) et restaure correctement l'umask en cas d'erreur.
- **Amélioré** : la vérification « Hub vide » avant une restauration de parc utilise désormais le nombre réel de lignes dans la table `users` (et non le nombre de tables), ce qui permet de restaurer un Hub fraîchement initialisé.
- **Note technique** : les paramètres du KDF Scrypt (n=2^14) sont volontairement bas pour la rapidité — ils évolueront dans une version future avec versionnage du format coffre.
### 🧹 Finitions — `hubctl`
- **`export_recovery` umask garantie** (`vault_manager.py`) : l'état du `umask` est restauré via `try/finally`. Les fichiers secrets écrits reçoivent explicitement `chmod 0o600` (plus par effet de bord).
- **Passphrase vide refusée** (`coffre.py:unlock()`) : un coffre créé avec une passphrase vide était trivialement déchiffrable. Défense en profondeur (l'UI vérifiait déjà mais le coffre ne défendait pas).
- **`datetime.utcnow()` → `now(timezone.utc)`** (`vault_manager.py`) : API dépréciée depuis Python 3.12.
- **Validation des valeurs `.env`** (`env_manager.py`) : `write_env` rejette désormais les valeurs contenant un `\n` (saut de ligne) — elles corrompraient le fichier.
- **Durabilité de `_atomic_write`** (`env_manager.py`) : `os.fsync` du répertoire parent après `os.replace` pour garantir la persistance du rename en cas de crash système.
- **`_check_hub_is_empty` corrigé** (`park_restore.py`) : la requête comptait les tables via `information_schema.tables` (1 si la table existe, même vide) au lieu des lignes de `users` (`SELECT COUNT(*) FROM users`). Un Hub démarré mais sans users (juste après un `compose up` initial) était refusé à tort.
- **Note Scrypt** (`coffre.py:derive_key`) : commentaire documentant le choix `n=2^14` et la nécessité de versionner le KDF dans le blob pour une future montée en résistance brute-force.
### 🧪 Tests
- **306 tests, 0 échec** (stable depuis v0.25.4).
## [0.25.4] - 29 juillet 2026
### 📣 Pour les utilisateurs
- **Corrigé** : la jauge réseau du tableau de bord affichait une unité fausse (Go/s au lieu de Mo/s).
- **Corrigé** : appuyer sur Échap dans le dialogue de confirmation (exemple : quitter hubctl) fermait l'application au lieu d'annuler.
- **Corrigé** : la barre d'espace disque et son pourcentage se contredisaient (barre = % utilisé, chiffre = % libre) — désormais cohérents.
- **Amélioré** : le terminal revient toujours en mode normal, même après un crash de hubctl (plus d'entrée invisible sans écho qui forçait à taper `reset`).
- **Amélioré** : l'atelier (création d'un environnement de test pour une app) garantit désormais le redémarrage de la production en cas d'erreur inattendue.
- **Amélioré** : robustesse de l'export et de la restauration de parc — l'archive détecte correctement un dump de base de données manquant, et la restauration est compatible avec Python 3.10 et 3.11.
### 🛡️ Robustesse — `hubctl` (Palier 3)
- **`_norm` cohérent Compose v2** (`hub_state.py`) : remplace les séparateurs par `-` au lieu de les supprimer → fin des collisions `exemple-app` ≡ `exempleapp` (faux statut d'app).
- **Labels Docker dict/str** (`hub_state.py`) : `_docker_api_containers` gère maintenant le format `"Labels":{"key":"val"}` (certaines versions/API Docker le produisent) en plus du format comma-separated. Sans cela, l'ancien code plantait sur `AttributeError: 'dict' object has no attribute 'split'` → toutes les apps affichées « stopped ».
- **Timeouts `auto_detect`** (`auto_detect.py`) : `subprocess.check_output` appelé sans `timeout=` → ajout de `timeout=5`/`timeout=10` + catch `TimeoutExpired`. Évite que le boot gèle si le daemon Docker est dans un état dégradé.
- **Injection SQL `ALTER USER`** (`actions.py:278`) : extraction de `_build_alter_user_sql` (échappement des quotes + validation de l'identifiant SQL). L'ancienne interpolation `f"ALTER USER ... '{password}'"` cassait silencieusement le bootstrap si le mot de passe contenait une apostrophe.
- **Atelier création : garantie restart prod** (`actions.py`) : le corps de création est entouré d'un `try/except` — toute exception non gérée (ex : `shutil.copytree`, `docker volume create` sans catch) nettoie l'atelier et **redémarre la prod** au lieu de la laisser down.
- **`restore` sans traceback brut** (`__main__.py`) : la commande `restore` attrape désormais les exceptions prévisibles (archive corrompue, magic absent, `tarfile.ReadError`, `docker` absent) → message + exit 1.
- **Fuite de processus sur timeout** (`utils.py`) : `run_shell` (branche `stream=True`) ne tuait pas le fils sur timeout (`communicate(timeout=)` ne le fait pas). Désormais `proc.kill()` + `proc.communicate()` → plus d'orphelins docker/compose.
- **TOCTOU `cancel_current`** (`utils.py`) : le global `_current_proc` était lu deux fois (test + `.kill()`) → un worker parallèle pouvait le mettre à `None` entre-temps → `AttributeError` (pas catché). Fix : capture dans une variable locale.
### 🧪 Fiabilité — coffre, export, TUI
- **Export : manifest `hub_db: null`** (`park_export.py`) : si le dump de la base Hub échoue, le manifest pointe désormais sur `null` au lieu de `databases/hub.pgdump` (inexistant) → le restore n'abortait plus sans explication (« faux backup valide »).
- **`_safe_extractall` compat Python 3.10/3.11** (`park_restore.py`) : l'argument `filter="data"` de `extractall` n'existe qu'en 3.12+. Sur versions antérieures, on valide manuellement chaque membre (anti path-traversal + rejet des symlinks) avant extraction.
- **Échap ne quitte plus l'app** (`menu.py`) : `confirm` retourne le sentinel `ESC` (truthy) sur Échap. Les 3 appels `if confirm:` → `if confirm is True:` (strict).
- **UTF-8 invalide toléré** (`keys.py`) : en mode cbreak, un caractère multioctet peut arriver scindé en plusieurs `os.read` → `UnicodeDecodeError` non rattrapé → crash TUI. `_decode` ignore désormais ces séquences partielles.
- **Terminal restauré avant Live** (`canvas.py:close()`) : le `__exit__` du `Live` Rich était appelé AVANT `termios.tcsetattr`. Si `__exit__` levait, le terminal restait en mode cbreak (input sans écho). Désormais le tcsetattr est fait en premier, chaque étape dans son propre `try/except`.
- **Unités réseau corrigées** (`menu.py:_fmt_net`) : `1000 KB/s ≈ 1 MB/s` (et non 1 GB/s) ; ajout du palier Mo/s manquant. Barre et pourcentage disque désormais tous deux sur le % **utilisé** (plus de contradiction).
### 🧪 Tests
- **306 tests, 0 échec** (+16 depuis v0.25.3) : `_norm` (3), timeouts (2), `ALTER USER` (3), `restore` try/except (1), fuite proc + TOCTOU (3), extraction sûre (2), manifest `hub_db` null (1), UTF-8 invalide (1).
## [0.25.3] - 29 juillet 2026
### 📣 Pour les utilisateurs
- **Corrigé** : `hubctl` ne lagge plus — toutes les touches du clavier répondent désormais instantanément. Le tableau de bord recalculait des appels Docker et `git status` à chaque image (≈ 384 ms de blocage par frame), ce qui gelait la lecture du clavier.
- **Amélioré** : le coffre des secrets est désormais protégé contre la corruption — la sauvegarde est atomique et l'ancien coffre est automatiquement préservé dans un `.bak` récupérable.
- **Amélioré** : durcissement de sécurité du debug agent et de la restauration du parc (voir détail technique ci-dessous).
### ⚡ Performance — `hubctl` (lag des inputs)
- **Boucle de rendu non bloquante** (`menu.py`) : les builders du dashboard (`_build_services`, `_build_resources`) appelaient des fonctions bloquantes synchrones sur le thread de rendu à chaque frame — `docker info`, `docker compose ps`, et surtout `get_active_apps()` (`git status` × N + parcours récursif `_dir_size` × N), soit ≈ 384 ms/frame. Désormais un poll worker d'arrière-plan (`_state_poll_worker`) peuple un cache `_snap` (docker_ok, services, apps_count) lu instantanément par les builders. **Coût d'un render : 384 ms → 0,6 ms (×624).**
- **Amorçage du cache** (`__main__.py`) : l'état calculé par le preload de démarrage (jusqu'ici calculé puis jeté) amorce désormais le cache via `main_loop(..., initial_state=state)` → zéro appel bloquant supplémentaire au boot.
### 🔒 Sécurité — coffre & debug agent
- **Garde-fou SQL durci** (`debug_agent/debug_mcp.py`) : `psql -c` exécutait tous les statements séparés par `;`. Un payload `SELECT 1; COPY ... TO PROGRAM 'cmd'` (non couvert par l'ancienne denylist) permettait une **RCE sur l'hôte DB**, y compris en mode lecture seule. Nouveau `_validate_readonly_query` : interdit le chainage `;` + denylist étendue (`COPY`/`PROGRAM`/`DO`/`CALL`/`VACUUM`/`GRANT`/`REVOKE`/`MERGE`…).
- **`coffre.save()` atomique** (`coffre.py`) : l'écriture était directe (`write_bytes`) — un crash pendant la sauvegarde corrompait le coffre et **perdait tous les secrets du parc**. Désormais : écriture atomique (temp → fsync → `os.replace`, mode 0600) + backup `.bak` récupérable du coffre précédent.
- **`restore()` anti path traversal** (`coffre.py`) : un coffre importé d'une source externe pouvait écrire arbitrairement hors parc via un relpath `../../etc/cron.d/evil`. Garde `is_relative_to(PARC_ROOT)`.
- **`git clone` validé** (`coffre.py`) : l'URL Git issue du coffre est désormais validée (allowlist http/https/ssh/git@/git ; `file://` et chemins locaux interdits) pour empêcher le clonage d'un dépôt arbitraire (vecteur hooks/fsmonitor). Clone best-effort au lieu de `check=True` qui propageait.
- **`import_vault` validé** (`vault_manager.py`) : n'importe quel binaire pouvait remplacer le coffre (activant les failles ci-dessus). Désormais : vérif du magic `HUBCTLV1` + backup `.bak` du coffre courant.
### 🛡️ Robustesse — DB & parsing
- **Health check robuste** (`actions.py`) : l'ancien match littéral `'"status":"healthy"' in stdout` échouait sur `{"status": "healthy"}` (espaces après `:`, format `json.dumps` par défaut) → **faux négatif → rollbacks destructeurs** sur une API pourtant saine. Nouveau `_is_healthy_body` parse le JSON ; + catch `FileNotFoundError` (curl absent) + durée réelle via `time.monotonic()`.
- **`_restore_db` transactionnel** (`vault_manager.py`) : `TRUNCATE CASCADE` sans filet — un dump partiel/corrompu laissait la base **vidée sans recours** (users/apps/settings perdus). Désormais : snapshot live **avant** truncate + rollback automatique sur échec + log (plus d'échec silencieux).
- **Parser `.env`** (`env_manager.py`) : `export KEY=val` et `KEY = val` (espaces autour de `=`) étaient **ignorés silencieusement** → le secret correspondant n'était pas sauvegardé dans le coffre. Regex étendue.
### 🧪 Tests
- **290 tests, 0 échec** (+37 depuis v0.25.2) : garde-fou SQL (17), health check (6), atomicité coffre (3), path traversal + git_url (3), import_vault (3), restore_db transactionnel (2), parser `.env` (3), cache dashboard (déjà en place).
## [0.25.2] - 29 juillet 2026
### 📣 Pour les utilisateurs
- **Corrigé** : `hubctl` plantait au démarrage (module `re` manquant) et lors de la création d'un atelier avec base de données.
- **Corrigé** : `hubctl seed --prune` plantait lors de la suppression d'applications (fonction de suppression manquante).
- **Amélioré** : le tableau de bord affiche désormais la mémoire RAM et swap réelles (au lieu d'une métrique CPU trompeuse).
- **Amélioré** : la fluidité de l'interface terminal est nettement meilleure (taux de rafraîchissement réduit de 30 à 8 fps pour éviter la surcharge du terminal).
### 🐛 Fixes critiques — `hubctl`
- **`import re` manquant** (`actions.py`) : `NameError` au démarrage de `hubctl`. Le module `re` était utilisé (regex de validation, substitutions) mais jamais importé.
- **`run_shell()` non qualifié** (`actions.py`) : `NameError` lors de la création d'un atelier avec clone DB. Remplacé par `subprocess.run(...)` (cohérent avec le reste du fichier).
- **`action_remove_app()` inexistante** (`actions.py`) : `NameError` sur `hubctl seed --prune` confirmé. Fonction implémentée : `compose down -v` + backup tar.gz + `rmtree`.
### ⚡ Améliorations — dashboard & performance
- **Barre RAM corrigée** (`menu.py`) : `_build_resources` affichait le load average CPU étiqueté « RAM » et la swap hardcodée à 0. Nouvelle fonction `_mem_usage()` lisant `/proc/meminfo` → vraies valeurs RAM + swap.
- **Framerate terminal** (`canvas.py`, `menu.py`) : `refresh_per_second` réduit de 30 à 8 (le défaut Rich est 4) ; ajout d'un throttle de rendu (250 ms) dans `main_loop` pour éviter l'étranglement du terminal. Cohérent avec le pattern existant de `stream_command()` (4 fps).
- **Fuite de descripteur de fichier** (`actions.py` : `_db_snapshot`) : `stdout=open(path, "w")` jamais fermé → encapsulé dans `with open(...) as f:`.
### 🧹 Nettoyage & tests
- **Code mort supprimé** : `_port_in_use()`, `_ui_state`, `_cpu_load()` (rendu mort par la correction RAM), double définition `_console = Console()`.
- **Tests réparés** : suppression de `test_menu_tree_contains_all_actions` (obsolète, menu refactorisé) ; mock manquant de `_sync_db_password_if_needed` dans `test_bootstrap_does_not_leak_password` (causait un pend de 60 s) ; les tests `test_seed_prune_*` fonctionnent désormais grâce à l'implémentation de `action_remove_app`.
- **253 tests, 0 échec.**
## [0.25.1] - 23 juillet 2026
### 📣 Pour les utilisateurs
- **Ajouté** : `hubctl seed <fichier.yaml>` — déploie ou met à jour toutes les applications listées dans un fichier YAML en une seule commande. Idéal pour initialiser un nouveau serveur ou synchroniser un parc complet.
- **Ajouté** : `--dry-run` et `--prune` — simulez avant d'exécuter, et nettoyez les apps absentes du fichier seed.
- **Corrigé** : le port HTTPS frontend (`FRONTEND_HTTPS_PORT`) n'était pas renseigné dans les `.env` générés pour les nouvelles applications, ce qui pouvait bloquer le build Docker.
### 🔧 Correction — `FRONTEND_HTTPS_PORT` manquant dans les `.env` générés
- **`_write_app_env`** : ajout de `FRONTEND_HTTPS_PORT = FRONTEND_PORT + 1` dans les substitutions du `.env` généré. Évite le timing Makefile où `make sync-env` écrit la valeur mais `docker compose build` ne la voit pas (le `include .env` est lu au démarrage de make).
## [0.25.0] - 23 juillet 2026
### ⚡ Nouvelle commande `hubctl seed` — déploiement batch déclaratif d'applications
- **`hubctl seed <fichier.yaml>`** : déploie/converge un ensemble d'applications depuis un fichier YAML déclaratif, en mode batch non-interactif et best-effort.
- **3 cas de déploiement** : nouvelle app (clone + init), app clonée non-initialisée (pull + init), app déjà déployée (pull + build + up, `.env` préservé).
- **`--prune`** : supprime les apps présentes mais non listées dans le fichier (confirmation Oui/Non).
- **`--dry-run`** : simule sans exécuter.
- **Rapport final** Rich avec ✓/✗ par app et code de sortie (0 si tout OK, 1 si échec).
- **Fonctions isolées et testables** : `_load_seed_file`, `_seed_one_app`, `_seed_prune`, `action_seed`, `_seed_report` — réutilisation massive des helpers existants.
- **`seed-apps.yaml`** : fichier d'exemple à la racine du parc (8 apps du parc courant).
- **Tests** : +308 lignes de tests unitaires TDD (416 tests au total, 0 régression).
## [0.24.8] - 22 juillet 2026
### 🧹 Tooling — nettoyage plugin + sync outillage Hub
- **Plugin `hub.ts`** : retrait de 2 regex destructrices mortes (`hub_pki_revoke`, `hub_user_reset_password`) — ces outils n'existent plus dans le catalogue hub-mcp v0.3.0.
### ⚙️ Sous-modules
- **hub-mcp → v0.3.0** (`9774f57`) : resynchronisation des outils MCP avec les routes réelles du Hub v3.12 — 4 remappages (`config`, `admin_settings`, `admin_ports_status`, `backup_trigger`) + 12 suppressions d'outils sans route réelle (`pki_*`, `design_*`, `admin_info`, `admin_dns_status`, `discovery_proxy`, `backup_export_env`/`import_env`, `user_reset_password`). Catalogue : 77 → 65 outils. Modèle de permissions documenté (mode app = token Service Account → `403` sur les endpoints utilisateurs ; mode standalone = token admin).
- **HUBapp_TEMPLATE_base → v2.6.3** (`00ce80f`) : skill `hub-mcp-usage` réécrit (65 outils, section « Modèle de permissions SA/standalone », badges 🔓/🔒) + plugin `hub.ts` synchronisé.
## [0.24.7] - 21 juillet 2026
### 🐛 Fix — hub-mcp standalone : suivi des redirects HTTP
- **hub-mcp** : le client standalone (`standalone_client.py`) ne suivait pas les redirects HTTP → les routes FastAPI sans trailing slash (`/api/apps` → `307 /api/apps/`) retournaient un body vide et cassaient les outils concernés (ex: `hub_app_list`). Ajout de `follow_redirects=True`. Validé : `hub_app_list` retourne désormais `canari` depuis le méta-repo.
### ⚙️ Sous-module hub-mcp → v0.2.1
- Mise à jour vers `7897f0a` (v0.2.1).
---
## [0.24.6] - 21 juillet 2026
### ⚡ hub-mcp désormais actif au méta-repo (mode standalone)
- **hub-mcp** : nouveau mode standalone (`hub_mcp/standalone_client.py`, client HTTP httpx) permettant de piloter le Hub depuis le méta-repo POULIDOR **sans dépendre du `backend` d'une app**. Fallback transparent dans `_LazyHubClient` (mode app prioritaire, puis standalone). Contrat `call_hub_endpoint` identique → `tools.py` inchangé.
- **opencode.json** : déclaration du serveur MCP `hub` au niveau du méta-repo (`cd hub-mcp && python3 -m hub_mcp.server`). Les creds (`HUB_BASE_URL` / `HUB_ADMIN_USERNAME` / `HUB_ADMIN_PASSWORD`) viennent de `.secrets` (gitignoré, sourcé via `~/.bashrc`) → non versionnés.
- Jusqu'ici, seul `zai-mcp-server` était actif au méta-repo (hub-mcp étant conçu pour tourner depuis une app). Désormais les ~85 outils du Hub sont pilotables depuis n'importe quelle session méta-repo.
### ⚙️ Sous-module hub-mcp → v0.2.0
- Mise à jour vers `5438c30` (v0.2.0).
---
## [0.24.5] - 21 juillet 2026
### 🐛 Fix — `install.sh` robuste au piège du socket Docker invalidé par apt
- **install.sh** : lors d'un fresh install, si `apt` (Phase 1) (ré)installait un paquet `docker-ce`, le fichier unit `docker.socket` était écrasé à chaud → systemd invalidait le socket ("not functional until restarted") → `systemctl start docker` (Phase 2b) échouait avec rate-limit. Fix : on insère `daemon-reload` + `reset-failed` + `start docker.socket` avant le démarrage du service. Commandes idempotentes (inoffensives si apt n'a rien réinstallé). Bug observé et contourné manuellement lors du fresh install de cette session.
---
## [0.24.4] - 21 juillet 2026
### 🐛 Fix — INITIALISE.py (template) mode clean cassait le code des nouvelles apps
- **Template** : le mode `--clean` (défaut) d'`INITIALISE.py` produisait une app qui ne démarrait pas — `_clean_models()` réécrivait `models.py` en dur en omettant le modèle core `OutboxMessage` (→ `ImportError`), et `_clean_main()` laissait un bloc `if ENABLE_DEMO_ENDPOINTS:` orphelin (→ `IndentationError`). Refactor en nettoyage **ciblé** (regex sur `Item`/`TestData` uniquement, préservation de tous les modèles core). Validé : app canari créée en mode clean démarre et s'inscrit au Hub.
### ⚙️ Sous-module HUBapp_TEMPLATE_base → v2.6.2
- Mise à jour vers `3629aa6` (v2.6.2).
---
## [0.24.3] - 21 juillet 2026
### 🐛 Fix — fresh install du Hub cassé par NotNullViolation sur m2m_enforcement_mode
- **Hub** : le fresh install (DB vierge) échouait sur la migration `026_add_backup_clusters_and_system_app.sql` (`NotNullViolationError` sur `m2m_enforcement_mode`). La colonne était `nullable=False` avec un `default='compat'` Python uniquement ; `Base.metadata.create_all()` créait la colonne sans default SQL → l'INSERT de l'app système violait la contrainte. Fix : `server_default='compat'` sur `models.Application.m2m_enforcement_mode`. Bug latent depuis la 3.12.1 (n'apparaissait que sur DB vierge, pas sur DB existante).
- **Hub** : nettoyage — 3 snapshots chiffrés (`.enc`) étaient trackés par erreur dans `storage/snapshots/` ; retirés du tracking + `storage/snapshots/` ajouté au `.gitignore`.
### ⚙️ Sous-module HUB_base → v3.12.3
- Mise à jour vers `6d84bcd` (v3.12.3).
---
## [0.24.2] - 21 juillet 2026
### ⚡ Sécurité M2M — extension du garde SA/slug à 3 routes Hub supplémentaires
- **Hub** : `authorize_service_account_slug()` appliqué à `PUT /api/apps/me/shared`, `POST /api/apps/me/openapi` et `POST /api/messages/m2m/send` (partage, spec OpenAPI, synchronisation) — slugs non possédés audités en `compat` (défaut), refusés en `enforced` (403). Conforme au design Lot 1 « Autorisation M2M centralisée ».
### ⚙️ Sous-module HUB_base → v3.12.2
- Mise à jour vers `16aff93` (v3.12.2).
---
## [0.24.1] - 19 juillet 2026
### ⚡ Release 1 — sécurité M2M et stabilité
- **Hub** : mode M2M par application (`compat`/`enforced`), garde SA/slug, audit des réinscriptions legacy, outbox admin-only avec livraison `2xx` exclusive.
- **Template** : AuthProvider corrigé (TDZ supprimée), outbox réalignée, preuve M2M en cache lors de la réinscription.
- **Docs** : procédure canari volontaire `MIGRATION_M2M_CANARY.md` ; flux legacy tagués `🔶 LEGACY`.
### ⚙️ Sous-module HUB_base → v3.12.1
- Mise à jour vers `b684457` (v3.12.1).
### ⚙️ Sous-module HUBapp_TEMPLATE_base → v2.6.1
- Mise à jour vers `4482887` (v2.6.1).
---
## [0.24.0] - 18 juillet 2026
### ⚡ Design d'audit Hub/template, release M2M et durcissement TLS
- **Ajouté** : design complet d'audit et de remédiation progressive Hub/template (`docs/superpowers/specs/2026-07-18-hub-template-remediation-design.md`).
- **Ajouté** : plans d'implémentation détaillés Release 1/2/3.
- **Ajouté** : `.worktrees/` ignoré globalement.
### ⚙️ Sous-module HUB_base → v3.12.0
- Mise à jour du pointeur vers `98a70ed` (v3.12.0) : dépendances M2M (AppDependency, POST/GET /api/apps/dependencies, sync-report), section admin SPA, et durcissement TLS (server.key 0640 avec groupe hôte partagé, suppression des capacités frontend excessives).
### ⚙️ Sous-module HUBapp_TEMPLATE_base → v2.6.0
- Mise à jour du pointeur vers `7ac4212` (v2.6.0) : déclaration `depends.yaml`, `HubClient.report_sync()`, push non-bloquant des dépendances au registre, skill `app-dependencies`.
---
## [0.23.5] - 18 juillet 2026
### ⚡ Sécurité hubctl — durcissement coffre, permissions, dry-run et validation
- **Sécurité** : `sync()` supprime les entrées obsolètes d'apps supprimées et ignore les répertoires symlinkés (`coffre.py`, `vault_manager.py`).
- **Sécurité** : `unlock()` ne corrompt plus l'état interne sur mauvais mot de passe.
- **Sécurité** : `_write_app_env()` et les nouvelles sauvegardes (tar.gz, SQL) appliquent `chmod 0600` ; 28 fichiers existants durcis (`.env`, archives, dumps).
- **Corrigé** : `_sync_app_coffre()` utilisait l'ancien chemin `.coffre` et appelait `backup_app_env()` (méthode inexistante) — basculé sur `VaultManager.backup_all()`.
- **Corrigé** : `--dry-run` global (`global_dry_run`) n'est plus écrasé par les sous-parsers ; `update`/`start`/`stop`/`deploy`/`vpn on/off` propagent correctement le mode simulation.
- **Corrigé** : `_compose_file()` rejette les chemins absolus et `..` (prévention traversée de répertoire).
- **Corrigé** : validation des slugs dans toutes les commandes (`work`, `ship`, `update`, `logs`, etc.) — rejet des `/`, `..`, chemins absolus.
- **Corrigé** : `--dev` et `--prod` sont désormais mutuellement exclusifs.
- **Corrigé** : `action_bootstrap()` n'imprime plus le mot de passe admin en clair dans la console.
- **Tests** : +16 tests de régression couvrant chaque correction.
---
## [0.23.4] - 17 juillet 2026
### ⚡ Fix hubctl — prévention fuite "skipped" + label français
- **Corrigé** : `hubctl` laissait fuiter les éléments marqués "skipped" vers l'API.
- **Corrigé** : le label du bouton d'annulation était en anglais, passé en français.
### ⚙️ Sous-module HUB_base → v3.11.2
- Mise à jour du pointeur de sous-module vers `bd9ff79` (v3.11.2) : fix SSE (`sub→user_id`), régénération du secret M2M pour les apps existantes, fix PKI (`server.key` 0o644 pour nginx).
---
## [0.23.3] - 14 juillet 2026
### 📝 README — refonte présentation du projet
- **Refonte** : le README passe de 286 à ~80 lignes. Simplification radicale : suppression
  des murs de commandes `make`, des tables de keybindings TUI et des schémas ASCII de
  workflows — tout est délégué aux docs `docs/guide-hub/`.
- **Corrigé** : le workflow Workshop décrivait l'ancien modèle « move » (obsolète depuis
  v0.21.0). Remplacé par une présentation « sandbox + deploy ».
- **Corrigé** : l'installation pointait vers `./install.sh` (obsolète depuis v0.23.0).
  Remplacé par `./hubctl init`.
- **Ajouté** : section « Pourquoi POULIDOR ? », démarrage rapide en 4 commandes, et
  table de liens vers les docs détaillées.
---
## [0.23.2] - 14 juillet 2026
### ⚡ Fix init — docker compose down avec cwd correct
- **Corrigé** : `_cleanup_existing_hub_containers` exécutait `docker compose down` depuis la racine POULIDOR au lieu de `HUB_base/` → docker compose ne trouvait pas le `.env` → échec silencieux sur les variables `:?` → les anciens conteneurs n'étaient pas nettoyés.
- Fix : ajout de `cwd=str(hub_state.HUB_DIR)` au `subprocess.run` pour que docker compose résolve `.env` correctement.
---
## [0.23.1] - 14 juillet 2026
### 📣 Pour les utilisateurs (devs hubctl)
- **Corrigé** : `hubctl init` nettoie désormais les anciens conteneurs avant de démarrer le Hub. Plus d'erreur « container name already in use » si une instance précédente occupe encore les noms `hub-db`, `hub-api`, `hub-frontend`.
### ⚡ Fix init — nettoyage des conteneurs orphelins
- **`_cleanup_existing_hub_containers(console, *, dry_run)`** : exécute `docker compose down` (gracieux, préserve les volumes) puis inspecte les noms `hub-db`, `hub-api`, `hub-frontend` et force-remove les orphelins issus d'un autre projet compose.
- Appelé dans `action_bootstrap()` entre la génération des clés JWT et le `make up-prod`.
- Tests : 3 nouveaux (compose down + rm orphelins, dry-run no-op, pas de rm si aucun orphelin).
---
## [0.23.0] - 14 juillet 2026
### 📣 Pour les utilisateurs (devs hubctl)
- **Ajouté** : `hubctl init` — un clone frais, une commande, et le Hub tourne. Plus besoin de lancer `install.sh` à la main, de générer le `.env`, ni de débugger les perms SSL. `hubctl init` fait tout : génération des secrets, build, démarrage, vérification santé, et affichage des identifiants admin.
- **Ajouté** : `hubctl init --force` pour écraser un `.env` existant sans confirmation (pratique en CI ou rebuild).
- **Corrigé** : le frontend nginx ne crashe plus au premier démarrage à cause des permissions du certificat SSL — corrigé à la source dans `pki.py`.
### ⚡ `hubctl init` — bootstrap automatique du Hub
- **`_detect_host_ip()`** : détection automatique de l'IP hôte (UDP socket vers 1.1.1.1:80, fallback `127.0.0.1`).
- **`_generate_dotenv(console, *, force, dry_run) -> dict | None`** : génération de `HUB_base/.env` avec secrets aléatoires (PostgreSQL, admin, Fernet, PKI, CORS, whitelist). Idempotent : si `.env` existe déjà, confirmation interactive avant écrasement ; `--force` écrase sans confirmation. Couvre toutes les variables obligatoires (`:?`) et optionnelles du `docker-compose.yml`.
- **`action_bootstrap(console, *, force, dry_run) -> int`** : orchestre le flux complet — check Docker → génération `.env` → clés JWT (`_ensure_jwt_keys`) → `make up-prod` → health check (polling `/api/health`, timeout 120s) → résumé (table Rich avec URLs + credentials admin).
- **CLI** : sous-commande `init` avec flag `--force`, dispatch dans `__main__.py`. Coexiste sans conflit avec le flag `--init` existant (clonage repos depuis `manifest.json`).
- **Sous-module HUB_base** pointer vers `f3bde58` (fix pki.py : clé serveur `0o600` → `0o644`, nginx peut enfin lire le certificat).
- Tests : 16 nouveaux (284 total, 0 régression). TDD attesté pour chaque nouvelle fonction.
---
## [0.22.0] - 14 juillet 2026
### 📣 Pour les utilisateurs (devs hubctl)
- **Ajouté** : `hubctl vpn {sync,status,on,off}` pour piloter le conteneur WireGuard depuis le shell. Le conteneur ne tourne désormais que si le VPN est activé.
- **Changé** : au démarrage du Hub (`hubctl start`), le conteneur WG démarre automatiquement si le VPN est activé, et reste arrêté sinon — fini le conteneur `Up` à vide pendant des jours (RAM + surface `NET_ADMIN`/`SYS_MODULE` économisées).
- **Corrigé** : sur Debian/Mint/Ubuntu, `./hubctl` démarre proprement même si `python3-venv` n'est pas installé — le launcher détecte le venv sans pip et se reconstruit, avec un message actionnable (`sudo apt install python3 python3-venv python3-pip`). Plus de crash silencieux à la ligne 16 sur machine neuve.
### ⚡ `hubctl vpn` + réconciliation host-level WireGuard
- **`action_vpn(console, subcmd, *, dry_run=False)`** + 7 helpers : `_vpn_read_enabled` (psql `app_settings`), `_vpn_conf_exists` (alpine `test -f /vpn/wg_confs/wg0.conf`), `_vpn_container_state` (`docker inspect`), `_vpn_set_enabled` (UPSERT psql), `_vpn_compose_up`/`_vpn_stop` (`utils.run_shell`, dry_run natif), `_vpn_reconcile`.
  - `sync` : lit `vpn_enabled` en DB, démarre (`docker compose --profile wireguard up -d wireguard-client`) ou arrête (`docker stop hub-wireguard`). Idempotent. Retry psql si `hub-db` pas prêt.
  - `status` : flag DB + état conteneur + `wg show`.
  - `on`/`off` : UPSERT du flag + reconcile. `on` avertit si pas de `wg0.conf` ; `off` ne supprime pas la conf (job de l'UI toggle).
- **Hook de boot** : `action_start_stop("start","hub")` appelle `action_vpn(console,"sync",dry_run=dry_run)` après `make up-prod` réussi (rc-gated), dans un `try/except` (échec VPN non bloquant).
- **Argparse** : sous-commande `vpn` (`choices=[sync,status,on,off]`), `--dry-run` global supporté.
- **Sous-module HUB_base** pointer vers v3.11.0 (`restart: "no"` sur `wireguard-client` + bandeau UI informatif).
- **Hub-api reste durcie** : **aucun** mount du socket Docker (approche Y — le cycle de vie est host-level via hubctl, pas via l'API). Aucun `docker compose down -v`.
- Tests : 16 nouveaux (`test_vpn_*` sync/status/on/off + helpers + hook boot rc-gate/non-bloquant + dispatch + choices).
### 🛠 Launcher `hubctl` — robustesse d'installation sur machine neuve
- **Corrigé** : le launcher (`hubctl` racine) créait un venv via `python3 -m venv` puis appelait `$VENV/bin/pip` — sur Debian/Mint/Ubuntu avec seulement `python3` (sans `python3-venv`), `ensurepip` est absent → venv créé **sans pip** → crash ligne 16 (« aucun fichier ou dossier de ce nom ») sans indiquer quoi installer.
- **Détecté & auto-résolu** : (1) check `command -v python3` en entrée avec message `apt install python3 python3-venv python3-pip` ; (2) détection d'un venv existant sans pip utilisable (`$PY -m pip --version` échoue) → suppression + reconstruction automatique ; (3) post-création, vérification que pip est bien présent, sinon message explicite + nettoyage du venv cassé.
- **Robustesse** : utilisation de `$PY -m pip` (forme module via le python du venv) au lieu de `$VENV/bin/pip`.
## [0.21.0] - 14 juillet 2026
### 📣 Pour les utilisateurs (devs hubctl)
- **Changé** : le `[←]` du menu Workshop ne **clone plus la BDD** par défaut. Il
  fait désormais un `git pull` du code uniquement — la BDD de prod est
  **préservée**. C'était l'attente : toucher à une BDD de prod est rare, ça ne
  doit plus être le cycle par défaut.
- **Changé** : quand tu mets une app en atelier (`[→]`), la prod n'est **plus
  supprimée** — elle est stoppée et laissée en place. Tu peux donc la remettre
  en route via un simple `git pull`.
- **Ajouté** : nouvelle action `[×] Supprimer l'atelier` (nettoie la sandbox
  quand tu n'en veux plus, et redémarre la prod).
- **Ajouté** : pour le cas rare où tu veux VRAIMENT écraser la BDD de prod par
  celle de l'atelier, c'est désormais explicite en CLI uniquement :
  `./hubctl ship <app> --copy-db` (avec confirmation en tapant le slug).
- **Renommé** : `[←] Remettre en production` → `[←] Déployer vers la prod`.
### ⚡ Refonte du cycle Workshop — modèle « sandbox + deploy »
Remplacement du modèle « move » (l'app basculait physiquement entre `APPS/` et
`APP_Workshop/`, la prod était supprimée et la BDD clonée à chaque cycle) par
un modèle « sandbox + deploy » : la prod reste en place (stopée), l'atelier est
une sandbox parallèle conservée entre les cycles, et « shipper » = pousser le
code vers la prod via `git pull` (BDD intacte). La copie de BDD devient
l'exception explicite (`--copy-db`, CLI-only).
- **`action_workshop_create`** (`[→]`) : clone la prod (code + volume Postgres)
  vers `X-ws`, stoppe la prod mais la laisse en place (plus de backup/trash).
  Rollback propre : `down` atelier + `rmtree` + restart prod en cas d'échec
  build/health. Réutilise `_health_check(port_override=...)` (acceptation
  stricte `status:healthy`, pas n'importe quel 2xx).
- **`action_prod_deploy`** (`[←]` défaut, `copy_db=False`) : `git pull` code-only
  via `make build`/`make up`, BDD **jamais touchée**. Warnings non bloquants de
  git-hygiène (atelier sale, commits non poussés). Rollback via
  `_rollback(snapshot=None)` → `git reset --hard {prev}` + rebuild.
- **`action_prod_deploy_copy_db`** (`[←] --copy-db`, CLI-only) : chemin destructif
  — backup volume (`alpine tar`) + overwrite (`docker volume rm`/`create` +
  `alpine cp`) + `git pull` + rollback restore. Gate forte `input()` (doit taper
  le slug exact). **Restore SYMÉTRIQUE** du volume (mount `dst_vol:/data` +
  `tar xzf - -C /`) — corrige un bug Critical où la restore était un no-op
  (montage `/to` asymétrique → les fichiers atterrissaient dans l'overlay du
  conteneur, pas dans le volume).
- **`action_workshop_remove`** (`[×]`) : supprime la sandbox
  (`docker compose down -v` — **seul usage légitime de `-v`** dans tout le cycle
  Workshop) + backup `tar.gz` + corbeille + restart prod.
- **Refactor** : suppression de l'ancienne `action_workshop_move` (9 étapes × 2
  sens, trop de responsabilités) au profit de 3 fonctions ciblées à signature
  uniforme `(console, …, *, dry_run=False)`. Couverture préservée (2 tests de
  remplacement réels pour les cas dev-mode-manquant et source-manquante).
- **CLI** : `action_work`/`action_ship` rewirés vers les nouvelles fonctions ;
  `ship` gagne `--copy-db` ; `--dry-run` enfin threadé sur `work`/`ship` (était
  silencieusement ignoré avant).
- **Menu** (`_workshop_menu`) : double entrée `[←]`/`[×]` par app atelier, ligne
  `⏸ (en atelier)` pour les apps dont la prod est stoppée, footer informatif
  pour `--copy-db` (pas de choix direct — conforme à « explicite en CLI »).
- **Skill `app-workshop-mover`** réécrit pour refléter le nouveau modèle
  (défaut `git pull`, `--copy-db` avancé, `[×]`, exigence de symétrie restore).
- **Sécurité** : `docker compose down -v` confiné à `action_workshop_remove`
  par test (`test_workshop_create_never_uses_down_with_v`) + grep.
- Tests : 250 verts (refonte complète TDD, 1 `tarfile` DeprecationWarning
  préexistant non lié).
## [0.20.0] - 13 juillet 2026
### 🎨 Doc client & structuration des secrets
- **Ajouté** : `docs/canvas-poulidor.html` — canvas client standalone (schéma double-vue métier / service info, tokens HUBCSS, zéro dépendance externe). Première représentation visuelle du fonctionnement du parc destinée aux prospects.
- **Ajouté** : `.secrets.example` — template (committé) de la source unique des secrets d'API IA (DeepSeek, Anthropic, Z_AI). Documente les variables attendues par l'écosystème.
- **Modifié** : `.gitignore` ignore désormais `.secrets` (la source unique des clés API, à ne jamais committer ; `.secrets.example` reste suivi).
- **Pourquoi** : le canvas donne enfin un support pédagogique client (vue métier pour décideurs, vue service info pour DSI) ; la structuration `.secrets` centralise les clés API précédemment éparpillées dans `TEMPLATE_CODE/apiCC` (supprimé), avec sourcing automatique via `~/.bashrc`.
## [0.19.1] - 13 juillet 2026
### 🛠 Coffre — confirmation de la passphrase à la création
- **`menu._require_vault`** : à la création du coffre, la passphrase est
  désormais demandée **deux fois** (saisie + confirmation). Si les deux saisies
  ne correspondent pas, l'utilisateur est invité à recommencer (message
  « Les passphrases ne correspondent pas »). La passphrase vide reste rejetée.
- **Pourquoi** : auparavant la création ne demandait la passphrase qu'une seule
  fois — une typo silencieuse rendait le coffre définitivement inaccessible
  (passphrase irrécupérable par design). C'est la cause racine d'un incident
  réel (coffre recréé depuis le disque). La confirmation aligne la création sur
  le pattern déjà utilisé par `change_passphrase` et `park-export`.
- Tests : 2 nouveaux (`test_require_vault_create_confirms_and_rejects_mismatch`,
  `test_require_vault_create_empty_then_valid`) + 1 existant adapté.
## [0.19.0] - 12 juillet 2026
### ⚡ hubctl « atout dev » + « sécurité prod » — vague quick wins
Refonte ciblée pour faire de `hubctl` un outil adopté par les dev (et non une
contrainte) tout en comblant les sécurités prod prévues non implémentées.
**Cibles dev (4 sous-commandes CLI non-interactives)** — comblent la fracture
`make` ↔ `hubctl` :
- `./hubctl logs <cible> [--api|--db|--frontend]` — logs filtrables par service
  (délègue à `docker compose logs`).
- `./hubctl restart <cible> [api|frontend]` — redémarrage granulaire (défaut :
  tous les services).
- `./hubctl health <cible> [--detailed]` — `GET /api/health` (+ détaillé),
  exit 0 si sain.
- `./hubctl db-shell <app>` — shell `psql` interactif d'une app.
**Blue-green `deploy` (prod safe, zéro downtime)** — la grosse sécurité prod
qui manquait :
- `./hubctl deploy <cible>` — instance verte sur ports+1 → health check → swap.
  `--validate` pour validation humaine avant swap (œil dans le navigateur).
  `--dry-run` pour simuler.
- Helpers : `_find_free_ports`, `_port_in_use`, `_db_snapshot_app`,
  `_read_prod_ports`, `_build_test_env`.
- `update` **inchangé** (flow en place, rapide, pour le dev/atelier).
**Sécurités annexes** — comblent des écarts spec↔code :
- **Retypage du nom pour supprimer une app** (`widgets.confirm_by_typing`) —
  la spec §9 prévoyait « retaper le nom exact », le code faisait juste
  Oui/Non. Corrigé.
- **Génération automatique des clés JWT** (`_ensure_jwt_keys`) — hubctl génère
  `jwt_private_key.pem` / `jwt_public_key.pem` (`openssl genrsa`/`rsa -pubout`)
  au lieu de juste avertir. Fini le « exécutez install.sh à la main ».
**Fixes post-review (qualité prod)** :
- `deploy` blue-green : propagation `env=test_env` au conteneur vert (C1),
  health check sur le port test via `port_override` (C2), `_rollback` cible
  la bonne DB selon hub/app via `db_container`/`db_name` (C3), pipe du
  snapshot SQL via `input=snapshot.read_bytes()` (C4), `import sys` (C5).
- `deploy --dry-run` : `_rollback` propage `dry_run` (C6 — sinon `git reset
  --hard` + `make build` exécutés pour de vrai), health checks simulés en
  dry_run (C7), snapshot skippé en dry_run (C8).
**Outillage** : `utils.run_shell` accepte désormais un paramètre `env=` pour
les overrides de variables d'environnement (blue-green).
**Docs** : `docs/guide-hub/hubctl.html` (section « Dev (cibles granulaires) »
+ doc `deploy`) et `make.html` (note hubctl) mis à jour.
## [0.18.2] - 12 juillet 2026
### 🛠 guide-hub : resynchronisation de la version affichée
- `docs/guide-hub/assets/guide.js` : constante `PARC_VERSION` passée de
  `0.14.0` (obsolète) à la version courante du parc. Ajout d'un commentaire
  pointant vers le fichier `VERSION` comme source de vérité, pour éviter la
  re-désynchronisation lors des futures releases.
- Impact : les footers des pages du guide (`data-parc-version`) affichent
  désormais la bonne version.
## [0.18.1] - 12 juillet 2026
### ⚡ Guides hubctl & make exhaustifs (docs/guide-hub)
- **hubctl.html** : flags complets (`--anim`, `--dev`, `--prod`) + variable
  `HUBCTL_MODE` + comportement non-TTY ; nouvelle section « Sous-commandes CLI
  non interactives » (`status`, `start`/`stop hub|<slug>`, `update` avec
  rollback auto + health check, `work`/`ship`, `park-export`/`park-restore`,
  agent `debug`) ; détail des sous-choix internes du menu TUI ; garde-fous
  complétés (rollback automatique sur `update`, confirmation par retaper le
  slug sur `ship`).
- **make.html** : distinction des deux familles de Makefile ; nouvelle section
  `HUB_base/Makefile` (hub central : `build`, `up-prod`, `up-dev`, `down`,
  `logs`, `ps`) ; Makefile d'app restructuré et complété (SSL/env, cycle de
  vie, logs, tests & santé, base de données, initialisation/index IA, design
  system/outillage Hub) ; section « Hors make, pas sur hubctl » (scripts
  racine, HUBCSS `npm run build`/`demo:dev`, sous le capot `allocate_ports.py`
  / `INITIALISE.py`).
- Constat (hors release) : `guide.js` porte `PARC_VERSION = "0.14.0"`
  (obsolète vs 0.18.x) — non corrigé, hors périmètre.
## [0.18.0] - 10 juillet 2026
### ⚡ Catalogue M2M exportable — blueprint pour IA de dev
- **HUBapp_TEMPLATE_base** v2.4.4 → v2.5.0 : nouvel endpoint `GET /api/m2m/catalog`
  (auth service account) — auto-introspection de la surface d'API de l'app
  (paths, méthodes, schémas résolus, niveaux d'auth). Module `m2m_catalog.py`
  (`deduce_auth_level`, `resolve_refs`, `build_app_catalog`) + tagging
  `__auth_level__` des closures d'auth.
- **HUB_base** v3.9.9 → v3.10.0 : nouvel endpoint `GET /api/apps/m2m-catalog/export`
  (admin-only) — agrège le catalogue de toutes les apps partagées en un fichier JSON
  téléchargeable, destiné à être filé à une IA de dev pour générer/injecter des
  fausses données en environnement dev/test. Agrégation parallèle, fallback
  heuristique OpenAPI, aucune donnée secrète exportée.
- **Docs** : spec `docs/superpowers/specs/2026-07-10-m2m-catalog-export-design.md`
  + plan `docs/superpowers/plans/2026-07-10-m2m-catalog-export.md`.
## [0.17.1] - 10 juillet 2026
### ⚡ Mise à jour HUB_base v3.9.9 — pool SQLAlchemy réduit
- **HUB_base** v3.9.8 → v3.9.9 : `database.py` — pool_size réduit de 10→5,
  max_overflow de 20→10. Aligne le Hub sur le template `HUBapp_TEMPLATE_base`,
  prévient le risque `too many clients` PostgreSQL.
## [0.17.0] - 8 juillet 2026
### 🧠 Compétences Hub & M2M pour Jellycode
- **Skill `create-hub-app` (parc)** : workflow complet de création/scaffold d'une
  app Hub — collecte → `create_app.sh` → `INITIALISE.py` (14 étapes) →
  allocation ports → `make dev` → healthcheck → conventions backend
  (`DateTime(timezone=True)`, `TIMESTAMPTZ`, `TZ=UTC`, etc.).
- **Skill `hub-m2m-communication` (template)** : M2M inter-apps — discovery
  (`discover_services`), appel (`call_discovered_service` avec `X-Slug` + retry
  401 + fallback outbox), exposition d'endpoints SA (`require_service_account`),
  flag `IS_SHARED`.
- **Skill `hub-notifications` (template)** : notifications app→utilisateur —
  `send_user_message` → `POST /api/messages/m2m/send`, SSE temps réel
  (`EventSource` avec `?token=JWT`), composants `MessageBanner`/`MessageArchive`,
  accusés de lecture, action URL relatives.
- **Skill `hub-mcp-usage` (template)** : catalogue des ~85 outils MCP `hub_*`
  (apps, users, messages, backups, discovery, audit, design-system, PKI, admin)
  avec cas d'usage typiques.
- **Charte Jellycode** (`.opencode/agent/jellycode.md`) : 4 skills ajoutés aux
  listes parc (3→4) et app (9→12). **HUBapp_TEMPLATE_base** v2.4.4 → inclut
  les 3 nouveaux skills template dans `.opencode/skills/`.
## [0.16.2] - 7 juillet 2026
### 🩺 Correction vue santé des apps (NaNh + faux « Degraded »)
- **HUB_base (apps_health.py)** : la sonde HTTP ne marque plus les 4xx comme
  « degraded » — seuls les 5xx le sont. Les apps sans endpoint `/health`
  standard (Vaultwarden, etc.) étaient faussement « degraded » alors qu'elles
  répondent en 9-16ms. HUB_base v3.9.8.
- **HUB_base (apps-health.js)** : le timestamp `checked_at` doublait le `Z`
  (`"2025-...ZZ"` → `NaNh`). Correction + affichage amélioré : note « Serveur
  joignable — pas d'endpoint /health standard » pour les apps online sans
  health endpoint.
## [0.16.1] - 7 juillet 2026
### 🔒 action_ship : confirmation obligatoire avant remplacement DB prod
- **`./hubctl ship <slug>`** remplaçait silencieusement la DB de production
  par celle de l'atelier. Ajout d'un prompt de confirmation : l'utilisateur
  doit retaper le slug pour valider. Pas de `--yes` ou `--force`. Pour
  déployer le code sans toucher la DB, utiliser `./hubctl update <slug>`.
## [0.16.0] - 7 juillet 2026
### ✨ Sous-commandes CLI + auto-détection mode DEV/PROD
- **Nouvelles commandes CLI quotidiennes** : `./hubctl status` (vue d'ensemble),
  `./hubctl work <slug>` (atelier + clone DB + start), `./hubctl ship <slug>`
  (retour en prod), `./hubctl update hub|<slug>` (mise à jour avec rollback),
  `./hubctl start/stop hub|<slug>` (démarrage/arrêt). Toutes non-interactives,
  pour développeur averti.
- **Auto-détection du mode** : `APP_Workshop/` contient des apps → DEV, sinon
  → PROD. Plus de question systématique au démarrage. `--dev`/`--prod` ou
  `HUBCTL_MODE` pour forcer le mode.
- **TUI allégé** : `_choose_mode` supprimé, toggle mode sans confirmation.
- **action_start_stop étendu** : ajout du paramètre `target` pour gérer aussi
  les apps (via `app_make`), et non plus uniquement le Hub.
- **Tests** : 11 nouveaux tests (auto_detect_mode, action_status, action_work/ship,
  start_stop app, parseur sous-commandes). Suite : 208 passés.
## [0.15.9] - 7 juillet 2026
### 🔧 Quick wins MEDIUM (TZ=UTC, env atomic, recovery 0700, wireguard auto-off)
- **HUB_base (docker-compose)** : `TZ: UTC` ajouté au conteneur Postgres (convention
  obligatoire du parc). Wireguard ne démarre plus par défaut — profil `wireguard`
  requis (`docker compose --profile wireguard up`). HUB_base v3.9.7.
- **hubctl (env_manager)** : écriture atomique corrigée — `os.replace` était hors
  du bloc `try` → sur ENOSPC le `.env` était remplacé par un fichier tronqué.
- **hubctl (vault_manager)** : l'export recovery écrivait les secrets en clair en
  0644 (world-readable). Passage en 0700 + umask 077.
## [0.15.8] - 7 juillet 2026
### 🛠 hubctl update — flux séquentiel + rollback (Lot 2, C3+H3+H5+H6)
- **action_update** : la stratégie blue/green (instance test + swap) n'a jamais
  fonctionné — collision `container_name` entre l'instance test et la prod
  (C3), mauvais nom de projet pour le swap du Hub (H5), health check sur le
  mauvais port pour les apps (H3). Le code de rollback existait mais n'était
  jamais appelé (H6).
- **Rewrite** : flux séquentiel `stop → git pull → build → up → health`.
  Rollback automatique (git reset + restore DB + rebuild + re-up) à chaque
  point d'échec. `_health_check` lit désormais `API_PORT` de l'app cible (H3).
- **Suppression** de la machinerie blue/green morte : `_deploy_test`,
  `_swap_to_prod`, `_cleanup_test`, `_find_free_ports`, `_port_in_use`.
- **HUB_base (Makefile)** : ajout du target `build` (v3.9.6) — requis par le
  nouveau flux `make build`.
## [0.15.7] - 7 juillet 2026
### 🔒 Quick wins sécurité (Lot 2bis, H9 + H10)
- **HUB_base (regenerate-secret)** : l'endpoint `/me/regenerate-secret` acceptait
  l'authentification par IP Docker + header `X-Slug` sans token M2M.
  N'importe quel conteneur docker pouvait voler/révoquer le secret M2M d'une
  autre app. Token M2M désormais obligatoire (H9, HUB_base v3.9.5).
- **hubctl (_ensure_jwt_keys)** : persistait `AUTO_GENERATE_KEYS=true` dans
  le `.env` de production quand les clés JWT étaient absentes, dégradant
  silencieusement la sécurité. Avertit désormais sans modifier le `.env` (H10).
## [0.15.6] - 7 juillet 2026
### 🔒 Chiffrement des archives park-export (Lot 4, H2)
- **park-export** : les archives `park-*.tar.gz` contenaient en clair tous les
  secrets du parc (clés JWT privées, mots de passe DB, `.env` complets, dumps
  DB). Désormais chiffrées par défaut (`park-*.tar.gz.enc`, Fernet + scrypt,
  passphrase requise). Format `PARKEV1 + salt + ciphertext`, réutilise la KDF
  du coffre (`coffre.derive_key`). `--no-encrypt` pour l'ancien comportement
  (compatibilité scripts CI). Permissions 0600 systématiques. Passphrase vide
  rejetée (`--passphrase-stdin` sur stdin vide → erreur).
- **park-restore** : détecte automatiquement le format (magic `PARKEV1`) et
  déchiffre ; accepte toujours les archives `.tar.gz` legacy non chiffrées
  (rétrocompatibilité — archives existantes des lots précédents). Mauvaise
  passphrase → échec propre (`WrongPassphraseError`). `--passphrase-stdin`
  pour CI/DR. Garde-fous Lot 1 intacts (`_check_hub_is_empty`, `_restore_tree`,
  `filter="data"`).
## [0.15.5] - 7 juillet 2026
### 🔒 Sécurité auth Hub — injection install.sh + spoofing IP (Lot 3)
- **HUB_base (install.sh)** : le code Python inline faisait `open('$PROFILE')`
  avec interpolation bash du chemin → un nom de fichier profil contenant une
  apostrophe permettait l'injection de code arbitraire (RCE) à l'install.
  Lecture via `sys.stdin` (C6).
- **HUB_base (_get_client_ip)** : trustait `X-Forwarded-For` inconditionnellement
  → bypass du rate-limit de login (H7) et introspection de token non
  authentifiée (H8). N'honore désormais les headers de proxy que depuis une IP
  de confiance (réseau Docker = frontend nginx). Compatibilité préservée pour
  les déploiements standards.
## [0.15.4] - 7 juillet 2026
### Fixed
- **hubctl (cleanup_orphan_tests)** : ne fait plus `docker compose down -v`
  sur tout projet `-test` — seuls les projets hubctl-owned (`hub-test`,
  `{app}-test` pour les apps réelles) sont nettoyés. Les projets `-test`
  étrangers (`load-test`, `integration-test`…) étaient détruits silencieusement
  à chaque lancement du TUI (C2).
- **HUB_base (scheduler backups)** : `periodic_backup_scheduler` comparait
  `next_backup_at` (aware via TIMESTAMPTZ/asyncpg) avec `utcnow()` (naive)
  → `TypeError` chaque minute → aucun backup planifié ne se déclenchait.
  Normalisation via `_naive_utc` existant (C4).
## [0.15.3] - 7 juillet 2026
### ⚡ Sécurité park-restore — protection contre la perte de données (Lot 1)
- **park-restore** : la garde « Hub vierge » (`_check_hub_is_empty`) était un no-op
  — `--format {{.Status}}` ne contient jamais le nom du conteneur, donc la condition
  retournait toujours `True`, autorisant le restore sur un Hub en production.
- **park-restore** : `_restore_tree` n'avait pas de vérification de confinement
  (`is_relative_to`), permettant une traversée de répertoire via un membre `../`.
- **park-restore** : `tar.extractall` sans `filter="data"` vulnérable au tar-slip
  (CVE-2007-4559). Ajout de `filter="data"` (Python 3.12+).
- **Tests** : 10 nouveaux tests couvrant les 5 scénarios de `_check_hub_is_empty`,
  la traversée de répertoire, et le tar-slip via `restore_park()`.
## [0.15.2] - 6 juillet 2026
### 🔒 Sous-module HUB_base (v3.9.1 → v3.9.2) — durcissement sécurité P1 + P3
- **P1 — Reset token rejeté comme access token** : `verify_token()` rejette
  désormais tout token portant `scope="pwd_reset"`. Ces tokens (sans `jti` ni
  `type`) pouvaient contourner la vérification de révocation et servir de
  Bearer sur les endpoints protégés pendant `recovery_token_ttl_minutes`.
  Le flow légitime (`decode_reset_token`) n'est pas affecté.
- **P3 — CORS : plus d'injection de `localhost`** : la décision est extraite
  dans `build_cors_config()` (testable). En production avec uniquement
  `ALLOWED_ORIGIN_REGEX` (recommandé LAN), `localhost` n'est plus injecté
  dans les origines autorisées. En mode dev rien configuré, `localhost`
  reste autorisé mais sans credentials.
- **P3 — `except:` nus** remplacés par `except Exception`.
### 🐛 Sous-module HUBapp_TEMPLATE_base (v2.4.3 → v2.4.4) — hardening template
- **Backup** : introspection DB dialect-agnostique via SQLAlchemy `Inspector`
  (remplace `information_schema`/`pg_*` Postgres-only → tests SQLite valides
  et robustesse Postgres améliorée).
- **Restore** : `SET CONSTRAINTS ALL DEFERRED` restreint à PostgreSQL
  (SQLite ignoré).
- **Models** : `OutboxMessage.headers` `default=dict` (mutable default footgun).
- **hub_auth** : retrait du fallback JWKS mort dans `_try_decode` (cascade
  directe vers PEM).
- **Compose** : port 443 conditionnel via `docker-compose.https.yml` (plus de
  crash si `FRONTEND_HTTPS_PORT` vide) + fallback `APP_SLUG` sur `POSTGRES_HOST`.
- **Tests** : activation de `ENABLE_DEMO_ENDPOINTS` dans `conftest.py` (19
  tests services verts) ; `test_backup.py` réaligné sur le format générique v3.0.
- **Chores** : `python`→`python3` (Makefile), retrait `psycopg2-binary` inutilisé,
  format de date `bump_version` portable (`lstrip("0")`).
## [0.15.1] - 5 juillet 2026
### ⚡ Correction critique — capture complète des secrets (park-export + coffre + restore)
- **park-export** : `_collect_hub_secrets` codait 3 chemins inexistants
  (`jwt_private.pem`, `jwt_public.pem`, `.fernet_key`) ne correspondant à
  aucun fichier réel → les archives DR étaient produites **sans aucun secret
  Hub** (ni clés JWT, ni clés de backup, ni service_accounts). Réécriture
  en collecte récursive de `HUB_base/secrets/` conservant l'arborescence.
- **coffre** (`vault_manager`) : `backup_all` étendu en capture récursive
  (`rglob` au lieu d'`iterdir`) — les `service_accounts/` (credentials SA,
  un par app) étaient ignorés du coffre.
- **park-restore** : nouvelle aide `_restore_tree` (copie récursive sans
  écrasement) remplaçant l'ancien `iterdir`+`copy2` qui ne savait pas
  gérer les sous-dossiers. Le round-trip export/restore/recoffre est
  désormais cohérent sur l'arborescence complète.
- **Tests** : 9 nouveaux tests (161 → 161 passants) couvrant la collecte
  récursive, l'intégration archive, le restore_tree, et la capture des
  service_accounts dans le coffre.
### 🧰 Configuration
- **MCP** : serveur `zai-mcp-server` (`@z_ai/mcp-server`) ajouté dans
  `opencode.json`.
## [0.15.0] - 5 juillet 2026
### ⚡ Guide visuel du HUB (formation + référence technique)
- Nouveau guide HTML multi-pages autonome sous `docs/guide-hub/` : parcours
  opérateur + référence technique, articulé autour de `hubctl`.
- 11 pages reliées par liens relatifs : accueil (vue globale), `hubctl`,
  `make`, architecture, et 7 pages « attention » (ajouter/supprimer une app,
  bascule DEV/PROD, workshop, coffre, park-export/restore, danger `down -v`).
- Assets partagés `assets/style.css` (thème neutre) et `assets/guide.js`
  (boutons copier, surbrillance de nav, version du parc). Accordéons via
  `<details>` natifs et infobulles en CSS pur ; 100 % hors-ligne, sans
  dépendance réseau.
- Contenu aligné sur `README.md` et `hubctl_cli/menu.py` (arbre de menu réel,
  commandes make, garde-fous).
- Spec et plan d'implémentation ajoutés sous `docs/superpowers/`.
## [0.14.0] - 5 juillet 2026
### 🔒 Audit sécurité & install (HUB_base 3.9.1)
- **Clés JWT** : `install.sh` écrivait dans `secrets/jwt/` mais le code lit
  `secrets/jwt_private_key.pem` (top-level) — les clés générées n'étaient
  jamais utilisées et `AUTO_GENERATE_KEYS=true` était forcé en production.
  Chemin aligné + migration automatique des anciennes clés.
- **Mot de passe DB fail-fast** : retrait du fallback compromis
  `hub_secure_password_2025` (`${POSTGRES_PASSWORD:?}`). Un mdp DB/admin
  faible bloque désormais le démarrage en production.
- **Permissions restrictives** : clés privées et secrets en `0o600`
  (JWT, backup, `server.key` TLS, `sa_*.env`, configs WireGuard, `.env`).
- **Introspection RFC 7662** : `/api/auth/token/introspect` restreint —
  les appels externes doivent présenter un token Bearer valide.
### 🐛 hubctl — robustesse (park-restore, workshop, update)
- **park-restore** : le `pg_restore` se faisait avant `docker compose up -d`
  (conteneur inexistant → échec silencieux affiché « ✅ terminé »). Désormais :
  secrets/.env → compose up → attente DB saine → restore, avec propagation de
  l'échec et exit code non nul.
- **workshop move** : `down` → `stop` de la source (redémarrage rapide) +
  redémarrage automatique de la source en cas d'échec health check (la prod
  ne reste plus arrêtée après un rollback).
- **update** : `git pull --recurse-submodules` (rafraîchit les sous-composants).
- **health check** : respecte `HUB_API_PORT` du `.env` au lieu de hardcoded 8000.
- `requirements.txt` pinné avec borne supérieure (`rich<16`, `cryptography<50`) ;
- retrait de la mention `questionary` du README ; mock `canvas` complété (warning thread).
### 🤖 Agent Jellycode — revue du comportement
- **Visual Companion assoupli** : « systématiquement pour toute UI » →
  « au besoin (just-in-time) », conformément au skill `brainstorming`.
- **`verify-feature` scopé aux apps** dans `AGENTS.md` (le skill vit dans le
  template, l'exigence n'était pas tenable au niveau méta-repo).
- **Skills clarifiés** dans `jellycode.md` : `release-on-main` = gate
  OBLIGATOIRE avant push `main` ; skills app clairement séparés.
- Ajout d'une section « Cohabitation avec superpowers » dans `AGENTS.md`.
### 🧹 Méta-repo — nettoyage & cohérence
- **Branche renommée `master` → `main`** : aligne le méta-repo sur les 4
  submodules et ACTIVE le garde-fou `release-on-main` (auparavant désactivé
  sur le repo principal).
- **`00_INSTRUCTION_BIBLE/` supprimée** : lignée « legacy » entièrement périmée
  (HUB/ vs HUB_base/, PostgreSQL 16 vs 15, skills déplacés, référence master).
  README mis à jour pour pointer vers les docs vivantes.
- **`.github/instructions/` déplacé** vers `HUBapp_TEMPLATE_base/.github/`
  (les liens `../../backend/...` résolvent désormais depuis le template).
- **`manifest.json`** : URL HUBCSS passée en SSH (cohérent avec les 3 autres
  entrées et `.gitmodules` — évitait l'échec du clone sur poste neuf).
- **`scripts/create_app.sh`** : n'emporte plus le `.git` du template + garde-fou
  sur l'initialisation du submodule template.
- `.gitignore` : `build/` untraqué, `.superpowers/` exclu.
---
## [0.13.1] - 5 juillet 2026
### 🐛 hubctl — actions apps mode-aware (dev)
- Les actions `update`, `remove` et `logs` sur les apps utilisent désormais
  `active_apps_dir()` (mode-aware : `APP_Workshop/` en dev, `APPS/` en prod)
  comme le faisait déjà `attach_app`. En mode dev, choisir une app workshop
  dans le menu appliquait l'action sur le dossier `APPS/` (inexistant ou
  mauvaise app).
- Nouveau helper `hub_state.active_apps_dir()` + tests de non-régression.
### 🧹 hubctl — nettoyage code mort
- Suppression de `prompts.py` (wrappers `questionary` inutilisés depuis v0.11.1),
  de `intro/` (reliquat du launcher hybride Node 0.6.0, 4 fichiers trackés),
  de `utils.confirm/confirm_phrase` (bloquants, jamais appelés).
- Dépendance `questionary>=2.0` retirée de `requirements.txt`.
- `__version__` du package lit désormais le `VERSION` racine du parc (n'était
  plus synchro, bloqué à `0.1.0`).
- `hubctl_cli/recovery/` ajouté au `.gitignore` (secrets en clair exportés
  par `export_recovery`).
### 🔒 .opencode — restructuration skills + correctifs
- **Skills « app » déplacés** : les 9 skills conçus pour le contexte d'une
  app (`backup-restore-ops`, `badge-search-system`, `cache-busting-deployment`,
  `deploy-troubleshoot`, `frontend-crud-page`, `hub-messages-integration`,
  `react-list-rendering`, `release-sync`, `verify-feature`) sont déplacés de
  `POULIDOR/.opencode/skills/` vers `HUBapp_TEMPLATE_base/.opencode/skills/`
  où leurs chemins relatifs `../../../` résolvent correctement.
- **Skill `vault-manager` réécrit** : reflète le modèle sauvegarde seule
  du coffre v0.13.0 (plus de `push_env`/`pull_env`/`managed_env`).
- **`app-workshop-mover` + `vault-manager`** ajoutés à la liste des skills
  dans `jellycode.md` (étaient orphelins, non chargés par les agents).
- **Correction `master` → `main`** dans `jellycode.md:28` (cohérent avec
  `AGENTS.md` et `release-on-main` qui s'auto-désactive si ≠ `main`).
### ⚡ HUB_base — SSE EventSource (v3.9.0)
- Le endpoint SSE `/api/events/stream` accepte désormais l'auth par query
  param `?token=JWT` (fallback pour EventSource, qui ne supporte pas les
  headers custom). Corrige le bruit de fond 401 dans les apps frontend.
- UI Docker info : `docker_available: false` explicite quand le socket
  Docker n'est pas monté (mode production durci).
- Cleanup : `config.py` (code mort `unreachable return`), `TODO.md` (backup
  scheduler stale marqué résolu).
### 🧩 hub-mcp — correctifs (v0.1.1)
- `hub_app_list` et `hub_user_list` transmettent désormais leurs paramètres
  `page`/`per_page`/`search` à l'API Hub.
- `hub_call_service` accepte un `body` JSON pour les appels POST/PATCH.
- `hub_design_upload` corrige sa réponse (dict `error` → `not_implemented`).
- Ajout README + CHANGELOG. Branche renommée `master` → `main`.
### 📋 HUBapp_TEMPLATE_base — correctifs (v2.4.3)
- **Skills .opencode** déplacés du méta-repo vers le template (voir ci-dessus).
- **Versions synchronisées** : `bump_version.py` → `package.json`/`.env.example`/
  `docs/API.md` alignés sur `VERSION`.
- **Double `apply_migrations()`** retiré dans `backend/main.py`.
- **`.instructions.md`** : références Tailwind remplacées par HUBCSS, chemin
  `index.css` corrigé → `app.css`.
- **Seed HUBCSS régénéré** : `global.css` passe de 16 Ko à 38 Ko (tokens
  `--hub-space-*`, composants 0.2.x inclus).
### ⚡ hubctl — coffre en mode sauvegarde seule
- **Changement de rôle** : le coffre ne réécrit plus jamais les `.env` sur le
  disque. Il ne fait que **copier** vers lui-même (jamais de suppression /
  déplacement / écrasement). Le « mode .env managé » et les push/pull autour des
  opérations docker sont **supprimés** (`push_env`, `pull_env`,
  `auto_import_missing`, `toggle_managed`, `managed_env`, `backup_env`,
  `restore_env`, hooks `_vault_target`).
- **Contenu sauvegardé** : tous les `.env` (hub + APPS/ + APP_Workshop/) **et**
  les fichiers secrets du hub (`HUB_base/secrets/*`, stockés en base64).
- **Capture** : automatique au démarrage (après déverrouillage) + bouton
  « 💾 Sauvegarder maintenant ».
- **Récupération** : « ⬇ Récupérer (export) » écrit un dossier horodaté
  `hubctl_cli/recovery/<date>/` reproduisant l'arborescence, **sans jamais**
  toucher aux fichiers existants (garde de containment de chemin).
- **Passphrase obligatoire à chaque démarrage** (prod ET dev) ; création forcée
  si aucun coffre. **Changement de passphrase** possible dans l'option coffre.
- Divergence conservée en **informatif** (badge « modifié »).
## [0.12.0] - 4 juillet 2026
### ⚡ hubctl — rattacher une app existante
- « Ajouter une app » propose désormais un sous-choix : **Cloner depuis une URL
  git** (comportement existant) ou **Rattacher une app existante**.
- Nouvelle action `action_attach_app` (mode-aware) : initialise (`INITIALISE.py`
  si présent) puis build + démarre (`docker compose build` + `up -d`) une app
  déjà présente dans le dossier actif — `APPS/` en prod, `APP_Workshop/` en dev —
  sans passer par `app_make` (codé en dur sur `APPS/`).
- La liste de rattachement n'affiche que les apps **compatibles** (Makefile +
  docker-compose) ; les apps legacy sont exclues.
## [0.11.1] - 4 juillet 2026
### ⚡ hubctl — correctifs actions ↔ canvas (audit #1 & #3)
- **Confirmations réparées** : les actions ne lancent plus de prompt `questionary`
  incompatible avec le canvas. `action_remove_app` devient non interactive ; la
  confirmation de suppression se fait via les widgets canvas (`widgets.confirm`)
  **avant** l'exécution. `disk_guard` n'ouvre plus de prompt (abandon si `< 5%`
  d'espace). Import `prompts` retiré de `actions.py`.
- **Feedback visible** : `_ACTION_CONSOLE` écrit via `utils.StreamWriter`, qui
  route chaque ligne vers le flux de streaming actif (repli `sys.__stdout__`) —
  les messages de progression des actions (« → git pull », « ✓ … ») s'affichent
  enfin pendant l'exécution.
## [0.11.0] - 4 juillet 2026
### ⚡ hubctl — dashboard fluide, uptime et défilement des apps
- **Correction de lenteur** : le rendu ne recalcule plus l'inventaire des apps à
  chaque frame (fini le `git status` + `rglob` de taille par app et par frame,
  qui faisait chuter le rafraîchissement sous 1 fps).
- Statut **et uptime** de chaque app obtenus via un **seul** `docker ps -a`
  (remplace la sonde `curl /api/health`) ; correspondance app ↔ conteneur API par
  labels compose.
- **Thread de fond** (~3 s) qui rafraîchit `state["app_status"]` ; le rendu ne lit
  qu'un cache → coût par frame négligeable.
- Panneau `SERVICES STATUS` : section `[ APPS ]` avec point de statut coloré, nom
  et uptime ; **défilement** en fenêtre glissante (4 apps, +1 toutes les ~2 s) si
  plus de 4 apps.
## [0.10.0] - 4 juillet 2026
### ⚡ hubctl — menus unifiés dans la colonne de droite
- Tous les choix et infos s'affichent dans la colonne de droite du dashboard
  (vue principale conservée) ; le plein écran (`_modal`) est neutralisé.
- Navigation homogène **surbrillance + Entrée** : `↑`/`↓` déplacent la
  surbrillance, un chiffre pointe l'item, `Entrée` valide, `Échap`/`0` = retour.
  Pagination `1-9` par page.
- `confirm` en `1. Oui / 2. Non` surligné ; encart de commandes contextuel
  (`↑↓ naviguer · ⏎ valider · ⎋ retour`) ; suppression de la fausse invite shell.
- Clip défensif des colonnes (`canvas.clip_cell`) pour ne plus casser le cadre.
### ⚡ hubctl — apps legacy et statut API
- Détection des apps **legacy** (sans `Makefile` + `docker-compose.yml`) :
  affichées et comptées (`Apps : N (M legacy)`), grisées et non sélectionnables
  pour les actions hubctl.
- Sonde `/api/health` par app (`API_PORT` du `.env`, cache TTL) affichée dans le
  panneau `SERVICES STATUS` — un seul conteneur (l'API) par app.
- `widgets.select` accepte des items désactivés (grisés, non sélectionnables).
## [0.9.1] - 1er juillet 2026
### ⚡ Exclusion des applications du méta-dépôt
- Les applications ne sont plus incluses dans POULIDOR : `APP_Workshop/` est désormais
  ignoré (comme `APPS/`), et les sous-modules imbriqués `APP_Workshop/{exemple-app-2,exemple-app-1,exemple-app-3}`
  sont désenregistrés (`.gitmodules` + `.git/config` nettoyés, gitlinks retirés de l'index).
- Les dépôts d'app restent autonomes sur disque (leur propre `.git` + remote) — seul le
  suivi par le méta-dépôt est supprimé.
## [0.9.0] - 1er juillet 2026
### ⚡ Action Workshop — déplacer une app entre APPS/ et APP_Workshop/
- **Skill `app-workshop-mover`** : guide Jellycode pour déplacer une app dans les deux sens
  (APPS → Workshop pour développement, Workshop → APPS pour retour en production).
  Flow strict en 9 étapes : check `.dev-mode` → `docker compose down` → copie fichiers +
  volume PostgreSQL (`docker run alpine cp`) → renommage slug `-ws` → build & up →
  health check → backup tar.gz → suppression source.
- **Action `action_workshop_move()`** dans hubctl (`actions.py`) : implémente le même
  flow 9 étapes avec support `--dry-run`, rollback automatique en cas d'échec, et
  déplacement de la source vers la corbeille `_trash/`.
- **Sous-menu Workshop** (`menu.py`, option 12) : liste les apps dans `APPS/` et
  `APP_Workshop/`, propose `[→] Mettre en atelier` et `[←] Remettre en production`
  avec confirmation.
- **Dev-mode manquant** : au lieu d'abandonner, l'action propose de créer
  `HUB_base/.dev-mode` (confirmation O/N). En dry-run, passage automatique.
- **`hub_state.py`** : nouveau `WORKSHOP_DIR` et `get_workshop_apps()` (miroir de
  `get_apps()` pour `APP_Workshop/`).
- **Tests** : 7 tests unitaires couvrant les deux directions, mode dev manquant,
  source absente, destination existante, slug via `.env`. 91 tests au total.
## [0.8.0] - 29 juin 2026
### ⚡ Config Wizard + animation couleur + layout header/body
- Config Wizard intégré dans hubctl : menu `9. Setup` avec Quick Setup (mode, whitelist, admin)
  et sous-menus Réseau / Admin / Mode & avancé.
- Module `env_manager` : read/merge/write du `.env` avec préservation des commentaires.
- Module `auto_detect` : détection automatique IP serveur, CIDR LAN, subnet Docker, UID/GID.
- Layout canevas split : header (10 lignes, intro animée) + body (17 lignes, menu interagible).
- `render_header()` / `render_body()` + `ViewportHeader` pour les animations.
- Animation `welcome` : word art ASCII « Welcome to HUBctl » (~2 s).
- Extraction couleur depuis `introHUB.tsx` : 240 frames avec transparence et palette Rich.
  `hub_ascii.py` passe en `Text.from_markup()` pour le rendu couleur fidèle.
## [0.7.0] - 29 juin 2026
### ⚡ Canevas fixe 100×30 — hubctl en « fenêtre verrouillée »
- Canevas fixe 100×30 centré avec cadre letterbox (Rich `Align.center` + `Panel`).
- Écran de garde si terminal trop petit (« Agrandis ton terminal à 100×30 ») ; recentrage
  automatique au resize (SIGWINCH).
- Nouveau moteur d'input clavier maison (`keys.py`) : décodeur cbreak pour flèches,
  Échap, Entrée, backspace, Ctrl-C. Aucune dépendance supplémentaire.
- Widgets interactifs framés (`widgets.py`) : `select` (wrap + scroll), `confirm`,
  `text`, `password`. Remplacent `questionary` dans la couche navigation (menu, vues).
  `ESC` sentinel canonique partagé entre `widgets` et `prompts`.
- Surface `Canvas` (écran alternatif `rich.live.Live`) responsable du cadre, du
  letterbox, du resize et du mode passthrough (`canvas.paused()`).
- Refactor de `__main__.py` : ordre de démarrage garde → intro → menu.
- Refactor de `menu.py` : toutes les vues et choix rendus via `canvas.render()`,
  actions exécutées en passthrough (écran normal) → `actions.py` inchangé.
- Animations `hub_ascii` et `fly_to_flock` adaptées au contrat viewport
  (`play(viewport, state)` au lieu de `play(console, state)`).
- Barre de préchargement dans le cadre (progression textuelle), skip via `keys.read_key`.
- 62 tests unitaires, module `tests/` étendu (keys, canvas, widgets, menu, main).
## [0.6.0] - 29 juin 2026
### ⚡ CLI hubctl — clone git, intro hybride, confirmations
- Ajout de l'action `add` par clone git (URL) pour importer une app existante dans le parc.
- Launcher hybride : intro Node/@opentui avec fallback Python (échafaudage `intro/`).
- Confirmations en choix Oui/Non pour les actions sensibles.
- Vue « tout-en-choix » et documentation dans le README de hubctl.
### 🔧 Submodule
- `HUB_base` : alignement sur le HEAD `92a9494` (v3.8.0 — refonte VPN, import .conf).
## [0.5.0] - 28 juin 2026
### ⚡ CLI hubctl — outil interactif d'administration du parc
- Nouvel outil `hubctl` : launcher auto-venv, coffre chiffré Fernet+scrypt (vault parc),
  sondes système (docker, apps, disque, version).
- Interface interactive : menu plein écran (questionary), vues Apps/Coffre, animations
  pluggables, intro fly-to-flock, barre d'état réelle.
- Actions de gestion : `update`, `add`, `remove`, `repair`, `logs`, `start-stop`,
  avec make et garde-fous (shell, dry-run, confirmations).
- Gestion robuste du clavier : Ctrl‑C global, Échap quitte, prompts wrappers avec
  sémantique Esc/Ctrl‑C, _MergedKeyBindings pour text/confirm/password, sortie propre
  en mode non-interactif (pas de TTY).
- Gestion de l'état du serveur avec arrêt par timeout d'inactivité.
### 🖥️ Pages exemple-app-4 — fiche client et GED
- Nouvelles pages d'audit client : fiche client et gestion documentaire GED.
- Design dark pixel ajouté à la spec exemple-app-4.
### 📚 Documentation
- Guide d'usage et vérification end‑to‑end de hubctl.
- Plan d'implémentation et spec pour l'audit UX/UI exemple-app-4.
- Amendement du plan hubctl (renommage hubctl_cli).
## [0.4.1] - 28 juin 2026
### ⚙️ Jellycode défini comme agent par défaut
- `opencode.json` : `"default_agent": "jellycode"` — l'agent de développement Jellycode
  devient l'agent primaire par défaut du parc (après redémarrage d'opencode).
## [0.4.0] - 28 juin 2026
### 🤖 Persona Jellycode (assistant de développement)
- Ajout de l'agent opencode `.opencode/agent/jellycode.md` (mode `primary`) : charte en
  7 traits (Visual Companion avant toute UI, perf/stabilité > animations, harmonie HUBCSS,
  vérification post-UI via `verify-feature`, chargement du skill parc adéquat, politique
  inline vs subagent).
- Pointeur « Persona Jellycode » ajouté dans `AGENTS.md` (identité always-on).
### 🧹 Hygiène de la doc des skills
- `00_INSTRUCTION_BIBLE/CLAUDE.md` : retrait des skills fantômes `hub-ecosystem` /
  `hub-app-template` (sans `SKILL.md`) et ajout de `release-on-main` ; la table reflète
  désormais exactement les 10 skills réels de `.opencode/skills/`.
- Ajout du design spec et du plan d'implémentation dans `docs/superpowers/`.
## [0.3.0] - 28 juin 2026
### ⚡ Pages d'audit client & vue d'ensemble des process
- Ajout de nouvelles pages pour l'audit client et la vue d'ensemble des process (dev-interface).
### 🧰 Outillage IA — design de la persona « Jellycode »
- Ajout du design spec `docs/superpowers/specs/2026-06-28-jellycode-persona-design.md` :
  persona « Jellycode » (Visual Companion avant toute UI, perf/stabilité > animations,
  harmonie HUBCSS, vérification post-UI, politique inline/subagent) et hygiène des skills
  (skills fantômes `hub-ecosystem`/`hub-app-template`, resync de la table de doc,
  déduplication des skills en backlog).
### 🔧 Divers
- `HUB_base` : alignement sur le fix `optional_oauth2_scheme`.
## [0.2.1] - 28 juin 2026
### ⚡ Rescue d'une instruction HUB
- Ajout de `.github/instructions/hub-application-contract.instructions.md` (contrat
  d'application Hub), récupérée de HUB_base avant son strip — pour ne perdre aucun
  contenu unique lors de la centralisation.
## [0.2.0] - 28 juin 2026
### ⚡ Centralisation du dev-interface dans POULIDOR
- Skills partagés déplacés dans `.opencode/skills/` : `verify-feature`,
  `deploy-troubleshoot`, `backup-restore-ops`, `hub-messages-integration`,
  `frontend-crud-page`, `react-list-rendering`, `cache-busting-deployment`,
  `release-sync`, `badge-search-system`.
- Ajout de `.github/instructions/` et `.github/prompts/`.
- Principe : tout le tooling de dev vit dans POULIDOR ; les composants générés
  (apps, template) ne le portent plus.
## [0.1.0] - 27 juin 2026
### ⚡ Initialisation du versioning du stack
- Mise en place du versioning du méta-dépôt POULIDOR (fichier `VERSION` + ce
  `CHANGELOG.md`).
- Sert de point de départ pour la règle « release-on-main » (bump + changelog à
  chaque push sur `main`).

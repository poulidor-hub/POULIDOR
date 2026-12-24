# Documentation POULIDOR — index des documents suivis

Index de tout ce que le méta-dépôt suit sous `docs/` : **une ligne par fichier suivi**, son
chemin et son objet, groupés par thème. Seuls les fichiers suivis figurent ici — ni les plans et
spécifications de travail (sous-dossier `superpowers` de `docs/`, ignoré par git), ni les brouillons
non suivis. Les guides embarqués dans chaque composant (`HUB_base/docs/`, gabarit, hubctl) ont leur
propre documentation et ne sont pas repris.

> **Maintenance** : un document ajouté ou retiré, une ligne ajoutée ou retirée. Contrôle — les deux
> listes doivent être identiques :
>
> ```bash
> git ls-files docs | sort
> grep -oE 'docs/[A-Za-z0-9._/-]+[A-Za-z0-9]' docs/README.md | sort -u
> ```

## Par où commencer

| Besoin | Document |
|---|---|
| Comprendre le parc et le Hub | [Présentation](guide-hub/presentation.html), [Architecture](guide-hub/architecture.html) |
| Installer un déploiement | [Installer le Hub](guide-hub/installation.html) |
| Mettre à jour | [Mise à jour du parc](ops/mise-a-jour.md) |
| Exploiter au quotidien (CLI, ateliers, coffre, sauvegardes) | [Guide du HUB — hubctl, make, pages « attention »](guide-hub/index.html) |
| Développer une application | [Guide de développement des applications](guide-developpement-template.md) |
| Travailler sur un parc complet en local | [Cheatsheet dev — banc de test](cheatsheet-dev-banc.md) |
| Dimensionner un serveur, comparer les templates | [Rapport de benchmarks](performance/RAPPORT-BENCHMARKS-POULIDOR-2026-11.md) |

## Guides transverses (racine de `docs/`)

| Chemin | Objet |
|---|---|
| [`docs/README.md`](README.md) | Cet index : chemin et objet de chaque document suivi, par thème. |
| [`docs/guide-developpement-template.md`](guide-developpement-template.md) | Guide de développement des applications : référence centrale pour créer, développer et maintenir une app HUB basée sur le gabarit (architecture et flux, cycle de vie d'une app, conventions backend, base de données, ajout d'une feature de A à Z). |
| [`docs/cheatsheet-dev-banc.md`](cheatsheet-dev-banc.md) | Cheatsheet dev : faire tourner un parc complet en local (Hub + apps + ateliers) — installer ou réinstaller le banc, itérer sur le code du Hub, réinitialiser avec `scripts/banc/`, comptes et tokens de test, M2M, debug rapide. |
| [`docs/DOCKER-MAINTENANCE.md`](DOCKER-MAINTENANCE.md) | Entretien Docker du parc par `scripts/parc-docker-maintenance.sh` : build cache, images inutilisées, volumes orphelins ; classification des volumes, sécurités, cron suggéré. |
| [`docs/IA_RESSOURCES.md`](IA_RESSOURCES.md) | Ressources IA du parc : la règle « aucune app n'embarque sa propre IA » et le registre des services partagés (qui fait quoi, nommage) ; décision du 21/12/2026. |
| [`docs/hub-mcp-profils.md`](hub-mcp-profils.md) | Profils hub-mcp (`everyday` / `support` / `full`) : filtrage des outils côté serveur MCP, comment basculer, conséquences côté Hub, limites. |
| [`docs/debug-agent.md`](debug-agent.md) | Agent de debug IA local (Ollama) : installation, utilisation, désactivation, outils, sécurité. Non encore déployé. |
| [`docs/notice-coffre-hubctl.md`](notice-coffre-hubctl.md) | Notice du coffre hubctl piloté depuis l'interface HUB : architecture, activation du service, usage quotidien, ce qui reste en CLI, sécurité. |
| [`docs/runbook-portage-socle-jsonb.md`](runbook-portage-socle-jsonb.md) | Runbook : porter le correctif socle v2.23.4 (jsonb/asyncpg) dans une application — TDD, `release-on-main`, déploiement, vérification fonctionnelle. |
| [`docs/visualDev_guide.html`](visualDev_guide.html) | Guide visuel détaillé du parc POULIDOR et de son architecture. |

## Exploitation — `ops/`

| Chemin | Objet |
|---|---|
| [`docs/ops/mise-a-jour.md`](ops/mise-a-jour.md) | Mise à jour du parc : la routine officielle — routine par serveur, rôles, sémantique d'`update hub`, apps par le moteur (rebuild d'une app compris), centre de mises à jour de l'interface Hub, migration des stations, réécriture d'historique, réparation d'une fiche, gardes de version, publication sur le canal public. |

## Guide du HUB — guide technique intégré (`guide-hub/`)

Treize pages HTML reliées entre elles, ouvrables directement dans un navigateur.

| Chemin | Objet |
|---|---|
| [`docs/guide-hub/index.html`](guide-hub/index.html) | Accueil du guide : « Bienvenue dans le guide du HUB POULIDOR ». |
| [`docs/guide-hub/presentation.html`](guide-hub/presentation.html) | Le HUB POULIDOR en un coup d'œil : portail, connexion unique, administration, coffre, ateliers, santé des apps, audit — avec captures. |
| [`docs/guide-hub/installation.html`](guide-hub/installation.html) | Installer le Hub sur votre serveur. |
| [`docs/guide-hub/architecture.html`](guide-hub/architecture.html) | Architecture du parc. |
| [`docs/guide-hub/hubctl.html`](guide-hub/hubctl.html) | Prendre en main `hubctl`. |
| [`docs/guide-hub/make.html`](guide-hub/make.html) | Les commandes `make`. |
| [`docs/guide-hub/attention-ajouter-app.html`](guide-hub/attention-ajouter-app.html) | Ajouter une application. |
| [`docs/guide-hub/attention-suppression-app.html`](guide-hub/attention-suppression-app.html) | Supprimer une application. |
| [`docs/guide-hub/attention-workshop.html`](guide-hub/attention-workshop.html) | Atelier (workshop) : tester sans risque. |
| [`docs/guide-hub/attention-bascule-dev-prod.html`](guide-hub/attention-bascule-dev-prod.html) | Modes DEV et PROD. |
| [`docs/guide-hub/attention-coffre.html`](guide-hub/attention-coffre.html) | Coffre : les secrets chiffrés. |
| [`docs/guide-hub/attention-park.html`](guide-hub/attention-park.html) | Export / restore : l'archive du parc. |
| [`docs/guide-hub/attention-danger-downv.html`](guide-hub/attention-danger-downv.html) | La commande à ne jamais lancer (`down -v`). |
| [`docs/guide-hub/assets/guide.js`](guide-hub/assets/guide.js) | Script commun des treize pages : boutons de copie des blocs de code, page courante mise en évidence dans la navigation, affichage du numéro de version du parc (resynchronisé par `scripts/sync-parc-version.sh`). |
| [`docs/guide-hub/assets/style.css`](guide-hub/assets/style.css) | Feuille de style commune des treize pages. |

### Captures de la page Présentation (`guide-hub/assets/screenshots/`)

| Chemin | Objet |
|---|---|
| [`docs/guide-hub/assets/screenshots/portail-apps.jpg`](guide-hub/assets/screenshots/portail-apps.jpg) | Portail du Hub : catalogue « Mes Applications », recherche et filtres Prod / Atelier. |
| [`docs/guide-hub/assets/screenshots/login.jpg`](guide-hub/assets/screenshots/login.jpg) | Page de connexion du Hub. |
| [`docs/guide-hub/assets/screenshots/coffre.jpg`](guide-hub/assets/screenshots/coffre.jpg) | Coffre hubctl : statut, contenu, réplication PRA, divergences apps. |
| [`docs/guide-hub/assets/screenshots/ateliers.jpg`](guide-hub/assets/screenshots/ateliers.jpg) | Vue Ateliers de l'administration : clones, ports, état des conteneurs. |
| [`docs/guide-hub/assets/screenshots/admin-apps.jpg`](guide-hub/assets/screenshots/admin-apps.jpg) | Administration › Applications : liste des applications, version, état, filtres. |
| [`docs/guide-hub/assets/screenshots/sante-apps.jpg`](guide-hub/assets/screenshots/sante-apps.jpg) | Santé des Applications : cartes par application (statut, latence, uptime). |
| [`docs/guide-hub/assets/screenshots/admin-config.jpg`](guide-hub/assets/screenshots/admin-config.jpg) | Accueil de l'administration : cockpit système et outils regroupés par thème. |
| [`docs/guide-hub/assets/screenshots/audit.jpg`](guide-hub/assets/screenshots/audit.jpg) | Page Audit : KPIs sessions et erreurs, heatmap d'activité, alertes. |

## Performance et benchmarks (`performance/`)

| Chemin | Objet |
|---|---|
| [`docs/performance/RAPPORT-BENCHMARKS-POULIDOR-2026-11.md`](performance/RAPPORT-BENCHMARKS-POULIDOR-2026-11.md) | Rapport de synthèse de la campagne de novembre 2026 : performances des templates, installation, PRA/backup, charge du Hub (synthèse, chiffres clés, méthodologie). |
| [`docs/performance/RAPPORT-BENCHMARKS-POULIDOR-2026-11.html`](performance/RAPPORT-BENCHMARKS-POULIDOR-2026-11.html) | Le même rapport, en HTML. |
| [`docs/performance/bench-rust-vs-python-2026-11-16.md`](performance/bench-rust-vs-python-2026-11-16.md) | Rust vs Python : deux applications générées par le gabarit comparées (socle FastAPI contre backend Rust) — calibration des workers, saturation, latence, recommandations. |
| [`docs/performance/bench-hub-charge-2026-11-16.md`](performance/bench-hub-charge-2026-11-16.md) | Charge du Hub et dimensionnement des serveurs : logins, sessions authentifiées, connexions SSE, rampe mixte, table de dimensionnement. |
| [`docs/performance/bench-install-pra-2026-11-16.md`](performance/bench-install-pra-2026-11-16.md) | Installation, PRA et backup : sauvegarde et restauration d'app, coffre Hub, installation fraîche, restauration PRA, création d'app de bout en bout. |
| [`docs/performance/bench-ged-2026-11-23.md`](performance/bench-ged-2026-11-23.md) | Benchmark d'une application de GED v0.4.0 (backend Rust) : validation en usage normal, stress et limites, découvertes, reproductibilité. |

### Graphiques (`performance/img/`)

| Chemin | Objet |
|---|---|
| [`docs/performance/img/hub-auth.png`](performance/img/hub-auth.png) | Sessions authentifiées — utilisé par le benchmark de charge du Hub. |
| [`docs/performance/img/hub-sse.png`](performance/img/hub-sse.png) | Connexions SSE — utilisé par le benchmark de charge du Hub. |
| [`docs/performance/img/hub-knee.png`](performance/img/hub-knee.png) | Rampe mixte — utilisé par le benchmark de charge du Hub et le rapport de synthèse. |
| [`docs/performance/img/workers.png`](performance/img/workers.png) | Calibration des workers — utilisé par le benchmark Rust vs Python. |
| [`docs/performance/img/saturation.png`](performance/img/saturation.png) | Saturation — utilisé par le benchmark Rust vs Python et le rapport de synthèse. |
| [`docs/performance/img/latence.png`](performance/img/latence.png) | Latence — utilisé par le benchmark Rust vs Python. |

## Captures du README racine (`screenshots/`)

| Chemin | Objet |
|---|---|
| [`docs/screenshots/hub-admin-cockpit.png`](screenshots/hub-admin-cockpit.png) | Cockpit d'administration : parc, VPN, OIDC, sauvegardes. |
| [`docs/screenshots/hub-admin-maj.png`](screenshots/hub-admin-maj.png) | Mises à jour du parc depuis l'interface Hub. |
| [`docs/screenshots/hub-sessions.png`](screenshots/hub-sessions.png) | Sessions actives : vue sécurité, déconnexion forcée. |
| [`docs/screenshots/hubcss-design-system.png`](screenshots/hubcss-design-system.png) | Design system HUBCSS : thèmes clair et sombre. |
| [`docs/screenshots/hub-guide-doc.png`](screenshots/hub-guide-doc.png) | Guide technique intégré : hubctl, architecture, ateliers. |
| [`docs/screenshots/social-preview-org.png`](screenshots/social-preview-org.png) | Image d'aperçu social de l'organisation (vitrine) ; sert hors dépôt, non affichée dans le README. |

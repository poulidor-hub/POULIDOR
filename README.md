# POULIDOR — parc d'applications branchées sur un Hub d'authentification self-hosted

**Canal stable public : [`poulidor-hub`](https://github.com/poulidor-hub)** — ce méta-dépôt
et ses sous-modules sont publiés ici ; installer uniquement depuis la commande ci-dessous.
Toute autre source n'est pas un canal de référence (une seule source = incidents
reproductibles).

POULIDOR est un petit parc d'applications métier organisé autour d'un **Hub
d'authentification auto-hébergé** : SSO par tokens JWT signés RS256, PKI interne,
registre des applications, messagerie inter-apps, sauvegardes — l'alternative légère
et maîtrisée à Keycloak/Authentik, pensée pour une exploitation simple sur un serveur
unique.

Le parc se compose de sept dépôts, publiés ici en open source (AGPLv3 pour le cœur,
la CLI et hub-mcp ; MIT pour le gabarit et le design system) :

| Dépôt | Rôle | Version |
|-------|------|---------|
| [`HUB`](https://github.com/poulidor-hub/HUB) | Le Hub : SSO, PKI, registre des apps, messagerie, sauvegardes, WireGuard | ![version](https://img.shields.io/badge/version-3.135.1-blue) |
| [`HUBsocle`](https://github.com/poulidor-hub/HUBsocle) | Socle versionné des applications (API fine branchée sur le Hub) | ![version](https://img.shields.io/badge/version-2.48.1-blue) |
| [`HUBapp-template`](https://github.com/poulidor-hub/HUBapp-template) | Gabarit d'application branchée sur le Hub (FastAPI + React) | ![version](https://img.shields.io/badge/version-2.41.0-blue) |
| [`HUBCSS`](https://github.com/poulidor-hub/HUBCSS) | Design system CSS/JS servi aux applications | ![version](https://img.shields.io/badge/version-0.3.8-blue) |
| [`hubctl`](https://github.com/poulidor-hub/hubctl) | CLI d'administration du parc (init, update, rollback, ateliers, coffre) | ![version](https://img.shields.io/badge/version-0.34.1-blue) |
| [`hub-mcp`](https://github.com/poulidor-hub/hub-mcp) | Serveur MCP pour piloter le Hub depuis un assistant IA (66 outils) | ![version](https://img.shields.io/badge/version-0.16.5-blue) |
| **POULIDOR** (ce dépôt) | Méta-dépôt : documentation, runbooks, scripts transverses | ![version](https://img.shields.io/badge/version-0.103.12-blue) |

---

## Aperçu

Le Hub au centre, les applications autour — de la connexion au pilotage du parc :

| | |
|---|---|
| ![Connexion SSO du Hub](docs/screenshots/hub-login.jpg) | ![Portail « Mes Applications »](docs/screenshots/hub-portail-apps.jpg) |
| *Connexion SSO — tokens JWT RS256, PKI interne* | *Portail « Mes Applications » : apps autorisées, favoris, rôles* |
| ![Cockpit d'administration](docs/screenshots/hub-admin-cockpit.png) | ![Mises à jour du parc](docs/screenshots/hub-admin-maj.png) |
| *Cockpit d'administration : parc, VPN, OIDC, sauvegardes* | *Mises à jour : Hub, socle et 38 apps du parc, un clic* |
| ![Sessions actives](docs/screenshots/hub-sessions.png) | ![Design system](docs/screenshots/hubcss-design-system.png) |
| *Sessions actives : vue sécurité, déconnexion forcée* | *Design system HUBCSS : thèmes clair/sombre servis aux apps* |

> Captures : connexion et portail issus d'une installation de zéro reproductible par
> les mainteneurs : `scripts/test-fresh-install.sh` (VM Debian 12 éphémère, 22
> vérifications, 23 avec `--branch`) ; les vues d'administration proviennent d'un
> parc en production (données anonymisées).

## Installer un déploiement complet

Un déploiement POULIDOR = ce méta-dépôt (avec ses sous-modules) + vos applications
dans `APPS/` (hors git). Prérequis : un serveur Linux Debian/Ubuntu avec 2 Go de RAM —
l'installateur installe Docker, génère la configuration (`HUB_base/.env`, secrets, mot de
passe admin) et démarre le Hub. Installation validée de zéro sur VM Debian 12 (4 Go, 2 vCPU).

```bash
# 1) cloner le méta et ses composants
git clone --recurse-submodules https://github.com/poulidor-hub/POULIDOR.git
cd POULIDOR

# 2) installer le Hub (Docker compris) — idempotent, relançable sans risque
#    (le runner CI GitHub est en option : sudo ./install.sh --runner)
sudo ./install.sh

# 3) nommer la source officielle « upstream » (lecture seule)
git remote rename origin upstream

# 4) (recommandé) garder votre propre dépôt privé comme « origin »
git remote add origin git@<votre-git>:<votre-org>/POULIDOR.git
git push -u origin main

# 5) vos applications (hors git)
mkdir -p APPS

# 6) vérifier (ℹ = information, ✗ = problème avec son remède)
./hubctl doctor

# 7) installer une application — une seule commande
./hubctl app install <url-git-du-depot>
```

> **Temps mesurés** (VM Debian 12 vierge, 4 Go / 2 vCPU, dépôt public 0.89.26,
> 05/12/2026) : clone ~10 s · `install.sh` 6 min 45 s, Hub sain juste après ·
> image socle 5 min puis première application créée, démarrée et approuvée en
> ~1 min — soit **Hub + 1 application opérationnelle ≈ 13 min**. Guide admin
> illustré : [`docs/guide-hub/installation.html`](docs/guide-hub/installation.html).

La configuration vit dans `HUB_base/.env` (généré par l'installateur) : ports,
`APP_WHITELIST_NETWORKS` (réseaux clients autorisés), OIDC, PKI… Le mot de passe admin
auto-généré y est noté (`ADMIN_PASSWORD`). Après toute modification de ce fichier : `./hubctl restart` — il
recrée les services concernés (un simple redémarrage des conteneurs ne relit pas le
`.env`, et `doctor` vous le signale). `doctor` marque « mise à jour disponible » comme
une information : sur un déploiement, la mise à jour d'un composant passe par celle du
méta (bloc « Mettre à jour » ci-dessous), jamais par un sous-module tiré au-delà de son
pointeur.

## Installer une application

Une application existante du parc (dépôt git) s'installe en une commande :

```bash
./hubctl app install <url-git-du-depot>
```

hubctl la clone dans `APPS/`, construit le socle s'il manque, lui fait allouer ports et
sous-réseau auprès du Hub, la démarre et l'approuve — votre mot de passe admin vous est
demandé si celui du `.env` a été changé ; sans mot de passe disponible, l'app est
installée et reste « en attente d'approbation » dans le Hub. Une dépendance déclarée
dans `depends.yaml` et encore absente du parc n'empêche pas l'installation : l'app
s'installe seule et ses intégrations s'activeront quand elle rejoindra le parc
(`./hubctl app install <url-de-la-dépendance>`). Plusieurs URL, ou un fichier YAML de
liste, sont acceptés ; `--help` détaille les options. Pour créer une application
**neuve**, partez du gabarit
[`HUBapp-template`](https://github.com/poulidor-hub/HUBapp-template) (`INITIALISE.py`).

## Mettre à jour un déploiement

```bash
git fetch upstream
git merge --ff-only upstream/main
git submodule update --init --recursive
./hubctl update hub
./hubctl doctor
```

`--ff-only` refuse de mélanger vos éventuelles divergences locales : vous décidez.
**Ce dépôt public est en lecture seule pour les déploiements clients** — vos mises à
jour locales se poussent vers votre propre dépôt privé (`origin`), jamais vers
`poulidor-hub`. Un client qui fork un composant pour le personnaliser utilise
[`scripts/fork-remotes.sh`](scripts/fork-remotes.sh) pour réorganiser ses remotes
(origin = son fork, mises à jour tirées de la branche publique).

## Documentation

La documentation complète du parc vit dans ce dépôt : [`docs/guide-hub/`](docs/guide-hub/presentation.html)
(presentation, installation, hubctl, ateliers…), plus les guides embarqués dans chaque
composant (`HUB_base/docs/`, gabarit, hubctl).

| |
|---|
| ![Guide technique intégré](docs/screenshots/hub-guide-doc.png) |
| *Guide technique intégré : hubctl, architecture, ateliers* |

## Organisation du dépôt

```
POULIDOR/
├── HUB_base/               ← sous-module : le Hub (FastAPI + vanilla JS + PostgreSQL)
├── HUBsocle/               ← sous-module : le socle applicatif (Python + Rust)
├── HUBapp_TEMPLATE_base/   ← sous-module : le gabarit d'application
├── HUBCSS/                 ← sous-module : le design system
├── hubctl_src/             ← sous-module : la CLI hubctl
├── hub-mcp/                ← sous-module : le serveur MCP
├── docs/                   ← documentation (guide-hub, runbooks, benchmarks)
└── scripts/                ← scripts transverses (migration, oss-guard, remotes…)
```

## Licences

- `HUB_base` et le socle : **GNU AGPLv3** — voir [`HUB_base/LICENSE`](HUB_base/LICENSE).
- CLI (`hubctl`) et hub-mcp : **AGPLv3** — voir [`hubctl_src/LICENSE`](hubctl_src/LICENSE) et [`hub-mcp/LICENSE`](hub-mcp/LICENSE).
- Gabarit et design system : **MIT** — voir [`HUBapp_TEMPLATE_base/LICENSE`](HUBapp_TEMPLATE_base/LICENSE) et [`HUBCSS/LICENSE`](HUBCSS/LICENSE).
- Le nom « POULIDOR » et les logos ne sont pas couverts par ces licences.

#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# =============================================================================
# Migration d'un déploiement vers l'historique réécrit (open source, méta 0.80.14+).
# À rejouer après chaque réécriture de l'historique du parc : une fois par serveur
# et par réécriture.
# =============================================================================
# Contexte : l'historique git a été réécrit (purge de secrets avant open
# source). Un déploiement existant ne peut plus faire `hubctl update` :
# son clone n'a plus d'ancêtre commun avec le remote.
#
# Ce script remplace le dépôt git par un clone frais SANS toucher aux données :
#   conservés (non versionnés) : .env*, APPS/, storage/, secrets/, vault/,
#   exports/, certs/, backups, volumes Docker (intacts).
#
# Auth : l'URL origin EXISTANTE de votre déploiement est réutilisée (SSH/clé de
# déploiement). Override possible : --url <URL>. En cas d'échec, l'ancien .git
# est restauré automatiquement (rollback sans perte). Les sous-modules sont en
# HTTPS dans le .gitmodules (clone anonyme) : quand l'URL utilisée est en SSH,
# leur URL est surchargée en SSH dans le .git/config du clone neuf, pour qu'ils
# passent par la même clé.
#
# Récupération du script depuis un déploiement existant (pas besoin de merge) :
#   git fetch origin && git show origin/main:scripts/migration-oss.sh > scripts/migration-oss.sh
# (ou, depuis l'org qui héberge le dépôt suivi — org interne ou org publique :
#  curl -fsSL https://raw.githubusercontent.com/<org>/POULIDOR/main/scripts/migration-oss.sh)
#
# Usage : bash scripts/migration-oss.sh [--url <URL_méta>] [--yes]
set -euo pipefail
URL=""; YES=0
while [ $# -gt 0 ]; do
  case "$1" in
    --url) URL="$2"; shift 2 ;;
    --yes) YES=1; shift ;;
    *) echo "option inconnue: $1"; exit 1 ;;
  esac
done

command -v git >/dev/null || { echo "git requis"; exit 1; }
[ -d ".git" ] || { echo "Exécutez à la racine du déploiement (dossier contenant .git)."; exit 1; }

# Priorité à l'authentification déjà en place : URL origin existante > --url >
# HTTPS défaut. Ce défaut se dérive du dépôt courant : org des sous-modules du
# .gitmodules (org interne d'un déploiement interne, org publique d'un clone
# public — cf. scripts/lib/official-org.sh) ; l'override --url couvre les cas
# exotiques, et sans dérivation possible l'org interne reste par défaut.
# shellcheck source=scripts/lib/official-org.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/official-org.sh"
OLD_URL="$(git config --get remote.origin.url 2>/dev/null || echo '')"
[ -z "$URL" ] && [ -n "$OLD_URL" ] && URL="$OLD_URL"
if [ -z "$URL" ]; then
    if org="$(official_org)"; then
        URL="https://github.com/${org}/POULIDOR.git"
    else
        URL="https://github.com/POULIDOR-Audit-Developpement/POULIDOR.git"
    fi
fi
BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)"
BRANCH="${BRANCH:-main}"

echo "== Migration OSS — vérifications =="
echo "  remote actuel      : ${OLD_URL:-aucun}"
echo "  URL utilisée       : $URL"
echo "  branche cible      : $BRANCH"
echo "  conservés (hors git): .env* APPS/ storage/ secrets/ vault/ exports/ certs/ volumes Docker"
if [ "$YES" -ne 1 ]; then
  read -r -p "Continuer ? [y/N] " rep; [ "$rep" = "y" ] || { echo "abandon"; exit 1; }
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
rollback() {
  echo "❌ échec — ROLLBACK automatique de votre dépôt git d'origine"
  rm -rf .git
  mv ".git.pre-oss-$STAMP" .git
  echo "   État d'origine restauré. Testez l'accès au remote : git fetch origin"
  exit 1
}

# Un vrai déploiement a ses sous-modules initialisés : leurs .git internes sont des
# pointeurs relatifs vers .git/modules — après le déplacement du .git ils pointent
# dans le vide, et l'étape 3/5 échouerait (« could not get a repository handle »).
# Le working tree d'un sous-module est re-cloné à l'étape 3/5 et les données client
# (.env, APPS…) sont hors sous-modules : désinitialiser ici ne perd rien.
git submodule deinit --all --force >/dev/null 2>&1 || true

echo "== 1/5 Sauvegarde de l'ancien dépôt git =="
mv .git ".git.pre-oss-$STAMP"

echo "== 2/5 Clone frais du méta (URL $URL) =="
git init -q
git remote add origin "$URL"
git fetch --quiet origin || rollback
# -f : les fichiers non versionnés qui collident avec le nouvel arbre (ex. le
# script de migration lui-même) sont écrasés par la version du dépôt ; les
# données hors arbre (.env*, APPS/, storage/…) ne sont jamais touchées.
git checkout -q -f -B "$BRANCH" "origin/$BRANCH" || rollback

echo "== 3/5 Sous-modules (checkout forcé sur les pointeurs, données préservées) =="
# Le .gitmodules est en HTTPS. Un déploiement par clé de déploiement (URL en
# git@) n'a pas d'identifiants HTTPS : l'URL de chaque sous-module est surchargée
# en SSH dans CE clone (.git/config, submodule.<nom>.url, comme scripts/fork-remotes.sh) ;
# le .gitmodules reste tel quel. Une règle url.<base>.insteadOf ne suffirait pas :
# le clone d'un sous-module ne lit pas la configuration du superprojet.
if [[ "$URL" == git@* ]]; then
    n=0
    while read -r nom officielle; do
        case "$officielle" in
            https://github.com/*)
                git config "submodule.${nom}.url" "git@github.com:${officielle#https://github.com/}"
                n=$((n + 1)) ;;
        esac
    done < <(git config --file .gitmodules --get-regexp '^submodule\.[^.]+\.url$' \
             | while read -r cle valeur; do nom="${cle#submodule.}"; printf '%s\t%s\n' "${nom%.url}" "$valeur"; done)
    echo "  URL en SSH : $n sous-module(s) surchargé(s) en SSH dans .git/config (même clé que le méta)"
fi
git submodule update --init --recursive --force || rollback

echo "== 4/5 Réalignement des sous-modules =="
git submodule foreach --recursive 'git fetch --quiet origin && git checkout -q main 2>/dev/null || true' || true

echo "== 5/5 Vérification =="
echo "  ancien git conservé : .git.pre-oss-$STAMP (supprimez-le après validation)"
echo "  Prochaine étape : ./hub.sh rebuild && ./hubctl doctor"
echo "✅ Migration terminée — la routine officielle redevient : hubctl --prod update hub"

#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 POULIDOR Audit & Développement (Valérian Poulidor)

# test_official_org.sh — régression : l'organisation GitHub « officielle » du
# parc se DÉRIVE du checkout courant (scripts/lib/official-org.sh), elle n'est
# pas une constante. Les scripts du parc tournent tels quels sur un checkout
# privé (org interne, remotes privés) comme sur un clone public (org publique) :
# une org codée en dur n'était juste que dans l'un des deux mondes — sur un
# clone public, fork-remotes.sh ne dérivait aucune URL de sous-module et le
# diagnostic d'import sondait un dépôt que le clone ne connaît pas.
#
# Ordre de résolution éprouvé : POULIDOR_OFFICIAL_ORG > remote origin >
# .gitmodules > échec (l'appelant garde son défaut historique, l'org interne).
#
# Banc, sans réseau : des dépôts locaux nus et des règles insteadOf
# (GIT_CONFIG_COUNT / GIT_CONFIG_KEY_n / GIT_CONFIG_VALUE_n) redirigent les URL
# github.com vers ces dépôts. Tout est factice et local — rien n'est poussé.
#
# 1. les fonctions de la lib, seules, dans un bash neuf ;
# 2. fork-remotes.sh --dry-run : méta factice clone « public » (org publique
#    dans les remotes et le .gitmodules), clone « privé », org forcée ;
# 3. migration-oss.sh : déploiement SANS origin — l'URL de repli se dérive du
#    .gitmodules, et POULIDOR_OFFICIAL_ORG la force ;
# 4. install_runner_ci.sh en DRY_RUN : le slug du dépôt suit le remote origin,
#    REPO_SLUG le surcharge ;
# 5. check-import.sh --section S1 : la sonde HTTPS suit l'org dérivée (et rate
#    une org non mappée par le banc).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LIB="$ROOT/scripts/lib/official-org.sh"
FORK="$ROOT/scripts/fork-remotes.sh"
MIGRATION="$ROOT/scripts/migration-oss.sh"
RUNNER="$ROOT/scripts/install_runner_ci.sh"
CHECK_IMPORT="$ROOT/scripts/check-import.sh"
BASH_BIN="$(command -v bash)"

ORG_PRIVE="exemple-prive"
ORG_PUB="exemple-pub"
ORG_FORK="exemple-fork"
SOUS_MODULES=(HUB_base HUBCSS hub-mcp HUBapp_TEMPLATE_base hubctl_src HUBsocle)

if [ -d /tmp/opencode ]; then TMP_PARENT=/tmp/opencode; else TMP_PARENT="${TMPDIR:-/tmp}"; fi
TMP="$(mktemp -d "$TMP_PARENT/oss-test-official-org.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

fail() { echo "❌ FAIL: $*" >&2; exit 1; }
pass() { echo "✅ $*"; }

for f in "$LIB" "$FORK" "$MIGRATION" "$RUNNER" "$CHECK_IMPORT"; do
    [ -f "$f" ] || fail "$(basename "$f") absent"
done

GIT=(git -c user.name=t -c user.email=t@example.invalid -c commit.gpgsign=false)

# Règles insteadOf du banc (clé = motif d'URL github.com, valeur = dépôt local),
# passées à l'environnement comme dans test_migration_oss_ssh.sh.
RULES=()          # paires clé/valeur
EXTRA_ENV=""      # VAR=valeur … additionnels (POULIDOR_OFFICIAL_ORG, REPO_SLUG…)
env_banc() {  # env_banc <cmd…> : la commande sous env -i, avec les règles du banc
    # Règle 0 : le transport « file » des dépôts locaux du banc est autorisé
    # (via GIT_CONFIG_KEY_n : une variable brute protocol.file.allow n'est pas
    # une configuration git et n'atteint pas les clones enfants des
    # sous-modules — constaté avec git 2.43.0, comme dans
    # test_migration_oss_ssh.sh).
    local n=1 i
    local -a args=(env -i PATH="$PATH" HOME="$TMP"
                   GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
                   GIT_TERMINAL_PROMPT=0 http.proxy=http://127.0.0.1:9
                   GIT_CONFIG_KEY_0=protocol.file.allow GIT_CONFIG_VALUE_0=always)
    for ((i = 0; i < ${#RULES[@]}; i += 2)); do
        args+=("GIT_CONFIG_KEY_$n=${RULES[$i]}" "GIT_CONFIG_VALUE_$n=${RULES[$((i + 1))]}")
        n=$((n + 1))
    done
    args+=("GIT_CONFIG_COUNT=$n")
    if [ -n "$EXTRA_ENV" ]; then
        # shellcheck disable=SC2206  # mots séparés volontairement (VAR=valeur …)
        args+=(${EXTRA_ENV})
    fi
    "${args[@]}" "$@"
}

# ── 1. la lib, seule ──────────────────────────────────────────────────────────
echo "── 1. scripts/lib/official-org.sh"

lib() {  # lib <code> : le code évalué dans un bash neuf, après source de la lib ; RC et OUT
    set +e
    OUT="$(env -i PATH="$PATH" HOME="$TMP" "$BASH_BIN" -c 'source "$1"; eval "$2"' _ "$LIB" "$1" 2>&1)"
    RC=$?
    set -e
}

lib 'org_of https://github.com/exemple-pub/PARC.git; printf "/%s" "$?"'
[ "$OUT" = "exemple-pub/0" ] || fail "org_of (HTTPS) : « $OUT » au lieu de « exemple-pub/0 »"
lib 'org_of git@github.com:exemple-prive/PARC.git; printf "/%s" "$?"'
[ "$OUT" = "exemple-prive/0" ] || fail "org_of (git@) : « $OUT » au lieu de « exemple-prive/0 »"
lib 'org_of ssh://git@github.com/exemple-pub/PARC.git; printf "/%s" "$?"'
[ "$OUT" = "exemple-pub/0" ] || fail "org_of (ssh://) : « $OUT » au lieu de « exemple-pub/0 »"
lib 'org_of https://github.com/exemple-pub/PARC; printf "/%s" "$?"'
[ "$OUT" = "exemple-pub/0" ] || fail "org_of (sans .git) : « $OUT » au lieu de « exemple-pub/0 »"
lib 'org_of https://git.example.org/exemple-pub/PARC.git; printf "/%s" "$?"'
[ "$OUT" = "/1" ] || fail "org_of (autre hôte) doit échouer : « $OUT »"
lib 'org_of /srv/miroirs/PARC.git; printf "/%s" "$?"'
[ "$OUT" = "/1" ] || fail "org_of (chemin local) doit échouer : « $OUT »"
lib 'org_of ""; printf "/%s" "$?"'
[ "$OUT" = "/1" ] || fail "org_of (vide) doit échouer : « $OUT »"
pass "org_of : les 3 formes github.com reconnues, tout le reste refusé"

# official_org / official_meta_url, sur un dépôt factice qui change d'origin.
FIXTURE="$TMP/depot"
git init -q -b main "$FIXTURE"
git -C "$FIXTURE" remote add origin "git@github.com:$ORG_PRIVE/PARC.git"

lib "cd '$FIXTURE' && official_org; printf \"/%s\" \"\$?\""
[ "$OUT" = "$ORG_PRIVE/0" ] || fail "official_org (origin git@) : « $OUT » au lieu de « $ORG_PRIVE/0 »"
git -C "$FIXTURE" remote set-url origin "https://github.com/$ORG_PUB/PARC.git"
lib "cd '$FIXTURE' && official_org; printf \"/%s\" \"\$?\""
[ "$OUT" = "$ORG_PUB/0" ] || fail "official_org (origin https) : « $OUT » au lieu de « $ORG_PUB/0 »"
lib "cd '$FIXTURE' && POULIDOR_OFFICIAL_ORG=$ORG_PRIVE official_org; printf \"/%s\" \"\$?\""
[ "$OUT" = "$ORG_PRIVE/0" ] || fail "POULIDOR_OFFICIAL_ORG doit gagner sur l'origin : « $OUT »"
pass "official_org : org du remote origin, privée ou publique ; l'override gagne"

git -C "$FIXTURE" remote remove origin
lib "cd '$FIXTURE' && official_org; printf \"/%s\" \"\$?\""
[ "$OUT" = "/1" ] || fail "official_org sans origin ni .gitmodules doit échouer : « $OUT »"
printf '[submodule "HUB_base"]\n\tpath = HUB_base\n\turl = https://github.com/%s/HUB_base.git\n' \
    "$ORG_PUB" > "$FIXTURE/.gitmodules"
lib "cd '$FIXTURE' && official_org; printf \"/%s\" \"\$?\""
[ "$OUT" = "$ORG_PUB/0" ] || fail "official_org (repli .gitmodules) : « $OUT » au lieu de « $ORG_PUB/0 »"
pass "official_org : sans origin, repli sur l'org des sous-modules du .gitmodules"

lib "cd '$FIXTURE' && official_meta_url; printf \"/%s\" \"\$?\""
[ "$OUT" = "/1" ] || fail "official_meta_url sans origin doit échouer : « $OUT »"
git -C "$FIXTURE" remote add origin "git@github.com:$ORG_PRIVE/PARC.git"
lib "cd '$FIXTURE' && official_meta_url; printf \"/%s\" \"\$?\""
[ "$OUT" = "https://github.com/$ORG_PRIVE/PARC.git/0" ] \
    || fail "official_meta_url (origin git@) : « $OUT »"
git -C "$FIXTURE" remote set-url origin "ssh://git@github.com/$ORG_PUB/PARC.git"
lib "cd '$FIXTURE' && official_meta_url; printf \"/%s\" \"\$?\""
[ "$OUT" = "https://github.com/$ORG_PUB/PARC.git/0" ] \
    || fail "official_meta_url (origin ssh://) : « $OUT »"
git -C "$FIXTURE" remote set-url origin "https://github.com/$ORG_PUB/PARC.git"
lib "cd '$FIXTURE' && official_meta_url; printf \"/%s\" \"\$?\""
[ "$OUT" = "https://github.com/$ORG_PUB/PARC.git/0" ] \
    || fail "official_meta_url (origin https, telle quelle) : « $OUT »"
lib "cd '$FIXTURE' && POULIDOR_META_URL=https://exemple.invalid/PARC.git official_meta_url; printf \"/%s\" \"\$?\""
[ "$OUT" = "https://exemple.invalid/PARC.git/0" ] || fail "POULIDOR_META_URL doit gagner : « $OUT »"
pass "official_meta_url : origin rendue en HTTPS, override POULIDOR_META_URL"

# ── 2. fork-remotes.sh --dry-run ──────────────────────────────────────────────
echo ""
echo "── 2. scripts/fork-remotes.sh --dry-run"

# Méta factice : main, arbre propre, .gitmodules à l'org donnée, origin à l'org
# donnée, AUCUN sous-module initialisé (la surcharge est annoncée sans réseau).
meta_factice() {  # meta_factice <chemin> <org .gitmodules> <url origin>
    git init -q -b main "$1"
    : > "$1/.gitmodules"
    local sm
    for sm in "${SOUS_MODULES[@]}"; do
        printf '[submodule "%s"]\n\tpath = %s\n\turl = https://github.com/%s/%s.git\n' \
            "$sm" "$sm" "$2" "$sm" >> "$1/.gitmodules"
    done
    git -C "$1" add .gitmodules
    git -C "$1" -c user.name=t -c user.email=t@example.invalid commit -qm "méta factice"
    git -C "$1" remote add origin "$3"
}

fork_dryrun() {  # fork_dryrun <fixture> [VAR=valeur…] : RC et OUT
    local fixture="$1"; shift
    set +e
    OUT="$(cd "$fixture" && env -i PATH="$PATH" HOME="$TMP" \
        GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null GIT_TERMINAL_PROMPT=0 \
        "$@" "$BASH_BIN" "$FORK" --fork-url "git@github.com:$ORG_FORK/PARC.git" --dry-run 2>&1)"
    RC=$?
    set -e
}

surcharges_org() {  # surcharges_org <org attendue> <libellé> : les 6 surcharges, l'org du fork
    local org="$1" libelle="$2" sm
    for sm in "${SOUS_MODULES[@]}"; do
        echo "$OUT" | grep -qF "git config submodule.$sm.url git@github.com:$org/$sm.git" \
            || fail "$libelle : surcharge de « $sm » absente ou fausse (org « $org » attendue) — sortie : $OUT"
    done
    echo "$OUT" | grep -qF "(org « $ORG_FORK »)" \
        || fail "$libelle : l'org du fork est mal dérivée — sortie : $OUT"
}

FIX_PUB="$TMP/meta-public"
meta_factice "$FIX_PUB" "$ORG_PUB" "https://github.com/$ORG_PUB/PARC.git"
fork_dryrun "$FIX_PUB"
[ "$RC" -eq 0 ] || fail "fork-remotes (clone public) rend $RC — sortie : $OUT"
surcharges_org "$ORG_FORK" "clone public"
if echo "$OUT" | grep -qF "URL non dérivable"; then
    fail "clone public : une URL de sous-module est déclarée non dérivable — sortie : $OUT"
fi
pass "clone public : les 6 sous-modules se dérivent vers l'org du fork, aucun « non dérivable »"

FIX_PRIVE="$TMP/meta-prive"
meta_factice "$FIX_PRIVE" "$ORG_PRIVE" "git@github.com:$ORG_PRIVE/PARC.git"
fork_dryrun "$FIX_PRIVE"
[ "$RC" -eq 0 ] || fail "fork-remotes (checkout privé) rend $RC — sortie : $OUT"
surcharges_org "$ORG_FORK" "checkout privé"
pass "checkout privé : comportement inchangé, les 6 sous-modules se dérivent vers le fork"

fork_dryrun "$FIX_PUB" "POULIDOR_OFFICIAL_ORG=$ORG_PRIVE"
[ "$RC" -eq 0 ] || fail "fork-remotes (org forcée) rend $RC — sortie : $OUT"
echo "$OUT" | grep -qF "git config submodule.HUB_base.url git@github.com:$ORG_PUB/HUB_base.git" \
    || fail "org forcée : la dérivation n'a pas suivi POULIDOR_OFFICIAL_ORG — sortie : $OUT"
pass "POULIDOR_OFFICIAL_ORG : l'org forcée remplace celle de l'origin dans la dérivation"

for fixture in "$FIX_PUB" "$FIX_PRIVE"; do
    [ -z "$(git -C "$fixture" status --porcelain)" ] || fail "--dry-run a modifié $fixture"
    [ -z "$(git -C "$fixture" config --get-regexp '^submodule\.')" ] || fail "--dry-run a posé une surcharge dans $fixture"
done
pass "--dry-run ne modifie rien"

# ── 3. migration-oss.sh : URL de repli dérivée ────────────────────────────────
echo ""
echo "── 3. scripts/migration-oss.sh (déploiement sans origin)"

# Banc : le dépôt méta réécrit (bare) et un sous-module (bare), cibles des
# règles insteadOf — le fetch de l'URL github dérivée aboutit localement,
# sans réseau.
mkdir -p "$TMP/src/HUB_base" "$TMP/avant" "$TMP/apres"
echo "contenu de HUB_base" > "$TMP/src/HUB_base/fichier"
"${GIT[@]}" -C "$TMP/src/HUB_base" init -q -b main .
"${GIT[@]}" -C "$TMP/src/HUB_base" add fichier
"${GIT[@]}" -C "$TMP/src/HUB_base" commit -qm "HUB_base"
"${GIT[@]}" clone -q --bare "$TMP/src/HUB_base" "$TMP/apres/HUB_base.git"
"${GIT[@]}" -C "$TMP/avant" init -q -b main .
echo "ancien arbre" > "$TMP/avant/README.md"
printf '[submodule "HUB_base"]\n\tpath = HUB_base\n\turl = https://github.com/%s/HUB_base.git\n' \
    "$ORG_PRIVE" > "$TMP/avant/.gitmodules"
"${GIT[@]}" -C "$TMP/avant" update-index --add --cacheinfo \
    "160000,$("${GIT[@]}" -C "$TMP/src/HUB_base" rev-parse HEAD),HUB_base"
"${GIT[@]}" -C "$TMP/avant" add .gitmodules
"${GIT[@]}" -C "$TMP/avant" commit -qm "ancien méta"
"${GIT[@]}" clone -q --bare "$TMP/avant" "$TMP/apres/PARC.git"

deployment_sans_origin() {  # deployment_sans_origin <chemin> : sous-modules initialisés, origin retirée
    RULES=("url.$TMP/apres/PARC.git.insteadOf" "https://github.com/$ORG_PRIVE/POULIDOR.git"
           "url.$TMP/apres/HUB_base.git.insteadOf" "https://github.com/$ORG_PRIVE/HUB_base.git")
    EXTRA_ENV=""
    env_banc git clone -q "$TMP/avant" "$1"
    env_banc git -C "$1" submodule update --init --quiet
    env_banc git -C "$1" remote remove origin
    echo "cle=valeur" > "$1/.env"
    mkdir -p "$1/APPS/mon-app"
    echo "donnee" > "$1/APPS/mon-app/donnee.txt"
}

attendue() {  # attendue <déploiement> <URL dérivée attendue> <libellé> : migration réussie, sans perte
    local dep="$1" url="$2" libelle="$3" st
    [ "$RC" -eq 0 ] || fail "$libelle : migration-oss.sh rend $RC — sortie : $OUT"
    echo "$OUT" | grep -qF "$url" \
        || fail "$libelle : l'URL utilisée n'est pas la dérivée ($url) — sortie : $OUT"
    st="$(git -C "$dep" submodule status)"
    [ "$(echo "$st" | wc -l)" -eq 1 ] || fail "$libelle : un sous-module attendu — sortie : $st"
    if echo "$st" | grep -qE '^[-+U]'; then fail "$libelle : sous-module non aligné — sortie : $st"; fi
    [ "$(cat "$dep/HUB_base/fichier")" = "contenu de HUB_base" ] \
        || fail "$libelle : sous-module sans son contenu"
    [ "$(cat "$dep/.env")" = "cle=valeur" ] || fail "$libelle : .env non préservé"
    [ "$(cat "$dep/APPS/mon-app/donnee.txt")" = "donnee" ] || fail "$libelle : APPS/ non préservé"
    grep -qF "url = https://github.com/$ORG_PRIVE/HUB_base.git" "$dep/.gitmodules" \
        || fail "$libelle : le déploiement n'est pas sur l'arbre réécrit"
    ls -d "$dep"/.git.pre-oss-* >/dev/null 2>&1 || fail "$libelle : l'ancien .git n'est pas conservé"
}

DEP="$TMP/dep-prive"
deployment_sans_origin "$DEP"
RULES=("url.$TMP/apres/PARC.git.insteadOf" "https://github.com/$ORG_PRIVE/POULIDOR.git"
       "url.$TMP/apres/HUB_base.git.insteadOf" "https://github.com/$ORG_PRIVE/HUB_base.git")
EXTRA_ENV=""
set +e
OUT="$(cd "$DEP" && env_banc "$BASH_BIN" "$MIGRATION" --yes 2>&1)"
RC=$?
set -e
attendue "$DEP" "https://github.com/$ORG_PRIVE/POULIDOR.git" "repli dérivé (org du .gitmodules)"
pass "déploiement sans origin : l'URL de repli est dérivée du .gitmodules (org interne), migration complète"

DEP_PUB="$TMP/dep-public"
deployment_sans_origin "$DEP_PUB"
# Le même banc, mais l'org FORCÉE est publique : l'URL du méta suit l'org
# forcée (redirigée vers le banc), tandis que le .gitmodules du déploiement —
# qui reste en org interne — est redirigé lui aussi, pour que le sous-module
# se clone sans réseau.
RULES=("url.$TMP/apres/PARC.git.insteadOf" "https://github.com/$ORG_PUB/POULIDOR.git"
       "url.$TMP/apres/HUB_base.git.insteadOf" "https://github.com/$ORG_PRIVE/HUB_base.git")
EXTRA_ENV="POULIDOR_OFFICIAL_ORG=$ORG_PUB"
set +e
OUT="$(cd "$DEP_PUB" && env_banc "$BASH_BIN" "$MIGRATION" --yes 2>&1)"
RC=$?
set -e
attendue "$DEP_PUB" "https://github.com/$ORG_PUB/POULIDOR.git" "repli forcé (POULIDOR_OFFICIAL_ORG)"
pass "POULIDOR_OFFICIAL_ORG : l'URL de repli suit l'org forcée (clone public)"

# ── 4. install_runner_ci.sh (DRY_RUN) ─────────────────────────────────────────
echo ""
echo "── 4. scripts/install_runner_ci.sh -- DRY_RUN"

# Fixture parc : le script est COPIÉ dedans (il dérive son dépôt de son propre
# chemin), origin publique.
FIX_RUNNER="$TMP/parc-runner"
mkdir -p "$FIX_RUNNER/scripts/lib"
cp "$RUNNER" "$FIX_RUNNER/scripts/"
cp "$LIB" "$FIX_RUNNER/scripts/lib/"
git init -q -b main "$FIX_RUNNER"
git -C "$FIX_RUNNER" remote add origin "git@github.com:$ORG_PUB/PARC.git"

runner_dryrun() {  # runner_dryrun [VAR=valeur…] : RC et OUT
    set +e
    OUT="$(cd "$FIX_RUNNER" && env -i PATH="$PATH" HOME="$TMP" \
        DRY_RUN=true GH_PAT=sonde-de-test HUB_DB_CONTAINER=aucun-conteneur "$@" \
        "$BASH_BIN" "$FIX_RUNNER/scripts/install_runner_ci.sh" 2>&1)"
    RC=$?
    set -e
}

runner_dryrun
[ "$RC" -eq 0 ] || fail "install_runner_ci DRY_RUN rend $RC — sortie : $OUT"
echo "$OUT" | grep -qF "repos/$ORG_PUB/PARC/actions/runners/registration-token" \
    || fail "l'API du registration-token ne vise pas le dépôt dérivé — sortie : $OUT"
echo "$OUT" | grep -qF -- "--url https://github.com/$ORG_PUB/PARC " \
    || fail "le slug du runner ne suit pas le remote origin — sortie : $OUT"
pass "DRY_RUN : le slug du runner est dérivé du remote origin (org publique sur un clone public)"

runner_dryrun "REPO_SLUG=exemple-autre/autre-repo"
echo "$OUT" | grep -qF -- "--url https://github.com/exemple-autre/autre-repo " \
    || fail "REPO_SLUG doit rester prioritaire — sortie : $OUT"
pass "REPO_SLUG / --repo : l'override reste prioritaire sur la dérivation"

# ── 5. check-import.sh --section S1 ───────────────────────────────────────────
echo ""
echo "── 5. scripts/check-import.sh --section S1 (sonde HTTPS)"

# Fixture parc : scripts/ copiés (le script dérive PARC_ROOT de son propre
# chemin), .gitmodules à l'org publique, origin à l'org demandée. La sonde
# HTTPS vise l'org dérivée ; le banc ne mappe QUE l'org publique vers un dépôt
# local — une autre org (interne) doit rater, preuve que la sonde suit la
# dérivation et non une constante.
fixture_s1() {  # fixture_s1 <chemin> <org origin>
    mkdir -p "$1/scripts/lib"
    cp "$CHECK_IMPORT" "$1/scripts/"
    cp "$LIB" "$1/scripts/lib/"
    printf '[submodule "HUB_base"]\n\tpath = HUB_base\n\turl = https://github.com/%s/HUB_base.git\n' \
        "$ORG_PUB" > "$1/.gitmodules"
    git init -q -b main "$1"
    git -C "$1" add .gitmodules
    git -C "$1" -c user.name=t -c user.email=t@example.invalid commit -qm "parc factice"
    git -C "$1" remote add origin "https://github.com/$2/PARC.git"
}

# Dépôt nu cible de la sonde : l'org publique seulement.
git clone -q --bare "$TMP/src/HUB_base" "$TMP/apres/sonde.git"

s1() {  # s1 <fixture> : RC et OUT (règles du banc : org publique mappée vers le dépôt nu)
    local fixture="$1"
    RULES=("url.$TMP/apres/sonde.git.insteadOf" "https://github.com/$ORG_PUB/PARC.git")
    EXTRA_ENV=""
    set +e
    OUT="$(cd "$fixture" && env_banc "$BASH_BIN" "$fixture/scripts/check-import.sh" --section S1 --no-color --verbose 2>&1)"
    RC=$?
    set -e
}

FIX_S1="$TMP/parc-s1"
fixture_s1 "$FIX_S1" "$ORG_PUB"
s1 "$FIX_S1"
echo "$OUT" | grep -qF "sonde HTTPS : https://github.com/$ORG_PUB/PARC.git" \
    || fail "la sonde HTTPS n'est pas dérivée de l'org du checkout — sortie : $OUT"
echo "$OUT" | grep -qE 'accès GitHub fonctionnel \((SSH et )?HTTPS\)' \
    || fail "la sonde HTTPS dérivée doit aboutir (org mappée par le banc) — sortie : $OUT"
pass "clone public : la sonde HTTPS vise l'org dérivée et aboutit"

FIX_S2="$TMP/parc-s2"
fixture_s1 "$FIX_S2" "$ORG_PRIVE"
s1 "$FIX_S2"
echo "$OUT" | grep -qF "sonde HTTPS : https://github.com/$ORG_PRIVE/PARC.git" \
    || fail "la sonde doit suivre l'org de l'origin (interne ici) — sortie : $OUT"
if echo "$OUT" | grep -qE 'accès GitHub fonctionnel \((SSH et )?HTTPS\)'; then
    fail "une org non mappée par le banc ne doit pas passer la sonde HTTPS — sortie : $OUT"
fi
pass "checkout privé : la sonde vise l'org interne (hors banc) et rate, la dérivation est réelle"

echo ""
echo "🎉 Tous les tests passent."

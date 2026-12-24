#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 POULIDOR Audit & Développement (Valérian Poulidor)

# test_sync_app_skills.sh — régression : sync-app-skills.sh maintient la COPIE
# PARC de 17 skills d'app (.opencode/skills/ du méta) comme copie exacte du
# socle (HUBsocle/.opencode/skills/), et --check refuse toute dérive sans
# rien écrire.
#
# La source de vérité est le socle (T2 : « tout dans le socle, un seul axe de
# version ») : la copie parc ne s'édite pas à la main. La copie est INTÉGRALE
# (un fichier perdu revient) et EXACTE (un fichier en trop disparaît) ;
# --check rend 1 dès qu'un écart, une source ou une cible manque, et nomme les
# skills en cause.
#
# Fixture : un socle factice et un méta factice (dépôt git), sous
# /tmp/opencode/. Le socle factice est logé au chemin par défaut du
# sous-module du méta factice, ce qui exerce la résolution SANS variable
# d'environnement ; un second socle, hors dépôt, exerce les surcharges
# HUBSOCLE_SKILLS_DIR et APP_SKILLS_DEST (et l'alias HUBAPP_TEMPLATE_DIR).
# Tout est factice et local.
set -euo pipefail

SCRIPTS="$(cd "$(dirname "$0")/.." && pwd)"
SYNC="$SCRIPTS/sync-app-skills.sh"

# dépôt factice sous /tmp/opencode/ ; repli sur TMPDIR quand ce dossier manque (CI)
if [ -d /tmp/opencode ]; then TMP_PARENT=/tmp/opencode; else TMP_PARENT="${TMPDIR:-/tmp}"; fi
TMP="$(mktemp -d "$TMP_PARENT/oss-test-sync-app-skills.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0

fail() { echo "❌ FAIL: $*" >&2; exit 1; }
pass() { echo "✅ $*"; }

[ -f "$SYNC" ] || fail "scripts/sync-app-skills.sh absent"

# Les 17 skills attendus, écrits ici volontairement en dur : si la liste du
# script dérive, ce test l'attrape.
SKILLS=(
    verify-feature
    frontend-crud-page
    react-list-rendering
    badge-search-system
    backup-restore-ops
    deploy-troubleshoot
    cache-busting-deployment
    app-dependencies
    bulk-operations
    data-generate
    hub-m2m-communication
    hub-mcp-usage
    hub-notifications
    realtime-live-events
    release-sync
    migrate-app-template
    resilient-session
)

# ── fixture ──────────────────────────────────────────────────────────────────
M="$TMP/meta"                                             # méta factice (dépôt git)
D="$M/.opencode/skills"                                   # cible par défaut
S="$M/HUBsocle/.opencode/skills"                          # socle : chemin par défaut
S2="$TMP/ailleurs/socle"                                  # socle de secours, hors dépôt
A="$TMP/ailleurs/cible"                                   # cible de secours (inexistante au départ)

mk_skill() {  # mk_skill <racine skills> <nom> <marque>
    mkdir -p "$1/$2"
    printf -- '---\nname: %s\ndescription: Skill factice %s (%s).\n---\n\n# %s\n\nContenu %s.\n' \
        "$2" "$2" "$3" "$2" "$3" > "$1/$2/SKILL.md"
}

git init -q -b main "$M"
git -C "$M" config user.email test@local
git -C "$M" config user.name test

for s in "${SKILLS[@]}"; do mk_skill "$S" "$s" socle; done
printf '# Exemples\n\nFichier secondaire du skill (la copie doit être intégrale).\n' > "$S/badge-search-system/exemples.md"
mk_skill "$S" hors-liste socle                             # hors liste : ne doit jamais être copié

mk_skill "$D" release-on-main parc                          # skill parc voisin : ne doit jamais être touché
voisin="$D/release-on-main/SKILL.md"
voisin_avant="$(md5sum < "$voisin")"
echo "1.0.0" > "$M/VERSION"
git -C "$M" add VERSION .opencode
git -C "$M" commit -qm "méta factice initial"

for s in "${SKILLS[@]}"; do mk_skill "$S2/.opencode/skills" "$s" secours; done

# ── helpers ──────────────────────────────────────────────────────────────────
run() {  # run [options…] : script lancé depuis le méta factice, emplacements par défaut ; RC et OUT
    set +e
    OUT="$(cd "$M" && bash "$SYNC" "$@" 2>&1)"; RC=$?
    set -e
}
run_env() {  # run_env <socle> <cible> [options…] : idem, les deux emplacements forcés
    local socle="$1" cible="$2"; shift 2
    set +e
    OUT="$(cd "$M" && HUBSOCLE_SKILLS_DIR="$socle" APP_SKILLS_DEST="$cible" bash "$SYNC" "$@" 2>&1)"; RC=$?
    set -e
}
empreinte() {  # empreinte <dossier> : toutes les entrées, triées, + empreinte des fichiers
    (cd "$1" && { find . | LC_ALL=C sort; find . -type f -print0 | LC_ALL=C sort -z | xargs -0 -r md5sum; })
}
identiques() {  # identiques <racine source> <racine cible> : les 17 skills sont des copies conformes
    local s
    for s in "${SKILLS[@]}"; do
        diff -r "$1/$s" "$2/$s" > /dev/null 2>&1 \
            || fail "$2/$s n'est pas une copie conforme de $1/$s"
    done
}
etat() {  # etat <skill> <état> : la sortie porte la ligne d'état du skill
    printf '%s\n' "$OUT" | grep -Eq "^[[:space:]]*$1[[:space:]]+$2\$" \
        || fail "état « $1 $2 » absent de la sortie : $OUT"
}
doit_rendre() {  # doit_rendre <libellé> <code> [fragment attendu…]
    local libelle="$1" code="$2" f; shift 2
    echo "$libelle : rc=$RC"; echo "$OUT"
    [ "$RC" -eq "$code" ] || fail "$libelle : le script rend $RC au lieu de $code"
    for f in "$@"; do
        printf '%s\n' "$OUT" | grep -qF -- "$f" || fail "$libelle : sortie sans « $f »"
    done
}

# ── 1. sans option : les 17 skills sont copiés, et rien qu'eux ───────────────
run
doit_rendre "1 sync (chemins par défaut)" 0
for s in "${SKILLS[@]}"; do etat "$s" synced; done
identiques "$S" "$D"
[ ! -e "$D/hors-liste" ] || fail "un skill hors liste a été copié (hors-liste)"
[ "$(md5sum < "$voisin")" = "$voisin_avant" ] \
    || fail "le skill parc voisin (release-on-main) a été modifié"
pass "1 sans option : 17 skills copiés conformes, skill hors liste ignoré, skill parc voisin intact"

# ── 1bis. la copie est intégrale et exacte ──────────────────────────────────
rm "$D/badge-search-system/exemples.md"                      # fichier perdu
echo brouillon > "$D/verify-feature/brouillon.md"             # fichier en trop, ajouté à la main
run
doit_rendre "1bis sync après dégradation" 0
identiques "$S" "$D"
[ ! -e "$D/verify-feature/brouillon.md" ] || fail "le fichier en trop n'a pas été retiré"
etat badge-search-system synced
etat verify-feature synced
etat frontend-crud-page unchanged
pass "1bis copie intégrale et exacte : fichier perdu restauré, fichier en trop retiré"

# ── 2. idempotent : seconde passe, tout est unchanged ───────────────────────
run
doit_rendre "2 sync idempotent" 0
for s in "${SKILLS[@]}"; do etat "$s" unchanged; done
identiques "$S" "$D"
pass "2 idempotent : 17 unchanged, contenu inchangé"

# ── 3. --check rend 0 sur deux copies identiques ────────────────────────────
run --check
doit_rendre "3 --check copies identiques" 0
for s in "${SKILLS[@]}"; do etat "$s" identique; done
pass "3 --check : 0 sur deux copies identiques"

# ── 4. --check rend 1 après modification d'une cible, sans rien écrire ──────
printf '\nÉdition sauvage de la copie parc.\n' >> "$D/verify-feature/SKILL.md"
avant="$(empreinte "$D")"
run --check
doit_rendre "4 --check cible modifiée" 1 "verify-feature" "SKILL.md"
[ "$(empreinte "$D")" = "$avant" ] || fail "--check a écrit dans la cible (il doit être en lecture seule)"
run                                         # la dérive subsiste tant qu'on ne resynchronise pas
doit_rendre "4 sync après --check rouge" 0
etat verify-feature synced
run --check
doit_rendre "4 --check après resync" 0
pass "4 --check : 1 après modification d'une cible, nomme le skill, n'écrit rien"

# ── 4bis. --check rend 1 quand une cible manque ─────────────────────────────
rm -rf "$D/backup-restore-ops"
run --check
doit_rendre "4bis --check cible absente" 1 "backup-restore-ops"
[ ! -e "$D/backup-restore-ops" ] || fail "--check a recréé la cible absente (lecture seule)"
run
doit_rendre "4bis sync cible absente" 0
etat backup-restore-ops synced
pass "4bis --check : 1 quand une cible manque ; le sync la recrée"

# ── 5. source incomplète : refus nommé, aucune écriture ─────────────────────
rm -rf "$S/deploy-troubleshoot"
avant="$(empreinte "$D")"
run
doit_rendre "5 sync, skill source manquant" 1 "deploy-troubleshoot" "source"
[ "$(empreinte "$D")" = "$avant" ] \
    || fail "une écriture a eu lieu malgré la source incomplète (validation AVANT toute suppression)"
run --check
doit_rendre "5 --check, skill source manquant" 1 "deploy-troubleshoot"

mkdir "$S/deploy-troubleshoot"                               # dossier sans SKILL.md : pas un skill
run
doit_rendre "5bis sync, skill source sans SKILL.md" 1 "deploy-troubleshoot"
[ "$(empreinte "$D")" = "$avant" ] || fail "écriture malgré un skill source sans SKILL.md"

rm -rf "$S/deploy-troubleshoot"
mk_skill "$S" deploy-troubleshoot socle                      # source rétablie
run --check
doit_rendre "5 source rétablie" 0

run_env "$TMP/inexistant" "$A/.opencode/skills"
doit_rendre "5ter racine du socle absente" 1 "HUBSOCLE_SKILLS_DIR"
[ ! -e "$A" ] || fail "une cible a été créée alors que la racine du socle est absente"
pass "5 source incomplète : refus nommé (skill manquant, SKILL.md absent, racine absente), cible intacte"

# ── 6. --check rend 1 si la cible contient un fichier en trop ───────────────
printf 'notes\n' > "$D/react-list-rendering/notes.md"
avant="$(empreinte "$D")"
run --check
doit_rendre "6 --check fichier en trop" 1 "react-list-rendering" "notes.md"
[ "$(empreinte "$D")" = "$avant" ] || fail "--check a écrit dans la cible"
run
doit_rendre "6 sync fichier en trop" 0
[ ! -e "$D/react-list-rendering/notes.md" ] || fail "le fichier en trop subsiste après sync"
run --check
doit_rendre "6 --check après sync" 0
pass "6 --check : 1 sur un fichier en trop, le nomme ; le sync le retire"

# ── 7. surcharges HUBSOCLE_SKILLS_DIR / APP_SKILLS_DEST ─────────────────────
[ ! -e "$A" ] || fail "fixture : la cible de secours doit être inexistante au départ"
avant="$(empreinte "$D")"
run_env "$S2" "$A/.opencode/skills"
doit_rendre "7 sync emplacements forcés" 0
for s in "${SKILLS[@]}"; do etat "$s" synced; done
identiques "$S2/.opencode/skills" "$A/.opencode/skills"
[ "$(empreinte "$D")" = "$avant" ] || fail "la cible par défaut a été modifiée par un sync forcé ailleurs"
run_env "$S2" "$A/.opencode/skills" --check
doit_rendre "7 --check emplacements forcés" 0
pass "7 surcharges : socle et cible forcés honorés, cible par défaut intacte"

# ── 7bis. alias de compatibilité HUBAPP_TEMPLATE_DIR ─────────────────────────
rm -rf "$A"
avant="$(empreinte "$D")"
set +e
OUT="$(cd "$M" && HUBAPP_TEMPLATE_DIR="$S2" APP_SKILLS_DEST="$A/.opencode/skills" bash "$SYNC" 2>&1)"; RC=$?
set -e
doit_rendre "7bis sync via alias HUBAPP_TEMPLATE_DIR" 0
identiques "$S2/.opencode/skills" "$A/.opencode/skills"
[ "$(empreinte "$D")" = "$avant" ] || fail "la cible par défaut a été modifiée par un sync via alias"
pass "7bis alias de compatibilité : HUBAPP_TEMPLATE_DIR encore accepté (HUBSOCLE_SKILLS_DIR prioritaire)"

# ── 8. source et cible confondues : refus, rien n'est supprimé ──────────────
avant="$(empreinte "$S")"
run_env "$M/HUBsocle" "$S"
doit_rendre "8 sync source = cible" 1 "même dossier"
[ "$(empreinte "$S")" = "$avant" ] || fail "le socle a été modifié alors que source = cible"
run_env "$M/HUBsocle" "$S" --check
doit_rendre "8 --check source = cible" 1 "même dossier"
pass "8 source = cible : refus net, socle intact"

# ── 9. usage ────────────────────────────────────────────────────────────────
run --inconnu
doit_rendre "9 option inconnue" 2 "usage"
run --check trop
doit_rendre "9 argument en trop" 2 "usage"
pass "9 usage : option inconnue et argument en trop rendent 2"

# ── 10. hors dépôt git, sans emplacement forcé : refus explicite ────────────
set +e
OUT="$(cd "$TMP" && bash "$SYNC" 2>&1)"; RC=$?
set -e
doit_rendre "10 hors dépôt git" 1 "HUBSOCLE_SKILLS_DIR"
pass "10 hors dépôt git : refus qui nomme les variables à fixer"

# ── 11. un lien symbolique n'est pas une copie ──────────────────────────────
rm -rf "$D/frontend-crud-page"
ln -s "$S/frontend-crud-page" "$D/frontend-crud-page"
run --check
doit_rendre "11 --check cible en lien symbolique" 1 "frontend-crud-page" "lien symbolique"
[ -L "$D/frontend-crud-page" ] || fail "--check a touché au lien symbolique (lecture seule)"
run
doit_rendre "11 sync cible en lien symbolique" 0
[ ! -L "$D/frontend-crud-page" ] || fail "le lien symbolique subsiste après sync"
identiques "$S" "$D"
run --check
doit_rendre "11 --check après sync" 0

mv "$S/react-list-rendering" "$TMP/react-list-rendering.deplace"   # skill source en lien symbolique
ln -s "$TMP/react-list-rendering.deplace" "$S/react-list-rendering"
avant="$(empreinte "$D")"
run
doit_rendre "11bis sync source en lien symbolique" 1 "react-list-rendering" "source"
[ "$(empreinte "$D")" = "$avant" ] || fail "écriture malgré une source en lien symbolique"
rm "$S/react-list-rendering"
mv "$TMP/react-list-rendering.deplace" "$S/react-list-rendering"   # source rétablie
run --check
doit_rendre "11 source rétablie" 0
pass "11 lien symbolique : refusé comme source et comme cible ; le sync le remplace par une copie"

pass "test_sync_app_skills : 14/14"

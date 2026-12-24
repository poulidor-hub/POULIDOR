#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 POULIDOR Audit & Développement (Valérian Poulidor)

# sync-app-skills — maintient la COPIE PARC des skills d'app utiles en session
# racine (<méta>/.opencode/skills/) comme copie exacte et synchronisée du
# socle (HUBsocle/.opencode/skills/).
#
# Contexte : ces skills étaient dupliqués à la main en plusieurs endroits
# (gabarit, socle, niveau parc, niveau société) et les copies divergeaient.
# Décision du mainteneur : une seule source — d'abord le gabarit
# (23/12/2026), puis le SOCLE depuis le T2 (« tout dans le socle, un seul
# axe de version » : les skills suivent APP_SOCLE_VERSION). Le parc en garde
# une copie synchronisée, contrôlée par --check.
#
# SOURCE DE VÉRITÉ = le socle. La copie parc ne s'édite pas à la main : une
# correction se fait dans HUBsocle/.opencode/skills/, puis se propage ici par
# ce script. Toute édition directe de la copie parc est une dérive que
# --check signale. Les skills propres au parc (hub-ecosystem,
# agent-isolation-git, release-on-main…) sont hors périmètre : ils ne sont
# ni lus, ni écrits, ni signalés.
#
# Usage :
#   bash scripts/sync-app-skills.sh          # resynchronise la copie parc
#   bash scripts/sync-app-skills.sh --check  # compare sans écrire ; sortie 1 si dérive
#
# Emplacements (surchageables par l'environnement) :
#   HUBSOCLE_SKILLS_DIR racine du socle. Défaut : <racine git>/HUBsocle.
#                       Un worktree du méta n'a pas les sous-modules : pointer
#                       le checkout principal du socle.
#   HUBAPP_TEMPLATE_DIR alias de compatibilité (ancienne source, le gabarit) ;
#                       ignoré si HUBSOCLE_SKILLS_DIR est fixé.
#   APP_SKILLS_DEST     dossier des skills cible. Défaut : <racine git>/.opencode/skills
#                       (mécanisme de ciblage d'une app)
#
# Périmètre : les noms de la liste SKILLS, rien d'autre. Les autres skills du
# dossier cible (skills propres au parc) ne sont ni lus, ni écrits, ni
# signalés.
#
# Sans option : copie intégrale et exacte de chaque dossier source (rm -rf de
# la cible puis cp -a), un état par skill — synced (réécrit) ou unchanged
# (déjà identique : rien n'est touché). La source est validée en entier AVANT
# la première suppression. Un lien symbolique n'est ni une source ni une copie.
# --check : diff -r par skill, noms divergents affichés, sortie 1 si un écart,
# une source ou une cible manque. N'écrit jamais rien.
#
# Sortie : 0 = OK (synchronisé ou sain), 1 = dérive, source ou cible manquante,
#          refus ; 2 = usage. Idempotent.

set -euo pipefail

SKILLS=(verify-feature frontend-crud-page react-list-rendering badge-search-system backup-restore-ops deploy-troubleshoot cache-busting-deployment app-dependencies bulk-operations data-generate hub-m2m-communication hub-mcp-usage hub-notifications realtime-live-events release-sync migrate-app-template resilient-session)

info() { echo "   ℹ️  $*"; }
ok()   { echo "✅ $*"; }
die()  { echo "❌ $*" >&2; exit 1; }

usage_text() {
    cat <<'EOF'
usage: bash scripts/sync-app-skills.sh [--check]

Sans option : resynchronise la copie parc des skills d'app depuis le socle (liste SKILLS).
--check     : compare sans écrire ; sortie 1 si dérive, source ou cible manquante.
Emplacements : HUBSOCLE_SKILLS_DIR (racine du socle ; alias HUBAPP_TEMPLATE_DIR),
APP_SKILLS_DEST (cible).
EOF
}
usage() { usage_text >&2; exit 2; }

MODE=synchro
case "${1:-}" in
    "") ;;
    --check) MODE=check ;;
    -h|--help) usage_text; exit 0 ;;
    *) echo "❌ option inconnue : $1" >&2; usage ;;
esac
[ $# -le 1 ] || { echo "❌ argument en trop : $2" >&2; usage; }

# ── emplacements ──────────────────────────────────────────────────────
# Les valeurs par défaut passent par git : hors dépôt, il faut les deux variables.
if [ -z "${HUBSOCLE_SKILLS_DIR:-}" ] || [ -z "${APP_SKILLS_DEST:-}" ]; then
    git rev-parse --show-toplevel > /dev/null 2>&1 \
        || die "hors dépôt git — fixe HUBSOCLE_SKILLS_DIR (racine du socle) et APP_SKILLS_DEST (dossier des skills cible)"
fi
# HUBAPP_TEMPLATE_DIR : alias de compatibilité (ancienne source, le gabarit) ;
# HUBSOCLE_SKILLS_DIR est prioritaire.
SRC="${HUBSOCLE_SKILLS_DIR:-${HUBAPP_TEMPLATE_DIR:-$(git rev-parse --show-toplevel)/HUBsocle}}/.opencode/skills"
DEST="${APP_SKILLS_DEST:-$(git rev-parse --show-toplevel)/.opencode/skills}"

# ── source : validée en entier avant toute écriture ───────────────────
[ -d "$SRC" ] || die "source introuvable : $SRC — fixe HUBSOCLE_SKILLS_DIR vers la racine du socle (worktree du méta sans sous-modules ?)"

manquants=()
for skill in "${SKILLS[@]}"; do
    { [ -d "$SRC/$skill" ] && [ ! -L "$SRC/$skill" ] && [ -f "$SRC/$skill/SKILL.md" ]; } || manquants+=("$skill")
done
if [ "${#manquants[@]}" -gt 0 ]; then
    die "source incomplète : $SRC ne contient pas les ${#SKILLS[@]} skills (dossier ou SKILL.md manquant, lien symbolique) : ${manquants[*]}"
fi

canon() { (cd -- "$1" && pwd -P); }
SRC_R="$(canon "$SRC")"

info "source : $SRC_R"
[ -f "${SRC_R%/.opencode/skills}/VERSION" ] && info "socle $(tr -d '[:space:]' < "${SRC_R%/.opencode/skills}/VERSION")"

# ── cible ─────────────────────────────────────────────────────────────
if [ -z "$DEST" ] || [ "$DEST" = "/" ]; then
    die "cible refusée : '$DEST'"
fi
[ "$MODE" = "check" ] || mkdir -p -- "$DEST"

DEST_R=""
[ -d "$DEST" ] && DEST_R="$(canon "$DEST")"
if [ -n "$DEST_R" ] && [ "$SRC_R" = "$DEST_R" ]; then
    die "source et cible sont le même dossier ($SRC_R) — fixe HUBSOCLE_SKILLS_DIR ou APP_SKILLS_DEST"
fi
info "cible  : ${DEST_R:-$DEST}"

# ── --check : comparaison sans écriture ───────────────────────────────
if [ "$MODE" = "check" ]; then
    divergents=()
    for skill in "${SKILLS[@]}"; do
        if [ ! -d "$DEST/$skill" ]; then
            printf '   %-30s absent\n' "$skill"
            divergents+=("$skill")
        elif [ -L "$DEST/$skill" ]; then
            printf '   %-30s divergent\n' "$skill"
            echo "       la cible est un lien symbolique, pas une copie"
            divergents+=("$skill")
        elif ecart="$(diff -rq "$SRC_R/$skill" "$DEST_R/$skill" 2>&1)"; then
            printf '   %-30s identique\n' "$skill"
        else
            printf '   %-30s divergent\n' "$skill"
            ecart="${ecart//"$SRC_R"/[socle]}"
            ecart="${ecart//"$DEST_R"/[parc]}"
            printf '%s\n' "$ecart" | sed 's/^/       /'
            divergents+=("$skill")
        fi
    done
    if [ "${#divergents[@]}" -eq 0 ]; then
        ok "copie parc identique au socle (${#SKILLS[@]} skills)"
        exit 0
    fi
    echo "❌ dérive de la copie parc : ${divergents[*]} — lancez : bash scripts/sync-app-skills.sh" >&2
    exit 1
fi

# ── synchro : copie intégrale et exacte ───────────────────────────────
n_synced=0
n_unchanged=0
for skill in "${SKILLS[@]}"; do
    if [ -d "$DEST/$skill" ] && [ ! -L "$DEST/$skill" ] && diff -rq "$SRC_R/$skill" "$DEST_R/$skill" > /dev/null 2>&1; then
        etat="unchanged"
        n_unchanged=$((n_unchanged + 1))
    else
        rm -rf -- "${DEST_R:?}/$skill"
        cp -a -- "$SRC_R/$skill" "$DEST_R/$skill"
        diff -rq "$SRC_R/$skill" "$DEST_R/$skill" > /dev/null 2>&1 \
            || die "copie non conforme après écriture : $DEST_R/$skill"
        etat="synced"
        n_synced=$((n_synced + 1))
    fi
    printf '   %-30s %s\n' "$skill" "$etat"
done

if [ "$n_synced" -eq 0 ]; then
    ok "${#SKILLS[@]} skill(s) : $n_unchanged unchanged, 0 synced — copie parc déjà à jour"
else
    ok "${#SKILLS[@]} skill(s) : $n_unchanged unchanged, $n_synced synced — à committer avec la copie parc"
fi
exit 0

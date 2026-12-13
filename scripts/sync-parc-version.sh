#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 POULIDOR Audit & Développement (Valérian Poulidor)

# sync-parc-version — resynchronise la version AFFICHÉE du parc sur VERSION,
# et les badges de version des SOUS-MODULES sur leurs pointeurs commités.
#
# Contexte : la version affichée (badge README, guide.js, footers des pages
# guide-hub) était resynchronisée à la main à chaque release et a dérivé de
# 14 versions (0.66.9 affiché pour un parc en 0.80.x — constaté le 2026-11-04).
# Les badges des sous-modules du tableau README (HUB, hubctl, hub-mcp…) ont
# dérivé de la même façon (3 en retard le 2026-12-13) : ce script les lit
# maintenant AU POINTEUR du méta (git ls-tree HEAD), pas au checkout — un parc
# en travail peut avoir un checkout décalé — et les réécrit dans la même
# commande. publish-public.sh lance --check avant toute publication : une
# release dont l'affichage dérive n'est plus publiable.
#
# Usage :
#   bash scripts/sync-parc-version.sh <version>          # écrit <version> partout
#   bash scripts/sync-parc-version.sh --check            # compare à VERSION
#   bash scripts/sync-parc-version.sh --check <version>  # compare à <version>
#
# Fichiers cibles (méta-repo uniquement ; absent → ignoré avec info) :
#   - README.md                        badge img.shields.io du méta + badges
#                                      de version des sous-modules (tableau)
#   - docs/guide-hub/assets/guide.js   var PARC_VERSION = "…"
#   - docs/guide-hub/*.html            <span data-parc-version>…</span>
#
# Sortie : 0 = OK (synchronisé ou sain), 1 = drift/refus détecté (--check ou
#          sous-module illisible), 2 = usage. Idempotent : resynchroniser ne
#          change rien si déjà bon. Les versions sous-modules sont collectées
#          et validées AVANT toute écriture : une ligne de badge manquante
#          n'abîme rien.

set -euo pipefail

MODE="${1:-}"
VERSION="${2:-}"

info() { echo "   ℹ️  $*"; }
ok()   { echo "✅ $*"; }

usage() {
    cat >&2 << 'EOF'
usage: bash scripts/sync-parc-version.sh <version>
       bash scripts/sync-parc-version.sh --check [<version>]

<version> : MAJOR.MINOR.PATCH (ex. 0.80.8)
Sans --check : écrit <version> dans le badge README (méta), les badges de
version des sous-modules du tableau, guide.js et les footers des pages
docs/guide-hub/. Avec --check : compare à <version> ou au fichier VERSION
(exit 1 si drift).
EOF
    exit 2
}

is_semver() { printf '%s' "$1" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; }

case "$MODE" in
    --check) CHECK=1 ;;
    "") usage ;;
    *) CHECK=0 ; VERSION="$MODE" ; [ -n "$VERSION" ] || usage ;;
esac

if [ "$CHECK" -eq 0 ]; then
    is_semver "$VERSION" || { echo "❌ version invalide : '$VERSION' (attendu MAJOR.MINOR.PATCH)" >&2; exit 2; }
else
    if [ -z "$VERSION" ]; then
        [ -f VERSION ] || { info "pas de fichier VERSION — rien à vérifier"; exit 0; }
        VERSION="$(tr -d '[:space:]' < VERSION)"
        is_semver "$VERSION" || { echo "❌ VERSION invalide : '$VERSION'" >&2; exit 2; }
    else
        is_semver "$VERSION" || usage
    fi
fi

# ── sous-modules : dir interne → dépôt affiché (lien poulidor-hub/<repo>) ───
SUBMODULES=(
    "HUB_base:HUB"
    "HUBsocle:HUBsocle"
    "HUBapp_TEMPLATE_base:HUBapp-template"
    "HUBCSS:HUBCSS"
    "hubctl_src:hubctl"
    "hub-mcp:hub-mcp"
)

# version_au_pointeur <dir> — version du sous-module au commit pointé par le
# méta (git ls-tree HEAD), jamais au checkout. Retours : 0 = version sur
# stdout ; 1 = erreur fatale (message déjà affiché) ; 2 = pas un sous-module
# de ce dépôt (l'appelant ignore l'entrée — forks, fixtures). Ordre de
# lecture : VERSION, puis pyproject.toml (hub-mcp), puis package.json (HUBCSS).
version_au_pointeur() {
    local dir="$1" sha v
    sha="$(git ls-tree HEAD -- "$dir" | awk '{print $3}')"
    if [ -z "$sha" ]; then
        return 2
    fi
    if ! git -C "$dir" rev-parse --git-dir > /dev/null 2>&1; then
        echo "❌ $dir : sous-module déclaré mais non initialisé (git submodule update --init)" >&2
        return 1
    fi
    v="$(git -C "$dir" show "${sha}:VERSION" 2>/dev/null | head -n1)" || v=""
    if [ -z "$v" ]; then
        v="$(git -C "$dir" show "${sha}:pyproject.toml" 2>/dev/null | sed -n 's/^version = "\([^"]*\)".*/\1/p' | head -n1)"
    fi
    if [ -z "$v" ]; then
        v="$(git -C "$dir" show "${sha}:package.json" 2>/dev/null | sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' | head -n1)"
    fi
    if [ -z "$v" ]; then
        echo "❌ $dir : ni VERSION, ni pyproject.toml, ni package.json au pointeur ${sha:0:7}" >&2
        return 1
    fi
    printf '%s\n' "$v"
}

# ── collecte des cibles ──────────────────────────────────────────────
guide_js="docs/guide-hub/assets/guide.js"
readme="README.md"
targets=()
[ -f "$readme" ] && targets+=("$readme")
[ -f "$guide_js" ] && targets+=("$guide_js")
if [ -d docs/guide-hub ]; then
    while IFS= read -r f; do targets+=("$f"); done < <(grep -rl 'data-parc-version' docs/guide-hub --include='*.html' 2>/dev/null | sort)
fi

if [ "${#targets[@]}" -eq 0 ]; then
    info "aucun fichier cible trouvé (hors méta-repo ?) — rien à faire"
    exit 0
fi

# ── badges sous-modules : versions aux pointeurs, collectées AVANT écriture ─
declare -A SM_VERSION=()   # dépôt affiché → version au pointeur
sm_lus=0
for entree in "${SUBMODULES[@]}"; do
    dir="${entree%%:*}"
    repo="${entree##*:}"
    rc=0
    v="$(version_au_pointeur "$dir")" || rc=$?
    if [ "$rc" -eq 2 ]; then
        info "$dir : pas un sous-module de ce dépôt — badge ignoré"
        continue
    fi
    if [ "$rc" -ne 0 ]; then
        exit "$rc"          # refus : message déjà affiché par le helper
    fi
    if ! grep -q -- "](https://github.com/poulidor-hub/${repo})" "$readme" 2>/dev/null; then
        echo "❌ README : pas de ligne de badge pour ${repo} (lien poulidor-hub/${repo} introuvable)" >&2
        exit 1
    fi
    SM_VERSION["$repo"]="$v"
    sm_lus=$((sm_lus + 1))
done

# ── --check : comparaison sans écriture ──────────────────────────────
if [ "$CHECK" -eq 1 ]; then
    drift=0
    for f in "${targets[@]}"; do
        if grep -q -- "data-parc-version>${VERSION}<" "$f" 2>/dev/null \
           || grep -q -- "PARC_VERSION = \"${VERSION}\"" "$f" 2>/dev/null \
           || [ "$(sed -n '/\*\*POULIDOR\*\*/{s|.*badge/version-\([0-9.]*\)-blue.*|\1|p;}' "$f" 2>/dev/null)" = "$VERSION" ]; then
            ok "${f} → ${VERSION}"
        else
            shown="$(sed -n '/\*\*POULIDOR\*\*/{s|.*badge/version-\([0-9.]*\)-blue.*|\1|p;}' "$f" 2>/dev/null | head -n1)"
            echo "❌ ${f} — en retard : affiche '${shown:-?}' au lieu de '${VERSION}'" >&2
            drift=1
        fi
    done
    for repo in "${!SM_VERSION[@]}"; do
        shown="$(sed -n "\|](https://github.com/poulidor-hub/${repo})|{s|.*badge/version-\([0-9.]*\)-blue.*|\1|p;}" "$readme" | head -n1)"
        if [ "$shown" = "${SM_VERSION[$repo]}" ]; then
            ok "badge ${repo} → ${SM_VERSION[$repo]}"
        else
            echo "❌ badge ${repo} — en retard : affiche '${shown:-absent}' au lieu de '${SM_VERSION[$repo]}' (pointeur)" >&2
            drift=1
        fi
    done
    if [ "$drift" -eq 0 ]; then
        ok "version affichée en phase avec VERSION (${VERSION}) et pointeurs des sous-modules"
    else
        echo "❌ drift de la version affichée — lancez : bash scripts/sync-parc-version.sh ${VERSION}" >&2
    fi
    exit "$drift"
fi

# ── sync : écriture ──────────────────────────────────────────────────
changed=0
for f in "${targets[@]}"; do
    before="$(md5sum "$f" | cut -d' ' -f1)"
    sed -i \
        -e "s|data-parc-version>[^<]*<|data-parc-version>${VERSION}<|g" \
        -e "s|var PARC_VERSION = \"[^\"]*\";|var PARC_VERSION = \"${VERSION}\";|g" \
        -e "/\*\*POULIDOR\*\*/s|badge/version-[0-9.]*-blue|badge/version-${VERSION}-blue|g" \
        "$f"
    if [ "$(md5sum "$f" | cut -d' ' -f1)" != "$before" ]; then
        echo "   ✏️  ${f} → ${VERSION}"
        changed=$((changed + 1))
    fi
done

# badges sous-modules : collecte déjà validée (versions + lignes) → écriture
if [ "$sm_lus" -gt 0 ]; then
    sed_args=()
    for repo in "${!SM_VERSION[@]}"; do
        sed_args+=(-e "\|](https://github.com/poulidor-hub/${repo})|s|badge/version-[0-9.]*-blue|badge/version-${SM_VERSION[$repo]}-blue|g")
    done
    before="$(md5sum "$readme" | cut -d' ' -f1)"
    sed -i "${sed_args[@]}" "$readme"
    if [ "$(md5sum "$readme" | cut -d' ' -f1)" != "$before" ]; then
        echo "   ✏️  ${readme} → badges sous-modules (${sm_lus} lus aux pointeurs)"
        changed=$((changed + 1))
    fi
fi

if [ "$changed" -eq 0 ]; then
    ok "rien à faire — version affichée déjà en ${VERSION}"
else
    ok "${changed} fichier(s) resynchronisé(s) sur ${VERSION} — à inclure au commit de release"
fi
exit 0

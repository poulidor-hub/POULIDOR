#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 POULIDOR Audit & Développement (Valérian Poulidor)

# official-org.sh — bibliothèque : organisation GitHub « officielle » du parc
# et URL HTTPS du dépôt méta, dérivées du dépôt courant.
#
# Open source : les scripts du parc tournent tels quels sur un checkout privé
# (org interne, dépôts privés) comme sur un clone public (org publique). Une
# organisation écrite en constante ne serait juste que dans l'un des deux
# mondes : elle se dérive donc du dépôt d'où CE checkout provient — c'est
# l'org des remotes, privée en interne, publique sur un clone public.
#
# Ordre de résolution de official_org :
#   1. POULIDOR_OFFICIAL_ORG (contournement explicite, environnement exotique) ;
#   2. l'org du remote origin du dépôt courant (git remote get-url origin) ;
#   3. l'org des URLs de sous-modules du .gitmodules du dépôt courant
#      (déploiement amputé de son origin) ;
#   4. échec (rend 1) : à l'appelant de garder son défaut historique.
#
# official_meta_url rend l'URL HTTPS github.com du dépôt méta, même mécanisme :
#   1. POULIDOR_META_URL (contournement explicite) ;
#   2. l'URL origin du dépôt courant, rendue en HTTPS quand elle est github.com ;
#   3. échec (rend 1).
#
# Seules les URLs github.com sont reconnues (HTTPS, git@hôte:chemin, ssh://) :
# c'est l'hébergement du parc ; les contournements couvrent le reste.
#
# Le dépôt « courant » est celui du répertoire de travail au moment de l'appel :
# l'appelant se place à la racine de son dépôt avant d'appeler (ou passe un
# dépôt explicite à org_of).
#
# À sourcer, ne s'exécute pas seul : source scripts/lib/official-org.sh
# Test : scripts/tests/test_official_org.sh

# org_of <url> : l'organisation GitHub de l'URL — l'avant-dernier segment du
# chemin du dépôt. Sur la sortie standard, sans fin de ligne. Rend 1 si l'URL
# n'est pas une URL github.com reconnue (autre hôte, chemin local…).
org_of() {
    local chemin="${1:-}"
    case "$chemin" in
        https://github.com/*|ssh://git@github.com/*|git@github.com:*) ;;
        *) return 1 ;;
    esac
    case "$chemin" in
        *://*) ;;
        *:*)   chemin="${chemin/:/\/}" ;;   # forme scp-like git@hôte:chemin : le « : » vaut « / »
    esac
    printf '%s' "$(basename "$(dirname "${chemin%.git}")")"
}

# official_org : l'organisation officielle du parc pour CE checkout (cf. en-tête).
# Sur la sortie standard, sans fin de ligne ; rend 1 si indéterminable.
official_org() {
    if [ -n "${POULIDOR_OFFICIAL_ORG:-}" ]; then printf '%s' "$POULIDOR_OFFICIAL_ORG"; return 0; fi
    local url org
    # L'URL BRUTE du remote (git config), pas l'URL effective : `git remote
    # get-url` rend l'URL réécrite par les règles insteadOf locales, qui ne
    # dit rien de l'org du dépôt d'origine.
    url="$(git config --get remote.origin.url 2>/dev/null || git remote get-url origin 2>/dev/null || true)"
    if [ -n "$url" ] && org="$(org_of "$url")" && [ -n "$org" ]; then
        printf '%s' "$org"; return 0
    fi
    if [ -f .gitmodules ]; then
        while IFS= read -r url; do
            [ -n "$url" ] || continue
            if org="$(org_of "$url")" && [ -n "$org" ]; then
                printf '%s' "$org"; return 0
            fi
        done < <(git config --file .gitmodules --get-regexp '^submodule\.[^.]+\.url$' 2>/dev/null \
                 | awk '{print $2}')
    fi
    return 1
}

# official_meta_url : l'URL HTTPS github.com du dépôt méta officiel pour CE
# checkout (cf. en-tête). Sur la sortie standard, sans fin de ligne ; rend 1
# si indéterminable.
official_meta_url() {
    if [ -n "${POULIDOR_META_URL:-}" ]; then printf '%s' "$POULIDOR_META_URL"; return 0; fi
    local url
    # URL brute (cf. official_org) : les règles insteadOf locales ne doivent
    # pas déguiser l'org du dépôt d'origine.
    url="$(git config --get remote.origin.url 2>/dev/null || git remote get-url origin 2>/dev/null || true)"
    case "$url" in
        https://github.com/*)   printf '%s' "$url" ;;
        git@github.com:*)       printf 'https://github.com/%s' "${url#git@github.com:}" ;;
        ssh://git@github.com/*) printf 'https://github.com/%s' "${url#ssh://git@github.com/}" ;;
        *) return 1 ;;
    esac
}

#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 POULIDOR Audit & Développement (Valérian Poulidor)

# pre-push-version-guard — dernier rempart anti-écrasement croisé (parc POULIDOR).
#
# Deux gardes, dans l'ordre :
#
# 1. Régression (historique, toutes les branches) : refuse tout push qui
#    ferait RÉGRESSER le fichier VERSION par rapport à la branche distante
#    (deux sessions releaseant en parallèle : incident 2026-10-04, VERSION
#    0.71.6 poussée après 0.71.7 par une autre session).
#
# 2. Contrôle complet des versions (branchement T3, conception task-12 §3.2) :
#    un push vers main qui change VERSION est un push de release — lance
#    « hubctl release check » (C1–C8 et R1 ; l'ordre du CHANGELOG, C4, reste
#    informationnel en mode par défaut). hubctl est cherché à la racine du
#    dépôt (./hubctl, convention du parc) puis dans le PATH. Indisponible :
#    avertissement et fallback sur la garde de régression seule. Contrôles en
#    échec (sortie 1) ou analyse impossible (sortie ≥ 2, style oss-guard) :
#    push refusé. Un push vers main qui ne change pas VERSION (doc, hotfix
#    sans release) ne déclenche pas ce contrôle.
#
# Installation : bash scripts/install-version-guard.sh  (depuis la racine du dépôt)
# Comportement : exit 1 et message actionnable si régression ou contrôle en
#                échec ; silencieux si VERSION absent d'un côté (branche sans
#                release).
#
# stdin (contrat git pre-push) : <local_ref> <local_oid> <remote_ref> <remote_oid>

set -euo pipefail

regression_detected=0
release_vers_main=0

while read -r local_ref local_oid remote_ref remote_oid; do
    # Ne concerne que les branches
    case "$local_ref" in refs/heads/*) ;; *) continue ;; esac
    branch="${local_ref#refs/heads/}"

    local_version="$(git show "${local_oid}:VERSION" 2>/dev/null | tr -d '[:space:]' || true)"
    remote_version="$(git show "${remote_oid}:VERSION" 2>/dev/null | tr -d '[:space:]' || true)"

    # VERSION absent d'un côté : rien à comparer (branche sans release,
    # suppression de fichier, dépôt neuf)
    [ -z "$local_version" ] && continue
    # Push de release vers main ? Le contrôle complet s'appliquera après la
    # boucle (VERSION a changé entre le distant et ce qui est poussé).
    if [ "$remote_ref" = "refs/heads/main" ] && [ "$local_version" != "${remote_version:-}" ]; then
        release_vers_main=1
    fi
    [ -z "$remote_version" ] && continue

    # Régression ? (le plus petit des deux doit être remote, pas local)
    smallest="$(printf '%s\n%s\n' "$local_version" "$remote_version" | sort -V | head -n1)"
    if [ "$smallest" = "$local_version" ] && [ "$local_version" != "$remote_version" ]; then
        echo "❌ PUSH REFUSÉ — régression de VERSION sur la branche '${branch}' :" >&2
        echo "   local  : ${local_version}" >&2
        echo "   origin : ${remote_version}" >&2
        echo "   Une autre session a poussé une release plus récente pendant votre travail." >&2
        echo "   → git pull origin ${branch} (résolvez VERSION/CHANGELOG si conflit)," >&2
        echo "     re-bumpez si nécessaire, puis re-pushez." >&2
        regression_detected=1
    fi
done

# ── Garde 2 : contrôle complet des versions sur un push de release vers main ─
if [ "$release_vers_main" -eq 1 ]; then
    racine="$(git rev-parse --show-toplevel 2>/dev/null || true)"
    hubctl_bin=""
    if [ -n "$racine" ] && [ -x "$racine/hubctl" ]; then
        hubctl_bin="$racine/hubctl"
    elif command -v hubctl >/dev/null 2>&1; then
        hubctl_bin="$(command -v hubctl)"
    fi
    if [ -z "$hubctl_bin" ]; then
        echo "⚠ version-guard : hubctl introuvable (ni ./hubctl à la racine du dépôt, ni dans le PATH)." >&2
        echo "  Push de release : contrôle complet des versions non exécuté — garde de régression seule." >&2
    else
        echo "version-guard : push de release vers main — « hubctl release check »…"
        # hubctl lance ses propres commandes git : ne pas lui laisser les
        # variables d'environnement du hook (cf. install-hooks.sh). --root
        # explicite : le wrapper ./hubctl se place dans hubctl_src avant
        # d'exécuter la CLI, et release check dérive sa racine du répertoire
        # courant — sans --root, un push de release d'UN AUTRE dépôt du parc
        # contrôlerait hubctl_src au lieu du dépôt poussé.
        set +e
        (cd "${racine:-.}" && env -u GIT_DIR -u GIT_WORK_TREE -u GIT_INDEX_FILE \
            "$hubctl_bin" release check --root "${racine:-$(pwd)}") >&2
        rc=$?
        set -e
        if [ "$rc" -eq 0 ]; then
            echo "✓ version-guard : hubctl release check : OK."
        elif [ "$rc" -eq 1 ]; then
            echo "❌ PUSH REFUSÉ — hubctl release check a trouvé des contrôles en échec (ci-dessus)." >&2
            echo "   Applique les remèdes affichés, ou repousse la release, puis re-pushe." >&2
            exit 1
        else
            echo "❌ PUSH REFUSÉ — hubctl release check n'a pas pu analyser le dépôt (code $rc)." >&2
            exit 1
        fi
    fi
fi

exit "$regression_detected"

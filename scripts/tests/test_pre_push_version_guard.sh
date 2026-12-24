#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 POULIDOR Audit & Développement (Valérian Poulidor)

# test_pre_push_version_guard.sh — régression : le hook pre-push version-guard
# refuse la régression de VERSION (garde historique) et, sur un push de release
# vers main, branche « hubctl release check » (T3) — avec repli clair quand
# hubctl est indisponible, refus en échec comme sur analyse impossible, et
# aucun déclenchement hors push de release vers main.
#
# Fixture, tout local : un dépôt d'origine bare, des clones de travail, et un
# hubctl factice (stub) posé à la racine du clone — le hook cherche ./hubctl
# avant le PATH. Le cas de bout en bout passe par un vrai « git push --force »
# avec le hook installé dans .git/hooks.
#
# Toutes les valeurs de ce test sont factices.
set -euo pipefail

SCRIPTS="$(cd "$(dirname "$0")/.." && pwd)"
HOOK="$SCRIPTS/hooks/pre-push-version-guard.sh"

fail() { echo "❌ FAIL: $*" >&2; exit 1; }
pass() { echo "✅ $*"; }

TMP="$(mktemp -d "${TMPDIR:-/tmp}/version-guard-test.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP/home"
export GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0 GIT_TERMINAL_PROMPT=0
mkdir -p "$HOME"
git config --global user.name test
git config --global user.email test@example.org

ORIGIN="$TMP/origin.git"
CLONE="$TMP/clone"          # invocations directes du hook (stdin fabriqué)
E2E="$TMP/e2e"              # push réel, hook installé dans .git/hooks
STUB_LOG="$TMP/stub.log"

[ -f "$HOOK" ] || fail "hook absent : $HOOK"

# ── Fixture ──────────────────────────────────────────────────────────────────
git init -q -b main --bare "$ORIGIN"
git clone -q "$ORIGIN" "$CLONE"
echo base > "$CLONE/base.txt"
git -C "$CLONE" add -A
git -C "$CLONE" commit -q -m base
echo 0.71.6 > "$CLONE/VERSION"
git -C "$CLONE" add -A
git -C "$CLONE" commit -q -m "0.71.6"
SHA_0716="$(git -C "$CLONE" rev-parse HEAD)"
echo 0.71.7 > "$CLONE/VERSION"
git -C "$CLONE" add -A
git -C "$CLONE" commit -q -m "0.71.7"
SHA_0717="$(git -C "$CLONE" rev-parse HEAD)"
echo 0.71.8 > "$CLONE/VERSION"
git -C "$CLONE" add -A
git -C "$CLONE" commit -q -m "0.71.8"
SHA_0718="$(git -C "$CLONE" rev-parse HEAD)"
# Le commit « même VERSION » : contenu différent, numéro inchangé.
echo doc > "$CLONE/doc.txt"
git -C "$CLONE" add -A
git -C "$CLONE" commit -q -m "doc sans release"
SHA_DOC="$(git -C "$CLONE" rev-parse HEAD)"
git -C "$CLONE" push -q origin "main:refs/heads/main"

# hubctl factice : journalise son argument et rend STUB_RC (0 par défaut).
stub_hubctl() {  # stub_hubctl <dépôt>
    printf '#!/usr/bin/env bash\necho "STUB $*" >> "%s"\nexit ${STUB_RC:-0}\n' \
        "$STUB_LOG" > "$1/hubctl"
    chmod +x "$1/hubctl"
}
enlever_stub() { rm -f "$1/hubctl"; }

invoquer() {  # invoquer <dépôt> <sha local> <ref distante> <sha distant> [rc hubctl] : le hook sur stdin ; renseigne RC et OUT
    local depot="$1" lsha="$2" rref="$3" rsha="$4" stubrc="${5:-0}"
    set +e
    OUT="$(cd "$depot" && export STUB_RC="$stubrc" && printf 'refs/heads/main %s %s %s\n' "$lsha" "$rref" "$rsha" \
        | bash "$HOOK" 2>&1)"; RC=$?
    set -e
}
vide_log() { : > "$STUB_LOG"; }

doit_refuser() {  # doit_refuser <libellé> [fragment attendu…]
    local libelle="$1" f; shift
    echo "$libelle : rc=$RC"
    printf '%s\n' "$OUT" | sed 's/^/    /'
    [ "$RC" -eq 1 ] || fail "$libelle : le hook rend $RC au lieu de 1"
    for f in "$@"; do printf '%s\n' "$OUT" | grep -qF -- "$f" || fail "$libelle : sortie sans « $f »"; done
}
doit_accepter() {  # doit_accepter <libellé> [fragment attendu…]
    local libelle="$1" f; shift
    echo "$libelle : rc=$RC"
    [ "$RC" -eq 0 ] || { printf '%s\n' "$OUT" | sed 's/^/    /'; fail "$libelle : le hook rend $RC au lieu de 0"; }
    for f in "$@"; do printf '%s\n' "$OUT" | grep -qF -- "$f" || fail "$libelle : sortie sans « $f »"; done
}

# ── Garde 1 : régression de VERSION (historique, sans hubctl) ────────────────
enlever_stub "$CLONE"
invoquer "$CLONE" "$SHA_0716" refs/heads/main "$SHA_0717"
doit_refuser "1 régression refusée" "PUSH REFUSÉ" "régression de VERSION" "local  : 0.71.6" "origin : 0.71.7"
grep -q "hubctl introuvable" <<< "$OUT" && pass "1 régression : push de release signalé (hubctl absent)" \
    || fail "1 régression : le message de repli hubctl manque"

# ── Garde 2 : push de release vers main ──────────────────────────────────────
invoquer "$CLONE" "$SHA_0718" refs/heads/main "$SHA_0717"
doit_accepter "2 progression sans hubctl" "hubctl introuvable" "garde de régression seule"

stub_hubctl "$CLONE"
vide_log
invoquer "$CLONE" "$SHA_0718" refs/heads/main "$SHA_0717"
doit_accepter "3 release vers main, hubctl OK" "release check" "OK"
# --root explicite : sans lui, le wrapper ./hubctl (qui se place dans
# hubctl_src) ferait contrôler hubctl_src au lieu du dépôt poussé.
grep -qF "STUB release check --root $CLONE" "$STUB_LOG" || fail "3 : le stub hubctl n'a pas reçu « release check --root <dépôt poussé> » — $(cat "$STUB_LOG")"

vide_log
invoquer "$CLONE" "$SHA_0718" refs/heads/main "$SHA_0717" 1
doit_refuser "4 release vers main, contrôles en échec" "contrôles en échec"
grep -qF "STUB release check" "$STUB_LOG" || fail "4 : hubctl non invoqué"

vide_log
invoquer "$CLONE" "$SHA_0718" refs/heads/main "$SHA_0717" 2
doit_refuser "5 release vers main, analyse impossible" "n'a pas pu analyser"

# ── Hors périmètre : pas un push de release vers main ────────────────────────
vide_log
set +e
OUT="$(cd "$CLONE" && printf 'refs/heads/feat %s refs/heads/feat %s\n' "$SHA_0718" "$SHA_0717" \
    | STUB_RC=1 bash "$HOOK" 2>&1)"; RC=$?
set -e
doit_accepter "6 branche non main : hubctl non déclenché"
[ -s "$STUB_LOG" ] && fail "6 : hubctl invoqué pour une branche non main"

vide_log
set +e
OUT="$(cd "$CLONE" && printf 'refs/heads/main %s refs/heads/main %s\n' "$SHA_DOC" "$SHA_0718" \
    | STUB_RC=1 bash "$HOOK" 2>&1)"; RC=$?
set -e
doit_accepter "7 main sans changement de VERSION : hubctl non déclenché"
[ -s "$STUB_LOG" ] && fail "7 : hubctl invoqué alors que VERSION n'a pas changé"

vide_log
set +e
OUT="$(cd "$CLONE" && printf 'refs/heads/main %s refs/heads/main %s\n' \
    0000000000000000000000000000000000000000 "$SHA_0718" | bash "$HOOK" 2>&1)"; RC=$?
set -e
doit_accepter "8 suppression de ref : rien à comparer"

# ── Bout en bout : vrai git push avec le hook installé ───────────────────────
git clone -q "$ORIGIN" "$E2E"
mkdir -p "$E2E/.git/hooks"
install -m 0755 "$HOOK" "$E2E/.git/hooks/pre-push"
# Remonter le clone derrière origin/main : VERSION locale plus ancienne.
git -C "$E2E" reset -q --hard "$SHA_0716"
PATH_ORIG="$(printf '%s' "$PATH")"
set +e
OUT="$(cd "$E2E" && PATH="/usr/bin:/bin" git push --force origin main 2>&1)"; RC=$?
set -e
echo "9 push forcé en régression : rc=$RC"
printf '%s\n' "$OUT" | sed 's/^/    /'
[ "$RC" -ne 0 ] || fail "9 : le push en régression est passé"
printf '%s\n' "$OUT" | grep -qF "régression de VERSION" || fail "9 : le refus ne cite pas la régression"

echo 0.71.9 > "$E2E/VERSION"
git -C "$E2E" add -A
git -C "$E2E" commit -q -m "0.71.9"
set +e
OUT="$(cd "$E2E" && PATH="/usr/bin:/bin" git push --force origin main 2>&1)"; RC=$?
set -e
echo "9 push de release accepté (sans hubctl) : rc=$RC"
printf '%s\n' "$OUT" | sed 's/^/    /'
[ "$RC" -eq 0 ] || fail "9 : le push de release a été refusé"
printf '%s\n' "$OUT" | grep -qF "hubctl introuvable" || fail "9 : le message de repli hubctl manque"

# Et avec un hubctl en échec : le push réel est refusé.
stub_hubctl "$E2E"
echo 0.72.0 > "$E2E/VERSION"
git -C "$E2E" add -A
git -C "$E2E" commit -q -m "0.71.9"
set +e
OUT="$(cd "$E2E" && PATH="/usr/bin:/bin" STUB_RC=1 git push --force origin main 2>&1)"; RC=$?
set -e
echo "9 push de release refusé (hubctl en échec) : rc=$RC"
printf '%s\n' "$OUT" | sed 's/^/    /'
[ "$RC" -ne 0 ] || fail "9 : le push est passé malgré hubctl en échec"
printf '%s\n' "$OUT" | grep -qF "contrôles en échec" || fail "9 : le refus ne cite pas hubctl"

pass "pre-push-version-guard : 9 cas verts"

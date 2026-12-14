#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 POULIDOR Audit & Développement (Valérian Poulidor)

# test_sync_parc_version.sh — régression : sync-parc-version resynchronise les
# badges de version des SOUS-MODULES du README sur les versions AUX POINTERS
# commités (jamais aux checkouts, qui peuvent être décalés dans un parc en
# travail), refuse un sous-module déclaré non initialisé, lit VERSION puis
# pyproject.toml puis package.json, et n'écrit rien si une ligne de badge
# manque. Le badge du méta lui-même reste régi par VERSION (comportement
# historique, non régressé ici).
#
# Fixture : méta de test avec deux sous-modules réels (HUB_base, hub-mcp) et
# un README au format exact du tableau public, plus un README de PROFIL ORG
# (clone local du dépôt public .github, à côté du méta) dont les badges doivent
# être resynchronisés dans la même commande — POULIDOR compris. Tout est
# factice et local.
set -euo pipefail

SCRIPTS="$(cd "$(dirname "$0")/.." && pwd)"
SYNC="$SCRIPTS/sync-parc-version.sh"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/oss-test-sync-parc.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0

fail() { echo "❌ FAIL: $*" >&2; exit 1; }
pass() { echo "✅ $*"; }

[ -f "$SYNC" ] || fail "scripts/sync-parc-version.sh absent"

# ── helpers de lecture des badges ────────────────────────────────────────────
# badge d'une ligne composant (identifiée par le lien poulidor-hub/<repo>)
badge() {
    sed -n "\|](https://github.com/poulidor-hub/$2)|{s|.*badge/version-\([^)]*\)-blue.*|\1|p;}" "$1/README.md"
}
# badge de la ligne du méta (identifiée par **POULIDOR**)
meta_badge() {
    sed -n '/\*\*POULIDOR\*\*/{s|.*badge/version-\([^)]*\)-blue.*|\1|p;}' "$1/README.md"
}
# badge du README org (fichier profile/README.md du dépôt .github fixture)
org_badge() {
    sed -n "\|](https://github.com/poulidor-hub/$1)|{s|.*badge/version-\([^)]*\)-blue.*|\1|p;}" "$TMP/poulidor-hub.github/profile/README.md"
}

# ── fixture : deux composants, un méta, deux sous-modules ───────────────────
git init -q --bare -b main "$TMP/HUB_base.git"
git init -q -b main "$TMP/HUB_base"
git -C "$TMP/HUB_base" config user.email test@local
git -C "$TMP/HUB_base" config user.name test
echo "1.2.3" > "$TMP/HUB_base/VERSION"
git -C "$TMP/HUB_base" add VERSION
git -C "$TMP/HUB_base" commit -qm "composant HUB_base 1.2.3"
git -C "$TMP/HUB_base" push -q "$TMP/HUB_base.git" HEAD:main

git init -q --bare -b main "$TMP/hub-mcp.git"
git init -q -b main "$TMP/hub-mcp"
git -C "$TMP/hub-mcp" config user.email test@local
git -C "$TMP/hub-mcp" config user.name test
printf '[project]\nname = "hub_mcp"\nversion = "0.9.1"\n' > "$TMP/hub-mcp/pyproject.toml"
git -C "$TMP/hub-mcp" add pyproject.toml
git -C "$TMP/hub-mcp" commit -qm "hub-mcp 0.9.1 (pyproject, pas de VERSION)"
git -C "$TMP/hub-mcp" push -q "$TMP/hub-mcp.git" HEAD:main

git init -q -b main "$TMP/meta"
git -C "$TMP/meta" config user.email test@local
git -C "$TMP/meta" config user.name test
echo "5.0.0" > "$TMP/meta/VERSION"
cat > "$TMP/meta/README.md" <<'EOF'
# Méta de test

| Dépôt | Rôle | Version |
|-------|------|---------|
| [`HUB`](https://github.com/poulidor-hub/HUB) | Le Hub | ![version](https://img.shields.io/badge/version-0.4.0-rc1-blue) |
| [`hub-mcp`](https://github.com/poulidor-hub/hub-mcp) | Serveur MCP | ![version](https://img.shields.io/badge/version-9.9.9-blue) |
| **POULIDOR** (ce dépôt) | Méta-dépôt | ![version](https://img.shields.io/badge/version-4.0.0-blue) |
EOF
git -C "$TMP/meta" add README.md VERSION
git -C "$TMP/meta" commit -qm "méta initial"
git -C "$TMP/meta" -c protocol.file.allow=always submodule add -q "$TMP/HUB_base.git" HUB_base
git -C "$TMP/meta" -c protocol.file.allow=always submodule add -q "$TMP/hub-mcp.git" hub-mcp
git -C "$TMP/meta" commit -qm "sous-modules"

# le script lit VERSION/README/git du dépôt COURANT : tout le test se joue dans la fixture
cd "$TMP/meta"

# README du profil org (clone public .github à côté du parc), versions volontairement dérivées
mkdir -p "$TMP/poulidor-hub.github/profile"
cat > "$TMP/poulidor-hub.github/profile/README.md" <<'EOF'
# POULIDOR — profil de test

| Dépôt | Rôle | Version |
|---|---|---|
| [`HUB`](https://github.com/poulidor-hub/HUB) | Le Hub | ![v](https://img.shields.io/badge/version-8.8.8-blue) |
| [`hub-mcp`](https://github.com/poulidor-hub/hub-mcp) | Serveur MCP | ![v](https://img.shields.io/badge/version-8.8.8-blue) |
| [`POULIDOR`](https://github.com/poulidor-hub/POULIDOR) | Méta-dépôt | ![v](https://img.shields.io/badge/version-4.4.4-blue) |
EOF
org_avant="$(md5sum "$TMP/poulidor-hub.github/profile/README.md" | cut -d' ' -f1)"

# ── 1. sync puis --check : les trois badges sont justes ─────────────────────
bash "$SYNC" 5.0.0 > "$TMP/sync1.log" 2>&1 \
    || fail "sync 5.0.0 a échoué : $(cat "$TMP/sync1.log")"
[ "$(badge "$TMP/meta" HUB)" = "1.2.3" ] \
    || fail "badge HUB = '$(badge "$TMP/meta" HUB)' au lieu de '1.2.3' (versions lues aux pointeurs)"
[ "$(badge "$TMP/meta" hub-mcp)" = "0.9.1" ] \
    || fail "badge hub-mcp = '$(badge "$TMP/meta" hub-mcp)' au lieu de '0.9.1' (lecture pyproject.toml faute de VERSION)"
[ "$(meta_badge "$TMP/meta")" = "5.0.0" ] \
    || fail "badge méta = '$(meta_badge "$TMP/meta")' au lieu de '5.0.0' (comportement historique régressé)"
bash "$SYNC" --check > "$TMP/check1.log" 2>&1 \
    || fail "--check devrait être vert après sync : $(cat "$TMP/check1.log")"
grep -q "poulidor-hub.github" "$TMP/check1.log" \
    || fail "--check doit couvrir le README org : $(cat "$TMP/check1.log")"
pass "sync + --check : badges HUB 1.2.3, hub-mcp 0.9.1 (pyproject), méta 5.0.0, org couvert"

# ── 1bis. le README org est resynchronisé dans la même commande ─────────────
[ "$(org_badge "HUB")" = "1.2.3" ] \
    || fail "badge org HUB = '$(org_badge "HUB")' au lieu de '1.2.3'"
[ "$(org_badge "hub-mcp")" = "0.9.1" ] \
    || fail "badge org hub-mcp = '$(org_badge "hub-mcp")' au lieu de '0.9.1'"
[ "$(org_badge "POULIDOR")" = "5.0.0" ] \
    || fail "badge org POULIDOR = '$(org_badge "POULIDOR")' au lieu de '5.0.0'"
pass "README org resynchronisé : HUB 1.2.3, hub-mcp 0.9.1, POULIDOR 5.0.0"

# ── 2. pointeur avancé sans resync : --check rouge et cite le repo ──────────
# le commit se fait DANS le checkout sous-module (comme un mainteneur), puis
# le méta enregistre le nouveau pointeur.
echo "2.0.0" > "$TMP/meta/HUB_base/VERSION"
git -C "$TMP/meta/HUB_base" add VERSION
git -C "$TMP/meta/HUB_base" -c user.email=test@local -c user.name=test commit -qm "composant HUB_base 2.0.0"
git -C "$TMP/meta/HUB_base" push -q "$TMP/HUB_base.git" HEAD:main
git -C "$TMP/meta" add HUB_base
git -C "$TMP/meta" commit -qm "pointeur HUB_base → 2.0.0 (checkout au commit 2.0.0)"
if bash "$SYNC" --check > "$TMP/check2.log" 2>&1; then
    fail "--check doit détecter le drift (badge HUB 1.2.3, pointeur 2.0.0)"
fi
grep -q "HUB" "$TMP/check2.log" \
    || fail "--check doit citer le repo en dérive : $(cat "$TMP/check2.log")"
pass "--check détecte le drift et cite HUB (pointeur 2.0.0 ≠ badge 1.2.3)"

# ── 3. resync avec checkout sous-module volontairement décalé ───────────────
# le checkout HUB_base retourne au commit 1.2.3 : le pointeur du méta reste
# sur 2.0.0 — le badge doit refléter le POINTEUR, pas le checkout.
git -C "$TMP/meta/HUB_base" reset -q --hard HEAD~1
bash "$SYNC" 5.0.0 > "$TMP/sync3.log" 2>&1 \
    || fail "sync avec checkout décalé a échoué : $(cat "$TMP/sync3.log")"
[ "$(badge "$TMP/meta" HUB)" = "2.0.0" ] \
    || fail "badge HUB = '$(badge "$TMP/meta" HUB)' : doit venir du POINTEUR (2.0.0), pas du checkout décalé (1.2.3)"
bash "$SYNC" --check > /dev/null 2>&1 \
    || fail "--check devrait être vert après resync sur pointeur"
[ "$(org_badge "HUB")" = "2.0.0" ] \
    || fail "badge org HUB = '$(org_badge "HUB")' : le pointeur, pas le checkout décalé"
pass "resync avec checkout décalé : badge HUB = version du pointeur (2.0.0), org compris"

# ── 4. sous-module déclaré non initialisé : refus, README intact ────────────
rm -rf "$TMP/meta/HUB_base" "$TMP/meta/.git/modules/HUB_base"
avant="$(md5sum "$TMP/meta/README.md" | cut -d' ' -f1)"
org_avant="$(md5sum "$TMP/poulidor-hub.github/profile/README.md" | cut -d' ' -f1)"
if bash "$SYNC" 5.0.0 > "$TMP/sync4.log" 2>&1; then
    fail "sync doit refuser un sous-module déclaré mais non initialisé"
fi
[ "$(md5sum "$TMP/meta/README.md" | cut -d' ' -f1)" = "$avant" ] \
    || fail "README modifié malgré le refus (aucune écriture partielle tolérée)"
[ "$(md5sum "$TMP/poulidor-hub.github/profile/README.md" | cut -d' ' -f1)" = "$org_avant" ] \
    || fail "README org modifié malgré le refus"
grep -qi "submodule update --init" "$TMP/sync4.log" \
    || fail "le refus doit indiquer le remède (git submodule update --init) : $(cat "$TMP/sync4.log")"
pass "sous-module non initialisé : refus net, README intact, remède indiqué"

# ── 5. ligne de badge absente : erreur nommée, aucun autre badge réécrit ────
git -C "$TMP/meta" -c protocol.file.allow=always submodule update -q --init
grep -v "poulidor-hub/hub-mcp" "$TMP/meta/README.md" > "$TMP/meta/README.court"
mv "$TMP/meta/README.court" "$TMP/meta/README.md"
# badge HUB volontairement faux : il ne doit PAS être réécrit par ce sync refusé
sed -i "\|](https://github.com/poulidor-hub/HUB)|s|badge/version-2.0.0-blue|badge/version-9.9.9-blue|" "$TMP/meta/README.md"
avant="$(md5sum "$TMP/meta/README.md" | cut -d' ' -f1)"
org_avant="$(md5sum "$TMP/poulidor-hub.github/profile/README.md" | cut -d' ' -f1)"
if bash "$SYNC" 5.0.0 > "$TMP/sync5.log" 2>&1; then
    fail "sync doit refuser quand la ligne d'un sous-module manque au README"
fi
[ "$(md5sum "$TMP/meta/README.md" | cut -d' ' -f1)" = "$avant" ] \
    || fail "README écrit malgré l'erreur (la collecte doit précéder toute écriture)"
[ "$(md5sum "$TMP/poulidor-hub.github/profile/README.md" | cut -d' ' -f1)" = "$org_avant" ] \
    || fail "README org écrit malgré l'erreur"
grep -q "hub-mcp" "$TMP/sync5.log" \
    || fail "l'erreur doit nommer le repo sans ligne (hub-mcp) : $(cat "$TMP/sync5.log")"
pass "ligne manquante : erreur nommée (hub-mcp), aucun badge écrit (méta et org)"

pass "test_sync_parc_version : 6/6"

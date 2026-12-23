#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 POULIDOR Audit & Développement (Valérian Poulidor)

# test_hub_commands.sh — régression : les commandes opencode /hub-on et /hub-off
# (.opencode/command/hub-on.md, hub-off.md) basculent la clé
# mcp.servers.hub.disabled d'opencode.json — et seulement elle.
#
# Bug 23/12/2026 : les deux commandes étaient la copie de celles du gabarit
# d'application, dont opencode.json porte mcp.hub.enabled. Celui du méta porte
# mcp.servers.hub.disabled : le script levait KeyError et n'écrivait rien.
#
# Le bloc python de chaque commande est extrait du Markdown et exécuté tel quel,
# depuis un répertoire factice qui contient opencode.json. Chaque cas compare le
# fichier obtenu à un fichier attendu écrit à la main (octet pour octet) : la clé
# basculée ou inscrite, rien d'autre — ni reformatage, ni date de modification
# quand il n'y a rien à changer. Toutes les fixtures sont factices.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
COMMANDS="$ROOT/.opencode/command"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/hub-commands-test.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

fail() { echo "❌ FAIL: $*" >&2; exit 1; }
pass() { echo "✅ $*"; }

# ── Les deux commandes, telles qu'un agent les exécute ───────────────────────
bloc() {
    awk -v tag="python3 - <<'EOF'" '
        $0 == tag { on = 1; print; next }
        on && $0 == "EOF" { print; exit }
        on { print }
    ' "$COMMANDS/$1.md"
}
ON="$(bloc hub-on)"
OFF="$(bloc hub-off)"
for c in on off; do
    if [ "$c" = on ]; then b="$ON"; else b="$OFF"; fi
    premiere="$(printf '%s\n' "$b" | head -1)"
    derniere="$(printf '%s\n' "$b" | tail -1)"
    if [ "$premiere" != "python3 - <<'EOF'" ] || [ "$derniere" != "EOF" ]; then
        fail "bloc python introuvable dans hub-$c.md"
    fi
done
pass "blocs python extraits de hub-on.md et hub-off.md"

script_de() {   # $1 = on | off → le bloc bash correspondant
    case "$1" in
        on) printf '%s\n' "$ON" ;;
        off) printf '%s\n' "$OFF" ;;
        *) fail "commande inconnue : $1" ;;
    esac
}

# joue <on|off> sur une fixture ; vérifie code, ligne de restitution, contenu.
# $4 : valeur attendue de la clé, en JSON (false | true).
jouer() {
    local attendu_texte="mcp.servers.hub.disabled = ${4^}" out=""
    rm -rf "$TMP/run" && mkdir "$TMP/run"
    cp "$2" "$TMP/run/opencode.json"
    if ! out="$(cd "$TMP/run" && bash -c "$(script_de "$1")" 2>"$TMP/err.log")"; then
        fail "$5 : $1 a échoué : $(tail -n 1 "$TMP/err.log")"
    fi
    [ "$out" = "$attendu_texte" ] || fail "$5 : $1 a affiché « $out » au lieu de « $attendu_texte »"
    cmp -s "$TMP/run/opencode.json" "$3" \
        || { diff "$3" "$TMP/run/opencode.json" >&2 || true; fail "$5 : $1 a écrit autre chose que la clé (diff attendu ↔ obtenu ci-dessus)"; }
    pass "$5 : $1"
}

# refuse <on|off> sur une fixture : la commande échoue et laisse le fichier intact.
refuser() {
    local out=""
    rm -rf "$TMP/run" && mkdir "$TMP/run"
    cp "$2" "$TMP/run/opencode.json"
    if out="$(cd "$TMP/run" && bash -c "$(script_de "$1")" 2>&1)"; then
        fail "$3 : $1 a réussi alors que la configuration est inutilisable"
    fi
    cmp -s "$TMP/run/opencode.json" "$2" || fail "$3 : $1 a modifié le fichier malgré l'erreur"
    pass "$3 : $1 refuse (${out##*$'\n'}) et laisse le fichier intact"
}

# ── Fixtures (factices) ──────────────────────────────────────────────────────
# Littéral JSON : la clé « $schema » n'a pas à être développée par le shell.
# shellcheck disable=SC2016
SCHEMA='  "$schema": "https://opencode.ai/config.json"'
# f1 : la forme d'opencode.json du méta — tableau en ligne, ligne de blancs,
# newline final, non-ASCII — avec deux leurres : une clé « hub » hors de
# « mcp » et, avant le bloc visé, un autre serveur qui porte AUSSI une clé
# « disabled ». Seule la clé de mcp.servers.hub doit bouger.
printf '%s\n' \
    '{' \
    "$SCHEMA," \
    '  "share": "déjà défini",' \
    '  "default_agent": {' \
    '    "hub": {' \
    '      "disabled": true' \
    '    }' \
    '  },' \
    '  "mcp": {' \
    '    "autre": {' \
    '      "type": "local",' \
    '      "command": ["npx", "-y", "exemple"],' \
    '      "disabled": true' \
    '    },' \
    '    ' \
    '    "servers": {' \
    '      "hub": {' \
    '        "type": "local",' \
    '        "command": [' \
    '          "bash",' \
    '          "mcp-hub.sh"' \
    '        ],' \
    '        "disabled": false' \
    '      }' \
    '    }' \
    '  }' \
    '}' > "$TMP/f1.json"
sed 's/^        "disabled": false$/        "disabled": true/' "$TMP/f1.json" > "$TMP/f1.off.json"
! cmp -s "$TMP/f1.json" "$TMP/f1.off.json" || fail "fixture f1 : ancre de la clé « disabled » de hub introuvable"

# f2 : bloc « hub » sans la clé → elle est ajoutée en dernier membre du bloc.
printf '%s\n' \
    '{' \
    '  "mcp": {' \
    '    "servers": {' \
    '      "hub": {' \
    '        "type": "local",' \
    '        "command": ["bash", "mcp-hub.sh"]' \
    '      }' \
    '    }' \
    '  }' \
    '}' > "$TMP/f2.json"
f2_attendu() {
    printf '%s\n' \
        '{' \
        '  "mcp": {' \
        '    "servers": {' \
        '      "hub": {' \
        '        "type": "local",' \
        '        "command": ["bash", "mcp-hub.sh"],' \
        "        \"disabled\": $1" \
        '      }' \
        '    }' \
        '  }' \
        '}'
}
f2_attendu false > "$TMP/f2.on.json"
f2_attendu true > "$TMP/f2.off.json"

# f3 : « servers » existe, sans « hub ».
printf '%s\n' '{' '  "mcp": {' '    "servers": {}' '  }' '}' > "$TMP/f3.json"
printf '%s\n' '{' '  "mcp": {' '    "servers": {"hub": {"disabled": false}}' '  }' '}' > "$TMP/f3.on.json"
printf '%s\n' '{' '  "mcp": {' '    "servers": {"hub": {"disabled": true}}' '  }' '}' > "$TMP/f3.off.json"

# f4 : « mcp » existe, sans « servers ».
printf '%s\n' \
    '{' \
    '  "mcp": {' \
    '    "autre": {' \
    '      "command": ["npx", "-y", "exemple"]' \
    '    }' \
    '  }' \
    '}' > "$TMP/f4.json"
f4_attendu() {
    printf '%s\n' \
        '{' \
        '  "mcp": {' \
        '    "autre": {' \
        '      "command": ["npx", "-y", "exemple"]' \
        '    },' \
        "    \"servers\": {\"hub\": {\"disabled\": $1}}" \
        '  }' \
        '}'
}
f4_attendu false > "$TMP/f4.on.json"
f4_attendu true > "$TMP/f4.off.json"

# f5 : racine sans « mcp ».
printf '%s\n' '{' "$SCHEMA" '}' > "$TMP/f5.json"
printf '%s\n' \
    '{' \
    "$SCHEMA," \
    '  "mcp": {"servers": {"hub": {"disabled": false}}}' \
    '}' > "$TMP/f5.on.json"
printf '%s\n' \
    '{' \
    "$SCHEMA," \
    '  "mcp": {"servers": {"hub": {"disabled": true}}}' \
    '}' > "$TMP/f5.off.json"

# f6 : fichier compact, sur une ligne.
printf '%s\n' '{"a": 1}' > "$TMP/f6.json"
printf '%s\n' '{"a": 1, "mcp": {"servers": {"hub": {"disabled": false}}}}' > "$TMP/f6.on.json"
printf '%s\n' '{"a": 1, "mcp": {"servers": {"hub": {"disabled": true}}}}' > "$TMP/f6.off.json"

# f7 : f1 en fins de ligne CRLF.
sed 's/$/\r/' "$TMP/f1.json" > "$TMP/f7.json"
sed 's/$/\r/' "$TMP/f1.off.json" > "$TMP/f7.off.json"

# ── Cas nominaux : la clé visée, rien d'autre ────────────────────────────────
for c in on off; do
    v=false; attendu_f1="$TMP/f1.json"; attendu_f7="$TMP/f7.json"
    if [ "$c" = off ]; then v=true; attendu_f1="$TMP/f1.off.json"; attendu_f7="$TMP/f7.off.json"; fi
    jouer "$c" "$TMP/f1.json" "$attendu_f1" "$v" "f1 (forme du méta, leurres « hub » et « disabled »)"
    jouer "$c" "$TMP/f2.json" "$TMP/f2.$c.json" "$v" "f2 (bloc hub sans la clé : clé ajoutée)"
    jouer "$c" "$TMP/f3.json" "$TMP/f3.$c.json" "$v" "f3 (servers sans hub)"
    jouer "$c" "$TMP/f4.json" "$TMP/f4.$c.json" "$v" "f4 (mcp sans servers)"
    jouer "$c" "$TMP/f5.json" "$TMP/f5.$c.json" "$v" "f5 (racine sans mcp)"
    jouer "$c" "$TMP/f6.json" "$TMP/f6.$c.json" "$v" "f6 (fichier compact)"
    jouer "$c" "$TMP/f7.json" "$attendu_f7" "$v" "f7 (fins de ligne CRLF)"
done

# ── Idempotence et aller-retour ──────────────────────────────────────────────
rm -rf "$TMP/run" && mkdir "$TMP/run" && cp "$TMP/f1.json" "$TMP/run/opencode.json"
(cd "$TMP/run" && bash -c "$OFF" >/dev/null && bash -c "$OFF" >/dev/null && bash -c "$ON" >/dev/null) \
    || fail "aller-retour : une commande a échoué"
cmp -s "$TMP/run/opencode.json" "$TMP/f1.json" \
    || fail "aller-retour OFF → OFF → ON : le fichier diffère de l'original"
pass "idempotence + aller-retour OFF → OFF → ON : fichier rendu à l'identique"

# Sans effet = sans réécriture : déjà dans l'état visé, le fichier garde sa date.
cp "$TMP/f1.json" "$TMP/run/opencode.json" && touch -d '2020-01-01 00:00:00' "$TMP/run/opencode.json"
(cd "$TMP/run" && bash -c "$ON" >/dev/null) || fail "ON (déjà actif) a échoué"
[ "$(stat -c %y "$TMP/run/opencode.json" | cut -c1-19)" = "2020-01-01 00:00:00" ] \
    || fail "ON (déjà actif) a réécrit le fichier"
pass "sans effet : le fichier n'est pas réécrit (date conservée)"

# ── Refus : configuration inutilisable → échec, fichier intact ──────────────
printf '%s\n' '{' '  "mcp": {' > "$TMP/e1.json"                           # JSON invalide
printf '%s\n' '{' '  "mcp": null,' '  "autre": 1' '}' > "$TMP/e2.json"    # niveau non objet
for c in on off; do
    refuser "$c" "$TMP/e1.json" "e1 (JSON invalide)"
    refuser "$c" "$TMP/e2.json" "e2 (mcp n'est pas un objet)"
done

echo ""
echo "🎉 Tous les tests passent."

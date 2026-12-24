#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 POULIDOR Audit & Développement (Valérian Poulidor)
#
# FORCE et RUNNER sont positionnés ici et consommés par install.sh (le script
# sudo qui source cette lib) — d'où la directive ci-dessous.
# shellcheck disable=SC2034

# install-lib.sh — fonctions de install.sh (racine du méta-repo), sourcé par le
# script ET par scripts/tests/test_install_sh.sh.
#
# install.sh est un script sudo linéaire (apt, systemctl, usermod) : il ne peut
# pas être chargé dans un test. Les morceaux qui portent un comportement à
# verrouiller vivent ici — parsing des arguments, phase « runner CI », guidance
# de fin d'installation, rendu des unit systemd, listes de paquets et plancher
# compose (uniques sources de vérité), mode --check sans root.

# ── Couleurs & helpers ───────────────────────────────────────────────────────

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

say()  { echo -e "$1"; }
ok()   { echo -e "  ${GREEN}✓${NC} $1"; }
warn() { echo -e "  ${YELLOW}⚠${NC} $1"; }
err()  { echo -e "  ${RED}✗${NC} $1"; exit 1; }

# ── Parsing des arguments ────────────────────────────────────────────────────
#
# Le runner CI GitHub est en OPT-IN (plan « installation sans friction », 26/11) :
# par défaut il ne se passait déjà rien de bon — sans PAT, l'install affichait
# un avertissement ; avec TTY elle PROMPTAIT pour un PAT qu'un utilisateur du
# parc public n'a pas. --no-runner reste accepté (compatibilité) et ne fait rien.

install_usage() {
    say "Usage : sudo $0 [--force] [--runner] [--help]"
    say "        $0 --check   (sans root : étapes hôte en JSON)"
    say ""
    say "  Installation automatique de POULIDOR (prérequis + Hub)."
    say "  Idempotent : relançable sans risque."
    say ""
    say "  --force    Force la réinitialisation du Hub (.env régénéré)."
    say "  --check    Sans root : liste en JSON les étapes hôte qu'une installation à jour exigerait."
    say "  --runner   Installe aussi le runner CI GitHub self-hosted (GH_PAT ou prompt)."
    say "  --uninstall Désinstalle hubctl du serveur (unités systemd, état, marker shell)"
    say "             — les DONNÉES (volumes docker) ne sont PAS supprimées."
    say "  --help     Affiche cette aide."
}

install_parse_args() {
    FORCE=false
    RUNNER=false
    UNINSTALL=false
    CHECK=false
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --force) FORCE=true; shift ;;
            --check) CHECK=true; shift ;;
            --runner) RUNNER=true; shift ;;
            --no-runner) RUNNER=false; shift ;;  # compat : le runner est désormais en opt-in
            --uninstall) UNINSTALL=true; shift ;;
            -h|--help)
                install_usage
                exit 0
                ;;
            *)
                err "Argument inconnu : $1 (utilisez --help)"
                ;;
        esac
    done
}

# ── Runner CI GitHub (self-hosted) ───────────────────────────────────────────
# Installe un runner GitHub Actions self-hosted en service systemd (User=REAL_USER),
# pour exécuter la CI du méta sans consommer de minutes Actions (org free).
# Sources du PAT (premier trouvé) : DB du hub (app_settings.github_token), variable
# d'environnement GH_PAT, prompt interactif. Idempotent ; en opt-in (--runner).

DRY_RUN="${DRY_RUN:-false}"
run_cmd() {
    if [ "$DRY_RUN" = true ]; then say "  [dry-run] $*"; else "$@"; fi
}

install_github_runner() {
    local repo_owner="$1" repo_name="$2" pat="$3" runner_user="$4"
    local dir="/opt/actions-runner"

    # Idempotence : déjà configuré et le service tourne → skip
    if [ -f "$dir/.credentials" ] && systemctl list-units --type=service 2>/dev/null | grep -q 'actions.runner.*.service'; then
        ok "Runner CI GitHub déjà installé (service actions.runner.* actif)"
        return 0
    fi

    if [ -z "$pat" ]; then
        warn "Aucun PAT GitHub disponible — runner CI non installé."
        warn "Relancez plus tard avec GH_PAT configuré, ou installez manuellement."
        return 0
    fi

    # Dernière version du runner
    local ver
    ver=$(curl -s -m 15 "https://api.github.com/repos/actions/runner/releases/latest" \
          | grep -oP '"tag_name":\s*"v\K[^"]*' || echo "2.337.0")
    ok "Runner CI GitHub : version ${ver}"

    # Téléchargement + extraction dans /opt/actions-runner
    if [ ! -f "$dir/config.sh" ]; then
        run_cmd mkdir -p "$dir"
        run_cmd curl -sL -o /tmp/actions-runner.tar.gz \
            "https://github.com/actions/runner/releases/download/v${ver}/actions-runner-linux-x64-${ver}.tar.gz"
        run_cmd tar xzf /tmp/actions-runner.tar.gz -C "$dir"
        run_cmd rm -f /tmp/actions-runner.tar.gz
    fi

    # Registration token (valable 1 h)
    local reg_token
    if [ "$DRY_RUN" = true ]; then
        reg_token="DRY_RUN_REGISTRATION_TOKEN"
        say "  [dry-run] POST /actions/runners/registration-token"
    else
    reg_token=$(curl -s -m 15 -X POST \
        -H "Authorization: Bearer ${pat}" \
        "https://api.github.com/repos/${repo_owner}/${repo_name}/actions/runners/registration-token" \
        | grep -oP '"token":\s*"\K[^"]*')
    fi
    if [ -z "$reg_token" ]; then
        warn "Registration token indisponible (PAT sans accès admin au repo ?) — runner non installé."
        return 0
    fi

    # Configuration (labels POULIDOR) — sous REAL_USER
    run_cmd chown -R "${runner_user}:${runner_user}" "$dir"
    run_cmd su - "${runner_user}" -c "cd $dir && ./config.sh --url https://github.com/${repo_owner}/${repo_name} --token ${reg_token} --labels POULIDOR --unattended --work _work"

    # Service systemd (User=REAL_USER)
    run_cmd bash -c "cd $dir && ./svc.sh install ${runner_user}"
    run_cmd bash -c "cd $dir && ./svc.sh start"

    if [ "$DRY_RUN" = true ]; then
        ok "(dry-run) service actions.runner.* serait installé et démarré (User=${runner_user})"
    elif systemctl list-units --type=service 2>/dev/null | grep -q 'actions.runner.*.service'; then
        ok "Runner CI GitHub installé et démarré (service actions.runner.*, User=${runner_user})"
    else
        warn "Runner installé mais service introuvable — vérifiez : cd $dir && ./svc.sh status"
    fi
}

resolve_hub_github_pat() {
    # 1) DB du hub (le hub stocke le PAT de liste des repos)
    local pat=""
    if docker ps --format '{{.Names}}' 2>/dev/null | grep -q '^hub-db$'; then
        pat=$(docker exec hub-db psql -U hubadmin -d hub_auth -t -A -c \
              "SELECT value::text FROM app_settings WHERE key='github_token';" 2>/dev/null | tr -d '[:space:]')
    fi
    # 2) Environnement
    [ -z "$pat" ] && pat="${GH_PAT:-}"
    # 3) Prompt interactif (uniquement sur demande explicite : --runner)
    if [ -z "$pat" ]; then
        say ""
        read -r -s -p "PAT GitHub (scopes repo+workflow, entrée pour ignorer le runner CI) : " pat
        say ""
    fi
    echo "$pat"
}

phase_runner_ci() {
    # Sans --runner : ni résolution d'origin, ni prompt, ni téléchargement.
    if ! $RUNNER; then
        ok "Runner CI non demandé (pour l'installer : sudo ./install.sh --runner)"
        return 0
    fi
    say ""
    say "${BOLD}${CYAN}   Runner CI GitHub (self-hosted)${NC}"
    local repo_url repo_path repo_owner repo_name pat
    repo_url=$(git remote get-url origin 2>/dev/null || echo "")
    repo_path=$(echo "$repo_url" | sed -E 's#(git@github.com:|https://github.com/)##; s#\.git$##')
    repo_owner="${repo_path%%/*}"
    repo_name="${repo_path##*/}"
    if [ -z "$repo_owner" ] || [ "$repo_owner" = "$repo_path" ]; then
        warn "Repo origin introuvable — runner CI non installé."
    else
        pat=$(resolve_hub_github_pat)
        install_github_runner "$repo_owner" "$repo_name" "$pat" "$REAL_USER"
    fi
}

# ── Guidance de fin d'installation ───────────────────────────────────────────
# Uniquement ce qui existe et fonctionne à la date de livraison (constat VM
# 26/11/2026 : « ./hubctl → Apps → Ajouter une application » n'existe pas, et
# l'assistant IA n'est installé par rien). La CA du Hub est servie sans auth
# par l'API (GET /api/pki/ca.crt) : l'installer sur le poste évite l'avertissement
# de sécurité du navigateur. `hubctl app install` : hubctl ≥ 0.22.0.

print_next_steps() {
    say "${BOLD}Prochaines étapes :${NC}"
    say "  1. Ouvre https://${HOST_IP} dans un navigateur"
    say "  2. Connecte-toi et change le mot de passe admin"
    say "  3. Pour éviter l'avertissement de sécurité du navigateur, installe la CA du Hub"
    say "     sur ton poste : http://${HOST_IP}:${API_PORT}/api/pki/ca.crt"
    say "  4. Installe une application : ${BOLD}./hubctl app install <url-git-du-depot>${NC}"
    say ""
}

# ── Services hôtes (phase 3c de install.sh) ──────────────────────────────────
# Rend et installe l'unit systemd hubctl-<nom>.service (gabarit de
# hubctl_src/packaging/, placeholders @REAL_USER@/@PARC_ROOT@ substitués),
# puis l'active — ou la redémarre si le rendu change. Idempotent, jamais fatal.
#
# L'installeur pose ainsi les DEUX unités (atelier et update) : hubctl-update
# n'était installé par personne — `hubctl init`, lancé sans TTY par
# install.sh, ne faisait qu'afficher ses commandes « à lancer à la main », et
# le cockpit Admin du Hub restait sur « Relance automatique suspendue / état
# inconnu » (constat VM 26/11/2026).
docker0_gateway() {  # passerelle du réseau bridge de Docker (docker0), vide si indéterminable
    local gw=""
    gw="$(docker network inspect bridge --format '{{(index .IPAM.Config 0).Gateway}}' 2>/dev/null)" || gw=""
    printf '%s' "${gw//[[:space:]]/}"
}

# ── Rendu d'unit systemd (extrait de install_host_service) ───────────────────
# render_unit <fichier-unit> (ex. hubctl-update.service) imprime l'unit rendue
# sur stdout — RIEN d'autre sur stdout, pour que les appelants puissent la
# capturer proprement. TOUS les diagnostics (repli .rendered/, gabarit absent,
# rendu incomplet) vont sur stderr : l'appelant décide du canal final
# (install_host_service les réémet sur stdout ; install_check les met en info).
render_unit() {  # render_unit <fichier-unit> : unit rendue sur stdout ; 1 si rendu impossible
    local unit="$1"
    local src="$ROOT_DIR/hubctl_src/packaging/$unit"
    local origin="$src" gw="" out=""
    if [ ! -f "$src" ]; then
        warn "Gabarit d'unit introuvable ($src) — service ${unit} ignoré" >&2
        return 1
    fi
    # L'installeur rend le GABARIT lui-même, passerelle docker0 comprise. Le
    # rendu mis en cache par `hubctl init` (.rendered/) n'est qu'un repli quand
    # la passerelle est indéterminable : ce cache n'est pas re-rendu lors d'une
    # montée de version, et une unit périmée restait posée (verdict VM 26/11).
    if grep -q '@DOCKER_GATEWAY@' "$src"; then
        gw="$(docker0_gateway)"
        gw="${gw//[[:space:]]/}"   # défensif : jamais de blanc dans une adresse
        if [ -z "$gw" ]; then
            if [ -s "$ROOT_DIR/hubctl_src/packaging/.rendered/$unit" ]; then
                origin="$ROOT_DIR/hubctl_src/packaging/.rendered/$unit"
                warn "Passerelle docker0 indéterminable — repli sur l'unit rendue par ./hubctl init ($origin)" >&2
            else
                # Jamais une unit « --host » vide : on ne pose rien.
                warn "Passerelle docker0 indéterminable et pas d'unit rendue par ./hubctl init — $unit non posé (lancez ./hubctl init, puis relancez ./install.sh)" >&2
                return 1
            fi
        fi
    fi
    if ! out="$(sed -e "s|@REAL_USER@|$REAL_USER|g" \
             -e "s|@PARC_ROOT@|$ROOT_DIR|g" \
             -e "s|@DOCKER_GATEWAY@|$gw|g" \
             -e "s|@REPAIR_ONCALENDAR@|$(repair_oncalendar)|g" \
             -e "s|@VERIFY_ONCALENDAR@|$(verify_oncalendar)|g" \
             "$origin")"; then
        warn "Rendu de l'unit impossible — $unit ignoré (relancer ./install.sh)" >&2
        return 1
    fi
    # Un placeholder non substitué (ex. @DOCKER_GATEWAY@ sans rendu hubctl)
    # donnerait une unit système cassée : on ne pose rien.
    if grep -qE '@[A-Z_]+@' <<<"$out"; then
        warn "Rendu de l'unit $unit incomplet (placeholder non substitué) — lancez d'abord ./hubctl init, puis relancez ./install.sh" >&2
        return 1
    fi
    printf '%s\n' "$out"
}

repair_oncalendar() {  # horaire du cycle nocturne : REPAIR_TIMER_ONELINER (env ou .env du Hub) sinon 04:30
    local oncal="${REPAIR_TIMER_ONELINER:-}"
    if [ -z "$oncal" ] && [ -f "$ROOT_DIR/HUB_base/.env" ]; then
        oncal="$(grep -E '^REPAIR_TIMER_ONELINER=' "$ROOT_DIR/HUB_base/.env" 2>/dev/null | tail -n1 | cut -d= -f2-)"
    fi
    printf '%s' "${oncal:-*-*-* 04:30:00}"
}

verify_oncalendar() {  # test hebdo de restaurabilité : VERIFY_TIMER_ONELINER (env ou .env du Hub) sinon dimanche 03:30
    # Miroir bash de _verify_oncalendar() (hubctl_cli/actions.py) — même clé
    # .env, même défaut : les deux renderers (installeur / hubctl init) doivent
    # produire la même unité (constat labo public-zero 24/12/2026 : render_unit
    # ne connaissait pas @VERIFY_ONCALENDAR@ → timer verify jamais posé).
    local oncal="${VERIFY_TIMER_ONELINER:-}"
    if [ -z "$oncal" ] && [ -f "$ROOT_DIR/HUB_base/.env" ]; then
        oncal="$(grep -E '^VERIFY_TIMER_ONELINER=' "$ROOT_DIR/HUB_base/.env" 2>/dev/null | tail -n1 | cut -d= -f2-)"
    fi
    printf '%s' "${oncal:-Sun *-*-* 03:30}"
}

install_host_service() {  # install_host_service <nom[.service|.timer]> : 0 si l'unité est posée et activée
    # Le suffixe .timer est accepté (ex. « repair.timer ») : la détection
    # `--check` scanne tous les gabarits packaging/*.service et *.timer — le
    # remède `sudo ./install.sh` doit couvrir le même univers, sinon une étape
    # hôte détectée ne peut jamais être levée.
    local nom="$1" ext="service" label="Service" no_start=0
    [ "${2:-}" = "--no-start" ] && no_start=1
    case "$nom" in
        *.timer) ext="timer" ; nom="${nom%.timer}" ; label="Timer" ;;
        *.service) nom="${nom%.service}" ;;
    esac
    local dst="${SYSTEMD_UNIT_DIR:-/etc/systemd/system}/hubctl-$nom.$ext"
    local rendered="" tmp="" errf="" changed=0 unit="" out=""
    errf="$(mktemp)" || { warn "mktemp indisponible — unité $nom ignorée (relancer ./install.sh)"; return 1; }
    if ! rendered="$(render_unit "hubctl-$nom.$ext" 2>"$errf")"; then
        if [ -s "$errf" ]; then
            warn "$(cat "$errf")"
        else
            warn "Rendu de l'unit impossible — unité $nom ignorée (relancer ./install.sh)"
        fi
        rm -f "$errf"
        return 1
    fi
    rm -f "$errf"
    if ! tmp="$(mktemp)"; then
        warn "mktemp indisponible — unité $nom ignorée (relancer ./install.sh)"
        return 1
    fi
    printf '%s\n' "$rendered" > "$tmp"
    # Contrat « jamais fatal » (constat labo 07/12 : `enable --now` d'un service
    # one-shot attend la fin du cycle et propage son code de sortie → install.sh
    # mourait en silence sous set -e) : un échec systemd est signalé, il
    # n'arrête jamais l'installeur.
    if [ ! -f "$dst" ] || ! cmp -s "$tmp" "$dst"; then
        changed=1
        install -m 644 "$tmp" "$dst"
        systemctl daemon-reload || warn "daemon-reload impossible — à relancer : sudo systemctl daemon-reload"
    fi
    unit="hubctl-$nom.$ext"
    if [ "$no_start" = 1 ]; then
        # Service one-shot piloté par un timer (ex. hubctl-repair.service) :
        # activé SANS être démarré — `enable --now` attendrait la fin du
        # premier cycle de réparation et propagerait son code de sortie.
        if out="$(systemctl enable "$unit" 2>&1)"; then
            ok "$label $nom activé sans démarrage (piloté par son timer)"
        else
            warn "Activation de $unit impossible — $out"
        fi
    elif [ "$changed" = 1 ] && systemctl is-active --quiet "$unit"; then
        if out="$(systemctl restart "$unit" 2>&1)"; then
            ok "$label $nom mis à jour et redémarré"
        else
            warn "Redémarrage de $unit impossible — $out"
        fi
    else
        if out="$(systemctl enable --now "$unit" 2>&1)"; then
            if [ "$changed" = 1 ]; then ok "$label $nom installé et activé"; else ok "$label $nom déjà à jour"; fi
        else
            warn "Activation de $unit impossible — $out"
        fi
    fi
    rm -f "$tmp"
    return 0
}

# ── Mode --check : étapes hôte sans root (lecture seule) ─────────────────────
# Le moteur de mise à jour (hubctl) lance `install.sh --check` en simple
# utilisateur à l'étape Préparer — UNE SEULE source de vérité pour les étapes
# hôte, jamais de contrôle dupliqué côté hubctl (spec §9 du design « Refonte
# du système de mise à jour »). Contrat :
#   - une seule ligne JSON sur stdout : {"checked_at", "host_steps": [{id,
#     detail}], "info": []} — le blocage se lit dans host_steps, le code de
#     sortie est 0 dans tous les cas ;
#   - tout en lecture seule : jamais apt, jamais systemctl start, aucune
#     écriture disque ; les diagnostics vont sur stderr ;
#   - genres d'étape : package, unit, compose, group, daemon_json.
# Les listes de paquets et le plancher compose ci-dessous sont LES MÊMES que
# ceux de l'installation (unique source de vérité — install.sh les consomme).

install_packages_base() {  # prérequis pour ajouter le repo Docker officiel
    printf '%s\n' curl ca-certificates gnupg
}

install_packages_docker_repo() {  # voie repo Docker officiel (DOCKER_FROM_REPO=true)
    printf '%s\n' docker-ce docker-ce-cli containerd.io docker-compose-plugin
}

install_packages_docker_distro() {  # voie paquets distro (repo Docker indisponible)
    printf '%s\n' docker.io docker-compose-v2
}

install_packages_common() {  # outils, quelle que soit la voie docker
    printf '%s\n' python3 python3-venv python3-pip git make openssl curl iproute2 rsync gh nodejs npm
}

installed_ok() {  # paquet $1 en statut « install ok installed » (lecture seule)
    [ "$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null)" = "install ok installed" ]
}

# Plancher compose ≥ 5.7.0 (gate entitlements fs.read de docker ≥ 29) —
# buildx ≥ 0.37.2 (CVE-2026-93325) enforce les entitlements fichiers même en
# bake rawjson : en dessous de compose 5.7.0 (PR #14325, auto-grant des contexts
# socle et du dockerfile hors contexte), tout `docker compose build` d'app fine
# socle échoue — cf. docs/superpowers/specs/2026-11-27-cadrage-apps-fines-docker29.md (§2, §5-A1).
# Comparaison sémantique via sort -V (5.7.0 < 5.10.0).
COMPOSE_FLOOR="5.7.0"
version_ge() {  # true si $1 ≥ $2 (préfixe 'v' toléré, ex. v5.8.1)
    [ "$(printf '%s\n%s\n' "$2" "${1#v}" | sort -V | head -n1)" == "$2" ]
}
compose_meets_floor() {  # true si version courte $1 lisible ET ≥ plancher
    [[ "${1}" =~ ^v?[0-9]+(\.[0-9]+)+$ ]] && version_ge "${1}" "${COMPOSE_FLOOR}"
}

# daemon.json : surchargeable pour les tests (l'utilisateur simple ne peut pas
# créer /etc/docker/daemon.json — les scénarios --check doivent être
# déterministes sur toute machine).
DAEMON_JSON="${DAEMON_JSON:-/etc/docker/daemon.json}"
daemon_pools_present() {  # 0 si daemon.json lisible ET les deux pools en /24
    [ -r "$DAEMON_JSON" ] || return 1
    python3 - "$DAEMON_JSON" 2>/dev/null <<'PY'
import json, sys
try:
    with open(sys.argv[1]) as f:
        cfg = json.load(f)
except Exception:
    sys.exit(1)
pools = cfg.get("default-address-pools") or []
have = {(p.get("base"), p.get("size")) for p in pools if isinstance(p, dict)}
want = {("172.16.0.0/12", 24), ("10.200.0.0/14", 24)}
sys.exit(0 if want <= have else 1)
PY
}

install_check() {  # une ligne JSON sur stdout ; code 0 dans tous les cas
    local unit_dir="${SYSTEMD_UNIT_DIR:-/etc/systemd/system}"
    local pkg unit tmpl rendered ver st why
    local -a steps=() infos=() pkgs=() checked=("")
    # stdout est réservé au JSON : render_unit n'y parle que de l'unit, les
    # avertissements passent sur stderr.
    while IFS= read -r pkg; do pkgs+=("$pkg"); done < <(install_packages_base; install_packages_common)

    # 1. Paquets — docker-ce/docker.io et docker-compose-plugin/docker-compose-v2
    #    sont deux voies pour le même rôle (repo Docker officiel vs paquet distro).
    if ! installed_ok docker-ce && ! installed_ok docker.io; then
        steps+=("package:docker-ce"$'\t'"Docker absent (docker-ce ou docker.io)")
    fi
    if ! installed_ok docker-compose-plugin && ! installed_ok docker-compose-v2; then
        steps+=("package:docker-compose-plugin"$'\t'"Docker Compose absent (docker-compose-plugin ou docker-compose-v2)")
    fi
    for pkg in "${pkgs[@]}"; do
        case " ${checked[*]} " in *" $pkg "*) continue ;; esac   # curl est dans deux listes
        checked+=("$pkg")
        installed_ok "$pkg" || steps+=("package:$pkg"$'\t'"Paquet manquant : $pkg")
    done

    local errf
    errf="$(mktemp)" || errf=""

    # 2. Unités systemd — chaque gabarit du parc comparé au fichier posé.
    for tmpl in "$ROOT_DIR"/hubctl_src/packaging/hubctl-*.service \
                "$ROOT_DIR"/hubctl_src/packaging/hubctl-*.timer; do
        [ -f "$tmpl" ] || continue
        unit="${tmpl##*/}"
        if ! rendered="$(render_unit "$unit" 2>"${errf:-/dev/null}")"; then
            why="rendu impossible"
            if [ -n "$errf" ] && [ -s "$errf" ]; then why="$(tr '\n' ' ' <"$errf")"; fi
            [ -n "$errf" ] && : >"$errf"
            infos+=("unité $unit non vérifiable : $why")
            continue
        fi
        if [ ! -f "$unit_dir/$unit" ] || ! cmp -s <(printf '%s\n' "$rendered") "$unit_dir/$unit"; then
            steps+=("unit:$unit"$'\t'"Unité $unit absente ou différente du gabarit rendu")
        fi
    done
    [ -n "$errf" ] && rm -f "$errf"

    # 3. Plancher compose (mêmes règles que la phase 2d de l'installation).
    ver="$(docker compose version --short 2>/dev/null || true)"
    if ! compose_meets_floor "$ver"; then
        steps+=("compose:docker-compose"$'\t'"Docker Compose ${ver:-version indéterminée} < plancher ${COMPOSE_FLOOR} (builds d'apps fines impossibles)")
    fi

    # 4. Groupe docker (idempotent côté installation : usermod -aG).
    if ! id -nG "${REAL_USER:-}" 2>/dev/null | grep -qw docker; then
        steps+=("group:docker"$'\t'"Utilisateur ${REAL_USER:-?} hors du groupe docker")
    fi

    # 5. Pools d'adresses Docker — fichier absent = informatif (l'installation
    #    le créera) ; illisible = « inconnu », informatif (spec §9) ; lisible et
    #    pools absents = étape hôte.
    if [ ! -e "$DAEMON_JSON" ]; then
        infos+=("daemon.json absent ($DAEMON_JSON) — l'installation créera les pools d'adresses (172.16/12 + 10.200/14 en /24)")
    elif [ ! -r "$DAEMON_JSON" ]; then
        infos+=("daemon.json illisible (droits ?) — état des pools d'adresses inconnu")
    elif ! daemon_pools_present; then
        steps+=("daemon_json:docker-daemon"$'\t'"Pools d'adresses Docker absents de daemon.json (attendus : 172.16.0.0/12 et 10.200.0.0/14 en /24)")
    fi

    # Une seule ligne JSON valide ; python3 stdlib construit et échappe.
    local -a payload=("")
    for st in "${steps[@]}"; do payload+=("step:$st"); done
    for st in "${infos[@]}"; do payload+=("info:$st"); done
    python3 - "${payload[@]}" <<'PY'
import json, sys
from datetime import datetime, timezone
steps, infos = [], []
for a in sys.argv[1:]:
    if a.startswith("step:"):
        steps.append(a[5:])
    elif a.startswith("info:"):
        infos.append(a[5:])
print(json.dumps({
    "checked_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
    "host_steps": [dict(zip(("id", "detail"), s.split("\t", 1))) for s in steps],
    "info": infos,
}, ensure_ascii=False))
PY
    return 0
}

uninstall_host_services() {  # retire les unités hubctl posées en root (miroir install_host_service)
    local unit_dir="${SYSTEMD_UNIT_DIR:-/etc/systemd/system}"
    local svc
    # 1. Désactiver les services/timers potentiellement actifs (les autres noms
    #    échouent silencieusement — 2>/dev/null).
    for svc in hubctl-atelier.service hubctl-update.service hubctl-repair.service hubctl-repair.timer; do
        if systemctl is-active --quiet "$svc" 2>/dev/null || systemctl is-enabled --quiet "$svc" 2>/dev/null; then
            systemctl disable --now "$svc" >/dev/null 2>&1 || true
            ok "Service $svc désactivé"
        fi
    done
    # 2. Retirer les unités hubctl-* posées (atelier, update, repair service+timer).
    local removed=0
    for f in "$unit_dir"/hubctl-*; do
        if [ -f "$f" ]; then
            rm -f "$f"
            removed=$((removed + 1))
        fi
    done
    if [ "$removed" -gt 0 ]; then
        systemctl daemon-reload
        ok "$removed unité(s) hubctl-* retirée(s) de $unit_dir"
    else
        say "  Aucune unité hubctl-* dans $unit_dir (rien à faire)"
    fi
    # Le runner CI GitHub (actions.runner.*.service, opt-in --runner) est
    # volontairement laissé : son retrait passe par son propre uninstaller
    # (./bin/config.sh remove du runner) — jamais automatique ici.
    return 0
}

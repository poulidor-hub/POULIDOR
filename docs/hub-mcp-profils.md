# Profils hub-mcp (everyday / support / full)

hub-mcp 0.17.0 expose ses 66 tools par profils. Le filtrage se fait **côté
serveur MCP, avant tout appel au HUB** : un tool absent du profil actif
n'existe pas (erreur « Unknown tool » locale).

| Profil    | Tools | Contenu |
|-----------|-------|---------|
| `everyday` | 21 | Observer & communiquer : état, messages, docs, changelog, M2M |
| `support`  | 46 | `everyday` + diagnostic, audit, backups, registration, atelier |
| `full`     | 66 | Tout — usage exceptionnel, jamais en résidence |

Défaut du serveur : `everyday` (résolution : `--profile` argv > `HUB_MCP_PROFILE`
env > défaut).

## Tools réservés à `full` depuis 0.17.0

Quittaient `support` (46 → au lieu de 49) :

| Tool | Risque |
|------|--------|
| `hub_raw_call` | Appel API Hub arbitraire (contourne tout wrapper) |
| `hub_backup_restore` | Restauration destructive de backup |
| `hub_atelier_close_all` | Fermeture globale des ateliers |

## Comment basculer

Méta-repo (et tout dépôt lançant `mcp-hub.sh`) — variable dans `.secrets`
(gitigné, jamais committé) :

```bash
scripts/parc-mcp-profile            # état : profil méta + tableau des apps
scripts/parc-mcp-profile support    # bascule méta (.secrets) ; full demande confirmation
scripts/parc-mcp-profile full --apps  # étend aux apps détectées (--yes pour scripter)
```

Apps (`APPS/<slug>/opencode.json`) — clé `environment.HUB_MCP_PROFILE` dans
l'entrée MCP `hub` (détection par le **nom** de l'entrée, jamais par la
commande `hub_mcp.server` en direct) :

```json
"hub": { "type": "local", "environment": { "HUB_MCP_PROFILE": "support" } }
```

**Le changement n'est effectif qu'après redémarrage du serveur MCP**
(relancer opencode / le process hub-mcp).

## Catalogue complet des outils

La liste exhaustive (outils par domaine, signatures, permissions) n'est pas
dupliquée dans le méta : elle vit dans le gabarit,
`HUBapp_TEMPLATE_base/docs/HUB_MCP.md`, copié dans chaque app créée depuis lui
(`docs/HUB_MCP.md` à la racine de l'app). Ce document est un miroir du dépôt
`hub-mcp` ; en cas de doute, la liste réelle est celle exposée par le serveur
MCP actif. L'installation et la version épinglée se contrôlent côté app par
`make hub-mcp-check` (cible du `Makefile` du gabarit et des apps).

## Conséquences audit côté HUB (origin)

- Tout appel Hub-bound émis par hub-mcp porte le marqueur `X-Hub-Via: hub-mcp`
  (prioritaire) : chaque appel est attribuable à hub-mcp dans les audit logs du
  HUB, distinct des appels natifs des apps.
- Le filtrage par profil est **local** : un refus de profil (tool full-only
  appelé depuis `everyday`/`support`) n'atteint jamais le HUB et ne laisse
  **aucune trace** dans l'audit origin. Les profils sont un garde-fou contre
  l'exposition accidentelle, pas une frontière de sécurité auditable — pour
  l'audit des refus, se référer aux logs opencode locaux et au plugin
  `.opencode/plugins/hub.ts` (rétrogradation allow → ask).

## Limites du marquage en mode app

Deux chemins Hub internes du socle partent aujourd'hui **sans marqueur** (pas
d'entrée `mcp_request`, `origin` NULL côté HUB) : `hub_app_register`
(`hub_client.register()`) et l'outil `hub_discover_services`
(`discover_services()`). Le proxy `_ViaHeaderClient` n'intercepte que
`call_hub_endpoint` ; ces méthodes socle n'exposent pas de paramètre
`headers`. Fix de fond prévu (ticket C1-bis) : une ContextVar socle
`HUB_VIA`, qui couvrira aussi le retry 401. Le mode standalone reste
100 % marqué (tous ses appels passent par `call_hub_endpoint`).

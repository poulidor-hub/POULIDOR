---
name: realtime-live-events
description: 'Realtime convention of the socle: any server-side data change = 1 emit_event backend + 1 useLiveEvents mapping line + 1 test. Use when a screen must refresh automatically when server data changes (another user''s mutation, background job, import). Triggers on: "mise à jour écran", "données figées", "temps réel", "événement", "SSE interne", "live update", "rafraîchir automatiquement".'
argument-hint: 'What should update live, for example: items list refreshes when another user edits, import job pushes its progress'
---

# Temps réel — `emit_event` + `useLiveEvents`

Flux SSE **interne de l'app** : le backend pousse `{"type": "<type>", "payload": {...}}` sur `GET /api/events/stream` (fourni par le socle, Python et Rust), le front traduit chaque événement en invalidation TanStack Query. TanStack Query refetch, React re-rend de façon ciblée — pas de patch DOM, pas de polling par réflexe.

## Quand l'appliquer

Toute donnée qui change **côté serveur** et qu'un écran affiche :

- une mutation exécutée par **un autre utilisateur** ou depuis un autre onglet ;
- un **job de fond** (import, export, traitement long) ;
- un **import** de données ;
- toute écriture dont le résultat est visible ailleurs que dans la réponse de la mutation qui l'a déclenchée.

Déclencheurs : « mise à jour écran », « données figées », « temps réel », « événement », « refresh automatique ».

Cas déjà couvert par la mutation elle-même (optimistic update + invalidation, cf. skill `frontend-crud-page`) : vos propres mutations n'ont pas besoin d'un événement pour rafraîchir l'écran qui les déclenche — émettez quand même si un **autre** utilisateur affiche la même donnée.

## Les deux flux SSE (à ne jamais confondre)

| | Flux interne (ce skill) | Flux Hub |
|--|-------------------------|----------|
| Endpoint | `/api/events/stream` — backend de **l'app** | `/hub/api/events/stream` — **Hub**, via le proxy `/hub/` |
| Contenu | Données métier de l'app | Messages utilisateur, permissions |
| Consommateur front | `useLiveEvents` (ce skill) | `AuthContext` (MessageBanner, MessageArchive) |
| Skill | `realtime-live-events` | `hub-notifications` |

NE PAS brancher un événement métier sur le flux Hub (il vient d'un autre serveur, via M2M), ni un message utilisateur sur le flux interne. Détails du flux Hub : [docs/HUB_MESSAGES.md](../../../docs/HUB_MESSAGES.md).

## Procédure backend

Émettre à l'endroit **exact** où la donnée change — handler async **ou** job de fond : `emit_event` fonctionne depuis n'importe quelle coroutine de la loop.

```python
from hub_socle.events import emit_event

@router.post("/api/items")
async def create_item(payload: ItemCreate, ...):
    item = await create_item_db(db, payload, user.sub)
    emit_event("items_changed", {"id": str(item.id), "action": "created"})
    return item

# Job de fond — même appel, aucune différence :
async def import_worker(...):
    ...
    emit_event("imports_changed", {"id": import_id, "status": "done"})
```

Règles :

- Type d'événement : nom du domaine + `_changed` (`items_changed`, `imports_changed`) — un type par donnée qui change.
- Payload : le minimum pour identifier le changement (`id`, `action`) — le front refetch, il ne reconstruit pas l'état depuis le payload.
- `target_user="<user_sub>"` (optionnel) : ne délivre qu'à cet utilisateur (donnée privée). Sans lui : diffusion à tous les clients connectés.
- Valeur de retour = nombre de livraisons (0 si personne n'écoute — jamais une erreur).

**+1 test** qui asserte l'événement — la convention est 1 `emit_event` = 1 mapping = **1 test**. Modèle : `backend/tests/test_events.py` du socle (harnais ASGI incrémental : `_SSEStream` ouvre le flux et lit au fil de l'eau, `_sse_events` parse, `close()` simule la déconnexion) — copier ces helpers dans les tests de l'app :

```python
async def test_create_item_emits_event(app, mock_hub_auth, client):
    mock_hub_auth.decode_token.return_value = _make_token()
    stream = _SSEStream(app, headers={"Authorization": "Bearer mock_token", "host": "testserver"})
    try:
        assert await stream.open() == 200
        await stream.read_until("connected")            # flux ouvert et souscrit

        await client.post("/api/items", json={"name": "x"})

        buf = await stream.read_until("items_changed")
        assert "items_changed" in buf
    finally:
        await stream.close()
    assert events_hub._subscribers == []                # pas de fuite de souscription
```

## Procédure front

Poser `useLiveEvents` au niveau de la vue/page concernée — le hook ne rend rien, c'est un effet :

```jsx
import { useMemo } from 'react'
import { useLiveEvents } from '@poulidor/hub-socle/hooks/useLiveEvents.js'

function ItemsPage() {
  // ⚠️ useMemo OBLIGATOIRE : le mapping est dans les deps de l'effet du hook —
  // un objet recréé à chaque render re-déclenche la reconnexion SSE.
  const liveEvents = useMemo(() => ({
    items_changed: ['items'],                      // tableau → invalidateQueries(['items'])
    imports_changed: (payload, queryClient) => {   // fonction → handler custom
      queryClient.invalidateQueries({ queryKey: ['imports', payload.id] })
    },
  }), [])

  useLiveEvents(liveEvents)

  const { data } = useApiQuery({ queryKey: ['items'], endpoint: '/api/items' })
  ...
}
```

- Valeur **tableau** → `queryClient.invalidateQueries({ queryKey: tableau })` : réutilise la queryKey contractuelle de la page (cf. `frontend-crud-page`), le refetch TanStack fait le reste.
- Valeur **fonction** → appelée avec `(payload, queryClient)` : cas avancés (invalidation ciblée, patch de cache, toast) — jamais de patch DOM ni de réécriture de composant.
- Les événements `ping` (keepalive ~30 s) et `connected` (accusé de connexion) sont ignorés par le hook.
- La reconnexion (coupure réseau, token expiré) est gérée par le hook : il re-lit le token **stocké** avant de se reconnecter — rien à faire côté page.

## Anti-patterns

- **Polling `refetchInterval` par réflexe** pour « garder les données fraîches ». L'exception justifiée : indicateur de statut de connexion (health, heartbeat). Tout le reste passe par `useLiveEvents`.
- **Patch DOM / réécriture de composant dans un handler** : le mapping retourne une queryKey ou appelle `queryClient` — TanStack Query refetch et React re-rend de façon ciblée. Un handler qui manipule le DOM ou duplique l'état du composant est un bug.
- **Oublier le test d'événement** : sans lui, l'`emit_event` peut disparaître lors d'un refactor sans que rien n'échoue côté front — la convention est 1 événement = 1 test.
- **Confondre les deux flux** : données métier → flux interne (ce skill) ; messages/permissions → flux Hub (skill `hub-notifications`).
- **Mapping non mémoïisé** : un objet littéral passé directement à `useLiveEvents` est recréé à chaque render → reconnexion SSE à chaque render. Toujours `useMemo`.

## Limites (à connaître, pas à contourner)

- **Diffusion in-process** : uvicorn tourne en 1 worker (`entrypoint.sh`) — un registre d'`asyncio.Queue` suffit, **pas de Redis**. Un passage multi-worker exigerait de repenser la diffusion (pas le cas aujourd'hui).
- **Événements éphémères** : pas d'historique, pas de replay — un client déconnecté rate les événements émis pendant la coupure. Au retour, la resynchronisation se fait au refocus via `refetchOnWindowFocus: true` (config TanStack globale) : l'écran rattrape son retard au retour sur l'onglet, il ne « rejoue » pas les événements.
- File par souscripteur bornée (drop silencieux si un client est trop lent) : jamais une erreur pour l'émetteur ; le prochain refetch rattrape.

## Vérification

Fin de feature : skill `verify-feature` (table « When To Apply Which Step » + Step F, contrôle temps réel : curl du flux, mutation → événement reçu, cache queryKey à jour sans reload).

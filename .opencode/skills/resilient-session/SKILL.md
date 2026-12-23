---
name: resilient-session
description: 'Resilient session contract of the socle: a NETWORK failure (Hub/API restarting, timeout, 5xx) NEVER logs the user out — the refresh retries with backoff, in-flight requests are queued and replayed after reconnection; only an EXPLICIT 401/403 from the auth endpoint (revoked/expired token) logs out. Use when touching the auth client, refresh logic, SSE recovery, or diagnosing "Session expirée" after a restart. Triggers on: "session expirée", "déconnexion au redémarrage", "refresh token", "reconnexion", "401 en rafale", "session résiliente", "token refresh fail".'
argument-hint: 'What happened, for example: users logged out while the Hub was restarting, refresh storm after a deploy, SSE reconnect loop'
---

# Session résiliente — le réseau ne déconnecte jamais

Contrat validé (incident 12/2026 : les utilisateurs perdaient leur session à
chaque redémarrage du Hub ou de l'API d'une app) : la déconnexion est réservée
aux **refus explicites** du serveur d'authentification. Un client front ne
déduit JAMAIS « session morte » d'un échec réseau — « injoignable » et
« révoqué » sont deux informations différentes, et seule la seconde déconnecte.

## Le contrat

| Cas | Comportement du client |
|---|---|
| `fetch` du refresh lancé (réseau mort, timeout, DNS) | **Retry avec backoff** (1 s → 2 s → 4 s → 8 s → 15 s → 30 s, 7 essais max), tokens **conservés**, état « reconnexion » exposé. **Jamais de déconnexion.** |
| Réponse non-2xx **autre que 401/403** (5xx, 429, 502 d'un proxy pendant un restart) | Idem : **transitoire**, retry avec backoff, tokens conservés. |
| **401/403 explicites** du endpoint d'auth (refresh token révoqué/expiré) | **Déconnexion** (ou purge silencieuse + auto-SSO au boot). Le Hub ne renvoie que du 401 sur `POST /api/auth/token/refresh` (rotation), cf. `HUB_base/hub/app/routes/auth.py`. |
| Requêtes en vol pendant l'indisponibilité | **Mises en attente** puis **rejouées une fois** à la reconnexion (retour du flux SSE ou refresh réussi). Délai borné (2 min) : au-delà, la requête est rejetée et TanStack Query reprend la main avec son propre retry. |
| Reconnexion SSE | **Inchangée** (recovery 10 s / 30 s, re-lecture du token stocké — cf. storm 401 du 29/11/2026). Le `onopen` lève seulement l'état « reconnexion » et rejoue la file. |

## Où vit le contrat

Tout est dans le socle (`@poulidor/hub-socle`, consommé par le gabarit et les
apps via le lien `file:`) — une app n'écrit JAMAIS son propre client auth :

- `frontend/src/context/AuthContext.jsx` — `refreshAccessToken` (cycle
  single-flight + backoff), `renewFromHub`, `authFetch`, file de rejeu
  (`replayAfterReconnect` / `notifyReconnected`), état `reconnecting` ;
- `frontend/src/hooks/useApiQuery.js`, `useApiMutation.js` — mise en file des
  fetchs en échec réseau ;
- `frontend/src/hooks/useLiveEvents.js` — `onopen` → rejeu de la file.

## Les trois règles

1. **Un échec réseau ne déconnecte jamais.** `fetch` qui lance, 5xx, 429,
   timeout → `classifyAuthResponse()` renvoie `'transitoire'` → backoff, tokens
   intacts, `reconnecting = true`. L'utilisateur voit un état « reconnexion »,
   pas un écran de login.
2. **Seul un refus explicite déconnecte.** 401/403 du endpoint d'auth →
   `'rejet'` → `logout()` (ou `purgeLocalTokens()` + auto-SSO en mode `quiet`
   au boot). C'est la SEULE voie de déconnexion automatique, à part
   `force_logout` (événement SSE admin, déjà dédié).
3. **Les requêtes en vol sont mises en attente, pas abandonnées.** Un fetch en
   échec réseau est enregistré (`replayAfterReconnect`) et rejoué une fois à la
   reconnexion (`notifyReconnected`, déclenché par `onopen` SSE Hub **et**
   interne, ou par un refresh réussi). Un 401 pendant un refresh attend le
   cycle **partagé** (single-flight) puis rejoue avec le token frais.

## Ce qui est déjà fourni par le socle (ne pas réimplémenter)

```jsx
const {
  reconnecting,          // true pendant le backoff — affichable en bandeau
  replayAfterReconnect,  // (run) => Promise : met une requête en file
  notifyReconnected,     // lève l'état + rejoue la file
} = useAuth()

{reconnecting && <div className="banner">Reconnexion au Hub…</div>}
```

- `refreshAccessToken` est **single-flight** : les 401 en rafale partagent le
  même cycle (verrou inter-onglets `navigator.locks` conservé) et rejouent tous
  au token frais — plus de `false` immédiat pour les appelants concurrents.
- Les hooks `useApiQuery` / `useApiMutation` et `authFetch` mettent déjà en
  file leurs fetchs en échec réseau : une page utilisant ces hooks hérite du
  contrat sans une ligne de code.
- Le refresh proactif (2 min avant expiration) et le rattrapage 30 s à
  l'expiration (`renewFromHub`) restent des filets de sécurité ; aucun des
  deux ne déconnecte sur échec transitoire.

## Anti-patterns (tous responsables de l'incident)

- **`if (!response.ok) logout()`** sur le endpoint de refresh : un 502 pendant
  un restart déconnecte tout le parc. Seuls 401/403 sont déconnectants.
- **Déduire un logout d'un `catch` réseau** (`renewFromHub` qui retourne
  `false` → `logout()` aveugle) : l'exception réseau n'est pas un refus.
- **`false` immédiat quand un refresh est déjà en cours** : les requêtes
  concurrentes meuvent au lieu d'attendre le cycle partagé. Single-flight
  obligatoire.
- **Traiter la déconnexion SSE comme une fin de session** : `onerror` →
  recovery (10 s / 30 s, token RE-LU du localStorage), jamais `logout()`.
- **Timer de reconnexion avec le token figé dans la closure** : re-lecture du
  token stocké à chaque reprise (rotation inter-onglets possible).
- **Boucle de retry sans borne ni backoff** : le backoff est plafonné
  (7 essais ≈ 60 s) et la file de rejeu bornée (2 min) — ensuite on lâche,
  les déclencheurs existants (proactif, SSE, focus) relancent.

## Vérification

Un changement sur ces fichiers se vérifie **sans tuer une session** :

1. Le Hub reste debout, l'app ouverte : `docker compose restart` de l'API de
   l'app (ou du Hub) → l'utilisateur ne voit AUCUN écran de connexion, la
   page refonctionne dès le retour (bandeau « reconnexion » possible).
2. `refreshAccessToken` en erreur réseau simulée (Hub coupé + token expiré) :
   les tokens localStorage **restent présents** après 2 min.
3. Refresh token volontairement révoqué (rotation forcée) : déconnexion
   propre — c'est le seul chemin automatique.

Test unitaire type (harnais fetch mocké + `vi.useFakeTimers()` — OBLIGATOIRE, sinon
le backoff cumulé fait durer le test ~60 s en temps réel — à porter dans les tests
front de l'app) :

```js
// Réseau mort : pas de purge, pas de déconnexion. `reconnecting` est true
// PENDANT le cycle de backoff, false APRÈS épuisement (le client a renoncé
// pour ce cycle ; tokens conservés dans les deux cas).
fetch.mockRejectedValue(new TypeError('Failed to fetch'))
const cycle = result.current.refreshAccessToken()   // PAS d'await encore
await vi.advanceTimersByTimeAsync(3000)             // au cœur du backoff (1 s puis 2 s)
expect(result.current.reconnecting).toBe(true)      // état « reconnexion » actif
expect(localStorage.getItem('hub_refresh_token')).not.toBeNull()
await vi.runAllTimersAsync()                        // épuise les 7 essais (~60 s simulés)
expect(await cycle).toBe(false)
expect(result.current.reconnecting).toBe(false)     // cycle terminé : état levé
expect(localStorage.getItem('hub_token')).not.toBeNull()
expect(localStorage.getItem('hub_refresh_token')).not.toBeNull()
// Après épuisement, l'app n'a rien à faire : le PROCHAIN échec réseau ou 401
// (requête, refresh proactif, retour SSE) relance un cycle complet.

// 401 explicite : purge + déconnexion.
fetch.mockResolvedValue(ok({ status: 401 }))
await result.current.refreshAccessToken()
expect(localStorage.getItem('hub_refresh_token')).toBeNull()
```

## Limites (à connaître, pas à contourner)

- **Redémarrage > ~60 s** : après épuisement du backoff le cycle s'arrête
  (tokens conservés) et `reconnecting` **repasse à `false`** — le client a
  renoncé POUR CE CYCLE, l'état « reconnexion » n'est pas maintenu à l'infini.
  La reprise se fait au prochain déclencheur (refresh proactif, 401 d'une
  requête, retour SSE) : chaque nouvel échec réseau relance un cycle complet.
  L'app n'a rien à faire ; elle peut afficher une erreur de données en
  attendant. L'utilisateur peut aussi recharger la page : la restauration
  silencieuse au boot rejoue le refresh.
- **Rejeu ≠ idempotence** : le client rejoue **une seule fois** chaque requête
  en file (jamais deux), mais le rejeu d'une POST/PUT/DELETE dont la première
  exécution a peut-être été **traitée** (réponse perdue pendant la coupure)
  peut dupliquer l'effet de bord — la file ne distingue pas GET des écritures.
  Pour les endpoints non idempotents sensibles (paiement, double envoi),
  prévoir une garde côté serveur (idempotency-key) ; ne pas « corriger » ça
  côté client en cassant le contrat de rejeu.
- **Boot pendant une indisponibilité** : la restauration reste en état
  « Connexion au Hub… » pendant le backoff, puis l'écran de connexion
  s'affiche — tokens conservés, un clic (ou le retour du Hub) restaure.
- Le contrat couvre le **client**. Le Hub ne renvoie que du 401 sur
  `/token/refresh` ; si un jour un proxy interpose des 401 « infra » (auth
  proxy, WAF), il faut les distinguer côté Hub — jamais en assouplissant le
  contrat client.

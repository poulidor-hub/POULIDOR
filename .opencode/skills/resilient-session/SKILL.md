---
name: resilient-session
description: 'Resilient session contract of the socle: a NETWORK failure (Hub/API restarting, timeout, 5xx) NEVER logs the user out — the refresh retries with backoff, in-flight requests are queued and replayed after reconnection; only an EXPLICIT 401/403 from the refresh endpoint (revoked/expired token) logs out. Use when touching the auth client, refresh logic, SSE recovery, or diagnosing "Session expirée" after a restart. Triggers on: "session expirée", "déconnexion au redémarrage", "refresh token", "reconnexion", "401 en rafale", "session résiliente", "token refresh fail".'
argument-hint: 'What happened, for example: users logged out while the Hub was restarting, refresh storm after a deploy, SSE reconnect loop'
---

# Session résiliente — le réseau ne déconnecte jamais

Contrat validé (incident 12/2026 : les utilisateurs perdaient leur session à
chaque redémarrage du Hub ou de l'API d'une app) : la déconnexion est réservée
aux **refus explicites** du serveur d'authentification. Un client front ne
déduit JAMAIS « session morte » d'un échec réseau — « injoignable » et
« révoqué » sont deux informations différentes, et seule la seconde déconnecte.

Vocabulaire : l'état « reconnexion » est le booléen `reconnecting` exposé par
`useAuth()`. Il est **activé** (`true`) pendant le backoff d'un cycle de refresh
et **abaissé** (`false`) à la fin du cycle — succès, rejet ou épuisement.

## Le contrat

| Cas | Comportement du client |
|---|---|
| `fetch` du refresh lancé (réseau mort, timeout, DNS) | **Retry avec backoff** (1 s → 2 s → 4 s → 8 s → 15 s → 30 s, 7 essais max), tokens **conservés**, état « reconnexion » **activé**. **Jamais de déconnexion.** |
| Réponse non-2xx **autre que 401/403** (5xx, 429, 502 d'un proxy pendant un restart) | Idem : **transitoire**, retry avec backoff, tokens conservés. |
| **401/403 explicites** du endpoint de **refresh** (`POST /api/auth/token/refresh` — refresh token révoqué/expiré) | **Déconnexion** (ou purge silencieuse + auto-SSO au chargement). Le Hub ne renvoie que du 401 sur cet endpoint (rotation), cf. `HUB_base/hub/app/routes/auth.py`. |
| **Refus du lancement HUB** (`renewFromHub`, `POST /api/auth/apps/{slug}/launch`) | **Jamais une déconnexion de session.** Réseau / 5xx → `false`, jetons intacts. **401** (jeton d'accès expiré ou invalide) → `false`, jetons intacts, aucune navigation : tant qu'un refresh token existe, le cycle de refresh tranche. **403** (application désactivée, accès refusé, utilisateur désactivé) → `false` et **retour au Hub sans `action=logout`** (racine du Hub, jetons intacts). |
| Jeton d'accès **expiré au chargement** (onglet restauré, F5 après suspension) | Avec un refresh token → **cycle de refresh** (rotation), en mode silencieux : un refresh token révoqué se termine en purge locale puis auto-SSO, jamais en redirection `action=logout`. Sans aucun refresh token → **auto-SSO du boot, exactement comme sans aucun jeton** (redirection `?callback=` si le Hub est joignable via `health/detailed`, jamais `action=logout` ; écran de connexion sinon) ; le lancement HUB y répond 401 et ne navigue pas. Rattrapage unique à 30 s sur échec transitoire. |
| **Renouvellement proactif** (2 min avant l'expiration) | Avec un refresh token → **cycle de refresh** (rotation). **Sans refresh token** → lancement HUB, le jeton d'accès étant encore valide : 200 → jetons complets (accès + refresh token dédié) ; 403 → retour au Hub sans `action=logout` ; 401 (jeton déjà mort) → **auto-SSO**, comme un boot sans jeton (sans la sonde de santé : le Hub vient de répondre) ; réseau / 5xx → rattrapage unique à 30 s. Rien n'est relancé si la session a été purgée ailleurs (autre onglet). |
| Requêtes en vol pendant l'indisponibilité | **Mises en attente** puis **rejouées une fois** à la reconnexion (retour du flux SSE ou refresh réussi). Délai borné (2 min) : au-delà, la requête est rejetée et TanStack Query reprend la main avec son propre retry. |
| Reconnexion SSE | **Inchangée** (recovery 10 s / 30 s, re-lecture du token stocké — cf. storm 401 du 29/11/2026). Le `onopen` ne fait qu'**abaisser** l'état « reconnexion » et rejouer la file. |

## Où vit le contrat

Tout est dans le socle (`@poulidor/hub-socle`, consommé par le gabarit et les
apps via le lien `file:`) — une app n'écrit JAMAIS son propre client auth :

- `frontend/src/context/AuthContext.jsx` — `refreshAccessToken` (cycle
  single-flight + backoff), `renewFromHub` (lancement HUB, jamais déconnectant,
  et renouvellement proactif des onglets sans refresh token), `autoSso`
  (redirection SSO du boot et des jetons morts sans refresh token), `authFetch`,
  file de rejeu (`replayAfterReconnect` / `notifyReconnected`), état
  `reconnecting` ;
- `frontend/src/hooks/useApiQuery.js`, `useApiMutation.js` — mise en file des
  fetchs en échec réseau ;
- `frontend/src/hooks/useLiveEvents.js` — `onopen` → état abaissé + rejeu de la
  file ;
- `frontend/tests/session/` — la suite versionnée du contrat (`node --test`,
  exécutée en CI) : tout changement sur les fichiers ci-dessus la laisse verte.

## Les trois règles

1. **Un échec réseau ne déconnecte jamais.** `fetch` qui lance, 5xx, 429,
   timeout → `classifyAuthResponse()` renvoie `'transitoire'` → backoff, tokens
   intacts, `reconnecting = true`. L'utilisateur voit un état « reconnexion »,
   pas un écran de login.
2. **Seul un refus explicite du REFRESH déconnecte.** 401/403 de
   `POST /api/auth/token/refresh` → `'rejet'` → `logout()` (ou
   `purgeLocalTokens()` + auto-SSO en mode `quiet` au chargement). C'est la
   SEULE voie de déconnexion automatique, à part `force_logout` (événement SSE
   admin, déjà dédié). Un 401/403 d'un **autre** endpoint n'est pas un verdict
   de session : une requête applicative le remonte à l'appelant (après une
   tentative de refresh sur le 401), le lancement HUB ramène au Hub sans
   déconnexion (403) ou rend la main (401).
3. **Les requêtes en vol sont mises en attente, pas abandonnées.** Un fetch en
   échec réseau est enregistré (`replayAfterReconnect`) et rejoué une fois à la
   reconnexion (`notifyReconnected`, déclenché par `onopen` SSE Hub **et**
   interne, ou par un refresh réussi). Un 401 pendant un refresh attend le
   cycle **partagé** (single-flight) puis rejoue avec le token frais.

## Lancement HUB (`renewFromHub`) : un appoint, pas la voie de renouvellement

Le lancement `POST /api/auth/apps/{slug}/launch` **exige un jeton d'accès
valide** : à un jeton expiré, le Hub répond 401. Un jeton expiré se renouvelle
donc par `refreshAccessToken()` (jeton de refresh + rotation), jamais par le
lancement — c'est le logout aveugle d'un lancement à 401 qui déconnectait un
utilisateur dont le refresh token valide avait restauré la session. Le
lancement sert aux longs traitements quand un jeton d'accès encore valide doit
être renouvelé sans repasser par le portail, et au **renouvellement proactif
des onglets sans refresh token** (2 min avant l'expiration : le jeton est
encore valide, le lancement rend des jetons complets et la session bascule
ensuite sur le cycle de refresh). S'il y est refusé en 401, le jeton était déjà
mort : auto-SSO, comme un boot sans jeton. Au chargement d'un jeton déjà
expiré sans refresh token, il est encore tenté (dernier recours : il ne réussit
que si le Hub accepte encore le jeton) ; l'auto-SSO du boot, lui, agit toujours
comme sans aucun jeton.

Un **403** du lancement dit « le Hub reconnaît la session, mais cette app ne
s'ouvre pas pour cet utilisateur » (application désactivée, accès refusé) :
l'utilisateur est ramené à la **racine du Hub**, sans `action=logout` — sa
session Hub reste valide, seuls ses jetons locaux restent en place.

## Ce qui est déjà fourni par le socle (ne pas réimplémenter)

```jsx
const {
  reconnecting,          // true pendant le backoff — affichable en bandeau
  replayAfterReconnect,  // (run) => Promise : met une requête en file
  notifyReconnected,     // abaisse l'état « reconnexion » + rejoue la file
} = useAuth()

{reconnecting && <div className="banner">Reconnexion au Hub…</div>}
```

- `refreshAccessToken` est **single-flight** : les 401 en rafale partagent le
  même cycle (verrou inter-onglets `navigator.locks` conservé) et rejouent tous
  au token frais — plus de `false` immédiat pour les appelants concurrents.
- Les hooks `useApiQuery` / `useApiMutation` et `authFetch` mettent déjà en
  file leurs fetchs en échec réseau : une page utilisant ces hooks hérite du
  contrat sans une ligne de code.
- Le renouvellement proactif (2 min avant expiration) passe par le refresh
  token quand il en existe un, sinon par le lancement HUB ; le rattrapage à
  l'expiration reste un filet de sécurité. Aucun ne déconnecte sur échec
  transitoire. Leur rattrapage 30 s est **unique** (pas de boucle) et n'est
  jamais armé par un effet déjà nettoyé (le jeton a changé pendant l'appel).

## Anti-patterns (tous responsables de l'incident)

- **`if (!response.ok) logout()`** sur le endpoint de refresh : un 502 pendant
  un restart déconnecte tout le parc. Seuls 401/403 sont déconnectants.
- **`logout()` sur un 401/403 du lancement HUB** : un 403 dit « app refusée »
  (retour au Hub, sans `action=logout`), un 401 « jeton d'accès expiré »
  (rafraîchir, pas déconnecter).
- **Renouveler un jeton expiré par le lancement** : il répond 401 à un jeton
  expiré — passer par `refreshAccessToken()` quand un refresh token existe,
  sinon par l'auto-SSO.
- **Compter sur le seul refresh proactif dans un onglet sans refresh token** :
  il n'a rien à présenter ; le lancement HUB (jeton encore valide) est la voie.
- **Déduire un logout d'un `catch` réseau** (`renewFromHub` qui retourne
  `false` → `logout()` aveugle) : l'exception réseau n'est pas un refus.
- **`false` immédiat quand un refresh est déjà en cours** : les requêtes
  concurrentes meurent au lieu d'attendre le cycle partagé. Single-flight
  obligatoire.
- **Traiter la déconnexion SSE comme une fin de session** : `onerror` →
  recovery (10 s / 30 s, token RE-LU du localStorage), jamais `logout()`.
- **Timer de reconnexion avec le token figé dans la closure** : re-lecture du
  token stocké à chaque reprise (rotation inter-onglets possible).
- **Boucle de retry sans borne ni backoff** : le backoff est plafonné
  (7 essais ≈ 60 s) et la file de rejeu bornée (2 min) — ensuite on lâche,
  les déclencheurs existants (proactif, SSE, focus) relancent.

## Vérification

Le contrat est **verrouillé par une suite versionnée** dans le socle :
`cd frontend && npm test` (`frontend/tests/session/`, runner natif
`node --test`, seul `esbuild` requis — même commande en CI). Toute
modification de `AuthContext.jsx`, de `useApiQuery.js`, `useApiMutation.js` ou
`useLiveEvents.js` se fait avec un scénario rouge puis vert dans cette suite.

Un changement sur ces fichiers se vérifie aussi **sans tuer une session** :

1. Le Hub reste debout, l'app ouverte : `docker compose restart` de l'API de
   l'app (ou du Hub) → l'utilisateur ne voit AUCUN écran de connexion, la
   page refonctionne dès le retour (bandeau « reconnexion » possible).
2. `refreshAccessToken` en erreur réseau simulée (Hub coupé + token expiré) :
   les tokens localStorage **restent présents** après 2 min.
3. Refresh token volontairement révoqué (rotation forcée) : déconnexion
   propre — c'est le seul chemin automatique.
4. Rôle retiré sur une app pendant qu'elle est ouverte, puis appel de
   `renewFromHub()` : retour à la racine du Hub, session Hub conservée
   (dashboard si elle vit) — jamais l'écran « Déconnecté ».

Test unitaire type côté app (harnais fetch mocké + `vi.useFakeTimers()` —
OBLIGATOIRE, sinon le backoff cumulé fait durer le test ~60 s en temps réel) :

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
expect(result.current.reconnecting).toBe(false)     // cycle terminé : état abaissé
expect(localStorage.getItem('hub_token')).not.toBeNull()
expect(localStorage.getItem('hub_refresh_token')).not.toBeNull()
// Après épuisement, l'app n'a rien à faire : le PROCHAIN échec réseau ou 401
// (requête, refresh proactif, retour SSE) relance un cycle complet.

// 401 explicite du REFRESH : purge + déconnexion.
fetch.mockResolvedValue(ok({ status: 401 }))
await result.current.refreshAccessToken()
expect(localStorage.getItem('hub_refresh_token')).toBeNull()
```

## Limites (à connaître, pas à contourner)

- **Redémarrage > ~60 s** : après épuisement du backoff le cycle s'arrête
  (tokens conservés) et `reconnecting` **est abaissé** — le client a
  renoncé POUR CE CYCLE, l'état « reconnexion » n'est pas maintenu à l'infini.
  La reprise se fait au prochain déclencheur (refresh proactif, 401 d'une
  requête, retour SSE) : chaque nouvel échec réseau relance un cycle complet.
  L'app n'a rien à faire ; elle peut afficher une erreur de données en
  attendant. L'utilisateur peut aussi recharger la page : la restauration
  silencieuse au boot rejoue le refresh.
- **Aucun signal d'interface pour une requête applicative en attente seule**
  (choix de conception) : `reconnecting` n'est activé QUE par un cycle de
  refresh en backoff. Si l'API de l'app est indisponible mais le Hub joignable,
  une requête mise en file n'affiche aucun bandeau jusqu'à son rejet à 2 min ;
  l'app qui veut un indicateur s'appuie sur l'état de chargement / d'erreur de
  TanStack Query (`isPending`, `isFetching`, `error`).
- **Rejeu ≠ idempotence** : le client rejoue **une seule fois** chaque requête
  en file (jamais deux), mais le rejeu d'une POST/PUT/DELETE dont la première
  exécution a peut-être été **traitée** (réponse perdue pendant la coupure)
  peut dupliquer l'effet de bord — la file ne distingue pas GET des écritures,
  et `useApiMutation` rejoue comme les autres (aucune option par appel ne
  désactive le rejeu). Pour les endpoints non idempotents sensibles
  (paiement, double envoi), prévoir une garde côté serveur (idempotency-key) ;
  ne pas « corriger » ça côté client en cassant le contrat de rejeu.
- **Session « accès seul » dans un onglet sans refresh token** (comportement
  voulu) : le renouvellement proactif repasse par le lancement HUB ; si le Hub
  le refuse (403 : application désactivée, accès refusé — cas du fallback
  « access seul » de la page SSO du Hub), l'utilisateur est ramené à la racine
  du Hub à l'échéance du renouvellement — environ 13 minutes après
  l'ouverture pour un jeton de 15 minutes (durée de vie − 2 min) —, session
  Hub conservée, au lieu de rester dans une app en échec jusqu'au rechargement.
- **Boot pendant une indisponibilité** : la restauration reste en état
  « Connexion au Hub… » pendant le backoff, puis l'écran de connexion
  s'affiche — tokens conservés, un clic (ou le retour du Hub) restaure.
- Le contrat couvre le **client**. Le Hub ne renvoie que du 401 sur
  `/token/refresh` ; si un jour un proxy interpose des 401 « infra » (auth
  proxy, WAF), il faut les distinguer côté Hub — jamais en assouplissant le
  contrat client.

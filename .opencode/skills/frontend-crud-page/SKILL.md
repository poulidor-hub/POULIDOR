---
name: frontend-crud-page
description: 'Build or update a React CRUD page that follows this repo''s TanStack Query conventions: useApiQuery for reads, useApiMutation for writes, hierarchical queryKeys, invalidateKeys after mutations, conditional auth. Use for adding a list/detail/create/edit/delete page, paginated tables, or fixing fetch+useState anti-patterns.'
argument-hint: 'CRUD scope, for example: list page for /api/items, detail + edit form, paginated table with filters'
---

# Frontend CRUD Page

Use this skill when the task is to add or rework a React page that reads and writes a backend resource. It enforces the conventions from [docs/DATA_FETCHING.md](../../../docs/DATA_FETCHING.md).

This skill covers the frontend only. For the backend endpoint side, ask the agent to create the endpoint following `backend/routes/items.py` as the standard.

## UI Directive (HUBCSS) — read first

Every page follows the canonical structure. Copy it, don't invent:

```
Header global (Header.jsx) → .container → <PageHeader /> → ONE toolbar (.hub-toolbar) → ONE hub-panel (content)
```

- Use [frontend/src/components/PageHeader.jsx](../../../frontend/src/components/PageHeader.jsx) for the page header — it owns the page's ONLY `h1` (single back button, version pill, actions slot). Never render a second `h1`.
- ONE toolbar per page, rendered by the page under the PageHeader.
- A modal is NOT a page: content that needs tabs or navigation is a **route**.
- No card inside card: `PageHeader → toolbar → hub-panel`, no nesting.
- Style with seed classes only (`hub-*` from `public/design-system/current/`) — no ad hoc CSS, no extra UI dependencies.
- List pattern to copy: [frontend/src/components/ExampleList.jsx](../../../frontend/src/components/ExampleList.jsx).

Full recipe and rules: [frontend/README.md](../../../frontend/README.md).

## What This Repository Uses

- Read hook: `useApiQuery` from `@poulidor/hub-socle/hooks/useApiQuery.js` (these hooks live in the socle package, not in `frontend/src/`).
- Mutation hook: `useApiMutation` from `@poulidor/hub-socle/hooks/useApiMutation.js`.
- API base URL via `ConfigContext` (`@poulidor/hub-socle/context/ConfigContext.jsx`); auth token via `AuthContext` (`@poulidor/hub-socle/context/AuthContext.jsx`).
- Reference component for paginated lists with filters: [frontend/src/components/ExampleList.jsx](../../../frontend/src/components/ExampleList.jsx) (canonical HUBCSS list composition).

## Procedure

1. Define the queryKey contract for the resource.
   - List: `['<domain>']`
   - Filtered or paginated list: `['<domain>', filter, page, perPage]`
   - Single item: `['<domain>', id]`
   - Include every variable that affects the response in the queryKey.

2. Implement the read with `useApiQuery`.
   - Pass `queryKey`, `endpoint`, and `params` for query string values.
   - Use `auth: true` when the endpoint requires a token, so the query is disabled until login.
   - For polling (status, health), pass `refetchInterval` and consider `retry: false`.

3. Implement writes with `useApiMutation`.
   - Static endpoint: `endpoint: '/api/<resource>'` with `method: 'POST'`; `mutate(body)` sends the body as JSON.
   - Dynamic endpoint: `endpoint: ({ id }) => '/api/<resource>/' + id`; `mutate({ id, body: {...} })` for PUT, `mutate({ id })` for DELETE.
   - **Default to optimistic updates with rollback** via `optimisticUpdate: { queryKey, updater }`. The `updater(old, payload)` must return a new immutable value. The hook handles snapshot, rollback on error, and invalidation in `onSettled` automatically.
   - Use `invalidateKeys` alone only for fire-and-forget actions whose result is not displayed (seed, job trigger, action without list state).
   - For multiple caches in one mutation, use `optimisticUpdates: [{ queryKey, updater }, ...]`.
   - Use `mutation.isPending`, `isError`, `error`, `isSuccess`, and per-call `onSuccess` / `onError` callbacks for UX feedback.

4. Wire live events.
   - Data that changes server-side outside your own mutation (another user's edit, background job, import) must arrive via `useLiveEvents`: one `emit_event` backend + one mapping line + one test. Full procedure: [realtime-live-events](../realtime-live-events/SKILL.md).

5. Wire the UI.
   - Render loading and error states from the query result.
   - Disable submit buttons while `mutation.isPending` is true.
   - For dependent or conditional rendering, gate on `data` being present rather than negating `isLoading` only.

6. Validate.
   - Confirm the data refresh happens automatically after a mutation (no manual refetch).
   - Open React Query DevTools and verify each unique combination of filters produces its own queryKey.
   - Run `cd frontend && npm run build` for non-trivial changes.

## Anti-Patterns To Avoid

- `fetch + useState + useEffect` for data loading; always go through `useApiQuery`.
- Mutations with neither `optimisticUpdate` nor `invalidateKeys`; the UI will silently go stale.
- Falling back to `invalidateKeys` alone when an `optimisticUpdate` would give a snappier UX (default to optimistic).
- Mutating `old` inside an `updater` (e.g. `old.items.push(...)`); always return a new array/object.
- Variables (filters, page, id) outside the queryKey; the cache will return stale data.
- Bypassing `ConfigContext` or `AuthContext` to hardcode URLs or tokens.
- Polling `refetchInterval` as a reflex to keep a screen fresh; server-side changes arrive via `useLiveEvents` ([realtime-live-events](../realtime-live-events/SKILL.md)) — reserve polling for connection/status indicators.

## Guardrails

- Keep endpoints relative to `config.apiUrl`; never hardcode a host.
- Do not introduce a parallel HTTP client or a second TanStack Query instance.
- For protected resources, the matching backend role rules live in [docs/API.md](../../../docs/API.md); align the UI states (hide actions the user cannot perform).

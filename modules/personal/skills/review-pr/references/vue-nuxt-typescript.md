# Vue / Nuxt / TypeScript review reference

Repos: `dashboard` (Vue SPA), `wizard-web` (the checkout widget, client-side),
`payment-links-app` and `customer-portal` (Nuxt + Vue, SSR), `fintoc-node` (SDK,
no framework).

Check the repo's own conventions first — these repos differ in Vue and Nuxt major
versions, so confirm the API in use (`package.json`, neighbouring components)
instead of assuming.

## Server vs client (the SSR repos)

- `window`, `document`, `localStorage` touched during setup or SSR render — it crashes or silently differs on the server. Must be inside a client-only guard or an `onMounted`.
- Hydration mismatch: markup that depends on time, randomness, or client-only state rendered on both sides.
- Secrets in the SSR payload: only `runtimeConfig.public` is meant for the client, and everything in it ships to the browser. A private key read into component state leaks.
- Data fetching: a missing or non-unique key on `useAsyncData`/`useFetch` breaks dedup and cache. Fetching in a lifecycle hook instead of the composable refetches on every navigation.
- What renders while data is pending, and what renders when the request fails? A spinner with no error branch is an unhandled failure the user sees as a blank screen.

## Reactivity

- Destructuring a `reactive` object or `props` drops reactivity — needs `toRefs`/`computed`.
- `watch` doing work that a `computed` expresses declaratively. Watchers that mutate what they watch.
- Missing or index-based `:key` in `v-for` over items that reorder or get removed.
- State shared at module scope in an SSR app is shared **across requests** — it must live in a composable or store instance, never a module-level `ref`.
- Cleanup: listeners, intervals, and observers registered in `onMounted` and never removed in `onUnmounted`.

## TypeScript

- `any`, `as` assertions, and non-null `!` used to silence the compiler instead of modeling the real shape — each one is a runtime error waiting for production data.
- API responses typed optimistically: the type says the field is there, the payload says it's optional.
- A union of string literals or an enum beats stringly-typed state.
- Public SDK surface (`fintoc-node`): a changed exported type is a breaking change for consumers, and it needs the same treatment in `fintoc-python`.

## Money and user-facing behavior

- Amounts as floats, or division to display currency — the smallest-unit rule applies in the front too. Format at render time, keep integers in state.
- Locale and currency: multi-country means the same component renders CLP and MXN. Check the formatter, not just the number.
- Unhandled promise rejections in event handlers (`async` handler with no `catch`), double submits with no disabled state, and forms that lose input on a failed request.
- Whitelabel: consumer-facing copy, logos, and colors respect the merchant's config — no hardcoded Fintoc branding on payer-facing views.

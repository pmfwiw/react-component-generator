# AGENTS.md

Frontend-specific operational and architectural guidelines for React components and hooks.

## Module Context

`src/` contains the Vite+React frontend (React 19, TypeScript strict mode). Core responsibilities: render UI for prompt input, display provider/API key selection, manage component generation state via custom hook, render generated components via react-live sandbox, and communicate with backend via `/api/generate` endpoint.

## Tech Stack & Constraints

- **Framework:** React 19 (strict mode, no class components).
- **Language:** TypeScript (strict mode enabled; use types from `src/types/index.ts`).
- **Bundler:** Vite (configured in `vite.config.ts`).
- **Styling:** CSS modules and inline styles (no Tailwind, no CSS-in-JS libraries).
- **Sandbox:** react-live for runtime component rendering (only React available in scope, no external libraries).
- **API Client:** Native `fetch()` API only (no axios, no RTK Query).

## Implementation Patterns

**Custom Hook Pattern (`useComponentGenerator`):**
- Returns `{ components, isLoading, error, generate, removeComponent, clearAll }`.
- `generate(prompt, apiKey?, provider)` is async; internally calls `/api/generate`, handles errors, and updates state.
- Uses `useCallback` for memoized functions to prevent unnecessary re-renders.
- State: `components` (array of GeneratedComponent), `isLoading` (boolean), `error` (string | null).

**Component File Structure:**
- One component per file in `src/components/`.
- Export named component function.
- No default exports except in `main.tsx`.

**Type Definitions:**
- All types in `src/types/index.ts`.
- Export `Provider` type ('anthropic' | 'google') and `GeneratedComponent` interface.
- Do not define types inline; centralize them.

**API Call Pattern:**
```typescript
const res = await fetch('/api/generate', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ prompt, ...(apiKey && { apiKey }), provider }),
});

const data = await res.json();
if (!res.ok) throw new Error(data.error || 'Failed to generate');
// Process data.code
```

**Error Handling:**
- Catch errors in try/catch within async functions.
- Set error state via `setError(message)`.
- Display errors to user via error banner (already in App.tsx).
- Never log sensitive data (API keys) to console.

**State Management:**
- Use `useState` for local component state (provider, apiKey, showKey in App.tsx).
- Use custom hook for shared generation logic (components array, loading state).
- No Redux, Zustand, or Context API beyond this.

**Provider Switching:**
- Switching providers clears the current API key input (see App.tsx `handleProviderChange`).
- Check `.env` keys via `/api/config` endpoint (called in `useEffect` once on mount).
- Display `.env 설정됨` badge if key is available in env.

## CSS Conventions

**CSS Module Naming:**
- Components with styles: `ComponentName.tsx` + `ComponentName.module.css`.
- Or use inline styles for simple components.

**No Tailwind, CSS-in-JS, or utility frameworks:** App relies on vanilla CSS for styling.

## Testing Strategy

No automated test suite currently. Manual testing:
1. Start `bun run dev` to run both backend and frontend.
2. Navigate to http://localhost:5173.
3. Test provider switching (Anthropic, Google).
4. Test API key input (manual entry + .env detection).
5. Test prompt submission and component generation.
6. Test preview rendering, code copying, regeneration, and deletion.
7. Test edge cases: empty prompt, missing API key, backend errors.

## Local Golden Rules

### Do's

- Always use `fetch()` with proper error handling (check `res.ok` before processing JSON).
- Always pass `provider` to `/api/generate` endpoint; never assume default.
- Always memoize callbacks in hooks with `useCallback` to prevent child re-renders.
- Always centralize types in `src/types/index.ts`.
- Always test in actual browser (React DevTools, Network tab) before declaring work complete.

### Don'ts

- Do not use class components; only function components with hooks.
- Do not import external libraries into generated component code (react-live scope is restricted).
- Do not hardcode API keys or model names; pass through backend.
- Do not use `any` in TypeScript; leverage strict mode and explicit types.
- Do not add state management libraries (Redux, Zustand, Context) without root AGENTS.md approval.
- Do not use `console.log()` with sensitive data or leave debugging statements in production code.

## Component Inventory

- **App.tsx:** Main app layout, provider/API key UI, component gallery.
- **PromptInput.tsx:** Prompt textarea and generate button.
- **ComponentCard.tsx:** Individual generated component card (preview, code, actions).
- **LivePreview.tsx:** react-live wrapper for rendering components.
- **CodeView.tsx:** Code display and copy button.
- **useComponentGenerator.ts:** Custom hook managing generation logic and state.
- **types/index.ts:** Central type definitions.

---

Last updated: 2026-04-20

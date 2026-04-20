# AGENTS.md

Governance and operational guidelines for AI agents in the react-component-generator project.

## Operational Commands

All commands must use **Bun**, not npm/yarn/pnpm.

```bash
bun install          # Install dependencies
bun run dev          # Run API server (port 3002) + Vite frontend (port 5173) concurrently
bun run server       # Run API server with file watch mode
vite                 # Run frontend dev server only
bun run build        # Build both TypeScript and Vite bundle
bun run lint         # Run ESLint across all files
bun run preview      # Preview built app
```

For development: Use `bun run dev` to test both services simultaneously. For debugging the API server only, use `bun run server` in one terminal and `vite` in another.

## Golden Rules

### Immutable Constraints

1. **API Key Management:** Never hardcode API keys in code. Use environment variables or client-provided keys via the backend proxy. Backend (`server/index.ts`) is the single source of truth for key resolution.

2. **System Prompt:** Modifications to `server/index.ts` lines 1-43 (system prompt) directly affect all generated components. Changes must preserve the rule that components use **inline styles only, plain JavaScript (no TypeScript), and must call `render()`**.

3. **Backend as Proxy:** All AI API calls must route through the Bun server at `server/index.ts`. Frontend must never call Claude or Gemini APIs directly.

4. **React 19 + Vite Only:** Do not introduce other build tools, bundlers, or React versions. Vite is locked in `package.json`.

### Do's

- Always run `bun install` after `package.json` changes.
- Test both services (`bun run dev`) before claiming work complete.
- Use `/api/generate` endpoint signature: `POST { prompt, apiKey?, provider }`.
- Check `.env` resolution in `server/index.ts` lines 53-56 when debugging key issues.
- Verify generated code runs via `react-live` by testing in the UI (http://localhost:5173).

### Don'ts

- Do not use npm, yarn, or pnpm. Use `bun` exclusively.
- Do not import external UI libraries in generated components (only React is available in react-live scope).
- Do not modify `tsconfig.app.json` or `tsconfig.node.json` without documenting the change.
- Do not add `process.env` access in frontend code (only in `server/index.ts`).
- Do not hardcode API endpoints; use relative paths like `/api/generate`.

## Project Context

**Purpose:** Instant React component generation via AI prompts with real-time preview and multi-provider support (Anthropic Claude, Google Gemini).

**Tech Stack:**
- Frontend: React 19, TypeScript, Vite, react-live
- Backend: Bun, Node.js standard library (no external frameworks)
- Providers: Anthropic Claude (claude-haiku-4-5-20251001), Google Gemini (gemini-2.5-flash)
- Tooling: ESLint, Concurrently

**Key Architecture:**
- Bun server on port 3002 proxies AI API calls, validates keys, and cleans generated code.
- Vite frontend on port 5173 manages UI state and renders components via react-live sandbox.
- System prompt ensures output is self-contained, styled, and executable without external imports.

## Standards & References

**Coding Conventions (governed by ESLint config):**
- React Hooks rules enforced via `eslint-plugin-react-hooks`.
- React Refresh plugin for fast module updates.
- TypeScript strict mode in `tsconfig.app.json`.

**Commit Message Format:** Conventional Commits (as referenced in recent commits).

**Maintenance Policy:** If code behavior diverges from these rules, propose an update to `AGENTS.md` rather than silently working around the discrepancy. Rules and code must stay synchronized.

## Context Map

- **[Backend API Logic (Bun Server)](./server/AGENTS.md)** — Modifying `/api/generate`, system prompt, provider logic, or error handling.
- **[Frontend Components & Hooks (React)](./src/AGENTS.md)** — Building UI components, managing state, or integrating with backend API.

---

Last updated: 2026-04-20

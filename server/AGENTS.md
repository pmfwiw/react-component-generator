# AGENTS.md

Backend-specific operational and architectural guidelines for the Bun API server.

## Module Context

`server/index.ts` is a lightweight Bun HTTP server that proxies AI API calls (Anthropic Claude, Google Gemini), validates API keys from environment variables or client input, and cleans generated code before returning it to the frontend. No external frameworks; uses only Node.js standard library + Bun APIs.

## Tech Stack & Constraints

- **Runtime:** Bun (not Node.js; use Bun-specific APIs like `Bun.serve()`).
- **HTTP:** Raw Bun HTTP server (no Express, Fastify, or other frameworks).
- **Fetch API:** Use native `fetch()` for external API calls (Anthropic, Google). Bun has built-in fetch.
- **Typing:** Use `as const` for literal type inference (e.g., PROVIDER_CONFIG, CORS_HEADERS).
- **Port:** Fixed at 3002; do not make configurable without updating frontend endpoint hardcodes and documentation.

## Implementation Patterns

**API Route Structure:**
```
GET /api/config -> Check for env keys (ANTHROPIC_API_KEY, GOOGLE_API_KEY)
POST /api/generate -> Accept { prompt, apiKey?, provider }, call AI, return { code }
OPTIONS * -> CORS preflight
```

**Key Resolution Logic:**
- `resolveApiKey(provider, clientKey?)` returns client key if provided, else env key, else null.
- Never log or expose keys in error responses.

**Code Cleaning Pipeline:**
- `stripCodeFences()` removes markdown code block markers.
- `ensureRenderCall()` appends `render(<ComponentName />)` if missing.
- Both functions operate on the raw AI response before returning to client.

**Error Handling by Status Code:**
- 503 (Service Unavailable) → "API 서버가 일시적으로 과부하 상태입니다. 잠시 후 다시 시도해주세요."
- 429 (Too Many Requests) → "요청이 너무 많습니다. 잠시 후 다시 시도해주세요."
- Other errors → Return error message from exception (truncate sensitive details).

**Provider-Specific Quirks:**
- Anthropic: Response shape is `{ content: [{ type, text }] }`. Filter for type='text' blocks.
- Google: Response shape is `{ candidates: [{ content: { parts: [{ text }] }, finishReason }] }`. Check `finishReason='MAX_TOKENS'` and throw user-facing error.

## System Prompt Management

The system prompt (lines 1-43) is the source of truth for component generation rules. It defines:
- Inline styles only, no CSS imports.
- Plain JavaScript (no TypeScript syntax).
- Must call `render(<ComponentName />)` at the end.
- No external imports except React (available globally in react-live).

To change generation behavior, modify this prompt. All changes must remain compatible with the react-live sandbox constraints.

## Testing Strategy

No automated tests in this project currently. Manual testing:
1. Start `bun run server` in one terminal.
2. Use `curl` or frontend UI to test `/api/config` and `/api/generate` endpoints.
3. Verify generated component renders in UI (http://localhost:5173).

For edge cases, test with:
- Missing API keys (should return 400 with helpful message).
- MAX_TOKENS error from Gemini (should return user-facing message).
- Code without `render()` call (should auto-append).
- Code with markdown fences (should strip).

## Local Golden Rules

### Do's

- Always validate that `resolvedKey` is not null before calling provider APIs.
- Use CORS headers on all responses (including errors) to prevent frontend request blocking.
- Extract JSON response type as `as { ... }` to catch shape mismatches early.
- Test both providers (Anthropic + Google) when modifying endpoint logic.

### Don'ts

- Do not add Express, Fastify, or any HTTP framework; Bun's native `serve()` is sufficient and required by this project.
- Do not expose raw API error messages to client; wrap or sanitize.
- Do not hardcode the model name in frontend code; keep it in `server/index.ts` as the single source of truth.
- Do not modify CORS headers without consulting frontend requirements.
- Do not add database or file system persistence without documenting in root AGENTS.md.

## Dependency Notes

Only dev dependency: `@types/bun` and `@types/node` for TypeScript. Production has zero external dependencies by design.

---

Last updated: 2026-04-20

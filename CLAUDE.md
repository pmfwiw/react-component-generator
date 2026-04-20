# CLAUDE.md

@AGENTS.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Architecture Overview

**React 컴포넌트 생성기** is a full-stack application with two main services:

1. **Frontend** (React 19 + Vite, port 5173)
   - `src/App.tsx`: Main app with provider selection, API key input, and component gallery
   - `src/hooks/useComponentGenerator.ts`: Custom hook managing generation state and API calls to backend
   - `src/components/`: Reusable UI components (LivePreview, CodeView, PromptInput, etc.)
   - Uses `react-live` to render generated components at runtime

2. **Backend** (Bun server, port 3002)
   - `server/index.ts`: API proxy server
   - Two endpoints: `/api/config` (check for env keys) and `/api/generate` (call AI APIs)
   - Supports multi-provider: Anthropic Claude (claude-haiku-4-5-20251001) or Google Gemini (gemini-2.5-flash)
   - System prompt is embedded in `server/index.ts` (defines React component generation rules)
   - Handles API key resolution: uses env vars if set, falls back to client-provided key
   - CORS headers allow frontend communication

**Data Flow**: User enters prompt → Frontend calls `/api/generate` → Backend calls selected AI provider → Backend cleans code (strips fences, ensures render() call) → Returns code to frontend → Frontend renders via react-live

## Common Commands

```bash
# Install dependencies (uses Bun)
bun install

# Run both API server (port 3002) and frontend dev server (port 5173)
bun run dev

# Run only API server with file watch
bun run server

# Run only frontend dev server
vite

# Build for production
bun run build

# Lint the code
bun run lint

# View built app
bun run preview
```

## Key Configuration Files

- **`.env.example`**: Template for environment variables (ANTHROPIC_API_KEY, GOOGLE_API_KEY)
- **`package.json`**: Scripts and dependencies (React 19, Vite, Bun types, TypeScript)
- **`tsconfig.app.json` / `tsconfig.node.json`**: TypeScript configuration (strict mode)
- **`.eslintrc.cjs`**: ESLint config (React, React Hooks, React Refresh plugins)

## Important Patterns

- **System Prompt** (`server/index.ts` lines 1-43): Defines how AI generates React components
  - Inline styles only (no imports)
  - Plain JavaScript (no TypeScript)
  - Must call `render(<ComponentName />)` at end
  - No external libraries—only React in global scope
- **API Key Security**: Backend validates and uses keys from `.env` or client input; never exposes to frontend
- **Component Cleanup**: `stripCodeFences()` and `ensureRenderCall()` normalize AI output before execution
- **Concurrency**: Uses `concurrently` package to run API + frontend in one command

## Development Notes

- TypeScript strict mode enabled; use existing types from `src/types/`
- ESLint rules enforce React Hooks best practices
- Frontend calls backend on `/api/generate`; backend URL must match server port (3002)
- Generated components run in a sandbox (`react-live` scope) with only React available
- Modify system prompt in `server/index.ts` to change component generation behavior

# CLAUDE.md

@AGENTS.md

This file provides guidance for the React frontend application.

## Overview

`src/` contains the React 19 + TypeScript frontend that:
- Displays UI for prompt input and provider/API key selection
- Manages component generation state via `useComponentGenerator` hook
- Renders generated components using react-live sandbox
- Communicates with the backend `/api/generate` endpoint

Key components:
- **App.tsx**: Main application layout and state management
- **useComponentGenerator.ts**: Custom hook for generation logic
- **components/**: Reusable UI components (LivePreview, CodeView, PromptInput, ComponentCard)
- **types/index.ts**: Centralized type definitions

See AGENTS.md for detailed React patterns, testing strategy, and golden rules.

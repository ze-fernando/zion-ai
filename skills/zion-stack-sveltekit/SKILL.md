---
name: zion-stack-sveltekit
description: Padrões Zion para SvelteKit — rotas nativas, load e actions no servidor, Tailwind, Bits UI e módulos de domínio. Usar com zion-coding-standards e zion-ui-design em tarefas SvelteKit.
---

# SvelteKit

## Stack padrão
SvelteKit com TypeScript, Tailwind, Bits UI (primitivas headless), Zod, bun.

## Estrutura
- Rotas em `src/routes/` (nativo). `+page.server.ts` para load e actions.
- Domínio em `src/lib/modules/<domain>/` com `components/`, `services/`, `schemas/`, `types/`.
- Compartilhado em `src/lib/core/`; código só de servidor em `src/lib/server/`.

## Regras
- Dados e autorização no `load` e nas actions do servidor, com checagem de dono/tenant.
- Actions validam com Zod e devolvem erros de campo com `fail()`.
- Progressive enhancement nos formulários (`use:enhance`).
- Visual por tokens; primitivas de interação via Bits UI.
- Testes com Vitest; e2e com Playwright; cobertura 100%.

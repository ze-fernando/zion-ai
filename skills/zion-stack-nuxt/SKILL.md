---
name: zion-stack-nuxt
description: Padrões Zion para Nuxt/Vue — módulos por domínio, composables, Tailwind, Reka UI e fronteira servidor/cliente. Usar com zion-coding-standards e zion-ui-design em tarefas Nuxt.
---

# Nuxt

## Stack padrão
Nuxt com TypeScript, Tailwind, Reka UI (primitivas headless), Zod, bun.

## Estrutura
- Rotas em `pages/`, API em `server/api/` — locais nativos.
- Domínio em `modules/<domain>/` com `components/`, `composables/`, `services/`, `schemas/`, `types/`.
- Compartilhado em `core/`.

## Regras
- Página compõe; componente renderiza; composable orquestra; service busca e mapeia.
- `useFetch`/`useAsyncData` com chaves estáveis e escopo por usuário.
- Autorização em `server/`; nunca confie só no cliente.
- Componentes com `<script setup lang="ts">`, props e emits tipados.
- Visual por tokens; primitivas de interação via Reka UI.
- Testes com Vitest + Vue Test Utils; e2e com Playwright; cobertura 100%.

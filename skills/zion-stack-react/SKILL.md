---
name: zion-stack-react
description: Padrões Zion para React com TypeScript — módulos por domínio, TanStack Query, React Hook Form, Zod, Tailwind e React Aria Components. Usar com zion-coding-standards e zion-ui-design em qualquer tarefa React (inclusive dentro de Next).
---

# React

Base: `zion-coding-standards` e `zion-ui-design`.

## Stack padrão
TypeScript strict, Vite (ou Next), TanStack Query, React Hook Form + Zod, Tailwind, React Aria Components para modal, drawer, menu, select, combobox, tooltip e date picker. bun.

## Estrutura
```text
src/
├── modules/<domain>/
│   ├── components/     UI do domínio (UserCard.tsx)
│   ├── pages/          composição de rota, se o roteamento for local
│   ├── hooks/          orquestração (useUserCreate)
│   ├── services/       chamadas HTTP e mapeamento de DTO
│   ├── schemas/        Zod
│   ├── types/          view models
│   └── index.ts        API pública do módulo
└── core/ (api client, componentes base, tokens, utils)
```

## Regras
- Página compõe, componente renderiza, hook orquestra, service busca e mapeia. Nada de `fetch` em componente.
- Estado de servidor no TanStack Query; estado de URL no roteador; estado efêmero local.
- Query keys centralizadas; invalidar só as afetadas.
- DTO da API é tipo de fronteira; mapeie para view model quando o formato diferir.
- Sem imports profundos entre módulos; use o `index.ts`.
- Props tipadas explicitamente. Composição em vez de prop booleana que muda modo.
- Effects com cleanup (`AbortController`, timers, listeners).
- Nunca guardar credencial ou dado sensível em storage do navegador.
- Visual somente por tokens do tema Tailwind; nada de cor ou espaçamento solto.

## Testes
Vitest + Testing Library por comportamento; Playwright para e2e. Cobertura 100%.

---
name: zion-stack-nextjs
description: Padrões Zion para Next.js — rotas nativas, fronteira servidor/cliente, cache por usuário e módulos de domínio. Usar com zion-stack-react, zion-coding-standards e zion-ui-design em tarefas Next.
---

# Next.js

Aplica tudo de `zion-stack-react`, com estas regras adicionais:

- Rotas, layouts e route handlers ficam na pasta nativa (`app/`). Regras e chamadas ficam em `src/modules/<domain>`; a rota só compõe.
- Server Components por padrão; `"use client"` apenas onde há interação.
- Autorização e operações privilegiadas sempre no servidor (server actions, route handlers), com checagem de dono/tenant.
- Dados lidos no servidor não são duplicados em cache do cliente sem motivo.
- Cache e revalidação escopados por usuário/tenant; nunca servir dado de um usuário a outro.
- Entradas de server actions validadas com Zod.
- Não migrar router ou major de versão sem pedido.
- Medir antes de otimizar (bundle, hidratação).

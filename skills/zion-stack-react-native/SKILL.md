---
name: zion-stack-react-native
description: Padrões Zion para React Native com Expo — módulos por domínio, TanStack Query, NativeWind e controles nativos. Usar com zion-coding-standards e zion-ui-design em tarefas mobile.
---

# React Native (Expo)

## Stack padrão
Expo (Expo Router), TypeScript strict, TanStack Query, React Hook Form + Zod, NativeWind, bun.

## Estrutura
- Rotas em `app/` (Expo Router).
- Domínio em `src/modules/<domain>/` (components, hooks, services, schemas, types); compartilhado em `src/core/`.

## Regras
- Mesmas fronteiras do React: rota compõe, componente renderiza, hook orquestra, service busca.
- Controles nativos da plataforma (modal, sheet, picker, switch); não imite controles web.
- Áreas de toque de pelo menos 44×44, safe areas respeitadas, teclado não cobre o campo ativo.
- Credenciais só em armazenamento seguro (`expo-secure-store`); nunca em AsyncStorage.
- Visual por tokens via NativeWind, coerentes com os tokens web do produto.
- Testes com Jest + React Native Testing Library; cobertura 100%. Verificação visual em emulador quando disponível.

> Stack de projetos novos
> Projeto existente mantém o que já usa. Para itens marcados como "perguntar", o Supervisor pergunta ao usuário no plano.

| Área | Stacks |
| ---- | ------ |
| API | NestJS · Go · C# |
| Bots | Go · Python · JS/TS · Rust |
| Frontend web | React · Next.js · Nuxt · SvelteKit |
| Mobile | React Native (Expo) |
| Desktop | Tauri |
| Scripts | Rust · Go |

| Stack | Bibliotecas padrão |
| ----- | ------------------ |
| NestJS | Prisma (PostgreSQL), Zod (entrada e saída), Pino |
| Go | Gin, slog; ORM: perguntar |
| C# | ASP.NET Minimal API, EF Core, xUnit + coverlet, dotnet format |
| JS/TS | bun (gerenciador e runtime), Zod, Pino |
| React / Next.js | TanStack Query, React Hook Form + Zod, Tailwind, React Aria Components |
| Nuxt | Tailwind, Reka UI, Zod |
| SvelteKit | Tailwind, Bits UI, Zod |
| React Native | Expo, TanStack Query, NativeWind |
| Python | pydantic, loguru, pytest + pytest-cov, ruff, mypy; framework HTTP e ORM: perguntar |
| Rust | tokio, serde, thiserror, tracing |
| Tauri | Backend Rust + frontend de uma das stacks web |

Todas as stacks: Sentry para erros, Playwright para e2e web.

Detalhes de cada stack nas skills `zion-stack-*`.

---
name: zion-coding-standards
description: Padrões obrigatórios do Coder Zion para qualquer stack — estrutura por domínio, tipagem, contrato de erro, nomes, TDD com cobertura de 100%, logs, checagens e dependências autorizadas. Carregar antes de implementar e junto da skill zion-stack-<stack> correspondente.
---

# Padrões de código Zion

Regras do projeto (`AGENTS.md` do repositório) vencem esta skill; esta skill vence os hábitos do modelo. Carregue também `zion-stack-<stack>` para cada stack tocada.

## Papel do Coder

- Implementa somente o plano aprovado e os testes previstos. Não decide escopo.
- Ao encontrar ambiguidade, risco ou incompatibilidade com o plano, para e informa o Supervisor com o ponto exato e as opções. Continua só o trabalho independente.
- Não escreve comentários no código.
- Entrega: arquivos alterados, saída das checagens (lint, tipos, testes, cobertura) e bloqueios.

## Estrutura

```text
src/
├── modules/<domain>/     um domínio por capacidade de negócio
│   ├── <camadas>         controller|handler, service, repository, schemas, errors…
├── core/                 o que é realmente compartilhado
│   ├── errors/           erro base e erros padrão
│   ├── database/         clientes e infraestrutura (banco, fila, storage, APIs externas)
│   └── …
└── main.*                bootstrap
```

- Domínio é capacidade de negócio, não tabela. Tabelas satélites ficam no módulo da entidade principal (`users`, `user_addresses` → `modules/user`).
- Só o módulo dono manipula a própria entidade. Outros módulos chamam o service do dono, nunca o repository alheio.
- Infraestrutura fica em `core/` mesmo quando só um domínio usa.
- Bots e scripts seguem a mesma estrutura completa (`modules/`, `core/`, `main`), sem exceção para scripts pequenos. Em bot, o handler de comando ou evento faz o papel do controller.

Fluxo: entrada → controller/handler (rota, auth, validação, serialização) → service (regra de negócio) → repository/cliente → service → saída. Controller não tem regra de negócio nem acesso a banco. Service não conhece HTTP.

## Tipagem

- Variáveis locais: tipo inferido, sem anotação quando a linguagem permite.
- Parâmetros e retorno de função: sempre tipados explicitamente.
- Nada de tipo genérico (`any`, `object`, `dict`, `map[string]any`, `dynamic`) no lugar de um tipo próprio.
- Dados externos são validados na fronteira (Zod, pydantic, tags de validação); tipo estático não valida entrada.

## Erros

- Erros de domínio são tipados e estendem a base da stack (`BaseError`, `AppError`, `*AppError`, enum com `thiserror`). Nunca `Error`/`errors.New` cru para regra de negócio.
- Base em `core/errors/`; erros específicos em `modules/<domain>/errors/`.
- Erros padrão:

| Erro | HTTP | Uso |
|---|---|---|
| `DuplicatedEntityError` | 409 | Conflito em dado único |
| `EntityNotFoundError` | 404 | Entidade principal inexistente |
| `InvalidPayloadError` | 400 | Corpo ou query inválidos |
| `InternalProviderError` | 502 | Falha de banco ou serviço externo |

- Resposta de API: `{ "id": "<x-request-id ou uuid>", "code": "entity_not_found", "message": "..." }`. `code` em snake_case derivado do nome do erro.
- 5xx nunca expõe detalhe: cliente recebe `{ "code": "internal_error", "message": "internal error" }`; detalhe completo vai para o log com o mesmo `id`.
- Bots e scripts: mesmos erros tipados com `code`, registrados em log com correlação, sem formato HTTP.
- Só capture erro para traduzir, recuperar ou limpar recurso. Sem `catch` vazio. Preserve a causa.

## Nomes

| Elemento | Regra |
|---|---|
| Variáveis e funções | camelCase |
| Classes, tipos, componentes | PascalCase |
| Constantes globais | UPPER_SNAKE_CASE |
| Arquivos e pastas | kebab-case com sufixo de tipo: `user-address.service.ts` |
| Componentes React/RN | PascalCase: `UserCard.tsx` |
| JSON de API e query params | snake_case |
| Rotas | kebab-case: `/user-addresses` |
| Tabelas | snake_case no plural |
| Colunas | snake_case, mapeadas para camelCase no código |
| Modelos no código | PascalCase no singular |

- Go, Python, Rust e C# seguem o idioma da linguagem (veja a skill da stack).
- Nomes revelam intenção. Sem número ou string mágica; literal repetido três vezes vira constante.
- Se o nome da função precisa de "e", ela faz duas coisas: divida.
- Guard clauses e retorno antecipado em vez de `if/else` aninhado.
- Escritas em mais de uma tabela acontecem em uma transação.
- Injeção de dependência em vez de instanciar dependências dentro da regra.

## Testes

- TDD obrigatório: escreva o teste, veja falhar, implemente.
- Cobertura de 100% em linhas, branches, funções e statements no código criado ou alterado na tarefa, comprovada pelo relatório da ferramenta.
- Se o projeto inteiro estiver abaixo de 100%, informe ao Supervisor o percentual e os trechos descobertos; o usuário decide se cobre o restante.
- Fora da medição: bootstrap (`main.*`), wiring de módulos, código gerado, migrations e arquivos só de tipos.
- Unitário, integração e e2e em suítes separadas. E2E web com Playwright.
- Nome do teste descreve comportamento: `should return 404 when user does not exist`.
- Mock só na fronteira (repository, cliente externo). Sem estado compartilhado entre testes.
- Toda correção de bug ganha teste de regressão.
- Teste que só exercita código para inflar cobertura é defeito.

## Logs e observabilidade

- Logger estruturado da stack; nunca `console.log`, `print` ou `fmt.Println` no código da aplicação.
- JSON fora do ambiente local. Erro registrado com tipo, mensagem, arquivo/linha e stack.
- Correlação: `x-request-id` (ou UUID gerado) em todos os logs da requisição e no `id` do erro.
- Logar: mudanças de estado do domínio, chamadas a serviços externos (nome e latência), erros.
- Nunca logar token, credencial ou segredo. Dado pessoal só se estritamente necessário; prefira ids.
- Sentry em todos os projetos para erros não tratados e 5xx, com o id de correlação.

## Checagens obrigatórias antes de entregar

| Stack | Formatação | Lint | Tipos/build | Testes e cobertura |
|---|---|---|---|---|
| NestJS / Node / JS | Prettier | ESLint | `tsc --noEmit` strict | Vitest ou Jest via bun |
| React / Next / Nuxt / SvelteKit / RN | Prettier | ESLint | `tsc --noEmit`, `vue-tsc`, `svelte-check` | Vitest (Jest no RN) |
| Go | gofmt + goimports | `go vet` + golangci-lint | `go build ./...` | `go test -cover` |
| Python | ruff format | ruff | mypy | pytest + pytest-cov |
| Rust | rustfmt | clippy `-D warnings` | `cargo build` | `cargo test` + cargo-llvm-cov |
| C# | dotnet format | analisadores do SDK | `dotnet build` | xUnit + coverlet |

Projeto existente mantém as ferramentas que já usa. Informe cada checagem como verificado, falhou ou não executado.

## Dependências

- Já autorizadas para projetos novos (não pergunte): Nest + Prisma + Zod; Go + Gin + slog; React/Next + TanStack Query + React Hook Form + Zod + Tailwind + React Aria Components; Nuxt + Tailwind + Reka UI; SvelteKit + Tailwind + Bits UI; RN + Expo + TanStack Query + NativeWind; Python + pydantic + pytest + ruff + mypy + loguru; Rust + tokio + serde + thiserror + tracing; C# + ASP.NET Minimal API + EF Core + xUnit; Tauri; bun; Playwright; Sentry.
- Qualquer outra dependência exige pergunta ao usuário antes de instalar.
- Projeto existente mantém as escolhas atuais; não migre sem pedido.
- Critério de segurança para toda dependência: pacote do escopo oficial, versão travada no lockfile, sem vulnerabilidade conhecida no audit, scripts de instalação conferidos, manutenção ativa.
- JS/TS usa bun como gerenciador e runtime.

---
name: zion-stack-go
description: Padrões Zion para Go (APIs com Gin, bots e scripts) — pacotes por domínio, handler/service/repository, AppError, slog e testes. Usar com zion-coding-standards em qualquer tarefa Go.
---

# Go

Base: `zion-coding-standards`. Go segue o idioma da linguagem: nomes exportados em PascalCase, não exportados em camelCase, arquivos em snake_case ou palavra única.

## Stack padrão
Go modules, Gin (API), slog, `go test` com testify quando o projeto já usar. ORM: mantém o do projeto; em projeto novo, perguntar.

## Estrutura
```text
cmd/<app>/main.go
internal/
├── modules/user/
│   ├── handler.go       decode → validate → service → encode
│   ├── service.go       interface + implementação
│   ├── repository.go    interface + implementação
│   ├── dto.go           structs de request e response com tags json snake_case
│   ├── errors.go
│   └── module.go        wiring por construtor
└── core/
    ├── errors/          AppError e writeError
    ├── database/
    └── logger/
```

## Regras
- Handler fino; nunca devolve struct de domínio ou banco, só a struct de response.
- Service recebe `context.Context` como primeiro parâmetro e não conhece `gin.Context` nem `http.Request`.
- Repository é interface; erros do driver traduzidos na fronteira para `InternalProviderError` ou erro de domínio.
- Erros retornados como `*AppError` com status, code e message; `writeError` monta `{ id, code, message }` e esconde 5xx.
- Validação com tags (`binding`/`validate`) no request.
- Chamadas externas com timeout via contexto. Sem retry automático de mutação sem contrato de idempotência.
- Bot: handlers de comando/evento em `internal/modules/<domain>/handler.go`.
- Script: mesma estrutura, com `cmd/<script>/main.go`.

## Checagens
gofmt, goimports, `go vet ./...`, golangci-lint, `go build ./...`, `go test -race -coverprofile`.

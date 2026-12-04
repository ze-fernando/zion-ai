---
name: zion-stack-csharp
description: Padrões Zion para APIs C# com ASP.NET Minimal API, EF Core e xUnit. Usar com zion-coding-standards em qualquer tarefa C#.
---

# C# (API)

Idioma da linguagem: PascalCase em tipos, métodos e propriedades; camelCase em locais e parâmetros; arquivos com o nome do tipo.

## Stack padrão
ASP.NET Minimal API, EF Core (com migrations), xUnit + coverlet, dotnet format, Serilog para log estruturado (perguntar se ausente).

## Estrutura
```text
src/<Project>/
├── Modules/User/ (UserEndpoints.cs, UserService.cs, UserRepository.cs, Requests/, Responses/, Errors/)
├── Core/ (Errors/, Database/AppDbContext.cs, Logging/)
└── Program.cs
tests/<Project>.Tests/
```

## Regras
- Endpoints mapeados por módulo (`MapUserEndpoints`); sem regra de negócio no endpoint.
- Services e repositories registrados na DI do ASP.NET.
- Requests validados na fronteira; responses são records próprios, nunca a entidade do EF.
- Erros de domínio herdam de `AppException` em `Core/Errors` com status e code; middleware global monta `{ id, code, message }` e esconde 5xx.
- `async` de ponta a ponta com `CancellationToken`.
- Escritas multi-tabela em transação do `DbContext`.

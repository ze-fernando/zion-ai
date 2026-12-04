---
name: zion-stack-rust
description: Padrões Zion para Rust — scripts, bots e backend Tauri com tokio, serde, thiserror e tracing. Usar com zion-coding-standards em qualquer tarefa Rust.
---

# Rust

Idioma da linguagem: funções, variáveis, módulos e arquivos em snake_case; tipos e traits em PascalCase.

## Stack padrão
tokio, serde, thiserror, tracing + tracing-subscriber, clippy, rustfmt, cargo-llvm-cov, cargo audit, cargo deny.

## Estrutura
```text
src/
├── modules/<domain>/ (mod.rs, handler.rs, service.rs, repository.rs, error.rs)
├── core/ (error.rs, config.rs, telemetry.rs, clientes)
└── main.rs
tests/ (integração)
```

## Regras
- Erros de domínio em enums com `thiserror`, cada variante com `code` estável; `anyhow` só em `main`/bootstrap.
- Sem `unwrap()`/`expect()` em caminho de produção; propague com `?`.
- Entrada desserializada com serde e validada na fronteira.
- Tarefas assíncronas com timeout e cancelamento; nada bloqueante dentro do runtime tokio.
- `unsafe` proibido sem pedido explícito no plano.
- Testes unitários em `#[cfg(test)]` no próprio arquivo; integração em `tests/`.

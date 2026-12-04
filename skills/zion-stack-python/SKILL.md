---
name: zion-stack-python
description: Padrões Zion para Python — bots e scripts com pydantic, loguru, pytest, ruff e mypy. Usar com zion-coding-standards em qualquer tarefa Python.
---

# Python

Segue PEP 8: funções, variáveis, módulos e arquivos em snake_case; classes em PascalCase.

## Stack padrão
pydantic, loguru, pytest + pytest-cov, ruff (lint e format), mypy strict. Framework HTTP e ORM: mantém o do projeto; em projeto novo, perguntar.

## Estrutura
```text
src/<package>/
├── modules/<domain>/ (handler.py, service.py, repository.py, schemas.py, errors.py)
├── core/ (errors/, logger.py, config.py com pydantic-settings, clientes externos)
└── main.py
tests/ (unit/, integration/)
```

## Regras
- Parâmetros e retornos com type hints; variáveis locais inferidas.
- Entrada validada com modelos pydantic na fronteira.
- Erros tipados herdam de `AppError` em `core/errors` com `code`; lançados até a fronteira que os traduz.
- Config validada no boot; falha imediata se faltar variável.
- loguru com saída JSON fora do ambiente local.
- Sem `except` genérico que engole erro.

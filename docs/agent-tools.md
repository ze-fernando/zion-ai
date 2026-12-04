# Ferramentas e memória dos agentes

O zion-ai instala skills, agentes e extensões no Pi (padrão) e, com `--claude`, no Claude Code. Codex permanece instalado, mas não recebe configuração do zion-ai.

## Subagentes no Pi

A extensão [`zion-subagents`](https://github.com/ze-fernando/zion-subagents) (MIT) registra a ferramenta `subagent`. Os papéis ficam em `~/.pi/agent/agents/zion-*.md`, com ferramentas restritas no frontmatter: Reviewer, SecOps, Perf, Designer e Scout não têm `edit` nem `write`. O Supervisor passa `model` e `thinking` aprovados no plano a cada chamada. `/zion-agents` lista os agentes disponíveis.

## rtk

O setup executa `rtk init -g --agent pi --auto-patch` (e `rtk init -g --auto-patch` com `--claude`). Use `rtk` nos comandos suportados para reduzir a saída enviada ao modelo. `rtk gain` mostra a economia acumulada.

## Impeccable

Instalado do repositório oficial [`pbakaus/impeccable`](https://github.com/pbakaus/impeccable) (Apache 2.0) num commit fixado, em `~/.local/share/zion/impeccable`, e linkado como skill. Na primeira execução, o launcher baixa o binário dele e confere o checksum publicado no próprio repositório.

## ai-memory

O ai-memory tem instalador próprio (`ai-memory setup --yes`); o setup do zion-ai não o executa nem remove suas skills (`ai-memory-*`). Confira a captura com `ai-memory doctor`.

## Ferramentas locais

`scripts/agent_tools.py` continua sendo um instalador separado de ferramentas de apoio.

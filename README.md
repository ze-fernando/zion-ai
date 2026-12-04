# zion-ai

Regras, skills e agentes de papel para agentes de código, com o Pi como runtime principal e o Claude Code como opcional.

## Papéis

| Papel | Função |
|---|---|
| Supervisor | Sessão principal: entende o pedido, planeja (12 seções), recomenda modelos, coordena e consolida |
| Scout | Investigação só de leitura para o Supervisor |
| Coder | Implementa o plano aprovado com TDD e cobertura de 100% |
| Reviewer | Revisão FACTORS (Flow, Architecture, Client, Types, Observability, Resilience, Security) |
| SecOps | Auditoria de segurança |
| Perf | Auditoria de performance |
| Designer | Especificação e auditoria de UI/UX |

Fluxo: Supervisor → aprovação do usuário → Coder → Reviewer (+ SecOps, Perf, Designer) → correções → Supervisor.

## Conteúdo

| Caminho | Conteúdo |
|---|---|
| `AGENTS.md` | Regras globais e fluxo |
| `skills/zion-*` | Skills (lista em `skills.txt` e `docs/skills.md`) |
| `agents/pi`, `agents/claude` | Definições dos subagentes de papel |
| `docs/` | Modelos, stack, commits, ferramentas |
| `setup.sh` | Instalação |
| `agents/mark`, `skills/mark`, `skills/mave` | Backup, não instalados |

## Instalação

```sh
sh setup.sh --list            # mostra o que será apagado, clonado e linkado
sh setup.sh --install         # instala no Pi
sh setup.sh --install --claude  # instala também no Claude Code
```

O `--install`:

1. apaga instalações antigas: ai-docs, AI Forge, OpenCode completo e skills de terceiros nos diretórios de skills dos agentes, preservando `ai-memory-*` e `herdr-board`;
2. clona, em commits fixados, o [Impeccable](https://github.com/pbakaus/impeccable) e a extensão [zion-subagents](https://github.com/ze-fernando/zion-subagents) em `~/.local/share/zion`;
3. linka skills, agentes, extensão e `AGENTS.md` em `~/.pi/agent` (e em `~/.claude` com `--claude`);
4. configura o [rtk](https://github.com/rtk-ai/rtk) para o Pi (e para o Claude Code com `--claude`).

Claude Code, Codex e Pi continuam instalados com suas configurações.

## Créditos

As skills `zion-*` foram escritas do zero, tendo como referência de ideias os projetos listados em `docs/skills.md`. O Impeccable é instalado do repositório original, sob a licença dele (Apache 2.0).

## Licença

Veja `LICENSE`.

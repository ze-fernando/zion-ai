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
sh setup.sh --list [alvos...]            # mostra o que será removido, movido para backup, clonado e linkado
sh setup.sh --install [alvos...] [--yes] # instala os alvos escolhidos
sh setup.sh --install                    # sem alvos, abre um menu (ex.: 1 2)
sh setup.sh --install --claude           # apelido de: full claude-full
```

| Alvo | Instala |
|---|---|
| `full` | Pi completo: skills, `AGENTS.md`, extensão zion-subagents, agentes, rtk e o pacote `pi-agy-acp` (precisa do `pi` no PATH; sem ele, avisa e segue) |
| `claude` | Skills em `~/.claude/skills` |
| `codex` | Skills em `~/.agents/skills` |
| `agy` | Skills em `~/.gemini/antigravity/skills` |
| `opencode` | Skills em `~/.config/opencode/skills` |
| `copilot` | Skills em `~/.copilot/skills` |
| `claude-full` | `claude` + agentes, `~/.claude/CLAUDE.md` e rtk |

O `--install`:

1. no `full`, apaga instalações antigas (ai-docs e AI Forge); em todos os alvos, nas pastas de skills escolhidas, remove links simbólicos de terceiros e move itens reais (pastas e arquivos, inclusive `zion-*` antigos) para `<nome>.backup-<data>`, sem apagar nada real; preserva `ai-memory-*`, `herdr-board`, itens iniciados por ponto e entradas `*.backup-*`. `~/.agents/skills` é compartilhada entre agentes, então o alvo `codex` mexe nela para todos que a usam;
2. clona, em commits fixados, o [Impeccable](https://github.com/pbakaus/impeccable) e, no `full`, a extensão [zion-subagents](https://github.com/ze-fernando/zion-subagents) em `~/.local/share/zion`;
3. linka as skills (e, conforme o alvo, agentes, extensão e `AGENTS.md`);
4. configura o [rtk](https://github.com/rtk-ai/rtk) no `full` e no `claude-full`, e instala `npm:pi-agy-acp@0.2.9` no `full`.

Nenhuma remoção ocorre fora de `$HOME` real, e se a limpeza listar um caminho recusado nada é apagado. As variáveis `ZION_IMPECCABLE_*` e `ZION_SUBAGENTS_*` só valem com `ZION_SETUP_TEST=1`. O OpenCode não é mais apagado. Claude Code, Codex e Pi continuam instalados com suas configurações. Testes: `sh tests/setup.test.sh`.

## Créditos

As skills `zion-*` foram escritas do zero, tendo como referência de ideias os projetos listados em `docs/skills.md`. O Impeccable é instalado do repositório original, sob a licença dele (Apache 2.0).

## Licença

Veja `LICENSE`.

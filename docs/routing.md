# Roteamento entre agentes

O fluxo do `AGENTS.md` roda na sessão que o usuário abriu (Pi por padrão; Claude Code com a instalação `--claude`). A sessão principal é o Supervisor.

- **Pi:** papéis executados pela ferramenta `subagent` da extensão `zion-subagents`, com modelo e thinking por chamada.
- **Claude Code:** papéis instalados como subagentes nativos em `~/.claude/agents/zion-*.md`; o modelo é herdado da sessão, salvo escolha explícita.

Sem delegação disponível, o Supervisor informa o bloqueio e não executa alterações no lugar dos papéis. Iniciar outro runtime exige autorização explícita para o destino.

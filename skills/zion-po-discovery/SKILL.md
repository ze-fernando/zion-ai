---
name: zion-po-discovery
description: Descoberta de produto em fases com aprovação do usuário entre elas — visão, trilha (completa para sistemas, leve para automações), arquitetura sobre os padrões Zion, regras de negócio rastreáveis, épicos, histórias e tarefas para os agentes. Usado pelo Supervisor em projetos novos ou grandes, depois de zion-storytelling.
---

# Descoberta de produto

Cada fase termina com um resumo e **aprovação do usuário** antes da próxima.

## Trilha
- **Completa** (sistema com usuários, dados e evolução): fases 1 a 6.
- **Leve** (automação, scraping, entrada de dados, script): fases 1, 3 e 6.

## Fases
1. **Visão:** problema, público, resultado verificável, fora de escopo, métricas de sucesso.
2. **Funcionalidades:** lista priorizada (essencial, importante, depois) com o porquê de cada uma.
3. **Arquitetura:** stacks e bibliotecas segundo `zion-coding-standards`; módulos de domínio; integrações; dados e retenção; segurança e permissões; diagrama com `zion-design-diagrams` quando ajudar. Separe o que é decisão do que é premissa.
4. **Regras de negócio:** RN-xx numeradas, cada uma ligada às funcionalidades e testável.
5. **Backlog:** épicos → histórias ("como <ator>, quero <ação>, para <benefício>") com critérios de aceite em formato dado/quando/então, rastreando as RNs.
6. **Tarefas para agentes:** cartões pequenos e independentes, cada um com objetivo, arquivos ou módulo, critérios de aceite, testes previstos e dependências. Prontos para virar planos de 12 seções.

## Regras
- Não escreva código nesta skill.
- Documente em arquivos do projeto só se o usuário pedir; caso contrário, entregue no chat.
- Toda suposição fica marcada como premissa até o usuário confirmar.

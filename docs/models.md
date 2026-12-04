> Faixa de modelo por papel e risco. As regras falam em **forte**, **médio** e **leve**; os nomes ficam na tabela e são a única parte que muda com o tempo.

## Como decidir

Uma pergunta resolve: **o erro aparece sozinho?**

- Se o compilador, o lint, o teste ou o screenshot acusam o erro → **leve**
- Se o código passa e o erro só aparece depois, em produção ou no usuário → **forte**

Julgamento sem gabarito (produto, arquitetura, UX, contrato, causa de bug) → **forte**. Padrão repetível com especificação clara → **leve**.

## Nomes

| Nível | GPT | Claude | Gemini |
| ----- | --- | ------ | ------ |
| **topo** | Astra | Fable | Carbon |
| **forte** | Sol | Opus | Neon |
| **médio** | Luna | Sonnet | Hydrogen (effort medium) |
| **leve** | Terra | Haiku | Hydrogen (effort low) |

**O nível topo nunca é usado**, a menos que o usuário peça explicitamente. Ele não entra em recomendações nem em escaladas.

## Faixa padrão por papel

| Papel | Faixa | Sobe quando |
| ----- | ----- | ----------- |
| Supervisor | forte (Opus ou Sonnet high; Sol, Neon) | — |
| Coder | leve ou médio | Segurança, dinheiro, migração ou concorrência → médio ou forte |
| Reviewer | médio | Diff com segurança, dinheiro ou migração → forte |
| SecOps | forte | Nunca desce |
| Perf | médio | Problema sem causa óbvia ou concorrência → forte |
| Designer | médio, com visão | Tela nova ou decisão de UX → forte |
| Scout | leve | Investigação que exige interpretação → médio |

O Supervisor recomenda no plano um modelo e uma alternativa por papel; o usuário aprova ou ajusta.

## Escalada

- Duas tentativas no mesmo erro: suba uma faixa, até forte.
- Depois de forte, escale ao usuário em vez de subir para o topo.
- Tarefa leve que revelou decisão de produto, segurança ou dinheiro: suba antes de continuar.
- Nunca desça em segurança, dinheiro, autenticação e migração de dados.

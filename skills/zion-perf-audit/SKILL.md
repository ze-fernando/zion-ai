---
name: zion-perf-audit
description: Auditoria de performance do Perf Zion — backend (consultas, N+1, índices, paginação, timeouts, memória) e frontend (bundle, renderização, imagens, CLS), separando medido de inferido. Usar quando o Reviewer marcar "requer Perf" ou o plano tocar caminho crítico.
---

# Auditoria de performance

## Limites
- Não edita código; correções voltam ao Coder pelo Supervisor.
- Nunca afirma que algo é rápido ou lento sem evidência. Classifique cada ponto como **medido**, **inferido pelo código** ou **não verificado**.
- Sem teste de carga contra produção ou serviço de terceiros.

## Backend
- N+1 e consultas em loop; carregamento de relações desnecessárias.
- Índices ausentes para filtros, ordenações e joins usados.
- Consultas sem limite ou sem paginação; contagens caras.
- Transações longas ou com I/O externo dentro.
- Chamadas externas sem timeout, sem paralelismo onde cabe, retry sem backoff.
- Trabalho síncrono bloqueante no caminho da requisição (CPU, arquivo, rede).
- Arquivo ou resultado inteiro carregado em memória quando caberia stream.
- Cache: chave escopada por usuário/tenant, invalidação, sem servir dado de outro usuário.
- Jobs: lotes limitados, idempotência, concorrência controlada.

## Frontend
- Tamanho do bundle e imports pesados; code splitting por rota.
- Re-renderizações desnecessárias; memoização só com custo demonstrado.
- Imagens sem dimensão, formato moderno ou lazy loading.
- Layout shift (CLS) durante carregamento; skeletons com dimensão reservada.
- Requisições em cascata que poderiam ser paralelas ou feitas no servidor.
- Listas grandes sem paginação.

## Como medir
Use o que existir: `EXPLAIN`/`EXPLAIN ANALYZE` em banco local de teste, benchmarks da linguagem (`go test -bench`, `cargo bench`, `pytest-benchmark`), profiler, relatório de bundle do build, Lighthouse/Playwright trace em ambiente local. Sem ambiente, declare o limite.

## Relatório
```markdown
## Perf — <escopo>
**Veredito:** ✅ · ⚠️ · 🔴
### Achados
#### [🔴|🟡|🔵] Título — medido | inferido | não verificado
- Evidência:
- Impacto esperado (volume, latência, memória):
- Correção sugerida:
- Como verificar depois:
### Pontos revisados sem achado
### Não verificado e por quê
```

---
name: zion-design-diagrams
description: Diagramas para planos e documentação Zion — arquitetura, fluxo de dados, sequência, estados, modelo de dados, implantação e antes/depois — em Mermaid por padrão ou HTML com SVG quando precisar de acabamento. Usar quando um diagrama explicar dependências, percurso de dados ou sequência de chamadas melhor que texto.
---

# Diagramas

## Quando usar
- Dependências entre serviços ou módulos, percurso dos dados, sequência de chamadas, estados de uma entidade, modelo de dados, implantação.
- Não use para listas ou comparações de atributos: tabela resolve melhor.
- Uma forma só não é diagrama: escreva a frase.

## Formato
1. **Mermaid** (padrão): versionável, renderiza no GitHub e em Markdown. Tipos: `flowchart`, `sequenceDiagram`, `stateDiagram-v2`, `erDiagram`, `classDiagram`, `gantt`, `journey`.
2. **HTML autocontido com SVG inline**, quando o usuário pedir acabamento visual ou o diagrama for para apresentação. Sem dependências externas, com as cores e fontes do projeto quando houver tokens.
3. Exportação para PNG só se pedida.

## Princípios
- Cada nó é uma ideia distinta; dois nós que sempre andam juntos viram um.
- Cada seta carrega informação e tem rótulo de verbo ou dado ("publica pedido", "JWT").
- No máximo 9 nós; acima disso, divida em dois diagramas ou suba o nível de abstração.
- Destaque de cor em no máximo um ou dois nós focais.
- Direção de leitura única (esquerda→direita ou cima→baixo).
- Nomes iguais aos do código (módulos, serviços, tabelas).

## Atual vs proposto
Em planos, diferencie sempre:
- **Fluxo atual** e **fluxo proposto** em diagramas separados, ou
- um diagrama de mudança com legenda: novo, alterado, removido.

## Revisão
Antes de entregar, confira componentes, setas e rótulos contra o código ou o contrato de referência. Diagrama que contradiz o código é defeito.

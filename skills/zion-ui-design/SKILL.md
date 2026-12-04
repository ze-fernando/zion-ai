---
name: zion-ui-design
description: Regras de interface Zion e papel do Designer — padrões de formulário em modal e em etapas, drawer de detalhes, tabelas, feedback, base visual, bibliotecas por stack, especificação antes do Coder e auditoria visual depois. Usar em toda tarefa com tela, junto do Impeccable.
---

# Interface Zion

Precedência: regras do usuário nesta skill > Impeccable > demais referências. O Impeccable é usado como ferramenta (comandos `shape`, `critique`, `audit`, `polish`, `clarify`, `layout`, `harden`), mas as regras abaixo prevalecem em conflito.

## Papel do Designer
- **Antes do Coder (obrigatório em toda tarefa com tela, inclusive ajuste pequeno):** entrega uma especificação curta que entra no plano: padrão de cada tela, estados, textos de botões, títulos e mensagens, comportamento no mobile. Não escreve código.
- **Depois do Coder:** audita as telas afetadas em desktop, tablet e mobile. Mesmo formato do Reviewer (🔴🟡🔵, motivo, impacto, veredito). Não edita código.
- **Sem renderizar:** separa verificado visualmente, inferido pelo código e não verificado. Nunca aprova como visualmente ok o que não viu. Em React Native, use emulador de preferência; sem emulador, declare que foi só auditoria de código.

## Criar e editar
- Sempre em **modal**.
- Formulário que não cabe sem scroll vira **modal em etapas** com coluna lateral:
```text
┌─ Criar cliente ───────────────────────────────── ✕ ┐
│ ● Dados principais   │  Nome *     [____________]  │
│ ○ Endereço           │  CPF/CNPJ * [____________]  │
│ ○ Contato            │  E-mail *   [____________]  │
│                      │        [Voltar] [Próximo]   │
└────────────────────────────────────────────────────┘
```
  - Cada etapa cabe sem scroll e é validada antes de avançar.
  - "Voltar" preserva os dados; etapas concluídas são clicáveis; as próximas só liberam com a atual válida.
  - Última etapa troca "Próximo" pela ação ("Criar cliente").
  - Mobile e RN: tela cheia ou bottom sheet, com "Etapa 2 de 3 · Endereço" no topo.
- Fechar com alterações não salvas pede confirmação: "Descartar alterações no cliente?" → [Continuar editando] [Descartar alterações].
- Implementação: `<dialog>` ou portal, foco preso, Esc fecha, foco volta ao elemento de origem, estados de carregando/desabilitado/erro, labels visíveis (nunca só placeholder), erro junto ao campo.

## Textos
- Botões dizem ação + objeto: "Salvar cliente", "Criar pedido", "Excluir usuário". Nunca "OK", "Sim", "Confirmar", "Enviar".
- Título do modal no mesmo padrão: "Editar cliente".
- Mensagem de erro diz o problema e como resolver. Sem código interno como mensagem principal.

## Excluir
- Sempre confirmação explícita, sem desfazer.
- Mensagem nomeia objeto e consequência: "Excluir o cliente Acme? Os pedidos dele também serão removidos." Botão: "Excluir cliente".

## Detalhes
- **Drawer** lateral por padrão (lista continua visível, fecha com ✕ ou Esc).
- **Master-detail** só quando o plano justificar percorrer itens em sequência.
- Mobile: página própria nos dois casos.

## Listas e tabelas
- Carregando: skeleton com o formato da tabela, nunca spinner no meio.
- Vazio: explica e oferece a ação ("Nenhum cliente cadastrado · Criar cliente"). Sem resultado de filtro: mensagem própria com "Limpar filtros".
- Erro: problema + "Tentar novamente".
- Filtros e busca acima da tabela, refletidos na URL, com "Limpar filtros" quando houver filtro ativo.
- Paginação clássica com total ("1–20 de 143").
- Ordenação pelo cabeçalho com indicador de direção.
- Ação principal visível na linha; demais no menu "⋯"; destrutivas separadas no fim.
- Densidade compacta, números à direita com algarismos tabulares; no desktop, tabela (não cards).
- Mobile: lista de cards.
- Ações em massa só quando o plano pedir.

## Feedback
- Botão em ação: desabilitado, indicador e gerúndio ("Salvando cliente…"); evita clique duplo; modal só fecha no sucesso.
- Sucesso: toast curto ("Cliente criado"), lista atualiza e destaca o item.
- Validação: erro no campo, foco no primeiro inválido; em etapas, a etapa com erro fica marcada.
- Erro de servidor: dentro do modal, no topo, input preservado, botão liberado; se houver `id` de correlação, "Código: abc123" discreto.
- Erro fora de formulário: toast persistente com "Tentar novamente".
- Toasts: sucesso some em ~4 s, erro fica até fechar, no máximo três, `aria-live`. Posição: canto superior direito no desktop e tablet, centro superior no mobile.

## Base visual (telas de produto)
- Uma família sans; escala fixa em rem com razão 1.125–1.2; texto corrido com 65–75 caracteres; algarismos tabulares em dados.
- Paleta contida, com cor de destaque só em ação principal, seleção e estado. Vocabulário semântico: hover, focus, active, disabled, selected, loading, error, warning, success, info.
- Contraste mínimo 4.5:1 (3:1 em texto grande).
- Só tokens semânticos nos componentes; nada de cor ou espaçamento solto.
- Ícones de uma única biblioteca por projeto, traço consistente, nunca emoji; botão só de ícone com label acessível.
- Movimento de 150–250 ms apenas para estado, respeitando `prefers-reduced-motion`.
- Tema único, definido no plano pelo contexto de uso.
- Proibido: rótulo pequeno acima do título (eyebrow), texto com gradiente, borda colorida em um lado só do card, cards aninhados, vidro/blur decorativo, sombra dura deslocada, fonte mono como enfeite.
- Seleção de texto, anel de foco e scrollbar seguem a paleta.

## Bibliotecas por stack (projetos novos)
| Stack | Base |
|---|---|
| React / Next | Tailwind + React Aria Components |
| Nuxt | Tailwind + Reka UI |
| SvelteKit | Tailwind + Bits UI |
| React Native (Expo) | NativeWind + controles nativos |

Modal, drawer, menu, select, combobox, tooltip e date picker sobre as primitivas headless; toast próprio com `aria-live`. Sem shadcn/ui. Projeto existente mantém a solução atual.

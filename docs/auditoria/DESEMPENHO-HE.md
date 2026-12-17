# Desempenho do editor HE · primeira verificação

A direção aprovada mantém o layout atual. A primeira otimização está na cópia de trabalho local **x98/performance-he**, commit **0ecf928**, baseada no P0 **ae449f2**. O código da matriz evita criar pares intermediários para indexar os ajustes magnéticos e usa uma consulta indexada para seleções de 16 ou mais teclas. A lista usada pelo OEM mantém seu objeto e sua ordem. A mudança de produção está na função de atualização visual. Os estilos, a composição das telas e a ponte do dispositivo seguem a base P0.

## Medição

Node 24.22.1 no mesmo PC, renderizador extraído do script do instalador e matriz sintética de 102 teclas. Foram alternados base e candidato em 31 lotes de 3.000 atualizações por cenário, com aquecimento. O valor de cada lote é o tempo médio de uma execução da função. O p95 é calculado entre os lotes.

| Cenário | Mediana P0 → ensaio | p95 P0 → ensaio |
|---|---:|---:|
| Sem alterações | 13,10 → 11,80 µs | 15,04 → 13,22 µs |
| Ajuste em quatro teclas | 15,25 → 14,26 µs | 19,84 → 17,28 µs |
| Todas selecionadas | 43,43 → 35,16 µs | 47,43 → 38,92 µs |

O ganho observado no último cenário foi de aproximadamente 18% no p95 do custo da atualização. A medição usa elementos simulados e deixa em aberto a latência de interação na janela Electron, a composição visual, o uso total de CPU e a leitura USB.

## Verificações

- As 12 suítes JavaScript passaram. O caso específico de seleção em lote verificou a ordem das 102 posições, a exclusão do modo avançado, a seleção já existente, o último foco de seleção e a estabilidade em atualizações sucessivas.
- A comparação também preservou valores exibidos, indicadores, resumo da seleção, ordem, troca de tela e leitura de uma tabela modificada no lugar.
- A transação com arquivos sintéticos passou. A reprodução do patch em cópia descartável conferiu 14 arquivos, passou na reinstalação e restaurou os 12 originais. Nenhum app OEM ou auxiliar foi iniciado no ensaio.
- A próxima medida útil é repetir o fluxo visual numa janela protegida com o layout atual e uma fixture sintética, usando seleção de uma tecla, WASD e todas as teclas.

[Roadmap vigente](ROADMAP.md#p1--desempenho-e-confiabilidade-com-o-layout-atual) · [Medidas anteriores do P0](../p0/ESTADO-DA-HOMOLOGACAO.md)

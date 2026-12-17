# Corsair K70 MAX e X98 HE · proposta de paridade

**Decisão.** O K70 MAX é a referência principal do editor nesta rodada. O padrão útil é escolher um preset, selecionar teclas no mapa, ajustar o curso e revisar o Rapid Trigger. O destino da aplicação continua explícito. A tela usa grafite, turquesa e um desenho próprio do X98 HE. A última versão do mockup é uma simulação visual com dados fictícios.

## O que as cinco capturas mostram

1. O modelo e as ferramentas ficam à esquerda. O teclado ocupa a maior área de seleção. O perfil da aplicação aparece acima.
2. O editor de atuação tem uma lista de presets e um caminho para criar outro. O usuário escolhe teclas na matriz e identifica o grupo visualmente.
3. O ajuste de atuação tem ponto primário, ponto de retorno opcional e uma escala de profundidade. A ilustração explica a configuração.
4. Ligar Rapid Trigger revela os campos de sensibilidade. A configuração comum usa um valor. A configuração separada expõe pressão e soltura.
5. As capturas registram uma apresentação com entradas distintas para atribuições e iluminação de hardware. O iCUE 5.14 documenta a introdução de **Device Memory Mode**, que reúne configurações persistentes em um contexto explícito nos modelos compatíveis. A proposta para o X98 HE mantém um editor para cada tipo de ajuste e dá à memória uma área própria.

[Guia oficial de Rapid Trigger no K70 MAX](https://www.corsair.com/us/en/explorer/gamer/keyboards/rapid-trigger-for-the-corsair-k70-max-now-has-software-controls/) · [Notas do iCUE 5](https://help.corsair.com/hc/en-us/articles/17101051641357-iCUE-5-Patch-Notes) · [Modo de memória](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode)

**Referências independentes.** Tom’s Hardware descreve o ajuste por tecla e os pontos de atuação e retorno na versão do iCUE analisada. O teste da RTINGS também identifica o segundo ponto de atuação. A Corsair detalha o fluxo mais novo com ícones de slots, indicação de alteração pendente e gravação explícita. Nenhum desses resultados comprova suporte equivalente no X98 HE. [Avaliação da Tom’s Hardware](https://www.tomshardware.com/reviews/corsair-k70-max-rgb) · [Avaliação da RTINGS](https://www.rtings.com/keyboard/reviews/corsair/k70-max) · [Guia do modo de memória no iCUE 5.14](https://www.corsair.com/uk/bp/explorer/gamer/accessories/how-to-set-up-device-memory-mode-lighting-and-key-assignments-icue-v513-newer/)

## Paridade funcional e limites físicos

| Recurso da referência | O que o K70 MAX documenta | Correspondência e decisão no X98 HE |
|---|---|---|
| Presets de atuação | Adicionar preset, editar parâmetros e aplicar às teclas escolhidas. | **Viável no app.** Presets são dados de software que editam um rascunho. O mockup permite escolher, aplicar à seleção e criar um preset dos valores comuns. Persistência e importação de presets exigem desenho dos dados no P1. |
| Acionamento primário | Faixa MGX de 0,4–3,6 mm e passo de 0,1 mm no iCUE, com ajustes a bordo por atalhos documentados. | **Comprovado para leitura e ensaio de escrita.** O V502 retornou ajustes por tecla e gravou atuação de 2,1 mm em teste. A UI real deve receber faixa e precisão do X98 HE. As faixas demonstradas no mockup são ilustrativas. |
| Ponto de retorno | A captura mostra o ponto de reset no ajuste de curso. O comportamento deve ser distinguido da soltura dinâmica do Rapid Trigger. | **Leitura comprovada.** A soltura fixa aparece junto ao curso. Antes de migrar a escrita, verificar retorno do valor e comportamento separado do Rapid Trigger. |
| Rapid Trigger comum ou separado | O guia do K70 MAX documenta ponto primário e sensibilidades em campos diferentes, com modo comum e pressão/soltura separadas. O guia de interface mostra 0,1–1,0 mm em passos de 0,1 mm, específicos daquele fluxo Corsair. | **Leitura comprovada** das sensibilidades separadas. O campo comum do mockup edita os dois valores em conjunto. Preservar dados mistos ao alternar a visualização. Escrituras e comportamento por direção devem passar por nova homologação antes da integração. |
| Acionamento secundário | O manual do K70 MAX permite associar uma ação a uma segunda profundidade. | **Parcial via DKS.** O driver X98 HE representa DKS e dados de curso, mas não há demonstração de um modo equivalente ao Dual Actuation. Preservar DKS pelo caminho OEM e exigir prova de eventos, limiares, persistência e reversão para um editor novo. |
| Mapeamento, macro e Fn | Guias iCUE descrevem remapeamento e macros. O manual do K70 MAX diferencia gravação no perfil de software e na memória, com opções a bordo e combinações Fn próprias. | **Preservar.** Mapeamento de quatro subcamadas por slot foi lido e alteração base foi ensaiada. O editor OEM mantém camadas, macros, temporização, repetição e preset Fn+1–4. Conteúdo de macros escrito/restaurado e todos os sistemas Fn têm cobertura parcial. |
| RGB e memória | No K70 MAX, o fabricante documenta efeitos a bordo, até 20 camadas de iluminação e memória de 8 MB. O total de perfis depende do tamanho e complexidade. O iCUE tem efeitos, zonas e gerenciamento de memória em níveis separados. | **Preservar com escopo explícito.** X98 HE tem efeito, brilho, velocidade, direção, pintura, zonas, paleta, desfazer/refazer e trabalhos salvos pelo OEM, com cobertura definida por fluxo. O banco de desenhos pode ser compartilhado. Quatro slots comprovados. RGB físico independente em todos os slots com o app fechado segue parcial. |
| Taxa, desempenho e calibração | O K70 MAX anuncia até 8.000 Hz e AXON e documenta calibração MGX e atalhos próprios. Guias da Corsair tratam firmware como manutenção. | **Contratos distintos.** A unidade X98 HE retornou eco na consulta de taxa. Manter “Não confirmada” separada do intervalo do hub. Preservar zona morta, RT contínuo, RT Stab, calibração, tipo de switch e opções OEM conforme modelo/firmware. |
| Modo de torneio, PlayStation, atalhos dedicados e integração de ecossistema | O manual mostra chave física Tournament, modos/atalhos, teclas de mídia e de bloqueio, e integração iCUE. | **Sem equivalência demonstrada.** Deixar fora da promessa de paridade. Ajudar com os atalhos comprovados do próprio X98 HE. Murals e dashboards de outros periféricos não são necessários para configurar este teclado. |

[Manual oficial K70 MAX](https://www.corsair.com/us/en/explorer/gamer/keyboards/k70-max/) · [Calibração do K70 MAX](https://help.corsair.com/hc/en-us/articles/19084031357069-K70-MAX-How-to-Recalibrate-the-keys-on-the-K70-MAX) · [Atribuições e macros no iCUE](https://help.corsair.com/hc/en-us/articles/9399197817101-How-to-Assign-key-remaps-and-macros-to-your-keyboards) · [Configuração e RGB no iCUE](https://help.corsair.com/hc/en-us/articles/360058862252-How-to-Set-up-Corsair-gaming-keyboards-in-iCUE-4-and-newer) · [Importação por componentes](https://help.corsair.com/hc/en-us/articles/9399098258189-iCUE-How-to-Import-and-export-iCUE-profiles) · [Matriz do X98 HE](https://github.com/vieir4k/x98-he-profiles/blob/x98/auditoria-redesign/docs/auditoria/MATRIZ-COMPATIBILIDADE-HARDWARE.md)

## Destino das funções atuais do X98 HE

| Área no redesign | Preservar ao implementar | Verificação de paridade |
|---|---|---|
| Dispositivo, contexto e preferências | Identidade, firmware, conexão, idioma, conta, bandeja/inicialização com Windows e versão. Acesso ao assistente OEM e crédito em Sobre/Ajuda. | Abrir com e sem USB e restaurar o contexto. Comparar entradas e atalhos com o inventário. |
| Acionamento, teste e desempenho | Seleção simples/em grupo, atuação, soltura, Rapid Trigger, zona morta inferior/superior conforme firmware, RT contínuo, RT Stab, tipo de switch, teste rápido, simulação, calibração e ajustes OEM de debounce/repouso quando disponíveis. | Revisar origem de cada valor, leitura e escrita separadamente. Separar eventos da página e curso do sensor. |
| Mapeamento e Macros | Remapeamento das camadas, Fn/sistemas, preset opcional Fn+1–4, gravação, sequência, temporização, repetição e associação de macros. DKS, Mod Tap, Toggle, MDS, Snap Tap e WASD ficam acessíveis no fluxo OEM conhecido até a migração homologada. | Confirmar seleção, precedência, escopo e retorno por código e por modo. Manter dados legados. |
| Iluminação | Efeitos, parâmetros, pintura por tecla, paleta, zonas, atalhos por jogo, desfazer/refazer, Meus trabalhos, banco de desenhos e RGB por slot quando verificado. | Distinguir prévia, efeito do slot, trabalho local e banco compartilhado. Verificar preservação das cores e dos outros slots. |
| Memória e dados | Quatro slots, ativação, alias, captura, comparação, cópia/importação/exportação JSON, catálogo, arquivo, histórico, kit transacional e restauração assistida. Restaurar um slot e reset geral ficam em áreas e revisões distintas. | Testar legado e recuperação, manter os outros slots e não tratar o RGB aproximado como padrão de fábrica confirmado. |
| Comunidade | Filtro/paginação por modelo, recentes/populares, favoritos, publicações, download, remoção, prévia e aplicação direta ao slot ativo. | Testar todas as origens, dados ausentes, sessão expirada, limitação de payload, erro e resultado parcial. |
| Manutenção, instalador e comprovantes | Diagnóstico por fase, taxa/intervalo, checkpoint de atualização, recuperação, bloqueio da reaplicação, instalação, reversão, entradas OEM de atualização e reset geral. | Reconciliar a expectativa por leitura, confirmar cobertura de cada editor migrado e manter o contrato P0. |

A lista acima é uma proposta de cobertura, não um resultado de homologação do novo UI. O inventário anterior tem as referências de código e testes para cada função. O mockup exercita os fluxos prioritários, enquanto Macros e Desempenho mostram a localização prevista dos recursos de migração.

[Inventário funcional](https://github.com/vieir4k/x98-he-profiles/blob/x98/auditoria-redesign/docs/auditoria/INVENTARIO-FUNCIONAL.md) · [Cobertura de gravação OEM](https://github.com/vieir4k/x98-he-profiles/blob/x98/p0-reliability/docs/p0/COBERTURA-DE-GRAVACAO.md)

## Sequência depois da aprovação

1. Aprovar visualmente **presets → seleção → curso/Rapid Trigger → revisão**, com ações de memória e PC distintas.
2. Provar a paridade de navegação e formatos com fixtures legadas. Separar a migração de cada editor da entrada OEM que hoje o atende.
3. Integrar primeiro revisão, destino e comprovante no escopo simulado. Testar falha parcial, reconexão e proteção após reinício.
4. Homologar em bancada apenas mediante autorização específica. Priorizar atuação, soltura, RT comum/separado, RGB e mapeamento. Repetir por modo avançado conforme a matriz, com backup prévio e reversão.

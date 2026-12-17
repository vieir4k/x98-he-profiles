# Cobertura das gravações · OEM 3.1.12

A auditoria leu o bundle OEM e a implementação do transporte na candidata para o X98 HE. O comprovante persistido protege o fluxo **Perfis**, que compara o retorno com os valores esperados. O desktop de homologação usa um intermediário somente leitura e mantém as interfaces do teclado bloqueadas pelo Sandboxie.

| Operação | Caminho observado | Verificação nesta rodada |
|---|---|---|
| Mapeamento e atribuição de macros | Alteração direta pelo loop do fabricante com os setters de matriz e macro. Os grupos podem ser enviados em mais de uma operação. | Os relatórios representativos foram recusados pelo intermediário. A gravação de um perfil com conteúdo de macro permanece sem teste físico. |
| Atuação, Rapid Trigger e modos magnéticos | Os editores chamam os setters individuais ou múltiplos de HE. A calibração usa comandos próprios. | Alteração de HE e calibração foram bloqueadas no transporte de teste. A gravação de HE pelo fluxo Perfis tem ensaio anterior. |
| RGB e pintura | O editor chama os setters de efeitos e de pintura. A sincronização automática de RGB por slot pode reaplicar iluminação salva durante uma sessão normal. | O intermediário recusou comandos de efeito e pintura. A janela protegida registrou recusas de iluminação durante a sessão. |
| Fn, slot e restauração geral | A edição Fn e a troca de slot usam setters próprios. O reset geral usa o fluxo OEM. O reset de um slot pelo painel Perfis usa o comprovante desse fluxo. | O intermediário recusou os comandos de Fn, troca de slot e reset geral. |
| Taxa, debounce, suspensão e opções | O loop de configurações gerais aciona os setters. O X98 HE em USB requer seleção explícita para a taxa, com leitura de retorno. | Solicitações de gravação representativas foram recusadas. A taxa do firmware V502 segue sem confirmação diante do eco. |

O teste de regressão exercita 13 comandos representativos em relatórios de 8 e 64 bytes. Cada solicitação foi recusada sem criar uma resposta pendente. A descoberta e a leitura usam a captura local do ensaio. As recusas e a revisão estática delimitam a cobertura do comprovante. [Teste de isolamento](../../tests/read-only-desktop.cjs) · [Procedimento de homologação](../../tools/read-only/README.md).

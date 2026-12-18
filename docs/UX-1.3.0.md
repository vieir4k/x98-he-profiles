# Revisão de usabilidade do X98 HE

## Ordem dos fluxos

| Tarefa | Onde começar | Resultado |
| --- | --- | --- |
| Ajustar o acionamento, remapear ou criar uma ação avançada | **Teclado** | Configuração da tecla ou do conjunto selecionado |
| Editar atalhos mantidos pelo teclado nos modos Windows ou Mac | **Camada Fn** | Atalhos compartilhados entre os slots |
| Escolher uma animação do teclado | **Iluminação → Efeitos** | Prévia e aplicação explícita do efeito |
| Definir cores diferentes por tecla | **Iluminação → Editar RGB** | Pincel, preenchimento por zona e gravação explícita na camada escolhida |
| Guardar, importar ou recuperar a configuração | **Perfis** | Cópia identificada pelo slot, com histórico e revisão antes de aplicar |
| Testar as teclas ou calibrar o curso | **Teste rápido** | Telemetria de curso ou calibração iniciada explicitamente |
| Gerir a sessão ou a senha | **Conta** | Entrada, criação de conta, recuperação de senha e encerramento de sessão |

## Decisões e limites

- O editor reúne jogos, grupos e zonas salvas em **Zonas e preenchimentos**. Os degradês seguem a posição das teclas. O contorno e a barra de cor indicam juntos a seleção. A ação de preencher altera a prévia e a gravação continua na mesma área de iluminação.
- A memória do X98 HE oferece cores fixas por tecla nas camadas personalizadas e animações na seção de efeitos. Falta evidência de que este firmware salve animações independentes por zona. O editor oferece cor única, degradê em dois eixos e alternância de cores como preenchimentos estáticos. A organização por zona é uma referência de fluxo do iCUE, respeitando as opções da memória de cada teclado. [Guia de teclados no iCUE](https://help.corsair.com/hc/en-us/articles/360058862252-How-to-Set-up-Corsair-gaming-keyboards-in-iCUE-4-and-newer)
- As cópias locais e os arquivos exportados podem guardar os atalhos Fn junto ao perfil, quando o driver tem os dados da camada. O firmware endereça Fn por sistema e camada. A troca de slot usa o Fn compartilhado do teclado. A revisão de restauração explica esse limite. Publicações da Comunidade continuam levando o mapeamento por slot.
- **Ler camada** informa que a leitura substitui a prévia. **Gravar na camada** informa que envia as cores fixas ao teclado. As ações de conta ficam num grupo que quebra linha em janelas estreitas.
- O formulário de conta usa os serviços existentes, conserva a recuperação de senha e usa campos com rótulos persistentes, foco visível e retorno de erro. O diálogo tem tema do app, navegação por teclado e fechamento por Esc.
- A sincronização de pintura usa um índice das teclas do quadro em vez de procurar cada tecla na lista inteira. A melhora cobre essa operação. O impacto no desempenho do app completo ainda precisa de uma medição na sessão desktop.
- O progresso da calibração usa as 102 teclas da disposição física. O pacote do firmware inclui posições reservadas que ficavam visíveis na contagem. As teclas que atingiram o curso necessário recebem um contorno verde na tela e continuam destacadas no resumo da sessão.

## Revisão dos controles

Foram conferidos rótulos, ordem das ações, separação de controles, estados selecionados e desabilitados, foco, abertura e fechamento dos diálogos, quebra de linha e restrição da prévia em janela estreita. O teste de conta usa respostas simuladas. [Diretrizes de interface da Vercel](https://github.com/vercel-labs/web-interface-guidelines/blob/main/command.md)

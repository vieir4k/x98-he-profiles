# Perfis e recuperação no X98 HE

**Prévia 1.1.6 · 16 de dezembro de 2026**

O objetivo foi reduzir os passos para salvar o perfil em uso, trocar de slot e recuperar uma publicação após reinstalar o Windows. O comparativo usa guias oficiais dos fabricantes. As verificações no aplicativo e os testes automatizados foram feitos no projeto X98 HE Profiles.

## Decisões de interface

| Referência | Como o produto organiza os perfis | Aplicação no X98 HE |
| --- | --- | --- |
| [Keychron Launcher](https://www.keychron.com/blogs/news/how-to-manage-your-he-profile-on-launcher) | Perfis HE numerados permitem trocar de configuração sem recriar os ajustes. | Mostrar as quatro posições na ordem física. O perfil em uso mantém seu número e tem a indicação **Ativo**. |
| [Corsair iCUE](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode) | No modo de memória interna, o usuário salva no slot que está editando. | Manter **Salvar no teclado** junto ao perfil ativo. Antes de sobrescrever, mostrar o nome e o slot. |
| [Wootility](https://wooting.io/post/wooting-valorant-guide-in-game-benefits-settings-and-pro-profiles) | Uma configuração compartilhada pode ser importada pelo código dentro da área de perfis. | Usar a própria publicação como origem. O usuário escolhe **Usar no slot ativo** sem localizar arquivos ou selecionar o mesmo destino duas vezes. |
| [Corsair iCUE e importação de perfis](https://help.corsair.com/hc/en-us/articles/9399098258189-iCUE-How-to-Import-and-export-iCUE-profiles) | O iCUE distingue a iluminação das atribuições de teclas ao importar. | Mostrar o impacto no RGB na confirmação. Uma publicação sem RGB preserva a iluminação. O X98 HE aplica o conteúdo compatível em conjunto. |

## Como recuperar uma publicação

1. Reinstale o Attack Shark Driver v4 3.1.12 com a modificação 1.1.6. Conecte o X98 HE por USB e entre na mesma conta.
2. Em **Perfis**, confira o slot ativo. Para usar outro, selecione **Ativar** na linha dele.
3. Abra **Minhas publicações** e escolha **Usar no slot ativo** na linha do perfil desejado.
4. Confira o perfil, o slot e os avisos. **Ver alterações** abre a comparação. Escolha **Aplicar no teclado** para gravar e guardar uma cópia no PC.

A versão anterior lida do teclado fica em **Ferramentas → Histórico de recuperação**. Se o teclado ou o slot mudar durante a confirmação, o app interrompe a operação. Para guardar um perfil para depois, use **Baixar** na lista pública e abra **Ferramentas → Downloads no PC**.

**Antes de formatar**, confirme se a versão desejada aparece em **Minhas publicações**. Salvar no teclado não publica o perfil. As publicações podem ser vistas por outras pessoas e dependem do serviço da Comunidade. Para ter uma alternativa privada, exporte os quatro slots em **Ferramentas** e guarde o arquivo fora do PC. A cópia de RGB cobre o efeito e a pintura da camada ativa quando disponíveis. Outras camadas de iluminação, animações e Fn ficam fora desse backup.

## Verificação

- No driver instalado, os quatro slots permaneceram visíveis. A lista de publicações mostrou os nomes completos e os horários locais. A ação de importar chegou à confirmação, que foi cancelada para preservar o teclado.
- O teste automatizado de PC novo começa sem cópias locais e usa uma publicação comprimida com o dispositivo simulado. Cobre confirmação, cancelamento, perfil incompatível, sessão desconectada, USB, troca de slot, recuperação e RGB presente ou ausente.
- Instalação, reinstalação e remoção por script foram verificadas em uma cópia dos arquivos do driver. A máquina de uso não foi formatada.

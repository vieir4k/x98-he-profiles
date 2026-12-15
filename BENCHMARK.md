# Benchmark da jornada / User journey benchmark

## Referências de interface

As referências de NGENUITY e CAM mostram o teclado como prévia principal e os controles logo ao lado ou abaixo. No X98 HE, a direção é manter a prévia em grafite com o RGB real, usar amarelo para seleção e ação e agrupar os controles por função. O fundo sem efeitos e a navegação lateral fixa ajudam a manter a leitura durante a edição.

| Referência | O que vale trazer para o X98 HE |
| --- | --- |
| [HyperX NGENUITY](https://row.hyperx.com/pages/ngenuity/1000) | Separar prévia, efeito, alvo e parâmetros. Seleções rápidas de teclas são uma boa próxima etapa para a edição RGB, desde que usem o mapa real do teclado. |
| [NZXT CAM](https://support.nzxt.com/hc/en-us/articles/4414693764891-NZXT-Function-Keyboard-FAQ) | Diferenciar edição de luz e de teclas no contexto do dispositivo. Exibir o slot ativo perto da configuração e dar prioridade ao ajuste que está em uso. |
| [Wootility 5.4](https://wooting.io/wootility/changelogs/5.4.0) | Usar recuperação guiada. Troca automática por aplicativo depende de serviço em segundo plano e pode esperar até a estabilidade estar comprovada. |
| [Keychron Launcher HE](https://www.keychron.com/pages/how-to-use-he-mode-on-keychron-launcher) | Aproximar o teste de acionamento do ajuste de Rapid Trigger. Aproveitar a tela de Simulação existente. |

## Jornada e ordem sugerida

| Etapa | Atrito identificado | Melhoria | Prioridade |
| --- | --- | --- | --- |
| Abrir e conectar | A espera do dispositivo e o carregamento da tela se parecem | Mostrar o estado USB e a operação em andamento. Registrar tempos com diagnóstico local e opcional. | Alta |
| Navegar | Luz remonta elementos SVG e os botões mediam texto mesmo sem alteração | Agrupar atualizações visuais, reutilizar o cálculo dos controles e medir cliques até a tela pronta. | Alta |
| Ativar e ajustar | O estado ativo e o backup podem ser confundidos | Mostrar slot confirmado, estado local e escrita no teclado na mesma sequência. Dar acesso direto à Simulação de teclas. | Alta |
| Ajustar luz | Efeitos, edição por tecla e trabalhos salvos exigem alternar abas | Manter o teclado em destaque e agrupar Efeito, Cor, Brilho e Velocidade. Acrescentar alvos rápidos como WASD e setas após validar o editor. | Média |
| Rever antes de gravar | Um JSON antigo pode ter cobertura diferente | Mostrar um resumo de teclas, ajustes magnéticos e RGB capturados e pedir confirmação antes de sobrescrever o slot. | Alta |
| Compartilhar e recuperar | Baixar na Comunidade e copiar ao slot são passos separados | Usar a mesma tela de confirmação do JSON, com autor, modelo e destino, mantendo a publicação como ação explícita. | Média |
| Atualizar e recuperar falhas | O estado de uma leitura pode ficar sem contexto | Mostrar a etapa que falhou, indicar se houve escrita e oferecer nova leitura. Testar instalação e reversão em uma cópia limpa. | Alta |

**Critério de fluidez.** Medir 30 trocas alternando Luz, Perfis, Camada Fn e Teclado em abertura fria e quente. Registrar mediana, percentil 95, travamentos no log do Windows e CPU em repouso. Repetir em USB e no transporte sem fio disponível. Comparar os tempos de abertura de Luz e da aba de edição e confirmar que minimizar o app interrompe os redesenhos. Essa meta descreve o teste de aceitação, sem representar um resultado medido.

## Journey priorities in English

Keep the keyboard preview central, use yellow for actions and selection, and group lighting parameters by purpose. Prioritize a responsive navigation and a clear connection state, followed by a backup preview and guided recovery. Reuse the existing key simulation screen to test actuation. Add quick lighting targets after validating the per-key editor. Defer automatic per-app switching until repeat navigation and hardware access are stable.

Measure 30 cold and warm sidebar transitions across Lighting, Profiles, Fn Layer, and Keyboard. Track median and 95th-percentile load times, Windows hang events, idle CPU and hidden-window redraws. Confirm the USB and available wireless paths independently.

## Português

| Referência | Como funciona | Aplicação no X98 HE |
| --- | --- | --- |
| [Wooting Wootility 5](https://wooting.io/wootility/changelogs/5.0.0) | Perfis pessoais podem ser associados a um dispositivo. A interface indica os atalhos de troca dos perfis a bordo. | Manter a biblioteca local acessível ao lado dos slots e conservar a indicação Fn. |
| [Corsair iCUE](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode) | A quantidade de slots acompanha a capacidade do dispositivo. Gravar em um slot ocupado exige liberar a posição ou sobrescrever. | Exibir quatro slots fixos, pedir confirmação e manter a versão anterior na biblioteca. |
| [Logitech G HUB](https://support.logi.com/hc/pl/articles/26234770570775-Getting-Started-Logitech-G-HUB) | Oferece perfis por aplicativo, duplicação e modo de memória interna. | Priorizar duplicação manual e considerar troca por aplicativo depois de validar o comportamento em segundo plano. |

**Fluxo atual:** quatro slots visíveis, importação JSON direto no destino, exportação, preservação da versão anterior no arquivo e indicação do slot ativo.

**Próximas melhorias:** comparar um backup com o conteúdo do slot antes de gravar, guardar histórico de versões e oferecer duplicação com nome próprio. A troca automática por jogo depende de testes de foco e concorrência. Um backup mais amplo depende de leitura e restauração verificadas de cada camada RGB e Fn.

## English

| Reference | Workflow | X98 HE adaptation |
| --- | --- | --- |
| [Wooting Wootility 5](https://wooting.io/wootility/changelogs/5.0.0) | Personal profiles can be assigned to a device. The interface shows onboard switching shortcuts. | Keep the PC library next to the device slots and retain visible Fn guidance. |
| [Corsair iCUE](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode) | Available onboard slots depend on the device. An occupied slot must be cleared or overwritten. | Show four fixed slots, confirm replacement, and keep the previous backup in the library. |
| [Logitech G HUB](https://support.logi.com/hc/pl/articles/26234770570775-Getting-Started-Logitech-G-HUB) | Offers per-app profiles, duplication, and onboard memory mode. | Prioritize manual duplication and consider app-based switching after background behavior is tested. |

**Current workflow:** four visible slots, direct JSON import into the chosen slot, export, an archive for previous versions, and active slot indication.

**Next improvements:** preview the differences before writing to a slot, retain a version history, and duplicate with a new name. Automatic game switching needs focus and concurrency testing. Broader backups require verified read and restore support for each RGB and Fn layer.

# Benchmark da jornada / User journey benchmark

[**Layout, perfis e backups · 1.2.2**](docs/benchmark/layout-1.2.2.md) compara dez ferramentas, mapeia as ações e separa o que foi implementado das próximas prioridades.

[**Perfis e recuperação após formatar o PC · 1.1.6**](docs/benchmark/perfis-1.1.6.md) compara Keychron Launcher, Corsair iCUE e Wootility e documenta a importação da Comunidade para o slot ativo.

[**Benchmark completo de produto**](docs/benchmark/completo.md) reúne as referências de nove ferramentas ou famílias, oito etapas da jornada e vinte propostas priorizadas.

[Revisão atual em português](#revisão-de-dezembro-de-2026) · [Current review in English](#december-2026-update) · [Revisão anterior](#comparativo-anterior--previous-review)

## Revisão de dezembro de 2026

Comparativo baseado na documentação dos fabricantes. O escopo do nosso app é o **X98 HE USB, ID 2964, com Attack Shark Driver v4 3.1.12**. O app já tem quatro slots, backups JSON, versões arquivadas, Simulação e pintura RGB por jogo. As propostas abaixo ampliam esses fluxos. A ordem e o esforço são estimativas.

| Prioridade | Proposta | Viabilidade no X98 HE | Referência |
| --- | --- | --- | --- |
| **1. Comparar antes de gravar** | Mostrar lado a lado os valores do slot e do backup, com resumo de teclas, acionamento, Rapid Trigger e RGB. Oferecer uma cópia do conteúdo anterior quando a leitura do teclado for confirmada. | **Média.** Reaproveita a leitura e a restauração por USB. Um JSON antigo sem RGB deve informar que o arquivo não inclui iluminação. A interface precisa indicar dados indisponíveis quando a leitura falhar. | [Importação seletiva no Corsair iCUE](https://help.corsair.com/hc/en-us/articles/9399098258189-iCUE-How-to-Import-and-export-iCUE-profiles) · [Memória interna do iCUE](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode) |
| **2. Teste rápido junto ao Rapid Trigger** | Mostrar o acionamento e a soltura da tecla selecionada ao lado dos ajustes magnéticos. Permitir limpar a rodada em um clique. | **Média.** Reutiliza a Simulação. Um gráfico de curso real em milímetros depende de confirmar se o driver expõe essa leitura. Contar eventos não mede latência fim a fim. Encerre a coleta ao fechar a tela. | [Teste e demonstração no Keychron Launcher](https://www.keychron.com/blogs/news/how-to-use-he-mode-on-keychron-launcher) · [Visualização analógica na Wootility](https://wooting.io/wootility/changelogs/5.3.0) |
| **3. Diagnóstico de conexão e gravação** | Mostrar a etapa que falhou, o último slot confirmado e a opção de tentar a leitura novamente. Gerar um relatório local com versões de driver e firmware, tipo de conexão e tempos das operações. | **Média.** Reutiliza os eventos do app. Histórico local limitado, sem teclas digitadas, número de série ou dados de conta. Testar desconexão e reconexão sem retomar automaticamente a gravação. | [Recuperação guiada da Wootility](https://wooting.io/wootility/changelogs/5.4.0) |
| **4. Zonas RGB com nome e cor** | Salvar grupos personalizados como **Movimento**, **Habilidades** ou **Granadas**. Acrescentar **Desfazer** à pintura por jogo e indicar a camada de destino. | **Baixa a média.** Reutiliza a pintura por tecla. A biblioteca fica no PC. Validar que as teclas fora da seleção mantêm suas cores e que a gravação continua explícita. | [Zonas de iluminação no Corsair iCUE](https://help.corsair.com/hc/en-us/articles/360058862252-How-to-Set-up-Corsair-gaming-keyboards-in-iCUE-4-and-newer) |
| **5. Modelos editáveis por jogo** | Oferecer ajustes iniciais de acionamento e Rapid Trigger por grupo. Começar com CS2 e Valorant, com edição manual e prévia antes de aplicar em um dos quatro slots. | **Média.** Usar as faixas que o X98 HE já aceita. Preservar as teclas fora dos grupos. A pintura RGB continua disponível separadamente. | [Modelos do SteelSeries QuickSet](https://support.steelseries.com/hc/en-us/articles/29006033645069-How-to-optimize-your-QuickSet-experience) |
| **Depois. Troca de slot por aplicativo** | Associar um jogo ou aplicativo a um slot em uma opção que o usuário pode ativar. Manter a troca manual via Fn. | **Alta.** Validar a confirmação da troca, Alt+Tab, a volta ao slot anterior e a concorrência com uma gravação. Medir o custo em repouso antes de adicionar um processo em segundo plano. | [Wootility App Linking](https://wooting.io/wootility/changelogs/5.4.0) · [Comportamento do QuickSet ao alternar janelas](https://support.steelseries.com/hc/en-us/articles/29006033645069-How-to-optimize-your-QuickSet-experience) |

**Antes de empacotar**, priorizar comparação de perfis, teste rápido e diagnóstico USB. Zonas RGB são a próxima melhoria visual. Para CS2, manter os modelos focados em cor e acionamento. A Valve documenta restrições à automação de movimento e tiro em servidores oficiais. [Notas oficiais de CS2](https://store.steampowered.com/news/posts/?appids=730&enddate=1724194853&feed=steam_community_announcements)

**Como validar.** Conferir JSON legado, importação com e sem RGB e desconexão antes e durante uma gravação. Repetir 30 trocas de tela na mesma máquina antes e depois, com mediana, percentil 95 e CPU em repouso. O comparativo descreve recursos e fluxos. O desempenho dos apps concorrentes não foi medido.

## December 2026 update

This research uses vendor documentation. The feasibility estimates apply to the USB X98 HE, device ID 2964, with Attack Shark Driver v4 3.1.12. The patch already has four onboard slots, JSON and archived backups, game lighting shortcuts, and a Simulation screen.

| Priority | Recommendation | Acceptance test | Reference |
| --- | --- | --- | --- |
| **1. Compare before writing** | Preview the target slot, changed mappings, actuation, Rapid Trigger, and RGB coverage. Offer a backup of the previous contents when readback succeeds. | Legacy files clearly identify missing data. Test USB disconnects during writes. | [iCUE selective imports](https://help.corsair.com/hc/en-us/articles/9399098258189-iCUE-How-to-Import-and-export-iCUE-profiles) |
| **2. Quick actuation test** | Put press and release feedback next to the magnetic settings. Add measured key travel only after validating the driver's signal. | Collect events only while the panel is open. Track actuation events separately from latency. | [Keychron HE](https://www.keychron.com/blogs/news/how-to-use-he-mode-on-keychron-launcher) · [Wooting analog feedback](https://wooting.io/wootility/changelogs/5.3.0) |
| **3. Connection and write diagnostics** | Show the failed step, last confirmed slot, and retry. Offer a local report with versions, connection mode, and timings. | Exclude typed input, serial numbers, and account data. Test recovery without automatically resuming a write. | [Wooting guided recovery](https://wooting.io/wootility/changelogs/5.4.0) |
| **4. Named RGB zones** | Save named key selections and colors. Add undo to game painting, and show the destination layer. | Confirm that other keys keep their colors and that hardware writes require confirmation. | [iCUE lighting zones](https://help.corsair.com/hc/en-us/articles/360058862252-How-to-Set-up-Corsair-gaming-keyboards-in-iCUE-4-and-newer) |
| **5. Editable game templates** | Start with manual CS2 and Valorant templates for magnetic settings. Let people inspect and edit the values before applying them. | Use the X98 HE's available ranges. Keep input automation out of the CS2 templates. | [SteelSeries QuickSet](https://support.steelseries.com/hc/en-us/articles/29006033645069-How-to-optimize-your-QuickSet-experience) · [Valve's CS2 notes](https://store.steampowered.com/news/posts/?appids=730&enddate=1724194853&feed=steam_community_announcements) |
| **Later. Automatic app-linked slots** | Link apps to existing slots as an opt-in setting and keep Fn switching available. | Validate Alt+Tab, return to the previous slot, device confirmation, and idle CPU cost. | [Wootility App Linking](https://wooting.io/wootility/changelogs/5.4.0) |

Before packaging, prioritize profile comparison, the quick test, and USB diagnostics. Measure 30 matching navigation transitions using the median, 95th percentile, and idle CPU. This is a product workflow comparison without competitor performance measurements.

## Comparativo anterior / Previous review

As notas abaixo registram uma fase anterior do projeto.

### Referências de interface

As referências de NGENUITY e CAM mostram o teclado como prévia principal e os controles logo ao lado ou abaixo. No X98 HE, a direção é manter a prévia em grafite com o RGB real, usar amarelo para seleção e ação e agrupar os controles por função. O fundo sem efeitos e a navegação lateral fixa ajudam a manter a leitura durante a edição.

| Referência | O que vale trazer para o X98 HE |
| --- | --- |
| [HyperX NGENUITY](https://row.hyperx.com/pages/ngenuity/1000) | Separar prévia, efeito, alvo e parâmetros. Seleções rápidas de teclas são uma boa próxima etapa para a edição RGB, desde que usem o mapa real do teclado. |
| [NZXT CAM](https://support.nzxt.com/hc/en-us/articles/4414693764891-NZXT-Function-Keyboard-FAQ) | Diferenciar edição de luz e de teclas no contexto do dispositivo. Exibir o slot ativo perto da configuração e dar prioridade ao ajuste que está em uso. |
| [Wootility 5.4](https://wooting.io/wootility/changelogs/5.4.0) | Usar recuperação guiada. Troca automática por aplicativo depende de serviço em segundo plano e pode esperar até a estabilidade estar comprovada. |
| [Keychron Launcher HE](https://www.keychron.com/pages/how-to-use-he-mode-on-keychron-launcher) | Aproximar o teste de acionamento do ajuste de Rapid Trigger. Aproveitar a tela de Simulação existente. |

### Jornada e ordem sugerida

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

### Journey priorities in English

Keep the keyboard preview central, use yellow for actions and selection, and group lighting parameters by purpose. Prioritize a responsive navigation and a clear connection state, followed by a backup preview and guided recovery. Reuse the existing key simulation screen to test actuation. Add quick lighting targets after validating the per-key editor. Defer automatic per-app switching until repeat navigation and hardware access are stable.

Measure 30 cold and warm sidebar transitions across Lighting, Profiles, Fn Layer, and Keyboard. Track median and 95th-percentile load times, Windows hang events, idle CPU and hidden-window redraws. Confirm the USB and available wireless paths independently.

### Português

| Referência | Como funciona | Aplicação no X98 HE |
| --- | --- | --- |
| [Wooting Wootility 5](https://wooting.io/wootility/changelogs/5.0.0) | Perfis pessoais podem ser associados a um dispositivo. A interface indica os atalhos de troca dos perfis a bordo. | Manter a biblioteca local acessível ao lado dos slots e conservar a indicação Fn. |
| [Corsair iCUE](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode) | A quantidade de slots acompanha a capacidade do dispositivo. Gravar em um slot ocupado exige liberar a posição ou sobrescrever. | Exibir quatro slots fixos, pedir confirmação e manter a versão anterior na biblioteca. |
| [Logitech G HUB](https://support.logi.com/hc/pl/articles/26234770570775-Getting-Started-Logitech-G-HUB) | Oferece perfis por aplicativo, duplicação e modo de memória interna. | Priorizar duplicação manual e considerar troca por aplicativo depois de validar o comportamento em segundo plano. |

**Fluxo atual:** quatro slots visíveis, importação JSON direto no destino, exportação, preservação da versão anterior no arquivo e indicação do slot ativo.

**Próximas melhorias:** comparar um backup com o conteúdo do slot antes de gravar, guardar histórico de versões e oferecer duplicação com nome próprio. A troca automática por jogo depende de testes de foco e concorrência. Um backup mais amplo depende de leitura e restauração verificadas de cada camada RGB e Fn.

### English

| Reference | Workflow | X98 HE adaptation |
| --- | --- | --- |
| [Wooting Wootility 5](https://wooting.io/wootility/changelogs/5.0.0) | Personal profiles can be assigned to a device. The interface shows onboard switching shortcuts. | Keep the PC library next to the device slots and retain visible Fn guidance. |
| [Corsair iCUE](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode) | Available onboard slots depend on the device. An occupied slot must be cleared or overwritten. | Show four fixed slots, confirm replacement, and keep the previous backup in the library. |
| [Logitech G HUB](https://support.logi.com/hc/pl/articles/26234770570775-Getting-Started-Logitech-G-HUB) | Offers per-app profiles, duplication, and onboard memory mode. | Prioritize manual duplication and consider app-based switching after background behavior is tested. |

**Current workflow:** four visible slots, direct JSON import into the chosen slot, export, an archive for previous versions, and active slot indication.

**Next improvements:** preview the differences before writing to a slot, retain a version history, and duplicate with a new name. Automatic game switching needs focus and concurrency testing. Broader backups require verified read and restore support for each RGB and Fn layer.

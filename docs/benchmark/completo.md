# Benchmark completo do X98 HE / Full product benchmark

[Português](#objetivo-e-método) · [English](#english-summary) · [Histórico do comparativo](../../BENCHMARK.md)

## Objetivo e método

Pesquisa de produto em dezembro de 2026 para o **Attack Shark X98 HE, ID interno 2964, com o Driver v4 3.1.12 no Windows**. A base de validação é USB. O objetivo é escolher melhorias que ajudem a configurar, verificar e recuperar o teclado sem prejudicar a fluidez.

- **Observação direta:** três estados da sessão atual do app, no editor RGB, no menu de perfil e no diálogo de salvar efeito. Abrir e cancelar o diálogo não gravou RGB, perfis ou alterações no teclado. A sessão tinha uma prévia RGB em edição. As capturas desta rodada ficaram locais por incluírem o nome da conta.
- **Revisão de código e documentação:** fluxos de instalação e remoção, quatro slots, importação JSON, recuperação, gravação confirmada, iluminação, Fn, comunidade e desempenho. O código mostra que o resumo de categorias e a indicação de falha parcial já existem.
- **Concorrentes:** documentação pública dos fabricantes e dos projetos. Recursos variam por modelo e firmware. O comparativo não mediu latência, CPU ou estabilidade dos concorrentes.
- **Escala:** esforço **P** para uma alteração localizada, **M** para integração entre telas ou dados e **G** para trabalho com transporte USB, serviço ou matriz maior de compatibilidade. Risco **baixo**, **médio** ou **alto** considera perda de ajustes, falso estado de sucesso e impacto na fluidez.

## Referências de mercado

| Referência | Fluxo observado na documentação | O que adaptar |
| --- | --- | --- |
| Wootility | Feedback de acionamento com protocolo analógico, copiar RGB entre camadas, códigos de compartilhamento, troca por app com serviço e recuperação guiada. | Isolar o que pode ser conferido no X98 HE, oferecer cópia seletiva e recuperar versões sem confundir estados. [Wootility 5.3](https://wooting.io/wootility/changelogs/5.3.0) · [Wootility 5.4](https://wooting.io/wootility/changelogs/5.4.0) · [Códigos de perfis](https://wooting.io/post/wooting-geometry-dash-guide-in-game-benefits-settings-and-pro-profiles) |
| Keychron Launcher HE | Diferencia demonstração do curso e teste de teclas físicas. Também tem um modo para conhecer a interface sem conectar um teclado. | Teste junto ao ajuste e modo de demonstração que nunca envia comandos USB. [HE Mode](https://www.keychron.com/blogs/news/how-to-use-he-mode-on-keychron-launcher) · [Launcher](https://launcher.keychron.com/) |
| SteelSeries GG QuickSet | Modelos por jogo e ativação automática. O suporte registra que sair de tela cheia com Alt+Tab pode reativar o modo de desktop. | Começar com modelos manuais, editáveis, e testar a troca automática separadamente. [QuickSet](https://support.steelseries.com/hc/en-us/articles/29006033645069-How-to-optimize-your-QuickSet-experience) |
| Corsair iCUE | Importação por categoria, zonas RGB nomeadas e um modo explícito de memória interna. | Separar **Cópia no PC**, **Prévia** e **No teclado**, com seleção de categorias e zonas RGB reutilizáveis. [Importação](https://help.corsair.com/hc/en-us/articles/9399098258189-iCUE-How-to-Import-and-export-iCUE-profiles) · [Zonas RGB](https://help.corsair.com/hc/en-us/articles/360058862252-How-to-Set-up-Corsair-gaming-keyboards-in-iCUE-4-and-newer) · [Memória interna](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode) |
| Logitech G HUB | Duplica perfis entre apps e permite fixar um perfil para evitar trocas automáticas. | **Duplicar no PC** e **Manter este slot** se houver vínculo automático no futuro. [Duplicação](https://support.logi.com/hc/en-ch/articles/360023370953-G-HUB-Duplicate-profiles-to-another-game-or-application) · [Perfil persistente](https://support.logi.com/hc/en-gb/articles/360023371013-How-do-I-lock-a-profile-so-it-stays-active-across-all-games-and-applications-in-G-HUB) |
| Razer Huntsman V3 Pro | Alguns modelos permitem testar e ajustar acionamento e Rapid Trigger por comandos do próprio teclado. | Exibir os atalhos que o X98 HE já oferece e dar acesso rápido ao teste. O ajuste físico da Razer depende do modelo. [Ajustes a bordo](https://www.razer.com/gaming-keyboards/razer-huntsman-v3-pro-8khz) |
| HyperX NGENUITY | Lista de compatibilidade por geração do app e, em um fluxo documentado, biblioteca separada dos slots físicos. | Destacar modelo e versão logo no download. Agrupar os quatro slots e as cópias arquivadas com ações diferentes. [Compatibilidade](https://uk.hyperx.com/pages/ngenuity) · [Fluxo de perfis](https://www.youtube.com/watch?v=J89DQnWufXw) |
| NZXT CAM | Remapeamento e RGB dentro da área do dispositivo, com dados salvos para uso em outro PC nos modelos documentados. | Preservar a prévia central e ligar os fluxos pelo perfil ativo, sem criar uma segunda navegação para os mesmos comandos. [Function Keyboard FAQ](https://support.nzxt.com/hc/en-us/articles/4414693764891-NZXT-Function-Keyboard-FAQ) |
| VIA / QMK | Define recursos pelo layout e firmware. Camadas e configurações disponíveis variam com o espaço de memória e com a definição do dispositivo. | Uma tabela de capacidades por ID é a base para expandir a compatibilidade. A referência não implica suporte do X98 HE a VIA. [Configuração](https://www.caniusevia.com/docs/configuring_qmk/) · [Definição do dispositivo](https://caniusevia.com/docs/specification/) |

## Jornada do X98 HE

| Etapa | Saúde atual e evidência | O próximo passo |
| --- | --- | --- |
| 1. Baixar e instalar | **Funcional, com atrito.** O README aponta para a revisão atual e o script confere os hashes do driver. O processo exige extração e PowerShell. Evidência documental. | Tela de compatibilidade e remoção guiada. Mostrar versão, origem do download e o que o patch altera. |
| 2. Conectar e identificar | **Clara em USB, cobertura parcial.** O cartão exibe a conexão e o topo mostra o slot. O suporte de outras revisões e transportes ainda precisa de bancada. Evidência da captura 01 e do código. | Distinguir **conectado**, **lendo** e **aguardando confirmação**. Mostrar ações disponíveis para o transporte detectado. |
| 3. Escolher um perfil | **Fácil de encontrar.** Os quatro slots e o ativo aparecem no menu. Esc fechou o menu na captura 02. O nome da cópia local pode ser confundido com o conteúdo do dispositivo. | Explicitar slot ativo e estado da cópia. Atalho para comparar e duplicar no PC. |
| 4. Ajustar e testar teclas | **Recursos separados por aba.** O app tem Simulação e configurações por tecla. Evidência de código. O comportamento de foco e de leitura analógica não foi testado nesta rodada. | Painel de teste junto ao ajuste com eventos de pressão e soltura e acesso por teclado. |
| 5. Editar e guardar luz | **Prévia útil, destino pode ficar mais explícito.** A captura 01 mostra seis jogos e controles de leitura e gravação. A captura 03 mostra o diálogo com foco no nome e a indicação de **Meus trabalhos**. Esc retornou ao editor com foco no botão. | Separar **Salvar em Meus trabalhos** de **Gravar na camada** por texto de apoio e estado de pendência. Acrescentar zonas e histórico de edição. |
| 6. Importar e gravar | **Proteções presentes, comparação parcial.** O código valida o JSON, confirma o slot, resume categorias e já distingue falha de RGB após gravar teclas. O resumo tem contagens, sem comparação tecla por tecla. | Exibir diferenças, origem e categorias ausentes. Oferecer cópia do estado anterior quando a leitura física for confiável. |
| 7. Recuperar ou compartilhar | **Fluxo existente, com etapas manuais.** O app arquiva versões anteriores e permite copiar downloads da Comunidade para um slot no app. Evidência de código e README. | Histórico por slot, prévia da cobertura do arquivo e ações de recuperação dentro do app. |
| 8. Atualizar ou remover | **Reversão disponível pelo script.** O instalador atual preserva cópias do driver e verifica arquivos. Nenhum pacote novo foi criado neste benchmark. | Reutilizar a validação no futuro instalador gráfico. Mostrar como voltar à versão original e quais alterações permanecem no teclado. |

## Catálogo priorizado

**P0** concentra o que recomendo revisar antes de empacotar. **P1** dá continuidade ao produto. **P2** depende de protocolos, hardware ou trabalho em segundo plano.

| ID | Prioridade e novidade | Esforço / risco | Entrega e critério de aceitação |
| --- | --- | --- | --- |
| 01 | **P0 · Comparar antes de gravar** | M / médio | Usar a leitura confirmada e mostrar, por tecla, diferenças de mapeamento, acionamento, soltura e Rapid Trigger. Distinguir **sem RGB no arquivo**, **RGB desligado** e **RGB indisponível na leitura**. Se o slot mudar durante a revisão, descartar a comparação. |
| 02 | **P0 · Recuperar a versão anterior** | M / médio | Guardar cópia local datada antes da substituição quando a leitura for confirmada. Mostrar componentes que foram preservados. Recuperar passa pela mesma prévia e confirmação. Se uma etapa falhar, mostrar o último estado confirmado. |
| 03 | **P0 · Diagnóstico USB por etapa** | M / médio | Registrar solicitação, resposta, timeout e resultado de leitura, gravação e troca. Copiar diagnóstico local com versões e transporte, sem série, nome de conta ou conteúdo digitado. Após desconectar, permitir nova leitura sem regravar automaticamente. |
| 04 | **P0 · Teste rápido ao lado do Rapid Trigger** | M / médio | Destacar as teclas selecionadas, mostrar pressão/soltura e contagem da sessão. Coletar apenas enquanto a área de teste estiver ativa. Mostrar curso em milímetros somente com leitura comprovada. |
| 05 | **P0 · Nomes que mostram o destino** | P / baixo | Alinhar a linguagem de **Prévia RGB**, **Meus trabalhos**, **Cópia no PC** e **Memória do teclado**. Conferir o caminho com teclado, foco visível e os 11 idiomas. |
| 06 | **P0 · Instalador gráfico e guia de versões** | M / médio | Selecionar **Instalar**, **Reparar** ou **Remover**, detectar arquivos originais válidos e orientar o fechamento do driver. Exibir o modelo testado, o estado do patch e o resultado. Verificar instalação, reinstalação e reversão com hashes. |
| 07 | **P0 · Regressão de fluidez e acessibilidade** | M / baixo | Rodar o mesmo roteiro antes e depois em português e com textos longos. Testar Tab, Esc, foco, janela menor, direção do diálogo em árabe e persa e movimento reduzido. Medir navegação e CPU com o app aberto, minimizado e ocioso. |
| 08 | **P1 · Zonas RGB próprias e paletas** | M / baixo | Nomear uma seleção, salvar uma cor e reutilizar **Movimento**, **Habilidades** e **Granadas**. Preservar teclas fora da seleção. Toda pintura continua na prévia até confirmar a camada. |
| 09 | **P1 · Desfazer e restaurar a prévia** | P / baixo | Expor o histórico que a pintura já usa. Desfazer a última operação e voltar à última camada lida. Validar que a reversão da prévia não efetua escrita USB. |
| 10 | **P1 · Passar o mouse ou focar um jogo para ver as teclas** | P / baixo | Mostrar quais teclas o atalho vai pintar no diagrama. O mesmo destaque deve aparecer com Tab. Clique, Enter ou Espaço aplica a pintura. |
| 11 | **P1 · Modelos editáveis por jogo** | M / médio | Começar com CS2 e Valorant e usar os controles magnéticos já disponíveis. Mostrar grupos e valores antes de gravar. Manter as teclas fora do grupo e permitir ajuste manual por usuário. |
| 12 | **P1 · Duplicar e restaurar por categoria** | M / médio | Duplicar no PC e escolher categorias como teclas e ajustes magnéticos. Aplicar RGB separadamente quando o backup e o firmware confirmarem o suporte. Se duas categorias dependerem uma da outra, explicar antes de aplicar. |
| 13 | **P1 · Compartilhar com prévia** | M / médio | Mostrar modelo, formato e categorias do arquivo ou download antes de atribuir um slot. Oferecer copiar JSON e uma ficha legível. Uma publicação continua sendo ação explícita. |
| 14 | **P1 · Comparar dois perfis locais** | M / baixo | Comparar dois backups sem precisar ativar os slots, com filtros **Só diferenças**, **Mapeamento** e **Magnéticos**. Mostrar a data de captura e valores indisponíveis. |
| 15 | **P1 · Modo demonstração sem teclado** | M / baixo | Permitir explorar a interface com dados de exemplo em memória, com identificação clara. Cobrir testes de tradução, foco e tamanho de janela sem risco de gravação. |
| 16 | **P1 · Ajuda no ponto de uso** | P / baixo | Explicar acionamento, soltura, zona morta e taxa de comunicação ao lado dos controles. Usar valores e unidades legíveis e deixar as ações acessíveis sem hover. |
| 17 | **P2 · Slot automático por aplicativo** | G / alto | Associar um executável a um slot, permitir fixar um perfil e retornar ao anterior. Começar só com o app aberto, usando trocas confirmadas. Validar Alt+Tab, suspensão, reconexão, Fn e operações concorrentes antes de avaliar um serviço. |
| 18 | **P2 · Gráfico de curso físico** | G / médio | Confirmar a leitura nativa em milímetros, escala, sentido e frequência antes de desenhar o gráfico. Publicar a leitura como observação do driver. Latência fim a fim exige instrumentação distinta. |
| 19 | **P2 · Backup de todas as camadas RGB e Fn** | G / alto | Mapear o que o driver lê e restaura por camada. Testar ida e volta e compatibilidade com o formato antigo antes de anunciar backup completo. |
| 20 | **P2 · Mais modelos e conexões** | G / alto | Criar matriz por modelo, ID, firmware, layout e transporte. Validar leitura, escrita e reversão com exemplar real. X98, X98 Pro e R98 HE devem permanecer identificados como produtos distintos. [Catálogo de drivers da Attack Shark](https://attackshark.com/pages/driver-download) |

## Plano recomendado

1. **Proteger os perfis.** Entregar comparação, cópia anterior e informação de falha por etapa no mesmo fluxo. A pessoa vê o destino, o que muda e o que pode recuperar.
2. **Melhorar o ajuste e confirmar a fluidez.** Adicionar teste ao lado do Rapid Trigger e nomes mais claros para estados. Rodar o roteiro de regressão e corrigir quebras nos fluxos principais.
3. **Empacotar a revisão que passar nos testes.** O futuro instalador deve reutilizar os hashes do patch, indicar o driver esperado e permitir remoção. Publicar versão, changelog e checksum para conferir o arquivo. Se houver certificado, assinar o executável. [Guia de assinatura da Microsoft](https://learn.microsoft.com/en-us/windows/win32/seccrypto/using-signtool-to-sign-a-file)
4. **Evoluir iluminação e produtividade.** Entregar zonas, desfazer e biblioteca local. Em seguida, testar modelos avançados e investigar o protocolo USB. Para CS2, focar os modelos em cor e ajustes magnéticos. A Valve documenta que automação de entrada pode causar remoção da partida em servidores oficiais. [Notas da Valve](https://store.steampowered.com/news/posts/?appids=730&enddate=1724194853&feed=steam_community_announcements)

### Validação de aceite

| Cenário | Critério proposto |
| --- | --- |
| Perfil condiz com a prévia | Testar backup antigo, perfil atual, perfil sem RGB e RGB desligado. Comparar contagens e valores e verificar que as categorias fora da seleção ficam intactas. |
| Falha de conexão previsível | Desconectar antes de ler e durante testes controlados de gravação no dispositivo de validação. Distinguir falha antes do envio, gravação parcial e resultado desconhecido após timeout. |
| Interface continua fluida | Fazer 30 trocas repetidas em sessões fria e quente no mesmo PC. Reportar mediana, percentil 95, erros e CPU em repouso. A medição antiga de Switches magnéticos, de 1.285 para 83 ms, é referência histórica da interface. [Método anterior](../../REVISAO.md) |
| Controles acessíveis | Navegar por Tab e Shift+Tab, confirmar com Enter, fechar com Esc e conferir retorno do foco. Validar contraste, alvos, ampliação e 11 idiomas. [Padrão de diálogo do W3C](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/) |
| Distribuição verificável | Testar driver ausente, versão incompatível, app em execução, instalação repetida e remoção em cópia limpa. Comparar hashes e oferecer diagnóstico claro se houver falha. |

**Ficam para investigação:** suporte analógico em tempo real, backup de todas as camadas, gravação sem fio e outros modelos. Não foram instalados concorrentes, e a visita ao app não trocou slots, não aplicou backups nem gravou iluminação.

## English summary

This research compares nine tools or product families and defines twenty proposals for the USB X98 HE, device ID 2964, running Attack Shark Driver v4 3.1.12 on Windows. Competitor findings come from vendor documentation. The current app was observed in its RGB editor, slot switcher and save-effect dialog. Setup, device writes, profile recovery and community flows were reviewed from the project's code and docs.

| Stage | Recommended work |
| --- | --- |
| Before packaging | Compare the PC backup with confirmed onboard settings, preserve a previous copy when possible, report failure by step, add a quick key test and verify performance and accessibility. |
| Next | Add named RGB zones, undo, keyboard previews for game shortcuts, selective restore, local profile comparison and editable game templates. |
| Research | Confirm real-time analog data, full Fn/RGB backup coverage, wireless and other model compatibility. Test automatic switching behavior and idle overhead before adding a background service. |

Packaging should reuse the existing driver hash checks and rollback path. The comparison does not include competitor latency or CPU measurements.

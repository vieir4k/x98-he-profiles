# Histórico de mudanças / Changelog

## v1.4.1

- Com **Iniciar com o Windows** ativado, o app entra direto na bandeja ao fazer login. O ícone da bandeja e a abertura manual continuam exibindo a janela.
- O primeiro uso após a atualização aproveita a preferência de inicialização do driver oficial.

## v1.4.0

- Calibração e Teste rápido compartilham o painel Curso do switch com visualização 3D, régua e leitura do curso.
- As abas de Teclado reaproveitam o diagrama entre Mapeamento, Acionamento e Teclas avançadas. O app prepara a Camada Fn em segundo plano e reutiliza a imagem Star Black.
- A visualização da atividade atualiza somente as teclas cujos estados mudaram.
- Os guias em português e inglês receberam capturas da interface atual.

## v1.3.3

- Mapeamento, Acionamento, Teclas avançadas e Camada Fn usam o mesmo tamanho de teclado e a mesma barra de navegação.
- Zonas e preenchimentos fica na barra de ferramentas abaixo do teclado no Estúdio RGB.

## v1.3.2

- Ações, campos e modos de edição passam a compartilhar altura, espaçamento e arredondamento. A prévia de Efeitos e as linhas de Dispositivo ganham áreas próprias para seus controles.
- Ler camada atualiza as cores na prévia do Estúdio RGB assim que a leitura termina.

## v1.3.1

- As prévias e o Teste rápido deixam de exibir um contorno externo ao pressionar teclas. A navegação por teclado continua com indicação de foco.
- Estúdio RGB com intensidade da cor e prévia atualizada ao ajustar o controle. A gravação envia a intensidade junto com as cores fixas da camada. Os controles de efeito e velocidade ficam na aba Efeitos.
- Os botões de memória do Estúdio RGB passam a quebrar linha em janelas estreitas e seguem a altura dos outros controles do editor.
- A janela se redimensiona sem barras de rolagem externas. A rolagem fica na área de conteúdo.

## v1.3.0

- Interface revisada com tela de dispositivos, painel inicial, navegação consistente e visual Star Black compartilhado entre as telas do teclado.
- Estúdio RGB com perfis de jogo, pintura por tecla e prévia animada. A gravação de camada envia cores fixas por tecla. Os efeitos do teclado inteiro ficam na aba Efeitos.
- Calibração e Teste rápido em Dispositivo, progresso de calibração por tecla e confirmação de troca de perfil na interface.
- Instalador do Windows para o Attack Shark Driver v4 3.1.12 com validação dos arquivos e opção de restaurar o driver original.

## v1.3.0-rc.1

- Candidata com restauração transacional do backup, comprovantes de aplicação por slot e recuperação de instalação interrompida.
- Testes da Comunidade com respostas sanitizadas e instalação reprodutível para o Driver v4 3.1.12.
- Recuperação do instalador no Windows PowerShell 5.1 quando a operação começa com arquivos ausentes, inclusive a partir de registros interrompidos de compilações anteriores.
- Homologação física de leitura do ID 2964, mapeamentos dos quatro slots e ajustes HE/RGB do slot ativo.
- Inicialização protegida em ambiente separado para homologação com o teclado conectado. Consulte [o roteiro P0](docs/p0/ESTADO-DA-HOMOLOGACAO.md).

## v1.1.1

- PT-BR — Um preset de jogo substitui o anterior no editor RGB e preserva a pintura manual. Desfazer e refazer mantêm esse comportamento.
- EN — Switching game presets replaces the previous preset in the RGB editor while preserving manual colors. Undo and redo retain that behavior.
- PT-BR — A Comunidade mantém a paginação visível durante a busca e permite tentar novamente quando o carregamento falha.
- EN — Community pagination remains visible while a page loads, with a retry option if the request fails.

## v1.1.0

- PT-BR — Instalador gráfico para Windows com opções para instalar, atualizar e restaurar o driver original. Download direto em Releases.
- EN — Graphical Windows installer with install, update, and restore options. Direct download from Releases.

- PT-BR — Curso das teclas usa o mesmo tamanho de teclado de Mapeamento. Os controles se ajustam à altura disponível para evitar rolagem interna.
- EN — Key Travel uses the same keyboard preview size as Mapping. The controls adapt to the available height to avoid an inner scrollbar.

- PT-BR — Clicar fora fecha os seletores mesmo na barra superior. Clicar no fundo dos diálogos fecha a tela como Cancelar.
- EN — Outside clicks dismiss pickers even in the title bar. Clicking the backdrop dismisses dialogs without confirming.

- PT-BR — Comparação por tecla antes de gravar, histórico local com até três versões por slot, diagnóstico USB por etapa e teste rápido de pressão e soltura junto ao Rapid Trigger.
- EN — Per-key comparison before writing, local recovery history with up to three versions per slot, USB operation diagnostics, and a press/release test next to Rapid Trigger.

- PT-BR — Diálogo de efeitos com contraste reforçado, seleção inicial do nome, validação de nomes vazios e ação Salvar. Cartão USB compacto com modelo, conexão e crédito em uma linha própria. O seletor de perfil fica à direita, junto à IA.
- EN — Higher-contrast effect dialog with the default name selected, blank-name validation and a Save action. Compact USB device card with model, connection and a dedicated credit line. The profile selector sits next to the AI button.

- PT-BR — Switches magnéticos reaproveita o diagrama das 102 teclas e atualiza os valores sem recriar o SVG. A posição das setas é consistente entre telas. Os valores de curso e as legendas do teclado numérico cabem nos limites das teclas.
- EN — Magnetic Switches reuses the 102-key diagram and updates values in place. Arrow keys align consistently across screens. Travel values and numpad legends stay inside the keycaps.
- PT-BR — O editor RGB apresenta o teclado e as ferramentas de cor juntos. A caneta começa no amarelo do tema e as ações de camada ficam em Memória de iluminação. O cartão do teclado dá destaque ao modelo e à conexão. A IA ficou na barra superior.
- EN — The RGB editor keeps the keyboard and color tools together. The brush starts with the theme yellow and layer actions sit in Lighting memory. The device card highlights the model and connection. The assistant is in the top bar.

- PT-BR — Abas de iluminação acompanham a troca de idioma, botões longos quebram linha dentro do painel e o diálogo acompanha o sentido de leitura em árabe e persa.
- EN — Lighting tabs update when the language changes, long action labels wrap inside their panel, and the dialog uses right-to-left layout in Arabic and Persian.

- PT-BR — Seis atalhos de pintura RGB para jogos, com os grupos de teclas disponíveis em um menu compacto. O menu fecha ao clicar fora ou ao sair com Tab.
- EN — Six game RGB paint shortcuts, with generic key groups available in a compact disclosure that closes when clicking outside or tabbing away.

### Revisões anteriores / Previous updates

- PT-BR — Diagramas maiores em Teclado e Camada Fn, valores de curso com zeros finais reduzidos, barra de seleção compacta e novo seletor de taxa de atualização. As dicas de ajuda acompanham os limites da janela. Perfis traz a importação da Comunidade no cabeçalho, dois seletores escuros e exclusão de downloads locais com confirmação. Excluir um download preserva os quatro slots e as publicações.
- EN — Larger keyboard and Fn diagrams, compact travel values, a streamlined selection toolbar and a new polling rate picker. Help popovers adapt to the window edges. Profiles exposes Community imports in the header with two dark pickers and a confirmation before removing a download. Removing a local download leaves onboard slots and online posts intact.

- PT-BR — Novas telas de Conta, Configurações e Macros. Confirmação da restauração em Configurações. Menu de idioma com fechamento externo, paginação com navegação por teclado e mensagem única na Comunidade. Salvar no teclado mantém uma cópia no PC. Fn + F1–F4 passam a alternar os perfis por padrão na primeira camada Windows sem personalização. O interruptor grava diretamente por USB.
- EN — Redesigned Account, Settings and Macros. Confirmed reset under Settings, outside-click language dismissal, accessible pagination and a single Community loading message. Saving to the keyboard keeps a PC copy. Fn + F1–F4 default to profile switching on the unmodified first Windows layer. The toggle writes over USB without a prompt.

- PT-BR — Tema escuro com detalhes em amarelo, navegação agrupada, perfil ativo na barra superior e iluminação com seletor e prévia lado a lado. Seletor único de perfil, uma ação principal por slot, menus por teclado, relevo em SVG, novos ícones e tela de carregamento. Confirmação para restaurar o teclado. Abas de texto, cache de geometria, montagem das camadas RT sob demanda e pausa das atualizações da interface em segundo plano.
- EN — Dark theme with yellow highlights, grouped navigation, an active-profile shortcut and side-by-side lighting controls and preview. Unified profile selector, one primary action per slot, keyboard-accessible menus, shaded SVG keycaps, updated icons and loading screen. Factory reset confirmation. Text tabs, cached key geometry, on-demand RT layers and suspended background UI updates.

## v1.0.0

### Português

- **Quatro slots internos.** Nomes personalizados entre os seletores, indicação de perfil ativo e troca de slot pelo app. O seletor da camada Fn tem um interruptor para atribuir Fn + F1–F4 aos quatro perfis ou restaurar as funções de fábrica. A janela indica a troca quando recebe a confirmação do teclado.
- **Backups.** Criar, importar, baixar e aplicar backups por slot. A exportação individual usa o nome do perfil no arquivo. Há importação e exportação dos quatro slots e preservação de versões substituídas ou removidas no arquivo local. A lista usa a ordem física 1–4. Ao remover um backup, os backups de baixo sobem na lista e a gravação depende de confirmação.
- **O que pode ser recuperado.** Mapeamentos e ajustes magnéticos, incluindo dados de Rapid Trigger presentes no backup. Via USB, o backup pode incluir o efeito RGB ativo e a pintura por tecla da camada ativa. A aplicação via USB confere dados lidos do teclado. Os arquivos antigos continuam aceitos e a validação considera a tabela magnética de 128 registros do driver.
- **Comunidade.** Publicação confirmada de mapeamentos e ajustes magnéticos e opção para copiar uma configuração baixada para um slot local. O RGB é exportado pelo backup JSON quando disponível. A comunidade usa a conta e o serviço da Attack Shark.
- **Interface.** Português brasileiro no seletor de idiomas, tema amarelo e preto, logo monocromática, cartão com modelo e perfil ativo, menu com ícones alinhados e dicas nas ações dos perfis.
- **Navegação e instalação.** A troca de abas do teclado passa a ser imediata. A interface reduz atualizações durante o movimento do mouse, limita o redesenho na tela de luz e descarta resultados de carregamento quando a tela é fechada. O instalador valida a versão pelos hashes e permite voltar à interface original.

**Escopo verificado.** Windows, Attack Shark Driver v4 3.1.12, X98 HE de ID interno 2964. A navegação e a recuperação de um download foram verificadas no app. O envio à Comunidade foi validado com uma resposta simulada. Travamentos intermitentes podem exigir investigação adicional. Animações RGB, outras camadas de iluminação e a camada Fn ficam fora do backup de perfil.

### English

- **Four onboard slots.** Custom names across selectors, active-profile indicator, and slot switching from the app. A toggle in the Fn page assigns Fn + F1–F4 to the four profiles or restores the factory shortcuts. The app shows a notice when the keyboard confirms the switch.
- **Backups.** Create, import, download, and apply a backup for each slot. Single-profile filenames use the profile name. All four slots can be imported or exported in one file. Superseded and removed backups go into a local archive. The four rows keep their physical numbering. Removing a backup moves later backups up in the list. Writing them to the keyboard is an explicit action.
- **What can be recovered.** Key mappings and magnetic settings, including Rapid Trigger data present in the backup. A USB backup can include the active RGB effect and per-key colors for its active layer. USB restore checks settings read back from the keyboard. Legacy files remain supported, and the driver’s 128-entry magnetic table is accepted.
- **Community.** Publish mappings and magnetic settings with confirmation and copy a downloaded configuration into a local slot. RGB can be exported through the JSON backup when available. The feature uses Attack Shark’s account and community service.
- **Interface.** Brazilian Portuguese in the language menu, a yellow and black theme, monochrome logo, device and active profile card, aligned navigation icons, and profile action tooltips.
- **Navigation and installation.** Keyboard tab transitions are immediate. The app reduces updates triggered by pointer movement, caps redraws on the lighting page, and ignores stale view-loading results after navigating away. The installer validates the driver build by file hashes and can restore the original interface.

**Verified scope.** Windows, Attack Shark Driver v4 3.1.12, X98 HE with internal ID 2964. Navigation and recovery of a previously downloaded configuration were tested in the app. Community publishing was tested with a simulated response. Intermittent hangs may need further investigation. RGB animations, other lighting layers, and the Fn layer are outside the profile backup.

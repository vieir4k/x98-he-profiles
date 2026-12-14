# Histórico de mudanças / Changelog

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

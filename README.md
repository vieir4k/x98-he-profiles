# X98 HE Profiles

[English](README.en.md) · [Histórico de mudanças](CHANGELOG.md) · [Benchmark](BENCHMARK.md)

Interface em português para configurar o **Attack Shark X98 HE** no Windows. Gerencie os quatro perfis do teclado, ajuste a atuação magnética e o Rapid Trigger, remapeie teclas e pinte a iluminação por tecla. O instalador aplica a modificação ao **Attack Shark Driver v4 3.1.12** para o modelo de ID interno **2964**.

## Downloads para Windows

[![Baixar instalador para Windows](https://img.shields.io/badge/Baixar_instalador-Windows-ffd336?style=for-the-badge)](https://github.com/vieir4k/x98-he-profiles/releases/latest/download/X98-HE-Profiles-Setup.exe)

[**Baixar X98-HE-Profiles-Setup.exe**](https://github.com/vieir4k/x98-he-profiles/releases/latest/download/X98-HE-Profiles-Setup.exe) · [Ver a última versão e o SHA-256](https://github.com/vieir4k/x98-he-profiles/releases/latest)

[**Baixar Attack Shark Driver v4 3.1.12**](https://download.attackshark.pro/ATTACKSHARK/X98PRO/ATTACKSHARKX98PRO.zip) · ZIP oficial listado pela Attack Shark como X98 PRO.

1. Extraia o ZIP do driver, execute **ATTACK SHARK X98PRO SOFT.exe** e confira se o **X98 HE (ID 2964)** é reconhecido.
2. Feche o driver, inclusive na bandeja do Windows. Na página **Releases**, o arquivo fica em **Assets → X98-HE-Profiles-Setup.exe**.
3. Abra o `.exe`, clique em **Instalar ou atualizar** e reabra o driver quando terminar.

Em **Configurações**, ative **Iniciar com o Windows** para que o app entre direto na bandeja ao fazer login.

Para remover a modificação, feche o driver e abra o mesmo `.exe`. Clique em **Restaurar driver original**. O instalador confere o SHA-256 dos arquivos originais e guarda cópias para a restauração. Uma atualização oficial pode substituir a modificação. O executável é distribuído sem assinatura digital.

![Painel inicial do X98 HE com atalhos para mapeamento, acionamento, RGB e macros](docs/images/home.png)

## Como navegar

- **Teclado** reúne Mapeamento, Acionamento, Teclas avançadas e Camada Fn. **Macros** fica na navegação principal.
- **Iluminação RGB** reúne Efeitos, Estúdio RGB e Meus trabalhos. Use **Efeitos** para animar o teclado inteiro. No **Estúdio RGB**, pinte as teclas, ajuste a intensidade da cor e use **Gravar na camada** para enviar as cores fixas e a intensidade ao teclado.
- O seletor da barra superior permite trocar rapidamente de perfil ou abrir **Gerenciar perfis**. Em **Perfis**, selecione uma posição para conferir a prévia. **Em uso** identifica o perfil ativo.
- **Dispositivo** reúne a conexão USB, as versões, o Teste rápido, a Calibração e as opções de recuperação. **Configurações** reúne preferências do aplicativo. **Conta** abre pelo menu principal.

## Perfis e backups

- Os quatro slots são posições fixas. Selecione um e clique em **Ativar perfil** para trocar. A prévia RGB usa as cores salvas e simula seis efeitos com opção de pausa. Os demais aparecem como imagem estática. No perfil ativo, **Editar iluminação** abre o editor do driver.
- Escolha o slot e abra **Importar → Escolher arquivo**. No slot ativo por USB, confira as diferenças antes de aplicar. Em outro slot, prepare a cópia no PC e use **Ativar perfil → Aplicar no teclado**. Os pacotes dos quatro slots ficam em **Backup**.
- **Mais → Arquivar cópia** preserva as posições e os dados do teclado. Selecione o destino antes de abrir **Histórico → Arquivados** para recuperar uma cópia.
- **Salvar no teclado** grava os ajustes do app no slot ativo e guarda uma cópia local. **Aplicar no teclado** grava a cópia pendente. Para renomear, clique no título do perfil. **Mais → Salvar só no PC** captura o perfil sem regravá-lo. Por USB, inclui o efeito e a pintura da camada ativa quando disponíveis. Outras camadas RGB, animações e Fn ficam fora do arquivo.
- **Fn + F1–F4**. Consulte as atribuições em **Camada Fn** e confirme a alteração. O primeiro uso mantém a configuração do usuário. Desligar a troca de perfis restaura as quatro funções originais.
- Com o app aberto e o teclado conectado por USB, cada slot guarda o efeito RGB e a pintura da camada ativa. No primeiro uso, os quatro slots partem do RGB atual. Ao trocar de perfil, o app aplica os ajustes do slot escolhido.
- **Mais → Restaurar padrões do slot** restaura o nome, as quatro camadas, os ajustes magnéticos e a iluminação do slot ativo por USB. Sem uma referência de fábrica compatível, o painel usa os padrões do driver e o primeiro efeito, Onda multicolorida. Os demais slots, Fn e a taxa USB são preservados. **Dispositivo → Restaurar teclado de fábrica** afeta todo o teclado.
- Com a conta conectada, use **Publicar** no perfil selecionado para compartilhar os mapeamentos, ajustes magnéticos e o RGB presente no backup. A confirmação informa se o backup inclui RGB.
- **Recuperar após formatar o PC**. Instale o driver com a modificação, conecte o X98 HE por USB e entre na mesma conta. Em **Perfis**, ative o slot de destino. Abra **Minhas publicações → Usar no slot ativo**, confira os nomes e o número do slot e confirme em **Aplicar no teclado**. O app também salva uma cópia local. Uma publicação sem RGB preserva a iluminação. O perfil precisa continuar disponível na Comunidade, onde publicações podem ser vistas por outras pessoas.
- Em **Importar → Explorar a Comunidade**, baixe um perfil. Em **Importar**, selecione o download e confira o destino. A lixeira remove apenas o download do PC.

Exporte os backups antes de formatar ou limpar os dados do app. O painel aceita perfis individuais v1/v2 e backups de quatro slots v3, além de backups legados v1/v2 com até quatro perfis. A exportação de arquivados usa o formato `attack-shark-x98-he-catalog` v1.

### Comparar, recuperar e diagnosticar

- Ative o slot por USB. Abra **Mais → Revisar cópia do PC** para revisar as diferenças. Cancele para sair ou confirme em **Aplicar no teclado**.
- Ao confirmar, o app relê o slot e guarda a versão anterior antes de escrever. **Histórico** mantém até três versões por slot no PC. Ative o slot original, escolha **Revisar e recuperar** e confira a comparação. O histórico segue a mesma confirmação de gravação. Fn e outras camadas RGB ficam fora dessa cópia.
- Em **Dispositivo → Conexão USB**, confira a taxa de comunicação e os dados de diagnóstico do teclado.
- Em **Dispositivo → Teste rápido**, pressione teclas para conferir a leitura e a simultaneidade. Em **Dispositivo → Calibração**, acompanhe o progresso por tecla e veja o curso estimado no mesmo painel 3D usado pelo Teste rápido.

[Conexão USB](docs/images/priority-usb.png) · [Teste rápido](docs/images/priority-quick-test.png) · [Calibração](docs/images/calibration.png)

## Telas

| Mapeamento | Acionamento e Rapid Trigger |
| --- | --- |
| ![Teclado Star Black e inspetor de atribuições](docs/images/mapping.png) | ![Teclado e ajustes de acionamento](docs/images/switches.png) |

| Estúdio RGB | Perfis do teclado |
| --- | --- |
| ![Prévia RGB com ferramentas de cor e camada](docs/images/rgb.png) | ![Quatro slots e ações de backup](docs/images/profiles.png) |

[Efeitos RGB](docs/images/lighting.png) · [Estúdio RGB em janela menor](docs/images/rgb-compact.png) · [Configurações](docs/images/settings.png)

Capturas da versão 1.4.0 em modo protegido, com perfis de demonstração.

No **Estúdio RGB**, escolha um **Perfil de jogo** como CS2, LoL ou Valorant para pintar as teclas sugeridas. Em **Zonas e preenchimentos**, selecione grupos como WASD ou as setas. Use **Salvar em Meus trabalhos** para guardar a pintura no PC.

## Desenvolvimento

`Instalar-Perfis.ps1` aplica alterações ao driver instalado. `perfis.mjs` implementa o painel e os formatos de backup. `interface.css` contém os estilos. Rode `node --check perfis.mjs` e valide instalação e remoção em uma cópia dos arquivos originais antes de testar no teclado.

Rode `powershell -NoProfile -ExecutionPolicy Bypass -File .\setup\Build-Setup.ps1` na raiz do repositório para gerar o `.exe` em `dist`. O código da janela e a lista de arquivos incorporados ficam em `setup/`. Para executar o fluxo pelo script, use `Instalar-Perfis.ps1` com `-AppRoot` para uma pasta personalizada ou `-Remover` para restauração.

Projeto independente. O driver oficial, o firmware e os ativos do fabricante são obtidos à parte. O repositório deve conter apenas os arquivos da modificação e sua documentação. Exporte perfis pessoais para um local separado.

O tema adapta os componentes e tokens do shadcn/ui ao React embarcado no driver. Veja [a licença](SHADCN-LICENSE.md) e [a revisão da interface](REVISAO.md).

## Desempenho

Na mesma máquina, a mediana de 11 trocas entre as abas de **Teclado** caiu de **125 ms na 1.3.3 para 50 ms na 1.4.0**. O roteiro mediu do clique até a aba ativa e o diagrama Star Black estarem prontos, numa janela de 1.400 × 900 em modo protegido. A medição cobre a interface. O [benchmark histórico](BENCHMARK.md) descreve os ensaios de versões anteriores.

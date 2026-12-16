# X98 HE Profiles

[Guia da versão local 1.2.2](docs/guia-1.2.2.md) · A versão publicada pode ser diferente.

[English](README.en.md) · [Histórico de mudanças](CHANGELOG.md) · [Benchmark](BENCHMARK.md)

Modificação independente para o Attack Shark Driver v4 **3.1.12** no Windows, testada no X98 HE com ID interno **2964**. O projeto contém o instalador da modificação, JavaScript e CSS. Use a instalação oficial do fabricante como base.

## Baixar o instalador para Windows

[![Baixar instalador para Windows](https://img.shields.io/badge/Baixar_instalador-Windows-ffd336?style=for-the-badge)](https://github.com/vieir4k/x98-he-profiles/releases/latest/download/X98-HE-Profiles-Setup.exe)

[**Baixar X98-HE-Profiles-Setup.exe**](https://github.com/vieir4k/x98-he-profiles/releases/latest/download/X98-HE-Profiles-Setup.exe) · [Ver a última versão e o SHA-256](https://github.com/vieir4k/x98-he-profiles/releases/latest)

1. Tenha o **Attack Shark Driver v4 3.1.12** oficial instalado no Windows e funcionando com o **X98 HE (ID 2964)**. Consulte a [página de downloads da Attack Shark](https://attackshark.com/pages/driver-download).
2. Feche o driver, inclusive na bandeja do Windows. Na página **Releases**, o arquivo fica em **Assets → X98-HE-Profiles-Setup.exe**.
3. Abra o `.exe`, clique em **Instalar ou atualizar** e reabra o driver quando terminar.

Para remover a modificação, feche o driver e abra o mesmo `.exe`. Clique em **Restaurar driver original**. O instalador confere o SHA-256 dos arquivos originais e guarda cópias para a restauração. Uma atualização oficial pode substituir a modificação. O executável é distribuído sem assinatura digital.

![Switches magnéticos e ajustes de Rapid Trigger](docs/images/switches.png)

## Como navegar

- **Teclado** reúne Mapeamento, Switches magnéticos, Teclas avançadas e Outros ajustes. A taxa de comunicação fica em Outros ajustes. As teclas Fn e a gravação de macros mantêm áreas próprias.
- **Iluminação** reúne Efeitos, Editar RGB e Meus trabalhos. Selecione um efeito à esquerda. A prévia à direita usa as cores do teclado. Os botões abaixo abrem os ajustes de switches, teclas avançadas e macros.
- O seletor da barra superior permite trocar rapidamente de perfil ou abrir **Gerenciar perfis**. Em **Perfis**, selecione uma posição para conferir a prévia. **Em uso** identifica o perfil ativo.
- **Configurações** reúne versões, atualizações, inicialização e restauração de fábrica. Restaurar pede confirmação. **Conta** reúne dados de cadastro e troca de senha. O menu de idioma fecha com Esc ou ao clicar fora.

## Perfis e backups

- Os quatro slots são posições fixas. Selecione um e clique em **Ativar perfil** para trocar. A prévia RGB usa as cores salvas e simula seis efeitos com opção de pausa. Os demais aparecem como imagem estática. No perfil ativo, **Editar iluminação** abre o editor do driver.
- Escolha o slot e abra **Importar → Escolher arquivo**. No slot ativo por USB, confira as diferenças antes de aplicar. Em outro slot, prepare a cópia no PC e use **Ativar perfil → Aplicar no teclado**. Os pacotes dos quatro slots ficam em **Backup**.
- **Mais → Arquivar cópia** preserva as posições e os dados do teclado. Selecione o destino antes de abrir **Histórico → Arquivados** para recuperar uma cópia.
- **Salvar no teclado** grava os ajustes do app no slot ativo e guarda uma cópia local. **Aplicar no teclado** grava a cópia pendente. Para renomear, clique no título do perfil. **Mais → Salvar só no PC** captura o perfil sem regravá-lo. Por USB, inclui o efeito e a pintura da camada ativa quando disponíveis. Outras camadas RGB, animações e Fn ficam fora do arquivo.
- **Fn + F1–F4**. Consulte as atribuições em **Camada Fn** e confirme a alteração. O primeiro uso mantém a configuração do usuário. Desligar a troca de perfis restaura as quatro funções originais.
- Com o app aberto e o teclado conectado por USB, cada slot guarda o efeito RGB e a pintura da camada ativa. No primeiro uso, os quatro slots partem do RGB atual. Ao trocar de perfil, o app aplica os ajustes do slot escolhido.
- **Mais → Restaurar padrões do slot** restaura o nome, as quatro camadas, os ajustes magnéticos e a iluminação do slot ativo por USB. Sem uma referência de fábrica compatível, o painel usa os padrões do driver e o primeiro efeito, Onda multicolorida. Os demais slots, Fn e a taxa USB são preservados. O reset em Configurações afeta todo o teclado.
- Com a conta conectada, use **Publicar** no perfil selecionado para compartilhar os mapeamentos, ajustes magnéticos e o RGB presente no backup. A confirmação informa se o backup inclui RGB.
- **Recuperar após formatar o PC**. Instale o driver com a modificação, conecte o X98 HE por USB e entre na mesma conta. Em **Perfis**, ative o slot de destino. Abra **Minhas publicações → Usar no slot ativo**, confira os nomes e o número do slot e confirme em **Aplicar no teclado**. O app também salva uma cópia local. Uma publicação sem RGB preserva a iluminação. O perfil precisa continuar disponível na Comunidade, onde publicações podem ser vistas por outras pessoas.
- Em **Importar → Explorar a Comunidade**, baixe um perfil. Em **Importar**, selecione o download e confira o destino. A lixeira remove apenas o download do PC.

Exporte os backups antes de formatar ou limpar os dados do app. O painel aceita perfis individuais v1/v2 e backups de quatro slots v3, além de backups legados v1/v2 com até quatro perfis. A exportação de arquivados usa o formato `attack-shark-x98-he-catalog` v1.

### Comparar, recuperar e diagnosticar

- Ative o slot por USB. Abra **Mais → Revisar cópia do PC** para revisar as diferenças. Cancele para sair ou confirme em **Aplicar no teclado**.
- Ao confirmar, o app relê o slot e guarda a versão anterior antes de escrever. **Histórico** mantém até três versões por slot no PC. Ative o slot original, escolha **Revisar e recuperar** e confira a comparação. O histórico segue a mesma confirmação de gravação. Fn e outras camadas RGB ficam fora dessa cópia.
- **Configurações → Teclado e perfis → Diagnóstico USB** mostra firmware, conexão, último slot confirmado, etapa e tempo das operações da sessão. **Ler slot ativo** é uma leitura com o teclado conectado. **Copiar diagnóstico** copia o texto para a área de transferência. Se uma gravação expirar ou tiver resultado parcial, confira o slot com uma nova leitura antes de repetir.
- Em **Teclado → Switches magnéticos → Curso das teclas**, abra **Teste rápido** ao lado de **RT Stab**. Com a área em foco, pressione as teclas para ver a última tecla e as contagens de pressão e soltura. O teste registra os eventos que chegam ao app. A medição física do curso e da latência exige outro método.

[Comparação de recuperação](docs/images/priority-recovery.png) · [Diagnóstico USB](docs/images/priority-usb.png) · [Teste rápido](docs/images/priority-quick-test.png)

## Telas

| Editor RGB | Perfis do teclado |
| --- | --- |
| ![Prévia RGB com ferramentas de cor e camada](docs/images/rgb.png) | ![Quatro slots e ações de backup](docs/images/profiles.png) |

[Mais capturas](docs/images) · [Editor RGB em janela menor](docs/images/rgb-compact.png)

Em Editar RGB, **Salvar efeito estático** guarda a prévia em **Meus trabalhos**. Digite um nome e pressione Enter ou escolha **Salvar**. [Ver diálogo](docs/images/save-effect.png).

Em **Pintar por jogo**, escolha CS2, LoL, Valorant, Rainbow Six Siege, Apex Legends ou Dota 2 para colorir as teclas sugeridas com a cor da caneta. Ao escolher outro jogo, o app substitui o preset anterior e preserva as demais cores da prévia. LoL usa o layout clássico como referência. **Grupos** mantém WASD, setas, números e F1–F12. Use **Gravar na camada** para enviar o resultado ao teclado.

## Desenvolvimento

`Instalar-Perfis.ps1` aplica alterações ao driver instalado. `perfis.mjs` implementa o painel e os formatos de backup. `interface.css` contém os estilos. Rode `node --check perfis.mjs` e valide instalação e remoção em uma cópia dos arquivos originais antes de testar no teclado.

Rode `powershell -NoProfile -ExecutionPolicy Bypass -File .\setup\Build-Setup.ps1` na raiz do repositório para gerar o `.exe` em `dist`. O código da janela e a lista de arquivos incorporados ficam em `setup/`. Para executar o fluxo pelo script, use `Instalar-Perfis.ps1` com `-AppRoot` para uma pasta personalizada ou `-Remover` para restauração.

Projeto independente. O driver oficial, o firmware e os ativos do fabricante são obtidos à parte. O repositório deve conter apenas os arquivos da modificação e sua documentação. Exporte perfis pessoais para um local separado.

O tema adapta os componentes e tokens do shadcn/ui ao React embarcado no driver. Veja [a licença](SHADCN-LICENSE.md) e [a revisão da interface](REVISAO.md).

## Desempenho

No PC usado para validar o driver, a mediana para abrir **Switches magnéticos** caiu de **1.285 ms para 83 ms** em cinco entradas por versão. As 30 trocas consecutivas do menu lateral foram concluídas. A medição cobre a interface e os tempos variam por máquina. Veja os [resultados e o método](REVISAO.md).

# X98 HE Profiles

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
- O seletor à direita da barra superior, ao lado da IA, mostra o slot ativo e o nome do perfil. Clique nele para trocar de slot ou abrir **Gerenciar perfis**. Em **Perfis**, cada linha mostra a ação principal. O menu **⋯** reúne as demais ações do slot. **Pronto para gravar** indica que a cópia ainda precisa ser gravada.
- **Configurações** reúne versões, atualizações, inicialização e restauração de fábrica. Restaurar pede confirmação. **Conta** reúne dados de cadastro e troca de senha. O menu de idioma fecha com Esc ou ao clicar fora.

## Perfis e backups

- **Slots do teclado** são as quatro posições físicas. **Ativar** alterna a posição em uso. O selo **Ativo** acompanha a confirmação do driver.
- Em **Perfis**, abra **⋯ → Importar perfil** no slot de destino e escolha o JSON. Confirme a substituição se houver uma cópia. Para gravar os ajustes no teclado, ative o slot e use **Salvar no teclado**. O menu **Backups** reúne a importação e exportação dos quatro slots e a exportação de perfis arquivados.
- **Remover backup** e a substituição de um backup preservam a versão anterior nos perfis arquivados, disponíveis para exportação. A configuração gravada no teclado só muda ao aplicar um backup.
- **Salvar no teclado** grava a cópia importada quando o slot indica **Pronto para gravar**. Nos demais slots, grava os ajustes atuais do app. Confira a origem e o destino antes de confirmar. Uma cópia fica no PC. Clique no nome para renomear. Para guardar apenas uma cópia local, use **Backups → Copiar slot ativo para o PC**. A captura por USB inclui o efeito atual e a pintura da camada ativa quando disponível. Outras camadas RGB, animações e Fn ficam fora do arquivo.
- **Fn + F1–F4**. A modificação ativa a troca de perfis no primeiro uso por USB da camada Fn 1 do Windows se os quatro atalhos corresponderem aos valores originais. Configurações personalizadas são preservadas nessa verificação. Em **Camada Fn**, o interruptor grava diretamente sem confirmação. Ao desligar, as quatro funções originais voltam. O app guarda sua escolha localmente até uma restauração de fábrica. Remover o app não desfaz as gravações no teclado.
- Com a conta conectada, use **⋯ → Publicar na Comunidade** na linha de um backup para compartilhar mapeamentos e ajustes magnéticos. O app pede confirmação da publicação. O RGB fica no backup JSON.
- Em **Perfis → Importar da Comunidade**, escolha um download local e um slot. Use **Copiar para o slot** para atualizar a cópia no app e **Salvar no teclado** para gravá-la. A lixeira ao lado do download só exclui a cópia baixada no PC, após confirmação. Gerencie publicações online em **Comunidade → Configurações do teclado → Meus compartilhamentos**.

Exporte os backups antes de formatar ou limpar os dados do app. O painel aceita perfis individuais v1/v2 e backups de quatro slots v3, além de backups legados v1/v2 com até quatro perfis. A exportação de arquivados usa o formato `attack-shark-x98-he-catalog` v1.

### Comparar, recuperar e diagnosticar

- Com o teclado conectado por **USB**, ative o slot. Abra **⋯ → Comparar com o teclado** para revisar a cópia local ou **Salvar no teclado** para ver a comparação antes de confirmar. Expanda **Mapeamentos por camada** e **Ajustes magnéticos** para ver os valores. O app indica se o RGB está fora do backup, desligado ou indisponível na leitura.
- Ao confirmar, o app relê o slot e guarda a versão anterior antes de escrever. **Backups → Histórico de recuperação** mantém até três versões por slot no PC. Ative o slot original, escolha **Revisar e recuperar** e confira a comparação. O histórico segue a mesma confirmação de gravação. Fn e outras camadas RGB ficam fora dessa cópia.
- **Perfis → Diagnóstico USB** mostra firmware, conexão, último slot confirmado, etapa e tempo das operações da sessão. **Ler slot ativo** é uma leitura com o teclado conectado. **Copiar diagnóstico** copia o texto para a área de transferência. Se uma gravação expirar ou tiver resultado parcial, confira o slot com uma nova leitura antes de repetir.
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

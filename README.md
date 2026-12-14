# X98 HE Profiles

[Baixar a versão atual](https://github.com/vieir4k/x98-he-profiles/releases/latest) · [English](README.en.md) · [Histórico de mudanças](CHANGELOG.md) · [Benchmark](BENCHMARK.md)

Modificação independente para o Attack Shark Driver v4 **3.1.12** no Windows, testada no X98 HE com ID interno **2964**. O projeto contém o instalador da modificação, JavaScript e CSS. Use a instalação oficial do fabricante como base.

## Instalação e remoção

1. Confirme que o seu X98 HE funciona com o Attack Shark Driver v4 **3.1.12**. Feche o app, inclusive na bandeja do Windows.
2. Baixe e extraia `Attack-Shark-X98-HE-Perfis-e-PTBR.zip` na página da versão. Abra o PowerShell na pasta extraída e execute `powershell -ExecutionPolicy Bypass -File .\Instalar-Perfis.ps1`.
3. Abra o driver novamente. Para remover a modificação, feche o driver e rode o mesmo comando com `-Remover`.

O script confere o SHA-256 dos arquivos originais, guarda cópias para remoção e rejeita versões incompatíveis. Use `-AppRoot` para indicar outra pasta `resources\app`. Uma atualização oficial pode substituir a modificação. Para buscar o driver original, consulte a [página de downloads da Attack Shark](https://attackshark.com/pages/driver-download) e confirme o modelo e a versão antes de instalar.

## Perfis e backups

- **Slots do teclado** são as quatro posições físicas. **Ativar** alterna a posição em uso. O selo **Ativo** acompanha a confirmação do driver.
- O ícone **Importar JSON** fica em cada uma das quatro linhas. Confirme a substituição quando o slot já tiver um backup. Para enviar os ajustes ao teclado, ative a posição e use **Aplicar no teclado** na própria linha.
- **Remover backup** e a substituição de um backup preservam a versão anterior nos perfis arquivados, disponíveis para exportação. A configuração gravada no teclado só muda ao aplicar um backup.
- **Criar backup** captura o slot ativo. Por USB, o backup inclui o efeito ativo e, quando usado, o desenho por tecla da camada ativa. Outras camadas RGB, animações e a camada Fn ficam fora desse arquivo.
- **Fn + F1–F4** seleciona os quatro slots quando o interruptor **Trocar perfis** está ligado e o firmware aceita a configuração. Desligue o interruptor para restaurar as quatro funções de fábrica. O aviso aparece na janela do driver.
- Com a conta conectada, use **Publicar na Comunidade** na linha de um backup para compartilhar mapeamentos e ajustes magnéticos. O app pede confirmação da publicação. O RGB fica no backup JSON.
- Para recuperar uma publicação, abra **Comunidade → Compartilhamento de configuração → Minhas ações** e baixe a configuração. Em **Perfis do teclado → Usar download da Comunidade**, escolha a configuração e o slot. Use **Aplicar no teclado** para gravar.

Exporte os backups antes de formatar ou limpar os dados do app. O painel aceita perfis individuais v1/v2 e backups de quatro slots v3, além de backups legados v1/v2 com até quatro perfis. A exportação de arquivados usa o formato `attack-shark-x98-he-catalog` v1.

## Desenvolvimento

`Instalar-Perfis.ps1` aplica alterações ao driver instalado. `perfis.mjs` implementa o painel e os formatos de backup. `interface.css` contém os estilos. Rode `node --check perfis.mjs` e valide instalação e remoção em uma cópia dos arquivos originais antes de testar no teclado.

Projeto independente. O driver oficial, o firmware e os ativos do fabricante são obtidos à parte. O repositório deve conter apenas os arquivos da modificação e sua documentação. Exporte perfis pessoais para um local separado.

# X98 HE Profiles

[English](README.en.md) · [Benchmark e próximos passos](BENCHMARK.md)

Modificação independente para o Attack Shark Driver v4 **3.1.12** no Windows, testada no X98 HE com ID interno **2964**. O projeto contém o instalador da modificação, JavaScript e CSS. Use a instalação oficial do fabricante como base.

## Instalação e remoção

1. Instale a versão compatível do driver oficial e feche o app, inclusive na bandeja do Windows.
2. Abra o PowerShell na pasta do projeto e execute `powershell -ExecutionPolicy Bypass -File .\Instalar-Perfis.ps1`.
3. Abra o driver novamente. Para remover a modificação, feche o driver e rode o mesmo comando com `-Remover`.

O script confere o SHA-256 dos arquivos originais, guarda cópias para remoção e rejeita versões incompatíveis. Use `-AppRoot` para indicar outra pasta `resources\app`. Uma atualização oficial pode substituir a modificação.

## Perfis e backups

- **Slots do teclado** são as quatro posições físicas. **Ativar** alterna a posição em uso. O selo **Ativo** acompanha a confirmação do driver.
- **Importar JSON** fica em cada uma das quatro linhas. Confirme a substituição quando o slot já tiver um backup. Para enviar os ajustes ao teclado, ative a posição e use **Restaurar no teclado** em **Opções**.
- **Remover backup** e a substituição de um backup preservam a versão anterior nos perfis arquivados, disponíveis para exportação. A configuração gravada no teclado só muda quando você usa a restauração.
- **Salvar do teclado** captura o slot ativo. Por USB, a opção RGB inclui o efeito ativo e, quando usado, o desenho por tecla da camada ativa. Outras camadas RGB, animações e a camada Fn ficam fora desse arquivo.
- **Fn + F1–F4** seleciona os quatro slots quando o interruptor **Trocar perfis** está ligado e o firmware aceita a configuração. Desligue o interruptor para restaurar as quatro funções de fábrica. O aviso aparece na janela do driver.

Exporte os backups antes de formatar ou limpar os dados do app. O painel aceita perfis individuais v1/v2 e backups de quatro slots v3, além de backups legados v1/v2 com até quatro perfis. A exportação de arquivados usa o formato `attack-shark-x98-he-catalog` v1.

## Desenvolvimento

`Instalar-Perfis.ps1` aplica alterações ao driver instalado. `perfis.mjs` implementa o painel e os formatos de backup. `interface.css` contém os estilos. Rode `node --check perfis.mjs` e valide instalação e remoção em uma cópia dos arquivos originais antes de testar no teclado.

Projeto independente. O driver oficial, o firmware e os ativos do fabricante são obtidos à parte. O repositório deve conter apenas os arquivos da modificação e sua documentação. Exporte perfis pessoais para um local separado.

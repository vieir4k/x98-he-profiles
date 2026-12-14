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
- **Biblioteca no PC** guarda perfis além dos quatro slots, conforme o espaço local disponível. Importe um JSON, busque pelo nome, exporte uma cópia ou apague o registro local.
- **Copiar para slot** prepara um backup no destino. Se já houver backup ali, a versão anterior entra na biblioteca. Depois de ativar o slot desejado, use **Restaurar** nas opções do slot para enviar os ajustes ao teclado.
- **Remover backup** tira a cópia daquele slot e a guarda na biblioteca. Para liberar espaço no PC, apague a cópia pela biblioteca. As duas ações preservam a configuração já gravada no teclado.
- **Salvar do teclado** captura o slot ativo. Por USB, a opção RGB inclui o efeito ativo e, quando usado, o desenho por tecla da camada ativa. Outras camadas RGB, animações e a camada Fn ficam fora desse arquivo.
- **Fn + F1–F4** pode selecionar os quatro slots quando o modo **Trocar perfis** está configurado e é aceito pelo firmware. O aviso aparece na janela do driver.

Exporte os backups antes de formatar ou limpar os dados do app. O painel aceita perfis individuais v1/v2 e backups de quatro slots v3. A biblioteca também aceita os backups legados v1/v2 e o formato próprio `attack-shark-x98-he-catalog` v1.

## Desenvolvimento

`Instalar-Perfis.ps1` aplica alterações ao driver instalado. `perfis.mjs` implementa o painel, a biblioteca e os formatos de backup. `interface.css` contém os estilos. Rode `node --check perfis.mjs` e valide instalação e remoção em uma cópia dos arquivos originais antes de testar no teclado.

Projeto independente. O driver oficial, o firmware e os ativos do fabricante são obtidos à parte. O repositório deve conter apenas os arquivos da modificação e sua documentação. Exporte perfis pessoais para um local separado.

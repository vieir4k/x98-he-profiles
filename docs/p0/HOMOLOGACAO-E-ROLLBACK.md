# Homologação e rollback da candidata 1.3.0-rc.1

## Pré-condições

- Use o Attack Shark Driver v4 3.1.12 para Windows e o X98 HE identificado pelo driver como 2964. Anote firmware e conexão exibidos em Diagnóstico USB.
- Guarde o backup privado e os arquivos importantes fora da pasta do aplicativo. A cópia integral anterior foi criada com o driver fechado, com hashes verificados. Preserve também os dados gravados depois desse ponto, caso precise restaurar o estado do PC.
- Confira o SHA-256 do executável com o arquivo que o acompanha. O pacote desta candidata tem hash publicado no artefato local e ainda não tem assinatura Authenticode.
- Faça a instalação inicial com o driver fechado pela bandeja. O instalador aceita a base original conferida e a configuração exata 1.2.6 auditada. Uma combinação desconhecida exige recuperação ou reinstalação do driver OEM antes de continuar.

## Rotina de homologação

|Etapa|Ação e saída esperada|Acesso ao teclado|
|---|---|---|
|1 · Inicialização|Abra Configurações e confira 1.3.0-rc.1, driver 3.1.12, reconhecimento e slot indicado. Registre firmware, tempo e mensagem.|Leitura|
|2 · Dados do PC|Abra Perfis e compare nomes, slots, biblioteca, histórico, paleta e macros com a referência. Importe um kit numa cópia de ensaio com dados descartáveis, cancele, repita e confira o destino.|Nenhuma escrita USB|
|3 · Comunidade|Abra Recentes, Populares, Favoritos e Minhas publicações. Confirme identidade do modelo e estado de rede. Abra a revisão de importação e cancele.|Nenhuma escrita USB|
|4 · Diagnóstico|Leia o slot ativo, registre o RGB e quais categorias foram confirmadas. Repita com cabo removido antes de iniciar a leitura. A interface deve conservar o último resultado conhecido e permitir nova leitura.|Leitura|
|5 · Gravação controlada|Com autorização própria, registre primeiro os quatro slots e use uma posição de teste. Confirme o destino, aplique um perfil descartável, reveja cada fase e compare a leitura de retorno. Repita só RGB e verifique as categorias preservadas.|Autorização específica|
|6 · Falhas controladas|Em bancada e após autorizar, interrompa uma gravação descartável em etapas distintas. Reabra o driver. Diagnóstico deve indicar fase, resultado e exigir leitura do slot antes de repetir. Trate leitura e recuperação de versão anterior como ações separadas.|Autorização específica e dispositivo de teste|
|7 · Persistência e métricas|Com autorização da etapa anterior, confirme a configuração após fechar/reabrir o app e reiniciar, sem tocar em firmware. Meça abertura, primeira navegação, CPU/RAM e tempo por etapa USB em pelo menos 10 rodadas.|Leitura, salvo a etapa 5|

Pare se o modelo, firmware ou slot divergir, se o backup não puder ser lido ou se o estado do teclado ficar incerto. Use **Conferir por USB** para uma leitura que registra a reconciliação. Ela não restaura o conteúdo anterior sozinha. Use o histórico para revisar e aplicar uma versão anterior somente quando a escrita estiver autorizada.

## Rollback da instalação

1. Saia pela bandeja. Para corrigir uma instalação interrompida, execute a candidata com `--recover "<resources\app>"`. O instalador usa o registro pendente para repor e conferir os arquivos anteriores. Repetir sem transação pendente encerra sem alteração.
2. Para sair de uma instalação concluída, use **Restaurar driver original** no instalador ou `--restore "<resources\app>"`. O instalador valida o conjunto e repõe a interface oficial por transação. Esse passo trata somente os arquivos do programa.
3. Para voltar exatamente à interface 1.2.6, reinstale a modificação a partir da cópia **projeto** no ponto de restauração local. Execute seu **Instalar-Perfis.ps1** com `-AppRoot "<resources\app>"` depois de restaurar a interface oficial. Confira o número da versão e os 14 hashes da referência. A pasta **driver** da cópia local é também uma referência integral para diagnóstico ou recuperação offline.
4. Se desejar restaurar os dados do PC, primeiro preserve o conteúdo mais recente. Feche o app e recupere **dados-app** e **iot_db** usando a cópia integral do mesmo ponto. A saída de uma versão não exige sobrescrever esses dados. O backup JSON privado também pode ser importado pela tela de Perfis, respeitando as categorias que o formato contempla.
5. Use a instalação original do fabricante se os hashes não reconhecerem a pasta. Os diretórios de histórico do instalador são locais e podem identificar a última tentativa. Preserve-os até concluir a recuperação.

A restauração do programa, a recuperação dos dados do PC e qualquer escrita no teclado têm efeitos distintos. A homologação cobre os dois primeiros em cópia isolada. Para conteúdo do teclado, conserve o histórico e consulte o slot ativo por USB antes de decidir sobre a próxima gravação.

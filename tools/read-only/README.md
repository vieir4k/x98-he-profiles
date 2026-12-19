# Homologação do desktop com captura somente leitura

O coletor Win32 e o desktop usam transportes separados. A primeira captura exige o driver e o auxiliar fechados. Depois, a janela da cópia pode permanecer aberta durante uma nova captura, desde que seus processos estejam na caixa Sandboxie validada e o auxiliar esteja fechado. O intermediário entrega a captura ao cliente OEM local e recusa operações de escrita. A cópia retém o executável, o processo principal e os leitores do fabricante. O ponto de conexão com o auxiliar é substituído apenas na cópia.

## Executar em bancada

1. Rode `pwsh ./tools/read-only/Capture.ps1 -OutputPath <fixture>` para criar uma captura sintética. O coletor verifica o plano, os limites, os campos do relatório e as falhas simuladas. Execute também `node tests/read-only-desktop.cjs`.
2. Use `node ./tools/read-only/stage.mjs <copia> <fixture>` com uma cópia descartável cujo nome termine em `x98-read-only-synthetic`. O script confere o SHA-256 do bundle antes de alterar sua integração. Rode a cópia no Sandboxie usando o lançador de homologação e habilite a verificação de ausência do auxiliar OEM. A janela sinaliza que os dados são simulados.
3. Para a captura autorizada, feche o driver e o auxiliar e execute `pwsh ./tools/read-only/Capture.ps1 -ReadPhysical -OutputPath <captura-privada>`. O coletor exige a coleção do X98 HE 3151:5029 V502, confirma identidade 2964, recusa eco e divergências e confere o slot ativo em três pontos. O plano completo tem 319 consultas fixas, cada uma construída pelo próprio coletor. O Windows transporta uma pergunta por `HidD_SetFeature` e devolve a resposta por `HidD_GetFeature`. [API HID do Windows](https://learn.microsoft.com/en-us/windows-hardware/drivers/ddi/hidsdi/nf-hidsdi-hidd_setfeature)
4. Prepare uma segunda cópia `x98-read-only-physical` com a captura. Ao iniciá-la sob bloqueio, confira o arquivo virtualizado `resources/app/x98-read-only-evidence.json`. Ele registra a identidade, as matrizes dos quatro slots, atuação, soltura, Rapid Trigger e parâmetros RGB do slot ativo. O registro mostra o identificador do renderer, a revisão lida e as solicitações recusadas pelo intermediário.

5. Com essa janela aberta, execute a captura autorizada no PowerShell fora da caixa. Informe o registro da sonda que confirmou as 48 recusas, a lista de interfaces verificada naquela sessão e um arquivo de saída privado novo:

   ```powershell
   ./tools/read-only/Refresh.ps1 -Copy <copia> -BlockEvidence <evidencia> -InterfaceList <interfaces> -OutputPath <captura-nova>
   ```

   O coletor verifica as regras do Sandboxie, as interfaces atuais e os processos da cópia antes de abrir o teclado. Durante as 319 consultas fixas ele revalida o isolamento do desktop e a ausência do auxiliar. O publicador entrega o arquivo completo de uma vez. A interface detecta a nova revisão e reconfere os dados sem reiniciar. **Verificar nova captura** consulta o arquivo local e não chama HID. O botão e o monitor usam a mesma leitura do arquivo.

O parâmetro `-CompleteSnapCapture` aceita a captura de bancada anterior com 315 consultas e adiciona a tabela Snap Tap em um lote fixo de 13 consultas. Ele verifica novamente identidade, slot e páginas de modo antes de unir os dados. O plano completo já inclui essa tabela.

A captura fica no PC fora do Git. As respostas incluem os mapeamentos dos quatro slots, atuação e Rapid Trigger do slot ativo, modos magnéticos e o efeito e parâmetros básicos de RGB. Cores por tecla, conteúdo de macros, Fn e configurações magnéticas dos demais slots ficam fora do plano. A atualização automática da janela acompanha as capturas publicadas no PC. Cada leitura física requer a execução do coletor autorizado.

## Revisão visual do aplicativo

`auditar-interface.cjs` é um módulo para o Electron de homologação. A função recebe a janela protegida, a pasta da execução e o gravador de JSON do lançador. O módulo exige o fixture sintético, o WebHID bloqueado e a ausência de bridge nativa no renderer. Use duas cópias isoladas, uma com a versão de origem e outra com a versão candidata, para gravar resultados em pastas diferentes. A opção `--x98-audit-interactions` repete as verificações de interação aproveitando o levantamento visual da mesma cópia.

O roteiro captura 23 vistas em quatro tamanhos de janela e grava `auditoria-interface.json`. Esse JSON reúne regiões que extrapolam a largura, controles sem nome detectável, tempos de apresentação no DOM e resultados das verificações de foco, perfil e rascunho. A execução é um teste de interface em modo protegido. A leitura física continua sendo feita pelo coletor separado.

## Curso por tecla no Teste rápido

`pwsh ./tools/read-only/Travel.ps1` executa cenários sintéticos de curso, eco, desconexão, mudança de slot e limites. O parâmetro `-ReadPhysical` inicia uma sessão separada, com o driver e o auxiliar OEM fechados. A sessão usa pedidos fixos de identificação, slot ativo e leitura magnética. O coletor repete os pontos de acionamento e verifica o slot a cada amostra antes de publicar valores. Cada sessão tem limite de 614 consultas e 90 segundos de observação. O modo de transmissão do teclado permanece desativado. [Referência das colunas magnéticas](https://github.com/dniminenn/sharkfin/blob/5402ec2/docs/PROTOCOL.md#magnetic-switches-fw)

Os valores são enviados para a cópia protegida como quadros de curso e acionamento. O Teste rápido usa a matriz física de fábrica para animar as posições a partir do curso reportado, enquanto o som e o destaque representam os eventos de teclado recebidos pela janela. O ponto configurado aparece como referência. Ao fim da sessão, as leituras expiram e o Teste rápido retorna à prévia do editor.

## Ensaio da transmissão usada pela simulação OEM

`pwsh ./tools/read-only/Stream-Travel.ps1` verifica sem USB a sequência temporária e o vínculo com o perfil. A prévia protegida integra `live-travel.mjs` com o observador Raw Input de `Watch-Travel.ps1`. Após um aviso de início, o coordenador exige que o observador confirme a coleção esperada antes de iniciar `Stream-Travel.ps1 -ObservePhysical`. No mesmo handle exclusivo, o coletor faz duas verificações de identidade, lê duas vezes os pontos de acionamento e verifica o slot ao longo da coleta e após parar. Uma sessão completa envia 14 consultas fixas e os dois comandos temporários de controle. [Formato público do relatório](https://github.com/dniminenn/sharkfin/blob/5402ec2/app/src-tauri/src/protocol/hall.rs#L1538-L1570)

O coordenador agrupa as posições em quadros e publica somente o curso e os pontos do slot confirmado. Ao fechar o Teste rápido, parar a sessão, perceber mudança de slot ou perder a coleção de entrada, ele interrompe a entrega de amostras e fecha o pipe do controlador. O controlador tenta desligar a transmissão no mesmo handle, inclusive em exceções. O limite independente é de 120 segundos. Se a desconexão impedir o envio de desligamento, a sessão termina sem confirmação. Perfis, RGB, seleção de slot e firmware seguem bloqueados.

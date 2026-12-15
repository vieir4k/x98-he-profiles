# Revisão de uso do X98 HE

## O que muda na prática

| Tarefa | Caminho | Comportamento |
| --- | --- | --- |
| Ver qual perfil está em uso | Barra superior | Mostra o nome e o slot ativo. Permite trocar de slot ou abrir Gerenciar perfis. |
| Mudar uma tecla | Teclado → Mapeamento | O desenho exibe as teclas selecionadas e mantém o editor original. |
| Ajustar Rapid Trigger | Teclado → Switches magnéticos | As camadas de curso são carregadas ao abrir os switches. Confira o salvamento automático antes de editar. |
| Alterar Fn + F1–F4 | Camada Fn | Ativação inicial só se as quatro teclas estiverem no padrão. O interruptor grava direto por USB e a leitura confere os quatro atalhos. |
| Ajustar o RGB | Iluminação → Efeitos | O seletor usa os efeitos informados pelo dispositivo. Uma velocidade máxima de zero significa que o efeito não oferece ajuste de velocidade. |
| Aplicar cores a teclas | Iluminação → Editar RGB | Os grupos WASD, setas, números e F1–F12 usam a cor atual. Para guardar um efeito estático, use Salvar efeito estático. |
| Reutilizar um efeito | Iluminação → Meus trabalhos | O driver mantém as ações de gravação e remoção. |
| Criar e guardar uma macro | Macros | Termine a gravação e salve antes de sair. O driver interrompe a gravação ao navegar. |
| Usar um arquivo | Perfis → ⋯ → Importar perfil | Importar prepara a cópia no app. Para transferir ao teclado, ative o slot desejado e confirme Salvar no teclado. |
| Guardar o estado atual | Perfis → Backups → Copiar slot ativo para o PC | Use USB para incluir o RGB. Para gravar na memória interna, use Salvar no teclado. |
| Compartilhar ou recuperar | Comunidade e Perfis | A publicação exige conta e confirmação. O backup JSON guarda o RGB. |
| Atualizar ou restaurar | Configurações | As versões ficam à esquerda. A restauração pede confirmação. Atualizações oficiais podem substituir a modificação. |

## Conta, Configurações, Macros, Comunidade e Perfis

O teste local passou pelas oito seções com 30 trocas adicionais de navegação. Todos os destinos foram confirmados, 29 visíveis e um em segundo plano, sem erros não tratados. O menu de idioma abriu e fechou com clique fora. A restauração e o salvamento foram abertos e cancelados. A tela de comunidade mostrou uma única mensagem durante a espera. A paginação foi conferida com uma lista simulada de 365 páginas. A versão mais recente também foi verificada em cópia com 12 arquivos originais restaurados por hash.

O app mostrou a troca de perfil por Fn habilitada após reabrir. Simulações cobriram o padrão, a preservação de atalhos personalizados, a desativação persistente e a recuperação de falha parcial, além da gravação combinada com RGB, do cancelamento e da mudança de slot. Não foram testados envio de senha, atualização de firmware ou gravação de um perfil real nesta revisão.

All 30 additional navigation checks reached the expected section, with one in the background. The language picker closed on outside click. Reset and profile writing were canceled in the app. The community showed one loading message. Pagination used a 365-page fixture. Fn switching remained enabled across restarts. Profile writes and rollback paths were tested with simulated devices. Reinstall and rollback restored 12 original files by hash. Credentials and firmware were left untouched.

## Revisão anterior do carregamento e da interface

Na inicialização com o X98 HE conectado por USB, as capturas mostraram uma única tela até o teclado aparecer. Esc ou Tab dispensam a abertura. Há uma saída após cinco segundos para que a busca de dispositivos continue acessível. Ações posteriores como leitura e restauração mantêm os próprios avisos.

No teste final, a janela visível passou por 30 trocas entre as oito seções. Cada destino foi conferido após 800 ms. A mediana até o segundo quadro foi de 30,5 ms e o máximo foi de 234 ms. Em dez entradas na Iluminação, a mediana passou de 175 ms para 55 ms após retirar os 510 filtros de brilho do desenho e reutilizar o SVG. O máximo final em Iluminação foi de 66 ms. As seis tarefas acima de 50 ms ocorreram em Teclado e Camada Fn, com máximo de 138 ms. Nenhum erro de JavaScript não tratado foi registrado. São medições locais da interface, sem gravações no teclado.

## Validações anteriores

Foram revisadas as oito seções principais, as quatro abas do teclado e as três abas de iluminação disponíveis no equipamento. Foram verificados os atalhos da iluminação e o acesso aos perfis. A confirmação de fábrica foi aberta e cancelada. A revisão não incluiu alteração física das teclas, gravação de RGB, troca de firmware, publicação na comunidade ou um teste de importação com escrita real.

O teste de navegação acionou os botões do app com a janela visível. Em 60 seleções houve 59 trocas, com Iluminação já aberta em uma seleção repetida. As 60 verificações confirmaram a seção esperada. Em Teclado e Fn foram conferidas as áreas de interação, em Iluminação o desenho e a lista de efeitos e em Perfis as quatro linhas. As verificações não medem a conclusão de chamadas remotas nem a resposta USB.

A mediana entre o clique e o segundo quadro da interface foi de 27 ms no conjunto das 59 trocas e 147 ms nas 19 entradas em Iluminação. A tarefa longa mais demorada durou 174 ms. Houve um atraso de 1.571 ms no temporizador perto do encerramento da coleta de CPU. Em uma verificação independente, a primeira abertura de Switches magnéticos ainda gerou uma tarefa de 722 ms. Esses resultados valem para este PC e esta sessão.

Em uma segunda rodada com 30 trocas e sem a coleta de CPU, todas as seções foram confirmadas. O maior atraso do temporizador foi de 178 ms. A mediana até o segundo quadro foi de 23 ms no geral e 139 ms em Iluminação. Nenhuma exceção não tratada foi registrada nas duas rodadas.

A instalação, a reinstalação, a sintaxe dos módulos e a remoção foram testadas em uma cópia. Os oito arquivos originais foram recuperados com os mesmos hashes SHA-256.

## English summary

The review covered eight main sections, four keyboard tabs and three lighting tabs. It verified the lighting shortcuts, profile navigation and cancellation of the factory reset dialog. Device writes, firmware changes and community publishing were outside this test.

All 60 menu checks reached the expected section. One repeated selection resulted in 59 actual transitions. Median time to the second frame was 27 ms overall and 147 ms for Lighting. A timer delay of 1,571 ms occurred near the end of CPU profiling. In a separate check, the first opening of Magnetic switches still took a 722 ms main-thread task. These figures describe UI responsiveness on one PC. They do not verify USB round trips or network requests.

Another 30 transitions without CPU profiling passed with a maximum timer delay of 178 ms. The median second frame arrived after 23 ms overall and 139 ms for Lighting. No uncaught renderer errors were recorded in either run.

A clean installation, repeat installation, syntax checks and removal passed on a copy of the driver. All eight original files matched their SHA-256 checksums after removal.
## Earlier UI and startup check

One screen covered startup through device discovery on USB. The original search remains accessible on timeout or by pressing Escape or Tab. All 30 navigation checks passed with the window visible. Time to the second frame was 30.5 ms at the median and 234 ms at most. Across ten Lighting visits the median fell from 175 ms to 55 ms after removing 510 glow filters and reusing the SVG template. Six long tasks remained on Keyboard and Fn, up to 138 ms. This run measured interface timing on one PC, without writing to the keyboard.


## Medição da revisão atual / Current build measurements

| Medida / Metric | Antes / Before | Depois / After |
| --- | ---: | ---: |
| Switches magnéticos, mediana de 5 entradas / Magnetic Switches, median of 5 entries | 1 285 ms | 83 ms |
| Elementos do diagrama nessa aba / Diagram elements on that tab | 27 758 | 1 338 |
| Navegação lateral, mediana de 30 trocas / Sidebar navigation, median of 30 switches | 35 ms | 21.5 ms |
| Navegação lateral, maior tempo da rodada / Sidebar navigation, longest sample | 325 ms | 154 ms |

Os tempos vão do clique à tela pronta, com duas chamadas de quadro no Electron. Para Switches, cada entrada da amostra foi precedida por uma visita a Perfis e Mapeamento. Os cinco tempos em milissegundos foram 2217, 1231, 1285, 1271 e 1300 antes e 276, 81, 83, 133 e 82 depois. As 30 trocas laterais terminaram nas duas rodadas. No X98 HE conectado por USB, as 102 teclas mantiveram os valores exibidos. O teste da interface não gravou ajustes no teclado.

Timing runs from the click to ready UI with two Electron animation frames. Each of the five Magnetic Switches samples was preceded by a visit to Profiles and Mapping. All 30 sidebar switches completed in both runs. On the connected X98 HE, all 102 keys retained their displayed values. This test measures the interface without writing settings to the keyboard.

`node tests/profiles.cjs` · `node tests/travel.cjs` · `powershell -NoProfile -ExecutionPolicy Bypass -File tests/installer.ps1`

O teste do instalador precisa dos arquivos da versão oficial compatível e roda sobre uma cópia. / The installer test needs the matching official files and runs on a copy.

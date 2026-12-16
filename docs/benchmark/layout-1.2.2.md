# Perfis e backup no X98 HE

**Benchmark de interface · 16 de dezembro de 2026 · Driver v4 3.1.12**

A pergunta mais importante ao salvar um perfil é **onde ele vai ficar?** No X98 HE, o teclado, a cópia no PC, o arquivo externo e a Comunidade têm consequências diferentes. A revisão 1.2.2 organiza a tela por esses destinos e reserva o amarelo de ação para o próximo passo do perfil selecionado.

## A mudança principal

Na tela de referência, a pessoa abria Backups para guardar um arquivo e encontrava três abas, nove comandos e uma explicação sobre os quatro slots. Uma cópia pré-atualização podia acrescentar um décimo comando. A versão de teste mostra **duas escolhas**, informa quantos slots têm cópia e deixa a revisão para o momento da decisão.



| Indicador observável | 1.2.1 | 1.2.2 em teste |
|---|---|---|
| Comandos na abertura de Backup, sem contar fechar ou abas | 9, ou 10 com cópia pré-atualização | 2 |
| Abas dentro de Backup | 3 | 0 |
| Comandos para abrir um pacote de perfis | Dois, dependendo do formato | Um, com detecção automática |
| Como conferir o pacote | Ação separada ou validação ao restaurar | Validação automática e revisão cancelável |
| Quantos slots entrarão no arquivo | Precisa conferir cada perfil | Contagem na abertura e aviso dos ausentes antes de salvar |
| Cliques para exportar o pacote padrão, partindo de Perfis | 3 | 3 |
| Cliques para gravar o perfil ativo, sem pendência | 2 | 2 |

A redução de nove para duas ações é de **78% nas opções visíveis desse painel**. A contagem usa o mesmo cenário com três cópias locais, sem o botão temporário. Nos cliques, excluímos o seletor de arquivos do Windows. A vantagem a validar é a facilidade de escolha. Os testes técnicos não mediram tempo de aprendizagem, satisfação ou taxa de erro de usuários.

## Como os concorrentes resolvem

Comparamos nove referências de teclado e uma referência de periférico para migração. Os links levam à documentação, páginas de produto e notas de versão dos fabricantes. A comparação considera fluxos e hierarquia documentados. Os programas concorrentes não foram instalados nem cronometrados. Cada conclusão de design é uma recomendação para o X98 HE, sujeita às capacidades dele.

| Produto e evidência | Padrão observado | Decisão para o Attack Shark |
|---|---|---|
| [Wooting Wootility](https://wooting.io/wootility/changelogs/5.0.0) · [Recuperação](https://help.wooting.io/article/90-how-to-restore-reset-my-wooting-one-or-wooting-two-flaretech) | Reúne os perfis em uma área, distingue ativos e inativos e mostra atalhos. Uma duplicata pode ficar fora do teclado. | Manter quatro posições fixas à esquerda e uma prévia. Diferenciar o slot em uso das cópias locais. Evitar chamar a biblioteca inteira de backup. |
| [Keychron Launcher HE](https://www.keychron.com/blogs/news/how-to-manage-your-he-profile-on-launcher) | Um menu por perfil oferece renomear, importar e exportar. Um perfil HE cobre um conjunto específico de ajustes. Seleção e modo em uso podem divergir. | Manter o destino visível, usar Mais para ações de um perfil e explicar o alcance do arquivo. Exigir confirmação ao restaurar o slot. |
| [Corsair iCUE](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode) · [Importação seletiva](https://help.corsair.com/hc/en-us/articles/9399098258189-iCUE-How-to-Import-and-export-iCUE-profiles) | Memória física depende dos slots disponíveis. Permite escolher partes do perfil ao transferir. | Separar restaurar no PC de gravar no teclado. Manter Aplicar só RGB na revisão de um perfil compatível. Evitar uma matriz de opções antes de escolher o arquivo. |
| [Logitech G HUB](https://support.logi.com/hc/en-us/articles/360023370953-How-do-I-duplicate-profiles-to-another-game-or-application-in-G-HUB) | O perfil no topo leva à gestão de aplicativos. Duplicar entre aplicativos usa arrastar para o destino. | Preservar o seletor rápido. Comparar ou duplicar com botão e destino nomeado, acessível pelo teclado. |
| [SteelSeries GG](https://support.steelseries.com/hc/en-us/articles/40968043630477-What-are-QuickSet-and-Library-Apps-in-SteelSeries-GG) | Biblioteca de aplicativos e QuickSet cuidam do vínculo entre jogos e configurações. | Tirar automação de Backup. Por aplicativo fica com as opções de teclado. Manter adesão explícita e troca manual. |
| [Razer Huntsman V3 Pro 8KHz](https://www.razer.com/gaming-keyboards/razer-huntsman-v3-pro-8khz) | O próprio teclado permite ajustar, testar e observar o acionamento por indicadores físicos. | Deixar teste ao lado do curso e do Rapid Trigger. Mostrar a tecla em edição e atalhos reais. Evitar prometer o mostrador físico de outro teclado. |
| [HyperX NGENUITY](https://uk.hyperx.com/pages/ngenuity) | Distingue gerações do software e compatibilidade dos dispositivos. | Usar modelo, versão e conexão na hora de explicar uma incompatibilidade. Reservar dados técnicos extensos ao diagnóstico. |
| [NZXT CAM e Function](https://support.nzxt.com/hc/en-us/articles/4414693764891-NZXT-Function-Keyboard-FAQ) | Macros ficam no painel do teclado. O suporte identifica recursos que precisam do aplicativo. | A partir de uma tecla com macro, oferecer acesso à edição. Explicitar quando o driver precisa ficar aberto, sobretudo na troca por aplicativo e no RGB por slot. |
| [VIA](https://www.usevia.app/design) | Separa configuração, teste e preferências. A definição JSON do teclado tem uma área técnica própria. | Tirar Testar teclas de Backup. Ao ler JSON, identificar o conteúdo e explicar se é um perfil ou um conjunto. Nunca presumir compatibilidade pelo sufixo. |
| [Elgato Stream Deck](https://help.elgato.com/hc/en-us/articles/360048424432-Elgato-Stream-Deck-How-to-Back-Up-and-Restore-Profiles) | Referência de migração. Separa backup e restauração, avisa sobre substituição e guarda uma cópia em atualizações. | Usar dois verbos, guardar a recuperação pré-atualização no Histórico e mostrar quais posições locais serão substituídas. |

## O que saiu de Backups

| Na versão anterior | Onde encontrar agora | Motivo |
|---|---|---|
| Guardar cópia do slot ativo no PC | Perfil ativo → Mais → Salvar só no PC | É uma ação de um slot. Salvar no teclado já guarda uma cópia no PC. |
| Exportar backup privado | Backup → Criar backup | É o formato padrão para migrar de computador. |
| Exportar os quatro slots | Criar backup → Compatibilidade com versões antigas | Mantém o formato reduzido sem exigir a escolha de formato de todos. |
| Restaurar backup privado ou arquivados e Importar os quatro slots | Backup → Restaurar de arquivo | Um seletor reconhece o pacote atual, formatos anteriores e o catálogo. |
| Verificar arquivo | Restaurar de arquivo → revisar → Cancelar | A validação ocorre antes de qualquer alteração. O pacote atual verifica a integridade. Os antigos passam pela validação de estrutura. |
| Recuperar cópias anteriores à atualização | Histórico → Versões anteriores | Só aparece quando há um ponto de recuperação. |
| Histórico e Arquivados | Histórico → Versões anteriores ou Arquivados | O primeiro guarda até três versões por slot. O segundo permite escolher outro destino e exportar a biblioteca. |
| Troca por aplicativo | Configurações → Teclado e perfis → Por aplicativo | É uma regra do Windows enquanto o app está aberto. |
| Testar teclas e Diagnóstico USB | Configurações → Teclado e perfis | O indicador USB conserva o acesso direto. Em caso de falha parcial, Conferir por USB continua disponível. |

**O que preservar.** O botão Minhas publicações continua visível para quem acabou de reinstalar o app. Importar continua recebendo um perfil individual. O reset de um slot fica separado da restauração de arquivos e do reset geral. Nenhum formato anterior foi eliminado.



## Revisão do aplicativo inteiro

A análise parte da interface e do código locais. A implementação desta rodada se concentra em Perfis, no acesso às ferramentas em Configurações e na documentação. As próximas propostas são hipóteses de produto para teste. P1 indica o próximo ciclo, P2 indica uma melhoria posterior.

| Área | Diagnóstico visual e de uso | Decisão e critério de aceite |
|---|---|---|
| Navegação e conexão | O seletor rápido troca o perfil. A lista de Perfis abre uma prévia. Seleção visual e estado físico podem parecer iguais. | **Ajustado**. Manter “Em uso” no slot ativo e “Prévia” no detalhe de um inativo. A seleção sozinha não grava. **P1**. Repetir o número do slot ativo nos editores, próximo de Salvar. |
| Perfis | O nome e a tecla de posição são mais informativos que um cabeçalho em caixa alta. A pendência era repetida na linha, no título e no rodapé. | **Ajustado**. Texto em caixa normal, ação amarela conforme o contexto e pendência junto da cópia. **P1**. Testar se “Cópia salva no PC” é confundido com sincronização em tempo real. |
| Arquivos | Havia duas rotas para importar conjuntos e uma ação avulsa para testar um arquivo. | **Implementado**. Um leitor, nomes dos slots e mensagem de alcance. Cancelar ou escolher um arquivo alterado precisa preservar as cópias. |
| Histórico | Datas e botões desativados dificultavam reconhecer a versão certa. | **Ajustado**. Nome, origem, data e hora. Prioridade ao slot ativo. Ver detalhes permite consultar as demais versões. **P1**. Pesquisar arquivados por nome se a lista crescer. |
| Comunidade | Publicar, baixar, importar e recuperar têm destinos distintos. Após formatar, a rota por Minhas publicações é crítica. | **Preservado**. **P1**. Mostrar “Público” junto de Publicar, identificar o autor, a versão e a presença de RGB na revisão. Confirmar que a pessoa sabe se o conteúdo será visível a terceiros. |
| Teclado e Fn | A prévia do teclado é uma boa referência espacial, mas o estado de Fn pode vir do dispositivo enquanto o perfil vem do PC. | **P1**. Distinguir as origens no inspetor e sinalizar teclas alteradas com forma e cor. Oferecer pesquisa por nome e foco acessível. |
| Curso e Rapid Trigger | Vários valores em milímetros competem com o teste de acionamento. | **P1**. Alinhar unidade, casas decimais e extremos das barras. Fixar um resumo das teclas selecionadas e mostrar ajustes independentes só quando usados. O gráfico de curso não mede latência. |
| Teclas avançadas | É difícil antecipar o que uma combinação substitui. | **P2**. Mostrar etapas de pressionar e soltar na ordem de execução. Antes de aplicar, listar teclas afetadas e atalhos em conflito. |
| Iluminação | A prévia do perfil é estática. Um ponto colorido único pode sugerir reprodução fiel de uma animação. | **P1**. Identificar “Prévia estática”, camada e alcance. **P2**. Simular apenas efeitos reproduzíveis com fidelidade. [Wootility 5.1](https://wooting.io/wootility/changelogs/5.1.0) permite visualizar efeitos e [iCUE](https://help.corsair.com/hc/en-us/articles/360058862252-How-to-Set-up-Corsair-gaming-keyboards-in-iCUE-4-and-newer) dá nome a zonas. |
| Macros | O usuário precisa conferir sequência e duração antes de executar. | **P2**. Manter Revisar sem reprodução. Alinhar eventos e intervalos em colunas e destacar pausas fora do padrão. A ação principal deve deixar claro se salva ou executa. |
| Configurações e atualização | Misturar versões, diagnóstico, automação e reset torna o alcance de cada clique incerto. | **Ajustado**. Grupo Teclado e perfis, separado do reset geral. **P1**. Exibir a data da última cópia pré-atualização, distinguindo-a de um arquivo externo. |
| Conta e privacidade | Entrar na conta pode parecer suficiente para recuperar perfis privados. | **P1**. Identificar as publicações como públicas. Deixar claro que cópias locais exigem um arquivo externo para sobreviver à formatação. |
| Erros e recuperação | Uma falha de leitura e uma gravação parcial pedem respostas diferentes. | **P1**. Começar pela ação segura, incluir o slot, oferecer detalhes técnicos sob demanda. Preservar o bloqueio de nova gravação até a conferência exigida. |

## Fluxos que precisam continuar simples

1. **Salvar ajustes de jogo**. Selecione o perfil em uso, clique em Salvar no teclado e confirme o destino. Uma cópia fica no PC. Não é preciso abrir Backup.
2. **Preparar uma formatação**. Abra Backup e confira a contagem. Se faltar um slot que você usa, ative-o e use Mais → Salvar só no PC. Crie o backup e guarde o arquivo fora do PC.
3. **Recuperar um arquivo**. Abra Restaurar de arquivo. Confira os nomes, os slots vazios e o alcance antes de Restaurar no PC. A aplicação no teclado continua separada por slot.
4. **Recuperar uma publicação**. Entre na mesma conta, ative o destino por USB e abra Minhas publicações → Usar no slot ativo. Confira o destino e as mudanças de RGB. A publicação precisa estar disponível.
5. **Desfazer uma gravação**. Abra Histórico. No slot original ativo por USB, use Revisar e recuperar. Para reaproveitar uma cópia arquivada, selecione o destino e abra Histórico → Arquivados.
6. **Voltar ao padrão de apenas um slot**. Use Mais → Restaurar padrões do slot. Confira a luz prevista. Sem referência compatível, o driver usa os padrões locais e o primeiro efeito reconhecido. Restaurar teclado em Configurações tem alcance global.

**Limites dos arquivos.** O pacote padrão guarda as cópias disponíveis, histórico, arquivados, zonas e paleta. Um slot sem cópia fica vazio. Versões importadas ficam em Arquivados. O arquivo pode conter macros e não tem criptografia. Não inclui credenciais, regras de aplicativo, camada Fn, todas as pinturas RGB ou animações. O resumo de integridade ajuda a detectar alterações no conteúdo e não autentica o autor.

## Verificação e próximos testes

- **Ambiente**. Cópia separada dos arquivos do driver 3.1.12, Chrome com interface simulada, perfis fictícios e respostas USB simuladas. Foram comparadas capturas da mesma situação nas duas versões. O app instalado permaneceu em 1.2.1.
- **Fluxos**. Criação, leitura, cancelamento, arquivo adulterado, biblioteca anterior nas versões 1 a 3, arquivados, cópias pendentes, backup vazio, ponto pré-atualização, leitura local e seleção de slot. Conferência de instalação e reversão em pasta temporária.
- **Acessibilidade**. Enter, Esc, retorno do foco, menus por teclado, redução de movimento e toque simulado. Larguras de 360 a 1360 px. O diálogo de Backup foi verificado em retrato e paisagem. Não houve ensaio com leitor de tela nem com tela tátil física.
- **Fora da validação**. Gravações reais por USB, reset físico, publicação na internet, rotina de troca em aplicativos reais e pesquisa com usuários. A validação de interface cobre os componentes em teste, sem reproduzir integralmente a janela Electron.

### Revisão técnica

Aplicação das [diretrizes de interface da Vercel](https://raw.githubusercontent.com/vercel-labs/web-interface-guidelines/main/command.md) ao trecho alterado, com foco em nomes acessíveis, navegação, confirmação, contraste, foco visível e conteúdo em janelas estreitas.

- `perfis.mjs:563` · O fechamento ganhou nome acessível. As duas linhas de ação são botões nativos com ícones decorativos.
- `perfis.mjs:1267` · A confirmação identifica o alcance local. A análise do arquivo e a confirmação ocorrem antes de substituir os dados.
- `perfis.mjs:1346` · A janela muda de título e ações de acordo com o acesso por Backup ou Histórico.
- `interface.css:1956` · Rolagem contida no diálogo, foco visível, ações acessíveis por toque e texto com quebra em janelas estreitas.
- `Instalar-Perfis.ps1:866` · Atalhos de diagnóstico, teste e automação agrupados nas configurações.
- `interface.css:787` · O detector sinalizou uma borda inferior grossa na prévia de iluminação já existente. Ela representa a espessura do teclado. Ficou fora da mudança de Backup.

### Como validar com pessoas

Aplicar o mesmo roteiro em ordem alternada nas duas versões. Recrutar pessoas que já usam perfis e pessoas que nunca criaram um. Usar dados descartáveis e dispositivo simulado. Primeiro observar sem orientar, depois perguntar onde os dados ficaram. As metas abaixo são propostas, sem resultados de pesquisa ainda.

| Tarefa sem pista de navegação | Observar | Meta para uma rodada com cinco pessoas |
|---|---|---|
| Salve o que ajustou e continue jogando | A primeira ação, o destino e se abriu Backup sem necessidade | 5 de 5 identificam o slot e concluem sem abrir Backup |
| Você vai formatar o PC. Leve seus perfis | Se detecta um slot sem cópia e escolhe uma pasta externa | Pelo menos 4 de 5 identificam a lacuna |
| Veja o conteúdo de um arquivo sem restaurar | Se prevê a etapa de confirmação e consegue cancelar | 5 de 5 saem sem alterar o PC ou teclado |
| Recupere o perfil de jogo anterior | Tempo, retornos e confusão entre versões e arquivo externo | Pelo menos 4 de 5 encontram Histórico sem ajuda |
| Recupere uma publicação após reinstalar | Se distingue a conta, o PC e o slot ativo | Nenhuma publicação acidental nem gravação no slot errado |

Se alguém confundir Restaurar no PC com gravar no teclado, rever o texto e o destino antes de ampliar os recursos. Se o problema for achar o Histórico, testar sua posição junto da cópia local. Registrar tempo mediano, escolhas iniciais, retornos e erros por tarefa separadamente.

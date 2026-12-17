# Attack Shark X98 HE · Guia da versão 1.2.1

A modificação foi instalada sobre o Driver v4 3.1.12 no Windows. Em **Configurações**, procure **X98 HE Profiles** para conferir a versão. O firmware do teclado não foi atualizado.

## O que fazer primeiro

1. Em **Perfis → Backups → Cópias**, use **Exportar backup privado**.
2. Escolha uma pasta externa ao computador se pretende formatá-lo. Use **Verificar arquivo** para conferir o JSON. A verificação testa a leitura e a integridade do pacote. Ela não grava no teclado.
3. Abra **Perfis → Mais → Duplicar ou comparar slots** em uma posição com cópia no PC. Compare os ajustes ou duplique para outro slot. A duplicação prepara uma cópia local e preserva o perfil original.
4. Use **Ativar perfil** para mudar de slot. Use **Aplicar no teclado** para substituir seus ajustes por uma cópia pendente, depois de conferir o destino.

O backup privado é um JSON local sem criptografia. Pode conter macros. Ele inclui cópias existentes dos quatro slots, versões anteriores, arquivados, zonas e paleta. Um slot sem cópia continua vazio no arquivo. Para guardar seu estado antes da exportação, ative-o e escolha **Backups → Cópias → Guardar cópia do slot ativo no PC**. O arquivo não inclui senha, conta, camada Fn, regras automáticas, todas as pinturas ou animações.

## Recuperar após formatar o PC

- **Arquivo particular** — use **Perfis → Backups → Cópias → Restaurar backup privado ou arquivados**. A restauração prepara os dados no PC. As versões anteriores importadas ficam em **Arquivados**. Ative cada destino e revise a gravação. O catálogo antigo de arquivados também é aceito.
- **Comunidade** — entre na mesma conta, conecte o teclado por USB, ative o destino e abra **Minhas publicações → Usar no slot ativo**. A publicação precisa continuar disponível. Outras pessoas podem vê-la.
- **Só as cores** — na revisão de uma cópia com iluminação, escolha **Aplicar só RGB**. É necessária a leitura do RGB atual por USB. Teclas, curso, Rapid Trigger e taxa são preservados. Se já havia uma cópia pendente, ela continua disponível para aplicação completa.

## Restaurar um slot

Em **Perfis**, ative o slot desejado por USB e escolha **Mais → Restaurar padrões do slot**. Confira o número do slot antes de confirmar. O nome volta a **Perfil 1**, **Perfil 2**, **Perfil 3** ou **Perfil 4**. O histórico guarda a configuração anterior e a cópia do PC fica nos arquivados.

A restauração repõe as quatro camadas, desativa o Rapid Trigger e os modos avançados e restaura o acionamento, as zonas mortas e a luz. Preserva os outros slots, a camada Fn, a taxa USB e as pinturas compartilhadas.

Se houver leituras de fábrica conferidas para o mesmo firmware, o painel prioriza essas referências compatíveis. Sem elas, usa os valores do driver e o primeiro efeito, **Onda multicolorida** com brilho 4 e velocidade 2. Esse efeito pode diferir do original do firmware. A confirmação indica o que será aplicado. Se o primeiro efeito for desconhecido, o painel preserva o RGB. Não é necessário resetar o teclado inteiro.

A verificação compara as 102 teclas físicas. As 26 posições sem tecla da tabela USB ficam fora da comparação. Uma falha real de gravação ainda exige conferência.

O comando de **Configurações → Restaurar teclado** afeta o teclado inteiro. A cópia de segurança interna não substitui o arquivo externo. Se houver falha parcial, abra **Diagnóstico USB → Ler slot ativo** antes de tentar de novo.

## Recursos para testar

| Recurso | Onde fica | Como funciona |
| --- | --- | --- |
| Teste A/B | Teclado → Switches magnéticos → Curso das teclas → Teste rápido | Selecione A ou B e pressione teclas na área em foco. O teste conta pressões, solturas e simultaneidade. Fechar descarta os resultados. |
| Mapa de uso | Dentro de Teste rápido | Mostra contagens da rodada. Não registra um histórico do que foi digitado. |
| Gráfico | Teste rápido → Iniciar gráfico de curso | Usa o sinal magnético do driver por USB. Não mede latência nem identifica a tecla que originou o sinal. Depende do firmware. |
| Zonas e cores | Iluminação → Editar RGB → Zonas e paleta | Escolha um jogo, ajuste as teclas e dê nome à zona. Use uma cor hexadecimal ou a paleta. Pintar modifica a prévia. Confira antes de gravar na camada. |
| Inspeção | Perfis → Mais → Inspecionar teclas e Fn | Pesquisa os ajustes da cópia local. A coluna Fn vem da camada atual. |
| Atalhos Fn | Camada Fn → Ver Fn + F1–F4 | Consulte os atalhos antes de mudar a atribuição. Alterar os quatro atalhos exige confirmação. |
| Macros | Macros → Revisar | Mostra eventos e tempo de pausas sem executar a macro. O rascunho fica na sessão do dispositivo e da conta. Use Salvar para manter a macro. |
| Diagnóstico | Configurações → Diagnóstico USB | Mostra versão, conexão, slot e resultado das etapas. Também pode ser aberto pelo indicador USB. |

## Alternância por programa

Em **Configurações → Por aplicativo**, informe nomes como `editor.exe` e `jogo.exe` no slot correspondente. Separe nomes por vírgulas. Um executável pode estar em apenas um slot.

O recurso começa **desligado**. Ao ativá-lo, o app utiliza um processo auxiliar local do Windows PowerShell para consultar o nome do programa em foco. Não usa o título da janela, não salva histórico de atividade e não envia essa lista para a Comunidade. Requer Windows, USB e o driver aberto. Políticas locais podem impedir o funcionamento. A troca manual pausa a regra. O retorno ao programa sem regra recupera o slot anterior. Para desligar, use **Pausar** ou **Salvar desligado**.

## Limites da validação

A inicialização do driver foi conferida com o X98 HE conectado. A comparação de cópias, a recuperação, o reset, as gravações USB e RGB, os eventos de curso e a alternância automática foram testados com dados ou dispositivos simulados. O cadastro, o envio público, a atualização de firmware e os resets reais ficaram fora dos testes. Nenhuma configuração foi publicada pela atualização. Não há serviço de nuvem privada nesta versão.

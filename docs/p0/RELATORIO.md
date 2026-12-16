# Relatório P0 · X98 HE Control Center 1.3.0-rc.1

Candidata local da branch **x98/p0-reliability**, construída sobre a árvore da 1.2.6. O driver alvo é o Attack Shark Driver v4 3.1.12 para Windows e o teclado de referência é o X98 HE, ID 2964.

## Entregas e evidências

|Item|Implementação frente à 1.2.6|Evidência|
|---|---|---|
|P0-01 · Backups|O kit preserva as chaves e formatos existentes. Antes de modificar slots, catálogo e paleta, grava os valores anteriores num registro no mesmo armazenamento. A remoção do registro confirma a transação. Se houver interrupção, a próxima abertura devolve as chaves ao estado anterior antes de apresentar a UI. A comparação canônica elimina duplicações, inclusive na segunda importação do mesmo kit.|Falha em cada escrita, falha ao recuperar, reinício simulado e repetição. Kit privado de referência validado e restaurado duas vezes em memória, sem repetir itens. Formatos legados continuam cobertos pela suíte.|
|P0-02 · Release|Release.psd1 define versão, canal, compatibilidade e compilador. Build com Roslyn fixado por versão e SHA-256, entradas normalizadas, nome interno estável, mapeamento de caminhos e saída determinística. O EXE contém os hashes do payload e o setup usa o Windows PowerShell com módulos próprios.|Dois builds locais do EXE com SHA-256 idêntico. Instalação limpa, reinstalação, atualização isolada da 1.2.6, retorno ao estado original e reexecução cruzada pelo script.|
|P0-03 · Contrato OEM|Conjunto fechado de 14 caminhos. Conferência da versão do OEM quando disponível, hashes originais, reconhecimento da 1.2.6 auditada e da candidata gerada, marcadores de integração e validação depois de cada gravação. Mutex por pasta de destino e registro em disco publicado antes da primeira substituição. A remoção usa a mesma transação.|Instalação sobre base alterada rejeitada, sem modificar a cópia. Falha depois do primeiro arquivo e recuperação do estado em disco após suposta interrupção. Conferência dos 12 originais depois de remover.|
|P0-04 · Comunidade|Fixtures reproduzem envelope do cliente, paginação, metadados do binário e payload comprimido, sem conteúdo pessoal. O filtro e a aplicação usam o mesmo decodificador limitado. O tratamento da lista mantém resultados que puderam ser verificados.|Testes de público e conta, modelo incorreto, item indisponível, sessão expirada, resposta fora de ordem, raw deflate/zlib/gzip/JSON e limite inflado. A tabela do driver exibiu as linhas esperadas para Recentes e Populares com fixture sanitizada.|
|P0-05 · Gravação|Inicia comprovante antes da escrita pelo fluxo de Perfis. Guarda identificação da tentativa, slot, fase, duração e resultado. Distingue camada aceita de leitura confirmada, resultado parcial, ausência de confirmação e falha somente na cópia do PC. Um comprovante pendente bloqueia nova escrita no painel mesmo depois de reiniciar. Diagnóstico permite conferir por leitura conforme as categorias esperadas.|Falha antes de escrever, perda de USB em mock, confirmação parcial, ausência de RGB/taxa na leitura, persistência do bloqueio, erro de quota na cópia e retentativa após conferência.|

## Arquivos modificados a partir da árvore auditada

|Arquivo|Motivo|
|---|---|
|perfis.mjs|Registro de restauração das cópias, importação idempotente, comprovantes e conferência em Diagnóstico USB.|
|Instalar-Perfis.ps1|Contrato dos alvos e da base OEM, integração de boot, decodificação compartilhada e progresso de confirmação das subcamadas.|
|Driver-Transaction.ps1|Escritas por arquivo, cópias recuperáveis, diário da transação do instalador e retorno verificado após erro/interrupção.|
|Release.psd1, .gitattributes e setup/Build-Setup.ps1|Identidade de release, terminações de linha para o pacote, ferramenta de build e hashes reproduzíveis.|
|setup/Setup.cs|Recursos adicionais, PowerShell isolado do ambiente do pai e opção CLI de recuperação.|
|tests/backups.cjs, tests/community.cjs, tests/lighting.cjs e tests/profiles.cjs|Atualização dos testes existentes para montar as rotinas já movidas e verificar efeitos reais no armazenamento simulado.|
|tests/persistence-receipts.cjs, tests/community-contract.cjs, tests/helpers/community-fixture.cjs e tests/driver-transaction.ps1|Regressões específicas para os cinco itens, incluindo perda de conexão simulada, quota, isolamento da sessão e rollback do instalador.|
|.github/workflows/p0-checks.yml|Proposta executável de CI no Windows com testes independentes do OEM e reprodutibilidade do build.|
|docs/p0/|Relatório, homologação, rollback e atualização do roadmap.|

## Desempenho e regressão

Nas duas versões, foram feitas 30 seleções de prévia e 30 reconstruções de SVG com a mesma fixture 1360 × 745 em Chrome headless. Os tempos incluem duas oportunidades de quadro. P95 usa o 29º valor ordenado.

|Operação|1.2.6 mediana / P95 / máximo|1.3.0-rc.1 mediana / P95 / máximo|
|---|---:|---:|
|Selecionar prévia de slot|13,65 / 197,6 / 370,1 ms|12,85 / 94,5 / 379,0 ms|
|Redesenhar diagrama RGB|12,25 / 14,5 / 15,0 ms|8,50 / 13,6 / 14,7 ms|

Não houve aumento sustentado na amostra pequena. O máximo de seleção aumentou 8,9 ms e o primeiro acesso continua variável. Os dois CSV acompanham a candidata. Tempo físico USB, CPU do Electron em bandeja, memória e inicialização com o teclado conectado dependem da homologação.

Passaram as 12 suítes JavaScript (contagem por descoberta em 16/12/2026), o teste de transação do instalador e o teste integral de instalação via EXE numa cópia do driver. Os roteiros de browser também exercitaram Perfis, toque, movimento reduzido, backup vazio, reset simulado de slot, A/B magnético, revisão de macros, RGB individual e a tabela da Comunidade.

## Riscos que permanecem

- A transação local reserva espaço para os dados anteriores antes de iniciar. Um backup grande em armazenamento cheio pode ser recusado com os dados atuais preservados. A resistência a desligamento abrupto depende da persistência oferecida pelo Electron e pelo Windows.
- O patch continua integrado a uma revisão específica do JavaScript OEM. A candidata aceita o conjunto original 3.1.12, a 1.2.6 auditada e sua própria versão. Builds OEM desconhecidos exigem novo contrato, em vez de tentar aplicar o patch parcialmente.
- O comprovante cobre as operações de aplicação, RGB seletivo e restauração de slot em **Perfis**. Os editores nativos do fabricante têm caminhos próprios. RGB indisponível, confirmação de matriz incompleta ou troca física durante a operação mantêm a homologação necessária.
- A compilação idêntica foi demonstrada no mesmo Windows. O workflow rodou verde em runner Windows limpo do GitHub nos 7 commits da branch, incluindo duas compilações do instalador com SHA-256 idêntico (run do HEAD b518d02: actions/runs/49910036033). Assinatura do EXE ainda precisa ser avaliada. O CI público usa apenas dados sanitizados. O teste completo requer uma cópia OEM autorizada e local.
- A candidata foi gerada e testada em cópias isoladas. A candidata foi instalada no PC e conferida arquivo a arquivo, mas com a build anterior à correção do PowerShell 5.1; a 1.2.6 continua a referência de retorno. O backup privado, o snapshot de dados e os binários OEM ficam fora do checkout e dos artefatos de distribuição.

Veja o [procedimento de homologação e rollback](HOMOLOGACAO-E-ROLLBACK.md) e o [roadmap atualizado](ROADMAP.md).

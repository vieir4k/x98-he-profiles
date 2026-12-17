# Handoff para o Codex — homologação P0 (X98 HE Profiles 1.3.0-rc.1)

> Documento de passagem preparado pelo Timão em 16/12/2026, a pedido do Keven.
> Objetivo: o Codex assume no PC Windows as etapas que exigem hardware, sem repetir o que já foi validado e sem reabrir decisões fechadas.

## Estado exato

- Repositório: `vieir4k/x98-he-profiles`
- Branch: `x98/p0-reliability` · HEAD de referência: `b518d02` (16/12/2026 18:32 -03)
- PR #1 aberto em **rascunho** contra `main` (main = v1.1.0; tag v1.1.1 fora da main)
- Candidata: **1.3.0-rc.1** (`Release.psd1`), construída sobre a árvore local 1.2.6
- Alvo: Attack Shark Driver v4 **3.1.12**, X98 HE ID interno **2964**, firmware USB V502
- P0-01 a P0-05 implementados. P1–P3 fora desta rodada. Nenhuma mudança de firmware.

## Já validado — não repetir sem motivo

1. Leitura física: identidade 2964/V502, 16 matrizes dos 4 slots em duas passagens coincidentes, HE/RGB do slot ativo em duas leituras coincidentes.
2. Inicialização protegida (Electron isolado, zero WebHID, zero HID), bloqueio do auxiliar nativo em AppContainer (48 recusas/12 interfaces), desktop em Sandboxie com USB bloqueado e desktop com intermediário somente leitura reconhecendo o teclado a partir de captura real, escritas recusadas.
3. Instalação/reinstalação/remoção/retorno à 1.2.6 em cópia; candidata instalada no PC conferida arquivo a arquivo — **mas com a build anterior à correção do PowerShell 5.1** (ver pendência 1).
4. CI do GitHub verde nos 7 commits da branch. Run do HEAD: https://github.com/vieir4k/x98-he-profiles/actions/runs/49910036033 — runner Windows limpo, suítes JS, rollback sintético em pwsh e Windows PowerShell 5.1, plano HID somente leitura e **duas compilações do instalador com SHA-256 idêntico** (fecha "reproduzir em runner limpo" do P0-02).
5. Reverificação independente (Timão, 16/12/2026, fora do PC): 12/12 suítes `tests/*.cjs` por descoberta, sintaxe de todo JS/MJS, links internos de Markdown íntegros, sem TODO/FIXME e sem segredos aparentes no diff.

## Pendências no PC — executar nesta ordem

Leitura antes de qualquer gravação. **Gravação física somente com autorização específica e expressa do Keven na sessão.** Parar se modelo, firmware ou slot divergirem, se o backup não puder ser lido ou se o estado do teclado ficar incerto.

### 1. P0-02/P0-03 — Instalar a build corrigida
- Compilar a candidata atual (com a correção de recuperação de arquivos ausentes no Windows PowerShell 5.1), registrar SHA-256.
- Instalar sobre a 1.2.6 com permissões normais, driver fechado pela bandeja; validar a janela do instalador.
- Conferir versão exibida (1.3.0-rc.1), driver 3.1.12, reconhecimento e slot.
- Exercitar retorno à 1.2.6 e reinstalação da candidata. Registrar hashes dos 14 arquivos de referência.

### 2. P0-01 — Reinício durante restauração
- Em perfil de teste com dados descartáveis: iniciar restauração de kit, reiniciar o Electron no meio, reabrir e conferir que as chaves voltaram ao estado anterior antes da UI.
- Conferir comportamento com backup grande / espaço insuficiente (recusa preservando dados atuais).

### 3. P0-04 — Comunidade na sessão real (sem escrita USB)
- Abrir Recentes, Populares, Favoritos e Minhas publicações; conferir identidade do modelo e estado de rede.
- Abrir a revisão de importação de um item e cancelar. Não publicar nada sem autorização do Keven.

### 4. P0-05 — Leitura, erro e retomada
- Ler o slot ativo em Diagnóstico USB; repetir com o cabo removido antes da leitura (último resultado preservado, nova leitura possível).
- Conferir comprovante pendente e bloqueio de nova escrita após reinício do app.

### 5. P0-05 — Gravação descartável (autorização específica do Keven)
- Registrar primeiro os 4 slots (backup JSON fora da pasta do app).
- Num slot de teste: aplicar perfil descartável, revisar cada fase do comprovante, comparar a leitura de retorno; repetir só RGB e verificar categorias preservadas.
- Falhas controladas: interromper gravação descartável em etapas distintas, reabrir, conferir fase/resultado e exigência de leitura antes de repetir. Recuperação de versão anterior é ação separada e também exige autorização.

### 6. Persistência e métricas
- Confirmar configuração após fechar/reabrir e reiniciar o PC (sem tocar firmware).
- Medir abertura, primeira navegação, CPU/RAM e tempo por etapa USB em pelo menos 10 rodadas.

### 7. Assinatura do instalador
- Hoje sem Authenticode. Definir com o Keven: certificado ou distribuição sem assinatura com SHA-256 publicado e aviso no README. Não comprar certificado sem autorização expressa.

## Armadilhas conhecidas

- `setup/Build-Setup.ps1` exige `Channel` no formato `rc.N` — para uma build estável é preciso ajustar a validação e o `Release.psd1` conscientemente, não só trocar o número.
- A unidade física enumera como `3151:5029`, mas a tabela do driver associa o ID 2964 a `3151:5030`. Não mudar regra de compatibilidade sem evidência nova.
- O patch aceita apenas o conjunto OEM 3.1.12 original, a 1.2.6 auditada e a própria candidata; build OEM desconhecido deve ser rejeitado, nunca aplicado parcialmente.
- Comprovantes cobrem o fluxo **Perfis**; editores nativos do fabricante têm caminhos próprios.
- Base OEM, backups privados e resultados locais brutos ficam fora do Git.

## Fechamento da etapa

1. Atualizar `docs/p0/ESTADO-DA-HOMOLOGACAO.md` e `docs/p0/ROADMAP.md` com as evidências de cada pendência (incl. o CI em runner limpo já fechado).
2. Atualizar o corpo do PR #1 (hoje cita 11 suítes; são 12) e tirar do rascunho **somente com autorização do Keven**.
3. Publicar release e merge na `main` **somente com autorização do Keven**.
4. P1 (slot/origem/destino explícitos + inspetor HE) só depois da P0 fechada.

## Revisão independente de código (Timão, 16/12/2026) — achados para o Codex avaliar

Revisão somente leitura do diff da branch, com conferência pontual das linhas citadas. Nenhum achado foi corrigido nesta passagem; decidir correção nesta rodada ou registro como risco aceito, com o Keven.

**Severidade média**
1. **P0-05 — reconciliação não compara valores.** `confirmWriteReceipt` (`perfis.mjs:47`) marca o comprovante como `reconciled` se a leitura contiver `lighting`/`reportRate` quando exigidos; o comprovante não guarda hash/valores esperados, então gravação parcial + leitura bem-sucedida limpa o bloqueio sem detectar divergência de conteúdo.
2. **P0-05 — escritas do patch fora do comprovante.** `syncX98SlotLighting` (RGB automático ao trocar de slot, marca `x98LightingSlots` antes da tentativa e não repete após falha), preset Fn, troca de slot e reset de fábrica gravam sem receipt. O relatório declara o escopo como fluxo Perfis; confirmar se esses caminhos entram no P0-05 ou ficam documentados como fora.
3. **P0-01 — journal corrompido sem saída.** `undoBackupTransaction` (`perfis.mjs:313`) lança em JSON inválido e o boot mostra mensagem permanente, sem quarentena/exportação/descarte assistido. Idem para `slots` corrompido: painel nunca fica pronto e não há exportação dos dados brutos.
4. **P0-03 — upgrade/remoção dependem da pasta de originais.** Se `perfil-x98he-original\` for apagada, nem upgrade nem remoção prosseguem (falha antes de escrever, sem perda de dados), apesar de os hashes do conjunto serem conhecidos. A recuperação documentada pressupõe a pasta intacta.

**Severidade baixa**
5. `verifyX98Magnetic` não confere `snapKey` nem tipo de switch; mapeamento ignora bytes extras além do comprimento esperado.
6. `Driver-Transaction.ps1` acumula diretórios `.stage-*`/`.completed-*`/`.reverted-*` sem teto; `before.json` corrompido trava instalações futuras até limpeza manual.
7. Campos de evidência constantes por construção: `usbRequestsByDesktop: 0` (`tools/read-only/desktop.mjs:9`, nunca incrementado, apesar de o README da ferramenta afirmar que o registro mostra o total), `normalDriverLoaded:false`/`hidQueries:0` (`tools/protected-start/main.cjs`) e `vendorStackObserved:false` (`Start-ProtectedCheck.ps1`). Corrigir a medição ou a afirmação documental.
8. Comunidade baixa o binário inteiro antes do teto de 8 MB do decoder; o teste anti-bomba usa zlib com `maxOutputLength`, que não prova o comportamento do `ui.Inflate` real (pako) com `throw` dentro de `onData`.
9. CHANGELOG salta de v1.1.1 para v1.3.0-rc.1 sem entradas 1.2.x; README não menciona a candidata nem o estado de homologação; nome do asset gerado (`dist/X98-HE-Setup-1.3.0-rc.1.exe`) difere do nome do download no README (`X98-HE-Profiles-Setup.exe`) — reconciliar ao publicar.

**Considerado correto na revisão:** journal com remoção-como-commit e deduplicação canônica (P0-01); compilador fixado e build determinístico (P0-02); conjunto fechado de 14 alvos, mutex e rejeição de reparse points (P0-03); filtro por modelo e paginação anti-loop (P0-04); receipt durável e bloqueio pós-reinício no fluxo Perfis (P0-05); allowlist do cliente somente leitura e guarda de inicialização protegida falhando fechado.

## Retomada no PC

A referência remota recebida foi `1f575ad`. A build corrigida desse commit produziu SHA-256 `A416893C177C6B1C7AC210F164D8519AFC961C44EF6CF0C27AC63D47C0624A33`. Uma cópia isolada da 1.2.6 aceitou a instalação com permissões normais. Remoção, retorno à 1.2.6 e reinstalação passaram com os 14 arquivos conferidos a cada transição. A janela do instalador abriu e apresentou a ação de instalação. A aplicação desse pacote à instalação habitual continua pendente.

A atualização de leitura sem reabrir pediu uma nova captura delimitada. Com as regras USB ativas e o auxiliar fechado, o coletor completou 319 consultas. A mesma instância do renderer passou da revisão 0 à 1 em aproximadamente 23 segundos e conferiu as 16 matrizes dos quatro slots, cinco teclas com Rapid Trigger no slot 1 e os parâmetros do efeito RGB. A simulação anterior também comprovou a troca para valores diferentes no mesmo processo. As evidências brutas permanecem locais. [Procedimento](../../tools/read-only/README.md)

| Achado | Decisão nesta rodada |
|---|---|
| 1. Conteúdo na reconciliação | Corrigir antes de ensaiar gravações, preservando o bloqueio quando o conteúdo esperado divergir. A rodada atual usa só leitura. |
| 2. Cobertura de comprovantes | Manter registrado o escopo atual de Perfis. Antes do ensaio de gravação, avaliar comprovante para RGB automático, Fn, troca de slot e reset, incluindo falhas que hoje não repetem a operação. |
| 3. Estado local corrompido | Corrigir antes da etapa de reinício durante restauração, recuperando ou exportando os dados corrompidos sem descartá-los automaticamente. |
| 4. Originais ausentes | Aceitar a recusa conservadora para este ensaio, que usa a cópia preservada. Retomar recuperação e instruções de reinstalação OEM na validação de distribuição. |
| 5. Campos da verificação magnética | Corrigir a comparação de vínculo Snap Tap e tipo de switch antes de validar gravação com esses campos. O ensaio presente apenas lê a configuração. |
| 6. Retenção do histórico do instalador | Manter os diretórios como evidência durante o P0. Definir limpeza e recuperação de metadados corrompidos antes da distribuição. |
| 7. Evidência de transporte | O novo registro desktop identifica o transporte por captura e registra os perfis recebidos e as recusas. A atividade do auxiliar, a proteção das interfaces e a continuidade do processo são conferidas externamente. Os campos históricos do ensaio de inicialização estática ainda têm o escopo daquele cenário. |
| 8. Limite do download da Comunidade | Verificar a rota e a biblioteca reais na etapa de Comunidade. A revisão de limite de download e descompressão segue aberta. |
| 9. Changelog e nome dos artefatos | Reconciliar na preparação da distribuição, com a candidata ainda em homologação. |

## Continuação na instalação habitual

- O instalador corrigido foi executado na instalação habitual. O código de saída foi zero e os 14 arquivos já correspondiam ao payload da candidata. O snapshot local de segurança foi conferido por arquivo e os 247 arquivos dos dados do app e do banco auxiliar conservaram seus hashes.
- A interrupção de um processo Electron durante a restauração foi reproduzida e recuperada em perfil descartável. Também passaram cancelamento, reaplicação sem duplicações e tratamento de quota simulada. O cenário de registro corrompido permanece aberto.
- Recentes e Populares exibiram sete registros compatíveis em cada consulta pública real. Favoritos, Minhas publicações e o cancelamento da revisão passaram com uma conta simulada. A validação com a conta real permanece aberta.
- O comprovante parcial sobreviveu ao reinício e bloqueou Salvar no teclado antes do transporte. Uma desconexão injetada preservou o estado. O ensaio confirmou que o conteúdo esperado ainda não é comparado ao liberar o bloqueio. O desktop normal e o auxiliar ficaram fechados após a rodada. Não houve novas consultas HID ou gravações físicas.

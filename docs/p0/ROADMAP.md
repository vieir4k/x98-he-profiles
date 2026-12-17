# Roadmap depois da candidata P0

Os itens P0-01 a P0-05 estão implementados na branch publicada **x98/p0-reliability** (PR #1 em rascunho) e aguardam homologação. Este documento atualiza o estado da auditoria sem introduzir funcionalidades P1–P3.

|ID|Candidata|Critério restante para release|
|---|---|---|
|P0-01 · Integridade |Restauração transacional, deduplicação e retomada após interrupção e quota simulada. Registros corrompidos podem ser exportados para recuperação assistida.|A exportação preserva os dados brutos. A reconstrução de um registro corrompido depende da análise do backup e do estado salvo.|
|P0-02 · Distribuição|Build reproduzível no Windows local e no runner limpo. Instalação e rollback conferidos com os 14 arquivos do contrato.|Definir titular e certificado antes de distribuir um instalador assinado.|
|P0-03 · Integração|Hashes do OEM e dos conjuntos conhecidos, verificação de origem, recuperação e retorno à 1.2.6 em cópia. A correção da taxa USB está instalada.|Guardar a pasta de originais e o ponto de restauração. A exportação de recuperação foi ensaiada separadamente.|
|P0-04 · Comunidade|Catálogo e conta real conferidos, incluindo Favoritos, Minhas publicações e cancelamento da revisão de importação.|Validar limite durante a transferência do binário.|
|P0-05 · Comprovantes USB|Comprovante parcial, recuperação após reinício, alteração e restauração físicas autorizadas no slot 4. Mapeamento, HE, efeito RGB e retorno ao slot anterior verificados. As rotas dos editores OEM foram auditadas e os comandos representativos bloqueados no intermediário.|Taxa configurada continua sem confirmação no V502. Conteúdo de macros e caminhos de gravação dos editores OEM permanecem fora da homologação física. [Cobertura](COBERTURA-DE-GRAVACAO.md).|

**Ordem de homologação.** Build em ambiente limpo já reproduzida no CI. Testar a abertura do aplicativo com o hardware e então validar leituras antes de qualquer gravação. Roteiro completo em [HANDOFF-CODEX.md](HANDOFF-CODEX.md). Depois da homologação, publicar a candidata apenas se o mantenedor autorizar. A eventual versão estável deve carregar o mesmo conjunto de testes e o procedimento de recuperação.

**P1 aguarda o mantenedor.** A prioridade seguinte é tornar explícitos slot, origem e destino, e então consolidar o inspetor HE. P2 e P3 seguem no roteiro da auditoria. Nenhuma mudança de firmware integra este roadmap.

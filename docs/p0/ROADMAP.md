# Roadmap depois da candidata P0

Os itens P0-01 a P0-05 estão implementados na branch publicada **x98/p0-reliability** (PR #1 em rascunho) e aguardam homologação. Este documento atualiza o estado da auditoria sem introduzir funcionalidades P1–P3.

|ID|Candidata|Critério restante para release|
|---|---|---|
|P0-01 · Integridade |Restauração com registro recuperável, confirmação única e deduplicação. Compatibilidade confirmada com kit privado e formatos legados em memória.|Validar reinício do Electron durante a restauração em perfil de teste e conferir o espaço necessário para um backup grande.|
|P0-02 · Distribuição|Versão unificada, compilador fixado, duas compilações idênticas no Windows local, instalador candidato e checksum.|Runner limpo reproduzido no CI (verde nos 7 commits, builds idênticos). Restam validar a janela do instalador na build corrigida e estabelecer política de assinatura.|
|P0-03 · Integração|Hashes de origem, conjunto conhecido, verificação de alvos e recuperação em disco. Simulação após troca parcial de arquivos.|Rodar instalação e recuperação na combinação do usuário com permissões normais e validar retorno à 1.2.6.|
|P0-04 · Comunidade|Teste por contrato de resposta do catálogo, dados sanitizados, troca de aba/sessão, falha parcial e limites na descompressão.|Conferir catálogo público e conta de teste na sessão real com o X98 HE.|
|P0-05 · Comprovantes USB|Comprovante durável, conferências por fase e bloqueio para resultado desconhecido ou parcial no fluxo Perfis.|Testar leitura e retomar após reinício, limites de erro em firmware e gravação descartável expressamente autorizada.|

**Ordem de homologação.** Build em ambiente limpo já reproduzida no CI. Testar a abertura do aplicativo com o hardware e então validar leituras antes de qualquer gravação. Roteiro completo em [HANDOFF-CODEX.md](HANDOFF-CODEX.md). Depois da homologação, publicar a candidata apenas se o mantenedor autorizar. A eventual versão estável deve carregar o mesmo conjunto de testes e o procedimento de recuperação.

**P1 permanece planejado.** A prioridade seguinte é tornar explícitos slot, origem e destino, e então consolidar o inspetor HE. **P2 e P3 permanecem no backlog** da auditoria até que a persistência e a matriz física estejam confirmadas. Nenhuma mudança de firmware integra este roadmap.

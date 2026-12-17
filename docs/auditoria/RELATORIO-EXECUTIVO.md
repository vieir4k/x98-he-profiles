# Relatório executivo · X98 HE Control Center

> **Direção atual.** O mantenedor escolheu manter o layout existente em 17 de dezembro de 2026. O redesign apresentado neste relatório é histórico. Consulte o [roadmap atualizado](ROADMAP.md#p1--desempenho-e-confiabilidade-com-o-layout-atual).

## Nível atual

O app é uma **candidata funcional homologada no escopo P0 para o X98 HE**, com instalação reversível, dados locais preservados, backups transacionais, histórico, Comunidade e comprovantes no fluxo de Perfis. Há evidência física de identificação do V502, leitura das matrizes dos quatro slots, leitura de atuação, soltura, Rapid Trigger e efeito RGB do slot ativo, além de aplicação e restauração controladas de mapeamento, HE e RGB. A cobertura ainda é desigual entre os editores do fabricante e o painel criado pelo projeto. Em experiência de produto, a navegação, os destinos dos dados e a profundidade de teste ainda ficam aquém da organização vista nos concorrentes de referência. [Inventário funcional](INVENTARIO-FUNCIONAL.md) · [Homologação P0](../p0/ESTADO-DA-HOMOLOGACAO.md)

| Dimensão | Avaliação |
|---|---|
| Confiabilidade de Perfis | Base para seguir. Recuperação após falha, bloqueio de repetição e escopo de verificação já sustentam um fluxo transacional. |
| Experiência de Perfis | A principal lacuna é de compreensão: perfil editado, slot ativo, cópia local e ação de gravar precisam aparecer com origem e destino consistentes. |
| Editor magnético | O código e o hardware já dão base a um editor por tecla e por grupo com Rapid Trigger, prévia, valores mistos e teste contextual. Faltam cobertura uniforme de escrita, medição de resposta e prova de comportamentos avançados. |
| Hardware e ecossistema | Evidência no X98 HE 2964/V502 por cabo. Compatibilidade de outros firmwares e transportes, macro física e taxa configurada ainda têm limites. |
| Distribuição | Candidata reproduzível e CI verde no commit auditado. O instalador registrado na homologação permanece sem Authenticode. A etapa de distribuição pública segue a decisão do mantenedor. |

## O que as concorrentes fazem melhor

- **Wootility e Keychron** colocam a seleção, atuação e descoberta de comportamento no contexto do teclado. Valores mistos e um teste próximo ao ajuste reduzem navegação e deixam mais claro quais teclas mudarão. [Wootility 5.3](https://wooting.io/wootility/changelogs/5.3.0) · [Wootility 5.4](https://wooting.io/wootility/changelogs/5.4.0) · [Keychron HE Mode](https://www.keychron.com/pages/how-to-use-he-mode-on-keychron-launcher)
- **iCUE e G HUB** tornam visível a diferença entre configuração do aplicativo, dispositivo e contexto ativo. A importação por componentes do iCUE inspira revisão com cobertura. O seletor de contexto do G HUB inspira o cabeçalho persistente. [Memória iCUE](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode) · [Importar perfil no iCUE](https://help.corsair.com/hc/en-us/articles/9399098258189-iCUE-How-to-Import-and-export-iCUE-profiles) · [G HUB Basics](https://www-gaming.logitech.com/en-ph/software/guides/g-hub-basics)
- **SteelSeries e Razer** mostram caminhos mais claros para recursos por jogo e teclas avançadas. O catálogo editável do QuickSet e a documentação de atalhos físicos do Huntsman servem de referência. **HyperX**, **VIA/QMK** e **NZXT CAM** oferecem exemplos complementares de compatibilidade por produto, camadas declaradas e RGB no contexto do dispositivo. [Benchmark com as nove análises e as fontes oficiais](BENCHMARK-COMPETITIVO.md)

## Como fica o app

A janela abre no editor do X98 HE. O teclado ocupa o centro, o inspetor fica ao lado e a barra inferior mostra o que mudou e onde esses ajustes podem ser guardados. O cabeçalho mostra separadamente **Editando** e **Slot ativo**. A direção visual proposta é clara, com superfícies quentes, azul-petróleo para ação e RGB restrito à visualização. Escalas de curso, unidades e diferenças ocupam o lugar que outros produtos dão às ferramentas do teclado.

| Destino | Tarefa principal |
|---|---|
| **Teclado** | Ajustar atuação e RT, mapear teclas e Fn, editar macros, configurar RGB e testar a seleção em uso. |
| **Biblioteca** | Ver os quatro slots, guardar e duplicar cópias locais, consultar histórico ou restaurar um slot. |
| **Comunidade** | Explorar perfis compatíveis, abrir favoritos e publicações e aplicar um perfil diretamente ao slot ativo após revisão. |
| **Manutenção** | Conferir conexão, firmware, taxa/intervalo, diagnósticos, kit de dados e opções OEM. |

A mudança mais importante em Perfis é a remoção de “Backups” como agrupador de ações sem um objetivo comum. **Guardar no PC**, **Aplicar no teclado**, **Rever histórico** e **Restaurar padrões deste slot** ficam onde o usuário inicia cada tarefa. Favorito, publicação, arquivo e cópia local convergem na mesma revisão de importação. O reset geral conserva sua entrada de manutenção. Os wireframes textuais especificam as quatro áreas e os estados de conexão, prévia, confirmação e falha. [Proposta UX/UI](AUDITORIA-UX-UI.md)

## Funções novas viáveis e dependências

| Decisão | Motivo |
|---|---|
| Viáveis no P1 sobre o contrato atual | Seleção por tecla e por grupo, inspetor de atuação/RT, valores mistos, comparação de versões, histórico por slot, teste de eventos do Windows no editor e uso direto de favoritos/publicações. Favoritos e publicações já entram no fluxo atual com cobertura diferente na homologação. A proposta integra e simplifica esse caminho. |
| Viáveis como evolução de software após confirmar escopo | Modelos editáveis de HE, aplicação seletiva avançada e refinamento da automação por app podem usar os campos e mecanismos que já têm cobertura. Cada modelo mostra o que alteraria antes da gravação. |
| Condicionadas a bancada específica | DKS, Mod Tap, Toggle e vínculos de movimento têm representação/caminhos OEM. Snap Tap teve vínculo lido. Escrita, retorno e comportamento de cada modo precisam de evidência individual. Múltiplos estágios podem ser avaliados pelo DKS se suas transições forem comprovadas. |
| Sem base para UI de produção no V502 | Gamepad analógico, curvas por eixo, lista de políticas SOCD e gráfico real por tecla. A taxa configurada continua não confirmada. O intervalo de 125 µs observado no hub permanece uma informação separada. |

[Matriz de compatibilidade e critérios de prova](MATRIZ-COMPATIBILIDADE-HARDWARE.md)

## O que muda primeiro

Após aprovação do P1, a primeira entrega proposta é um protótipo isolado das jornadas **editar HE e guardar**, **usar um favorito ou publicação no slot ativo** e **recuperar a última versão**. Isso permite avaliar o redesign com dados sanitizados antes de mover gravações para o novo editor. A base deve ser o P0 congelado e os formatos atuais, inclusive perfis, macros, mapeamentos, RGB, históricos e backups. A exploração P1 anterior serve como referência de teste, sem se tornar a solução escolhida por padrão.

O problema estrutural é **a escrita distribuída entre o painel de Perfis e os editores OEM**. O comprovante atual protege seu próprio fluxo. A interface normal ainda pode gravar por caminhos nativos. O contrato do novo UI deve identificar o destino, separar rascunho de estado persistido e conferir por leitura o resultado das operações migradas. A segurança deve ser demonstrada antes de integrar a escrita ao redesign, com simulação e, se futuramente autorizado, bancada controlada. [Cobertura de gravação](../p0/COBERTURA-DE-GRAVACAO.md) · [Roadmap único P0–P3](ROADMAP.md)

## Estado da entrega documental

Cinco documentos solicitados e este relatório, na branch local **x98/auditoria-redesign**, baseada no commit P0 **ae449f2**. As 12 suítes JavaScript passaram, bem como o rollback com dados sintéticos nos dois PowerShell e a simulação do plano de leitura. As comparações de UI são documentais, a proposta é textual e as evidências físicas vêm da homologação anterior. Esta etapa não executou consultas HID, inicialização do driver, configuração física, alterações de firmware ou publicação. O PR #1 segue em rascunho e o P1 aguarda autorização. [PR #1](https://github.com/vieir4k/x98-he-profiles/pull/1) · [CI do commit congelado](https://github.com/vieir4k/x98-he-profiles/actions/runs/49967054120)

# Auditoria UX/UI e proposta de redesign integral

> **Decisão posterior.** O mantenedor escolheu conservar o layout atual em 17 de dezembro de 2026. As propostas de redesign abaixo e os protótipos visuais ficam como registro da auditoria. O [roadmap em vigor](ROADMAP.md#p1--desempenho-e-confiabilidade-com-o-layout-atual) descreve a continuação técnica.

## Diagnóstico da interface atual

Foram consultadas as capturas do histórico, o código renderizado pelo patch no commit P0 e os resultados de homologação. Algumas imagens registram versões anteriores do painel. No código congelado, Perfis já abre uma lista de quatro slots, mostra o painel do slot selecionado e oferece um menu **Mais**. As imagens fundamentam problemas de organização visual, enquanto as afirmações sobre ações atuais seguem o código. As hipóteses sobre facilidade de uso precisam de teste com usuários. [Capturas históricas](../images/) · [Render no P0](../../perfis.mjs#L1979)

| Prioridade | Achado | Efeito na tarefa | Decisão e origem |
|---|---|---|---|
| Crítica | **Selecionado**, **Em uso**, **Cópia pendente** e **Cópia salva no PC** coexistem. O seletor global fala sobre o slot físico, a seleção do painel pode ser uma prévia e o nome é local. | Escolher um perfil pode parecer que o teclado mudou. “Sem cópia” pode parecer “slot vazio”. | Separar o perfil editado do slot ativo em rótulos permanentes. Mostrar a confirmação de leitura no slot e buscar o histórico ali. PAT-01/02. [Seleção P0](../../perfis.mjs#L1979) |
| Crítica | **Salvar no teclado**, **Aplicar no teclado** e **Salvar só no PC** têm alvos diferentes. Os editores OEM também têm escrita própria, incluindo controles de salvamento automático. | Salvar pode alterar memória, copiar para o PC ou consolidar uma prévia, de acordo com a tela. Um mesmo comprovante não cobre todos esses caminhos. | Padronizar “Guardar no PC”, “Revisar e gravar” e “Ativar slot”. Unificar a intenção de escrita antes de mover os editores. PAT-02/10. [Ações atuais](../../perfis.mjs#L1836) · [Cobertura](../p0/COBERTURA-DE-GRAVACAO.md) |
| Alta | “Backups” disputa o primeiro nível com Perfil e Comunidade. Histórico, duplicação, arquivamento, kit e restauração do slot são ações distintas e apareceram juntas em versões anteriores. | O usuário precisa saber a diferença entre tipo de armazenamento e operação antes de recuperar um perfil. | Biblioteca reúne cópias e histórico. Recuperação do aplicativo em Manutenção tem um atalho contextual no histórico. PAT-02/10. [Central P0](../../perfis.mjs#L1653) |
| Alta | Escolher origem pode começar em Perfis, na lista da conta, em um download no PC ou num arquivo. Estado de conta, origem e filtro voltam em mais de uma tela. | Há mais de um caminho mental para “usar este perfil”. A diferença entre favorito, publicação e download interrompe a escolha do destino. | Mesmo assistente de importação com fonte pré-selecionada por entrada e uma única revisão. PAT-05. [Seletor de origem](../../perfis.mjs#L2103) |
| Alta | Teclado, Fn, Macros, Switches magnéticos, Teclas avançadas, Simulação e Teste rápido usam áreas diferentes. A captura de HE mostra mais de uma legenda e diversos valores por tecla. | A identidade da mesma tecla muda visualmente entre editor e teste. Informações competem com os valores mais importantes. | Manter uma área de trabalho com seleção persistente, guias de intenção, inspetor e teste encaixado. PAT-03/06/11/12. [Captura do HE](../images/priority-quick-test.png) |
| Alta | A prévia RGB, o banco compartilhado de desenhos, a cópia por slot e Meus trabalhos são diferentes, mas ficam próximos na interface. | A opção “gravar na camada” pode ser lida como parte do perfil, embora a camada seja um destino de iluminação. | Um editor RGB com modos subordinados e destino literal **Cópia no PC**, **Efeito do slot** ou **Memória de desenhos · camada N**. PAT-02/09. [Captura RGB](../images/rgb.png) · [Ponte](../../Instalar-Perfis.ps1#L1895) |
| Alta | O menu de contexto pode ter listas longas, cabeçalho e rodapé. O usuário já reportou corte na borda da janela. O código atual trata posicionamento e foco, mas a cobertura do estado em janelas compactas continua parcial. | Ações secundárias e textos explicativos somem quando a geometria muda. Menus grandes também escondem comandos importantes. | Deixar ações frequentes no contexto e manter no máximo as ações raras no menu. Testar recorte, zoom, Tab e retorno de foco. [Menu P0](../../perfis.mjs#L1159) |
| Alta | Alguns estados físicos são apresentados junto a controles de rotina. A etapa de diagnóstico depende do que foi observado, por exemplo a taxa configurada ecoada no V502 versus o intervalo USB. | Um número exibido no lugar errado pode parecer evidência de gravação e desempenho. | Manutenção agrupa dados, origem e última atualização. Resultado incerto mantém o bloqueio e o caminho de conferência. PAT-08/10. [Diagnóstico](../../perfis.mjs#L1742) · [Taxa](../../Instalar-Perfis.ps1#L1445) |
| Média | Cores de estado e acentos visuais competem com RGB. A captura de HE mostra números pequenos e seleção por arrasto. O código inclui tratamento de teclado, dicas e foco em partes do shell. | A leitura depende do contraste e da ampliação. Descoberta e operação por teclado ou toque precisam de alternativa garantida. | Status usa palavras e forma, seleção por clique, toque e teclado, campos numéricos para faixas e layout compacto que preserva o foco. [Captura do HE](../images/priority-quick-test.png) · [Dicas](../../Instalar-Perfis.ps1#L646) |

## Arquitetura proposta

Quatro destinos na navegação principal. O fluxo abre diretamente em **Teclado → Acionamento** ou no último editor utilizável. A conexão começa em plano próprio com estados **Procurando**, **Lendo**, **Pronto**, **Somente leitura** e **Desconectado**. A janela permite trabalhar numa cópia local ou experimentar com dados de demonstração nesse intervalo.

| Destino | Áreas e ações | Origem e motivo |
|---|---|---|
| **Teclado** | **Acionamento** reúne seleção, pontos de atuação/soltura, Rapid Trigger, prévias e Teste. **Mapeamento** reúne base, camadas Fn, atribuições e atalho para editar/criar macro. **Regras avançadas** inspeciona os modos existentes e só libera edição nova por capacidade verificada. **Iluminação** reúne Efeito, Pintura e Meus trabalhos. **Teste** é um painel que também pode abrir expandido no contexto atual. | Wootility/Keychron para bancada única, VIA para camadas, Razer para atalhos, NZXT/iCUE para RGB no dispositivo. PAT-03/04/06/08/09/11/12. |
| **Biblioteca** | **Slots do teclado** mostra quatro posições sempre, com **Em uso**, estado da leitura, cópia associada e ação **Abrir para editar**. **Cópias no PC** contém importados, cópias arquivadas, exportação e duplicação. **Histórico** lista revisões por slot, com **Ver alterações** e **Restaurar versão**. Ações transversais **Importar** e **Guardar uma cópia**. | Wootility/iCUE para distinguir memória e biblioteca, G HUB para duplicar e Wootility/P0 para recuperação segura. PAT-01/02/05/10. |
| **Comunidade** | **Explorar**, **Favoritos** e **Minhas publicações**. Filtro compatível com X98 HE por padrão, resultados compatíveis agregados, estados separados para conta, modelo e rede. Cada item abre a mesma ficha com modelo, autor, categorias (inclusive cobertura RGB), atualização e **Usar este perfil**. **Publicar** usa uma cópia escolhida e revisão de conteúdo. | iCUE/HyperX para compatibilidade e categorias. Perfis não exigem download intermediário para uso direto. PAT-05/08. |
| **Manutenção** | **Dispositivo** (modelo/firmware, taxa configurada, intervalo USB, diagnóstico e leituras), **Dados do aplicativo** (exportar/importar kit e recuperação assistida), **Preferências** (idioma, conta, inicialização/bandeja), **Regras por aplicativo** (opt-in, fixar/desativar), **Avançado** (calibração, tipo de switch, reset geral e entrada OEM de atualização). | G HUB para separar preferências globais, SteelSeries para associação explícita e P0 para diagnóstico e restauração. PAT-01/07/08/10/11. |

**Unificações.** O antigo grupo “Backups” deixa de ser um menu principal. Perfil e histórico organizam os dados conforme a tarefa. “Revisar cópia”, “comparar”, “restaurar versão” e “importar” compartilham um visualizador de diferenças, com ações adequadas à origem. “Downloads no PC” vira uma origem em Cópias no PC. “Conta” fica em Preferências e ganha acesso direto em Favoritos e Minhas publicações quando necessário. O seletor global troca contexto de edição ou ativa o slot em operações identificadas explicitamente. Restaurar os padrões de um slot fica nas ações do slot, com confirmação exclusiva e cobertura de fábrica identificada. Reset geral fica em Manutenção. Crédito e atalho OEM do Assistente ficam em Sobre/Ajuda após inventariar sua dependência, sem disputar espaço no trabalho principal.

**Fluxos que permanecem separados.** Publicação externa exige confirmação própria. Arquivamento de cópia local não infere remoção do dispositivo ou da comunidade. Exportar kit do app e exportar um perfil têm escopos distintos. Calibração usa a rota OEM sob condições verificadas. Macros mantêm o editor da sequência, temporização e repetição, acessível a partir de Mapeamento. Efeitos e pinturas preservam as diferenças de formato e alvo de memória.

## Esboços textuais

### Acionamento · desktop

~~~
X98 HE Control Center                 USB conectado · V502       Slot ativo 2
────────────────────────────────────────────────────────────────────────────
Teclado       Editando  Perfil FPS ▾         Acionamento   Mapeamento   RGB
Biblioteca    ┌───────────────────────────────────────┐  Seleção  WASD · 4
Comunidade    │ Diagrama do X98 HE                    │  Atuação      1,80 mm
Manutenção    │ [W] [A] [S] [D] em foco               │  Soltura     Em conjunto
              │ Camada ativa e diferenças marcadas    │  Rapid Trigger  Ativo
              └───────────────────────────────────────┘  Pressão      0,20 mm
              Todas  WASD  Setas  Personalizar          Soltura     Vários valores
              Teste  [Iniciar]  Origem  eventos Windows Avançado ▸
────────────────────────────────────────────────────────────────────────────
              4 teclas alteradas    Guardar no PC       Revisar e gravar
~~~

O cabeçalho técnico fica estável. O teclado concentra seleção e valores quando solicitados. O inspetor exibe somente campos da tarefa e mostra separadamente valores mistos, indisponíveis e fora do formato. O comando de teste tem foco próprio. O rodapé representa alterações pendentes e ações disponíveis, sem repetir botões por tecla ou por grupo.

### Biblioteca · desktop

~~~
Biblioteca                                             Importar
Slots do teclado      Cópias no PC       Histórico

  1  Perfil FPS         Última leitura 14:20    Abrir para editar     Mais
  2  Perfil teclado     Em uso                  Abrir para editar     Mais
  3  Perfil trabalho    Cópia por aplicar        Revisar aplicação    Mais
  4  Slot 4             Sem cópia no PC          Ativar slot          Mais

Histórico para o slot escolhido  →  Revisões com origem, data e cobertura
~~~

**Ativar slot** é uma ação contextual distinta de abrir um perfil. Se ler um conjunto completo requer o slot ativo, o botão explica a limitação e oferece ativação explícita conforme a operação permitida. Sem USB, a Biblioteca continua acessível e exibe a data das capturas já feitas. Nomes dos exemplos são fictícios.

### Revisão de importação ou aplicação

~~~
Usar “Perfil FPS”        Favoritos · Modelo X98 HE
Destino   [Guardar no PC ▾] ou [Slot 2 · ativo ▾]
Teclas    6 alterações   Acionamento 4   Rapid Trigger 4
RGB       Ausente nesta cópia · pintura original preservada
Macros    1 referência vinculada · revisar conteúdo
Antes e depois ▾         Criar ponto anterior · disponível
Cancelar                 Guardar cópia                 Confirmar gravação
~~~

Na implementação, a vista apresenta uma ação primária vinculada ao destino. O fluxo tem leitura de volta, comprovante e indicação da referência usada. Se o slot ou a conexão mudarem enquanto a revisão estiver aberta, as alterações ficam em rascunho e a revisão exige nova leitura. Uma falha após o envio abre **Conferir no teclado** e mostra o escopo pendente. O botão de aplicar fica bloqueado até a regra comprovada de reconciliação liberar a operação.

## Jornadas e critérios de usabilidade

| Intenção | Caminho proposto | Verificação a partir do estado declarado |
|---|---|---|
| Guardar no PC o que acabei de editar | **Guardar no PC** no editor. Nome e revisão local quando necessários. | Com perfil editado identificado e nome válido, uma ação primária. O teste demonstra ausência de escrita física e dá acesso à cópia. |
| Gravar os ajustes do editor | **Revisar e gravar** → conferir alvo e mudanças → **Confirmar gravação** → comprovante. | Dois acionamentos após ajustes prontos e destino ativo válido. Leitura USB, avisos e casos de confirmação adicional são etapas do sistema com estado indicado. |
| Instalei num PC novo e quero meu perfil | Biblioteca → **Importar** → **Minhas publicações** ou **Favoritos** → perfil → destino → revisão. Também há entrada pela ficha da Comunidade. | Mesmo contrato para duas entradas. Com conta autenticada, slot ativo e USB validado, aplica no destino após confirmação. Em slot inativo, preservar preparação local ou pedir autorização explícita para ativar antes de gravar. Testar reconexão, falha de conta e favoritos vazios. |
| Ajustar RT de WASD | Acionamento → grupo **WASD** → estado e valores → Teste → revisar. | Sem trocar de tela. Teste identifica eventos do Windows e sinaliza origem escalar opcional, quando existente. A operação não muda teclas fora da seleção. |
| Voltar a uma versão anterior | Biblioteca → Histórico do slot → versão → comparar → recuperar como cópia ou gravar sob revisão. | Histórico permanece disponível mesmo com USB desconectado. O caminho físico pede novo alvo válido e comprovante. |
| Restaurar padrões apenas do slot | Biblioteca → Mais do slot → **Restaurar padrões deste slot** → revisar categorias e fonte de RGB → confirmar. | O alvo está nomeado. Sem referência de fábrica comprovada, explicar se RGB será preservado ou se o padrão do driver será usado. O slot vizinho e configurações globais são verificados na homologação. |
| Corrigir uma gravação inconclusiva | Acompanhar comprovante → **Conferir no teclado** → resultado/diagnóstico. | Falha no backup local e resultado USB incerto são estados distintos. Leitura divergente ou incompleta não libera a próxima gravação. |

Os números acima são metas de fluxo partindo da condição indicada. Na interface atual, “Salvar só no PC” exige abrir o menu **Mais** com o slot USB ativo. A jornada de recuperação depende da seleção de uma área de recuperação e do ponto desejado. Medir as duas versões desde o mesmo estado, com teclado e mouse, em gravação de sessão controlada. [Ações P0](../../perfis.mjs#L1836) · [Recuperação P0](../../perfis.mjs#L1653)

## Componentes e direção visual

**Direção proposta: bancada de calibração.** Usar a matriz real de 102 teclas e a leitura de curso em milímetros como referências de composição. Fundo mineral claro, superfícies quentes e azul-petróleo escuro para ações e seleção. Reservar as cores de RGB à prévia. Legendas inscritas nas teclas imitam a geometria do modelo e permitem escolher a informação sobreposta (tecla, atuação, camada ou diferença). Escalas são lineares, com marcas discretas e valores alinhados. O sistema distingue dados e ação de forma consistente. Fonte **Segoe UI Variable**, ou **Segoe UI** como alternativa local, com números tabulares para alinhamento das medidas. Escala inicial de 13 px em legendas secundárias, 15 px em controles, 18–20 px em grupos e 26 px em títulos de tela. Espaçamento em múltiplos de 4 px, controles de 36–44 px no desktop, contornos e elevação discretos. A semântica permite uma variante escura posterior.

| Componente | Especificação |
|---|---|
| Barra do dispositivo | Nome, conexão, firmware quando lido, slot ativo e separador para perfil editado. Mostra **Última leitura** quando é cache. |
| Seletor de tecla e grupo | Tecla, conjunto ou camada selecionável por clique, teclado e toque. Rótulo acessível agrupa tecla, estado e valores aplicáveis. Grupos têm contagem. Arrastar é atalho opcional. |
| Campo de medida | Rótulo, controle numérico, unidade, faixa fornecida pela camada de capacidades, incrementos OEM e estados **Vários valores**, **Indisponível** e **Não lido**. Ajuste preciso por setas/entrada numérica e legenda alinhada na mesma grade. |
| Inspetor e Teste | Seleção, alterações e conflito de regras. Modo teste tem captura voluntária da sessão, indicação de origem, limpar e voltar ao editor. Instrução sobre RT contextual à direção do movimento. |
| Paleta RGB e destinos | Amostra, hex editável, prévia, salvar cor/zona e intensidade. Seletor de efeitos customizado com opções legíveis, navegação por teclado e escape. Destinos do editor mantêm título e unidade. |
| Tela de diferenças | Antes e depois por categoria, “somente diferenças”, origem e data. Distingue **ausente no perfil**, **preservado**, **desligado** e **não confirmado**. |
| Barra de pendências e comprovante | Uma ação primária por estado. Duração e fases nos detalhes. Avisos juntam palavra, forma e cor. Mudança importante é anunciada sem deslocar o foco. |
| Diálogo e menu | Janela de confirmação para escrita, reset, publicação ou exclusão. Menu agrupa ações secundárias e muda de lado quando falta espaço. Modal mantém foco e devolve-o à origem. |

| Token | Cor | Texto sobre superfície #FFFEFA / fundo #F3F2EC |
|---|---|---|
| Texto principal | #1D2224 | 15,93:1 / 14,33:1 |
| Texto secundário | #47565A | 7,58:1 / 6,82:1 |
| Seleção, foco e ação | #075D58 | 7,66:1 / 6,89:1. Branco sobre ação sólida: 7,73:1. |
| Atenção | #8D4617 | 6,89:1 / 6,20:1 |
| Erro | #9E392E | 6,76:1 / 6,08:1 |

Contrastes calculados com a fórmula WCAG para pares sólidos. Estados sobrepostos, componentes inativos e RGB real precisam ser medidos na implementação. O design pede 4,5:1 para texto normal, 3:1 para informações gráficas/contornos necessários e foco que não fique coberto. Controles regulares miram 36–44 px e 44 px quando compactos por toque. Para as teclas densas, oferecer lista alternativa e navegação na grade. Usar como critérios reflow em zoom, sem perda de função, alternativas ao arrasto, mensagens de estado, movimento reduzido e validação de RTL para idiomas abrangidos. A área bidimensional do teclado pode rolar localmente. A janela e o restante dos controles devem reorganizar o layout. [WCAG 2.2](https://www.w3.org/TR/WCAG22/) · [Padrão de diálogo](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/) · [Padrão de grid](https://www.w3.org/WAI/ARIA/apg/patterns/grid/)

**Comportamento por tamanho.** Em janela ampla, navegação de 208–224 px e inspetor de 300–336 px com teclado flexível. Com largura de trabalho insuficiente, navegação compacta e inspetor abaixo ou em painel acessível por atalho. Em 800 px, zoom a 200% ou janela de menor área útil, painel em fluxo, barra de ações visível sem encobrir foco, seleção alternativa por grupo/lista e rolagem confinada ao mapa. A equipe deve validar primeiro em 1440×900, 1280×800 e 1024×768, depois em janela reduzida, escala Windows e zoom. As dimensões são hipóteses para protótipo e a documentação não representa tela implementada.

## Contrato de estado para a futura interface

| Estado | Origem | Regra na interface |
|---|---|---|
| Alvo conectado/slot ativo | Leitura do dispositivo com identidade, versão e transporte | Mostrar contexto confirmado e atualizar em reconexão. Um nome local não confirma o slot. |
| Perfil editado e versão de base | Snapshot verificado ou cópia com origem/data | Permitir trabalhar offline. Se a referência estiver antiga, exigir conferência por leitura para aplicar. |
| Rascunho | Alterações do editor em memória, opcionalmente recuperáveis localmente | Desfazer/refazer não escreve no dispositivo. Manter alterações se uma leitura falhar ou o teclado desconectar. |
| Cópia local, backup e publicação | Biblioteca, journal e fonte remota verificável | Oferecer cobertura de dados antes de restaurar/compartilhar. Manter os formatos existentes. |
| Operação e comprovante | Fluxo transacional que liga intenção, destino, trechos aceitos e leitura | Mostrar **confirmado**, **parcial**, **incerto**, **falhou antes de gravar** ou **cópia local pendente**. Só liberar nova escrita coberta por comprovante depois da leitura correspondente. |
| Capacidade | Contrato por modelo, firmware, transporte e operação | Mostrar leituras e limites conhecidos. Modo avançado sem prova pode continuar acessível em caminho OEM identificado, dentro da compatibilidade atual. O editor novo só promove edição cuja capacidade e verificação sejam demonstradas. |
| Dados de demonstração | Fixture sanitizada em memória, identificada na tela | Manter toda a interface de demonstração isolada dos transportes OEM, de capturas físicas, da conta e da biblioteca real. |

O gate técnico do P1 é provar quem pode ler e gravar antes de redistribuir os editores. A UI pode ficar separada do estado OEM e usar dados sintéticos durante o protótipo. A nova rota de gravação precisa passar pela revisão, limite de capacidade e comprovante. Para os fluxos que ainda dependem do OEM, manter entrada compatível e avisar o escopo até homologar a substituição. [Cobertura de gravação](../p0/COBERTURA-DE-GRAVACAO.md) · [Matriz de hardware](MATRIZ-COMPATIBILIDADE-HARDWARE.md) · [Roadmap](ROADMAP.md)

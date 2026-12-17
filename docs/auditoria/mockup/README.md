# Mockup visual · X98 HE Control Center

Abra [index.html](index.html) no navegador a partir do checkout. Use **Claro** e **Escuro** na barra superior para alternar a aparência sem perder a seleção ou o rascunho. A galeria abaixo compara exatamente as mesmas telas. Este arquivo funciona localmente, sem instalação ou servidor.

Todos os perfis, favoritos, publicações, arquivos, medições e comprovantes são exemplos. Os controles operam apenas na memória da página. A interface não carrega bibliotecas do driver, solicita permissões USB, consulta HID, grava no teclado, usa a conta da Comunidade ou abre arquivos pessoais. O botão **Arquivo** seleciona um JSON fictício representado no próprio mockup.

## O que experimentar

1. Em **Acionamento**, o cabeçalho mostra **Perfil FPS** em edição e **Trabalho** no slot ativo. Clique em uma tecla, escolha **WASD** ou **Setas**, ou use **Seleção múltipla**. Na grade, as setas movem o foco e Espaço seleciona. A seleção de WASD tem valores de soltura mistos. A alteração de um número cria uma pendência para as teclas selecionadas.
2. Abra **Mapeamento** para alternar entre Base e Fn, ou **Iluminação** para pintar a seleção. O mapa e o inspetor permanecem no mesmo lugar. Em **Teste de teclas**, inicie o teste e pressione uma tecla com a área focada, ou escolha **Simular W**.
3. Em **Biblioteca**, escolha um slot e compare **Guardar no PC**, **Aplicar no teclado** e **Restaurar padrões**. **Histórico** permite revisar uma versão anterior. Um slot sem cópia ainda ocupa sua posição na memória do teclado.
4. Clique em **Importar perfil** e alterne **Favoritos**, **Publicações** e **Arquivo**. Os três exemplos usam a mesma revisão. Confira o destino e abra **Ver diferenças de exemplo**. A cobertura explica quais campos mudariam e quais seriam preservados.
5. Use **Cenário** para ver desconexão, pendências, confirmação ou gravação parcial. Em **Gravação parcial**, **Conferir leitura** oferece leituras divergente e correspondente. Apenas a segunda libera a próxima aplicação simulada. A revisão também permite provocar a falha diretamente.

## Duas direções, uma organização

| Direção | Decisão visual |
|---|---|
| **Claro** | Fundo mineral claro, painéis quentes, teclas com acabamento acetinado e azul-petróleo em seleção e ações. As cores de estado continuam reconhecíveis ao lado do RGB. |
| **Escuro** | Grafite azulado, placa de teclado mais profunda e índigo claro para seleção e confirmação. A hierarquia visual explora a bancada escura de G HUB, iCUE e Wootility com paleta, ícones e desenho próprios. |

| Padrão nos dois temas | Referência e adaptação |
|---|---|
| Editando e slot ativo no cabeçalho | **G HUB** orienta a persistência de contexto. **Wootility** inspira distinguir perfil selecionado de perfil ativo. |
| Mapa central, grupos, valores mistos e teste contextual | **Wootility** e **Keychron Launcher HE**. O teste do mockup distingue eventos da página dos exemplos simulados. |
| Seleção persistente em Mapeamento e Iluminação | **VIA/QMK** e **Keychron** para camadas. **iCUE** e **NZXT CAM** para RGB no contexto do teclado. |
| Biblioteca, histórico e ativação | **Wootility** para biblioteca/recuperação e **iCUE** para destino de memória. A revisão reaproveita o comprovante como conceito do P0 do X98 HE. |
| Revisão única para favoritos, publicações e arquivos | **iCUE** para cobertura por categoria e **HyperX NGENUITY** para transparência de modelo. |
| Indisponibilidade e recuperação | **VIA/QMK** para capacidades condicionais, **Wootility** para recuperação guiada e P0 para exigir uma leitura correspondente antes de tentar gravar novamente. |

[Padrões e fontes oficiais](../BENCHMARK-COMPETITIVO.md#padrões-adotados-e-origem) · [Auditoria UX/UI](../AUDITORIA-UX-UI.md) · [Matriz de capacidades](../MATRIZ-COMPATIBILIDADE-HARDWARE.md)

## Capturas lado a lado

| Tela | Claro | Escuro |
|---|---|---|
| Acionamento/HE e teste | [Ver captura](capturas/claro-he.png) | [Ver captura](capturas/escuro-he.png) |
| Mapeamento e camada Fn | [Ver captura](capturas/claro-mapeamento.png) | [Ver captura](capturas/escuro-mapeamento.png) |
| Iluminação por tecla | [Ver captura](capturas/claro-rgb.png) | [Ver captura](capturas/escuro-rgb.png) |
| Biblioteca e quatro slots | [Ver captura](capturas/claro-biblioteca.png) | [Ver captura](capturas/escuro-biblioteca.png) |
| Histórico e restauração | [Ver captura](capturas/claro-historico.png) | [Ver captura](capturas/escuro-historico.png) |
| Revisão de importação | [Ver captura](capturas/claro-importar.png) | [Ver captura](capturas/escuro-importar.png) |
| Desconectado | [Ver captura](capturas/claro-desconectado.png) | [Ver captura](capturas/escuro-desconectado.png) |
| Confirmação com comprovante | [Ver captura](capturas/claro-confirmacao.png) | [Ver captura](capturas/escuro-confirmacao.png) |
| Gravação parcial e recuperação | [Ver captura](capturas/claro-falha.png) | [Ver captura](capturas/escuro-falha.png) |

![Acionamento, valores mistos e teste no tema claro](capturas/claro-he.png)

![Acionamento, valores mistos e teste no tema escuro](capturas/escuro-he.png)

## Escopo

O código está isolado nesta pasta. O mockup usa HTML, CSS e JavaScript locais. Os caminhos do driver e instalador permanecem congelados no P0. As faixas exibidas, mudanças de estado e ações de recuperação são exemplos para decidir a interface. A compatibilidade física continua regida pela matriz auditada.

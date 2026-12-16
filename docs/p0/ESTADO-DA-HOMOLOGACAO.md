# Estado da homologação · 1.3.0-rc.1

| Área | Resultado |
|---|---|
| Construção e instalação | Duas compilações locais produziram o mesmo SHA-256. Instalação, reinstalação, remoção e retorno à 1.2.6 foram exercitados em cópia. A candidata instalada no PC foi conferida arquivo a arquivo. |
| Correção posterior do instalador | Uma nova compilação da candidata corrige a recuperação de arquivos inicialmente ausentes no Windows PowerShell 5.1. A simulação cobre também o formato anterior do registro. A instalação no PC foi validada com a compilação anterior. |
| Unidade física | Identidade 2964 e firmware USB V502 confirmados por duas respostas. A unidade observada enumera como 3151:5029, enquanto a tabela do driver associa 2964 a 3151:5030. Não houve mudança de regra de compatibilidade. |
| Quatro slots | As duas passagens de leitura das 16 matrizes coincidiram, sem troca de slot. Isso cobre as atribuições, com HE e RGB lidos separadamente no slot ativo. |
| HE e RGB do slot ativo | Duas leituras de atuação, soltura, Rapid Trigger e parâmetros RGB coincidiram. Não foi medida a precisão mecânica e não foram capturadas as cores individuais da pintura. |
| Inicialização protegida | A tela de diagnóstico e os arquivos da interface instalada abriram com o teclado conectado em um Electron isolado. O contexto seguro da interface tinha zero dispositivos WebHID concedidos e nenhuma ponte Node. Não houve consultas HID, e a entrada desktop e o auxiliar OEM ficaram fora do ensaio. [Procedimento e limites](INICIALIZACAO-PROTEGIDA.md). |
| Desempenho protegido | Dez aberturas por versão, com ordem alternada. A mediana até verificar a interface foi de 405 ms na 1.2.6 e 411,5 ms na candidata. As faixas observadas se sobrepõem. O ensaio não mede descoberta nem leitura USB. |
| Continuidade | A inicialização normal conectada e a recuperação de gravação em hardware exigem ensaio separado. A assinatura do instalador continua pendente. |

A CI em Windows cobre código próprio, fixtures sanitizadas, rollback sintético e reprodução do instalador. A base OEM, backups privados e resultados locais brutos permanecem fora do Git. Este trabalho mantém os P1–P3, a versão estável e o merge na main fora desta rodada.

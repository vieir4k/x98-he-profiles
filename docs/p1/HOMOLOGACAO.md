# Homologação P1 · X98 HE 1.3.0-rc.2

A candidata passou pela homologação local no X98 HE ID 2964 com firmware V502. A entrega preserva o layout do driver com melhorias nos fluxos de Perfis, no editor HE, no Teste rápido e na acessibilidade.

| Área | Evidência |
|---|---|
| Interface | 12 percursos no desktop passaram, incluindo foco, teclado, alto contraste e janela estreita. A seleção de Perfis por toque passou. |
| Perfis e armazenamento | Quatro slots, histórico, revisão de importação, compatibilidade com cópias anteriores, cancelamento e recuperação após falha foram exercitados. |
| Gravação e recuperação | A bancada gravou um remapeamento temporário no slot 4. O comprovante parcial persistiu após reabrir e bloqueou nova gravação até a leitura correspondente. A F12 foi restaurada. |
| Modos magnéticos | Rapid Trigger, Snap Tap, DKS e Mod Tap responderam durante pressões físicas. A leitura confirmou a configuração e a recuperação das 173 páginas dos slots 3 e 4 pelos hashes originais. O teclado voltou ao slot 3. |
| Comunidade | Navegação pública e revisão de publicação na conta real passaram. Favoritos, conta expirada, incompatibilidade e paginação têm cobertura automatizada. |
| Desempenho | A mediana do microbenchmark de atualização do renderizador caiu de 0,0848 ms para 0,0229 ms. Em dez processos novos por versão, o editor protegido ficou pronto em cerca de 6,98 s em ambas. |
| Instalação | Atualização do P0, reinstalação, recusa de conteúdo modificado e reversão passaram com uma cópia OEM local isolada. Duas compilações locais produziram o mesmo SHA-256. |

A CI da branch exercita as suítes JavaScript, a transação em PowerShell, a captura e telemetria sintéticas e duas compilações do instalador. Os ensaios com hardware, dados pessoais e a cópia OEM ficam no ambiente local. [Workflow](../../.github/workflows/p0-checks.yml)

## Antes de liberar a 1.3.0

1. Revisar a integração do P0 e P1, definir a ref final e repetir as verificações nessa ref. Gerar o instalador do canal estável, conferir versão, SHA-256 e o ciclo de instalação e rollback.
2. Definir a assinatura Authenticode ou aprovar a distribuição com o aviso correspondente e o SHA-256 publicado.
3. Confirmar a importação de um favorito compatível real. A conta homologada retornou o estado vazio. Verificar o limite de transferência dos arquivos da Comunidade. O limite de 8 MiB na descompressão já existe.
4. Delimitar a cobertura física nas notas da versão. O ensaio dos modos magnéticos cobre as transições testadas e o transporte restrito. O verificador da janela OEM compara principalmente o modo e os campos comuns. A taxa USB configurada segue indicada como não confirmada quando o firmware retorna eco.

A publicação e a tag estável dependem da aprovação da versão final.

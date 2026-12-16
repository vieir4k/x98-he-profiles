# Inicialização protegida com o teclado conectado

A homologação usa um processo separado para abrir uma tela de diagnóstico sem carregar a entrada normal da Attack Shark. O executável instalado e os dados de usuário permanecem fora da cópia. O modo protegido não exibe os editores nem a interface normal.

## Proteções verificadas

- O lançador copia apenas o runtime Electron do Driver v4 3.1.12 e arquivos que ele precisa para iniciar. O pacote temporário contém três arquivos de aplicação e nenhum auxiliar OEM. A configuração e o cache do Electron ficam em uma pasta dedicada.
- Antes de carregar a primeira janela, a sessão recusa permissões e seleções de dispositivos e bloqueia requisições fora da página local. A janela usa sandbox e context isolation, com integração Node desativada. A página tem CSP e nenhum script. Navegação, redirecionamentos, novas janelas e webviews são bloqueados.
- A execução real usou Electron 22.3.27 com o dispositivo 3151:5029 conectado. O inventário passivo do Windows observou as mesmas 11 interfaces antes e depois. O driver e o auxiliar estavam ausentes nos dois pontos de verificação. O pacote protegido não abre HID, não carrega páginas do OEM e não tem caminho para gravar configurações.
- A suíte simulada testa bloqueios de dispositivo, rede e navegação e exige que os handlers sejam instalados antes da janela. Se faltar uma API necessária, a inicialização falha antes de carregar conteúdo.

## Reproduzir no Windows

Feche o Attack Shark Driver e seu auxiliar. Mantenha o teclado conectado. Na raiz do projeto, execute:

```powershell
node tests/protected-start.cjs
./tools/protected-start/Start-ProtectedCheck.ps1
```

A sessão verifica o par USB por Plug and Play, grava um registro na pasta temporária e encerra. A opção `-OutputPath` copia o resumo para o caminho escolhido. Ela não usa a sessão ou o banco local do driver.

## Limite da aprovação

A inicialização protegida passou. A inicialização normal do Driver v4 permanece um caminho distinto. Ele ainda pode reaplicar RGB, ativar regras por aplicativo ou executar a lógica do fabricante. Um futuro modo completo de leitura no driver normal precisa demonstrar uma barreira no transporte antes de carregar esse código. Consultas físicas adicionais e gravações de ensaio têm autorização própria.

A implementação usa os mecanismos documentados de isolamento do Electron. [Acesso a dispositivos](https://www.electronjs.org/docs/latest/tutorial/devices) · [API de sessões](https://www.electronjs.org/docs/latest/api/session)

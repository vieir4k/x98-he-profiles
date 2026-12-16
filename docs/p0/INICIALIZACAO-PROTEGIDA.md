# Inicialização protegida com o teclado conectado

A homologação usa um processo separado com dois ensaios. O primeiro abre uma tela de diagnóstico. O segundo carrega os arquivos estáticos da interface instalada, com permissões e transporte bloqueados. Os dois usam o runtime Electron em uma cópia e dados de sessão descartáveis.

## Proteções verificadas

- O lançador copia o runtime Electron do Driver v4 3.1.12 e o lançador de homologação. Com `-CheckVendorInterface`, copia também os arquivos estáticos de `dist`. O auxiliar nativo, a entrada desktop e os dados de usuário do OEM ficam fora da cópia.
- Antes de carregar a primeira janela, a sessão recusa permissões e seleções de dispositivos e bloqueia requisições fora do conjunto local. A janela usa sandbox e context isolation, com integração Node desativada. A tela de diagnóstico usa CSP e HTML estático. Navegação, redirecionamentos, novas janelas e webviews são bloqueados.
- A execução real usou Electron 22.3.27 com o dispositivo 3151:5029 conectado. O inventário passivo do Windows observou as mesmas 11 interfaces antes e depois. O driver e o auxiliar estavam ausentes nos dois pontos de verificação. O pacote protegido não abre HID, não carrega páginas do OEM e não tem caminho para gravar configurações.
- A suíte simulada testa bloqueios de dispositivo, rede e navegação e exige que os handlers sejam instalados antes da janela. Se faltar uma API necessária, a inicialização falha antes de carregar conteúdo.
- O ensaio com a interface instalada serve somente os arquivos locais por uma origem isolada. A política de conteúdo bloqueia conexões, frames e workers. O Electron renderizou o conteúdo da interface em um contexto seguro com WebHID disponível, zero dispositivos concedidos e sem ponte Node. O inventário passivo confirmou as mesmas 11 interfaces antes e depois.

## Reproduzir no Windows

Feche o Attack Shark Driver e seu auxiliar. Mantenha o teclado conectado. Na raiz do projeto, execute:

```powershell
node tests/protected-start.cjs
./tools/protected-start/Start-ProtectedCheck.ps1
./tools/protected-start/Start-ProtectedCheck.ps1 -CheckVendorInterface
```

A sessão verifica o par USB por Plug and Play, grava um registro na pasta temporária e encerra. A opção `-OutputPath` copia o resumo para o caminho escolhido. O lançador remove a cópia temporária após uma sessão aprovada e preserva os arquivos de diagnóstico em caso de falha. Ela não usa a sessão ou o banco local do driver.

Para comparar versões, passe `-DriverDirectory` com o diretório de cada cópia do Driver v4. O campo `readyMs` mede do início do lançador Electron até a checagem da renderização e das permissões. O campo `domContentLoadedMs` mede do início da navegação até o fim do evento `DOMContentLoaded`. Os dois excluem o preparo da cópia no PowerShell. A ordem das versões pode ser alternada para reduzir o efeito de cache e variações da máquina.

## Limite da aprovação

A inicialização protegida e a renderização dos arquivos da interface passaram. O ensaio da interface cobre o carregamento inicial com o transporte bloqueado. A entrada desktop do Driver v4 ainda pode reaplicar RGB, ativar regras por aplicativo e executar lógica do fabricante. A homologação dessa entrada depende de uma barreira verificável no transporte nativo. Leituras e gravações reais dos editores ficam fora do ensaio de renderização.

A entrada desktop e o auxiliar nativo são idênticos byte a byte entre a cópia 1.2.6 e a candidata instalada. O código da interface desktop usa Node para preparar e iniciar o auxiliar e tem um endpoint local na porta 3814. O bloqueio de permissões WebHID sozinho não cobre esse caminho. O próximo ensaio da entrada desktop deve controlar o auxiliar e o acesso USB de forma independente, registrar as chamadas de inicialização e demonstrar que qualquer gravação ou troca de slot é bloqueada antes do transporte.

## Ensaio do auxiliar em AppContainer

Com o X98 HE conectado, o Windows negou as aberturas para acesso zero, leitura, gravação e leitura mais gravação nas 12 interfaces de dispositivo enumeradas. A sonda usou apenas a abertura de handles do Windows. O auxiliar original iniciou com a mesma política, manteve-se em execução durante a observação e escutou na porta 3814. A sessão tinha zero capacidades adicionais, não enviou pedidos ao auxiliar e preservou as 11 entradas Plug and Play.

O executável desktop original encerrou com código 1 antes de abrir a janela no AppContainer. A causa interna permanece indeterminada. [Isolamento AppContainer](https://learn.microsoft.com/en-us/windows/win32/secauthz/implementing-an-appcontainer) · [Abertura de coleções HID](https://learn.microsoft.com/en-us/windows-hardware/drivers/hid/opening-hid-collections)

## Abertura desktop pelo Sandboxie Plus

O Sandboxie Plus 1.19.2 permitiu abrir a entrada desktop original com o teclado conectado e suas interfaces bloqueadas. As regras explícitas `ClosedFilePath` foram aplicadas apenas à caixa de homologação. A sonda dentro dessa caixa recebeu `ERROR_ACCESS_DENIED` em 48 tentativas de obter handles para 12 interfaces. Ela chamou apenas `CreateFileW` com `OPEN_EXISTING` e fechou imediatamente qualquer handle concedido. A opção geral `RestrictDevices` permaneceu desligada, pois esse build exige certificado para usá-la. A configuração `DisableMitigationClearing=y` preservou as mitigações de processo.

Com as mesmas regras, o desktop abriu uma janela responsiva e o auxiliar nativo iniciou na porta 3814. A API do Sandboxie confirmou que ambos permaneceram na caixa. As 11 entradas Plug and Play continuaram presentes, e os processos foram encerrados ao fim da observação. Essa validação cobre abertura desktop e inicialização do auxiliar sob bloqueio. O acesso físico dos editores requer o ensaio de transporte apropriado. [Versão do Sandboxie Plus](https://github.com/sandboxie-plus/Sandboxie/releases/tag/v1.19.2) · [Regras de acesso](https://sandboxie-plus.com/sandboxie/resourceaccesssettings/)

A implementação usa os mecanismos documentados de isolamento do Electron. [Acesso a dispositivos](https://www.electronjs.org/docs/latest/tutorial/devices) · [API de sessões](https://www.electronjs.org/docs/latest/api/session)

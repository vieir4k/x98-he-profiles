# Benchmark de perfis / Profile benchmark

## Português

| Referência | Como funciona | Aplicação no X98 HE |
| --- | --- | --- |
| [Wooting Wootility 5](https://wooting.io/wootility/changelogs/5.0.0) | Perfis pessoais podem ser associados a um dispositivo. A interface indica os atalhos de troca dos perfis a bordo. | Manter a biblioteca local acessível ao lado dos slots e conservar a indicação Fn. |
| [Corsair iCUE](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode) | A quantidade de slots acompanha a capacidade do dispositivo. Gravar em um slot ocupado exige liberar a posição ou sobrescrever. | Exibir quatro slots fixos, pedir confirmação e manter a versão anterior na biblioteca. |
| [Logitech G HUB](https://support.logi.com/hc/pl/articles/26234770570775-Getting-Started-Logitech-G-HUB) | Oferece perfis por aplicativo, duplicação e modo de memória interna. | Priorizar duplicação manual e considerar troca por aplicativo depois de validar o comportamento em segundo plano. |

**Implementado:** biblioteca pesquisável, importação e exportação JSON, exclusão local, cópia para um slot escolhido, preservação da versão anterior e indicação do slot ativo.

**Próximas melhorias:** comparar um backup com o conteúdo do slot antes de gravar, guardar histórico de versões e oferecer duplicação com nome próprio. A troca automática por jogo depende de testes de foco e concorrência. Um backup mais amplo depende de leitura e restauração verificadas de cada camada RGB e Fn.

## English

| Reference | Workflow | X98 HE adaptation |
| --- | --- | --- |
| [Wooting Wootility 5](https://wooting.io/wootility/changelogs/5.0.0) | Personal profiles can be assigned to a device. The interface shows onboard switching shortcuts. | Keep the PC library next to the device slots and retain visible Fn guidance. |
| [Corsair iCUE](https://help.corsair.com/hc/en-us/articles/360043423432-iCUE-How-to-configure-hardware-profiles-Device-Memory-Mode) | Available onboard slots depend on the device. An occupied slot must be cleared or overwritten. | Show four fixed slots, confirm replacement, and keep the previous backup in the library. |
| [Logitech G HUB](https://support.logi.com/hc/pl/articles/26234770570775-Getting-Started-Logitech-G-HUB) | Offers per-app profiles, duplication, and onboard memory mode. | Prioritize manual duplication and consider app-based switching after background behavior is tested. |

**Implemented:** searchable library, JSON import and export, local deletion, copying to a chosen slot, preservation of the previous backup, and active slot indication.

**Next improvements:** preview the differences before writing to a slot, retain a version history, and duplicate with a new name. Automatic game switching needs focus and concurrency testing. Broader backups require verified read and restore support for each RGB and Fn layer.

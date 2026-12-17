# X98 HE Profiles

[Local version 1.2.2 guide in Portuguese](docs/guia-1.2.2.md) · Public releases may differ.

[Português](README.md) · [Changelog](CHANGELOG.md) · [Benchmark](BENCHMARK.md)

Independent modification for Attack Shark Driver v4 **3.1.12** on Windows, tested on the X98 HE with internal device ID **2964**. This project contains the patch installer, JavaScript, and CSS. Install the official driver separately.

## Download the Windows installer

[![Download Windows installer](https://img.shields.io/badge/Download_installer-Windows-ffd336?style=for-the-badge)](https://github.com/vieir4k/x98-he-profiles/releases/latest/download/X98-HE-Profiles-Setup.exe)

[**Download X98-HE-Profiles-Setup.exe**](https://github.com/vieir4k/x98-he-profiles/releases/latest/download/X98-HE-Profiles-Setup.exe) · [Latest release and SHA-256](https://github.com/vieir4k/x98-he-profiles/releases/latest)

1. Install the official **Attack Shark Driver v4 3.1.12** for Windows and check that it works with your **X98 HE (ID 2964)**. See the [Attack Shark downloads page](https://attackshark.com/pages/driver-download).
2. Quit the driver, including from the Windows notification area. On **Releases**, choose **Assets → X98-HE-Profiles-Setup.exe**.
3. Run the `.exe`, choose **Instalar ou atualizar** (Install or update), and reopen the driver when setup finishes.

To remove the patch, quit the driver, open the same `.exe`, and choose **Restaurar driver original** (Restore original driver). Setup checks the original file hashes and keeps copies for rollback. An official update can overwrite the patch. The executable is unsigned.

![Magnetic switch settings and Rapid Trigger controls](docs/images/switches.png)

## Workspace

- **Keyboard** groups mapping, magnetic switches, advanced keys and other settings. The report rate is in other settings. Fn and macro recording have separate workspaces.
- **Lighting** has effects, per-key editing and saved work. The controls use the driver’s effect list and native color, speed and brightness settings. The shortcuts below the preview lead to magnetic switches, advanced keys and macros.
- Use the top bar for quick switching or open **Gerenciar perfis**. In **Perfis**, select a position to preview it. **Em uso** marks the active slot.
- **Settings** contains version information, updates, startup preferences and a confirmed factory reset. **Account** includes account information and password changes. Click outside the language menu or press Esc to dismiss it.

## Profiles and backups

- The four slots have fixed positions. Select one and click **Ativar perfil** to switch. The static RGB preview uses saved colors. **Editar iluminação** opens the lighting editor for the active slot.
- Choose the slot and open **Importar → Escolher arquivo**. Review changes before applying to the active USB slot. For another slot, prepare a local copy and use **Ativar perfil → Aplicar no teclado**. Four-slot packages are in **Backup**.
- **Mais → Arquivar cópia** keeps other slots in place and preserves the keyboard settings. Select the destination before opening **Histórico → Arquivados** to recover an archived copy.
- **Salvar no teclado** saves app settings to the active slot and keeps a local copy. **Aplicar no teclado** writes the pending copy. Click the profile title to rename. **Mais → Salvar só no PC** captures the profile locally, including the current effect and active RGB layer when available over USB. Other layers, animations and Fn are excluded.
- **Fn + F1–F4**. Review the bindings in the Fn layer before confirming a change. The first connection preserves existing bindings. Turning off profile switching restores the original actions.
- Keep the app open and the keyboard connected over USB to use separate RGB settings per slot. The four slots start with the current RGB on first use. Switching profiles reapplies the selected slot’s effect and active per-key lighting layer.
- **Mais → Restaurar padrões do slot** resets the name, four layers, magnetic settings and lighting of the active USB slot. Without a matching factory reference, it uses the driver defaults and its first lighting preset, multicolor Wave. Other slots, Fn and polling rate are preserved. The reset in Settings affects the entire keyboard.
- While signed in, use **Publicar** on a backup to share key mappings, magnetic settings, and any RGB included in the backup. The confirmation shows whether RGB is included.
- **After reinstalling Windows**, install the driver and mod, connect the X98 HE via USB and sign in with the same account. Activate the destination slot in **Perfis** and choose **Minhas publicações → Usar no slot ativo**. Check the profile and slot, then confirm with **Aplicar no teclado**. A local copy is saved. Profiles without RGB preserve the current lighting. The post must still exist and may be visible to other users.
- Download a profile via **Importar → Explorar a Comunidade**. In **Importar**, select a download and review its destination. The trash button only deletes the local download.

Export backups before reinstalling Windows or clearing app data. The panel accepts v1/v2 individual profiles, v3 four-slot backups, and legacy v1/v2 collections of up to four profiles. Archived profiles export as `attack-shark-x98-he-catalog` v1. The patched panel uses Brazilian Portuguese labels.

### Compare, recover, and troubleshoot

- With the slot active over USB, use **Mais → Revisar cópia do PC**. Review differences, then cancel or choose **Aplicar no teclado**.
- The app checks the slot again and saves its previous contents before writing. **Histórico** keeps up to three versions per slot on the PC. Activate the original slot and choose **Revisar e recuperar**. Recovery uses the same confirmation flow. The snapshot covers the active RGB effect when readable. Other lighting and Fn layers are outside its scope.
- Open **Configurações → Teclado e perfis → Diagnóstico USB** for the connection, firmware, last confirmed slot, and operation timings. **Ler slot ativo** retries the read. **Copiar diagnóstico** copies the report locally.
- Open **Teste rápido** next to **RT Stab** in the Magnetic Switches travel settings. Focus the test area to see the last key and press/release counts. This reports Windows keyboard events. It does not measure physical travel or latency.

[Recovery preview](docs/images/priority-recovery.png) · [USB diagnostics](docs/images/priority-usb.png) · [Quick test](docs/images/priority-quick-test.png)

## Screens

| RGB editor | Keyboard profiles |
| --- | --- |
| ![RGB preview with color and layer controls](docs/images/rgb.png) | ![Four onboard slots and backup actions](docs/images/profiles.png) |

[More screenshots](docs/images) · [RGB editor in a smaller window](docs/images/rgb-compact.png)

In **Light Edit**, **Save Static Light Effect** stores the preview under **My Works**. Enter a name and press Enter or choose **Save**. [View the dialog](docs/images/save-effect.png).

Under **Paint by game**, choose CS2, LoL, Valorant, Rainbow Six Siege, Apex Legends, or Dota 2 to color suggested keys with the pen color. Choosing another game replaces the previous preset and preserves the other preview colors. LoL uses the classic layout as a reference. **Key groups** contains WASD, arrows, numbers and F1–F12. Use **Write to Custom Layer** to send the result to the keyboard.

## Development

`Instalar-Perfis.ps1` patches an existing driver installation. `perfis.mjs` implements the panel and backup formats. `interface.css` contains the styles. Run `node --check perfis.mjs` and validate installation and rollback on a copy of the original files before testing hardware.

Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\setup\Build-Setup.ps1` from the repository root to build the `.exe` under `dist`. The setup source and embedded file list are under `setup/`. To use the script directly, run `Instalar-Perfis.ps1` with `-AppRoot` for a custom path or `-Remover` to restore the original files.

This independent project distributes patch files and documentation. Obtain the official driver, firmware, and vendor assets separately, and keep personal profile exports outside the repository.

The theme adapts shadcn/ui components and tokens to the bundled React runtime. See [the license](SHADCN-LICENSE.md) and [the UI review](REVISAO.md).

## Performance

On the validation PC, median time to open **Magnetic Switches** fell from **1,285 ms to 83 ms** over five entries per build. All 30 consecutive sidebar switches completed. These measurements describe the driver interface and vary by PC. See the [results and measurement method](REVISAO.md).

# X98 HE Profiles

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
- The selector next to the AI button, on the right of the title bar, shows the active slot and profile name. Click to switch slots or manage profiles. Each row has a primary action and a **⋯** menu. **Pronto para gravar** means the imported backup still needs to be written to the keyboard.
- **Settings** contains version information, updates, startup preferences and a confirmed factory reset. **Account** includes account information and password changes. Click outside the language menu or press Esc to dismiss it.

## Profiles and backups

- **Keyboard slots** are the four onboard positions. **Activate** switches the onboard position. The **Active** state follows driver confirmation.
- In **Perfis**, open **⋯ → Importar perfil** on the destination row and select a JSON file. Confirm replacement if needed. To write to the keyboard, activate the slot and choose **Salvar no teclado**. The **Backups** menu includes four-slot transfers and archive export.
- **Remove backup** and replacing a backup keep the previous version in the exportable archive. The onboard configuration changes when you restore the backup to the keyboard.
- **Salvar no teclado** writes the imported copy if marked **Pronto para gravar**, or the current app settings otherwise. Confirm the source and target before writing. The app keeps a local copy. Click the name to rename. **Backups → Copiar slot ativo para o PC** only saves to the PC. USB captures include the active RGB effect and applicable per-key layer. Other RGB layers, animations and Fn are excluded.
- **Fn + F1–F4**. On first USB use of Windows Fn layer 1, the mod enables onboard profile switching if all four assignments match the original settings. Initial setup preserves custom bindings. The switch writes immediately without prompting. Turning it off restores the original actions. The app remembers the preference locally until a factory reset. Removing the app does not undo hardware writes.
- While signed in, use **⋯ → Publicar na Comunidade** on a backed-up profile to share key mappings and magnetic settings. The driver asks for confirmation. RGB stays in the JSON backup.
- In **Perfis → Importar da Comunidade**, select a local download and a destination slot. **Copiar para o slot** updates the copy in the app. **Salvar no teclado** writes it to the keyboard. The trash button only removes the local download after confirmation. Manage online posts under **Comunidade → Configurações do teclado → Meus compartilhamentos**.

Export backups before reinstalling Windows or clearing app data. The panel accepts v1/v2 individual profiles, v3 four-slot backups, and legacy v1/v2 collections of up to four profiles. Archived profiles export as `attack-shark-x98-he-catalog` v1. The patched panel uses Brazilian Portuguese labels.

### Compare, recover, and troubleshoot

- Connect by **USB** and activate the target slot. Under **Profiles**, choose **⋯ → Comparar com o teclado** to compare a backup with the device, or choose **Salvar no teclado** to review the changes before confirming. The dialog lists changes by layer and key, plus RGB coverage.
- The app checks the slot again and saves its previous contents before writing. **Backups → Histórico de recuperação** keeps up to three versions per slot on the PC. Activate the original slot and choose **Revisar e recuperar**. Recovery uses the same confirmation flow. The snapshot covers the active RGB effect when readable. Other lighting and Fn layers are outside its scope.
- Open **Diagnóstico USB** in Profiles for the connection, firmware, last confirmed slot, and operation timings. **Ler slot ativo** retries the read. **Copiar diagnóstico** copies the report locally.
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

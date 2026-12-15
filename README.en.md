# X98 HE Profiles

[Português](README.md) · [Changelog](CHANGELOG.md) · [Benchmark](BENCHMARK.md)

Independent modification for Attack Shark Driver v4 **3.1.12** on Windows, tested on the X98 HE with internal device ID **2964**. This project contains the patch installer, JavaScript, and CSS. Install the official driver separately.

The screenshots and setup steps in this README describe the main branch. The package under Releases corresponds to v1.0.0.

![Magnetic switch settings and Rapid Trigger controls](docs/images/switches.png)

## Workspace

- **Keyboard** groups mapping, magnetic switches, advanced keys and other settings. The report rate is in other settings. Fn and macro recording have separate workspaces.
- **Lighting** has effects, per-key editing and saved work. The controls use the driver’s effect list and native color, speed and brightness settings. The shortcuts below the preview lead to magnetic switches, advanced keys and macros.
- The selector next to the AI button, on the right of the title bar, shows the active slot and profile name. Click to switch slots or manage profiles. Each row has a primary action and a **⋯** menu. **Pronto para gravar** means the imported backup still needs to be written to the keyboard.
- **Settings** contains version information, updates, startup preferences and a confirmed factory reset. **Account** includes account information and password changes. Click outside the language menu or press Esc to dismiss it.

## Install and uninstall

1. Confirm that your X98 HE works with Attack Shark Driver v4 **3.1.12**. Quit the app, including from the Windows notification area.
2. Clone the source with `git clone https://github.com/vieir4k/x98-he-profiles.git`. Open PowerShell in the repository folder and run `powershell -NoProfile -ExecutionPolicy Bypass -File .\Instalar-Perfis.ps1`.
3. Open the driver again. To uninstall the patch, quit the driver and run the same command with `-Remover`.

The installer checks the original file hashes, saves copies for rollback, and rejects unsupported builds. Use `-AppRoot` to specify another `resources\app` directory. An official update can overwrite the patch. Use the [Attack Shark downloads page](https://attackshark.com/pages/driver-download) to look for the original driver and check the model and version before installing.

## Profiles and backups

- **Keyboard slots** are the four onboard positions. **Activate** switches the onboard position. The **Active** state follows driver confirmation.
- In **Perfis**, open **⋯ → Importar perfil** on the destination row and select a JSON file. Confirm replacement if needed. To write to the keyboard, activate the slot and choose **Salvar no teclado**. The **Backups** menu includes four-slot transfers and archive export.
- **Remove backup** and replacing a backup keep the previous version in the exportable archive. The onboard configuration changes when you restore the backup to the keyboard.
- **Salvar no teclado** writes the imported copy if marked **Pronto para gravar**, or the current app settings otherwise. Confirm the source and target before writing. The app keeps a local copy. Click the name to rename. **Backups → Copiar slot ativo para o PC** only saves to the PC. USB captures include the active RGB effect and applicable per-key layer. Other RGB layers, animations and Fn are excluded.
- **Fn + F1–F4**. On first USB use of Windows Fn layer 1, the mod enables onboard profile switching if all four assignments match the original settings. Initial setup preserves custom bindings. The switch writes immediately without prompting. Turning it off restores the original actions. The app remembers the preference locally until a factory reset. Removing the app does not undo hardware writes.
- While signed in, use **⋯ → Publicar na Comunidade** on a backed-up profile to share key mappings and magnetic settings. The driver asks for confirmation. RGB stays in the JSON backup.
- In **Perfis → Importar da Comunidade**, select a local download and a destination slot. **Copiar para o slot** updates the copy in the app. **Salvar no teclado** writes it to the keyboard. The trash button only removes the local download after confirmation. Manage online posts under **Comunidade → Configurações do teclado → Meus compartilhamentos**.

Export backups before reinstalling Windows or clearing app data. The panel accepts v1/v2 individual profiles, v3 four-slot backups, and legacy v1/v2 collections of up to four profiles. Archived profiles export as `attack-shark-x98-he-catalog` v1. The patched panel uses Brazilian Portuguese labels.

## Screens

| RGB editor | Keyboard profiles |
| --- | --- |
| ![RGB preview with color and layer controls](docs/images/rgb.png) | ![Four onboard slots and backup actions](docs/images/profiles.png) |

[More screenshots](docs/images) · [RGB editor in a smaller window](docs/images/rgb-compact.png)

In **Light Edit**, **Save Static Light Effect** stores the preview under **My Works**. Enter a name and press Enter or choose **Save**. [View the dialog](docs/images/save-effect.png).

Under **Paint by game**, choose CS2, LoL, VALORANT, Rainbow Six Siege, Apex Legends, or Dota 2 to color suggested keys with the pen color. LoL uses the classic layout as a reference. **Key groups** contains WASD, arrows, numbers and F1–F12. The shortcuts paint the preview. Use **Write to Custom Layer** to send the result to the keyboard.

## Development

`Instalar-Perfis.ps1` patches an existing driver installation. `perfis.mjs` implements the panel and backup formats. `interface.css` contains the styles. Run `node --check perfis.mjs` and validate installation and rollback on a copy of the original files before testing hardware.

This independent project distributes patch files and documentation. Obtain the official driver, firmware, and vendor assets separately, and keep personal profile exports outside the repository.

The theme adapts shadcn/ui components and tokens to the bundled React runtime. See [the license](SHADCN-LICENSE.md) and [the UI review](REVISAO.md).

## Performance

On the validation PC, median time to open **Magnetic Switches** fell from **1,285 ms to 83 ms** over five entries per build. All 30 consecutive sidebar switches completed. These measurements describe the driver interface and vary by PC. See the [results and measurement method](REVISAO.md).

# X98 HE Profiles

[Português](README.md) · [Changelog](CHANGELOG.md) · [Benchmark](BENCHMARK.md)

Windows interface for configuring the **Attack Shark X98 HE**. Manage its four onboard profiles, tune magnetic actuation and Rapid Trigger, remap keys, and paint per-key lighting. Setup patches **Attack Shark Driver v4 3.1.12** for model ID **2964**.

## Windows downloads

[![Download Windows installer](https://img.shields.io/badge/Download_installer-Windows-ffd336?style=for-the-badge)](https://github.com/vieir4k/x98-he-profiles/releases/latest/download/X98-HE-Profiles-Setup.exe)

[**Download X98-HE-Profiles-Setup.exe**](https://github.com/vieir4k/x98-he-profiles/releases/latest/download/X98-HE-Profiles-Setup.exe) · [Latest release and SHA-256](https://github.com/vieir4k/x98-he-profiles/releases/latest)

[**Download Attack Shark Driver v4 3.1.12**](https://download.attackshark.pro/ATTACKSHARK/X98PRO/ATTACKSHARKX98PRO.zip) · Official ZIP listed by Attack Shark as X98 PRO.

1. Extract the driver ZIP, run **ATTACK SHARK X98PRO SOFT.exe**, and confirm that it recognizes your **X98 HE (ID 2964)**.
2. Quit the driver, including from the Windows notification area. On **Releases**, choose **Assets → X98-HE-Profiles-Setup.exe**.
3. Run the `.exe`, choose **Instalar ou atualizar** (Install or update), and reopen the driver when setup finishes.

In **Settings**, turn on **Start with Windows** to launch the app directly into the notification area when you sign in.

To remove the patch, quit the driver, open the same `.exe`, and choose **Restaurar driver original** (Restore original driver). Setup checks the original file hashes and keeps copies for rollback. An official update can overwrite the patch. The executable is unsigned.

![X98 HE dashboard with shortcuts to mapping, actuation, RGB lighting, and macros](docs/images/home.png)

## Workspace

- **Keyboard** groups mapping, actuation, advanced keys and the Fn layer. **Macros** is available from the main navigation.
- **RGB Lighting** has Effects, RGB Studio and saved work. Use **Effects** to animate the entire keyboard. In **RGB Studio**, paint keys, adjust color intensity and write a layer to send its static colors and intensity to the keyboard.
- Use the top bar for quick switching or open **Gerenciar perfis**. In **Perfis**, select a position to preview it. **Em uso** marks the active slot.
- **Device** groups USB settings, version information, Quick Test, Calibration and recovery options. **Settings** holds app preferences. Open **Account** from the main navigation.

## Profiles and backups

- The four slots have fixed positions. Select one and click **Ativar perfil** to switch. The static RGB preview uses saved colors. **Editar iluminação** opens the lighting editor for the active slot.
- Choose the slot and open **Importar → Escolher arquivo**. Review changes before applying to the active USB slot. For another slot, prepare a local copy and use **Ativar perfil → Aplicar no teclado**. Four-slot packages are in **Backup**.
- **Mais → Arquivar cópia** keeps other slots in place and preserves the keyboard settings. Select the destination before opening **Histórico → Arquivados** to recover an archived copy.
- **Salvar no teclado** saves app settings to the active slot and keeps a local copy. **Aplicar no teclado** writes the pending copy. Click the profile title to rename. **Mais → Salvar só no PC** captures the profile locally, including the current effect and active RGB layer when available over USB. Other layers, animations and Fn are excluded.
- **Fn + F1–F4**. Review the bindings in the Fn layer before confirming a change. The first connection preserves existing bindings. Turning off profile switching restores the original actions.
- Keep the app open and the keyboard connected over USB to use separate RGB settings per slot. The four slots start with the current RGB on first use. Switching profiles reapplies the selected slot’s effect and active per-key lighting layer.
- **Mais → Restaurar padrões do slot** resets the name, four layers, magnetic settings and lighting of the active USB slot. Without a matching factory reference, it uses the driver defaults and its first lighting preset, multicolor Wave. Other slots, Fn and polling rate are preserved. **Dispositivo → Restaurar teclado de fábrica** affects the entire keyboard.
- While signed in, use **Publicar** on a backup to share key mappings, magnetic settings, and any RGB included in the backup. The confirmation shows whether RGB is included.
- **After reinstalling Windows**, install the driver and mod, connect the X98 HE via USB and sign in with the same account. Activate the destination slot in **Perfis** and choose **Minhas publicações → Usar no slot ativo**. Check the profile and slot, then confirm with **Aplicar no teclado**. A local copy is saved. Profiles without RGB preserve the current lighting. The post must still exist and may be visible to other users.
- Download a profile via **Importar → Explorar a Comunidade**. In **Importar**, select a download and review its destination. The trash button only deletes the local download.

Export backups before reinstalling Windows or clearing app data. The panel accepts v1/v2 individual profiles, v3 four-slot backups, and legacy v1/v2 collections of up to four profiles. Archived profiles export as `attack-shark-x98-he-catalog` v1. The patched panel uses Brazilian Portuguese labels.

### Compare, recover, and troubleshoot

- With the slot active over USB, use **Mais → Revisar cópia do PC**. Review differences, then cancel or choose **Aplicar no teclado**.
- The app checks the slot again and saves its previous contents before writing. **Histórico** keeps up to three versions per slot on the PC. Activate the original slot and choose **Revisar e recuperar**. Recovery uses the same confirmation flow. The snapshot covers the active RGB effect when readable. Other lighting and Fn layers are outside its scope.
- Open **Dispositivo → Conexão USB** to check the keyboard's polling rate and diagnostic details.
- Open **Dispositivo → Teste rápido** to check key input and simultaneous presses. Open **Dispositivo → Calibração** to follow per-key calibration progress and see estimated travel in the same 3D panel.

[USB connection](docs/images/priority-usb.png) · [Quick Test](docs/images/priority-quick-test.png) · [Calibration](docs/images/calibration.png)

## Screens

| Key mapping | Actuation and Rapid Trigger |
| --- | --- |
| ![Star Black keyboard with the key assignment inspector](docs/images/mapping.png) | ![Keyboard and actuation controls](docs/images/switches.png) |

| RGB Studio | Keyboard profiles |
| --- | --- |
| ![RGB preview with color and layer controls](docs/images/rgb.png) | ![Four onboard slots and backup actions](docs/images/profiles.png) |

[RGB effects](docs/images/lighting.png) · [RGB Studio in a smaller window](docs/images/rgb-compact.png) · [Settings](docs/images/settings.png)

Screenshots show version 1.4.0 in protected mode with sample profiles.

In **RGB Studio**, choose a game preset such as CS2, LoL or Valorant to paint the suggested keys. Use the zones and fills menu for groups such as WASD or arrow keys. Save the painting under **My Works** to keep a copy on the PC.

## Development

`Instalar-Perfis.ps1` patches an existing driver installation. `perfis.mjs` implements the panel and backup formats. `interface.css` contains the styles. Run `node --check perfis.mjs` and validate installation and rollback on a copy of the original files before testing hardware.

Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\setup\Build-Setup.ps1` from the repository root to build the `.exe` under `dist`. The setup source and embedded file list are under `setup/`. To use the script directly, run `Instalar-Perfis.ps1` with `-AppRoot` for a custom path or `-Remover` to restore the original files.

This independent project distributes patch files and documentation. Obtain the official driver, firmware, and vendor assets separately, and keep personal profile exports outside the repository.

The theme adapts shadcn/ui components and tokens to the bundled React runtime. See [the license](SHADCN-LICENSE.md) and [the UI review](REVISAO.md).

## Performance

On the same PC, the median of 11 **Keyboard** tab switches fell from **125 ms in 1.3.3 to 50 ms in 1.4.0**. The test measured from click to the active tab and Star Black diagram being ready in a 1,400 × 900 window in protected mode. This measures interface performance. The [historical benchmark](BENCHMARK.md) covers previous releases.

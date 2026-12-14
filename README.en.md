# X98 HE Profiles

[Download the latest release](https://github.com/vieir4k/x98-he-profiles/releases/latest) · [Português](README.md) · [Changelog](CHANGELOG.md) · [Benchmark](BENCHMARK.md)

Independent modification for Attack Shark Driver v4 **3.1.12** on Windows, tested on the X98 HE with internal device ID **2964**. This project contains the patch installer, JavaScript, and CSS. Install the official driver separately.

## Install and uninstall

1. Confirm that your X98 HE works with Attack Shark Driver v4 **3.1.12**. Quit the app, including from the Windows notification area.
2. Download and extract `Attack-Shark-X98-HE-Perfis-e-PTBR.zip` from the release page. Open PowerShell in the extracted folder and run `powershell -ExecutionPolicy Bypass -File .\Instalar-Perfis.ps1`.
3. Open the driver again. To uninstall the patch, quit the driver and run the same command with `-Remover`.

The installer checks the original file hashes, saves copies for rollback, and rejects unsupported builds. Use `-AppRoot` to specify another `resources\app` directory. An official update can overwrite the patch. Use the [Attack Shark downloads page](https://attackshark.com/pages/driver-download) to look for the original driver and check the model and version before installing.

## Profiles and backups

- **Keyboard slots** are the four onboard positions. **Activate** switches the onboard position. The **Active** state follows driver confirmation.
- The **Import JSON** icon is available on each of the four rows. Confirm replacement if the slot already has a backup. To write the settings to the keyboard, activate the slot and select **Apply to keyboard** in that row.
- **Remove backup** and replacing a backup keep the previous version in the exportable archive. The onboard configuration changes when you restore the backup to the keyboard.
- **Create backup** captures the active slot. Over USB, the backup includes the current effect and the active per-key layer when applicable. Other RGB layers, animations, and the Fn layer are outside this backup.
- **Fn + F1–F4** switches onboard slots when the **Switch profiles** toggle is on and the firmware accepts the setting. Turn it off to restore the four factory shortcuts. The driver window shows the confirmation.
- While signed in, use **Publicar na Comunidade** on a backed-up profile to share key mappings and magnetic settings. The driver asks for confirmation. RGB stays in the JSON backup.
- Download a configuration from the driver's Community page. In **Perfis do teclado → Usar download da Comunidade**, select the configuration and destination slot. Use **Aplicar no teclado** to write it to the keyboard.

Export backups before reinstalling Windows or clearing app data. The panel accepts v1/v2 individual profiles, v3 four-slot backups, and legacy v1/v2 collections of up to four profiles. Archived profiles export as `attack-shark-x98-he-catalog` v1. The patched panel uses Brazilian Portuguese labels.

## Development

`Instalar-Perfis.ps1` patches an existing driver installation. `perfis.mjs` implements the panel and backup formats. `interface.css` contains the styles. Run `node --check perfis.mjs` and validate installation and rollback on a copy of the original files before testing hardware.

This independent project distributes patch files and documentation. Obtain the official driver, firmware, and vendor assets separately, and keep personal profile exports outside the repository.

# X98 HE Profiles

[Português](README.md) · [Benchmark and roadmap](BENCHMARK.md)

Independent modification for Attack Shark Driver v4 **3.1.12** on Windows, tested on the X98 HE with internal device ID **2964**. This project contains the patch installer, JavaScript, and CSS. Install the official driver separately.

## Install and uninstall

1. Install the supported official driver and quit it, including from the Windows notification area.
2. Open PowerShell in the project folder and run `powershell -ExecutionPolicy Bypass -File .\Instalar-Perfis.ps1`.
3. Open the driver again. To uninstall the patch, quit the driver and run the same command with `-Remover`.

The installer checks the original file hashes, saves copies for rollback, and rejects unsupported builds. Use `-AppRoot` to specify another `resources\app` directory. An official update can overwrite the patch.

## Profiles and backups

- **Keyboard slots** are the four onboard positions. **Activate** switches the onboard position. The **Active** state follows driver confirmation.
- **Import JSON** is available on each of the four rows. Confirm replacement if the slot already has a backup. To write the settings to the keyboard, activate the slot and select **Restore to keyboard** under **Options**.
- **Remove backup** and replacing a backup keep the previous version in the exportable archive. The onboard configuration changes when you restore the backup to the keyboard.
- **Save from keyboard** captures the active slot. Over USB, RGB capture includes the current effect and the active per-key layer when applicable. Other RGB layers, animations, and the Fn layer are outside this backup.
- **Fn + F1–F4** switches onboard slots when the **Switch profiles** toggle is on and the firmware accepts the setting. Turn it off to restore the four factory shortcuts. The driver window shows the confirmation.

Export backups before reinstalling Windows or clearing app data. The panel accepts v1/v2 individual profiles, v3 four-slot backups, and legacy v1/v2 collections of up to four profiles. Archived profiles export as `attack-shark-x98-he-catalog` v1. The patched panel uses Brazilian Portuguese labels.

## Development

`Instalar-Perfis.ps1` patches an existing driver installation. `perfis.mjs` implements the panel and backup formats. `interface.css` contains the styles. Run `node --check perfis.mjs` and validate installation and rollback on a copy of the original files before testing hardware.

This independent project distributes patch files and documentation. Obtain the official driver, firmware, and vendor assets separately, and keep personal profile exports outside the repository.

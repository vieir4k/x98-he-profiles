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
- **PC library** stores additional profiles as local storage allows. Import JSON, search by name, export individual copies, and remove local entries.
- **Copy to slot** places a backup in the chosen position and keeps any previous backup in the library. Activate the destination and choose **Restore** from its options to write the backup to the keyboard.
- **Remove backup** takes the saved copy off the slot and keeps it in the PC library. Delete from the library to reclaim local storage. Both actions preserve the configuration already stored on the keyboard.
- **Save from keyboard** captures the active slot. Over USB, RGB capture includes the current effect and the active per-key layer when applicable. Other RGB layers, animations, and the Fn layer are outside this backup.
- **Fn + F1–F4** can switch onboard slots when **Switch profiles** is configured and accepted by the firmware. The driver window shows the confirmation.

Export backups before reinstalling Windows or clearing app data. The panel accepts v1/v2 individual profiles and v3 four-slot backups. The PC library accepts legacy v1/v2 collections and its own `attack-shark-x98-he-catalog` v1 format. The patched panel uses Brazilian Portuguese labels.

## Development

`Instalar-Perfis.ps1` patches an existing driver installation. `perfis.mjs` implements the panel, library, and backup formats. `interface.css` contains the styles. Run `node --check perfis.mjs` and validate installation and rollback on a copy of the original files before testing hardware.

This independent project distributes patch files and documentation. Obtain the official driver, firmware, and vendor assets separately, and keep personal profile exports outside the repository.

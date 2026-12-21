# Windows x64 setup program

The setup program is per-user and signed. It contains Fieldglass, the modified RustyFiles host with DirectLook and the Dock guard, the Microsoft Visual C++ runtime, and license notices. During installation it downloads the EmbeddingGemma 2 model, the llama.cpp runtime, FFmpeg and Poppler from their publishers at fixed versions. It verifies each file's SHA-256 and stops if one does not match. The pinned addresses and hashes are in [Fieldglass.iss](Fieldglass.iss). The program redistributes none of these tools.

Start **RustyFiles with Fieldglass Beta** and add a small folder in **Settings → Search → File search and index**. Run only one beta installation per account. If the source beta is installed, first use its uninstall script and move its retained profile aside. The setup program refuses to overwrite a source installation. To upgrade, uninstall the previous beta first. Your index and settings are kept.

Choose **Quit** from the RustyFiles Beta tray icon to exit the background app, close DirectLook and use **Installed apps → Fieldglass Beta → Uninstall**. This removes the program, shortcut, tools and model. The index, runtime logs and settings remain under `%LOCALAPPDATA%\FieldglassBeta`. Remove indexed folders in Settings first if you want their contents cleared.

## Building the setup program

Use Windows x64 with PowerShell 7.2 or newer, Rust 1.100.1 MSVC and Inno Setup 6.7.3. Build from a short path without spaces, and use a clean, newly created staging directory. Never pass a live profile as the stage.

1. Create a RustyFiles checkout at the revision in [the source guide](../rustyfiles/README.md) and apply the patch. Set `RUSTFLAGS` to `-C target-feature=+crt-static --remap-path-prefix=<home>=~ --remap-path-prefix=<build root>=build -C link-arg=/PDBALTPATH:%_PDB%`, plus `CARGO_PROFILE_FAST_OPT_LEVEL=1` and `CARGO_PROFILE_FAST_INCREMENTAL=false`. Then run `cargo +1.100.1 build --profile fast --locked -p rf-app -p rf-shellguard --bins`.
2. With the same `RUSTFLAGS`, run `cargo +1.100.1 build --locked --release --manifest-path backend/Cargo.toml` for the provider.
3. Run `./installer/stage.ps1 -Stage <fresh-directory> -HostCheckout <rustyfiles-checkout> -HostBuild <checkout>/target/fast -Provider backend/target/release/fieldglass.exe -Crt <VC/Redist/MSVC/<version>/x64/Microsoft.VC14x.CRT>`. It copies the four executables and the runtime, and writes `THIRD-PARTY-NOTICES.txt` for every Rust crate compiled into them. It refuses executables that contain your user name.
4. Run `./installer/package.ps1 -Stage <stage> -Output <output-directory> -Sign <path-to-sign.py>`. The signing script is called as `python <sign.py> <file>` for the four executables, the setup program and its uninstaller. Leave out `-Sign` for an unsigned local test build. Publish the `.sha256` file with the setup program.
5. Test on a disposable Windows account or in Windows Sandbox, never on an account with a beta profile. `./installer/smoke.ps1 -Setup <absolute-setup-path>` installs the beta, indexes sample files, searches them, opens and closes the app, then uninstalls it. Run `./installer/test-disconnect.ps1 -Provider <fieldglass.exe>` separately for the loopback SMB test. It needs an existing local Users share and an unused Y drive.

When you change a pinned download, update its address, `ExternalSize` and `Hash` together, and check the file layout the following `{tmp}` lines expect.

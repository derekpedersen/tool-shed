# Rust

Module for the Rust stable toolchain, installed and managed through the official per-user `rustup` toolchain manager.

## Files

- `install.sh`: install Rust through the shared module runtime.
- `uninstall.sh`: preserve user-managed Rust state and report that it remains installed.
- `install.ps1`: Windows PowerShell install entrypoint.
- `uninstall.ps1`: Windows PowerShell uninstall entrypoint.
- `update.sh`: update Rust using the standalone module updater.
- `update.ps1`: Windows PowerShell update entrypoint.

## Usage

From the repository root:

```bash
bash ./.scripts/install.sh rust
bash ./.scripts/install.sh rustup
bash ./.scripts/uninstall.sh rust
bash rust/update.sh
```

On Windows, run the module entrypoints from PowerShell:

```powershell
pwsh ./rust/install.ps1
pwsh ./rust/uninstall.ps1
```

## Toolchain behavior

A fresh installation selects the stable toolchain. Existing rustup installations keep their current default. Cargo's `bin` directory is added to the current installer process PATH; rustup also manages the shell-profile PATH setup during first-time installation.

Uninstall intentionally does not run `rustup self uninstall` or remove `~/.rustup` or `~/.cargo`. Those directories may contain toolchains, configuration, and binaries managed outside this repository.

On Windows, the Rust module is ordered after the `cpp` module in bundles so the MSVC linker and SDK are present for Rust's default MSVC target.

For Linux and Windows package-manager detection, the installer checks `rustc` presence so existing toolchains are recognized even when a package-manager record is missing.

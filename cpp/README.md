# C/C++ Build Tools

Module for native C and C++ compiler toolchains. It does not install CMake or Ninja.

## Files

- `install.sh`: install C/C++ tools through the shared module runtime.
- `uninstall.sh`: uninstall the package where safely supported.
- `install.ps1`: Windows PowerShell install entrypoint.
- `uninstall.ps1`: Windows PowerShell uninstall entrypoint.
- `update.sh`: update C/C++ tools using the standalone module updater.
- `update.ps1`: Windows PowerShell update entrypoint.

## Usage

From the repository root:

```bash
bash ./.scripts/install.sh cpp
bash ./.scripts/install.sh 'c++'
bash ./.scripts/uninstall.sh cpp
bash ./.scripts/update.sh cpp
```

To update using the standalone script:

```bash
bash cpp/update.sh
```

On Windows, run the module entrypoints from PowerShell:

```powershell
pwsh ./cpp/install.ps1
pwsh ./cpp/uninstall.ps1
```

## Platforms

- Debian-based Linux: `build-essential`.
- macOS: Apple Command Line Tools. macOS asks for confirmation to start the system-managed installation.
- Windows: Visual Studio 2022 Build Tools with the C++ workload and Windows 11 SDK. This downloads a substantial toolchain.

Uninstall removes the Debian package or Visual Studio Build Tools package when present. Apple Command Line Tools are left installed because they are system-managed and may be shared with other software.

On macOS, if `cc` is already available in `PATH`, install treats the toolchain as already installed and does not force a Homebrew install.

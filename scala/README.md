# Scala

Module for the Scala 3 toolchain using Scala CLI. Scala CLI provides a REPL and can compile, run, test, and package Scala sources. It also supports Java sources.

## Files

- `install.sh`: install Scala CLI through the shared module runtime.
- `uninstall.sh`: uninstall Scala CLI without deleting its caches.
- `install.ps1`: Windows PowerShell install entrypoint.
- `uninstall.ps1`: Windows PowerShell uninstall entrypoint.
- `update.sh`: update Scala CLI using the standalone module updater.
- `update.ps1`: Windows PowerShell update entrypoint.

## Usage

From the repository root:

```bash
bash ./.scripts/install.sh scala
bash ./.scripts/install.sh scala-cli
bash ./.scripts/uninstall.sh scala
bash scala/update.sh
```

Run Scala code with the `scala-cli` command:

```bash
scala-cli run Hello.scala
scala-cli repl
```

On Windows, run the module entrypoints from PowerShell:

```powershell
pwsh ./scala/install.ps1
pwsh ./scala/uninstall.ps1
```

## Platforms

- macOS: Homebrew formula `scala-cli`.
- Windows: `VirtusLab.ScalaCLI` through winget.
- Linux: no package-manager mapping is currently defined in the shared catalog, so standalone install is skipped.

The `full` and `ai` bundles install Java before Scala CLI. Scala CLI may download compiler and JVM artifacts on first use; those caches are preserved when the tool is uninstalled.

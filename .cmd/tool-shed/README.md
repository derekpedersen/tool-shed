# Tool Shed Go Runtime

The Go CLI provides an alternative to the Shell runtime. Root scripts select the runtime; `.scripts/` contains the shell-only operations. Go runtime selectors try a matching prebuilt binary before falling back to Shell, and refresh a stale cached binary once before legacy compatibility fallback.

## Usage

```bash
./tool-shed list
./tool-shed install full --dry-run
./tool-shed --runtime go --backend native list cloud
TOOL_SHED_NO_PROMPT=1 ./tool-shed uninstall cloud --dry-run
```

For automation, set `TOOL_SHED_NO_PROMPT=1` and pass explicit targets. Root PowerShell entrypoints route Windows operations to the canonical Bash scripts through Bash.

## Prebuilt binaries

Artifacts and checksums are published in [`.bin/tool-shed`](../../.bin/tool-shed). Downloaded binaries are cached in `$HOME/.tool-shed/bin` by default.

| Device or environment | Typical OS / CPU | Binary artifact |
| --- | --- | --- |
| Intel Mac | macOS, x86_64 / amd64 | [tool-shed-darwin-amd64](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-darwin-amd64) |
| Apple Silicon Mac | macOS, arm64 / aarch64 | [tool-shed-darwin-arm64](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-darwin-arm64) |
| Standard Linux x64 VM/server | Linux, x86_64 / amd64 | [tool-shed-linux-amd64](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-linux-amd64) |
| Linux ARM64 host | Linux, arm64 / aarch64 | [tool-shed-linux-arm64](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-linux-arm64) |
| Raspberry Pi 32-bit (newer) | Linux, ARMv7 | [tool-shed-linux-armv7](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-linux-armv7) |
| Raspberry Pi 32-bit (older) | Linux, ARMv6 | [tool-shed-linux-armv6](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-linux-armv6) |
| Legacy Linux ARM | Linux, ARMv5 | [tool-shed-linux-armv5](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-linux-armv5) |
| Legacy Linux x86 32-bit | Linux, i386 / i686 | [tool-shed-linux-386](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-linux-386) |
| RISC-V Linux boards (for example BeagleV) | Linux, riscv64 | [tool-shed-linux-riscv64](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-linux-riscv64) |
| Windows x64 | Windows, x86_64 / amd64 | [tool-shed-windows-amd64.exe](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-windows-amd64.exe) |
| Windows ARM64 | Windows, arm64 / aarch64 | [tool-shed-windows-arm64.exe](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-windows-arm64.exe) |
| Windows x86 32-bit | Windows, i386 / i686 | [tool-shed-windows-386.exe](https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-windows-386.exe) |

Classic Arduino-class microcontrollers are not supported targets for this CLI binary.

### Download and verify

For example, on Linux x64, with `shasum` installed:

```bash
curl -fsSL https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/tool-shed-linux-amd64 -o tool-shed
curl -fsSL https://raw.githubusercontent.com/derekpedersen/tool-shed/main/.bin/tool-shed/SHA256SUMS -o SHA256SUMS
expected=$(awk '$2 == ".bin/tool-shed/tool-shed-linux-amd64" { print $1 }' SHA256SUMS)
actual=$(shasum -a 256 tool-shed | awk '{ print $1 }')
if [[ -n "$expected" && "$expected" == "$actual" ]]; then
  chmod +x ./tool-shed && ./tool-shed list
else
  echo "Checksum verification failed" >&2
fi
```

## Releases

When changing Go runtime behavior in `.cmd/tool-shed` or other Go CLI code, regenerate and commit prebuilt artifacts before merging so bootstrap users receive the same behavior:

```bash
make go-release-artifacts
git add .bin/tool-shed
git commit -m "release: refresh tool-shed binaries"
```

This updates all OS/architecture binaries and rewrites `.bin/tool-shed/SHA256SUMS`.
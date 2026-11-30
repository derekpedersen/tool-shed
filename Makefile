SHELL := /bin/bash
.SHELLFLAGS := -euo pipefail -c

.DEFAULT_GOAL := help

.PHONY: help verify-fast smoke-updates smoke go-build-local go-runtime-smoke go-release-artifacts verify-all ci

BUNDLES := full cloud services ai software-developer data-science
TOOLSHED_RELEASE_DIR := .bin/tool-shed
TOOLSHED_RELEASE_TARGETS := darwin/amd64 darwin/arm64 linux/amd64 linux/arm64 linux/386 linux/arm/v5 linux/arm/v6 linux/arm/v7 linux/riscv64 windows/amd64 windows/arm64 windows/386

help:
	@echo "Tool Shed Make targets"
	@echo
	@echo "Artifact generation"
	@echo "  make go-release-artifacts  Regenerate commit-ready Go binaries and SHA256SUMS"
	@echo
	@echo "Verification"
	@echo "  make verify-fast           Fast shell/runtime structure validation"
	@echo "  make smoke-updates         Mocked update safety tests"
	@echo "  make smoke                 Bundle and module dry-run smoke tests"
	@echo "  make go-runtime-smoke      Root wrapper and runtime mode smoke checks"
	@echo "  make verify-all            Full validation suite"
	@echo "  make ci                    CI validation suite"

verify-all: verify-fast smoke go-runtime-smoke

ci: verify-fast smoke go-runtime-smoke

verify-fast:
	@bash -lc 'set -euo pipefail; \
		test -f .bash/install.sh; \
		test -f .bash/uninstall.sh; \
		test -f .scripts/install.sh; \
		test -f .scripts/uninstall.sh; \
		test -f .scripts/update.sh; \
		bash -n update.sh; \
		bash -n list.sh; \
		bash -n uninstall.sh; \
		test -f .scripts/list.sh; \
		test -f list.ps1; \
		test -d helm; \
		for f in .bash/*.sh; do echo "  - $$f"; bash -n "$$f"; done; \
		for f in .modules/*.sh; do echo "  - $$f"; bash -n "$$f"; done; \
		for f in */install.sh */uninstall.sh */update.sh */bash.sh; do if [[ -f "$$f" ]]; then echo "  - $$f"; bash -n "$$f"; fi; done; \
		for f in helm/*.sh; do echo "  - $$f"; bash -n "$$f"; done; \
		for f in */install.sh */uninstall.sh */update.sh; do \
			if grep -Eq "\.scripts/(install|uninstall|update|list)\.sh|\.scripts/(module-runtime|update-runtime|install|uninstall|update|list)\.sh" "$$f"; then echo "Central controller dependency: $$f"; exit 1; fi; \
		done; \
		stale_suffix=".windows"".ps1"; \
		if grep -R -n --exclude-dir=.git --exclude-dir=.bin --include='*' "$$stale_suffix" .; then echo "Stale $${stale_suffix} wrapper reference found"; exit 1; fi; \
		stale_install="install"".windows"".ps1"; stale_uninstall="uninstall"".windows"".ps1"; \
		for f in */"$$stale_install" */"$$stale_uninstall"; do if [[ -e "$$f" ]]; then echo "Stale wrapper name: $$f"; exit 1; fi; done; \
		for f in */install.ps1 */uninstall.ps1; do \
			if [[ -f "$$f" ]]; then \
				module=$$(dirname "$$f"); \
				[[ -f "$$module/install.ps1" ]] || { echo "Missing $$module/install.ps1"; exit 1; }; \
				[[ -f "$$module/uninstall.ps1" ]] || { echo "Missing $$module/uninstall.ps1"; exit 1; }; \
			fi; \
		done; \
		for f in */update.sh; do \
			module=$$(dirname "$$f"); \
			[[ -f "$$module/update.ps1" ]] || { echo "Missing $$module/update.ps1"; exit 1; }; \
		done; \
		tmpdir=$$(mktemp -d); \
		chart_tmp="$$tmpdir/chart.yaml"; \
		printf "%s\n" \
			"apiVersion: v2" \
			"name: demo" \
			"description: temp fixture for CI validation" \
			"version: 0.1.0" \
			"appVersion: old" > "$$chart_tmp"; \
		expected_sha=$$(git rev-parse HEAD); \
		CHART_FILE="$$chart_tmp" bash ./helm/set-version.sh; \
		echo "Resulting chart fixture:"; \
		cat "$$chart_tmp"; \
		grep -Eq "^version: [0-9]{4}[.][0-9]{2}[.][0-9]{2}[.][0-9]{4}$$" "$$chart_tmp"; \
		grep -Eq "^appVersion: $${expected_sha}$$" "$$chart_tmp"; \
		rm -rf "$$tmpdir"'

smoke-updates:
	@bash ./.scripts/update-test.sh

smoke: smoke-updates
	@bash -lc 'set -euo pipefail; \
		for bundle in $(BUNDLES); do echo "Testing install bundle: $$bundle"; bash ./.scripts/install.sh "$$bundle" --dry-run; done; \
		for bundle in $(BUNDLES); do echo "Testing uninstall bundle: $$bundle"; bash ./.scripts/uninstall.sh "$$bundle" --dry-run; done; \
		echo "Testing Julia alias and opt-in placement"; \
		source ./.modules/common.sh; \
		[[ "$$(canonical_tool_name juliaup)" == julia ]]; \
		[[ "$$(resolve_target_tools julia juliaup)" == julia ]]; \
		[[ " $${FULL_BUNDLE[*]} " != *" julia "* && " $${AI_BUNDLE[*]} " != *" julia "* && " $${CLOUD_BUNDLE[*]} " != *" julia "* && " $${SERVICES_BUNDLE[*]} " != *" julia "* ]]; \
		julia_uninstall_output=$$(TOOLS_UNINSTALL_MODULE_INTERNAL=1 bash ./.scripts/uninstall.sh julia --dry-run); \
		[[ "$$julia_uninstall_output" == *"left intact"* ]]; \
		echo "Testing Julia module dry runs"; \
		bash ./.scripts/install.sh julia --dry-run; \
		bash ./.scripts/install.sh juliaup --dry-run; \
		bash ./.scripts/uninstall.sh julia --dry-run; \
		bash ./.scripts/uninstall.sh juliaup --dry-run; \
		echo "Testing Julia module store package mapping"; \
		grep -Fq "winget-store 9NJNWW8PVKMN msstore" julia/install.sh || grep -Fq "winget-store 9NJNWW8PVKMN msstore" ./.modules/catalog.sh; \
		echo "Testing R aliases and bundle order"; \
		source ./.modules/common.sh; \
		[[ "$$(canonical_tool_name R)" == r ]]; \
		[[ "$$(canonical_tool_name r-lang)" == r ]]; \
		assert_python_before_r() { local items=("$$@"); local python_index=-1; local r_index=-1; local index; for index in "$${!items[@]}"; do case "$${items[$$index]}" in python3) python_index=$$index ;; r) r_index=$$index ;; esac; done; [[ $$python_index -ge 0 && $$python_index -lt $$r_index ]]; }; \
		assert_python_before_r "$${FULL_BUNDLE[@]}"; \
		[[ " $${CLOUD_BUNDLE[*]} " != *" r "* && " $${SERVICES_BUNDLE[*]} " != *" r "* ]]; \
		echo "Testing R module dry runs"; \
		for tool in r R r-lang; do bash ./.scripts/install.sh "$$tool" --dry-run; bash ./.scripts/uninstall.sh "$$tool" --dry-run; done; \
		echo "Testing Scala alias and bundle order"; \
		source ./.modules/common.sh; \
		[[ "$$(canonical_tool_name scala-cli)" == scala ]]; \
		assert_java_before_scala() { local items=("$$@"); local java_index=-1; local scala_index=-1; local index; for index in "$${!items[@]}"; do case "$${items[$$index]}" in java) java_index=$$index ;; scala) scala_index=$$index ;; esac; done; [[ $$java_index -ge 0 && $$java_index -lt $$scala_index ]]; }; \
		assert_java_before_scala "$${FULL_BUNDLE[@]}"; \
		[[ " $${CLOUD_BUNDLE[*]} " != *" scala "* && " $${SERVICES_BUNDLE[*]} " != *" scala "* ]]; \
		echo "Testing Scala module dry runs"; \
		bash ./.scripts/install.sh scala --dry-run; \
		bash ./.scripts/install.sh scala-cli --dry-run; \
		bash ./.scripts/uninstall.sh scala --dry-run; \
		bash ./.scripts/uninstall.sh scala-cli --dry-run; \
		echo "Testing Rust/C++ aliases and bundle order"; \
		source ./.modules/common.sh; \
		[[ "$$(canonical_tool_name rustup)" == rust ]]; \
		[[ "$$(canonical_tool_name c++)" == cpp ]]; \
		assert_cpp_before_rust() { local items=("$$@"); local cpp_index=-1; local rust_index=-1; local index; for index in "$${!items[@]}"; do case "$${items[$$index]}" in cpp) cpp_index=$$index ;; rust) rust_index=$$index ;; esac; done; [[ $$cpp_index -ge 0 && $$cpp_index -lt $$rust_index ]]; }; \
		assert_cpp_before_rust "$${FULL_BUNDLE[@]}"; \
		[[ " $${CLOUD_BUNDLE[*]} " != *" cpp "* && " $${CLOUD_BUNDLE[*]} " != *" rust "* ]]; \
		[[ " $${SERVICES_BUNDLE[*]} " != *" cpp "* && " $${SERVICES_BUNDLE[*]} " != *" rust "* ]]; \
		echo "Testing Rust uninstall preservation"; \
		rust_uninstall_output=$$(TOOLS_UNINSTALL_MODULE_INTERNAL=1 bash ./.scripts/uninstall.sh rust --dry-run); \
		[[ "$$rust_uninstall_output" == *"left intact"* ]]; \
		echo "Testing C++ module Windows workload mapping"; \
		grep -Fq "Microsoft.VisualStudio.2022.BuildTools" cpp/install.sh; \
		echo "Testing Rust/C++ module dry runs"; \
		for tool in rust rustup cpp c++; do bash ./.scripts/install.sh "$$tool" --dry-run; bash ./.scripts/uninstall.sh "$$tool" --dry-run; done; \
		echo "Testing Java aliases"; \
		bash ./.scripts/install.sh java --dry-run; \
		bash ./.scripts/install.sh jdk --dry-run; \
		bash ./.scripts/uninstall.sh java --dry-run; \
		bash ./.scripts/uninstall.sh jdk --dry-run; \
		echo "Testing Java macOS uninstall mapping"; \
		TOOL_SHED_OS_OVERRIDE=Darwin TOOLS_UNINSTALL_MODULE_INTERNAL=1 bash ./.scripts/uninstall.sh java --dry-run'; \
		echo "Validating Windows wrapper pairs for modules with explicit Windows branches"; \
		for module in "$$(go list ./... | grep -v /testdata/ | grep -v /vendor/)"; do \
			if grep -q 'windows/amd64' "$$module/go.mod" && ! grep -q 'windows/arm64' "$$module/go.mod"; then \
				echo "  - $$module: missing windows/arm64 branch"; \
				exit 1; \
			fi; \
			if grep -q 'windows/arm64' "$$module/go.mod" && ! grep -q 'windows/amd64' "$$module/go.mod"; then \
				echo "  - $$module: missing windows/amd64 branch"; \
				exit 1; \
			fi; \
		done; \

go-build-local:
	@mkdir -p $(TOOLSHED_RELEASE_DIR)
	@go test ./.cmd/tool-shed ./.cmd/internal/catalog ./.cmd/internal/manifest ./.cmd/internal/nativebackend ./.cmd/internal/resolver ./.cmd/internal/state
	@go build -o $(TOOLSHED_RELEASE_DIR)/tool-shed-local ./.cmd/tool-shed

go-runtime-smoke: go-build-local
	@bash -lc 'set -euo pipefail; \
		echo "Validating root wrappers in shell runtime mode"; \
		bash ./list.sh --runtime shell --help > /dev/null; \
		bash ./update.sh --runtime shell --help > /dev/null; \
		bash ./uninstall.sh --runtime shell --help > /dev/null; \
		echo "Validating root wrappers in go/native runtime mode"; \
		TOOL_SHED_BINARY=./.bin/tool-shed/tool-shed-local bash ./list.sh --runtime go --backend native gh > /dev/null; \
		TOOL_SHED_BINARY=./.bin/tool-shed/tool-shed-local bash ./update.sh --runtime go --backend native --dry-run gh > /dev/null; \
		TOOL_SHED_BINARY=./.bin/tool-shed/tool-shed-local bash ./uninstall.sh --runtime go --backend native gh --dry-run > /dev/null; \
		echo "Validating bootstrap-path wrappers still honor --runtime go"; \
		tmp_root=$$(mktemp -d); \
		trap "rm -rf $$tmp_root" EXIT; \
		cp ./list.sh "$$tmp_root/list.sh"; \
		cp ./update.sh "$$tmp_root/update.sh"; \
		cp ./uninstall.sh "$$tmp_root/uninstall.sh"; \
		bootstrap_list_output=$$(TOOL_SHED_BINARY=./.bin/tool-shed/tool-shed-local bash "$$tmp_root/list.sh" --runtime go --backend native gh 2>&1); \
		[[ "$$bootstrap_list_output" != *"Fetching shell runtime"* ]]; \
		bootstrap_update_output=$$(TOOL_SHED_BINARY=./.bin/tool-shed/tool-shed-local bash "$$tmp_root/update.sh" --runtime go --backend native --dry-run gh 2>&1); \
		[[ "$$bootstrap_update_output" != *"Fetching shell runtime"* ]]; \
		bootstrap_uninstall_output=$$(TOOL_SHED_BINARY=./.bin/tool-shed/tool-shed-local bash "$$tmp_root/uninstall.sh" --runtime go --backend native gh --dry-run 2>&1); \
		[[ "$$bootstrap_uninstall_output" != *"Fetching shell runtime"* ]]; \
		rm -rf "$$tmp_root"'

go-release-artifacts: go-build-local
	@bash -lc 'set -euo pipefail; \
		echo "Building cross-platform tool-shed binaries"; \
		for target in $(TOOLSHED_RELEASE_TARGETS); do \
			goos="$${target%%/*}"; \
			variant="$${target#*/}"; \
			goarch="$$variant"; \
			goarm=""; \
			suffix="$$variant"; \
			case "$$variant" in \
				arm/v5) goarch="arm"; goarm="5"; suffix="armv5" ;; \
				arm/v6) goarch="arm"; goarm="6"; suffix="armv6" ;; \
				arm/v7) goarch="arm"; goarm="7"; suffix="armv7" ;; \
			esac; \
			output="$(TOOLSHED_RELEASE_DIR)/tool-shed-$$goos-$$suffix"; \
			if [[ "$$goos" == "windows" ]]; then output="$$output.exe"; fi; \
			echo "  - $$output"; \
			if [[ "$$goarch" == "arm" && -n "$$goarm" ]]; then \
				GOOS="$$goos" GOARCH="$$goarch" GOARM="$$goarm" go build -o "$$output" ./.cmd/tool-shed; \
			else \
				GOOS="$$goos" GOARCH="$$goarch" go build -o "$$output" ./.cmd/tool-shed; \
			fi; \
		done; \
		echo "Regenerating checksums"; \
		sha_tool=(); \
		if command -v sha256sum >/dev/null 2>&1; then \
			sha_tool=(sha256sum); \
		elif command -v shasum >/dev/null 2>&1; then \
			sha_tool=(shasum -a 256); \
		else \
			echo "Missing checksum tool: expected sha256sum or shasum"; \
			exit 1; \
		fi; \
		checksum_file="$(TOOLSHED_RELEASE_DIR)/SHA256SUMS"; \
		: > "$$checksum_file"; \
		files=( \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-darwin-amd64" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-darwin-arm64" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-linux-386" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-linux-amd64" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-linux-arm64" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-linux-armv5" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-linux-armv6" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-linux-armv7" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-linux-riscv64" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-local" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-windows-386.exe" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-windows-amd64.exe" \
			"$(TOOLSHED_RELEASE_DIR)/tool-shed-windows-arm64.exe" \
		); \
		for file in "$${files[@]}"; do \
			[[ -f "$$file" ]] || { echo "Missing file: $$file"; exit 1; }; \
			"$${sha_tool[@]}" "$$file" >> "$$checksum_file"; \
		done; \
		echo "Wrote $$checksum_file"'

package main

import (
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"strings"

	"github.com/derekpedersen/tool-shed/.cmd/internal/catalog"
	"github.com/derekpedersen/tool-shed/.cmd/internal/manifest"
	"github.com/derekpedersen/tool-shed/.cmd/internal/nativebackend"
	"github.com/derekpedersen/tool-shed/.cmd/internal/resolver"
	"github.com/derekpedersen/tool-shed/.cmd/internal/state"
)

var commandScripts = map[string]string{
	"install":   "install.sh",
	"update":    "update.sh",
	"uninstall": "uninstall.sh",
	"list":      "list.sh",
}

var errHelpRequested = errors.New("help requested")

func main() {
	if err := run(os.Args[1:]); err != nil {
		if errors.Is(err, errHelpRequested) {
			os.Exit(0)
		}
		var exitErr *exec.ExitError
		if errors.As(err, &exitErr) {
			os.Exit(exitErr.ExitCode())
		}
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func runShellCommand(repoRoot string, command string, passthrough []string) error {

	scriptPath := filepath.Join(repoRoot, commandScripts[command])
	if _, err := os.Stat(scriptPath); err != nil {
		if errors.Is(err, os.ErrNotExist) {
			return fmt.Errorf("required script is missing: %s", scriptPath)
		}
		return fmt.Errorf("verify script path %s: %w", scriptPath, err)
	}

	cmd := exec.Command("bash", append([]string{scriptPath}, passthrough...)...)
	cmd.Stdin = os.Stdin
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	cmd.Env = os.Environ()

	return cmd.Run()
}

type parsedArgs struct {
	runtime     string
	backend     string
	command     string
	passthrough []string
}

type nativeOptions struct {
	dryRun          bool
	targets         []string
	allowMajor      bool
	includeServices bool
	yes             bool
	withPackages    bool
	adopt           bool
	list            bool
	verbose         bool
	colorMode       string
	progressMode    string
}

func parseArgs(args []string) (parsedArgs, error) {
	runtime := os.Getenv("TOOL_SHED_RUNTIME")
	if runtime == "" {
		runtime = "shell"
	}
	backend := os.Getenv("TOOL_SHED_BACKEND")
	if backend == "" {
		backend = "shell"
	}

	if len(args) == 0 {
		return parsedArgs{}, usageError("missing command")
	}

	i := 0
	for i < len(args) {
		arg := args[i]
		switch {
		case arg == "--runtime":
			i++
			if i >= len(args) {
				return parsedArgs{}, usageError("--runtime requires a value")
			}
			runtime = args[i]
			i++
		case strings.HasPrefix(arg, "--runtime="):
			runtime = strings.TrimPrefix(arg, "--runtime=")
			i++
		case arg == "--backend":
			i++
			if i >= len(args) {
				return parsedArgs{}, usageError("--backend requires a value")
			}
			backend = args[i]
			i++
		case strings.HasPrefix(arg, "--backend="):
			backend = strings.TrimPrefix(arg, "--backend=")
			i++
		default:
			goto parseCommand
		}
	}

parseCommand:
	if runtime != "shell" && runtime != "go" {
		return parsedArgs{}, usageError(fmt.Sprintf("invalid runtime: %s", runtime))
	}
	if backend != "shell" && backend != "native" {
		return parsedArgs{}, usageError(fmt.Sprintf("invalid backend: %s", backend))
	}
	if i >= len(args) {
		return parsedArgs{}, usageError("missing command")
	}

	command := args[i]
	if command == "-h" || command == "--help" || command == "help" {
		return parsedArgs{}, usageError("")
	}

	if _, ok := commandScripts[command]; !ok {
		return parsedArgs{}, usageError(fmt.Sprintf("unknown command: %s", command))
	}

	return parsedArgs{runtime: runtime, backend: backend, command: command, passthrough: args[i+1:]}, nil
}

func usageError(detail string) error {
	if detail != "" {
		fmt.Fprintln(os.Stderr, detail)
		fmt.Fprintln(os.Stderr)
	}
	fmt.Fprintln(os.Stderr, "Usage:")
	fmt.Fprintln(os.Stderr, "  tool-shed [--runtime shell|go] [--backend shell|native] <command> [args...]")
	fmt.Fprintln(os.Stderr)
	fmt.Fprintln(os.Stderr, "Commands:")
	fmt.Fprintln(os.Stderr, "  install    Install selected bundles/tools")
	fmt.Fprintln(os.Stderr, "  update     Update managed tools")
	fmt.Fprintln(os.Stderr, "  uninstall  Remove selected managed tools")
	fmt.Fprintln(os.Stderr, "  list       Show installed/managed inventory")
	fmt.Fprintln(os.Stderr)
	fmt.Fprintln(os.Stderr, "Examples:")
	fmt.Fprintln(os.Stderr, "  tool-shed install full --dry-run")
	fmt.Fprintln(os.Stderr, "  tool-shed --runtime go --backend native list cloud")
	fmt.Fprintln(os.Stderr, "  TOOL_SHED_NO_PROMPT=1 tool-shed uninstall cloud --dry-run")
	fmt.Fprintln(os.Stderr)
	fmt.Fprintln(os.Stderr, "Environment:")
	fmt.Fprintln(os.Stderr, "  TOOL_SHED_RUNTIME      Default runtime when --runtime is not provided")
	fmt.Fprintln(os.Stderr, "  TOOL_SHED_BACKEND      Default backend when --backend is not provided")
	fmt.Fprintln(os.Stderr, "  TOOL_SHED_NO_PROMPT=1  Disable interactive prompts in shell runtime")

	if detail == "" {
		return errHelpRequested
	}
	return errors.New("invalid arguments")
}

func commandUsageError(command string) error {
	switch command {
	case "install":
		fmt.Fprintln(os.Stderr, "Usage:")
		fmt.Fprintln(os.Stderr, "  tool-shed install [BUNDLE|TOOL ...] [options]")
		fmt.Fprintln(os.Stderr)
		fmt.Fprintln(os.Stderr, "Delegates to install.sh passthrough options such as:")
		fmt.Fprintln(os.Stderr, "  --dry-run, -n       Preview changes without installing")
		fmt.Fprintln(os.Stderr, "  --verbose, -v       Stream command output from current operation")
		fmt.Fprintln(os.Stderr, "  --color MODE        Color output: auto|always|never")
		fmt.Fprintln(os.Stderr, "  --progress MODE     Progress display: auto|on|off")
		fmt.Fprintln(os.Stderr, "Examples:")
		fmt.Fprintln(os.Stderr, "  tool-shed install full --dry-run")
		fmt.Fprintln(os.Stderr, "  tool-shed install cloud")
	case "update":
		fmt.Fprintln(os.Stderr, "Usage:")
		fmt.Fprintln(os.Stderr, "  tool-shed update [BUNDLE|TOOL ...] [options]")
		fmt.Fprintln(os.Stderr)
		fmt.Fprintln(os.Stderr, "Delegates to update.sh passthrough options such as:")
		fmt.Fprintln(os.Stderr, "  --dry-run, -n       Preview updates")
		fmt.Fprintln(os.Stderr, "  --adopt             Record selected existing tools without updating")
		fmt.Fprintln(os.Stderr, "  --allow-major       Allow package major-version changes")
		fmt.Fprintln(os.Stderr, "  --include-services  Include service tools (requires --yes)")
		fmt.Fprintln(os.Stderr, "  --yes               Confirm service-update restart and migration risks")
		fmt.Fprintln(os.Stderr, "  --with-packages     Update recorded Python/Go/Node developer profiles")
		fmt.Fprintln(os.Stderr, "Examples:")
		fmt.Fprintln(os.Stderr, "  tool-shed update --dry-run")
		fmt.Fprintln(os.Stderr, "  TOOL_SHED_NO_PROMPT=1 tool-shed update cloud")
	case "uninstall":
		fmt.Fprintln(os.Stderr, "Usage:")
		fmt.Fprintln(os.Stderr, "  tool-shed uninstall [BUNDLE|TOOL ...] [options]")
		fmt.Fprintln(os.Stderr)
		fmt.Fprintln(os.Stderr, "Delegates to uninstall.sh passthrough options such as:")
		fmt.Fprintln(os.Stderr, "  --dry-run, -n       Preview removals")
		fmt.Fprintln(os.Stderr, "  --yes               Confirm non-interactive removals where required")
		fmt.Fprintln(os.Stderr, "Examples:")
		fmt.Fprintln(os.Stderr, "  tool-shed uninstall cloud --dry-run")
		fmt.Fprintln(os.Stderr, "  TOOL_SHED_NO_PROMPT=1 tool-shed uninstall aws")
	case "list":
		fmt.Fprintln(os.Stderr, "Usage:")
		fmt.Fprintln(os.Stderr, "  tool-shed list [BUNDLE|TOOL ...]")
		fmt.Fprintln(os.Stderr)
		fmt.Fprintln(os.Stderr, "Delegates to list.sh and supports target filtering by bundle or tool.")
		fmt.Fprintln(os.Stderr, "Examples:")
		fmt.Fprintln(os.Stderr, "  tool-shed list")
		fmt.Fprintln(os.Stderr, "  tool-shed list cloud")
	default:
		return usageError(fmt.Sprintf("unknown command: %s", command))
	}
	return errHelpRequested
}

func isHelpToken(arg string) bool {
	return arg == "--help" || arg == "-h" || arg == "help"
}

func isCommandHelpRequest(passthrough []string) bool {
	if len(passthrough) == 0 {
		return false
	}
	return isHelpToken(passthrough[0])
}

func run(args []string) error {
	parsed, err := parseArgs(args)
	if err != nil {
		return err
	}

	if isCommandHelpRequest(parsed.passthrough) {
		return commandUsageError(parsed.command)
	}

	cwd, err := os.Getwd()
	if err != nil {
		return fmt.Errorf("determine working directory: %w", err)
	}

	repoRoot, err := findRepoRoot(cwd)
	hasRepoRoot := err == nil

	if parsed.runtime == "go" {
		if !hasRepoRoot {
			fmt.Fprintln(os.Stderr, "No local tool-shed checkout found; bootstrapping shell runtime from remote scripts.")
			return runRemoteShellCommand(parsed.command, parsed.passthrough)
		}

		if parsed.backend == "native" {
			if err := runNativeBackend(repoRoot, parsed.command, parsed.passthrough); err != nil {
				if errors.Is(err, nativebackend.ErrNoSupportedTools) {
					fmt.Fprintln(os.Stdout, "Falling back to shell backend for compatibility.")
					return runShellCommand(repoRoot, parsed.command, parsed.passthrough)
				}
				return err
			}
			return nil
		}

		switch parsed.command {
		case "install":
			return runInstallGoRuntime(repoRoot, parsed.passthrough)
		case "update":
			return runUpdateGoRuntime(repoRoot, parsed.passthrough)
		case "uninstall":
			return runUninstallGoRuntime(repoRoot, parsed.passthrough)
		case "list":
			return runListGoRuntime(repoRoot, parsed.passthrough)
		default:
			// Go runtime only supports known command names.
		}
	}

	if !hasRepoRoot {
		return runRemoteShellCommand(parsed.command, parsed.passthrough)
	}

	return runShellCommand(repoRoot, parsed.command, parsed.passthrough)
}

func runRemoteShellCommand(command string, passthrough []string) error {
	scriptName, ok := commandScripts[command]
	if !ok {
		return fmt.Errorf("unknown command: %s", command)
	}

	repo := os.Getenv("TOOL_SHED_REPO")
	if repo == "" {
		repo = "derekpedersen/tool-shed"
	}
	ref := os.Getenv("TOOL_SHED_REF")
	if ref == "" {
		ref = "main"
	}

	tmpDir, err := os.MkdirTemp("", "tool-shed-remote-*")
	if err != nil {
		return fmt.Errorf("create temp dir for remote runtime: %w", err)
	}
	defer os.RemoveAll(tmpDir)

	scriptsDir := filepath.Join(tmpDir, ".scripts")
	if err := os.MkdirAll(scriptsDir, 0o755); err != nil {
		return fmt.Errorf("create scripts temp dir: %w", err)
	}

	base := fmt.Sprintf("https://raw.githubusercontent.com/%s/%s/.scripts", repo, ref)
	if err := downloadFile(base+"/common.sh", filepath.Join(scriptsDir, "common.sh"), 0o644); err != nil {
		return err
	}
	if err := downloadFile(base+"/"+scriptName, filepath.Join(scriptsDir, scriptName), 0o755); err != nil {
		return err
	}

	cmd := exec.Command("bash", append([]string{filepath.Join(scriptsDir, scriptName)}, passthrough...)...)
	cmd.Stdin = os.Stdin
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	cmd.Env = append(os.Environ(), "TOOL_SHED_REPO="+repo, "TOOL_SHED_REF="+ref)
	return cmd.Run()
}

func downloadFile(url string, destination string, mode os.FileMode) error {
	resp, err := http.Get(url)
	if err != nil {
		return fmt.Errorf("download %s: %w", url, err)
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return fmt.Errorf("download %s: unexpected status %s", url, resp.Status)
	}

	file, err := os.OpenFile(destination, os.O_CREATE|os.O_TRUNC|os.O_WRONLY, mode)
	if err != nil {
		return fmt.Errorf("write %s: %w", destination, err)
	}
	defer file.Close()

	if _, err := io.Copy(file, resp.Body); err != nil {
		return fmt.Errorf("write %s: %w", destination, err)
	}

	return nil
}

func runNativeBackend(repoRoot string, command string, args []string) error {
	c, err := catalog.Load(repoRoot)
	if err != nil {
		return err
	}
	m, err := manifest.Load(repoRoot)
	if err != nil {
		return err
	}
	b := nativebackend.New(c)

	opts := parseNativeOptions(args)
	b.SetDisplayOptions(nativebackend.DisplayOptions{
		Verbose:      opts.verbose,
		ColorMode:    opts.colorMode,
		ProgressMode: opts.progressMode,
	})
	stateDir := getStateDir()

	switch command {
	case "install":
		if len(opts.targets) == 0 {
			opts.targets = []string{"full"}
			fmt.Fprintln(os.Stdout, "No install target provided. Defaulting to: full")
		}
		resolved := resolver.Resolve(m, opts.targets)
		if !allNativeSupported(b, resolved) {
			return nativebackend.ErrNoSupportedTools
		}
		return b.Install(resolved, opts.dryRun)
	case "uninstall":
		if len(opts.targets) == 0 {
			return errors.New("an explicit uninstall target is required; refusing to default to the full bundle")
		}
		resolved := resolver.Resolve(m, opts.targets)
		if !allNativeSupported(b, resolved) {
			return nativebackend.ErrNoSupportedTools
		}
		return b.Uninstall(resolved, opts.dryRun)
	case "update":
		if opts.adopt || opts.list || opts.withPackages {
			return nativebackend.ErrNoSupportedTools
		}
		if len(opts.targets) == 0 {
			names, err := state.ListToolRecordNames(stateDir)
			if err != nil {
				return err
			}
			opts.targets = names
		}
		resolved := resolver.Resolve(m, opts.targets)
		if len(resolved) == 0 {
			fmt.Fprintln(os.Stdout, "No managed tools recorded. Use --adopt TOOL or --adopt BUNDLE for existing installations.")
			return nil
		}
		eligible, err := filterNativeUpdateTargets(stateDir, resolved, opts)
		if err != nil {
			return err
		}
		if len(eligible) == 0 {
			fmt.Fprintln(os.Stdout, "No eligible managed tools for native update after policy checks.")
			return nil
		}
		if !allNativeSupported(b, eligible) {
			return nativebackend.ErrNoSupportedTools
		}
		return b.Update(eligible, opts.dryRun)
	case "list":
		var resolved []string
		if len(opts.targets) == 0 {
			names, err := state.ListToolRecordNames(stateDir)
			if err != nil {
				return err
			}
			if len(names) == 0 {
				fmt.Fprintln(os.Stdout, "No managed tools recorded. Use --adopt TOOL or --adopt BUNDLE for existing installations.")
				return nil
			}
			resolved = names
		} else {
			resolved = resolver.Resolve(m, opts.targets)
		}
		if len(resolved) == 0 {
			fmt.Fprintln(os.Stdout, "No valid list targets were resolved.")
			return nil
		}
		if !allNativeSupported(b, resolved) {
			return nativebackend.ErrNoSupportedTools
		}
		return b.List(resolved)
	default:
		return fmt.Errorf("unsupported command for native backend: %s", command)
	}
}

func parseNativeOptions(args []string) nativeOptions {
	opts := nativeOptions{targets: make([]string, 0, len(args)), colorMode: "auto", progressMode: "auto"}
	for i := 0; i < len(args); i++ {
		arg := args[i]
		switch arg {
		case "--dry-run", "-n":
			opts.dryRun = true
		case "--allow-major":
			opts.allowMajor = true
		case "--include-services":
			opts.includeServices = true
		case "--yes":
			opts.yes = true
		case "--with-packages":
			opts.withPackages = true
		case "--adopt":
			opts.adopt = true
		case "--list":
			opts.list = true
		case "--verbose", "-v":
			opts.verbose = true
		case "--color":
			if i+1 < len(args) {
				i++
				opts.colorMode = args[i]
			}
		case "--progress":
			if i+1 < len(args) {
				i++
				opts.progressMode = args[i]
			}
		default:
			if strings.HasPrefix(arg, "--color=") {
				opts.colorMode = strings.TrimPrefix(arg, "--color=")
				continue
			}
			if strings.HasPrefix(arg, "--progress=") {
				opts.progressMode = strings.TrimPrefix(arg, "--progress=")
				continue
			}
			if strings.HasPrefix(arg, "-") {
				continue
			}
			opts.targets = append(opts.targets, arg)
		}
	}
	if opts.colorMode != "always" && opts.colorMode != "never" && opts.colorMode != "auto" {
		opts.colorMode = "auto"
	}
	if opts.progressMode != "on" && opts.progressMode != "off" && opts.progressMode != "auto" {
		opts.progressMode = "auto"
	}
	return opts
}

func getStateDir() string {
	stateDir := os.Getenv("TOOL_SHED_STATE_DIR")
	if stateDir != "" {
		return stateDir
	}
	return filepath.Join(os.Getenv("HOME"), ".tool-shed", "state")
}

func filterNativeUpdateTargets(stateDir string, resolved []string, opts nativeOptions) ([]string, error) {
	eligible := make([]string, 0, len(resolved))
	for _, tool := range resolved {
		recordPath := filepath.Join(stateDir, "tools", tool)
		record, err := state.ReadToolRecord(recordPath)
		if err != nil {
			if errors.Is(err, os.ErrNotExist) {
				fmt.Fprintf(os.Stdout, "SKIPPED %s is not managed. Use .scripts/update.sh --adopt %s first.\n", tool, tool)
				continue
			}
			return nil, err
		}
		_ = record

		pinPath := filepath.Join(stateDir, "pins", tool)
		if _, err := os.Stat(pinPath); err == nil {
			fmt.Fprintf(os.Stdout, "SKIPPED %s is pinned in the tool-shed state directory.\n", tool)
			continue
		} else if err != nil && !errors.Is(err, os.ErrNotExist) {
			return nil, err
		}

		if isServiceTool(tool) && (!opts.includeServices || !opts.yes) {
			fmt.Fprintf(os.Stdout, "SKIPPED %s requires --include-services --yes after taking a backup; updates may restart services.\n", tool)
			continue
		}
		if tool == "julia" && !opts.allowMajor {
			fmt.Fprintln(os.Stdout, "SKIPPED Julia updates require --allow-major after reviewing the selected Juliaup channels.")
			continue
		}

		eligible = append(eligible, tool)
	}
	return eligible, nil
}

func isServiceTool(tool string) bool {
	switch tool {
	case "postgres", "redis", "mysql", "mongodb", "rabbitmq", "elasticsearch", "kafka", "docker":
		return true
	default:
		return false
	}
}

func allNativeSupported(b *nativebackend.Backend, tools []string) bool {
	for _, tool := range tools {
		if !b.Supports(tool) {
			return false
		}
	}
	return true
}

func runInstallGoRuntime(repoRoot string, args []string) error {
	dryRun, targets := parseDryRunTargets(args)

	if len(targets) == 0 {
		targets = []string{"full"}
		fmt.Fprintln(os.Stdout, "No install target provided. Defaulting to: full")
	}

	m, err := manifest.Load(repoRoot)
	if err != nil {
		return err
	}
	resolved := resolver.Resolve(m, targets)
	if len(resolved) == 0 {
		return errors.New("no valid installer targets were resolved")
	}

	if dryRun {
		fmt.Fprintln(os.Stdout, "DRY RUN: would install the following packages/tools:")
		for _, target := range resolved {
			fmt.Fprintf(os.Stdout, "  - %s\n", target)
		}
		fmt.Fprintf(os.Stdout, "Dry run complete for: %s\n", strings.Join(resolved, " "))
		return nil
	}

	return runShellCommand(repoRoot, "install", args)
}

func runUpdateGoRuntime(repoRoot string, args []string) error {
	dryRun, targets := parseDryRunTargets(args)
	if !dryRun {
		return runShellCommand(repoRoot, "update", args)
	}

	m, err := manifest.Load(repoRoot)
	if err != nil {
		return err
	}

	if len(targets) == 0 {
		fmt.Fprintln(os.Stdout, "DRY RUN: would update all managed, installed tools from state.")
		return nil
	}

	resolved := resolver.Resolve(m, targets)
	if len(resolved) == 0 {
		return errors.New("no valid update targets were resolved")
	}

	fmt.Fprintln(os.Stdout, "DRY RUN: would update the following tools:")
	for _, target := range resolved {
		fmt.Fprintf(os.Stdout, "  - %s\n", target)
	}
	return nil
}

func runUninstallGoRuntime(repoRoot string, args []string) error {
	dryRun, targets := parseDryRunTargets(args)
	if !dryRun {
		return runShellCommand(repoRoot, "uninstall", args)
	}

	if len(targets) == 0 {
		return errors.New("an explicit uninstall target is required; refusing to default to the full bundle")
	}

	m, err := manifest.Load(repoRoot)
	if err != nil {
		return err
	}
	resolved := resolver.Resolve(m, targets)
	if len(resolved) == 0 {
		return errors.New("no valid uninstall targets were resolved")
	}

	fmt.Fprintln(os.Stdout, "DRY RUN: would uninstall the following tools:")
	for _, target := range resolved {
		fmt.Fprintf(os.Stdout, "  - %s\n", target)
	}
	return nil
}

func runListGoRuntime(repoRoot string, args []string) error {
	_, targets := parseDryRunTargets(args)
	if len(targets) == 0 {
		return runShellCommand(repoRoot, "list", args)
	}

	m, err := manifest.Load(repoRoot)
	if err != nil {
		return err
	}
	resolved := resolver.Resolve(m, targets)
	if len(resolved) == 0 {
		fmt.Fprintln(os.Stdout, "No valid list targets were resolved.")
		return nil
	}

	fmt.Fprintln(os.Stdout, "Resolved list targets:")
	for _, target := range resolved {
		fmt.Fprintf(os.Stdout, "  - %s\n", target)
	}
	return nil
}

func parseDryRunTargets(args []string) (bool, []string) {
	dryRun := false
	targets := make([]string, 0, len(args))
	for _, arg := range args {
		switch arg {
		case "--dry-run", "-n":
			dryRun = true
		default:
			if strings.HasPrefix(arg, "-") {
				continue
			}
			targets = append(targets, arg)
		}
	}
	return dryRun, targets
}

func findRepoRoot(start string) (string, error) {
	current := start
	for {
		if hasRootScripts(current) {
			return current, nil
		}

		parent := filepath.Dir(current)
		if parent == current {
			return "", errors.New("could not locate repository root with install.sh/update.sh/uninstall.sh/list.sh")
		}
		current = parent
	}
}

func hasRootScripts(dir string) bool {
	required := []string{"install.sh", "update.sh", "uninstall.sh", "list.sh"}
	for _, script := range required {
		if _, err := os.Stat(filepath.Join(dir, script)); err != nil {
			return false
		}
	}
	return true
}

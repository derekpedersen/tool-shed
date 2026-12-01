package nativebackend

import (
	"bytes"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"runtime"
	"strings"

	"github.com/derekpedersen/tool-shed/.cmd/internal/catalog"
)

var ErrNoSupportedTools = errors.New("native backend has no supported tools for this request")

var hostOS = runtime.GOOS

type Backend struct {
	catalog       *catalog.Catalog
	display       DisplayOptions
	progressLines int
	progressLabel string
	progressDone  int
	progressTotal int
	progressTool  string
	toolDone      int
	toolTotal     int
}

type DisplayOptions struct {
	Verbose      bool
	ColorMode    string
	ProgressMode string
}

func New(c *catalog.Catalog) *Backend {
	return &Backend{
		catalog: c,
		display: DisplayOptions{
			ColorMode:    "auto",
			ProgressMode: "auto",
		},
	}
}

func (b *Backend) SetDisplayOptions(opts DisplayOptions) {
	b.display.Verbose = opts.Verbose
	switch opts.ColorMode {
	case "always", "never", "auto":
		b.display.ColorMode = opts.ColorMode
	default:
		b.display.ColorMode = "auto"
	}
	switch opts.ProgressMode {
	case "on", "off", "auto":
		b.display.ProgressMode = opts.ProgressMode
	default:
		b.display.ProgressMode = "auto"
	}
}

func (b *Backend) Supports(tool string) bool {
	_, ok := b.supportedSpec(tool)
	return ok
}

func (b *Backend) Install(tools []string, dryRun bool) error {
	handled := 0
	done := 0
	b.progressRender("install", 0, len(tools), "idle", 0, 1)
	for _, tool := range tools {
		b.progressRender("install", done, len(tools), tool, 0, 1)
		spec, ok := b.supportedSpec(tool)
		if !ok {
			b.printStatus("warn", fmt.Sprintf("SKIPPED native backend unsupported tool: %s", tool))
			done++
			b.progressRender("install", done, len(tools), tool, 1, 1)
			continue
		}
		name, args := commandForSpec(spec, "install")
		if dryRun {
			b.printStatus("info", fmt.Sprintf("DRY RUN: would run: %s %s", name, strings.Join(args, " ")))
			handled++
			done++
			b.progressRender("install", done, len(tools), tool, 1, 1)
			continue
		}
		if err := b.runCommand(name, args...); err != nil {
			return fmt.Errorf("install %s: %w", tool, err)
		}
		handled++
		done++
		b.printStatus("success", fmt.Sprintf("Completed: %s", tool))
		b.progressRender("install", done, len(tools), tool, 1, 1)
	}
	b.progressFinish("install", done)
	if handled == 0 {
		return ErrNoSupportedTools
	}
	return nil
}

func (b *Backend) Update(tools []string, dryRun bool) error {
	handled := 0
	done := 0
	b.progressRender("update", 0, len(tools), "idle", 0, 1)
	for _, tool := range tools {
		b.progressRender("update", done, len(tools), tool, 0, 1)
		spec, ok := b.supportedSpec(tool)
		if !ok {
			b.printStatus("warn", fmt.Sprintf("SKIPPED native backend unsupported tool: %s", tool))
			done++
			b.progressRender("update", done, len(tools), tool, 1, 1)
			continue
		}
		name, args := commandForSpec(spec, "update")
		if dryRun {
			b.printStatus("info", fmt.Sprintf("DRY RUN: would run: %s %s", name, strings.Join(args, " ")))
			handled++
			done++
			b.progressRender("update", done, len(tools), tool, 1, 1)
			continue
		}
		if err := b.runCommand(name, args...); err != nil {
			return fmt.Errorf("update %s: %w", tool, err)
		}
		handled++
		done++
		b.printStatus("success", fmt.Sprintf("Completed: %s", tool))
		b.progressRender("update", done, len(tools), tool, 1, 1)
	}
	b.progressFinish("update", done)
	if handled == 0 {
		return ErrNoSupportedTools
	}
	return nil
}

func (b *Backend) Uninstall(tools []string, dryRun bool) error {
	handled := 0
	done := 0
	b.progressRender("uninstall", 0, len(tools), "idle", 0, 1)
	for _, tool := range tools {
		b.progressRender("uninstall", done, len(tools), tool, 0, 1)
		spec, ok := b.supportedSpec(tool)
		if !ok {
			b.printStatus("warn", fmt.Sprintf("SKIPPED native backend unsupported tool: %s", tool))
			done++
			b.progressRender("uninstall", done, len(tools), tool, 1, 1)
			continue
		}
		name, args := commandForSpec(spec, "uninstall")
		if dryRun {
			b.printStatus("info", fmt.Sprintf("DRY RUN: would run: %s %s", name, strings.Join(args, " ")))
			handled++
			done++
			b.progressRender("uninstall", done, len(tools), tool, 1, 1)
			continue
		}
		if err := b.runCommand(name, args...); err != nil {
			return fmt.Errorf("uninstall %s: %w", tool, err)
		}
		handled++
		done++
		b.printStatus("success", fmt.Sprintf("Completed: %s", tool))
		b.progressRender("uninstall", done, len(tools), tool, 1, 1)
	}
	b.progressFinish("uninstall", done)
	if handled == 0 {
		return ErrNoSupportedTools
	}
	return nil
}

func (b *Backend) List(tools []string) error {
	handled := 0
	fmt.Fprintf(os.Stdout, "%-18s %-24s %s\n", "TOOL", "PACKAGE", "MANAGER")
	fmt.Fprintf(os.Stdout, "%-18s %-24s %s\n", "------------------", "------------------------", "----------------")
	for _, tool := range tools {
		spec, ok := b.supportedSpec(tool)
		if !ok {
			fmt.Fprintf(os.Stdout, "%-18s %-24s %s\n", tool, "unknown", "unsupported")
			continue
		}
		handled++
		fmt.Fprintf(os.Stdout, "%-18s %-24s %s\n", tool, spec.Package, spec.Manager)
	}
	if handled == 0 {
		return ErrNoSupportedTools
	}
	return nil
}

func (b *Backend) supportedSpec(tool string) (catalog.ToolSpec, bool) {
	specs := b.catalog.ToolSpecs[tool]
	for _, spec := range specs {
		if (hostOS == "darwin" && (spec.Manager == "brew-formula" || spec.Manager == "brew-cask")) ||
			(hostOS == "linux" && spec.Manager == "apt") ||
			(hostOS == "windows" && (spec.Manager == "winget" || spec.Manager == "winget-store")) {
			return spec, true
		}
	}
	return catalog.ToolSpec{}, false
}

func commandForSpec(spec catalog.ToolSpec, operation string) (string, []string) {
	switch spec.Manager {
	case "brew-formula", "brew-cask":
		return brewCommand(spec, operation)
	case "apt":
		return aptCommand(spec, operation)
	case "winget", "winget-store":
		return wingetCommand(spec, operation)
	default:
		return "", nil
	}
}

func brewCommand(spec catalog.ToolSpec, operation string) (string, []string) {
	args := []string{}
	switch operation {
	case "install":
		args = append(args, "install")
	case "update":
		args = append(args, "upgrade")
	case "uninstall":
		args = append(args, "uninstall", "--force")
	}
	if spec.Manager == "brew-cask" {
		args = append(args, "--cask")
	}
	args = append(args, spec.Package)
	return "brew", args
}

func aptCommand(spec catalog.ToolSpec, operation string) (string, []string) {
	args := []string{}
	switch operation {
	case "install":
		args = []string{"install", "-y", spec.Package}
	case "update":
		args = []string{"install", "--only-upgrade", "-y", spec.Package}
	case "uninstall":
		args = []string{"remove", "-y", spec.Package}
	}
	return "apt-get", args
}

func wingetCommand(spec catalog.ToolSpec, operation string) (string, []string) {
	args := []string{}
	common := []string{"--exact", "--id", spec.Package}
	if spec.Source != "" {
		common = append(common, "--source", spec.Source)
	}

	switch operation {
	case "install":
		args = []string{"install"}
		args = append(args, common...)
		args = append(args, "--accept-source-agreements", "--accept-package-agreements")
	case "update":
		args = []string{"upgrade"}
		args = append(args, common...)
		args = append(args, "--accept-source-agreements", "--accept-package-agreements")
	case "uninstall":
		args = []string{"uninstall"}
		args = append(args, common...)
	}

	return "winget", args
}

func runCommand(name string, args ...string) error {
	cmd := exec.Command(name, args...)
	cmd.Stdin = os.Stdin
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	cmd.Env = os.Environ()
	return cmd.Run()
}

func (b *Backend) runCommand(name string, args ...string) error {
	if b.display.Verbose {
		b.progressClearRender()
		err := runCommand(name, args...)
		return err
	}

	cmd := exec.Command(name, args...)
	cmd.Stdin = os.Stdin
	var output bytes.Buffer
	cmd.Stdout = &output
	cmd.Stderr = &output
	cmd.Env = os.Environ()
	err := cmd.Run()
	if err != nil {
		if output.Len() > 0 {
			fmt.Fprint(os.Stdout, output.String())
		}
		return err
	}
	return nil
}

func (b *Backend) printStatus(level string, message string) {
	needsRedraw := b.progressLines > 0
	if needsRedraw {
		b.progressClearRender()
	}

	var tag string
	var color string
	switch level {
	case "success":
		tag = "OK"
		color = "\033[32m"
	case "warn":
		tag = "WARN"
		color = "\033[33m"
	case "error":
		tag = "FAIL"
		color = "\033[31m"
	default:
		tag = "INFO"
		color = "\033[36m"
	}
	if b.colorEnabled() {
		fmt.Fprintf(os.Stdout, "[%s%s\033[0m] %s\n", color, tag, message)
	} else {
		fmt.Fprintf(os.Stdout, "[%s] %s\n", tag, message)
	}

	if needsRedraw {
		b.progressRender(b.progressLabel, b.progressDone, b.progressTotal, b.progressTool, b.toolDone, b.toolTotal)
	}
}

func (b *Backend) colorEnabled() bool {
	switch b.display.ColorMode {
	case "always":
		return true
	case "never":
		return false
	default:
		if os.Getenv("NO_COLOR") != "" {
			return false
		}
		return isTerminal(os.Stdout)
	}
}

func (b *Backend) progressMode() (enabled bool, text bool) {
	switch b.display.ProgressMode {
	case "off":
		return false, false
	case "on":
		if isTerminal(os.Stdout) {
			return true, false
		}
		return false, true
	default:
		if isTerminal(os.Stdout) {
			return true, false
		}
		return false, false
	}
}

func (b *Backend) progressBar(done int, total int) string {
	width := 24
	filled := 0
	percent := 0
	if total > 0 {
		percent = done * 100 / total
		filled = done * width / total
	}
	if percent > 100 {
		percent = 100
	}
	if filled > width {
		filled = width
	}
	bar := strings.Repeat("#", filled) + strings.Repeat("-", width-filled)
	return fmt.Sprintf("[%s] %3d%% (%d/%d)", bar, percent, done, total)
}

func (b *Backend) progressClearRender() {
	enabled, _ := b.progressMode()
	if !enabled || b.progressLines == 0 {
		return
	}
	for i := 1; i <= b.progressLines; i++ {
		fmt.Fprint(os.Stdout, "\033[1A\r\033[2K")
	}
	b.progressLines = 0
}

func (b *Backend) progressRender(label string, done int, total int, current string, currentDone int, currentTotal int) {
	b.progressLabel = label
	b.progressDone = done
	b.progressTotal = total
	b.progressTool = current
	b.toolDone = currentDone
	b.toolTotal = currentTotal

	enabled, text := b.progressMode()
	if !enabled && !text {
		return
	}
	overall := fmt.Sprintf("Overall  %s %s", b.progressBar(done, total), label)
	toolLine := fmt.Sprintf("Current  %s %s", current, b.progressBar(currentDone, currentTotal))
	if enabled {
		b.progressClearRender()
		fmt.Fprintln(os.Stdout, overall)
		fmt.Fprintln(os.Stdout, toolLine)
		b.progressLines = 2
		return
	}
	fmt.Fprintln(os.Stdout, overall)
	fmt.Fprintln(os.Stdout, toolLine)
}

func (b *Backend) progressFinish(label string, total int) {
	b.progressRender(label, total, total, "complete", 1, 1)
	enabled, _ := b.progressMode()
	if enabled {
		fmt.Fprintln(os.Stdout)
		b.progressLines = 0
	}
}

func isTerminal(file *os.File) bool {
	if file == nil {
		return false
	}
	info, err := file.Stat()
	if err != nil {
		return false
	}
	return (info.Mode() & os.ModeCharDevice) != 0
}

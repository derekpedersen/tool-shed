package catalog

import (
	"fmt"
	"os"
	"runtime"
	"strings"
)

type ToolSpec struct {
	Manager string `json:"manager"`
	Package string `json:"package"`
	Source  string `json:"source"`
}

type Catalog struct {
	Platform  string                `json:"platform"`
	ToolSpecs map[string][]ToolSpec `json:"toolSpecs"`
}

func Load(_ string) (*Catalog, error) {
	platform := currentPlatform()
	if override := os.Getenv("TOOL_SHED_OS_OVERRIDE"); override != "" {
		platform = platformName(override)
	}

	specs, ok := nativeSpecs[platform]
	if !ok {
		return nil, fmt.Errorf("unsupported catalog platform: %s", platform)
	}
	return &Catalog{Platform: platform, ToolSpecs: specs}, nil
}

func currentPlatform() string {
	return platformName(runtime.GOOS)
}

func platformName(name string) string {
	switch {
	case name == "darwin" || name == "Darwin":
		return "mac"
	case name == "linux" || name == "Linux":
		return "linux"
	case name == "windows" || name == "Windows_NT" ||
		strings.HasPrefix(name, "MINGW") || strings.HasPrefix(name, "MSYS") || strings.HasPrefix(name, "CYGWIN"):
		return "windows"
	default:
		return name
	}
}

func toolSpecs(entries ...ToolSpec) []ToolSpec {
	return append([]ToolSpec(nil), entries...)
}

var nativeSpecs = map[string]map[string][]ToolSpec{
	"linux": {
		"git":     toolSpecs(ToolSpec{Manager: "apt", Package: "git"}),
		"gpg":     toolSpecs(ToolSpec{Manager: "apt", Package: "gnupg"}),
		"curl":    toolSpecs(ToolSpec{Manager: "apt", Package: "curl"}),
		"wget":    toolSpecs(ToolSpec{Manager: "apt", Package: "wget"}),
		"unzip":   toolSpecs(ToolSpec{Manager: "apt", Package: "unzip"}),
		"python3": toolSpecs(ToolSpec{Manager: "apt", Package: "python3"}),
		"r":       toolSpecs(ToolSpec{Manager: "apt", Package: "r-base"}),
		"direnv":  toolSpecs(ToolSpec{Manager: "apt", Package: "direnv"}),
		"httpie":  toolSpecs(ToolSpec{Manager: "apt", Package: "httpie"}),
		"rg":      toolSpecs(ToolSpec{Manager: "apt", Package: "ripgrep"}),
		"fd":      toolSpecs(ToolSpec{Manager: "apt", Package: "fd-find"}),
		"bat":     toolSpecs(ToolSpec{Manager: "apt", Package: "bat"}),
		"eza":     toolSpecs(ToolSpec{Manager: "apt", Package: "eza"}),
		"fzf":     toolSpecs(ToolSpec{Manager: "apt", Package: "fzf"}),
		"gh":      toolSpecs(ToolSpec{Manager: "apt", Package: "gh"}),
		"cpp":     toolSpecs(ToolSpec{Manager: "apt", Package: "build-essential"}),
		"java":    toolSpecs(ToolSpec{Manager: "apt", Package: "temurin-25-jdk"}),
		"docker": toolSpecs(
			ToolSpec{Manager: "apt", Package: "docker-ce"},
			ToolSpec{Manager: "apt", Package: "docker-ce-cli"},
			ToolSpec{Manager: "apt", Package: "containerd.io"},
			ToolSpec{Manager: "apt", Package: "docker-buildx-plugin"},
			ToolSpec{Manager: "apt", Package: "docker-compose-plugin"},
		),
		"dotnetcore":    toolSpecs(ToolSpec{Manager: "apt", Package: "dotnet-sdk-8.0"}),
		"vscode":        toolSpecs(ToolSpec{Manager: "apt", Package: "code"}),
		"gcloud":        toolSpecs(ToolSpec{Manager: "apt", Package: "google-cloud-cli"}),
		"az":            toolSpecs(ToolSpec{Manager: "apt", Package: "azure-cli"}),
		"jq":            toolSpecs(ToolSpec{Manager: "apt", Package: "jq"}),
		"postgres":      toolSpecs(ToolSpec{Manager: "apt", Package: "postgresql"}),
		"redis":         toolSpecs(ToolSpec{Manager: "apt", Package: "redis-server"}),
		"mysql":         toolSpecs(ToolSpec{Manager: "apt", Package: "mysql-server"}),
		"clickhouse":    toolSpecs(ToolSpec{Manager: "apt", Package: "clickhouse-server"}),
		"mongodb":       toolSpecs(ToolSpec{Manager: "apt", Package: "mongodb-org"}),
		"rabbitmq":      toolSpecs(ToolSpec{Manager: "apt", Package: "rabbitmq-server"}),
		"elasticsearch": toolSpecs(ToolSpec{Manager: "apt", Package: "elasticsearch"}),
	},
	"mac": {
		"git":           toolSpecs(ToolSpec{Manager: "brew-formula", Package: "git"}, ToolSpec{Manager: "brew-formula", Package: "bash-completion"}, ToolSpec{Manager: "brew-formula", Package: "vim"}),
		"direnv":        toolSpecs(ToolSpec{Manager: "brew-formula", Package: "direnv"}),
		"kind":          toolSpecs(ToolSpec{Manager: "brew-formula", Package: "kind"}),
		"stern":         toolSpecs(ToolSpec{Manager: "brew-formula", Package: "stern"}),
		"kubeseal":      toolSpecs(ToolSpec{Manager: "brew-formula", Package: "kubeseal"}),
		"httpie":        toolSpecs(ToolSpec{Manager: "brew-formula", Package: "httpie"}),
		"rg":            toolSpecs(ToolSpec{Manager: "brew-formula", Package: "ripgrep"}),
		"fd":            toolSpecs(ToolSpec{Manager: "brew-formula", Package: "fd"}),
		"bat":           toolSpecs(ToolSpec{Manager: "brew-formula", Package: "bat"}),
		"eza":           toolSpecs(ToolSpec{Manager: "brew-formula", Package: "eza"}),
		"fzf":           toolSpecs(ToolSpec{Manager: "brew-formula", Package: "fzf"}),
		"gh":            toolSpecs(ToolSpec{Manager: "brew-formula", Package: "gh"}),
		"terraform":     toolSpecs(ToolSpec{Manager: "brew-formula", Package: "terraform"}),
		"tflint":        toolSpecs(ToolSpec{Manager: "brew-formula", Package: "tflint"}),
		"k9s":           toolSpecs(ToolSpec{Manager: "brew-formula", Package: "k9s"}),
		"trivy":         toolSpecs(ToolSpec{Manager: "brew-formula", Package: "trivy"}),
		"gpg":           toolSpecs(ToolSpec{Manager: "brew-formula", Package: "gnupg"}),
		"jq":            toolSpecs(ToolSpec{Manager: "brew-formula", Package: "jq"}),
		"yq":            toolSpecs(ToolSpec{Manager: "brew-formula", Package: "yq"}),
		"helm":          toolSpecs(ToolSpec{Manager: "brew-formula", Package: "helm"}),
		"kubectl":       toolSpecs(ToolSpec{Manager: "brew-formula", Package: "kubectl"}),
		"golang":        toolSpecs(ToolSpec{Manager: "brew-formula", Package: "go"}),
		"java":          toolSpecs(ToolSpec{Manager: "brew-cask", Package: "temurin@25"}),
		"scala":         toolSpecs(ToolSpec{Manager: "direct", Package: "scala-cli"}),
		"r":             toolSpecs(ToolSpec{Manager: "brew-formula", Package: "r"}),
		"dotnetcore":    toolSpecs(ToolSpec{Manager: "brew-cask", Package: "dotnet-sdk"}),
		"vscode":        toolSpecs(ToolSpec{Manager: "brew-cask", Package: "visual-studio-code"}),
		"gcloud":        toolSpecs(ToolSpec{Manager: "brew-cask", Package: "google-cloud-sdk"}),
		"aws":           toolSpecs(ToolSpec{Manager: "brew-formula", Package: "awscli"}),
		"eksctl":        toolSpecs(ToolSpec{Manager: "brew-formula", Package: "eksctl"}),
		"az":            toolSpecs(ToolSpec{Manager: "brew-formula", Package: "azure-cli"}),
		"doctl":         toolSpecs(ToolSpec{Manager: "brew-formula", Package: "doctl"}),
		"unzip":         toolSpecs(ToolSpec{Manager: "brew-formula", Package: "unzip"}),
		"wget":          toolSpecs(ToolSpec{Manager: "brew-formula", Package: "wget"}),
		"python3":       toolSpecs(ToolSpec{Manager: "brew-formula", Package: "python"}),
		"postgres":      toolSpecs(ToolSpec{Manager: "brew-formula", Package: "postgresql@16"}),
		"redis":         toolSpecs(ToolSpec{Manager: "brew-formula", Package: "redis"}),
		"mysql":         toolSpecs(ToolSpec{Manager: "brew-formula", Package: "mysql"}),
		"clickhouse":    toolSpecs(ToolSpec{Manager: "brew-formula", Package: "clickhouse"}),
		"mongodb":       toolSpecs(ToolSpec{Manager: "brew-formula", Package: "mongodb-community"}),
		"rabbitmq":      toolSpecs(ToolSpec{Manager: "brew-formula", Package: "rabbitmq"}),
		"elasticsearch": toolSpecs(ToolSpec{Manager: "brew-formula", Package: "elasticsearch"}),
		"kafka":         toolSpecs(ToolSpec{Manager: "brew-formula", Package: "kafka"}),
	},
	"windows": {
		"git":           toolSpecs(ToolSpec{Manager: "winget", Package: "Git.Git"}),
		"gpg":           toolSpecs(ToolSpec{Manager: "winget", Package: "GnuPG.GnuPG"}),
		"curl":          toolSpecs(ToolSpec{Manager: "winget", Package: "cURL.cURL"}),
		"wget":          toolSpecs(ToolSpec{Manager: "winget", Package: "GnuWin32.Wget"}),
		"unzip":         toolSpecs(ToolSpec{Manager: "winget", Package: "GnuWin32.UnZip"}),
		"python3":       toolSpecs(ToolSpec{Manager: "winget", Package: "Python.Python.3.12"}),
		"direnv":        toolSpecs(ToolSpec{Manager: "winget", Package: "direnv.direnv"}),
		"kind":          toolSpecs(ToolSpec{Manager: "winget", Package: "kind.kind"}),
		"stern":         toolSpecs(ToolSpec{Manager: "winget", Package: "stern.stern"}),
		"kubeseal":      toolSpecs(ToolSpec{Manager: "winget", Package: "bitnami-labs.kubeseal"}),
		"httpie":        toolSpecs(ToolSpec{Manager: "winget", Package: "HTTPie.HTTPie"}),
		"rg":            toolSpecs(ToolSpec{Manager: "winget", Package: "BurntSushi.ripgrep.MSVC"}),
		"fd":            toolSpecs(ToolSpec{Manager: "winget", Package: "sharkdp.fd"}),
		"bat":           toolSpecs(ToolSpec{Manager: "winget", Package: "sharkdp.bat"}),
		"eza":           toolSpecs(ToolSpec{Manager: "winget", Package: "eza-community.eza"}),
		"fzf":           toolSpecs(ToolSpec{Manager: "winget", Package: "junegunn.fzf"}),
		"gh":            toolSpecs(ToolSpec{Manager: "winget", Package: "GitHub.cli"}),
		"terraform":     toolSpecs(ToolSpec{Manager: "winget", Package: "Hashicorp.Terraform"}),
		"tflint":        toolSpecs(ToolSpec{Manager: "winget", Package: "TFLint.TFLint"}),
		"k9s":           toolSpecs(ToolSpec{Manager: "winget", Package: "derailed.k9s"}),
		"trivy":         toolSpecs(ToolSpec{Manager: "winget", Package: "AquaSecurity.Trivy"}),
		"nvm":           toolSpecs(ToolSpec{Manager: "winget", Package: "CoreyButler.NVMforWindows"}),
		"node":          toolSpecs(ToolSpec{Manager: "winget", Package: "OpenJS.NodeJS.LTS"}),
		"golang":        toolSpecs(ToolSpec{Manager: "winget", Package: "GoLang.Go"}),
		"java":          toolSpecs(ToolSpec{Manager: "winget", Package: "EclipseAdoptium.Temurin.25.JDK"}),
		"cpp":           toolSpecs(ToolSpec{Manager: "winget", Package: "Microsoft.VisualStudio.2022.BuildTools"}),
		"rust":          toolSpecs(ToolSpec{Manager: "winget", Package: "Rustlang.Rustup"}),
		"scala":         toolSpecs(ToolSpec{Manager: "winget", Package: "VirtusLab.ScalaCLI"}),
		"r":             toolSpecs(ToolSpec{Manager: "winget", Package: "RProject.R"}),
		"julia":         toolSpecs(ToolSpec{Manager: "winget-store", Package: "9NJNWW8PVKMN", Source: "msstore"}),
		"kubectl":       toolSpecs(ToolSpec{Manager: "winget", Package: "Kubernetes.kubectl"}),
		"helm":          toolSpecs(ToolSpec{Manager: "winget", Package: "Helm.Helm"}),
		"docker":        toolSpecs(ToolSpec{Manager: "winget", Package: "Docker.DockerDesktop"}),
		"dotnetcore":    toolSpecs(ToolSpec{Manager: "winget", Package: "Microsoft.DotNet.SDK.8"}),
		"vscode":        toolSpecs(ToolSpec{Manager: "winget", Package: "Microsoft.VisualStudioCode"}),
		"gcloud":        toolSpecs(ToolSpec{Manager: "winget", Package: "Google.CloudSDK"}),
		"aws":           toolSpecs(ToolSpec{Manager: "winget", Package: "Amazon.AWSCLI"}),
		"eksctl":        toolSpecs(ToolSpec{Manager: "winget", Package: "Weaveworks.Eksctl"}),
		"az":            toolSpecs(ToolSpec{Manager: "winget", Package: "Microsoft.AzureCLI"}),
		"doctl":         toolSpecs(ToolSpec{Manager: "winget", Package: "DigitalOcean.Doctl"}),
		"jq":            toolSpecs(ToolSpec{Manager: "winget", Package: "jqlang.jq"}),
		"yq":            toolSpecs(ToolSpec{Manager: "winget", Package: "MikeFarah.YQ"}),
		"postgres":      toolSpecs(ToolSpec{Manager: "winget", Package: "PostgreSQL.PostgreSQL.16"}),
		"redis":         toolSpecs(ToolSpec{Manager: "winget", Package: "Redis.Redis"}),
		"mysql":         toolSpecs(ToolSpec{Manager: "winget", Package: "Oracle.MySQL"}),
		"clickhouse":    toolSpecs(ToolSpec{Manager: "winget", Package: "ClickHouse.ClickHouse"}),
		"mongodb":       toolSpecs(ToolSpec{Manager: "winget", Package: "MongoDB.Server"}),
		"rabbitmq":      toolSpecs(ToolSpec{Manager: "winget", Package: "RabbitMQ.RabbitMQ"}),
		"elasticsearch": toolSpecs(ToolSpec{Manager: "winget", Package: "Elastic.Elasticsearch"}),
		"kafka":         toolSpecs(ToolSpec{Manager: "winget", Package: "Confluent.Kafka"}),
	},
}

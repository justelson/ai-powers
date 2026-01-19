param(
    [string]$Command,
    [string[]]$ExtraArgs
)

$ErrorActionPreference = 'Stop'
$version = "1.0.0"

# --- Helper Functions ---

function Write-Logo {
    Write-Host "    __" -ForegroundColor Cyan
    Write-Host "   / /  ____  ____ _      _____  __________" -ForegroundColor Cyan
    Write-Host "  / /  / __ \/ __ \ | /| / / _ \/ ___/ ___/" -ForegroundColor Cyan
    Write-Host " / /  / /_/ / /_/ / |/ |/ /  __/ /  (__  )" -ForegroundColor Cyan
    Write-Host "/_/  / .___/\____/|__/|__/\___/_/  /____/" -ForegroundColor Cyan
    Write-Host "    /_/" -ForegroundColor Cyan
    Write-Host ""
}

function Write-Help {
    Write-Logo
    Write-Host "Usage: ai-powers <command> [options]" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Commands:" -ForegroundColor Yellow
    Write-Host "  init    " -NoNewline -ForegroundColor Green; Write-Host "  Initialize AI Powers in the current directory"
    Write-Host "  clear   " -NoNewline -ForegroundColor Green; Write-Host "  Remove AI Powers from the current directory"
    Write-Host "  info    " -NoNewline -ForegroundColor Green; Write-Host "  Show system paths and configuration"
    Write-Host "  version " -NoNewline -ForegroundColor Green; Write-Host "  Show version information"
    Write-Host ""
    Write-Host "Options:" -ForegroundColor Yellow
    Write-Host "  --version, -v   Show version"
    Write-Host "  --help, -h      Show this help message"
}

function Get-LevenshteinDistance {
    param([string]$s, [string]$t)
    $n = $s.Length
    $m = $t.Length
    $d = New-Object 'int[,]' ($n + 1), ($m + 1)

    if ($n -eq 0) { return $m }
    if ($m -eq 0) { return $n }

    for ($i = 0; $i -le $n; $i++) { $d[$i, 0] = $i }
    for ($j = 0; $j -le $m; $j++) { $d[0, $j] = $j }

    for ($i = 1; $i -le $n; $i++) {
        for ($j = 1; $j -le $m; $j++) {
            $cost = if ($t[$j - 1] -eq $s[$i - 1]) { 0 } else { 1 }
            
            # Simple variables to avoid parser confusion
            $v1 = $d[($i - 1), $j] + 1
            $v2 = $d[$i, ($j - 1)] + 1
            $v3 = $d[($i - 1), ($j - 1)] + $cost

            $min1 = [Math]::Min($v1, $v2)
            $d[$i, $j] = [Math]::Min($min1, $v3)
        }
    }
    return $d[$n, $m]
}

function Suggest-Command {
    param([string]$Typo)
    $validCommands = @('init', 'clear', 'info', 'version', 'help')
    $bestMatch = $null
    $minDist = [int]::MaxValue

    foreach ($cmd in $validCommands) {
        $dist = Get-LevenshteinDistance $Typo $cmd
        if ($dist -lt $minDist) {
            $minDist = $dist
            $bestMatch = $cmd
        }
    }

    if ($minDist -le 2) {
        return $bestMatch
    }
    return $null
}

# --- Main Logic ---

if ([string]::IsNullOrWhiteSpace($Command)) {
    Write-Help
    exit 0
}

switch -Regex ($Command) {
    '^(init)$' {
        $scriptPath = Join-Path $PSScriptRoot "init.ps1"
        # Pass 'ai-powers' as the first arg validation for legacy script compatibility
        & $scriptPath "ai-powers"
    }
    '^(clear)$' {
        $scriptPath = Join-Path $PSScriptRoot "clear.ps1"
        & $scriptPath "ai-powers"
    }
    '^(-v|--version|version)$' {
        Write-Logo
        Write-Host "AI Powers System v$version" -ForegroundColor Green
        Write-Host ""
        Write-Host "Powered by and originally from:" -ForegroundColor Gray
        Write-Host "  - https://github.com/nextlevelbuilder/ui-ux-pro-max-skill" -ForegroundColor DarkGray
        Write-Host "  - https://github.com/vudovn/antigravity-kit" -ForegroundColor DarkGray
        Write-Host ""
        Write-Host "Made with ❤️ by Just Elson Development Labs at justelson.site" -ForegroundColor Magenta
    }
    '^(info)$' {
        Write-Logo
        $aiHome = if ($env:AI_POWERS_HOME) { $env:AI_POWERS_HOME } else { Split-Path -Parent $PSScriptRoot }
        Write-Host "AI Powers System Info" -ForegroundColor Cyan
        Write-Host "---------------------"
        Write-Host "Home:    $aiHome"
        Write-Host "Bin:     $PSScriptRoot"
        Write-Host "Template: $(Join-Path $aiHome 'template\ai-powers')"
        Write-Host "Version: $version"
        Write-Host ""
        Write-Host "Credits:" -ForegroundColor Yellow
        Write-Host "  Origin: https://github.com/vudovn/antigravity-kit"
        Write-Host "  Skills: https://github.com/nextlevelbuilder/ui-ux-pro-max-skill"
        Write-Host "  Vendor: Just Elson Development Labs (justelson.site)"
    }
    '^(-h|--help|help)$' {
        Write-Help
    }
    default {
        Write-Host "Unknown command: '$Command'" -ForegroundColor Red
        $suggestion = Suggest-Command $Command
        if ($suggestion) {
            Write-Host "Did you mean '$suggestion'?" -ForegroundColor Yellow
        }
        exit 1
    }
}

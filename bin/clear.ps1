param(
    [string]$name
)

$ErrorActionPreference = 'Stop'

function Read-LineWithEsc {
    param(
        [string]$prompt,
        [string]$color = 'Gray'
    )

    Write-Host -NoNewline $prompt -ForegroundColor $color
    $buffer = New-Object System.Text.StringBuilder
    while ($true) {
        if (-not [Console]::KeyAvailable) {
            Start-Sleep -Milliseconds 25
            continue
        }
        $key = [Console]::ReadKey($true)
        switch ($key.Key) {
            'Escape' {
                Write-Host
                return $null
            }
            'Enter' {
                Write-Host
                return $buffer.ToString()
            }
            'Backspace' {
                if ($buffer.Length -gt 0) {
                    $null = $buffer.Remove($buffer.Length - 1, 1)
                    Write-Host -NoNewline "`b `b"
                }
            }
            default {
                if (-not [char]::IsControl($key.KeyChar)) {
                    $null = $buffer.Append($key.KeyChar)
                    Write-Host -NoNewline $key.KeyChar
                }
            }
        }
    }
}

function Test-Escape {
    if ([Console]::KeyAvailable) {
        $key = [Console]::ReadKey($true)
        if ($key.Key -eq 'Escape') {
            Write-Host "`nCanceled." -ForegroundColor Red
            exit 1
        }
    }
}

function Write-LabelValue {
    param(
        [string]$label,
        [string]$value,
        [string]$labelColor = 'Gray',
        [string]$valueColor = 'Cyan'
    )

    Write-Host -NoNewline $label -ForegroundColor $labelColor
    Write-Host $value -ForegroundColor $valueColor
}

if ($name -ne 'ai-powers') {
    Write-Host "Usage: ai-powers clear" -ForegroundColor Red
    exit 1
}

Write-Host "AI POWERS CLEANUP" -ForegroundColor Magenta
Write-Host "Press Esc at any time to cancel." -ForegroundColor DarkGray

$defaultPath = (Get-Location).Path
Write-LabelValue -label "Default target: " -value $defaultPath -labelColor 'Gray' -valueColor 'Cyan'
$targetInput = Read-LineWithEsc "Press Enter to use default or type another path: " -color 'Yellow'
if ($null -eq $targetInput) {
    Write-Host "Canceled." -ForegroundColor Red
    exit 1
}
if ([string]::IsNullOrWhiteSpace($targetInput)) {
    $targetRoot = $defaultPath
} else {
    $targetRoot = $targetInput
}

if (-not (Test-Path $targetRoot)) {
    Write-LabelValue -label "Path not found: " -value $targetRoot -labelColor 'Red' -valueColor 'Cyan'
    exit 1
}

$confirm = Read-LineWithEsc "This will remove .ai-powers and any legacy junctions from this project. Continue? (Y/n): " -color 'Yellow'
if ($null -eq $confirm) {
    Write-Host "Canceled." -ForegroundColor Red
    exit 1
}
if ([string]::IsNullOrWhiteSpace($confirm)) {
    $confirm = 'y'
}
if ($confirm -notmatch '^(y|yes)$') {
    Write-Host "Canceled." -ForegroundColor Red
    exit 1
}

$aiHome = if ($env:AI_POWERS_HOME) { $env:AI_POWERS_HOME } else { Split-Path -Parent $PSScriptRoot }
$templateRoot = Join-Path $aiHome 'template\ai-powers'
$aiPowersPath = Join-Path $targetRoot '.ai-powers'

$names = @()
if (Test-Path $templateRoot) {
    $names = Get-ChildItem -Path $templateRoot -Force | ForEach-Object { $_.Name }
} elseif (Test-Path $aiPowersPath) {
    $names = Get-ChildItem -Path $aiPowersPath -Force | ForEach-Object { $_.Name }
} else {
    Write-LabelValue -label "Template not found and .ai-powers missing in: " -value $targetRoot -labelColor 'Red' -valueColor 'Cyan'
    exit 1
}

foreach ($nameItem in $names) {
    Test-Escape
    $linkPath = Join-Path $targetRoot $nameItem
    if (-not (Test-Path $linkPath)) {
        continue
    }
    $item = Get-Item -Path $linkPath -Force
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        Remove-Item -Path $linkPath -Force
        Write-LabelValue -label "Removed junction: " -value $linkPath -labelColor 'Green' -valueColor 'Cyan'
    } else {
        Write-LabelValue -label "Skip non-junction: " -value $linkPath -labelColor 'DarkYellow' -valueColor 'Cyan'
    }
}

if (Test-Path $aiPowersPath) {
    Test-Escape
    Remove-Item -Path $aiPowersPath -Recurse -Force
    Write-LabelValue -label "Removed .ai-powers: " -value $aiPowersPath -labelColor 'Green' -valueColor 'Cyan'
} else {
    Write-LabelValue -label "No .ai-powers found at: " -value $aiPowersPath -labelColor 'DarkYellow' -valueColor 'Cyan'
}

Write-Host "Cleanup complete." -ForegroundColor Green

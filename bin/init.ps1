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
    Write-Host "Usage: ai-powers init" -ForegroundColor Red
    exit 1
}

$ascii = @'
 __                                     
   / /  ____  ____ _      _____  __________
  / /  / __ \/ __ \ | /| / / _ \/ ___/ ___/
 / /  / /_/ / /_/ / |/ |/ /  __/ /  (__  ) 
/_/  / .___/\____/|__/|__/\___/_/  /____/  
    /_/
'@

$asciiLines = $ascii -split "`r?`n" | Where-Object { $_ -ne '' }
foreach ($line in $asciiLines) {
    Write-Host $line -ForegroundColor Magenta
}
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
    $create = Read-LineWithEsc "Path does not exist. Create it? (y/n): " -color 'Yellow'
    if ($null -eq $create) {
        Write-Host "Canceled." -ForegroundColor Red
        exit 1
    }
    if ($create -notmatch '^(y|yes)$') {
        Write-Host "Canceled." -ForegroundColor Red
        exit 1
    }
    New-Item -ItemType Directory -Force -Path $targetRoot | Out-Null
}

$confirm = Read-LineWithEsc "This will initialize AI custom agents, skills, and powers into this project. Continue? (y/n): " -color 'Yellow'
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
if (-not (Test-Path $templateRoot)) {
    Write-LabelValue -label "Template not found: " -value $templateRoot -labelColor 'Red' -valueColor 'Cyan'
    exit 1
}

$frames = @('[=     ]','[==    ]','[===   ]','[====  ]','[===== ]','[======]','[===== ]','[====  ]','[===   ]','[==    ]','[=     ]')
for ($i = 0; $i -lt 2; $i++) {
    foreach ($f in $frames) {
        Test-Escape
        Write-Host -NoNewline "`r$f " -ForegroundColor Cyan
        Write-Host -NoNewline "Installing ai-powers" -ForegroundColor Yellow
        Start-Sleep -Milliseconds 80
    }
}
Write-Host -NoNewline "`r[======] " -ForegroundColor Cyan
Write-Host "Installed ai-powers      " -ForegroundColor Green

Test-Escape
$aiPowersPath = Join-Path $targetRoot '.ai-powers'
New-Item -ItemType Directory -Force -Path $aiPowersPath | Out-Null
Copy-Item -Path (Join-Path $templateRoot '*') -Destination $aiPowersPath -Recurse -Force



Write-Host "Happy coding." -ForegroundColor Green

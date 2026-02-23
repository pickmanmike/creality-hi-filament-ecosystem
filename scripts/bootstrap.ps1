\
    <#
    .SYNOPSIS
      Clone the Creality Hi filament ecosystem repos (A-D) into one folder.

    .DESCRIPTION
      This script is intentionally conservative:
      - It will NOT modify your system configuration.
      - It will NOT install Docker/Node/etc.
      - It simply clones (or updates) the repos so you have a coherent workspace.

    .PARAMETER RootDir
      Directory where repos will be cloned. Default: "$env:USERPROFILE\filament-ecosystem"

    .EXAMPLE
      .\bootstrap.ps1 -RootDir "$env:USERPROFILE\filament-ecosystem"
    #>

    [CmdletBinding()]
    param(
      [string]$RootDir = (Join-Path $env:USERPROFILE "filament-ecosystem"),
      [switch]$PullIfExists
    )

    $ErrorActionPreference = "Stop"

    function Assert-Command([string]$Name) {
      if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Missing required command '$Name'. Install it and re-run."
      }
    }

    Assert-Command git

    $repos = @(
      @{ Name = "Filament-Sync";             Url = "https://github.com/pickmanmike/Filament-Sync.git" },
      @{ Name = "Filament-Sync-Service";     Url = "https://github.com/pickmanmike/Filament-Sync-Service.git" },
      @{ Name = "K2-RFID";                   Url = "https://github.com/pickmanmike/K2-RFID.git" },
      @{ Name = "creality-hi-spoolman-tools";Url = "https://github.com/pickmanmike/creality-hi-spoolman-tools.git" }
    )

    New-Item -ItemType Directory -Force -Path $RootDir | Out-Null

    foreach ($r in $repos) {
      $target = Join-Path $RootDir $r.Name

      if (Test-Path $target) {
        Write-Host "Repo exists: $($r.Name) -> $target"
        if ($PullIfExists) {
          Write-Host "  Pulling latest..."
          Push-Location $target
          try {
            git pull
          } finally {
            Pop-Location
          }
        }
        continue
      }

      Write-Host "Cloning $($r.Name)..."
      git clone $r.Url $target
    }

    Write-Host ""
    Write-Host "Done. Next steps:"
    Write-Host "  1) Install Spoolman (see docs/00-Quickstart.md)"
    Write-Host "  2) Follow each repo README for config + setup"
    Write-Host "  3) Return here for architecture + troubleshooting docs"

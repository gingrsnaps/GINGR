[CmdletBinding()]
param([switch]$NoOpen, [ValidateSet("Balanced","Fast","Maximum")] [string]$BuildProfile = "Balanced", [switch]$PackageOnly)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$logDir = Join-Path $PSScriptRoot 'build-logs'
New-Item -ItemType Directory -Force $logDir | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$log = Join-Path $logDir "build-$stamp.log"
Start-Transcript -Path $log
try {
    . (Join-Path $PSScriptRoot 'GINGR-SETUP.ps1')
    Initialize-GingrBuild (-not $NoOpen)
    git --version; cargo --version; rustup show active-toolchain; node --version; pnpm --version
    if (-not (Test-Path .git)) {
        git init
        if ($LASTEXITCODE) { throw 'git init failed' }
        git add -A
        if ($LASTEXITCODE) { throw 'git add failed' }
        git -c user.name=GINGR -c user.email=local@gingr.invalid commit -m 'GINGR source snapshot'
        if ($LASTEXITCODE) { throw 'git commit failed' }
    }
    $dirty = @(git status --porcelain=v1 --untracked-files=all)
    if ($LASTEXITCODE) { throw 'git status failed' }
    if ($dirty.Count -gt 0) {
        if ($PackageOnly) { throw 'Source changed. Run developer\BUILD-GINGR.cmd before packaging.' }
        & "$PSScriptRoot\scripts\build-release.ps1" -AllowDirty -BuildProfile $BuildProfile
    } elseif ($PackageOnly) {
        & "$PSScriptRoot\scripts\build-release.ps1" -SkipBuild -BuildProfile $BuildProfile
    } else {
        & "$PSScriptRoot\scripts\build-release.ps1" -ReuseBuildId -BuildProfile $BuildProfile
    }
    Write-Host "Build completed: dist\GINGR-v0.5.0-Setup.exe"
    if (-not $NoOpen) { Invoke-Item (Join-Path $PSScriptRoot 'dist') }
} catch {
    Write-Host "BUILD FAILED: $_" -ForegroundColor Red
    Write-Host "Log: $log"
    throw
} finally { Stop-Transcript }

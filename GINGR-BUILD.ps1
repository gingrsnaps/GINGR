[CmdletBinding()]
param([switch]$NoOpen, [ValidateSet("Balanced","Fast","Maximum")] [string]$BuildProfile = "Maximum", [switch]$PackageOnly)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$logDir = Join-Path $PSScriptRoot 'build-logs'
New-Item -ItemType Directory -Force $logDir | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$log = Join-Path $logDir "build-$stamp.log"
Start-Transcript -Path $log
try {
    . (Join-Path $PSScriptRoot "scripts/check-version.ps1")
    $version = Assert-GingrVersion $PSScriptRoot
    Write-Host "GINGR v$version - $BuildProfile build"
    . (Join-Path $PSScriptRoot 'GINGR-SETUP.ps1')
    Initialize-GingrBuild (-not $NoOpen)
    git --version; cargo --version; rustup show active-toolchain; node --version; pnpm --version
    if (-not (Test-Path .git)) {
        git init -q
        if ($LASTEXITCODE) { throw 'git init failed' }
        git add -A
        if ($LASTEXITCODE) { throw 'git add failed' }
        git -c user.name=GINGR -c user.email=local@gingr.invalid commit -q -m 'GINGR source snapshot'
        if ($LASTEXITCODE) { throw 'git commit failed' }
    }
    $dirty = @(git status --porcelain=v1 --untracked-files=all)
    if ($LASTEXITCODE) { throw 'git status failed' }
    if ($dirty.Count -gt 0) {
        if ($PackageOnly) { throw 'Source changed. Run BUILD-GINGR.cmd before packaging.' }
        & "$PSScriptRoot\scripts\build-release.ps1" -AllowDirty -BuildProfile $BuildProfile
    } elseif ($PackageOnly) {
        & "$PSScriptRoot\scripts\build-release.ps1" -SkipBuild -BuildProfile $BuildProfile
    } else {
        & "$PSScriptRoot\scripts\build-release.ps1" -ReuseBuildId -BuildProfile $BuildProfile
    }
    & "$PSScriptRoot\scripts\publish-root.ps1" -Repo $PSScriptRoot -Version $version
    Write-Host "Build completed: GINGR.exe and GINGR-Setup.exe in $PSScriptRoot"
    if (-not $NoOpen) { Invoke-Item $PSScriptRoot }
} catch {
    Write-Host "BUILD FAILED: $_" -ForegroundColor Red
    Write-Host "Log: $log"
    throw
} finally { Stop-Transcript }

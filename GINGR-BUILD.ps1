[CmdletBinding()]
param([switch]$NoOpen, [ValidateSet('Balanced','Fast','Maximum')] [string]$BuildProfile='Maximum', [switch]$PackageOnly, [switch]$Interactive)
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
. "$PSScriptRoot\scripts\check-version.ps1"
$version=Assert-GingrVersion $PSScriptRoot
$install=$false
if ($Interactive) {
    Write-Host "`n  GINGR  /  v$version" -ForegroundColor Yellow
    Write-Host '  BY GINGRSNAPS | VODKA / LARP'
    Write-Host ('='*64) -ForegroundColor DarkGray
    Write-Host '  1  Maximum release - build and open installer (default)'
    Write-Host '  2  Optimized release - Thin LTO, build and open installer'
    Write-Host '  3  Maximum release - build only'
    Write-Host '  4  Fast release - development/testing'
    Write-Host '  5  Repackage existing Maximum build'
    Write-Host '  0  Exit'
    $choice=Read-Host 'Select option [1]'
    switch ($choice) {
        '' {$install=$true}
        '1' {$install=$true}
        '2' {$BuildProfile='Balanced';$install=$true}
        '3' {}
        '4' {$BuildProfile='Fast'}
        '5' {$PackageOnly=$true}
        '0' {return}
        default {throw 'Invalid option. Run BUILD-GINGR.cmd again.'}
    }
}
$logDir=Join-Path $PSScriptRoot 'build-logs'
New-Item -ItemType Directory -Force $logDir | Out-Null
$lock=[IO.File]::Open((Join-Path $logDir 'build.lock'),'OpenOrCreate','ReadWrite','None')
$stamp=Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$session=Join-Path $logDir $stamp
New-Item -ItemType Directory -Force $session | Out-Null
$env:GINGR_DIAGNOSTIC_DIR=$session
$timer=[Diagnostics.Stopwatch]::StartNew()
$stage='Preflight';$failure=$null;$monitor=$null;$transcribing=$false
try {
    Start-Transcript -Path (Join-Path $session 'build.log');$transcribing=$true
    Write-Host "`n[1/4] Preflight | $BuildProfile" -ForegroundColor Cyan
    $os=Get-CimInstance Win32_OperatingSystem
    $cpu=Get-CimInstance Win32_Processor
    $hardware=[ordered]@{OS=$os.Caption;Build=$os.BuildNumber;RAMGiB=[math]::Round($os.TotalVisibleMemorySize/1MB,1);CPU=@($cpu | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors);GPU=@(Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion)}
    $hardware | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $session 'system-information.json')
    Write-Host "CPU: $($cpu.Name -join ', ') | RAM: $($hardware.RAMGiB) GiB"
    $drive=(Get-Item $PSScriptRoot).PSDrive
    if ($drive.Free -lt 10GB) {throw 'Less than 10 GiB free on source drive. Free space before building.'}
    if ($drive.Free -lt 30GB) {Write-Warning 'Less than 30 GiB free; compilation may require more space.'}
    $stage='Dependencies'
    Write-Host '[2/4] Verify build dependencies' -ForegroundColor Cyan
    . "$PSScriptRoot\GINGR-SETUP.ps1"
    Initialize-GingrBuild (-not $NoOpen)
    $toolchain=foreach ($tool in @('git','cargo','rustc','node','pnpm')) { "${tool} : $(& $tool --version)" }
    $toolchain | Set-Content (Join-Path $session 'toolchain.txt');$toolchain | Write-Host
    if (-not (Test-Path .git)) {
        git init -q; if ($LASTEXITCODE) {throw 'git init failed'}
        git add -A; if ($LASTEXITCODE) {throw 'git add failed'}
        git -c user.name=GINGR -c user.email=local@gingr.invalid commit -q -m 'GINGR source snapshot'; if ($LASTEXITCODE) {throw 'git commit failed'}
    }
    $dirty=@(git status --porcelain=v1 --untracked-files=all);if ($LASTEXITCODE) {throw 'git status failed'}
    $stage='Compile and package'
    Write-Host '[3/4] Compile and package. Final linking can be quiet for a long time.' -ForegroundColor Cyan
    $monitor=Start-Job -FilePath "$PSScriptRoot\scripts\monitor-build.ps1" -ArgumentList $PID,$session
    if ($dirty.Count) {
        if ($PackageOnly) {throw 'Source changed; rebuild before packaging.'}
        & "$PSScriptRoot\scripts\build-release.ps1" -AllowDirty -BuildProfile $BuildProfile
    } elseif ($PackageOnly) { & "$PSScriptRoot\scripts\build-release.ps1" -SkipBuild -BuildProfile $BuildProfile }
    else { & "$PSScriptRoot\scripts\build-release.ps1" -ReuseBuildId -BuildProfile $BuildProfile }
    $stage='Publish'
    Write-Host '[4/4] Verify and publish root files' -ForegroundColor Cyan
    & "$PSScriptRoot\scripts\publish-root.ps1" -Repo $PSScriptRoot -Version $version
    Write-Host 'BUILD COMPLETED | GINGR-Setup.exe / GINGR.exe / GINGR-Portable.zip' -ForegroundColor Green
} catch {
    $failure=$_.ToString();Write-Host "BUILD FAILED ($stage): $failure" -ForegroundColor Red
} finally {
    if ($monitor) {Stop-Job $monitor -ErrorAction SilentlyContinue;Remove-Job $monitor -Force -ErrorAction SilentlyContinue}
    $timer.Stop()
    $target=if ($env:CARGO_TARGET_DIR) {$env:CARGO_TARGET_DIR} else {Join-Path $PSScriptRoot 'target'}
    if ($BuildProfile -ne 'Maximum') {$target=Join-Path $target $BuildProfile}
    foreach ($name in @('runtime','launcher')) {
        $timingRoot=if ($name -eq 'runtime') {$target} else {Join-Path $target 'launcher'}
        $report=Join-Path $timingRoot 'cargo-timings\cargo-timing.html'
        if (Test-Path $report) {Copy-Item $report (Join-Path $session ('cargo-'+$name+'-timings.html')) -ErrorAction SilentlyContinue}
    }
    [ordered]@{Version=$version;Profile=$BuildProfile;Stage=$stage;Success=($null -eq $failure);Error=$failure;ElapsedSeconds=$timer.Elapsed.TotalSeconds} | ConvertTo-Json | Set-Content (Join-Path $session 'build-summary.json')
    if ($transcribing) {Stop-Transcript}
    try {Compress-Archive -Path (Join-Path $session '*') -DestinationPath (Join-Path $PSScriptRoot 'GINGR-Build-Diagnostics.zip') -Force} catch {Write-Warning "Diagnostic ZIP failed: $_"}
    Remove-Item Env:GINGR_DIAGNOSTIC_DIR -ErrorAction SilentlyContinue
    $lock.Dispose()
}
Write-Host "Logs: $session" -ForegroundColor Cyan
Write-Host 'Review diagnostics for private paths before sharing.'
if ($failure) {throw $failure}
if ($install) {Start-Process -FilePath (Join-Path $PSScriptRoot 'GINGR-Setup.exe')}
elseif (-not $NoOpen) {Invoke-Item $PSScriptRoot}

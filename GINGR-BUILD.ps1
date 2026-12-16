[CmdletBinding()]
param([switch]$NoOpen, [ValidateSet('Balanced','Fast','Maximum')] [string]$BuildProfile='Balanced', [switch]$PackageOnly, [switch]$Interactive)
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
. "$PSScriptRoot\scripts\check-version.ps1"
$version=(Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'VERSION')).Trim()
$install=$false
$ProgressPreference='SilentlyContinue'
. "$PSScriptRoot\scripts\console-mode.ps1"
if ($Interactive) {
    Write-Host "`n  GINGR  /  v$version" -ForegroundColor Yellow
    Write-Host '  BY GINGRSNAPS | VODKA / LARP'
    Write-Host ('='*64) -ForegroundColor DarkGray
    Write-Host '  1  Standard build & install' -ForegroundColor Green
    Write-Host '  2  Performance-ready build & install (default)'
    Write-Host '  3  Advanced: Optimized build only'
    Write-Host '  4  Fast release - development/testing'
    Write-Host '  5  Advanced: Repackage existing Optimized build'
    Write-Host '  6  Advanced: Maximum compiler optimization'
    Write-Host '  0  Exit'
    $choice=Read-Host 'Select option [2]'
    switch ($choice) {
        '' {$install=$true}
        '1' {$install=$true}
        '2' {$install=$true}
        '3' {}
        '4' {$BuildProfile='Fast'}
        '5' {$PackageOnly=$true}
        '6' {$BuildProfile='Maximum';$install=$true}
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
$env:GINGR_SIMPLE_BUILD=if ($Interactive -and $choice -in @('','1','2')) {'1'} else {'0'}
$cacheLock=$null
$consoleState=$null
$stage='Preflight';$failure=$null;$monitor=$null;$transcribing=$false
try {
    $consoleState=Disable-GingrQuickEdit
    $consoleState | ConvertTo-Json | Set-Content (Join-Path $session 'console-state.json')
    Start-Transcript -Path (Join-Path $session 'build.log');$transcribing=$true
    $stage='Version validation'
    $version=Assert-GingrVersion $PSScriptRoot
    $stage='Preflight'
    Write-Host "`n[1/4] Preflight | $BuildProfile" -ForegroundColor Cyan
    $os=Get-CimInstance Win32_OperatingSystem
    $cpu=Get-CimInstance Win32_Processor
    $hardware=[ordered]@{OS=$os.Caption;Build=$os.BuildNumber;RAMGiB=[math]::Round($os.TotalVisibleMemorySize/1MB,1);CPU=@($cpu | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors);Architecture=$os.OSArchitecture;FreeRAMMiB=[math]::Round($os.FreePhysicalMemory/1KB);GPU=@(Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion,PNPDeviceID,CurrentHorizontalResolution,CurrentVerticalResolution,CurrentRefreshRate);Storage=@(Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | Select-Object DeviceID,Size,FreeSpace)}
    $hardware | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $session 'system-information.json')
    Write-Host "CPU: $($cpu.Name -join ', ') | RAM: $($hardware.RAMGiB) GiB"
    $drive=(Get-Item $PSScriptRoot).PSDrive
    if ($drive.Free -lt 10GB) {throw 'Less than 10 GiB free on source drive. Free space before building.'}
    if ($drive.Free -lt 30GB) {Write-Warning 'Less than 30 GiB free; compilation may require more space.'}
    Write-Progress -Activity 'GINGR build' -Status 'System checks complete' -PercentComplete 3
    $stage='Dependencies'
    Write-Host '[2/4] Verify build dependencies' -ForegroundColor Cyan
    . "$PSScriptRoot\GINGR-SETUP.ps1"
    Initialize-GingrBuild (-not $NoOpen)
    $stage='Native compiler preflight'
    . "$PSScriptRoot\scripts\native-preflight.ps1"
    Initialize-GingrNativeCompiler $session $PSScriptRoot
    $toolchain=foreach ($tool in @('git','cargo','rustc','node','pnpm')) { "${tool} : $(& $tool --version)" }
    $toolchain | Set-Content (Join-Path $session 'toolchain.txt');$toolchain | Write-Host
    if (-not (Test-Path .git)) {
        git init -q; if ($LASTEXITCODE) {throw 'git init failed'}
        git -c core.autocrlf=false -c core.safecrlf=false add -A; if ($LASTEXITCODE) {throw 'git add failed'}
        git -c user.name=GINGR -c user.email=local@gingr.invalid commit -q -m 'GINGR source snapshot'; if ($LASTEXITCODE) {throw 'git commit failed'}
    }
    $dirty=@(git status --porcelain=v1 --untracked-files=all);if ($LASTEXITCODE) {throw 'git status failed'}
    $stage='Compile and package'
    # Never reuse compiled build scripts from a different checkout.
    $cacheBase=if ($env:CARGO_TARGET_DIR) {$env:CARGO_TARGET_DIR} else {Join-Path $env:LOCALAPPDATA 'GINGR\BuildCache\v3-target'}
    $identity=(Get-Item -LiteralPath $PSScriptRoot).FullName.ToLowerInvariant() + '|' + $version + '|' + ($toolchain -join '|') + '|' + $env:VCToolsVersion + '|' + $env:WindowsSDKVersion
    $sha=[Security.Cryptography.SHA256]::Create()
    try {$key=([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($identity)))).Replace('-','').Substring(0,24)} finally {$sha.Dispose()}
    $env:CARGO_TARGET_DIR=Join-Path $cacheBase $key
    @("Identity: $identity", "Target: $env:CARGO_TARGET_DIR") | Set-Content (Join-Path $session 'cache-validation.log')
    New-Item -ItemType Directory -Force $env:CARGO_TARGET_DIR | Out-Null
    $cacheLock=[IO.File]::Open((Join-Path $env:CARGO_TARGET_DIR 'gingr-build.lock'),'OpenOrCreate','ReadWrite','None')
    if ((Get-Item $env:CARGO_TARGET_DIR).PSDrive.Free -lt 10GB) {throw 'Insufficient space on build cache drive.'}
    $jobs=[math]::Max(1,[math]::Min(($cpu | Measure-Object NumberOfLogicalProcessors -Sum).Sum,[math]::Floor(($os.FreePhysicalMemory/1MB-2)/2)))
    if (-not $env:CARGO_BUILD_JOBS) {$env:CARGO_BUILD_JOBS=[string]$jobs}
    Write-Host "Compiler jobs: $env:CARGO_BUILD_JOBS | Cache: $env:CARGO_TARGET_DIR"
    Write-Progress -Activity 'GINGR build' -Status 'Dependencies ready' -PercentComplete 10
    Write-Host '[3/4] Compile and package. Final linking can be quiet for a long time.' -ForegroundColor Cyan
    $monitor=Start-Job -FilePath "$PSScriptRoot\scripts\monitor-build.ps1" -ArgumentList $PID,$session
    if ($dirty.Count) {
        if ($PackageOnly) {throw 'Source changed; rebuild before packaging.'}
        & "$PSScriptRoot\scripts\build-release.ps1" -AllowDirty -BuildProfile $BuildProfile
    } elseif ($PackageOnly) { & "$PSScriptRoot\scripts\build-release.ps1" -SkipBuild -BuildProfile $BuildProfile }
    else { & "$PSScriptRoot\scripts\build-release.ps1" -ReuseBuildId -BuildProfile $BuildProfile }
    Write-Progress -Activity 'GINGR build' -Status 'Verifying root outputs' -PercentComplete 95
    $stage='Publish'
    Write-Host '[4/4] Verify and publish root files' -ForegroundColor Cyan
    & "$PSScriptRoot\scripts\publish-root.ps1" -Repo $PSScriptRoot -Version $version
    Write-Progress -Activity 'GINGR build' -Status 'Verified' -PercentComplete 100
    Write-Host ('='*72) -ForegroundColor DarkGray
    Write-Host ('  BUILD COMPLETED | Total elapsed: '+$timer.Elapsed.ToString('hh\:mm\:ss')) -ForegroundColor Green
    Write-Host '  GINGR-Setup.exe     Install or share'
    Write-Host '  GINGR.exe           Launch locally with accompanying files'
    Write-Host '  GINGR-Portable.zip  Portable distribution'
    Write-Host ('='*72) -ForegroundColor DarkGray
} catch {
    $failure=($_ | Out-String); $failure | Set-Content (Join-Path $session 'errors.log');Write-Host "BUILD FAILED ($stage): $failure" -ForegroundColor Red
} finally {
    Restore-GingrQuickEdit $consoleState
    if ($monitor) {Stop-Job $monitor -ErrorAction SilentlyContinue;Remove-Job $monitor -Force -ErrorAction SilentlyContinue}
    $timer.Stop()
    $target=if ($env:CARGO_TARGET_DIR) {$env:CARGO_TARGET_DIR} else {Join-Path $PSScriptRoot 'target'}
    if ($BuildProfile -ne 'Maximum') {$target=Join-Path $target $BuildProfile}
    foreach ($name in @('runtime','launcher')) {
        $timingRoot=if ($name -eq 'runtime') {$target} else {Join-Path $target 'launcher'}
        $report=Join-Path $timingRoot 'cargo-timings\cargo-timing.html'
        if ((Test-Path $report) -and (Get-Item $report).LastWriteTime -ge (Get-Item $session).CreationTime) {Copy-Item $report (Join-Path $session ('cargo-'+$name+'-timings.html')) -ErrorAction SilentlyContinue}
    }
    [ordered]@{Version=$version;Profile=$BuildProfile;Stage=$stage;Success=($null -eq $failure);Error=$failure;ElapsedSeconds=$timer.Elapsed.TotalSeconds} | ConvertTo-Json | Set-Content (Join-Path $session 'build-summary.json')
    if ($transcribing) {Stop-Transcript}
    try {Compress-Archive -Path (Join-Path $session '*') -DestinationPath (Join-Path $PSScriptRoot 'GINGR-Build-Diagnostics.zip') -Force} catch {Write-Warning "Diagnostic ZIP failed: $_"}
    Remove-Item Env:GINGR_DIAGNOSTIC_DIR -ErrorAction SilentlyContinue
    Write-Progress -Activity 'GINGR build' -Completed
    if ($cacheLock) {$cacheLock.Dispose()}
    $lock.Dispose()
}
Write-Host "Logs: $session" -ForegroundColor Cyan
Write-Host 'Review diagnostics for private paths before sharing.'
if ($failure) {
    Write-Host '  Build did not finish. Existing installed game data was not removed.' -ForegroundColor Yellow
    Write-Host "  Share: $(Join-Path $PSScriptRoot 'GINGR-Build-Diagnostics.zip')"
    if ($Interactive) { if ((Read-Host 'Open diagnostic folder? [Y/n]') -notmatch '^(n|no)$') {Invoke-Item $session} }
    exit 1
}
if ($install) {Start-Process -FilePath (Join-Path $PSScriptRoot 'GINGR-Setup.exe')}
elseif (-not $NoOpen) {Invoke-Item $PSScriptRoot}

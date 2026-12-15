# Called by the build script. Installs tools only after explicit consent.
function Refresh-GingrPath {
    $paths = @($env:Path, [Environment]::GetEnvironmentVariable('Path','Machine'), [Environment]::GetEnvironmentVariable('Path','User'), "$env:USERPROFILE\.cargo\bin", "$env:APPDATA\npm", "$env:ProgramFiles\Git\cmd", "$env:ProgramFiles\nodejs")
    $env:Path = (($paths -join ';') -split ';' | Where-Object { $_ } | Select-Object -Unique) -join ';'
}
function Invoke-GingrNative([string]$Exe, [string[]]$Arguments) {
    & $Exe @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Exe failed (exit $LASTEXITCODE). Review the log; restart Windows if an installer requests it." }
}
function Find-GingrVS {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    if (Test-Path $vswhere) {
        $result = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
        if ($result) { return ($result | Select-Object -First 1) }
    }
}
function Find-GingrDXC {
    if ($env:DXC -and (Get-Command $env:DXC -ErrorAction SilentlyContinue)) { return $env:DXC }
    $cmd = Get-Command dxc.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $root = Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10\bin'
    foreach ($dir in @(Get-ChildItem $root -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending)) {
        $candidate = Join-Path $dir.FullName 'x64\dxc.exe'
        if (Test-Path $candidate) { return $candidate }
    }
}
function Find-GingrNSIS {
    if ($env:MAKENSIS) {
        $cmd = Get-Command -Name $env:MAKENSIS -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($cmd) { return $cmd.Source }
    }
    $cmd = Get-Command makensis.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { return $cmd.Source }
    foreach ($root in @(${env:ProgramFiles(x86)}, $env:ProgramFiles, "$env:LOCALAPPDATA\Programs")) {
        if ($root) {
            $candidate = Join-Path $root 'NSIS\makensis.exe'
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
        }
    }
    foreach ($key in @('HKLM:\SOFTWARE\NSIS','HKLM:\SOFTWARE\WOW6432Node\NSIS','HKCU:\SOFTWARE\NSIS')) {
        $entry = Get-Item -LiteralPath $key -ErrorAction SilentlyContinue
        if ($entry) {
            $root = $entry.GetValue('')
            if ($root) {
                $candidate = Join-Path $root 'makensis.exe'
                if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
            }
        }
    }
}
function Install-GingrPackage([string]$Id, [string[]]$Extra = @()) {
    Invoke-GingrNative 'winget.exe' (@('install','--id',$Id,'--exact','--source','winget','--accept-package-agreements','--accept-source-agreements') + $Extra)
    Refresh-GingrPath
}
function Initialize-GingrBuild([bool]$AllowInstall) {
    Refresh-GingrPath
    $missing = @()
    foreach ($tool in @('git','rustup','cargo','node','npm','pnpm')) { if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { $missing += $tool } }
    if (-not (Find-GingrVS)) { $missing += 'Visual Studio C++ Build Tools' }
    if (-not (Find-GingrDXC)) { $missing += 'Windows SDK / DXC' }
    if (-not (Find-GingrNSIS)) { $missing += 'NSIS installer compiler' }
    if ($missing.Count) {
        Write-Host ('Missing: ' + ($missing -join ', ')) -ForegroundColor Yellow
        if (-not $AllowInstall) { throw 'Prerequisites missing. Run developer\BUILD-GINGR.cmd interactively to install them.' }
        if ((Read-Host 'Install missing development tools from official package sources? Internet, disk space and UAC may be required. [y/N]') -notmatch '^(y|yes)$') { throw 'Setup declined; no installation started.' }
        if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) { throw 'Windows Package Manager missing. Install/update Microsoft App Installer from Microsoft Store, then rerun.' }
        if (-not (Find-GingrNSIS)) { Install-GingrPackage 'NSIS.NSIS' }
        if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Install-GingrPackage 'Git.Git' }
        if (-not (Get-Command rustup -ErrorAction SilentlyContinue)) { Install-GingrPackage 'Rustlang.Rustup' }
        if (-not (Get-Command node -ErrorAction SilentlyContinue)) { Install-GingrPackage 'OpenJS.NodeJS.LTS' }
        if (-not (Find-GingrVS) -or -not (Find-GingrDXC)) {
            Install-GingrPackage 'Microsoft.VisualStudio.2022.BuildTools' @('--override','--wait --passive --norestart --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended')
        }
        if (-not (Get-Command pnpm -ErrorAction SilentlyContinue)) { Invoke-GingrNative 'npm.cmd' @('install','--global','pnpm@11.21.0') }
        Refresh-GingrPath
    }
    foreach ($tool in @('git','rustup','cargo','node','pnpm')) { if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { throw "$tool still unavailable after setup. Restart Windows and rerun developer\BUILD-GINGR.cmd." } }
    if (-not (Find-GingrVS)) { throw 'C++ toolchain not detected. Open Visual Studio Installer and select Desktop development with C++.' }
    $dxc = Find-GingrDXC
    if (-not $dxc) { throw 'DXC not detected. Add a recent Windows SDK in Visual Studio Installer, then rerun.' }
    $env:DXC = $dxc
    $nsis = Find-GingrNSIS
    if (-not $nsis) { throw 'NSIS not detected after setup. Install NSIS from https://nsis.sourceforge.io/Download and rerun, or set MAKENSIS to its full executable path.' }
    $env:MAKENSIS = $nsis
    Write-Host "NSIS compiler: $nsis"
    Invoke-GingrNative $nsis @('/VERSION')
    Invoke-GingrNative 'rustup.exe' @('show','active-toolchain')
}

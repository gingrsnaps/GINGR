param([Parameter(Mandatory=$true)][string]$Repo,[Parameter(Mandatory=$true)][string]$Version)
$ErrorActionPreference = 'Stop'
$dist = Join-Path $Repo 'dist'
$payload = Join-Path $dist 'vodka-win64'
$stage = Join-Path $Repo ('.gingr-publish-' + [guid]::NewGuid().ToString('N'))
$items = [ordered]@{}
foreach ($name in @('GINGR.exe','vodka.exe','vodka-launcher.exe','D3D12','shader-replace','licenses')) {
    $source = Join-Path $payload $name
    if (!(Test-Path -LiteralPath $source)) { throw "Missing release resource: $source" }
    if ((Get-Item -LiteralPath $source -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Redirected release resource: $source" }
    if ((Get-Item -LiteralPath $source).PSIsContainer) {
        foreach ($file in Get-ChildItem -LiteralPath $source -File -Recurse) {
            $relative = $file.FullName.Substring($payload.Length + 1)
            $items[$relative] = $file.FullName
        }
    } else { $items[$name] = $source }
}
$items['GINGR-Setup.exe'] = Join-Path $dist "GINGR-v$Version-Setup.exe"
$items['GINGR-Portable.zip'] = Join-Path $dist "GINGR-v$Version-Portable.zip"
# Validate all inputs and stage copies before replacing any existing files.
New-Item -ItemType Directory -Path $stage | Out-Null
$done = @()
try {
    foreach ($name in $items.Keys) {
        $source = $items[$name]
        if (!(Test-Path -LiteralPath $source -PathType Leaf)) { throw "Missing $source" }
        $dest = Join-Path $Repo $name
        $parent = Split-Path -Parent $dest
        while ($parent -ne $Repo) {
            if ((Test-Path -LiteralPath $parent) -and ((Get-Item -LiteralPath $parent -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Redirected output directory: $parent" }
            $parent = Split-Path -Parent $parent
        }
        if ((Test-Path -LiteralPath $dest) -and ((Get-Item -LiteralPath $dest -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Redirected output: $dest" }
        $temp = Join-Path $stage "new/$name"
        New-Item -ItemType Directory -Force (Split-Path -Parent $temp) | Out-Null
        Copy-Item -LiteralPath $source -Destination $temp
        if ((Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath $temp).Hash) { throw "Copy verification failed: $name" }
    }
    foreach ($name in $items.Keys) {
        $dest = Join-Path $Repo $name
        $temp = Join-Path $stage "new/$name"
        $old = Join-Path $stage "old/$name"
        New-Item -ItemType Directory -Force (Split-Path -Parent $dest) | Out-Null
        New-Item -ItemType Directory -Force (Split-Path -Parent $old) | Out-Null
        if (Test-Path -LiteralPath $dest) { [IO.File]::Replace($temp,$dest,$old) } else { [IO.File]::Move($temp,$dest) }
        $done += $name
    }
    $sums = foreach ($name in @('GINGR.exe','GINGR-Setup.exe','GINGR-Portable.zip')) { "$((Get-FileHash -LiteralPath (Join-Path $Repo $name)).Hash.ToLowerInvariant())  $name" }
    Set-Content -LiteralPath (Join-Path $Repo 'SHA256SUMS-root.txt') -Value $sums -Encoding ascii
} catch {
    foreach ($name in $done) {
        $dest = Join-Path $Repo $name
        $old = Join-Path $stage "old/$name"
        try { if (Test-Path -LiteralPath $old) { [IO.File]::Replace($old,$dest,$null) } else { [IO.File]::Delete($dest) } } catch { Write-Warning "Restore manually from $stage : $name" }
    }
    Write-Warning "Publication failed. Recovery files retained at $stage"
    throw
}
Remove-Item -LiteralPath $stage -Recurse -Force

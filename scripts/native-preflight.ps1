# Verify the same x64 MSVC environment used by the native dependencies.
function Initialize-GingrNativeCompiler([string]$Session, [string]$Repo) {
    $vs = Find-GingrVS
    if (-not $vs) { throw 'Visual Studio C++ Build Tools not found.' }
    $vcvars = Join-Path $vs 'VC\Auxiliary\Build\vcvars64.bat'
    if (-not (Test-Path -LiteralPath $vcvars)) { throw 'Missing vcvars64.bat. Repair Desktop development with C++ in Visual Studio Installer.' }
    $probe = Join-Path $Session 'native-preflight'
    New-Item -ItemType Directory -Force $probe | Out-Null
    $log = Join-Path $Session 'native-preflight.log'
    $batch = Join-Path $probe 'environment.cmd'
    @('@echo off', ('call "{0}" > "{1}" 2>&1' -f $vcvars,$log), 'if errorlevel 1 exit /b 1', 'set') | Set-Content -LiteralPath $batch -Encoding ASCII
    $vars = & cmd.exe /d /c "`"$batch`""
    if ($LASTEXITCODE -ne 0) { throw "MSVC environment initialization failed. See $log" }
    foreach ($line in $vars) {
        if ($line -match '^([^=]+)=(.*)$') { [Environment]::SetEnvironmentVariable($Matches[1],$Matches[2],'Process') }
    }
    $cl = (Get-Command cl.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
    Add-Content $log "Compiler: $cl`nWindows SDK: $env:WindowsSDKVersion`nMSVC: $env:VCToolsVersion"
    # Record custom compiler overrides without silently changing user configuration.
    Get-ChildItem Env: | Where-Object Name -match '^(CC($|_)|CFLAGS($|_)|CL$|_CL_$|AR($|_)|LARP_(DEFLATE|OPUS)_SRC$)' | ForEach-Object { Add-Content $log ("Override: {0}={1}" -f $_.Name,$_.Value) }
    $deflate = if ($env:LARP_DEFLATE_SRC) {$env:LARP_DEFLATE_SRC} else {Join-Path $Repo 'third-party\libdeflate-1.27'}
    $opus = if ($env:LARP_OPUS_SRC) {$env:LARP_OPUS_SRC} else {Join-Path $Repo 'third-party\opus-1.5.2'}
    foreach ($file in @((Join-Path $deflate 'libdeflate.h'),(Join-Path $deflate 'lib\deflate_decompress.c'),(Join-Path $opus 'include\opus.h'),(Join-Path $opus 'celt_sources.mk'),(Join-Path $opus 'silk_sources.mk'),(Join-Path $opus 'opus_sources.mk'))) {
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {throw "Native dependency source missing: $file. Extract the full ZIP or correct the source override."}
    }
    @'
#include <stdatomic.h>
#include <stdint.h>
int main(void) { atomic_int x = 0; return atomic_fetch_add(&x, 1); }
'@ | Set-Content (Join-Path $probe 'c11.c') -Encoding ASCII
    @'
#include <windows.h>
int main(void) { return GetCurrentProcessId() == 0; }
'@ | Set-Content (Join-Path $probe 'sdk.c') -Encoding ASCII
    @'
#include <immintrin.h>
__m256i test(__m256i a, __m256i b) { return _mm256_add_epi32(a,b); }
'@ | Set-Content (Join-Path $probe 'avx2.c') -Encoding ASCII
    Push-Location $probe
    try {
        $ErrorActionPreference = 'Continue'
        & $cl /nologo sdk.c /Fe:sdk.exe 2>&1 | ForEach-Object { Add-Content $log $_.ToString() }
        if ($LASTEXITCODE -ne 0) { throw "Windows SDK compile/link test failed. See $log" }
        & $cl /nologo /std:c11 /experimental:c11atomics c11.c /Fe:c11.exe 2>&1 | ForEach-Object { Add-Content $log $_.ToString() }
        if ($LASTEXITCODE -ne 0) { throw "C11/Windows SDK compiler test failed. See $log. Inspect the actual compiler output; C11 atomics require /experimental:c11atomics." }
        & $cl /nologo /c /arch:AVX2 avx2.c 2>&1 | ForEach-Object { Add-Content $log $_.ToString() }
        if ($LASTEXITCODE -ne 0) { throw "AVX2 compiler test failed. See $log. Repair the x64 C++ toolchain." }
    } finally { Pop-Location }
    Write-Host '  [OK] Native compiler, C11, Windows SDK and AVX2 checks passed.' -ForegroundColor Green
}

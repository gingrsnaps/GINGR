function Disable-GingrQuickEdit {
    try {
        if (-not ('GingrConsoleMode' -as [type])) {
            Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class GingrConsoleMode {
 [DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int n);
 [DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr h, out uint mode);
 [DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr h, uint mode);
}
'@
        }
        $h=[GingrConsoleMode]::GetStdHandle(-10); [uint32]$mode=0
        if ([GingrConsoleMode]::GetConsoleMode($h,[ref]$mode)) {
            $changed=[GingrConsoleMode]::SetConsoleMode($h,[uint32](($mode -bor 128) -band 4294967231L))
            return @{Available=$true;Changed=$changed;Original=$mode}
        }
    } catch { Write-Warning "Console mode unavailable: $_" }
    return @{Available=$false;Changed=$false}
}
function Restore-GingrQuickEdit($state) {
    if ($state -and $state.Changed) { try { $null=[GingrConsoleMode]::SetConsoleMode([GingrConsoleMode]::GetStdHandle(-10),[uint32]$state.Original) } catch {} }
}

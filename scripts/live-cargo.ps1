# Poll redirected native output without blocking the foreground heartbeat.
function Invoke-GingrLiveCargo([string[]]$CargoArgs,[string]$Label,[int]$StartPercent,[int]$EndPercent) {
    $session=$env:GINGR_DIAGNOSTIC_DIR
    $temporary=-not $session
    if ($temporary) {$session=Join-Path ([IO.Path]::GetTempPath()) ('gingr-'+[guid]::NewGuid()); New-Item -ItemType Directory $session | Out-Null}
    $prefix=if ($Label -match 'native dependencies') {'native-dependencies'} elseif ($Label -match 'engine') {'engine'} else {'launcher'}
    $out=Join-Path $session "$prefix-stdout.log"; $err=Join-Path $session "$prefix-stderr.log"
    $oldWhen=$env:CARGO_TERM_PROGRESS_WHEN; $oldWidth=$env:CARGO_TERM_PROGRESS_WIDTH; $oldColor=$env:CARGO_TERM_COLOR
    $p=$null; $readers=@(); $clock=[Diagnostics.Stopwatch]::StartNew(); $lastOutput=0; $lastBeat=-10; $done=0; $total=0; $target='Starting Cargo'; $previousCpu=@{}; $lastSample=0; $lastPrinted=-60; $lastTarget=''; $exitSeen=$false; $fatalSeen=$false; $lastUnitSince=$null
    try {
        $env:CARGO_TERM_PROGRESS_WHEN='always'; $env:CARGO_TERM_PROGRESS_WIDTH='100'; $env:CARGO_TERM_COLOR='never'
        # All arguments are fixed switches or the validated target triple; no shell interpolation.
        $p=Start-Process -FilePath (Get-Command cargo -CommandType Application | Select-Object -First 1 -ExpandProperty Source) -ArgumentList $CargoArgs -WorkingDirectory (Get-Location).Path -RedirectStandardOutput $out -RedirectStandardError $err -NoNewWindow -PassThru
        $null=$p.Handle
        foreach ($path in @($out,$err)) {
            $stream=[IO.File]::Open($path,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::ReadWrite)
            $readers+= [IO.StreamReader]::new($stream,[Text.Encoding]::UTF8)
        }
        do {
            $p.Refresh()
            if ($p.HasExited -and -not $exitSeen) {
                $exitSeen=$true
                [ordered]@{Time=(Get-Date -Format o);Stage=$Label;PID=$p.Id;Event='CargoExited';ExitCode=$p.ExitCode} | ConvertTo-Json -Compress | Add-Content (Join-Path $session 'process-events.jsonl')
            }
            foreach ($reader in $readers) {
                # Bound each pass so a burst of output cannot starve the heartbeat.
                for ($i=0;$i -lt 500 -or $p.HasExited;$i++) {
                    $line=$reader.ReadLine(); if ($null -eq $line) {break}
                    if (-not $line.Trim()) {continue}
                    $lastOutput=$clock.Elapsed.TotalSeconds
                    if ($line -match 'Building\s+\[.*?\]\s+(\d+)/(\d+)(?::\s*(.*))?') {
                        $done=[int]$Matches[1];$total=[int]$Matches[2];if ($Matches.ContainsKey(3) -and $Matches[3]) {$target=$Matches[3]}
                    } elseif ($line -match '^\s*Compiling\s+(.+)') {$target=$Matches[1]}
                    if ($line -match '^\s*error(?:\[.*?\])?:') { $fatalSeen=$true }
                    if ($fatalSeen -or $env:GINGR_SIMPLE_BUILD -ne '1' -or $line -match '^\s*(error|warning|Finished|Caused by:)') {
                        $color=if ($line -match '^\s*error') {'Red'} elseif ($line -match '^\s*warning') {'Yellow'} else {'Gray'}
                        Write-Host ('  {0} | {1}' -f (Get-Date -Format HH:mm:ss),$line) -ForegroundColor $color
                    }
                }
            }
            $now=$clock.Elapsed.TotalSeconds
            if ($now-$lastBeat -ge 3) {
                $lastBeat=$now; $cpuDelta=0.0; $memory=0.0; $count=0; $names='unavailable'; $activity='Sampling'; $cpuText='n/a'
                try {
                    $all=@(Get-CimInstance Win32_Process -Property ProcessId,ParentProcessId,Name -ErrorAction Stop)
                    $ids=@($p.Id)
                    do {$next=@($all | Where-Object {$_.ParentProcessId -in $ids -and $_.ProcessId -notin $ids} | Select-Object -ExpandProperty ProcessId);$ids+=$next} while ($next.Count)
                    $current=@{}; $procs=@(Get-Process -Id $ids -ErrorAction SilentlyContinue)
                    foreach ($proc in $procs) { $key=[string]$proc.Id; $current[$key]=[double]$proc.CPU; if ($previousCpu.ContainsKey($key)) {$cpuDelta+=[math]::Max(0,$current[$key]-$previousCpu[$key])}; $memory+=$proc.WorkingSet64; $count++ }
                    $names=($procs.ProcessName | Sort-Object -Unique) -join ', '
                    if ($lastSample -gt 0) {$cpuText='{0:N1} core-equivalents' -f ($cpuDelta/[math]::Max(.1,$now-$lastSample));$activity=if ($cpuDelta -gt .05) {'CPU activity detected'} else {'Waiting / quiet (not a failure)'}}
                    $previousCpu=$current;$lastSample=$now
                } catch {$activity='Resource sample unavailable'}
                $percent=$StartPercent
                if ($total -gt 0) {$percent=[math]::Min($EndPercent-1,$StartPercent+[math]::Floor(($EndPercent-$StartPercent)*[math]::Min(1,$done/$total)))}
                if ($total -gt 0 -and $done -ge ($total-1)) {
                    if ($null -eq $lastUnitSince) {$lastUnitSince=$now}
                    $finalElapsed=[int]($now-$lastUnitSince)
                    if ($names -match '(?i)(^|, )(link|lld-link|rust-lld)(,|$)') {$activity="Linker observed; final units ${finalElapsed}s"}
                    elseif ($names -match '(?i)rustc') {$activity="Rust compiler active in final units (${finalElapsed}s); $activity"}
                    else {$activity="Final units ${finalElapsed}s; $activity"}
                } else {$lastUnitSince=$null}
                $tasks=if ($total -gt 0) {"$done/$total tasks"} else {'Task count pending'}
                $elapsed=$clock.Elapsed.ToString('hh\:mm\:ss');$quiet=[int]($now-$lastOutput)
                if ($fatalSeen) {$activity='Build error detected; waiting for remaining jobs'}
                $status="$tasks | $elapsed | $activity"
                $taskPercent=if ($total -gt 0) {'{0:N1}%' -f (100*$done/$total)} else {'pending'}
                $barCount=[int][math]::Floor($percent/5)
                $bar=('=' * $barCount)+('.' * (20-$barCount))
                $display=('  [{0}] {1}% est. | {2} | {3} | {4}' -f $bar,$percent,$tasks,$elapsed,$activity)
                if ($fatalSeen) {$display="  [FAILED] $tasks | $elapsed | $activity"}
                if ($env:GINGR_SIMPLE_BUILD -eq '1') {
                    if ($now-$lastPrinted -ge 15 -or $exitSeen) {
                        Write-Host "$display | $cpuText | RAM $([math]::Round($memory/1MB)) MiB" -ForegroundColor Cyan
                        $lastPrinted=$now; $lastTarget=$target
                    }
                } else { Write-Host "$display | $cpuText | RAM $([math]::Round($memory/1MB)) MiB | quiet ${quiet}s" -ForegroundColor Cyan }
                [ordered]@{Time=(Get-Date -Format o);Stage=$Label;PID=$p.Id;TasksDone=$done;TasksTotal=$total;TaskPercent=$taskPercent;Activity=$activity;Target=$target;Exited=$exitSeen} | ConvertTo-Json -Compress | Set-Content (Join-Path $session 'latest-progress.json')
                [pscustomobject]@{Time=(Get-Date -Format o);Stage=$Label;ElapsedSeconds=[math]::Round($now,1);TasksDone=$done;TasksTotal=$total;EstimatedPercent=$percent;Target=$target;QuietSeconds=$quiet;CpuCoreEquivalents=$cpuText;WorkingSetMiB=[math]::Round($memory/1MB,1);Processes=$names;Activity=$activity} | Export-Csv (Join-Path $session 'live-progress.csv') -Append -NoTypeInformation
            }
            if (-not $p.HasExited) {Start-Sleep -Milliseconds 250} else {break}
        } while (-not $p.HasExited -or @($readers | Where-Object {-not $_.EndOfStream}).Count -gt 0)
        $code=$p.ExitCode
        if (-not $exitSeen) { [ordered]@{Time=(Get-Date -Format o);Stage=$Label;PID=$p.Id;Event='CargoExited';ExitCode=$code} | ConvertTo-Json -Compress | Add-Content (Join-Path $session 'process-events.jsonl') }
        if ($code -ne 0) {
            Write-Host "`n  Compiler output (last 100 lines):" -ForegroundColor Red
            Get-Content -Encoding UTF8 -LiteralPath $err -Tail 100 | ForEach-Object {Write-Host $_}
            throw "$Label failed (Cargo exit $code). See $prefix-stderr.log."}
        Write-Host "  [OK] $Label completed in $($clock.Elapsed.ToString('hh\:mm\:ss'))" -ForegroundColor Green
    } finally {
        foreach ($reader in $readers) {$reader.Dispose()}
        Write-Progress -Id 1 -Activity $Label -Completed
        Set-ProcessEnvironmentVariable 'CARGO_TERM_PROGRESS_WHEN' $oldWhen
        Set-ProcessEnvironmentVariable 'CARGO_TERM_PROGRESS_WIDTH' $oldWidth
        Set-ProcessEnvironmentVariable 'CARGO_TERM_COLOR' $oldColor
        if ($temporary -and $p -and $p.HasExited -and $p.ExitCode -eq 0) {Remove-Item $session -Recurse -Force}
    }
}

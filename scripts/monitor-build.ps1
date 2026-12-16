param([int]$RootPid,[string]$Session)
$previous=@{}
# Sample only descendants of the build manager. CPU seconds are cumulative.
while (Get-Process -Id $RootPid -ErrorAction SilentlyContinue) {
    try {
        $all=@(Get-CimInstance Win32_Process | Select-Object ProcessId,ParentProcessId,Name)
        $ids=@($RootPid)
        do {$next=@($all | Where-Object {$_.ParentProcessId -in $ids -and $_.ProcessId -notin $ids} | Select-Object -ExpandProperty ProcessId);$ids+=$next} while ($next.Count)
        $current=@{}
        foreach ($entry in $all | Where-Object {$_.ProcessId -in $ids}) {
            $key=[string]$entry.ProcessId; $current[$key]=$entry.Name
            if (-not $previous.ContainsKey($key)) { [ordered]@{Time=(Get-Date -Format o);PID=$entry.ProcessId;Name=$entry.Name;Event='ObservedStart'} | ConvertTo-Json -Compress | Add-Content (Join-Path $Session 'observed-processes.jsonl') }
        }
        foreach ($key in $previous.Keys) { if (-not $current.ContainsKey($key)) { [ordered]@{Time=(Get-Date -Format o);PID=$key;Name=$previous[$key];Event='NoLongerObserved'} | ConvertTo-Json -Compress | Add-Content (Join-Path $Session 'observed-processes.jsonl') } }
        $previous=$current
        (Get-Date -Format o) | Set-Content (Join-Path $Session 'monitor-heartbeat.txt')
        foreach ($p in Get-Process -Id $ids -ErrorAction SilentlyContinue) {
            [pscustomobject]@{Time=(Get-Date -Format o);PID=$p.Id;Process=$p.ProcessName;CPUSeconds=$p.CPU;WorkingSetMiB=[math]::Round($p.WorkingSet64/1MB,1)} | Export-Csv -LiteralPath (Join-Path $Session 'compiler-activity.csv') -Append -NoTypeInformation
        }
        $os=Get-CimInstance Win32_OperatingSystem
        [pscustomobject]@{Time=(Get-Date -Format o);FreeRAMMiB=[math]::Round($os.FreePhysicalMemory/1KB,1)} | Export-Csv -LiteralPath (Join-Path $Session 'memory.csv') -Append -NoTypeInformation
    } catch { $_.ToString() | Add-Content (Join-Path $Session 'monitor-errors.log') }
    Start-Sleep -Seconds 10
}

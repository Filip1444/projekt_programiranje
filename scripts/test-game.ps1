param(
    [string[]]$Suites = @('generation','generation_normal','routes','endless_modes','combat_balance','characters','roster_ui','hud','gunplay','progression','combat','smoke','theme','ui_motion','menu_navigation','run_director','encounters','replay_progression','route_ghost','signal_trails','expansion_movement','parkour','grapple','radio','save_store','window','boot','story_progress','story_memory','rank','defeat','story_playthrough,cutscenes','lowline','span','signal_ward','foundry','archive','skybridge','blackout','set_pieces','life','objectives'),
    # Half the processors by default, so the computer stays usable. Longest suites start first.
    [int]$Jobs = [Math]::Max(1, [Math]::Min(4, [Math]::Floor([Environment]::ProcessorCount / 2)))
)
$ErrorActionPreference = 'Stop'
$workspace = Split-Path -Parent $PSScriptRoot
$project = $workspace
$wrapper = Join-Path $workspace 'scripts/run-godot.py'
$logs = Join-Path $workspace 'artifacts'
New-Item -ItemType Directory -Path $logs -Force | Out-Null
# powershell -File passes "a,b" as one string.
$queue = New-Object System.Collections.Queue
$folders = 'global', 'c1', 'c2', 'c3'
$scripts = @{}
foreach ($suite in ($Suites -split ',')) {
    if ($suite -notmatch '^[a-z_]+$') { throw "Invalid suite name: $suite" }
    # A suite lives with what it tests: in global/tests or in a chapter's tests.
    $found = @($folders | Where-Object { Test-Path -LiteralPath (Join-Path $project "$_/tests/$suite.gd") })
    if ($found.Count -ne 1) { throw "Expected one suite named $suite, found $($found.Count)" }
    $scripts[$suite] = "$($found[0])/tests/$suite.gd"
    $queue.Enqueue($suite)
}
if ($Jobs -lt 1) { throw 'Jobs must be at least 1' }
$total = $queue.Count
$running = @()
$failed = @()
$checked = 0
try {
    while ($queue.Count -gt 0 -or $running.Count -gt 0) {
        while ($queue.Count -gt 0 -and $running.Count -lt $Jobs) {
            $suite = $queue.Dequeue()
            $log = Join-Path $logs "$suite-test.log"
            $process = Start-Process -FilePath 'py' -PassThru -NoNewWindow -RedirectStandardOutput $log -RedirectStandardError "$log.err" `
                -ArgumentList @("`"$wrapper`"", '--headless', '--path', "`"$project`"", '--script', $scripts[$suite])
            # Reading the handle now keeps ExitCode available after the process ends.
            $null = $process.Handle
            $running += [pscustomobject]@{ Suite = $suite; Process = $process; Log = $log }
        }
        Start-Sleep -Milliseconds 100
        # Ask each process only once: one that ends between two questions would drop out unread.
        $finished = @($running | Where-Object { $_.Process.HasExited })
        $running = @($running | Where-Object { $finished -notcontains $_ })
        foreach ($item in $finished) {
            $checked++
            $item.Process.WaitForExit()
            $output = (@(Get-Content -LiteralPath $item.Log -Encoding UTF8) + @(Get-Content -LiteralPath "$($item.Log).err" -Encoding UTF8)) -join "`r`n"
            Remove-Item -LiteralPath "$($item.Log).err"
            Set-Content -LiteralPath $item.Log -Value $output -Encoding UTF8
            Write-Output $output
            if ($item.Process.ExitCode -ne 0 -or $output -match 'SCRIPT ERROR:|ERROR:|FAIL:') {
                $failed += "$($item.Suite) (exit $($item.Process.ExitCode))"
            }
        }
    }
} finally {
    # Ctrl+C or an internal error must not leave engines running.
    foreach ($item in $running) { if (-not $item.Process.HasExited) { & taskkill /T /F /PID $item.Process.Id | Out-Null } }
}
if ($checked -ne $total) { throw "Only $checked of $total suites were read" }
if ($failed.Count -gt 0) { throw "Godot suites failed: $($failed -join ', ')" }
Write-Output "All $total requested Godot suites passed without runtime errors."

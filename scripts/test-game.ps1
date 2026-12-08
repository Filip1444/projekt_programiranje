param([string[]]$Suites = @('combat_balance','characters','roster_ui','operation_rework','gunplay','progression','combat','smoke','generation','endless_modes','routes','theme','ui_motion','menu_navigation','run_director','encounters','replay_progression','route_ghost','signal_trails','practice','operation','warden','operation_progression','operation_integration','operation_playthrough','expansion_movement','parkour','challenge_modes','freightline'))
$ErrorActionPreference = 'Stop'
$workspace = Split-Path -Parent $PSScriptRoot
$engine = Join-Path $workspace 'tools/godot/Godot_v4.7.2-stable_win64_console.exe'
$project = Join-Path $workspace 'rooftop-pursuit'
$logs = Join-Path $workspace 'artifacts'
New-Item -ItemType Directory -Path $logs -Force | Out-Null
foreach ($suite in $Suites) {
    if ($suite -notmatch '^[a-z_]+$') { throw 'Invalid suite name' }
    $log = Join-Path $logs ($suite + '-test.log')
    & py (Join-Path $workspace 'scripts/run-godot.py') --headless --path $project --script ('tests/' + $suite + '.gd') *> $log
    $result = $LASTEXITCODE
    $output = Get-Content -LiteralPath $log -Raw
    Write-Output $output
    if ($result -ne 0 -or $output -match 'SCRIPT ERROR:|ERROR:|FAIL:') {
        throw "Godot suite failed: $suite (exit $result)"
    }
}
Write-Output 'All requested Godot suites passed without runtime errors.'

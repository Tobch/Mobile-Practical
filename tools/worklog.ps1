# =============================================================================
# MediBook work journal (Windows)
# Saves a snapshot of lib\, test\ and pubspec.yaml every 5 minutes while you
# work. It records ONLY these project files and the time of each snapshot.
# Nothing outside this project folder is read or recorded.
#
#   Start:  double-click tools\start_worklog.bat
#   Stop:   press Ctrl+C in its window (or close the window)
# =============================================================================
$ErrorActionPreference = 'Continue'
$Interval = 300   # seconds between snapshots

Set-Location (Split-Path -Parent $PSScriptRoot)   # project root (script lives in tools\)
if (-not (Test-Path 'pubspec.yaml')) {
    Write-Host 'Run this from inside your Flutter project (pubspec.yaml not found).'
    Read-Host 'Press Enter to close'; exit 1
}
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host 'git is required. Install Git for Windows first.'
    Read-Host 'Press Enter to close'; exit 1
}

function J { git --git-dir=.worklog --work-tree=. @args }

if (-not (Test-Path '.worklog')) {
    git init -q --bare .worklog
    J config user.name  'worklog'
    J config user.email 'worklog@local'
    J config core.autocrlf false
    Write-Host 'Work journal created in .worklog\'
}
# keep the journal out of the student's own repository
$gi = if (Test-Path '.gitignore') { Get-Content '.gitignore' } else { @() }
if ($gi -notcontains '.worklog/') { Add-Content '.gitignore' '.worklog/' }

function Write-Session($what) {
    $t = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    Add-Content '.worklog\sessions.log' "$what $t host=$env:COMPUTERNAME"
}

function Save-Snapshot {
    J add -A -- lib test pubspec.yaml 2>$null
    J diff --cached --quiet 2>$null
    if ($LASTEXITCODE -ne 0) {
        $t = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
        J commit -q -m "snapshot $t"
        Write-Host ("[{0}] snapshot saved" -f (Get-Date -Format 'HH:mm'))
    }
}

Write-Session 'START'
Write-Host 'Work journal running. Keep this window open while you work. Ctrl+C to stop.'
try {
    while ($true) {
        Save-Snapshot
        Start-Sleep -Seconds $Interval
    }
}
finally {
    Save-Snapshot
    Write-Session 'STOP'
    Write-Host 'Work journal stopped.'
}

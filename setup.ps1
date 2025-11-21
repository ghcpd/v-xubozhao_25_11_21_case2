$ErrorActionPreference = 'Stop'
# PowerShell setup: create venv if missing, activate, upgrade packages and freeze
$start = Get-Date -Format o
Write-Host "Setup started at: $start"
python -m venv .venv
. .\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip setuptools wheel
Get-Content requirements_old.txt | ForEach-Object {
    $line=$_; $pkg=($line -replace '#.*','' -replace '==.*','' -replace '>=.*','' -replace '<=.*','').Trim();
    if($pkg) { Write-Host "Upgrading $pkg"; python -m pip install --upgrade $pkg }
}
python -m pip install --upgrade pytest coverage packaging
python -m pip freeze | Select-String -Pattern '^(flask|requests|pandas|numpy|pytest|coverage|packaging)==' > requirements.txt
python generate_diff.py requirements_old.txt requirements.txt upgrade_report.md
$end = Get-Date -Format o
Write-Host "Setup completed at: $end"
Write-Host "Start: $start"
Write-Host "End:   $end"

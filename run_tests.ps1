$ErrorActionPreference = 'Stop'
$start = Get-Date -Format o
Write-Host "Tests started at: $start"
. .\.venv\Scripts\Activate.ps1
python -m pip install --upgrade -r requirements.txt
coverage run -m pytest -v
coverage report -m
$end = Get-Date -Format o
Write-Host "Tests completed at: $end"
Write-Host "Start: $start"
Write-Host "End:   $end"

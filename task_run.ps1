param()

$start = Get-Date
Write-Host "Task start time: $start"

Write-Host "Creating virtualenv and installing requirements (if necessary)..."
python -m venv .venv
& .\.venv\Scripts\Activate.ps1
pip install --upgrade pip
pip install -r requirements.txt

Write-Host "Running tests..."
pytest -v

$end = Get-Date
Write-Host "Task end time: $end"
$elapsed = $end - $start
Write-Host "Elapsed time: $($elapsed.ToString())"
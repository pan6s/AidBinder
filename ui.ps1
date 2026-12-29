Write-Host "Starting resident flutter-tester engine with Auto Hot-Reload on Ctrl+S..." -ForegroundColor Cyan

# Start flutter run as a background process with redirected Standard Input
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = "cmd.exe"
$psi.Arguments = "/c flutter run -d flutter-tester --no-pub -t lib/live_ui.dart"
$psi.UseShellExecute = $false
$psi.RedirectStandardInput = $true
$psi.WorkingDirectory = (Get-Location).Path

$proc = [System.Diagnostics.Process]::Start($psi)

$lastSave = Get-Date

try {
    while (-not $proc.HasExited) {
        Start-Sleep -Milliseconds 300

        # Check if any .dart file in lib/ was saved
        $changed = Get-ChildItem -Path "lib" -Filter "*.dart" -Recurse | Where-Object { $_.LastWriteTime -gt $lastSave }

        if ($changed) {
            $lastSave = Get-Date
            Write-Host "`n[$(Get-Date -Format 'HH:mm:ss')] Ctrl+S detected -> Sending Hot Reload ('r')..." -ForegroundColor Yellow
            # Automatically sends 'r' to flutter run without needing your focus!
            $proc.StandardInput.WriteLine("r")
            $proc.StandardInput.Flush()
        }
    }
}
finally {
    if (-not $proc.HasExited) {
        $proc.StandardInput.WriteLine("q")
        $proc.StandardInput.Flush()
    }
}

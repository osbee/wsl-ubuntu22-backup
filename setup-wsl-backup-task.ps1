# Setup WSL Auto-Backup Scheduled Task (Safe Mode)

$TaskName = "WSL-Auto-Backup"
$ScriptPath = "$PSScriptRoot\wsl-backup-safe.ps1"

Write-Host "Setting up WSL automatic backup..." -ForegroundColor Cyan
Write-Host ""
Write-Host "NOTE: Backup will shutdown WSL. Make sure to save your work!" -ForegroundColor Yellow
Write-Host ""

# Create action - use -Force to skip confirmation prompt
$Action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-ExecutionPolicy Bypass -WindowStyle Hidden -File `"$ScriptPath`" -Force"

# Create trigger - daily at 8 AM
$Trigger = New-ScheduledTaskTrigger -Daily -At "8:00AM"

# Create settings
$Settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

# Create principal (run as current user)
$Principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType S4U -RunLevel Limited

# Register task
$Existing = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
if ($Existing) {
    Write-Host "Updating existing task..." -ForegroundColor Yellow
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
}

Register-ScheduledTask -TaskName $TaskName -Action $Action -Trigger $Trigger -Settings $Settings -Principal $Principal -Description "Automatic WSL Ubuntu backup (Safe Mode - warns before shutdown)"

Write-Host ""
Write-Host "Scheduled task created!" -ForegroundColor Green
Write-Host ""
Write-Host "Task: $TaskName"
Write-Host "Schedule: Daily at 8:00 AM"
Write-Host "WARNING: Will shutdown WSL - save your work first!"
Write-Host "Keeps: Last 5 backups"
Write-Host ""
Write-Host "To run manually with warning:"
Write-Host "  powershell -ExecutionPolicy Bypass -File C:\wsl-backup\wsl-backup-safe.ps1"
Write-Host ""
Write-Host "To modify schedule, run:"
Write-Host "  Get-ScheduledTask -TaskName '$TaskName' | Disable-ScheduledTask  (to disable)"
Write-Host "  Get-ScheduledTask -TaskName '$TaskName' | Enable-ScheduledTask   (to enable)"
Write-Host "  Unregister-ScheduledTask -TaskName '$TaskName'                   (to remove)"

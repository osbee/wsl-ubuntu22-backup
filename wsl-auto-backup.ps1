# WSL Automated Backup Script
# Run manually or schedule with Task Scheduler

param(
    [string]$BackupDir = "$env:USERPROFILE\My Drive",
    [int]$KeepBackups = 5
)

$DistroName = "Ubuntu-22.04"
$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm"
$BackupFile = Join-Path $BackupDir "wsl-backup_$Timestamp.tar"

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "  WSL Automated Backup" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Check if distro exists
Write-Host "[1/4] Checking WSL distribution..." -ForegroundColor Yellow
$distros = wsl --list --quiet
if ($distros -notcontains $DistroName) {
    Write-Host "ERROR: $DistroName not found!" -ForegroundColor Red
    exit 1
}
Write-Host "  Found: $DistroName" -ForegroundColor Green

# Shutdown WSL
Write-Host "[2/4] Shutting down WSL..." -ForegroundColor Yellow
wsl --shutdown
Start-Sleep -Seconds 3
Write-Host "  WSL stopped" -ForegroundColor Green

# Export
Write-Host "[3/4] Exporting WSL to $BackupFile..." -ForegroundColor Yellow
Write-Host "  (This may take a few minutes...)" -ForegroundColor Gray

try {
    wsl --export $DistroName $BackupFile
    $sizeMB = [math]::Round((Get-Item $BackupFile).Length / 1MB, 2)
    Write-Host "  Backup created: $sizeMB MB" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Export failed - $_" -ForegroundColor Red
    exit 1
}

# Cleanup old backups
Write-Host "[4/4] Cleaning up old backups (keeping $KeepBackups)..." -ForegroundColor Yellow
$backups = Get-ChildItem "$BackupDir\wsl-backup_*.tar" | Sort-Object LastWriteTime -Descending
if ($backups.Count -gt $KeepBackups) {
    $toDelete = $backups | Select-Object -Skip $KeepBackups
    foreach ($old in $toDelete) {
        Remove-Item $old.FullName -Force
        Write-Host "  Removed: $($old.Name)" -ForegroundColor Gray
    }
}
Write-Host "  Done" -ForegroundColor Green

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "  Backup Complete!" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Latest backup: $BackupFile"
Write-Host ""
Write-Host "To restore:"
Write-Host "  wsl --shutdown"
Write-Host "  wsl --import Ubuntu-22.04 C:\WSL `"$BackupFile`""

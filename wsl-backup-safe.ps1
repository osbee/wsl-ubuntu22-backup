# WSL Ubuntu Backup Script (Safe Mode)
# This script warns before shutting down WSL

param(
    [string]$BackupDir = "$env:USERPROFILE\My Drive",
    [int]$KeepBackups = 5,
    [switch]$Force
)

$DistroName = "Ubuntu"
$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm"
$BackupFile = Join-Path $BackupDir "wsl-backup_$Timestamp.tar"

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "  WSL Ubuntu Backup (Safe Mode)" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Check if distro exists
Write-Host "[1/5] Checking WSL distribution..." -ForegroundColor Yellow
$distros = wsl --list --quiet
if ($distros -notcontains $DistroName) {
    Write-Host "ERROR: $DistroName not found!" -ForegroundColor Red
    exit 1
}
Write-Host "  Found: $DistroName" -ForegroundColor Green

# Warning
Write-Host ""
Write-Host "WARNING: This will shutdown WSL and stop all running processes!" -ForegroundColor Red
Write-Host "         Any unsaved work will be lost." -ForegroundColor Red
Write-Host ""

if (-not $Force) {
    $response = Read-Host "Continue? (y/N)"
    if ($response -ne "y" -and $response -ne "Y") {
        Write-Host "Backup cancelled." -ForegroundColor Yellow
        exit 0
    }
}

# Shutdown WSL
Write-Host "[2/5] Shutting down WSL..." -ForegroundColor Yellow
Write-Host "  Stopping all running processes..." -ForegroundColor Gray
wsl --shutdown
Start-Sleep -Seconds 3
Write-Host "  WSL stopped" -ForegroundColor Green

# Export
Write-Host "[3/5] Exporting WSL to $BackupFile..." -ForegroundColor Yellow
Write-Host "  (This may take several minutes...)" -ForegroundColor Gray

try {
    wsl --export $DistroName $BackupFile
    $sizeMB = [math]::Round((Get-Item $BackupFile).Length / 1MB, 2)
    Write-Host "  Backup created: $sizeMB MB" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Export failed - $_" -ForegroundColor Red
    exit 1
}

# Verify backup
Write-Host "[4/5] Verifying backup integrity..." -ForegroundColor Yellow
try {
    $verify = tar -tvf $BackupFile 2>&1
    if ($verify -match "total") {
        Write-Host "  Backup verified successfully!" -ForegroundColor Green
    } else {
        Write-Host "  WARNING: Backup verification failed!" -ForegroundColor Red
        Write-Host "  File may be corrupted. Consider running backup again." -ForegroundColor Red
    }
} catch {
    Write-Host "  WARNING: Could not verify backup" -ForegroundColor Yellow
}

# Cleanup old backups
Write-Host "[5/5] Cleaning up old backups (keeping $KeepBackups)..." -ForegroundColor Yellow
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
Write-Host "You can restart WSL by running: wsl"

# WSL Ubuntu Backup

Automated backup system for WSL Ubuntu.

## Backup Files

**Latest backup location:** `C:\Users\Administrator\My Drive\wsl-backup_2026-04-11_00-59.tar`

## Quick Restore

```powershell
wsl --shutdown
wsl --import Ubuntu C:\WSL "C:\Users\Administrator\My Drive\wsl-backup_2026-04-11_00-59.tar"
wsl --set-default Ubuntu
```

## Scripts

- `wsl-auto-backup.ps1` - Backup script (keeps last 5 backups)
- `setup-wsl-backup-task.ps1` - Scheduled task setup (runs daily at 8 AM)

## Auto-Backup Status

- **Schedule:** Daily at 8:00 AM
- **Location:** C:\Users\Administrator\My Drive\
- **Keeps:** Last 5 backups

## Notes

- Backup is ~926 MB compressed
- WSL version: 2
- Distribution: Ubuntu
- Stored locally and syncs to Google Drive

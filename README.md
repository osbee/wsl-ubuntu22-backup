# WSL Ubuntu 22.04 Backup

## Contents
- `ubuntu22-wsl-backup.tar` - Full WSL instance export (restore with `wsl --import`)
- `restore-wsl.sh` - Automated restoration script
- `packages.txt` - List of installed packages

## Quick Restore

### Option 1: Full Restore from Tar (Recommended)
```powershell
wsl --shutdown
wsl --import Ubuntu-22.04 C:\WSL\instances\Ubuntu-22.04 C:\path\to\ubuntu22-wsl-backup.tar
wsl -d Ubuntu-22.04
```

### Option 2: Fresh Install + Restore Packages
```bash
# Install Ubuntu fresh
winget install Canonical.Ubuntu.2204

# Apply packages
sudo dpkg --set-selections < packages.txt
sudo apt-get dselect-upgrade
```

## Backup Location
The full `.tar` backup is stored in:
`C:\Users\Administrator\Downloads\ubuntu22-wsl-backup.tar`

## Last Backup
Backup created: 2026-04-10

## Notes
- Backup size: ~160MB compressed
- WSL version: 2
- Distribution: Ubuntu 22.04.2 LTS

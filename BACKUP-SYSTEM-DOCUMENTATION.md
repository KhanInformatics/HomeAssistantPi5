# Home Assistant Automated Backup System - Technical Documentation

## Architecture Overview

This is a two-tier automated backup system:

1. **Tier 1 (Raspberry Pi)**: Creates weekly backups locally
2. **Tier 2 (Windows PC)**: Syncs backups to OneDrive for off-site storage

```
┌─────────────────────────────────────────────────────────────────┐
│                      BACKUP FLOW                                │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  1. Pi Cron (Sunday 2 AM)                                      │
│     └─> /home/mik786/scripts/ha_backup_with_sync.sh           │
│         ├─> Creates tar.gz backup                              │
│         ├─> Saves to /home/mik786/backups/homeassistant/      │
│         ├─> Deletes backups older than 7 days                  │
│         └─> Creates /tmp/ha_backup_ready flag                  │
│                                                                 │
│  2. Windows Task Scheduler (Sunday 3 AM)                       │
│     └─> sync-ha-backup.ps1                                     │
│         ├─> Checks for /tmp/ha_backup_ready flag              │
│         ├─> Downloads new backup via SCP                       │
│         ├─> Saves to O:\OneDrive\Backups\HomeAssistant\       │
│         ├─> Clears flag on Pi                                  │
│         └─> Keeps last 12 backups, deletes older              │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Component Details

### 1. Raspberry Pi Backup Script

**Location**: `/home/mik786/scripts/ha_backup_with_sync.sh`

**Purpose**: Creates compressed backup of Home Assistant configuration

**What it backs up**:
- `/home/mik786/homeassistant/` (entire config folder)
- Includes: automations, scripts, integrations, entity registry, device registry
- Includes: Matter server configuration

**What it excludes** (to save space):
- `home-assistant_v2.db` (main database - very large)
- `home-assistant.log*` (log files)
- `*.db-shm` and `*.db-wal` (database temp files)

**Script content**:
```bash
#!/bin/bash
# Home Assistant Backup Script with Windows sync support

BACKUP_DIR=~/backups/homeassistant
HA_DIR=/home/mik786/homeassistant
LOG_FILE=~/logs/backup.log
DATE=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="ha-backup-${DATE}.tar.gz"
SYNC_FLAG="/tmp/ha_backup_ready"

echo "=== HA Backup Started: $(date) ===" >> $LOG_FILE

# Create backup
echo "Creating backup: $BACKUP_FILE" >> $LOG_FILE
sudo tar -czf "${BACKUP_DIR}/${BACKUP_FILE}" \
  --exclude="${HA_DIR}/home-assistant_v2.db" \
  --exclude="${HA_DIR}/home-assistant.log*" \
  --exclude="${HA_DIR}/*.db-shm" \
  --exclude="${HA_DIR}/*.db-wal" \
  "${HA_DIR}/" 2>> $LOG_FILE

if [ $? -eq 0 ]; then
  SIZE=$(du -h "${BACKUP_DIR}/${BACKUP_FILE}" | cut -f1)
  echo "✓ Backup created successfully: ${SIZE}" >> $LOG_FILE
  
  # Create sync flag file with latest backup name
  echo "${BACKUP_FILE}" > "${SYNC_FLAG}"
  chmod 644 "${SYNC_FLAG}"
  
  # Delete local backups older than 7 days
  find ${BACKUP_DIR} -name "ha-backup-*.tar.gz" -mtime +7 -delete
  echo "✓ Cleaned up old backups (>7 days)" >> $LOG_FILE
  
  echo "=== Backup Completed: $(date) ===" >> $LOG_FILE
  echo "Ready for sync to OneDrive" >> $LOG_FILE
  exit 0
else
  echo "✗ Backup FAILED" >> $LOG_FILE
  exit 1
fi
```

**How to modify**:

| What to change | How to change it |
|----------------|------------------|
| Backup retention (7 days) | Edit line: `find ${BACKUP_DIR} -name "ha-backup-*.tar.gz" -mtime +7 -delete`<br>Change `+7` to desired number of days |
| Add more exclusions | Add more `--exclude="${HA_DIR}/pattern"` lines before `"${HA_DIR}/"` |
| Change backup location | Modify `BACKUP_DIR=~/backups/homeassistant` |
| Change log location | Modify `LOG_FILE=~/logs/backup.log` |

**To edit the script**:
```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243
nano ~/scripts/ha_backup_with_sync.sh
```

---

### 2. Pi Cron Job

**Schedule**: Every Sunday at 2:00 AM

**Current configuration**:
```
0 2 * * 0 /home/mik786/scripts/ha_backup_with_sync.sh
```

**Cron format**: `minute hour day month day-of-week command`

**How to modify schedule**:

```bash
# SSH into Pi
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243

# Edit cron
crontab -e

# Examples:
# Daily at 2 AM:         0 2 * * * /home/mik786/scripts/ha_backup_with_sync.sh
# Every 3 days at 2 AM:  0 2 */3 * * /home/mik786/scripts/ha_backup_with_sync.sh
# First of month:        0 2 1 * * /home/mik786/scripts/ha_backup_with_sync.sh
```

**Cron day-of-week values**:
- 0 = Sunday
- 1 = Monday
- 2 = Tuesday
- 3 = Wednesday
- 4 = Thursday
- 5 = Friday
- 6 = Saturday

**View current cron jobs**:
```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'crontab -l'
```

---

### 3. Windows Sync Script

**Location**: `O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1`

**Purpose**: Automatically downloads new backups from Pi to OneDrive

**How it works**:
1. Reads `/tmp/ha_backup_ready` flag from Pi (contains backup filename)
2. Checks if backup already exists locally
3. If new, downloads via SCP to `O:\OneDrive\Backups\HomeAssistant\`
4. Clears the flag on Pi after successful download
5. Deletes old backups (keeps last 12)
6. Logs all actions to `backup-sync.log`

**Key configuration variables**:

| Variable | Current Value | Purpose |
|----------|---------------|---------|
| `$PI_HOST` | `192.168.1.243` | Raspberry Pi IP address |
| `$PI_USER` | `mik786` | SSH username |
| `$SSH_KEY` | `C:\Users\mik78\.ssh\raspi_nopass` | SSH private key path |
| `$ONEDRIVE_BACKUP_DIR` | `O:\OneDrive\Backups\HomeAssistant` | OneDrive backup folder |
| `$LOG_FILE` | `O:\OneDrive\Development\Raspberry Pi\HomeAssist\backup-sync.log` | Sync log file |
| `$MAX_BACKUPS` | `12` | Number of backups to keep in OneDrive |

**How to modify**:

1. **Change backup retention**:
   - Edit line: `$MAX_BACKUPS = 12`
   - Example: `$MAX_BACKUPS = 24` (keep 6 months of weekly backups)

2. **Change OneDrive location**:
   - Edit line: `$ONEDRIVE_BACKUP_DIR = "O:\OneDrive\Backups\HomeAssistant"`

3. **Change Pi IP address** (if Pi gets new IP):
   - Edit line: `$PI_HOST = "192.168.1.243"`

**To edit the script**:
```powershell
notepad "O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1"
```

**Full script content**:
```powershell
# Home Assistant Backup Sync to OneDrive

$ErrorActionPreference = "Stop"

# Configuration
$PI_HOST = "192.168.1.243"
$PI_USER = "mik786"
$SSH_KEY = "C:\Users\mik78\.ssh\raspi_nopass"
$ONEDRIVE_BACKUP_DIR = "O:\OneDrive\Backups\HomeAssistant"
$LOG_FILE = "O:\OneDrive\Development\Raspberry Pi\HomeAssist\backup-sync.log"
$MAX_BACKUPS = 12  # Keep last 12 backups (3 months of weekly backups)

# Ensure OneDrive backup directory exists
if (!(Test-Path $ONEDRIVE_BACKUP_DIR)) {
    New-Item -ItemType Directory -Path $ONEDRIVE_BACKUP_DIR -Force | Out-Null
}

# Log function
function Write-Log {
    param($Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] $Message"
    Write-Host $logMessage
    Add-Content -Path $LOG_FILE -Value $logMessage
}

Write-Log "=== Backup Sync Started ==="

try {
    # Check if new backup is available
    $syncFlag = ssh -i $SSH_KEY ${PI_USER}@${PI_HOST} "cat /tmp/ha_backup_ready 2>/dev/null"
    
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($syncFlag)) {
        Write-Log "No new backup available"
        exit 0
    }
    
    $latestBackup = $syncFlag.Trim()
    Write-Log "New backup detected: $latestBackup"
    
    # Check if we already have this backup
    $localBackupPath = Join-Path $ONEDRIVE_BACKUP_DIR $latestBackup
    if (Test-Path $localBackupPath) {
        Write-Log "Backup already synced, skipping"
        exit 0
    }
    
    # Download backup from Pi
    Write-Log "Downloading backup from Pi..."
    scp -i $SSH_KEY ${PI_USER}@${PI_HOST}:/home/mik786/backups/homeassistant/$latestBackup $ONEDRIVE_BACKUP_DIR
    
    if ($LASTEXITCODE -eq 0) {
        $fileSize = (Get-Item $localBackupPath).Length / 1MB
        Write-Log "✓ Backup downloaded successfully: $([math]::Round($fileSize, 2)) MB"
        
        # Clear sync flag on Pi
        ssh -i $SSH_KEY ${PI_USER}@${PI_HOST} "rm -f /tmp/ha_backup_ready"
        Write-Log "✓ Cleared sync flag on Pi"
        
        # Clean up old backups (keep last $MAX_BACKUPS)
        $oldBackups = Get-ChildItem $ONEDRIVE_BACKUP_DIR -Filter "ha-backup-*.tar.gz" |
                      Sort-Object LastWriteTime -Descending |
                      Select-Object -Skip $MAX_BACKUPS
        
        if ($oldBackups) {
            foreach ($backup in $oldBackups) {
                Remove-Item $backup.FullName -Force
                Write-Log "✓ Deleted old backup: $($backup.Name)"
            }
        }
        
        Write-Log "=== Sync Completed Successfully ==="
    } else {
        Write-Log "✗ Failed to download backup"
        exit 1
    }
    
} catch {
    Write-Log "✗ Error: $_"
    exit 1
}
```

---

### 4. Windows Scheduled Task

**Task Name**: `HA Backup Sync to OneDrive`

**Schedule**: Weekly on Sundays at 3:00 AM

**Configuration**:
- **Action**: Run PowerShell script
- **Command**: `PowerShell.exe`
- **Arguments**: `-ExecutionPolicy Bypass -File "O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1"`
- **User**: Your Windows username
- **Run Level**: Highest privileges
- **Trigger**: Weekly on Sundays at 3:00 AM

**How to modify schedule**:

1. Open Task Scheduler:
   ```powershell
   taskschd.msc
   ```

2. Navigate to: Task Scheduler Library → Find "HA Backup Sync to OneDrive"

3. Right-click → Properties → Triggers tab → Edit

4. Change time or frequency as needed

**Alternative: Modify via PowerShell**:

```powershell
# View current task
Get-ScheduledTask -TaskName "HA Backup Sync to OneDrive" | Get-ScheduledTaskInfo

# Delete existing task
Unregister-ScheduledTask -TaskName "HA Backup Sync to OneDrive" -Confirm:$false

# Create new task with weekly Sunday schedule (current configuration)
$action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-ExecutionPolicy Bypass -File `"O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1`""
$trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Sunday -At "3:00AM"
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERNAME" -LogonType Interactive -RunLevel Highest
Register-ScheduledTask -TaskName "HA Backup Sync to OneDrive" -Action $action -Trigger $trigger -Principal $principal -Description "Automatically sync Home Assistant backups from Raspberry Pi to OneDrive (Sundays only)"
```

---

## File Locations Reference

### Raspberry Pi

| Path | Purpose | Can be deleted? |
|------|---------|----------------|
| `/home/mik786/scripts/ha_backup_with_sync.sh` | Main backup script | ❌ No - system breaks |
| `/home/mik786/backups/homeassistant/` | Local backup storage | ⚠️ Yes, but will lose backups |
| `/home/mik786/logs/backup.log` | Backup execution log | ✅ Yes, regenerates automatically |
| `/tmp/ha_backup_ready` | Sync flag file | ✅ Yes, regenerates on next backup |
| `/home/mik786/homeassistant/` | Home Assistant config (BACKED UP) | ❌ No - this is your HA! |

### Windows PC

| Path | Purpose | Can be deleted? |
|------|---------|----------------|
| `O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1` | Sync script | ❌ No - system breaks |
| `O:\OneDrive\Backups\HomeAssistant\` | OneDrive backup storage | ⚠️ Yes, but will lose backups |
| `O:\OneDrive\Development\Raspberry Pi\HomeAssist\backup-sync.log` | Sync log | ✅ Yes, regenerates automatically |
| `C:\Users\mik78\.ssh\raspi_nopass` | SSH private key | ❌ No - can't connect to Pi |

---

## Manual Operations

### Run backup manually (on Pi)

```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243
/home/mik786/scripts/ha_backup_with_sync.sh
```

### Run sync manually (on Windows)

```powershell
& "O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1"
```

### Force sync by running scheduled task now

```powershell
Start-ScheduledTask -TaskName "HA Backup Sync to OneDrive"
```

### View Pi backup log

```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'tail -50 ~/logs/backup.log'
```

### View Windows sync log

```powershell
Get-Content "O:\OneDrive\Development\Raspberry Pi\HomeAssist\backup-sync.log" -Tail 50
```

### List backups on Pi

```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'ls -lh ~/backups/homeassistant/'
```

### List backups in OneDrive

```powershell
Get-ChildItem "O:\OneDrive\Backups\HomeAssistant\" | Format-Table Name, Length, LastWriteTime
```

### Check if sync flag exists

```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'cat /tmp/ha_backup_ready'
```

---

## Troubleshooting

### Pi backup not running

**Check cron is running**:
```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'sudo systemctl status cron'
```

**Check cron job exists**:
```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'crontab -l'
```

**Check backup log for errors**:
```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'tail -100 ~/logs/backup.log'
```

**Manually run backup to see errors**:
```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 '/home/mik786/scripts/ha_backup_with_sync.sh'
```

### Windows sync not running

**Check scheduled task exists**:
```powershell
Get-ScheduledTask -TaskName "HA Backup Sync to OneDrive"
```

**Check last run result**:
```powershell
Get-ScheduledTaskInfo -TaskName "HA Backup Sync to OneDrive"
```

**Check sync log for errors**:
```powershell
Get-Content "O:\OneDrive\Development\Raspberry Pi\HomeAssist\backup-sync.log" -Tail 20
```

**Manually run sync to see errors**:
```powershell
& "O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1"
```

### Pi out of disk space

**Check disk usage**:
```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'df -h'
```

**Manually clean old backups**:
```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'find ~/backups/homeassistant -name "ha-backup-*.tar.gz" -mtime +3 -delete'
```

### OneDrive full

**Check OneDrive space**:
- Open OneDrive settings → Account tab

**Reduce retention in sync script**:
- Edit `sync-ha-backup.ps1`
- Change `$MAX_BACKUPS = 12` to smaller number (e.g., `6`)
- Run sync manually to clean up: `& "O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1"`

### Sync flag stuck

If sync flag exists but backup won't sync:

```bash
# Clear flag manually
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'rm -f /tmp/ha_backup_ready'

# Force new backup
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 '/home/mik786/scripts/ha_backup_with_sync.sh'

# Run sync
& "O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1"
```

---

## Modifying Backup Contents

### Add more exclusions

Edit `/home/mik786/scripts/ha_backup_with_sync.sh`:

```bash
sudo tar -czf "${BACKUP_DIR}/${BACKUP_FILE}" \
  --exclude="${HA_DIR}/home-assistant_v2.db" \
  --exclude="${HA_DIR}/home-assistant.log*" \
  --exclude="${HA_DIR}/*.db-shm" \
  --exclude="${HA_DIR}/*.db-wal" \
  --exclude="${HA_DIR}/blueprints/*" \       # Add this to exclude blueprints
  --exclude="${HA_DIR}/tts/*" \              # Add this to exclude TTS cache
  "${HA_DIR}/" 2>> $LOG_FILE
```

### Include database in backup

**⚠️ Warning**: This will make backups MUCH larger (100MB+ instead of 20MB)

Edit `/home/mik786/scripts/ha_backup_with_sync.sh`:

Remove or comment out this line:
```bash
  --exclude="${HA_DIR}/home-assistant_v2.db" \
```

### Backup additional directories

Edit `/home/mik786/scripts/ha_backup_with_sync.sh`:

```bash
# Add second tar command for additional directory
sudo tar -czf "${BACKUP_DIR}/matter-backup-${DATE}.tar.gz" \
  /home/mik786/homeassistant/matter/ 2>> $LOG_FILE

# Or combine into one backup
sudo tar -czf "${BACKUP_DIR}/${BACKUP_FILE}" \
  --exclude="${HA_DIR}/home-assistant_v2.db" \
  "${HA_DIR}/" \
  /home/mik786/some/other/directory/ 2>> $LOG_FILE
```

---

## Changing Schedules

### Different backup schedule examples

**Daily backups**:
```bash
# Edit cron
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243
crontab -e

# Change to:
0 2 * * * /home/mik786/scripts/ha_backup_with_sync.sh
```

**Twice per week (Wednesday and Sunday)**:
```bash
0 2 * * 0,3 /home/mik786/scripts/ha_backup_with_sync.sh
```

**Monthly (first day of month)**:
```bash
0 2 1 * * /home/mik786/scripts/ha_backup_with_sync.sh
```

### Sync more frequently

**Current configuration**: Weekly on Sundays (matches backup schedule)

If you want sync to check more frequently:

**Option 1**: Add to backup script to trigger immediately:
```bash
# At end of ha_backup_with_sync.sh, add:
# Trigger Windows sync via SSH (Windows needs SSH server installed)
# ssh user@windows-pc "powershell.exe -File 'O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1'"
```

**Option 2**: Check hourly (will find flag and exit if no backup):
```powershell
# Make Windows check every hour
$trigger = New-ScheduledTaskTrigger -Daily -At "12:00AM" -RepetitionInterval (New-TimeSpan -Hours 1) -RepetitionDuration (New-TimeSpan -Days 1)
```

---

## Security Notes

### SSH Key

The SSH key `C:\Users\mik78\.ssh\raspi_nopass` allows passwordless access to Pi.

**Protect this file**:
- Never share it
- Never commit to git
- Back it up securely

**If compromised, generate new key**:
```powershell
# On Windows
ssh-keygen -t ed25519 -f C:\Users\mik78\.ssh\raspi_new

# Copy to Pi
ssh-copy-id -i C:\Users\mik78\.ssh\raspi_new.pub mik786@192.168.1.243

# Update scripts to use new key
# Then delete old key
Remove-Item C:\Users\mik78\.ssh\raspi_nopass*
```

### Backup Encryption

Backups are currently **not encrypted**. Anyone with access to OneDrive can read them.

**To add encryption** (optional):

1. Modify backup script to encrypt:
```bash
sudo tar -czf - "${HA_DIR}/" | openssl enc -aes-256-cbc -salt -pbkdf2 -out "${BACKUP_DIR}/${BACKUP_FILE}"
```

2. To decrypt for restore:
```bash
openssl enc -aes-256-cbc -d -pbkdf2 -in ha-backup.tar.gz | tar -xz
```

---

## Complete System Reinstall

If you need to set up this system on a new PC or Pi:

### New Raspberry Pi

1. **Set up SSH key** (see Security Notes section)
2. **Create directories**:
   ```bash
   mkdir -p ~/scripts ~/logs ~/backups/homeassistant
   ```
3. **Copy backup script** (use content from "Component Details" section 1)
4. **Make executable**:
   ```bash
   chmod +x ~/scripts/ha_backup_with_sync.sh
   ```
5. **Add cron job**:
   ```bash
   crontab -e
   # Add: 0 2 * * 0 /home/mik786/scripts/ha_backup_with_sync.sh
   ```

### New Windows PC

1. **Install OpenSSH** (usually built into Windows 10/11)
2. **Copy SSH key** to `C:\Users\[username]\.ssh\`
3. **Create directories**:
   ```powershell
   New-Item -ItemType Directory -Path "O:\OneDrive\Backups\HomeAssistant" -Force
   ```
4. **Copy sync script** (use content from "Component Details" section 3)
5. **Update username** in script if different
6. **Create scheduled task** (use PowerShell command from section 4)

---

## Quick Reference Commands

```powershell
# Check backup status
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'tail ~/logs/backup.log'

# List Pi backups
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'ls -lh ~/backups/homeassistant/'

# List OneDrive backups
Get-ChildItem "O:\OneDrive\Backups\HomeAssistant\"

# Force backup now
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 '~/scripts/ha_backup_with_sync.sh'

# Force sync now
& "O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1"

# View sync log
Get-Content "O:\OneDrive\Development\Raspberry Pi\HomeAssist\backup-sync.log" -Tail 20

# Check scheduled task
Get-ScheduledTask -TaskName "HA Backup Sync to OneDrive" | Get-ScheduledTaskInfo

# Check cron job
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'crontab -l'
```

---

## System Health Check

Run this to verify entire backup system:

```powershell
Write-Host "=== Backup System Health Check ===" -ForegroundColor Cyan

# Check Pi connectivity
Write-Host "`nPi Connectivity:" -ForegroundColor Yellow
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'echo "✓ Connected"'

# Check Pi backup script exists
Write-Host "`nPi Backup Script:" -ForegroundColor Yellow
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'test -f ~/scripts/ha_backup_with_sync.sh && echo "✓ Exists" || echo "✗ Missing"'

# Check Pi cron job
Write-Host "`nPi Cron Job:" -ForegroundColor Yellow
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'crontab -l | grep backup && echo "✓ Configured" || echo "✗ Missing"'

# Check Pi disk space
Write-Host "`nPi Disk Space:" -ForegroundColor Yellow
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'df -h /home | tail -1'

# Check Pi backup count
Write-Host "`nPi Backup Count:" -ForegroundColor Yellow
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'ls ~/backups/homeassistant/*.tar.gz 2>/dev/null | wc -l'

# Check Windows sync script
Write-Host "`nWindows Sync Script:" -ForegroundColor Yellow
if (Test-Path "O:\OneDrive\Development\Raspberry Pi\HomeAssist\sync-ha-backup.ps1") { Write-Host "✓ Exists" } else { Write-Host "✗ Missing" }

# Check Windows scheduled task
Write-Host "`nWindows Scheduled Task:" -ForegroundColor Yellow
$task = Get-ScheduledTask -TaskName "HA Backup Sync to OneDrive" -ErrorAction SilentlyContinue
if ($task) { Write-Host "✓ Exists - State: $($task.State)" } else { Write-Host "✗ Missing" }

# Check OneDrive backup count
Write-Host "`nOneDrive Backup Count:" -ForegroundColor Yellow
(Get-ChildItem "O:\OneDrive\Backups\HomeAssistant\" -Filter "*.tar.gz" -ErrorAction SilentlyContinue).Count

# Check OneDrive space
Write-Host "`nOneDrive Backups Total Size:" -ForegroundColor Yellow
$totalSize = (Get-ChildItem "O:\OneDrive\Backups\HomeAssistant\" -Filter "*.tar.gz" -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
Write-Host "$([math]::Round($totalSize, 2)) MB"

Write-Host "`n=== Health Check Complete ===" -ForegroundColor Cyan
```

---

## Support and Maintenance

**Created**: January 11, 2026  
**Last Updated**: January 11, 2026  
**System Status**: ✅ Operational

**Backup Locations**:
- Local Pi: `/home/mik786/backups/homeassistant/`
- OneDrive: `O:\OneDrive\Backups\HomeAssistant\`

**Logs**:
- Pi: `/home/mik786/logs/backup.log`
- Windows: `O:\OneDrive\Development\Raspberry Pi\HomeAssist\backup-sync.log`

For restoration procedures, see: [RESTORE.md](./RESTORE.md)

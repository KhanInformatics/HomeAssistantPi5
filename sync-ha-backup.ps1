# Home Assistant Backup Sync to OneDrive
# Run this script periodically to pull backups from Pi to OneDrive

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

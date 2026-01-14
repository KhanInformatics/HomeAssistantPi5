# Home Assistant Backup & Restoration Guide

## Automated Backup System

**Status**: ✅ Active  
**Schedule**: Every Sunday at 2:00 AM  
**Location**: Raspberry Pi at `/home/mik786/backups/homeassistant/`  
**Retention**: Last 7 days of backups kept locally

## Backup Details

- **What's backed up**:
  - All Home Assistant configuration files
  - Automations, scripts, scenes
  - Custom components and integrations
  - Entity customizations
  - Matter Server configuration
  
- **What's excluded** (to save space):
  - Database files (home-assistant_v2.db)
  - Log files
  - Database temp files

## Accessing Backups

### Copy Backup to Your PC

```powershell
# From Windows PowerShell, run:
scp -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243:/home/mik786/backups/homeassistant/ha-backup-*.tar.gz O:\OneDrive\Backups\
```

### Manual Backup (Any Time)

```powershell
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 '/home/mik786/scripts/ha_backup.sh'
```

## Restoration Procedures

### Scenario 1: Quick Restore (SD Card Failed, Pi Hardware OK)

**Time Required**: ~25 minutes

1. **Flash Fresh Raspberry Pi OS** (~10 min)
   - Use Raspberry Pi Imager
   - Flash Raspberry Pi OS Lite to new SD card
   - Enable SSH during imaging

2. **Copy Latest Backup from OneDrive to New Pi** (~2 min)
   ```powershell
   scp -i "C:\Users\mik78\.ssh\raspi_nopass" O:\OneDrive\Backups\ha-backup-YYYYMMDD_HHMMSS.tar.gz mik786@192.168.1.243:~
   ```

3. **Install Docker** (~5 min)
   ```bash
   ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243
   curl -fsSL https://get.docker.com -o get-docker.sh
   sudo sh get-docker.sh
   sudo usermod -aG docker mik786
   ```

4. **Extract Backup** (~1 min)
   ```bash
   sudo tar -xzf ~/ha-backup-*.tar.gz -C /
   ```

5. **Recreate Docker Containers** (~5 min)
   ```bash
   # Home Assistant Container
   docker run -d \
     --name homeassistant \
     --restart=unless-stopped \
     -e TZ=Europe/London \
     -v /home/mik786/homeassistant:/config \
     --network=host \
     ghcr.io/home-assistant/home-assistant:stable
   
   # Matter Server
   docker run -d \
     --name matter-server \
     --restart=unless-stopped \
     -v /home/mik786/homeassistant/matter:/data \
     --network=host \
     ghcr.io/home-assistant-libs/python-matter-server:stable
   ```

6. **Verify**: Open http://192.168.1.243:8123

---

### Scenario 2: Disaster Recovery (Complete Pi Failure)

**Time Required**: ~30 minutes (includes buying new Pi)

Follow same steps as Scenario 1, but start with new Raspberry Pi 5 hardware.

---

### Scenario 3: Partial Restore (Single File Recovery)

If you only need to restore specific files:

1. **Download backup from OneDrive**
2. **Extract specific files**:
   ```powershell
   # Extract just automations.yaml
   tar -xzf ha-backup-*.tar.gz home/mik786/homeassistant/automations.yaml
   
   # Extract just configuration.yaml  
   tar -xzf ha-backup-*.tar.gz home/mik786/homeassistant/configuration.yaml
   ```
3. **Copy back to Pi**:
   ```powershell
   scp -i "C:\Users\mik78\.ssh\raspi_nopass" home/mik786/homeassistant/automations.yaml mik786@192.168.1.243:/home/mik786/homeassistant/
   ```
4. **Restart Home Assistant**:
   ```powershell
   ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'sudo docker restart homeassistant'
   ```

---

## OneDrive Sync (Optional - Future Enhancement)

The rclone tool is installed but OneDrive sync is not yet configured. You can manually copy backups to OneDrive as needed:

```powershell
# Copy latest backup to OneDrive
scp -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243:/home/mik786/backups/homeassistant/ha-backup-*.tar.gz O:\OneDrive\Backups\HomeAssistant\
```

---

## Backup Verification

Check backup logs:
```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'tail -20 ~/logs/backup.log'
```

List all backups:
```bash
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'ls -lh ~/backups/homeassistant/'
```

---

## Important Files Reference

| Path | Description |
|------|-------------|
| `/home/mik786/homeassistant/configuration.yaml` | Main HA config |
| `/home/mik786/homeassistant/automations.yaml` | All automations |
| `/home/mik786/homeassistant/.storage/` | Entity registry, device registry |
| `/home/mik786/homeassistant/matter/` | Matter server data |
| `/home/mik786/scripts/ha_backup.sh` | Backup script |
| `/home/mik786/logs/backup.log` | Backup logs |

---

## Troubleshooting

**Backup not running?**
```bash
# Check cron job exists
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'crontab -l | grep backup'

# Check cron service
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'sudo systemctl status cron'
```

**Out of disk space?**
```bash
# Check disk usage
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'df -h'

# Manually clean old backups
ssh -i "C:\Users\mik78\.ssh\raspi_nopass" mik786@192.168.1.243 'find ~/backups/homeassistant -name "ha-backup-*.tar.gz" -mtime +7 -delete'
```

---

## Summary

✅ **Automated local backups**: Every Sunday 2 AM  
✅ **7-day retention**: Keeps last week of backups  
⚠️ **Manual OneDrive sync**: Copy to `O:\OneDrive\Backups\HomeAssistant\` as needed  
✅ **Quick restoration**: ~25 minutes from backup to running system  

**Recommended**: Copy latest backup to OneDrive monthly for off-site storage.

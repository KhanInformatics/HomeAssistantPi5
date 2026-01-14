# Home Assistant Setup on Raspberry Pi

## System Information
- **Raspberry Pi IP**: 192.168.1.243
- **Hostname**: raspberrypi.local
- **MAC Address**: 88:A2:9E:58:37:7E
- **OS**: Debian GNU/Linux (Bookworm)
- **Kernel**: 6.12.62+rpt-rpi-2712
- **Architecture**: aarch64 (64-bit ARM)

## Network Details
- **Your PC IP**: 192.168.1.105
- **Subnet**: 192.168.1.0/24
- **Gateway**: 192.168.1.254

## SSH Access

### Raspberry Pi Credentials
- **Username**: mik786
- **Password**: redfive
- **SSH Port**: 22 (standard)

### Passwordless SSH Setup
SSH key authentication has been configured for passwordless access.

**SSH Config File Location**: `C:\Users\mik78\.ssh\config`

**Available SSH Aliases**:
```powershell
# Any of these work without password:
ssh raspi
ssh raspberrypi
ssh 192.168.1.243
```

**SSH Key Files**:
- Private Key: `C:\Users\mik78\.ssh\raspi_nopass`
- Public Key: `C:\Users\mik78\.ssh\raspi_nopass.pub`

## Home Assistant Container Installation

### Installation Summary
Home Assistant was installed using **Docker** (Container method).

### Docker Installation
- **Docker Version**: 29.1.4
- **Docker Daemon**: Running and enabled on boot
- **User Group**: mik786 added to docker group (requires re-login to use without sudo)

### Home Assistant Container Details
- **Container Name**: homeassistant
- **Image**: ghcr.io/home-assistant/home-assistant:stable
- **Status**: Running
- **Restart Policy**: unless-stopped (auto-restart on boot)
- **Config Directory**: `/home/mik786/homeassistant`
- **Network Mode**: host (uses Raspberry Pi's network directly)
- **Timezone**: Europe/London

### Home Assistant Access
**Web Interface**: http://192.168.1.243:8123

**Login Credentials**:
- **Username**: imran
- **Password**: redfive

## Useful Commands

### SSH Commands (from Windows)
```powershell
# Connect to Raspberry Pi
ssh raspi

# Run command remotely
ssh raspi "command here"

# View Home Assistant logs
ssh raspi "sudo docker logs -f homeassistant"

# Check container status
ssh raspi "sudo docker ps"
```

### Docker Management on Raspberry Pi
```bash
# View container status
sudo docker ps

# View all containers (including stopped)
sudo docker ps -a

# View logs (last 50 lines)
sudo docker logs homeassistant --tail 50

# Follow logs in real-time
sudo docker logs -f homeassistant

# Restart Home Assistant
sudo docker restart homeassistant

# Stop Home Assistant
sudo docker stop homeassistant

# Start Home Assistant
sudo docker start homeassistant

# Remove container (config will be preserved)
sudo docker rm homeassistant

# Pull latest image
sudo docker pull ghcr.io/home-assistant/home-assistant:stable
```

### Home Assistant Password Reset (if needed)
```bash
# SSH into Raspberry Pi
ssh raspi

# List users
sudo docker exec homeassistant hass --script auth --config /config list

# Change password
sudo docker exec homeassistant hass --script auth --config /config change_password USERNAME NEW_PASSWORD

# Restart container
sudo docker restart homeassistant
```

## Configuration Files

### Home Assistant Config Location
All Home Assistant configuration files are stored on the Raspberry Pi at:
- **Path**: `/home/mik786/homeassistant/`

**Key files**:
- `configuration.yaml` - Main configuration file
- `automations.yaml` - Automation rules
- `scripts.yaml` - Scripts
- `secrets.yaml` - Sensitive data (passwords, API keys, etc.)

### Accessing Config Files
```bash
# SSH into Raspberry Pi
ssh raspi

# Navigate to config directory
cd /home/mik786/homeassistant

# Edit configuration
nano configuration.yaml
```

## Updating Home Assistant

To update Home Assistant to the latest version:

```bash
# SSH into Raspberry Pi
ssh raspi

# Pull latest image
sudo docker pull ghcr.io/home-assistant/home-assistant:stable

# Stop and remove old container
sudo docker stop homeassistant
sudo docker rm homeassistant

# Run new container (same config directory)
sudo docker run -d \
  --name homeassistant \
  --privileged \
  --restart=unless-stopped \
  -e TZ=Europe/London \
  -v /home/mik786/homeassistant:/config \
  --network=host \
  ghcr.io/home-assistant/home-assistant:stable
```

## Troubleshooting

### Container Not Running
```bash
# Check container status
ssh raspi "sudo docker ps -a"

# View logs for errors
ssh raspi "sudo docker logs homeassistant"

# Restart container
ssh raspi "sudo docker restart homeassistant"
```

### Web Interface Not Accessible
1. Check if container is running: `ssh raspi "sudo docker ps"`
2. Verify port 8123 is open: `Test-NetConnection -ComputerName 192.168.1.243 -Port 8123`
3. Check logs: `ssh raspi "sudo docker logs homeassistant"`
4. First startup can take 2-5 minutes

### Cannot SSH Without Password
If password is still required:
1. Verify SSH config exists: `Get-Content C:\Users\mik78\.ssh\config`
2. Check key permissions: `ssh -v raspi` (verbose output)
3. Verify key is on Pi: `ssh raspi "cat ~/.ssh/authorized_keys"`

## Backup & Recovery

### Backup Home Assistant Config
```bash
# From Windows PowerShell
scp -r raspi:/home/mik786/homeassistant ./homeassistant-backup-$(Get-Date -Format 'yyyy-MM-dd')
```

### Restore from Backup
```bash
# From Windows PowerShell
scp -r ./homeassistant-backup-DATE/* raspi:/home/mik786/homeassistant/
ssh raspi "sudo docker restart homeassistant"
```

## Notes
- Container installation means **no add-ons** are available
- For add-ons, would need Home Assistant OS or Supervised installation
- Updates must be done manually via Docker commands
- Config directory is persistent across container updates
- Container runs with `--privileged` flag for hardware access (USB devices, GPIO, etc.)

## Setup Date
January 9, 2026

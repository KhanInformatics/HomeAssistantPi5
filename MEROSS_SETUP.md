# Meross Integration Setup for Home Assistant

## Important Notes
- **Home Assistant Container doesn't support Add-ons** (those are only for HA OS/Supervised)
- **Meross Cloud integration was removed from Home Assistant Core**
- **Use Meross LAN (community integration)** - requires HACS (already installed for you)
- HACS has been pre-installed on your system

## Two Meross Integration Options

### Option 1: Meross Cloud Integration (Recommended for Beginners)
Uses Meross cloud servers - easiest setup, works anywhere.

### Option 2: Meross LAN Integration (Local Control)
Controls devices locally without cloud - faster, more privacy, requires devices on same network.

---

## Setting Up Meross Cloud Integration

### Prerequisites
1. Meross account (created in Meross mobile app)
2. Meross devices already set up in the Meross app
3. Your Meross account credentials

### Setup Steps

1. **Open Home Assistant**
   - Go to: http://192.168.1.243:8123
   - Log in with username: `imran`, password: `redfive`

2. **Add Meross Integration**
   - Go to **Settings** → **Devices & Services**
   - Click **+ Add Integration** (bottom right)
   - Search for "**Meross**"
   - Select **Meross** (cloud-based integration)

3. **Enter Credentials**
   - Enter your Meross account email
   - Enter your Meross account password
   - Click **Submit**

4. **Complete Setup**
   - Your Meross devices should auto-discover
   - Devices will appear in Home Assistant
   - You can now control them through HA

### What You'll Get
- All Meross devices from your account
- Real-time status updates
- Full control (on/off, brightness, color, etc.)
- Works from anywhere (cloud-based)

---

## Setting Up Meross LAN Integration (Advanced - Local Control)

### Prerequisites
1. Meross devices on same network as Raspberry Pi (192.168.1.x)
2. Devices already configured in Meross app
3. Meross account credentials (needed for initial setup)

### Installation Steps

1. **Install via HACS (Home Assistant Community Store)**
   
   **First, install HACS:**
   - Go to: http://192.168.1.243:8123
   - Navigate to **Settings** → **Devices & Services**
   - Click **+ Add Integration**
   - Search for "HACS"
   - If not found, HACS needs to be installed manually (see below)

   **Manual HACS Installation:**
   ```bash
   # SSH into Raspberry Pi
   ssh raspi
   
   # Download HACS
   sudo docker exec homeassistant bash -c "wget -O - https://get.hacs.xyz | bash -"
   
   # Restart Home Assistant
   sudo docker restart homeassistant
   ```
   
   Then go to Settings → Devices & Services → Add Integration → search "HACS" and complete setup.

2. **Install Meross LAN via HACS**
   - Open **HACS** in Home Assistant sidebar
   - Click **Integrations**
   - Click **+ Explore & Download Repositories**
   - Search for "**Meross LAN**"
   - Click **Download**
   - Restart Home Assistant

3. **Add Meross LAN Integration**
   - Go to **Settings** → **Devices & Services**
   - Click **+ Add Integration**
   - Search for "**Meross LAN**"
   - Follow setup wizard

### Benefits of LAN Integration
- ✅ Local control (no internet needed)
- ✅ Faster response times
- ✅ More privacy (no cloud communication)
- ✅ Works during internet outages
- ❌ More complex setup
- ❌ Requires HACS

---

## Manual Configuration (Alternative Method)

If you prefer editing configuration files directly:

1. **SSH into Raspberry Pi:**
   ```bash
   ssh raspi
   ```

2. **Edit configuration.yaml:**
   ```bash
   cd /home/mik786/homeassistant
   nano configuration.yaml
   ```

3. **Add Meross Cloud configuration:**
   ```yaml
   # Meross Cloud Integration
   meross_cloud:
     username: your-meross-email@example.com
     password: your-meross-password
   ```

4. **Save and exit:**
   - Press `Ctrl+X`
   - Press `Y` to confirm
   - Press `Enter`

5. **Restart Home Assistant:**
   ```bash
   sudo docker restart homeassistant
   ```

6. **Check logs for errors:**
   ```bash
   sudo docker logs -f homeassistant
   ```

---

## Network Requirements

### For Cloud Integration
- ✅ Internet connection required
- ✅ Raspberry Pi needs internet access
- ✅ Devices can be anywhere (connected to Meross cloud)

### For LAN Integration
- ✅ Devices must be on same network as Raspberry Pi (192.168.1.x)
- ✅ No special firewall rules needed
- ✅ mDNS/Avahi helpful for device discovery (already available on Raspberry Pi)

### Check Network Connectivity

```bash
# SSH into Raspberry Pi
ssh raspi

# Check if devices are on network (replace with your device IP)
ping 192.168.1.X

# Scan for Meross devices (if nmap installed)
sudo nmap -sP 192.168.1.0/24
```

---

## Troubleshooting

### Integration Not Found
**Problem**: Can't find Meross in Add Integration menu

**Solution**: 
- Meross cloud integration is built-in (should always be available)
- Make sure Home Assistant is fully started (wait 2-3 minutes after restart)
- Check Home Assistant version is recent: `ssh raspi "sudo docker image inspect ghcr.io/home-assistant/home-assistant:stable | grep Created"`

### Login Failed
**Problem**: "Invalid credentials" error

**Solutions**:
1. Verify credentials in Meross mobile app
2. Try logging out/in on mobile app first
3. Check if you're using the correct email (not username)
4. Ensure no special characters in password cause issues

### Devices Not Appearing
**Problem**: Integration added but no devices show up

**Solutions**:
1. Check devices are online in Meross app
2. Wait 1-2 minutes for discovery
3. Restart Home Assistant: `ssh raspi "sudo docker restart homeassistant"`
4. Check Home Assistant logs: `ssh raspi "sudo docker logs homeassistant | grep -i meross"`

### LAN Integration - Devices Offline
**Problem**: Devices show as "unavailable" in HA

**Solutions**:
1. Ensure devices on same network as Raspberry Pi
2. Check Raspberry Pi can ping device IPs
3. Verify router allows mDNS traffic
4. Try using Cloud integration instead

---

## Supported Meross Devices

Most Meross devices are supported, including:
- **Smart Plugs** (MSS110, MSS210, MSS310, etc.)
- **Smart Power Strips** (MSS425, MSS620)
- **Smart Light Bulbs** (MSL120, MSL320, MSL420)
- **Smart Switches** (MSS510, MSS550, MSS710)
- **Smart Garage Door Openers** (MSG100, MSG200)
- **Smart Sensors** (MS100)
- **Smart Thermostats**
- **Smart Humidifiers**

Check compatibility: https://www.home-assistant.io/integrations/meross_cloud/

---

## Next Steps After Setup

### 1. Test Device Control
- Go to **Settings** → **Devices & Services** → **Meross**
- Click on a device
- Try turning it on/off
- Verify it responds

### 2. Add to Dashboard
- Go to **Overview** (dashboard)
- Click **Edit Dashboard** (top right)
- Click **+ Add Card**
- Select device entities
- Save

### 3. Create Automations
- Go to **Settings** → **Automations & Scenes**
- Click **+ Create Automation**
- Use Meross devices as triggers or actions

### 4. Voice Control (Optional)
If you have Google Home/Alexa:
- Devices will be available via Home Assistant Cloud (Nabu Casa subscription)
- Or set up manual integrations for Google/Alexa

---

## Checking Integration Status

```bash
# View Home Assistant logs for Meross
ssh raspi "sudo docker logs homeassistant 2>&1 | grep -i meross"

# Check running integrations
# (View in HA UI: Settings → Devices & Services)
```

---

## System Dependencies (Already Available)

Your Raspberry Pi already has everything needed:
- ✅ Python 3 (included in HA container)
- ✅ Network connectivity
- ✅ Docker (installed)
- ✅ mDNS/Avahi (for device discovery)

**No additional packages need to be installed!**

---

## Quick Start Checklist

- [ ] Open Home Assistant: http://192.168.1.243:8123
- [ ] Go to Settings → Devices & Services
- [ ] Click "+ Add Integration"
- [ ] Search for "Meross"
- [ ] Enter Meross account credentials
- [ ] Wait for devices to appear
- [ ] Test controlling a device
- [ ] Add devices to dashboard
- [ ] Create your first automation!

---

## Additional Resources

- **Official Meross Integration**: https://www.home-assistant.io/integrations/meross_cloud/
- **Meross LAN (HACS)**: https://github.com/albertogeniola/meross-homeassistant
- **Home Assistant Community**: https://community.home-assistant.io/
- **Meross Support**: https://www.meross.com/support

---

## Summary

**For most users**: Use the built-in **Meross Cloud Integration** (easiest, works immediately)

**Steps**:
1. Open HA → Settings → Devices & Services → Add Integration
2. Search "Meross"
3. Enter your Meross account email/password
4. Done! Devices will appear automatically

**No add-ons, no system packages, no extra installations needed** - Meross integration is already built into your Home Assistant!

---

**Setup Date**: January 9, 2026

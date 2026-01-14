# Meross Integration - Quick Setup Guide

## ✅ HACS Installed
HACS (Home Assistant Community Store) has been installed and is ready to use.

## Step-by-Step Setup (5 minutes)

### Step 1: Configure HACS (First Time Only)

1. **Open Home Assistant**
   - Go to: http://192.168.1.243:8123
   - Login: username `imran`, password `redfive`

2. **Add HACS Integration**
   - Go to **Settings** → **Devices & Services**
   - Click **+ Add Integration** (bottom right)
   - Search for "**HACS**"
   - Click on it to start setup

3. **Complete HACS Setup**
   - Check all acknowledgment boxes
   - Click **Submit**
   - You'll need to authorize with GitHub:
     - Click the link provided
     - Sign in to GitHub (or create free account)
     - Enter the code shown in Home Assistant
     - Click **Authorize hacs**
   - Wait for HACS to finish setup (30-60 seconds)

### Step 2: Install Meross LAN Integration

1. **Open HACS**
   - Look for **HACS** in the Home Assistant sidebar (left menu)
   - Click on **HACS**

2. **Browse Integrations**
   - Click **Integrations** (at the top)
   - Click **+ Explore & Download Repositories** (bottom right)

3. **Find Meross LAN**
   - Search for "**Meross LAN**"
   - Click on **Meross LAN** by albertogeniola
   - Click **Download** (bottom right)
   - Click **Download** again to confirm
   - Wait for download to complete

4. **Restart Home Assistant**
   ```powershell
   ssh raspi "sudo docker restart homeassistant"
   ```
   - Wait 1-2 minutes for restart

### Step 3: Add Meross LAN Integration

1. **Add the Integration**
   - Go to **Settings** → **Devices & Services**
   - Click **+ Add Integration**
   - Search for "**Meross LAN**"
   - Click on it

2. **Configure Connection**
   
   **Option A - Cloud Discovery (Recommended)**:
   - Select "HTTP"
   - Enter your **Meross email**
   - Enter your **Meross password**
   - Click **Submit**
   - Devices will auto-discover!

   **Option B - Manual Device Entry**:
   - Select "HTTP"
   - Enter device IP address (e.g., 192.168.1.XXX)
   - Enter Meross account credentials
   - Click **Submit**

3. **Done!**
   - Your Meross devices will appear
   - You can now control them in Home Assistant

---

## Troubleshooting

### Can't Find HACS Integration
**Wait 2 minutes** after Home Assistant starts, then:
- Go to Settings → Devices & Services
- Click + Add Integration
- Type "HACS" exactly

If still not found:
```powershell
ssh raspi "sudo docker logs homeassistant | grep -i hacs"
ssh raspi "sudo docker restart homeassistant"
```

### GitHub Authorization Issues
- Make sure you have a GitHub account (free)
- Use the exact code shown in Home Assistant
- Authorization link is valid for 10 minutes

### Meross LAN Not in HACS
- Make sure HACS setup is complete (GitHub authorized)
- Refresh HACS page
- Search exactly: "Meross LAN"

### Devices Not Found
1. Verify devices are on same network (192.168.1.x)
2. Check devices are online in Meross app
3. Try cloud discovery first (easier)
4. Restart Home Assistant after adding integration

---

## Quick Commands

```powershell
# Restart Home Assistant
ssh raspi "sudo docker restart homeassistant"

# Check HACS is loaded
ssh raspi "sudo docker logs homeassistant | grep -i hacs"

# View Meross LAN logs
ssh raspi "sudo docker logs homeassistant | grep -i meross"
```

---

## What You Get

- ✅ **Local control** - no cloud needed
- ✅ **Fast response** - instant device control
- ✅ **Privacy** - data stays local
- ✅ **Works offline** - no internet required
- ✅ **All Meross devices** supported

---

## Next Steps

1. Complete HACS setup (5 min)
2. Download Meross LAN (2 min)
3. Restart Home Assistant (2 min)
4. Add Meross LAN integration (3 min)
5. Start controlling devices!

**Total time: ~15 minutes**

---

**Support Links**:
- HACS: https://hacs.xyz/
- Meross LAN: https://github.com/albertogeniola/meross-homeassistant
- Home Assistant Forum: https://community.home-assistant.io/

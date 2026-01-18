# 🇺🇬 UG Free Net - Uganda Free Internet Tool

**Modern V2Ray/VLESS/REALITY client for MTN & Airtel Uganda zero-rating bypass (January 2026)**

![Flutter](https://img.shields.io/badge/Flutter-3.27+-blue)
![Dart](https://img.shields.io/badge/Dart-3.5+-blue)
![Android](https://img.shields.io/badge/Android-5.0+-green)

A production-ready Flutter Android app for free internet tunneling in Uganda using VLESS + REALITY and VMess protocols. Built with the latest `flutter_v2ray_client ^3.1.0` package for maximum stability and REALITY support.

---

## ⚠️ CRITICAL WARNINGS

**READ THIS BEFORE USING:**

### Legal & Ethical Warnings
- ❌ **Violates ISP Terms of Service** - Using this app breaks MTN/Airtel ToS
- 🎓 **For Educational Testing ONLY** - Not for commercial use
- ⚖️ **You are responsible** - We take no liability for your usage
- 🔒 **No guarantees** - Configs die quickly, no promise of unlimited data
- 🧪 **Test on zero-balance SIM first** - Don't risk your main line

### Technical Reality
- ⏱️ **Configs die in DAYS or WEEKS** - You need fresh configs constantly
- 📡 **Server quality matters** - Bad servers = dead configs
- 🐛 **Bug hosts change** - MTN/Airtel patch holes regularly  
- 🔍 **Logs are CRITICAL** - Always check logs to debug dead configs
- 💰 **NOT a silver bullet** - Success rate varies by network/location

### Privacy & Security
- 🔐 **Configs are encrypted** - We use secure storage for UUIDs/keys
- 👀 **Server sees your traffic** - Only use trusted servers
- 📱 **VPN permissions required** - App needs full VPN access
- 🚫 **Don't share configs publicly** - They'll die faster

---

## ✨ Features

### Core Functionality
- ✅ **Full VPN Mode** - Routes ALL device traffic through tunnel
- ✅ **VLESS + REALITY** - Latest Xray protocol with uTLS fingerprinting
- ✅ **VMess + WS + TLS** - Traditional tunneling support
- ✅ **XTLS Vision Flow** - For maximum performance

### User Experience
- 🎨 **Material 3 Dark UI** - Clean, modern interface
- ⚡ **Quick Paste** - Paste `vless://` or `vmess://` links instantly
- 📊 **Real-time Stats** - Upload/download speed, data usage, duration
- 🔧 **Manual Config Builder** - Full control over all parameters
- 💾 **Save Multiple Configs** - Manage unlimited server configs
- 🏓 **Delay Testing** - Test server ping before connecting
- 📝 **Live Logs Viewer** - Debug connection issues in real-time

### Uganda-Specific Features
- 📡 **Pre-loaded Bug Hosts** - Common MTN/Airtel SNIs (mtn.co.ug, airtel.ug, etc.)
- 🎯 **REALITY Focus** - Optimized for 2026 free internet methods
- 🔍 **Error Explanations** - User-friendly messages for common failures
- 💡 **Config Examples** - REALITY and VMess templates included

---

## 📱 Installation

### Prerequisites
- **Flutter 3.27+** / Dart 3.5+
- **Android device** (API 21+ / Android 5.0+)
- **Android Studio** or VS Code with Flutter extension

### Setup Steps

1. **Clone or download this project**
```bash
git clone <repo-url>
cd ug_free_net
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate code (for json_serializable)**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Connect Android device** (enable USB debugging)
```bash
flutter devices
```

5. **Run the app**
```bash
flutter run --release
```

6. **Build APK for sharing**
```bash
flutter build apk --release
# APK will be in: build/app/outputs/flutter-apk/app-release.apk
```

### Building for Distribution

For universal APK (works on all devices):
```bash
flutter build apk --release --split-per-abi
```

This creates:
- `app-armeabi-v7a-release.apk` (32-bit ARM - most phones)
- `app-arm64-v8a-release.apk` (64-bit ARM - newer phones)  
- `app-x86_64-release.apk` (x86 - emulators/rare devices)

Share these APKs with friends via Telegram/WhatsApp.

---

## 🚀 How to Use

### Quick Start (Recommended)

1. **Get a fresh config** from Telegram/Facebook (see "Where to Get Configs" below)
2. **Copy the `vless://` or `vmess://` link**
3. **Open UG Free Net app**
4. **Tap "Quick Paste Config"** - config auto-saves
5. **Tap "CONNECT"** - wait for green status
6. **Check logs** if it fails (handshake errors = dead config, try another)

### Manual Configuration

For advanced users or when share links don't work:

1. **Tap "Configs" button** (bottom right)
2. **Go to "Manual" tab**
3. **Fill in server details:**
   - **Remark:** Server name (e.g., "UG MTN REALITY Jan 2026")
   - **Protocol:** vless (recommended) or vmess
   - **Address:** Your server IP/domain
   - **Port:** Usually 443
   - **UUID:** Your user ID (tap ↻ to generate)
   - **Security:** reality (best) or tls
   - **SNI/Bug Host:** Tap 📱 for common UG hosts (mtn.co.ug, airtel.ug)
   - **Fingerprint:** chrome or firefox
   - **Public Key (pbk):** For REALITY (get from server admin)
   - **Short ID (sid):** For REALITY (get from server admin)
4. **Tap "Save Config"**
5. **Tap "Test Delay"** to check if server is alive
6. **Tap "Connect"**

### Understanding Status

- **🟢 Connected** - Tunnel is active, all traffic routed
- **🟠 Connecting...** - Handshake in progress, wait
- **⚪ Disconnected** - No tunnel

### Debugging Failed Connections

**ALWAYS check logs when connection fails!**

1. **Tap logs icon** (top right of home screen)
2. **Look for errors:**
   - `"handshake failed"` → Bad REALITY keys or dead SNI
   - `"timeout"` → Server is down or blocked
   - `"TLS error"` → Wrong fingerprint or SNI
   - `"connection refused"` → Config is completely dead

**Common Fixes:**
- Change SNI/bug host (try mtn.co.ug → cdn.mtn.co.ug)
- Update REALITY public key (server changed keys)
- Try a different fingerprint (chrome → firefox)
- Get a fresh config (current one is dead)

---

## 🌐 Where to Get Fresh Configs

**Configs die fast - get new ones DAILY for best results!**

### Telegram Channels (Best Source)
Search for:
- `"Uganda Free Internet 2026"`
- `"MTN Uganda VLESS REALITY"`
- `"Airtel UG Free Net"`
- `"Uganda V2Ray Configs"`
- `"UG Free Browsing Tricks 2026"`

Join 3-5 active channels, check daily for new configs.

### Facebook Groups
Search for:
- `"Uganda Free Internet Tricks"`
- `"MTN UG Free Browsing 2026"`
- `"Airtel Uganda Free Net"`
- `"UG VPN Free Config"`

### Twitter/X
Search hashtags:
- `#UgandaFreeInternet`
- `#MTNUgandaFreeNet`
- `#REALITY2026`

### Config Sellers (Paid)
- Some hustlers sell premium configs on Telegram
- Usually 5k-20k UGX per config
- Validity: 1-4 weeks typically
- **Verify reputation before paying!**

### Running Your Own Server

For techies - most reliable method:

1. **Rent a VPS** (Vultr, DigitalOcean, Contabo)
   - $3.50-$5/month
   - Ubuntu 22.04
   - 1GB RAM minimum

2. **Install Xray with REALITY**
   ```bash
   bash <(curl -L https://raw.githubusercontent.com/XTLS/Xray-install/main/install-release.sh)
   ```

3. **Configure REALITY** (search "Xray REALITY config generator")

4. **Generate share link** and use in app

5. **Don't share your server** - it'll overload/get blocked

---

## 🔧 Advanced Configuration

### REALITY Settings Explained

**REALITY is the newest, most secure protocol (2023+)**

- **SNI (Server Name Indication):** The "bug host" - domain that ISP sees
  - For MTN: `mtn.co.ug`, `cdn.mtn.co.ug`, `api.mtn.co.ug`
  - For Airtel: `airtel.ug`, `www.airtel.ug`
  - Try CloudFlare CDNs: `cloudflare.com`, `one.one.one.one`

- **Public Key (pbk):** Server's public key for REALITY handshake
  - Base64 encoded, ~44 characters
  - Get from server admin or config generator
  - Changes when server regenerates keys

- **Short ID (sid):** Authentication shortcut
  - Hex string, 0-16 characters
  - Server-specific, get from admin

- **Spider X (spx):** Path for disguising traffic
  - Usually `/` or `/api`
  - Must match server config

- **Fingerprint (fp):** Browser TLS signature to mimic
  - `chrome` - Most common, best compatibility
  - `firefox` - Alternative if Chrome fails
  - `safari` - For iOS servers
  - `random` - Random browser (less reliable)

- **Flow:** XTLS flow control
  - `xtls-rprx-vision` - Standard, use this
  - `xtls-rprx-vision-udp443` - For UDP support
  - Leave empty if server doesn't support

### VMess + WebSocket Settings

**VMess is older but still widely used**

- **Path:** WebSocket endpoint path
  - Common: `/`, `/ray`, `/websocket`, `/api/v2`
  - Must match server exactly

- **Host:** WebSocket Host header
  - Usually same as SNI/bug host
  - Can be different for some setups

- **Security:** TLS or none
  - TLS required for MTN/Airtel (port 443)
  - None only for local testing

- **Allow Insecure:** Skip SSL verification
  - Use for self-signed certs
  - Less secure, only if needed

### Best Practices

1. **Test configs before saving:**
   - Paste → Test Delay → Save only if <800ms

2. **Keep multiple configs:**
   - Save 5-10 working configs
   - When one dies, switch instantly

3. **Update SNI when config fails:**
   - MTN patches bug hosts frequently
   - Try variations: mtn.co.ug → api.mtn.co.ug

4. **Monitor logs during connection:**
   - First 10 seconds are critical
   - If stuck on "Connecting..." >30s, disconnect & check logs

5. **Don't overuse one config:**
   - Heavy usage → ISP detects pattern → config blocked
   - Rotate between multiple configs

---

## 📊 Network Tips for Uganda

### MTN Uganda (2026 Reality)
- **Best protocols:** VLESS + REALITY
- **Best SNIs:** mtn.co.ug, cdn.mtn.co.ug, api.mtn.co.ug
- **Port:** 443 (TLS required)
- **Status:** Actively patching, configs die in 3-10 days
- **Tip:** Use REALITY with Chrome fingerprint

### Airtel Uganda (2026 Reality)
- **Best protocols:** VMess + WS + TLS or VLESS + REALITY
- **Best SNIs:** airtel.ug, www.airtel.ug, api.airtel.ug
- **Port:** 443 or 80 (443 more reliable)
- **Status:** Less aggressive than MTN, configs last 1-3 weeks
- **Tip:** WebSocket paths work well (/api, /websocket)

### What Works (January 2026)
- ✅ REALITY with Chrome fp + MTN SNI
- ✅ VMess + WS + TLS on Airtel
- ✅ CloudFlare CDN SNIs (sometimes)
- ⚠️ Plain TLS without REALITY (patched fast)
- ❌ Shadowsocks (mostly blocked)
- ❌ OpenVPN (deep packet inspection)

### What Doesn't Work
- Direct HTTP injection (2024 method, dead now)
- DNS tunneling (blocked)
- Simple SSH tunnels (detected)

---

## 🛠️ Troubleshooting

### App won't install
- Enable "Unknown Sources" in Android settings
- If still fails, use `adb install app-release.apk`

### VPN permission denied
- Go to Settings → Apps → UG Free Net → Permissions
- Enable all permissions
- Restart app

### Connection stuck on "Connecting..."
1. Wait 30 seconds
2. Check logs for specific error
3. Disconnect
4. Try different config or change SNI

### "Handshake failed" error
**Most common issue - config is dead or wrong!**

Fixes:
1. Update SNI/bug host
2. Get fresh REALITY public key from server
3. Change fingerprint (chrome → firefox)
4. Try a completely new config

### No internet after connecting
- Check if VPN icon is active in Android status bar
- Go to Settings → Network & Internet → VPN
- Ensure UG Free Net VPN is active
- If still no internet, config is fake/dead

### App crashes on connect
- Clear app data: Settings → Apps → UG Free Net → Clear Data
- Reinstall app
- Try simpler config (VMess without extra settings)

### Speed is very slow
- Normal! Free configs are shared, overloaded
- Test delay - if >1000ms, switch config
- Try connecting at off-peak hours (2am-6am)
- Consider paid configs or running own server

---

## 🏗️ Project Structure

```
lib/
├── main.dart                   # App entry + initialization
├── models/
│   ├── server_config.dart     # VLESS/VMess/REALITY config model
│   └── connection_status.dart # Connection state + metrics
├── providers/
│   ├── vpn_provider.dart      # VPN state management (Riverpod)
│   └── config_provider.dart   # Config CRUD provider
├── services/
│   ├── v2ray_service.dart     # Core V2Ray wrapper (connect/disconnect/logs)
│   ├── config_parser.dart     # Parse vless:// vmess:// links
│   └── storage_service.dart   # Encrypted config storage
├── screens/
│   ├── home_screen.dart       # Main UI (connect button + status)
│   ├── config_screen.dart     # Config management (add/edit/test)
│   └── logs_screen.dart       # V2Ray logs viewer
└── utils/
    └── constants.dart         # App constants
```

---

## 🔐 Security & Privacy

### What We Store Securely
- Server configs (encrypted with `flutter_secure_storage`)
- UUIDs, REALITY keys (never logged)
- Active config preference

### What We DON'T Store
- Browsing history
- Connection logs
- Personal data

### Privacy Tips
- Use your own server for full privacy
- Don't trust free configs with sensitive data (banking, etc.)
- VPN server can see all unencrypted traffic
- Always use HTTPS websites for extra security

---

## 🤝 Contributing

This is an open-source educational project. Contributions welcome!

### Ideas for Contribution
- [ ] Add subscription URL support (auto-update configs)
- [ ] Implement Trojan protocol support
- [ ] Add kill switch (block internet if VPN drops)
- [ ] Export/import config files
- [ ] Dark/light theme toggle
- [ ] Per-app VPN (split tunneling)
- [ ] Auto-connect on boot
- [ ] Config sharing via QR code

---

## 📜 License

**MIT License** - Free for educational and personal use.

**Disclaimer:** This software is provided "as is" without warranty. The authors are not responsible for any misuse, legal consequences, or damages arising from its use. Using this app to bypass ISP restrictions may violate terms of service and local laws. Use at your own risk.

---

## 🙏 Credits

- **flutter_v2ray_client** - Amazing V2Ray plugin by [@amir-zr](https://github.com/amir-zr)
- **Xray-core** - Next-gen proxy platform
- **Uganda Free Internet Community** - For keeping the dream alive

---

## 💬 Support & Community

### Need Help?
1. Check logs first (90% of issues are there)
2. Read troubleshooting section
3. Ask in Uganda tech Telegram groups
4. Open GitHub issue (if code bug)

### Stay Updated
- Star this repo for updates
- Join UG tech communities on Telegram
- Follow Uganda tech Twitter accounts

---

**🇺🇬 Tusimye! Keep hustling, stay safe, and may your configs never die! 💪**

---

_Last updated: January 2026_
_Tested on: Android 11-14, MTN/Airtel Uganda_

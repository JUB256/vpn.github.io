# Changelog - UG Free Net

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-01-18

### 🎉 Initial Release - Production Ready!

#### ✨ Features
- **V2Ray Integration**
  - Full VPN mode using flutter_v2ray_client 3.1.0+
  - VLESS + REALITY protocol support (Xray 1.8+)
  - VMess + WebSocket + TLS support
  - XTLS Vision flow control
  - Auto-parse vless:// and vmess:// share links

- **User Interface**
  - Material 3 dark theme
  - Real-time connection status
  - Live upload/download speed monitoring
  - Data usage tracking (upload/download)
  - Connection duration timer
  - Persistent VPN notification

- **Config Management**
  - Save unlimited server configs
  - Quick paste from clipboard
  - Manual config builder with all advanced fields
  - Server delay/ping testing
  - Config import/export (vless://, vmess://)
  - Edit and delete saved configs

- **Uganda-Specific**
  - Pre-loaded MTN bug hosts (mtn.co.ug, cdn.mtn.co.ug, etc.)
  - Pre-loaded Airtel bug hosts (airtel.ug, etc.)
  - REALITY config examples for MTN
  - VMess WS examples for Airtel
  - Common CDN hosts (CloudFlare, etc.)

- **Debugging Tools**
  - Live V2Ray logs viewer
  - Color-coded log entries (error/warning/success/info)
  - Search functionality in logs
  - Copy logs to clipboard
  - Clear logs function

- **Security**
  - Encrypted config storage (flutter_secure_storage)
  - UUIDs and keys never logged
  - Secure VPN permissions
  - No plain-text sensitive data

#### 🔧 Technical
- Flutter 3.27+ / Dart 3.5+
- Riverpod 2.5+ state management
- Android API 21+ (Android 5.0+)
- Full Android VPN mode
- Proper ABI configuration (arm64-v8a, armeabi-v7a, x86_64)

#### 📱 Android Configuration
- VPN permissions properly configured
- Notification permissions
- Foreground service support
- Signing configuration template
- Build scripts (Windows + Linux/Mac)

#### 📚 Documentation
- Complete README with warnings and usage
- Setup guide for developers
- Deployment guide with signing instructions
- Example configs with real templates
- Quick start guide
- This changelog

#### ⚠️ Warnings & Disclaimers
- ISP ToS violation warning on first use
- No unlimited data guarantees
- Config expiration reminders
- Educational use disclaimer
- Test on zero-balance SIM recommendation

#### 🎨 Assets
- Custom app icon (purple shield with VPN arrows)
- Uganda flag color accent
- Adaptive icon support

#### 🚀 Deployment
- Debug APK ready for testing
- Release APK configuration ready
- Signing key template included
- Build automation scripts
- .gitignore for security

---

## Future Versions (Planned)

### [1.1.0] - Planned Features
- [ ] Subscription URL support (auto-update configs)
- [ ] QR code config sharing
- [ ] Export/import config files (.json)
- [ ] Auto-connect on boot
- [ ] Kill switch (block internet if VPN drops)
- [ ] Per-app VPN (split tunneling)
- [ ] Multiple language support (Luganda, Swahili)
- [ ] Config speed test history
- [ ] Dark/light theme toggle
- [ ] Custom notification styles

### [1.2.0] - Advanced Features
- [ ] Trojan protocol support
- [ ] Shadowsocks support (if still relevant)
- [ ] Custom DNS configuration
- [ ] Traffic statistics graphs
- [ ] Config rating/favorites
- [ ] Backup to cloud (Google Drive)
- [ ] In-app config marketplace
- [ ] Telegram bot integration

### [2.0.0] - Major Updates
- [ ] iOS version (if flutter_v2ray adds iOS support)
- [ ] Desktop version (Windows/Mac/Linux)
- [ ] Multi-protocol support
- [ ] Advanced routing rules
- [ ] Custom user preferences
- [ ] Community config sharing
- [ ] Built-in config tester

---

## Version Numbering

We use [Semantic Versioning](https://semver.org/):
- MAJOR version: Incompatible API changes
- MINOR version: New features (backwards compatible)
- PATCH version: Bug fixes (backwards compatible)

Format: `MAJOR.MINOR.PATCH` (e.g., 1.0.0)

---

## How to Update

When downloading new versions:
1. Uninstall old version OR install over it (configs preserved)
2. Grant VPN permission again if needed
3. Check changelog for new features
4. Report bugs in support channel

---

**🇺🇬 Stay updated! Check for new releases weekly! 💪**

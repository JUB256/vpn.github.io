# 🚀 Quick Setup Guide - UG Free Net

## For Users (Non-Developers)

### Getting the APK

**Option 1: Download Pre-built APK**
1. Get the APK from trusted source (Telegram group, trusted friend)
2. File will be named `ug_free_net-release.apk` or similar
3. Size: ~40-60 MB

**Option 2: Build from Source (if you trust the code)**
1. Install Android Studio
2. Install Flutter SDK (https://flutter.dev)
3. Clone this repo
4. Run `flutter build apk --release`
5. APK in `build/app/outputs/flutter-apk/`

### Installing the App

1. **Enable Unknown Sources:**
   - Settings → Security → Unknown Sources → Enable
   - Or Settings → Apps → Special Access → Install Unknown Apps → Allow

2. **Install APK:**
   - Tap downloaded APK file
   - Tap "Install"
   - Wait for installation
   - Tap "Open"

3. **Grant Permissions:**
   - When prompted, allow VPN permission
   - Allow notification permission (for connection status)

### First Use

1. **Get a Config:**
   - Join Telegram: "Uganda Free Internet 2026"
   - Copy a `vless://...` or `vmess://...` link
   - Or get config details from group

2. **Add to App:**
   
   **Method A: Quick Paste**
   - Copy config link
   - Open app
   - Tap "Quick Paste Config"
   - Tap "Connect" when prompted
   
   **Method B: Manual Entry**
   - Tap "Configs" button
   - Tap "Manual" tab
   - Fill in server details
   - Tap "Save Config"
   - Tap config → "Connect"

3. **Check Connection:**
   - Wait for green "Connected" status
   - Check upload/download speed
   - Test by opening browser

4. **If It Fails:**
   - Tap logs icon (top right)
   - Read error message
   - Try different config or SNI

---

## For Developers

### Development Setup

```bash
# Clone repo
git clone <repo-url>
cd ug_free_net

# Install dependencies
flutter pub get

# Generate JSON serialization code
flutter pub run build_runner build --delete-conflicting-outputs

# Run on connected device
flutter run --debug

# Hot reload enabled - edit code and save
# App updates instantly
```

### Project Dependencies

Key packages:
- `flutter_v2ray_client ^3.1.0` - V2Ray core
- `flutter_riverpod ^2.5.1` - State management
- `flutter_secure_storage ^9.2.2` - Secure config storage
- `uuid ^4.5.0` - UUID generation

### Building for Release

```bash
# Universal APK (largest file, works everywhere)
flutter build apk --release

# Split APKs (smaller files, device-specific)
flutter build apk --release --split-per-abi

# Output: build/app/outputs/flutter-apk/
# - app-release.apk (universal)
# - app-armeabi-v7a-release.apk (32-bit ARM)
# - app-arm64-v8a-release.apk (64-bit ARM)
# - app-x86_64-release.apk (x86)
```

### Testing

```bash
# Run tests (if any)
flutter test

# Check for issues
flutter analyze

# Format code
flutter format lib/

# Check dependencies
flutter pub outdated
```

### Code Structure

**Adding a new feature:**

1. **New model?** → Add to `lib/models/`
2. **New service?** → Add to `lib/services/`
3. **New screen?** → Add to `lib/screens/`
4. **New state?** → Add provider to `lib/providers/`

**Riverpod state pattern:**
```dart
// Provider
final myProvider = Provider<MyService>((ref) => MyService());

// StateProvider (simple state)
final countProvider = StateProvider<int>((ref) => 0);

// FutureProvider (async data)
final dataProvider = FutureProvider<Data>((ref) async {
  return await fetchData();
});

// Using in widget
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataProvider);
    return data.when(
      data: (value) => Text(value),
      loading: () => CircularProgressIndicator(),
      error: (err, _) => Text('Error: $err'),
    );
  }
}
```

### Debugging

**Android Logcat (full logs):**
```bash
flutter logs
# or
adb logcat | grep flutter
```

**V2Ray logs (in-app):**
- Tap logs icon in app
- Look for errors during connection
- Common patterns:
  - `handshake failed` = bad config
  - `timeout` = dead server
  - `TLS error` = wrong SNI/fp

**Debug mode:**
```bash
flutter run --debug
# Enables hot reload, detailed logs, performance overlay
```

---

## Config Examples

### Example 1: VLESS + REALITY (Best for MTN)

**Share Link Format:**
```
vless://UUID@SERVER:443?encryption=none&security=reality&sni=mtn.co.ug&fp=chrome&pbk=PUBLIC_KEY&sid=SHORT_ID&spx=/&flow=xtls-rprx-vision#UG_MTN_REALITY
```

**Manual Config:**
```
Protocol: vless
Address: your-server.com
Port: 443
UUID: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Security: reality
SNI: mtn.co.ug
Fingerprint: chrome
Public Key: <44-char base64 string>
Short ID: 0123456789abcdef
Spider X: /
Flow: xtls-rprx-vision
```

### Example 2: VMess + WS + TLS (Best for Airtel)

**Share Link Format:**
```
vmess://BASE64_ENCODED_JSON
```

**Decoded JSON:**
```json
{
  "v": "2",
  "ps": "UG Airtel VMess",
  "add": "your-server.com",
  "port": "443",
  "id": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
  "aid": "0",
  "scy": "auto",
  "net": "ws",
  "type": "none",
  "host": "airtel.ug",
  "path": "/websocket",
  "tls": "tls",
  "sni": "airtel.ug",
  "alpn": ""
}
```

**Manual Config:**
```
Protocol: vmess
Address: your-server.com
Port: 443
UUID: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Security: tls
SNI: airtel.ug
WebSocket Path: /websocket
WebSocket Host: airtel.ug
Fingerprint: firefox
```

### Example 3: Simple VLESS (No REALITY)

**For testing or non-UG servers:**
```
Protocol: vless
Address: your-server.com
Port: 443
UUID: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Security: tls (or none for port 80)
SNI: your-server.com
Fingerprint: chrome
```

---

## Common Scenarios

### Scenario 1: Fresh Start
1. Get 3-5 configs from Telegram
2. Import all via Quick Paste
3. Test delay on each
4. Use the fastest one
5. Switch when it dies

### Scenario 2: Config Stopped Working
1. Check logs - look for specific error
2. If "handshake failed":
   - Change SNI (mtn.co.ug → cdn.mtn.co.ug)
   - Or get fresh config
3. If "timeout":
   - Server is down, get new config
4. If still fails:
   - Config is dead, time to update

### Scenario 3: Slow Connection
1. Test delay - if >1000ms, bad server
2. Try different server
3. Check if others are using same config (share = slow)
4. Try off-peak hours
5. Consider getting paid/premium config

### Scenario 4: Want to Share with Friends
1. Build APK: `flutter build apk --release`
2. Share APK file (40-60 MB)
3. Share working configs separately
4. Warn them: configs die, need fresh ones

---

## Tips & Tricks

### For Users
- **Keep 5+ configs saved** - switch instantly when one dies
- **Test at night first** - less congestion
- **Don't share configs publicly** - they die faster
- **Check Telegram daily** - fresh configs posted often
- **Use WiFi to download configs** - save your data
- **Star this repo** - get update notifications

### For Power Users
- **Run your own server** - $5/month VPS, unlimited configs
- **Monitor logs always** - catch issues early
- **Rotate configs** - don't overuse one
- **Use multiple SNIs** - test what works
- **Join private groups** - better configs, less sharing

### For Developers
- **Fork and customize** - add your own features
- **Contribute back** - help the community
- **Test on real devices** - emulators don't show VPN issues
- **Use debug builds** - better error messages
- **Read flutter_v2ray_client docs** - understand the core

---

## Maintenance

### Updating the App

**For users:**
1. Download new APK
2. Install (overwrites old version)
3. Configs are preserved (stored separately)

**For developers:**
```bash
# Update dependencies
flutter pub upgrade

# Check for breaking changes
flutter pub outdated

# Test thoroughly
flutter test

# Build new release
flutter build apk --release
```

### Keeping Configs Fresh

**Manual method:**
1. Check Telegram daily
2. Add new configs
3. Delete dead configs (delay test fails)

**Future improvement idea:**
- Add subscription URL support
- Auto-fetch configs from URL
- Auto-test and remove dead ones

---

## FAQ

**Q: Is this free forever?**
A: The app is free. Configs may be free (from Telegram) or paid. Free configs are shared and die fast.

**Q: Will MTN/Airtel block me?**
A: Unlikely for normal usage. Heavy abuse (100GB+ daily) might trigger investigation.

**Q: Can I use this for banking/sensitive apps?**
A: Not recommended! Server owner can see traffic. Use only HTTPS sites.

**Q: Why does it disconnect randomly?**
A: Config died, server overloaded, or ISP detected pattern. Get fresh config.

**Q: Can I run this on iOS?**
A: Not yet. flutter_v2ray_client is Android-only currently.

**Q: How much data can I use?**
A: No guarantee. Some configs give 1GB, others 100GB. Server limits vary.

**Q: Is this illegal?**
A: Grey area. Violates ToS but not criminal law. Use at your own risk.

---

**Need more help? Join the Telegram community!** 🇺🇬💪

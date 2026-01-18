# 🚀 DEPLOYMENT GUIDE - UG Free Net

## ✅ Everything is Ready! Follow These Steps:

---

## 📦 **OPTION 1: Quick Deploy (Debug APK) - FASTEST**

Use this to test and share immediately **without signing**.

### Step 1: Install Dependencies
```bash
cd ug_free_net
flutter pub get
```

### Step 2: Build Debug APK
```bash
flutter build apk --debug
```

### Step 3: Find Your APK
```
Location: build/app/outputs/flutter-apk/app-debug.apk
Size: ~40-60 MB
```

### Step 4: Test on Your Phone
```bash
adb install build/app/outputs/flutter-apk/app-debug.apk
```

### Step 5: Share APK
Upload `app-debug.apk` to:
- Google Drive
- Dropbox
- Telegram channel
- Direct share via Bluetooth/WhatsApp

**✅ This is READY TO USE right now!**

---

## 🔐 **OPTION 2: Production Deploy (Signed APK) - RECOMMENDED**

For official releases and wider distribution.

### Step 1: Generate Signing Key

**On Windows (Git Bash or PowerShell):**
```bash
cd android
keytool -genkey -v -keystore ug-free-net-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias ug-free-net
```

**On Mac/Linux:**
```bash
cd android
keytool -genkey -v -keystore ug-free-net-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias ug-free-net
```

**Answer prompts:**
- Password: (create a strong password - REMEMBER THIS!)
- Re-enter password
- Name: Your Name
- Organization: UG Free Net
- City: Kampala
- State: Central
- Country: UG
- Type "yes" to confirm

**⚠️ CRITICAL: Save these passwords somewhere safe!**

### Step 2: Create key.properties

Copy the template:
```bash
cp android/key.properties.template android/key.properties
```

Edit `android/key.properties` and fill in YOUR passwords:
```properties
storePassword=YOUR_ACTUAL_PASSWORD_HERE
keyPassword=YOUR_ACTUAL_PASSWORD_HERE
keyAlias=ug-free-net
storeFile=ug-free-net-key.jks
```

### Step 3: Install Dependencies
```bash
flutter pub get
```

### Step 4: Build Release APK
```bash
flutter build apk --release
```

### Step 5: Find Signed APK
```
Location: build/app/outputs/flutter-apk/app-release.apk
Size: ~35-50 MB (smaller than debug)
```

### Step 6: Test Signed APK
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Step 7: Distribute
Upload `app-release.apk` - this is your official production build!

**✅ This APK is production-ready and properly signed!**

---

## 🎨 **OPTION 3: Custom App Icon (Optional)**

The app already has a basic icon, but you can customize it:

### Method A: Use Provided Icon
The app includes a purple shield icon at `assets/icon.svg`

Generate icons:
```bash
flutter pub run flutter_launcher_icons
```

### Method B: Create Your Own Icon

1. **Design a 512x512 PNG icon**
   - Use Canva, Figma, or Photoshop
   - Save as `assets/icon.png`

2. **Update pubspec.yaml:**
   ```yaml
   flutter_launcher_icons:
     android: true
     image_path: "assets/icon.png"
     adaptive_icon_background: "#667eea"
     adaptive_icon_foreground: "assets/icon.png"
   ```

3. **Generate:**
   ```bash
   flutter pub run flutter_launcher_icons
   ```

4. **Rebuild:**
   ```bash
   flutter build apk --release
   ```

---

## 📱 **Testing Checklist**

Before distributing, test these on real device:

### Basic Functionality
- [ ] App installs without errors
- [ ] App opens (no crash on launch)
- [ ] UI displays correctly (dark theme)
- [ ] Can navigate between screens (Home, Configs, Logs)
- [ ] Floating button works

### VPN Functionality
- [ ] VPN permission dialog appears
- [ ] Can grant VPN permission
- [ ] Can paste vless:// or vmess:// link
- [ ] Config saves successfully
- [ ] Config appears in saved list
- [ ] Can select a config
- [ ] CONNECT button works
- [ ] Status changes to "Connecting..."
- [ ] Status changes to "Connected" (with real config)
- [ ] Speed indicators show (upload/download)
- [ ] Data usage updates
- [ ] Duration timer counts up
- [ ] Notification shows in status bar
- [ ] Internet actually works through VPN
- [ ] Can open websites
- [ ] DISCONNECT button works
- [ ] Status returns to "Disconnected"
- [ ] Notification disappears

### Config Management
- [ ] Can save multiple configs
- [ ] Can test delay (ping)
- [ ] Can edit configs
- [ ] Can delete configs
- [ ] Can switch between configs

### Logs
- [ ] Logs screen opens
- [ ] Logs display connection attempts
- [ ] Errors show in red
- [ ] Can search logs
- [ ] Can clear logs
- [ ] Can copy logs

### Edge Cases
- [ ] App survives phone restart (doesn't crash)
- [ ] App works after disconnect/reconnect
- [ ] Handles invalid configs gracefully (shows error)
- [ ] Handles no internet gracefully
- [ ] Multiple connects/disconnects work

**If all checkboxes pass, you're READY TO DEPLOY! 🎉**

---

## 📤 **Distribution Methods**

### Method 1: Telegram Channel (Best for Uganda)
```
1. Create Telegram channel: "UG Free Net Official"
2. Post APK as file
3. Share channel link in groups
4. Users download directly from Telegram
```

### Method 2: Google Drive / Dropbox
```
1. Upload APK to cloud storage
2. Set sharing to "Anyone with link"
3. Copy shareable link
4. Share in WhatsApp groups, Facebook, Telegram
```

### Method 3: Direct Sharing
```
1. Connect two phones via Bluetooth
2. Send APK file directly
3. Or use ShareIt, Xender, etc.
```

### Method 4: GitHub Releases (For Developers)
```
1. Create GitHub repository
2. Upload APK to Releases section
3. Users download from GitHub
4. Good for version tracking
```

**❌ DO NOT use Google Play Store**
- VPN bypass apps violate Play policies
- Will get banned
- Not worth the $25 fee

---

## 🔄 **Updating the App**

When you make changes:

### Step 1: Update Version
Edit `pubspec.yaml`:
```yaml
version: 1.0.1+2  # Increment this
```

Edit `android/app/build.gradle`:
```gradle
versionCode 2        # Increment this
versionName "1.0.1"  # Match pubspec
```

### Step 2: Rebuild
```bash
flutter build apk --release
```

### Step 3: Rename APK
```bash
# Make it clear which version
cp build/app/outputs/flutter-apk/app-release.apk ug-free-net-v1.0.1.apk
```

### Step 4: Distribute New Version
Upload with clear version number in filename.

---

## 🔒 **Security Best Practices**

### Protect Your Signing Key
- ✅ **NEVER** commit `key.properties` to GitHub
- ✅ **NEVER** commit `.jks` files to GitHub
- ✅ Store keystore in safe location (backup to encrypted drive)
- ✅ If you lose the keystore, you can't update the app!

### .gitignore Check
The project includes `.gitignore` that protects:
- `android/key.properties`
- `android/*.jks`
- Other sensitive files

**Before pushing to GitHub, verify:**
```bash
git status
# Should NOT show key.properties or .jks files
```

---

## 📊 **APK Size Expectations**

### Debug APK
- Size: 40-60 MB
- Contains debug symbols
- Slightly slower performance
- Easier to debug errors

### Release APK
- Size: 35-50 MB
- Optimized and compressed
- Faster performance
- Smaller download

### Split APKs (Optional)
Instead of universal APK, you can build architecture-specific APKs:

```bash
flutter build apk --release --split-per-abi
```

Creates 3 smaller APKs:
- `app-armeabi-v7a-release.apk` (~18 MB) - 32-bit ARM (older phones)
- `app-arm64-v8a-release.apk` (~20 MB) - 64-bit ARM (most phones)
- `app-x86_64-release.apk` (~22 MB) - x86 (emulators, rare devices)

Users download only the one for their device = smaller download!

---

## 🐛 **Troubleshooting Build Issues**

### Error: "Signing config not found"
**Fix:** Create `android/key.properties` file with your passwords

### Error: "Flutter SDK not found"
**Fix:** 
```bash
flutter doctor
# Fix any issues it reports
```

### Error: "Gradle build failed"
**Fix:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk --release
```

### Error: "ABI mismatch"
**Fix:** Already configured in build.gradle, but verify:
```gradle
splits {
    abi {
        enable true
        include "x86_64", "armeabi-v7a", "arm64-v8a"
    }
}
```

### Error: "Permission denied"
**Fix:** APK needs storage permission during install:
- Settings → Apps → Install Unknown Apps → Allow

---

## ✅ **Final Pre-Deploy Checklist**

Before you share with users:

- [ ] Tested on at least 2 different Android devices
- [ ] Tested with real V2Ray config (actually connects)
- [ ] Verified internet works through VPN
- [ ] All screens accessible without crash
- [ ] App icon displays correctly
- [ ] Warnings/disclaimers are visible
- [ ] Version number is correct
- [ ] APK filename is descriptive (e.g., ug-free-net-v1.0.0.apk)
- [ ] Signing key backed up safely
- [ ] key.properties NOT in GitHub
- [ ] README updated with download link
- [ ] Support channel/group created (for user questions)

---

## 🎉 **You're Ready to Deploy!**

Choose your path:

**For Quick Testing:**
```bash
flutter build apk --debug
# Share app-debug.apk
```

**For Production:**
```bash
# Set up signing (one-time)
# Then:
flutter build apk --release
# Share app-release.apk
```

**🇺🇬 Tusimye! Your app is ready for Uganda! 💪**

---

## 📞 **Support**

If users have issues:
1. Create Telegram support group
2. Collect crash reports
3. Update and release new version
4. Iterate based on feedback

**Good luck with your deployment! 🚀**

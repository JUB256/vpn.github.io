# Example V2Ray Configurations for Uganda

This file contains example configurations for different protocols and scenarios. These are templates - you need to replace placeholder values with real server details.

---

## VLESS + REALITY (Recommended for MTN Uganda 2026)

### Share Link Format
```
vless://YOUR_UUID@your-server.com:443?encryption=none&security=reality&sni=mtn.co.ug&fp=chrome&pbk=YOUR_PUBLIC_KEY&sid=YOUR_SHORT_ID&spx=/&flow=xtls-rprx-vision#UG_MTN_REALITY
```

### Full JSON Config (What the app generates)
```json
{
  "log": {
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "tag": "socks-in",
      "protocol": "socks",
      "listen": "127.0.0.1",
      "port": 10808,
      "settings": {
        "auth": "noauth",
        "udp": true,
        "ip": "127.0.0.1"
      }
    },
    {
      "tag": "http-in",
      "protocol": "http",
      "listen": "127.0.0.1",
      "port": 10809
    }
  ],
  "outbounds": [
    {
      "protocol": "vless",
      "settings": {
        "vnext": [
          {
            "address": "your-server.com",
            "port": 443,
            "users": [
              {
                "id": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
                "encryption": "none",
                "flow": "xtls-rprx-vision"
              }
            ]
          }
        ]
      },
      "streamSettings": {
        "network": "tcp",
        "security": "reality",
        "realitySettings": {
          "serverName": "mtn.co.ug",
          "fingerprint": "chrome",
          "publicKey": "YOUR_44_CHAR_BASE64_PUBLIC_KEY_HERE",
          "shortId": "0123456789abcdef",
          "spiderX": "/"
        }
      }
    },
    {
      "protocol": "freedom",
      "tag": "direct"
    }
  ],
  "dns": {
    "servers": ["1.1.1.1", "8.8.8.8"]
  },
  "routing": {
    "domainStrategy": "AsIs",
    "rules": [
      {
        "type": "field",
        "ip": ["geoip:private"],
        "outboundTag": "direct"
      }
    ]
  }
}
```

### Manual Config Fields (What you enter in the app)
```
Remark: UG MTN REALITY Jan 2026
Protocol: vless
Address: your-server.com
Port: 443
UUID: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Security: reality
SNI: mtn.co.ug
Fingerprint: chrome
Public Key: <Get from your server admin - 44 chars base64>
Short ID: 0123456789abcdef  (Get from server admin - 0-16 hex chars)
Spider X: /
Flow: xtls-rprx-vision
Allow Insecure: false
```

---

## VMess + WebSocket + TLS (Good for Airtel Uganda)

### Share Link Format (Base64 encoded JSON)
```
vmess://eyJ2IjoiMiIsInBzIjoiVUcgQWlydGVsIFZNZXNzIiwiYWRkIjoieW91ci1zZXJ2ZXIuY29tIiwicG9ydCI6IjQ0MyIsImlkIjoieHh4eHh4eHgteHh4eC14eHh4LXh4eHgteHh4eHh4eHh4eHh4IiwiYWlkIjoiMCIsInNjeSI6ImF1dG8iLCJuZXQiOiJ3cyIsInR5cGUiOiJub25lIiwiaG9zdCI6ImFpcnRlbC51ZyIsInBhdGgiOiIvd2Vic29ja2V0IiwidGxzIjoidGxzIiwic25pIjoiYWlydGVsLnVnIiwiYWxwbiI6IiJ9
```

### Decoded JSON (what the base64 contains)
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

### Full V2Ray JSON Config
```json
{
  "log": {
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "tag": "socks-in",
      "protocol": "socks",
      "listen": "127.0.0.1",
      "port": 10808,
      "settings": {
        "auth": "noauth",
        "udp": true,
        "ip": "127.0.0.1"
      }
    },
    {
      "tag": "http-in",
      "protocol": "http",
      "listen": "127.0.0.1",
      "port": 10809
    }
  ],
  "outbounds": [
    {
      "protocol": "vmess",
      "settings": {
        "vnext": [
          {
            "address": "your-server.com",
            "port": 443,
            "users": [
              {
                "id": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
                "encryption": "auto"
              }
            ]
          }
        ]
      },
      "streamSettings": {
        "network": "ws",
        "security": "tls",
        "wsSettings": {
          "path": "/websocket",
          "headers": {
            "Host": "airtel.ug"
          }
        },
        "tlsSettings": {
          "serverName": "airtel.ug",
          "fingerprint": "firefox",
          "allowInsecure": false
        }
      }
    },
    {
      "protocol": "freedom",
      "tag": "direct"
    }
  ],
  "dns": {
    "servers": ["1.1.1.1", "8.8.8.8"]
  },
  "routing": {
    "domainStrategy": "AsIs",
    "rules": [
      {
        "type": "field",
        "ip": ["geoip:private"],
        "outboundTag": "direct"
      }
    ]
  }
}
```

### Manual Config Fields
```
Remark: UG Airtel VMess WS
Protocol: vmess
Address: your-server.com
Port: 443
UUID: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Security: tls
SNI: airtel.ug
Fingerprint: firefox
WebSocket Path: /websocket
WebSocket Host: airtel.ug
Allow Insecure: false
```

---

## VLESS + TLS (Simple, no REALITY)

### Share Link Format
```
vless://YOUR_UUID@your-server.com:443?encryption=none&security=tls&sni=your-server.com&fp=chrome#UG_Simple_VLESS
```

### Manual Config Fields
```
Remark: Simple VLESS TLS
Protocol: vless
Address: your-server.com
Port: 443
UUID: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Security: tls
SNI: your-server.com
Fingerprint: chrome
Allow Insecure: false
```

---

## Common SNI (Bug Host) Variations for Uganda

### MTN Uganda - January 2026
```
mtn.co.ug                 ← Primary domain
www.mtn.co.ug            ← WWW subdomain
cdn.mtn.co.ug            ← CDN (may work)
api.mtn.co.ug            ← API endpoint (sometimes unpatched)
m.mtn.co.ug              ← Mobile site
static.mtn.co.ug         ← Static assets
support.mtn.co.ug        ← Support portal
```

### Airtel Uganda - January 2026
```
airtel.ug                 ← Primary domain
www.airtel.ug            ← WWW subdomain
api.airtel.ug            ← API endpoint
my.airtel.ug             ← Customer portal
selfcare.airtel.ug       ← Self-service
```

### CloudFlare (Universal - Sometimes Works)
```
cloudflare.com
www.cloudflare.com
one.one.one.one          ← Their DNS service
1.1.1.1                  ← IP (rarely works as SNI)
```

### Fallback Options (Lower Success Rate)
```
facebook.com
www.facebook.com
google.com
www.google.com
youtube.com              ← Heavy monitoring, risky
```

---

## Testing Checklist

When you get a new config, test in this order:

1. **Parse the config** - Does it load without errors?
2. **Test delay** - Is ping <800ms? (Good = <300ms)
3. **Connect** - Does it connect within 30 seconds?
4. **Check logs** - Any "handshake failed" or TLS errors?
5. **Test browsing** - Can you open google.com?
6. **Test speed** - Is download >1 Mbps?
7. **Save if good** - Save to your config list

**If any step fails:**
- Check logs for specific error
- Try different SNI from list above
- Try different fingerprint (chrome → firefox)
- If still fails, config is probably dead

---

## How to Generate Your Own Server Config

### Option 1: Use Xray Config Generator
1. Go to: https://xtls.github.io/config/
2. Select "REALITY" or "TLS"
3. Fill in your server details
4. Generate config
5. Copy client config to app

### Option 2: Xray Reality Script (Server-side)
```bash
# On your VPS (Ubuntu 22.04+)
sudo bash -c "$(curl -L https://github.com/sajjadium/xray-reality/raw/main/reality.sh)"

# Follow prompts:
# - Choose VLESS + REALITY
# - SNI: mtn.co.ug (or your choice)
# - Port: 443
# - Generate UUID automatically

# Script outputs:
# - Public Key (pbk)
# - Private Key (keep secret!)
# - Short ID (sid)
# - Full share link

# Copy share link, paste in app!
```

### Option 3: Manual Xray Config (Advanced)
Create `/usr/local/etc/xray/config.json`:
```json
{
  "log": {
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "port": 443,
      "protocol": "vless",
      "settings": {
        "clients": [
          {
            "id": "YOUR_UUID_HERE",
            "flow": "xtls-rprx-vision"
          }
        ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "tcp",
        "security": "reality",
        "realitySettings": {
          "dest": "www.microsoft.com:443",
          "serverNames": ["mtn.co.ug"],
          "privateKey": "YOUR_PRIVATE_KEY",
          "shortIds": ["0123456789abcdef"]
        }
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom",
      "tag": "direct"
    }
  ]
}
```

Then run:
```bash
sudo systemctl restart xray
sudo systemctl status xray  # Check if running
```

---

## Troubleshooting Specific Errors

### Error: "TLS handshake timeout"
**Cause:** Wrong SNI or server unreachable
**Fix:**
1. Try different SNI from bug host list
2. Check if server IP is blocked
3. Test on WiFi first (not MTN/Airtel)

### Error: "REALITY verification failed"
**Cause:** Wrong public key or short ID
**Fix:**
1. Get fresh public key from server admin
2. Verify short ID is correct hex string
3. Ensure server is running Xray 1.8+

### Error: "WebSocket dial error"
**Cause:** Wrong WebSocket path or host
**Fix:**
1. Check path exactly matches server (case-sensitive)
2. Verify host header matches SNI
3. Try different path: /ray, /ws, /api

### Error: "Connection refused"
**Cause:** Server down or port blocked
**Fix:**
1. Test server on different network (WiFi)
2. Check if port 443 is open (telnet your-server.com 443)
3. Server might be dead - get new config

---

## Best Practices for Config Management

1. **Organize by network:**
   - MTN configs: Use "MTN" prefix in remark
   - Airtel configs: Use "Airtel" prefix
   - Example: "MTN REALITY Jan 15" or "Airtel VMess WS"

2. **Track dates:**
   - Add date to remark: "UG Server 1 - Jan 18 2026"
   - Helps you know which configs are fresh

3. **Test regularly:**
   - Test delay every 2-3 days
   - Delete configs with >2000ms delay
   - Keep only 10-15 best configs

4. **Backup:**
   - Export working configs (future feature)
   - Share with trusted friends only
   - Don't post publicly!

5. **Security:**
   - Never share your UUID publicly
   - Don't screenshot full config
   - Use different UUIDs for different servers

---

## Where to Get Fresh Configs Daily

### Telegram (Best)
Search these exact terms:
- "Uganda Free Internet 2026"
- "MTN VLESS REALITY"
- "Airtel Uganda VPN"
- "UG Free Browsing Tricks"

Join 5+ channels, check daily at 8am & 8pm (peak posting times)

### Facebook Groups
- "Uganda Free Internet Hub"
- "MTN UG Free Net 2026"
- Search: "free browsing uganda"

### Twitter/X
Hashtags:
- #UgandaFreeInternet
- #MTNUganda
- #FreeNet2026

### Paid Sources (More Reliable)
- Private Telegram channels: 10k-50k UGX/month
- Config sellers: 5k-20k UGX per config
- VPS rental: $5/month unlimited configs (DIY)

**Verify seller reputation before paying!**

---

**Remember:** Configs are like milk - they expire! Stay fresh, get updates daily! 🥛🇺🇬

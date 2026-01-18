# Uganda Free Net - Project Structure

```
lib/
├── main.dart                           # App entry point
├── models/
│   ├── server_config.dart             # V2Ray server config model
│   └── connection_status.dart         # Connection status model
├── providers/
│   ├── vpn_provider.dart              # Main VPN state provider (Riverpod)
│   └── config_provider.dart           # Config storage provider
├── services/
│   ├── v2ray_service.dart             # V2Ray core service wrapper
│   ├── config_parser.dart             # Parse vless:// vmess:// links
│   └── storage_service.dart           # Secure storage for configs
├── screens/
│   ├── home_screen.dart               # Main connect/disconnect UI
│   ├── config_screen.dart             # Add/edit/test configs
│   └── logs_screen.dart               # V2Ray logs viewer
├── widgets/
│   ├── connection_button.dart         # Big connect/disconnect button
│   ├── status_card.dart               # Real-time status display
│   ├── config_form.dart               # Manual config fields
│   └── config_list_item.dart          # Saved config item
└── utils/
    ├── constants.dart                 # App constants, common SNIs
    └── validators.dart                # Input validators
```

## Key Files Breakdown

### Services Layer
- **v2ray_service.dart**: Wraps flutter_v2ray_client API, handles init/connect/disconnect/logs
- **config_parser.dart**: Parses vless:// and vmess:// share links, validates configs
- **storage_service.dart**: Encrypts and stores configs using flutter_secure_storage

### Providers (Riverpod)
- **vpn_provider.dart**: Main state - connection status, speed, data usage, errors
- **config_provider.dart**: Manages saved configs list, active config

### Screens
- **home_screen.dart**: Connect button + real-time status + quick paste
- **config_screen.dart**: Full manual config form + saved configs list + ping test
- **logs_screen.dart**: V2Ray logs with search/clear (crucial for debugging)

### Models
- **server_config.dart**: Typed model for VLESS/VMess config with REALITY support
- **connection_status.dart**: Status model with state, speed, duration, data

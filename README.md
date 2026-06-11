# Codex Quota Menu

macOS 15.5+ menu bar + Touch Bar app for monitoring Codex API rate limits.

## Features

- **Menu Bar Icon**: Shows weekly quota remaining percentage
- **Touch Bar**: Two-row segmented progress bars for 5-hour and weekly quotas
- **Auto-refresh**: Updates every 1 minute via JSON-RPC to local Codex app-server
- **Dark mode**: Native dark appearance optimized for macOS 15.5
- **Reset countdown**: Shows time until next quota reset

## Requirements

- macOS 15.5 or later
- Codex.app installed at `/Applications/Codex.app`
- Touch Bar hardware (MacBook Pro 2016+)

## Build & Run

```bash
swift build -c release
./.build/release/codex-quota-menu
```

Or build as standalone app:

```bash
swift build -c release
# Create app bundle manually or use Xcode project
```

## Architecture

- **AppDelegate.swift**: Entry point, manages app lifecycle and refresh timer
- **CodexClient.swift**: JSON-RPC communication with Codex app-server via stdio
- **QuotaModel.swift**: Data structure and formatting utilities
- **MenuBarController.swift**: Menu bar icon and menu management
- **TouchBarController.swift**: Touch Bar UI components
- **ProgressBarView.swift**: Custom progress bar rendering (green/yellow/red)
- **Utilities.swift**: Formatting helpers

## JSON-RPC Protocol

Request:
```json
{"jsonrpc":"2.0","method":"account/rateLimits/read","params":{},"id":1}
```

Response:
```json
{
  "jsonrpc": "2.0",
  "result": {
    "fiveHourly": {"limit": 1000, "usage": 250, "resetTime": "2026-..."},
    "weekly": {"limit": 5000, "usage": 1500, "resetTime": "2026-..."}
  },
  "id": 1
}
```

## License

MIT

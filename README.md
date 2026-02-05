# RegioTV

A native tvOS application for streaming regional Belgian television channels on Apple TV.

## Features

- **8 Regional Channels**: Stream AVS, ATV, Focus, Ring, RobTV, TVL, TVO, and WTV
- **Pin Favorites**: Long-press any channel to pin it to the top of your list
- **Top Shelf Integration**: Quick access to channels from the Apple TV home screen
- **Deep Linking**: Launch channels directly via `regiotv://channel?name=ChannelName`

## Channels

| Channel | Region |
|---------|--------|
| AVS | Aalst |
| ATV | Antwerpen |
| Focus | Mechelen |
| Ring | Halle-Vilvoorde |
| RobTV | Roeselare |
| TVL | Limburg |
| TVO | Oost-Vlaanderen |
| WTV | West-Vlaanderen |

## Requirements

- tvOS 17.0+
- Xcode 15+

## Building

Open `RegioTV.xcodeproj` in Xcode and build for Apple TV or the tvOS Simulator.

```bash
xcodebuild -project RegioTV.xcodeproj -scheme RegioTV -destination 'platform=tvOS Simulator,name=Apple TV'
```

## Tech Stack

- SwiftUI
- SwiftData
- AVKit

## License

MIT

# Bananzee — My Picture Book (iOS)

A SwiftUI iOS prototype. Checkpoint 1 adds the pencil-and-paper art pass: rough gray strokes, sketchy double lines, paper grain, lined paper, and additional stick figures. Checkpoint 2 adds six reusable stamps: Mary, wise man, cat, mouse, flower, and crown. Choose a stamp in the toolbar and tap the page to place it.

## Open in Xcode

1. Open `Bananzee.xcodeproj` in Xcode 15 or later.
2. Select an iPhone simulator and press Run.

The app requires iOS 16 or later.

## Stamp assets

- `art/stamps/` — editable SVG sources
- `Assets.xcassets` in the app folder — iOS PNG imagesets
- Regenerate everything with `python3 scripts/generate_stamps.py` (standard library only).

## Source

- `Bananzee/BananzeeApp.swift` — app entry point
- `Bananzee/ContentView.swift` — main screen
- `Bananzee/PencilPaperCanvas.swift` — drawing surface and sample figures
- `Bananzee/PencilShapes.swift` — rough pencil geometry and paper texture

The browser prototype in `index.html` is not part of the iOS target.

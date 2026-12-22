# touchlock.koplugin

<p align="center">
  <a href="https://github.com/Craftwork2720/touchlock.koplugin/releases/latest/download/touchlock.koplugin.zip"><img src="https://img.shields.io/badge/Download-touchlock.koplugin.zip-B45309?style=for-the-badge&logo=github&logoColor=white&labelColor=1f2328" alt="Download touchlock.koplugin.zip"></a>
</p>

A **swipe-only mode** for KOReader. When it is on, only two things work in the reader: swiping to turn pages and the gesture that turns it off.

## Installation

1. Download `touchlock.koplugin.zip` from the latest release and extract it.
2. Copy the `touchlock.koplugin` folder into `koreader/plugins/`.
3. Restart KOReader.

## Usage

The default toggle gesture is a down-up swipe (↓↑). Each toggle shows a short notification with a lock icon.

While locked:

| Gesture | Result |
|---|---|
| Left/right swipe | Turns the page |
| Toggle gesture | Unlocks |
| Taps, long-press, pinch | Ignored |
| Vertical and diagonal swipes | Ignored (no menus, light or refresh) |

- Only the reader is locked. Menus, dialogs and dictionary popups work as usual.
- The lock stays on after sleep and is off after a restart.

## Custom gesture

1. With a book open, go to **Taps and gestures → Gestures in reader**.
2. Pick a gesture, e.g. a corner tap, two-finger tap or multiswipe.
3. In the **Reader** section, tick **Touch lock: toggle**.

The new gesture replaces ↓↑. To restore the default, untick the option.

## Support

<p align="center">
  If you find the plugin useful, you can support it on Ko-fi:
  <br><br>
  <a href="https://ko-fi.com/Y8Y01JS8SV" target="_blank"><img height="36" src="https://storage.ko-fi.com/cdn/kofi6.png?v=6" alt="Buy Me a Coffee at ko-fi.com"></a>
</p>

## License

AGPL-3.0, the same as KOReader. See [LICENSE](LICENSE).

The `lock` and `lock-open` icons are from [Lucide](https://lucide.dev) (ISC). See [LICENSE-lucide.txt](touchlock.koplugin/icons/LICENSE-lucide.txt).

#### My [User Patches](https://github.com/Craftwork2720/koreader-patches) for KOReader. ❤️
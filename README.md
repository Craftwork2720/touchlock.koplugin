# touchlock.koplugin

<p align="center">
  <a href="https://github.com/Craftwork2720/touchlock.koplugin/releases/latest/download/touchlock.koplugin.zip"><img src="https://img.shields.io/badge/Download-touchlock.koplugin.zip-B45309?style=for-the-badge&logo=github&logoColor=white&labelColor=1f2328" alt="Download touchlock.koplugin.zip"></a>
</p>

TouchLock is a plugin for KOReader that adds a **swipe-only mode**: it blocks all gestures except the page-turn swipe, so you can hold the reader comfortably without accidentally tapping the screen. By default, the mode is toggled with the down-up stroke (↓↑); you can assign your own gesture to replace it in **Taps and gestures**.

**Contents:** [Installation](#installation) · [How it works](#how-it-works) · [Changing the gesture](#changing-the-gesture)

## Installation

1. Download `touchlock.koplugin.zip` from the latest release and extract it.
2. Copy the `touchlock.koplugin` folder into `koreader/plugins/`.
3. Restart KOReader.

## How it works

When TouchLock is on, only these gestures work in the reader:

| Gesture | What happens |
|---|---|
| Toggle gesture (default ↓↑) | Locks / unlocks TouchLock |
| Left/right swipe | Turns the page |
| Everything else | Ignored — taps, long-press (text selection), pinch, vertical and diagonal swipes (menus, light, refresh…) |

The toggle gesture always works, even while locked. Menus, dialogs, dictionaries and other popups are never filtered — TouchLock only applies while the reader itself is on top. Every toggle shows a short toast with a lock icon.

TouchLock starts unlocked after every restart, and it stays as it was across wake from sleep.

## Changing the gesture

You can use **any gesture you like** instead of the standard ↓↑. Bind it in KOReader's gestures menu:

1. While a book is open, go to **Taps and gestures → Gestures in reader**.
2. Pick a gesture, such as **Tap corner → Top left**, **Two-finger tap** or a **Multiswipe**.
3. In the **Reader** section, tick **Touch lock: toggle**.

Once you bind your own gesture, the default ↓↑ stops working. Untick **Touch lock: toggle** to bring it back.

## Support

<br>

<p align="center">
  If you find the plugin useful, you can buy me a coffee:
  <br><br>
  <a href="https://ko-fi.com/Y8Y01JS8SV" target="_blank"><img height="36" src="https://storage.ko-fi.com/cdn/kofi6.png?v=6" alt="Buy Me a Coffee at ko-fi.com"></a>
</p>

## License

AGPL-3.0, the same as KOReader. See [LICENSE](LICENSE).

The lock icons are `lock` and `lock-open` from [Lucide](https://lucide.dev) (ISC license). See [touchlock.koplugin/icons/LICENSE-lucide.txt](touchlock.koplugin/icons/LICENSE-lucide.txt).

#### My [User Patches](https://github.com/Craftwork2720/koreader-patches) for KOReader. ❤️


# EdgePad

**[Download EdgePad v1.4 for Mac (.dmg)](https://github.com/ayushgautam7t7/EdgePad/releases/download/v1.4/EdgePad-1.4-universal.dmg)** · [Release notes and SHA-256 checksum](https://github.com/ayushgautam7t7/EdgePad/releases/tag/v1.4)

Hold **either Command key (⌘)** to turn your Mac trackpad into brightness, volume, and playback controls. EdgePad shows a map of the controls and holds the pointer still. Release Command to return to normal tracking.

| One-finger gesture while holding ⌘ | Action |
| --- | --- |
| Slide up or down along the left edge | Raise or lower screen brightness |
| Slide up or down along the right edge | Raise or lower volume |
| Tap the top-left third | Previous track |
| Tap the top-center third | Play or pause |
| Tap the top-right third | Next track |

## Install from the DMG

The universal app targets macOS 13 or later on Apple silicon and Intel Macs. Testing was on Apple silicon. Intel hardware and older macOS versions are unverified.

1. Quit any older copy of EdgePad. Open the downloaded DMG and drag **EdgePad** into **Applications**.
2. Eject the disk image and open **EdgePad** from Applications.
3. Click **Allow Accessibility**. In **System Settings → Privacy & Security**, enable EdgePad under **Accessibility** or **Device Control and Data Access**. If needed, click **+** and select the app in Applications.
4. [Try the controls](#try-it). You can reopen settings from the menu bar icon.

**First launch:** EdgePad is locally signed and has not been notarized by Apple. macOS may block it. Check the download against the release checksum and review [Apple’s guidance](https://support.apple.com/en-us/102445) before deciding whether to open it.

## Install from source

You need a Mac with a trackpad, Apple’s Command Line Tools, and Python 3. The app has been tested on an Apple silicon Mac with a built-in trackpad running macOS 27.2.1. Other hardware and macOS versions are unverified.

1. Open **Terminal**. If you don’t have Apple’s developer tools, run the following command and let the installer finish.

   ```sh
   xcode-select --install
   ```

2. Check that Python 3 is available, then download and build EdgePad.

   ```sh
   python3 --version
   git clone https://github.com/ayushgautam7t7/EdgePad.git
   cd EdgePad
   sh Source/build.sh
   open .
   ```

3. In the Finder window that opens, drag **EdgePad.app** into **Applications**. Launch it from Applications. The build script signs the app locally. This repository distributes source code and does not include a notarized installer.
4. Click **Allow Accessibility** in EdgePad. In **System Settings → Privacy & Security**, look for **Accessibility** or **Device Control and Data Access**. Enable EdgePad and authenticate if prompted. If it’s missing, click **+** and select the copy in Applications.
5. Return to EdgePad. When the permission notice disappears, check that **Enabled** is on. You can close the settings window and reopen it from the menu bar icon.

## Try it

Turn on **Practice mode** to see gestures without changing playback, brightness, or volume. Pointer locking still works in practice mode.

1. Lift your fingers off the trackpad, then hold left or right **⌘**. A floating map should appear.
2. Place one finger halfway down the right edge and slide up. Look for the volume indicator. Start below the top row so the gesture lands in the volume strip.
3. Lift your finger and release **⌘**. The map should disappear and the pointer should move again.
4. Turn off **Practice mode** to control your Mac.

EdgePad ignores multi-finger gestures. It leaves clicks and scrolling to macOS. While active, it blocks pointer motion and dragging system-wide, including from an external mouse. Choose another activation key if this interferes with Command-drag shortcuts.

## Customize the controls

- **Hold to activate** — Both Command buttons are selected by default. Either one works. Other selected modifiers must be held together. To switch to a single new key, select it first, then deselect the old keys.
- **Edge width** — Move the slider right to make the side strips wider.
- **Step distance** — Move the slider left to change levels with less finger movement.
- **Double-tap for playback** — Require two quick taps in the same top zone.
- **Enabled** — Turn this off to pause EdgePad. Choose **Quit** to exit completely.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| No overlay | Check **Enabled** and the selected keys. Hold the keys before touching the pad. If the app reports no trackpad, reconnect it and relaunch EdgePad. |
| The cursor moves or the app still asks for access | Quit all copies. Remove the old EdgePad entry from the permission list with **−**, add the copy in Applications with **+**, enable it, and reopen the app. A rebuild can invalidate the previous grant. |
| The overlay responds but nothing changes | Turn off Practice mode. Try the equivalent hardware keys. Some external displays and audio devices do not support system brightness or volume controls. For playback, start a media session first. |

### Update or uninstall

For a DMG installation, quit EdgePad and replace it with the copy from the [latest release](https://github.com/ayushgautam7t7/EdgePad/releases/latest). For a source installation, quit EdgePad, run `git pull --ff-only` and `sh Source/build.sh` inside the cloned folder, then replace the app in Applications. Recheck its permission after opening the new build.

To uninstall, quit EdgePad, remove its permission entry, and move EdgePad.app to the Trash.

## Privacy and compatibility

EdgePad uses Accessibility access to suppress pointer movement and send system key events. It processes trackpad contacts and modifier states locally. The app contains no analytics or network client. It stores control preferences in macOS user defaults.

The app relies on Apple’s private `MultitouchSupport` framework for finger positions. A macOS update may change or break this interface.

## Development

Run `sh test.sh` from the repository root to test gesture recognition, activation keys, and pointer-lock decisions. These tests do not move your pointer or send media commands. Check physical gestures separately using Practice mode.

Open [EdgePad.code-workspace](EdgePad.code-workspace) in VS Code and press **⌘⇧B** to build. The application lives in [main.m](Source/main.m). The gesture, keyboard, and trackpad code is in [Gesture.h](Source/Gesture.h), [Hold.h](Source/Hold.h), and [Touch.h](Source/Touch.h).

[Report a bug](https://github.com/ayushgautam7t7/EdgePad/issues) with your macOS version, trackpad model, selected keys, and whether the overlay appeared. Pull requests are welcome.

## License

[MIT](LICENSE) © 2026 Ayush Gautam

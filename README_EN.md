# FKeyStudio

[中文說明](README.md)｜English (this page)

Remap CapsLock, F1–F12, and mouse buttons to the actions you actually use, with a graphical settings window. No scripting needed.

## Features

- **CapsLock, three ways**: tap, double-tap, and hold each do something different (for example: tap to toggle the IME, double-tap for Caps Lock, hold as Ctrl)
- **F1–F12, mouse middle and side buttons**: pick an action for each key from a dropdown list
- **Clipboard history**: Ctrl+Q (changeable in settings) opens text history (configurable count, default 10, max 30) plus pinned strings; click to paste plain text. Plain Ctrl+V keeps formatting. History is not saved to disk; pinned strings are stored in the ini; can be turned off in settings
- **Advanced layers**: Ctrl+F1–F12 and Alt+F1–F12 each get their own actions — 36 F keys in all
- **Custom hotkey**: an F key can send any key combination (for example Ctrl+Shift+Esc)
- **More actions**: paste plain text, volume/media, toggle always on top
- **Start with Windows**: one checkbox in settings
- **Launch a program**: set any of F1–F12 to "Launch program..." and pick an executable to open with that key
- **Built-in everyday actions**: IME toggle, Caps Lock toggle, select all, copy, paste, cut, save, find, context menu, screenshot, and more
- Settings take effect **immediately** and are stored in `FKeyStudio.ini` next to the program
- Lives in the system tray; `Ctrl+Alt+P` pauses / resumes all remapping
- **Chinese / English UI**: switch at the top of the settings window; Chinese is the default and your choice is remembered

## Download

Download `FKeyStudio-<version>-win-x64.zip` from [Releases](../../releases), unzip, and run `FKeyStudio.exe`. **AutoHotkey does not need to be installed.**

On Windows 7, download `FKeyStudio-<version>-win7-x64.zip` instead (includes the UCRT DLLs; keep all files in one folder — no SP1 or VC++ Redistributable needed).

If you want to tweak the program yourself, each release also includes the source `FKeyStudio.ahk` (AutoHotkey v2).

## How to use

1. The settings window opens automatically on first run
2. Pick an action for each key from the dropdowns; "Original function" leaves the key unchanged, "No action (disabled)" makes it do nothing
3. Click "Apply & exit" — changes take effect immediately. The app then stays in the system tray; double-click the tray icon to reopen settings
4. Switch the UI language (中文 / English) at the top of the settings window
5. "Author preset" applies the author's habits in one click (CapsLock tap = IME toggle, double-tap = Caps Lock, hold = Ctrl; F1 select all, F2 copy, F3 paste, F4 find, F6 save, F7 cut, F8 and mouse middle = context menu)

Note: when CapsLock double-tap has an action, a single tap waits about 0.3 seconds to make sure it is not a double-tap; set double-tap to "Original function" or "No action" and the tap fires instantly. Both the double-tap interval and the hold threshold can be adjusted in the settings window.

## Notes

- The program is not digitally signed, so Windows SmartScreen may show a warning; choose "More info → Run anyway"
- Programs compiled with AutoHotkey are occasionally flagged by antivirus software; the source code is public in this repo, so you can inspect it or run the `.ahk` version directly with AutoHotkey v2
- `FKeyStudio.ini` is stored next to the exe, so keep the program in a writable folder (not Program Files)

## System requirements

Windows 7 / 10 / 11 (64-bit; use the win7 zip on Windows 7)

## Version history

- **v1.0.4** (2027-01-01): pinned strings can be reordered and edited by double-clicking; clipboard list search (press /); clicking empty area no longer pastes.

- **v1.0.3** (2027-01-01): clipboard history (changeable hotkey, pinned strings/favorites, number-key paste, plain-text paste); Ctrl+F / Alt+F advanced layers; custom hotkey action; volume/media/always-on-top actions; start with Windows; two-column settings window.

- **v1.0.2** (2027-01-01): F1–F12 can now launch a chosen program.

- **v1.0.1** (2026-12-29): Chinese / English UI switch (Chinese by default); the settings file now stores English action IDs, and older Chinese settings are converted automatically; added a Windows 7 zip with bundled UCRT DLLs (no SP1 needed).
- **v1.0.0** (2026-12-27): First release. CapsLock tap / double-tap / hold, customizable F1–F12 and mouse middle/side buttons, graphical settings, instant apply, system tray.
- Prototype versions v0.1.0–v0.2.1 were test builds; release numbering restarted at 1.0.0.

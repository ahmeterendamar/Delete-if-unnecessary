# Delete if unnecessary

<p align="center">
  <img src="Assets/Logo.PNG" alt="Delete if unnecessary logo" width="110" />
</p>

<p align="center">
  <strong>Status: Work in Progress (Active Development)</strong><br />
  An offline, lightweight desktop tool to strip unnecessary code comments in one click.
</p>

> ⚠️ **Development Notice:** This project is currently in active development. The cleaning engine does not yet apply language-specific parsing rules. Please review cleaned output before replacing production code.

## Features

- **Comment Removal:** Removes single-line (`//`, `#`) and multi-line (`/* ... */`) comments.
- **Keep What Matters:** Toggleable options to preserve `TODO` / `FIXME` notes and `///` documentation comments.
- **Collapse Empty Lines:** Cleans up extra blank lines left behind after removing comments.
- **Live Syntax Highlighting:** Color-coded editor view for comments, `TODO`/`FIXME` tags, strings, keywords, and numbers.
- **Bilingual Interface:** Switch instantly between **English** and **Turkish** from the Settings dialog.
- **System Tray & Autostart:** Minimizes quietly to the Windows system tray and supports optional startup with Windows.
- **100% Offline:** Zero network requests, zero telemetry. All settings are stored locally in `settings.json`.

## Known Issues

The current engine uses a generic parser without per-language selection:

- **Preprocessor directives (C#):** Lines such as `#define`, `#region`, `#endregion`, `#if`, and `#endif` may be treated as comments and removed.
- **Inline block comments:** Removing `/* ... */` between two identifiers (e.g., `int/*comment*/health`) can merge them (`inthealth`).
- **C# verbatim strings (`@"..."`):** Escaped quotes (`""`) and strings ending with a backslash are not handled properly.
- **C# interpolated strings (`$"..."`):** Nested quotes inside `{ ... }` expressions can truncate the string.
- **Blank lines inside multiline strings:** Collapsing empty lines can alter the contents of the string.
- **Python floor division (`//`):** The parser may treat `//` as a comment and remove the rest of the line.

## Roadmap

- Add explicit language selection (**C#**, **Python**, **C++**, **C**, **Rust**).
- Add separate parsing rules per language.
- Preserve spacing when removing inline block comments.
- Skip blank-line collapsing inside multiline string literals.

## Project Structure

- `main.py`: Application entry point, window setup, and system tray integration
- `bridge.py`: Connects Python backend logic, settings, and syntax highlighter to QML
- `cleaner.py`: Comment stripping engine
- `settings.py`: Local `settings.json` persistence and Windows startup registry helper
- `highlighter.py`: `QSyntaxHighlighter` rules for readable code panels
- `ui/Main.qml`: Main dark-themed window interface
- `ui/SettingsDialog.qml`: Cleaning rules, startup toggle, and language selector dialog
- `Assets/`: Application logo files (`Logo.PNG`, `Logo.ico`)

## Run from Source

```bash
pip install -r requirements.txt
python main.py
```
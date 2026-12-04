# Handy with language shortcuts (fork)

This fork adds two shortcuts to [Handy](https://github.com/cjpais/Handy), each of which dictates in a fixed language. You set them up in **Settings → General → Language Shortcuts**: Language 1 and Language 2, each with its own keyboard shortcut. By default, English is on Ctrl+Alt+1 and Czech on Ctrl+Alt+2.

![Language Shortcuts in Handy's General settings](docs/fork/language-shortcuts.png)

A dictation started from a language shortcut skips language detection. The model (for example Canary 1B v2) therefore never gets the wrong language and never translates your speech. The main shortcut still follows the global language setting (Auto or a chosen language).

## Install and updates

- The Windows x64 installer is in [this fork's releases](https://github.com/sidlos/Handy/releases/latest) (`Handy_*_x64-setup.exe`). It replaces the official Handy and keeps your settings and models.
- The installer is not code-signed, so Windows SmartScreen warns on the first install: choose "More info" → "Run anyway".
- The app downloads updates from this fork. They are signed with a key stored in the fork's secrets (`TAURI_SIGNING_PRIVATE_KEY`).
- The `Fork: sync upstream and release` workflow runs daily. When a new official Handy comes out, it moves the change onto it, builds the installer and releases it as version `<upstream>-1`. The app then offers it as a regular update.
- If the change no longer applies to the new version, the workflow fails and opens a **Fork release failed** issue. Until then the app stays on the last working version.

## Making changes

- Commit app changes to the `language-shortcuts` branch. Before pushing, bump the number after the dash in `src-tauri/tauri.conf.json` (e.g. `0.10.2-1` → `0.10.2-2`). The push starts a build and a release.
- `.fork/base` holds the upstream version the fork is based on. The workflow updates it itself.
- Files in `.github/workflows` are not carried over from upstream, because `GITHUB_TOKEN` may not change them. If upstream changes its build (`build.yml`), take it over by hand.

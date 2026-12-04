# Switch Homebrew Skill

[![AI Skill](https://img.shields.io/badge/AI-Skill-111827)](https://github.com/liliwiki/switch-homebrew)
[![Latest Release](https://img.shields.io/github/v/release/liliwiki/switch-homebrew?display_name=tag&label=release)](https://github.com/liliwiki/switch-homebrew/releases/latest)
[![libnx](https://img.shields.io/badge/libnx-v4.12.0-2563eb)](https://github.com/switchbrew/libnx/tree/v4.12.0)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**English** | [简体中文](README.zh-CN.md)

A self-contained AI skill for Nintendo Switch homebrew development with libnx and devkitPro. It gives coding agents versioned, local references for writing and checking C/C++ homebrew code instead of relying on guessed APIs or machine-specific paths.

> This repository is an unofficial community project. It is not affiliated with, sponsored by, or endorsed by Nintendo.

## Quick Start

The skill uses the open [Agent Skills](https://agentskills.io) format (a folder with a `SKILL.md`), so it works in any coding agent that supports that format. Install it once per client:

| Client | Install location | Notes |
|---|---|---|
| Codex | `~/.agents/skills/switch-homebrew` | |
| Gemini CLI | `~/.agents/skills/switch-homebrew` | `~/.gemini/skills/` also works |
| Deep Code (the DeepSeek CLI listed in DeepSeek's docs) | `~/.agents/skills/switch-homebrew` | `~/.deepcode/skills/` also works |
| Claude Code, including the Code tab of the Claude desktop app | `~/.claude/skills/switch-homebrew` | Also applies when Claude Code is connected to DeepSeek's Anthropic-compatible API |
| Claude app chat (claude.ai and the desktop app) | Upload `switch-homebrew.zip` | Runs in Claude's cloud sandbox: see below |
| Other Agent Skills clients | See the client's documentation | Many also read `~/.agents/skills/` |

Chat apps without skill support, such as the Gemini and DeepSeek chat apps, cannot load this skill. Use one of the coding agents above with those models instead.

### Codex, Gemini CLI, and Deep Code

These clients share `~/.agents/skills/`, so one copy serves all of them.

Windows (PowerShell):

```powershell
git clone https://github.com/liliwiki/switch-homebrew.git "$HOME\.agents\skills\switch-homebrew"
```

macOS / Linux:

```bash
git clone https://github.com/liliwiki/switch-homebrew.git ~/.agents/skills/switch-homebrew
```

### Claude Code

Windows (PowerShell):

```powershell
git clone https://github.com/liliwiki/switch-homebrew.git "$HOME\.claude\skills\switch-homebrew"
```

macOS / Linux:

```bash
git clone https://github.com/liliwiki/switch-homebrew.git ~/.claude/skills/switch-homebrew
```

### Claude app chat

1. Download `switch-homebrew.zip` from the [latest release](https://github.com/liliwiki/switch-homebrew/releases/latest). Use this file, not GitHub's "Source code" archive: Claude requires the top-level folder in the ZIP to be named exactly `switch-homebrew`.
2. Upload it on Claude's skills page ([claude.ai/customize/skills](https://claude.ai/customize/skills)).

In chat, the skill runs in Claude's cloud sandbox. API lookups and code writing work normally, but the sandbox cannot reach your computer, so the skill guides you through setting up the build environment instead of doing it for you.

### Using the skill

Start a new session after installing so the client discovers the skill. Then ask for Switch homebrew work normally, for example:

```text
Create a Switch NRO menu with libnx and display the system A/B button glyphs.
```

The skill automatically applies when a request involves Switch homebrew, libnx, devkitA64, NRO development, Joy-Con input, graphics, audio, networking, NFC/Amiibo, or related APIs.

## Why This Skill Exists

Switch homebrew APIs are easy to misremember, and current online documentation may not match the version used by a project. This skill keeps its reference material inside the repository and instructs the coding agent to verify API signatures against the bundled headers before generating code.

- No hard-coded path to a particular computer
- No network lookup required for the bundled references
- No dependency on an externally changing branch during normal use
- libnx headers and examples remain a known, reproducible reference set

## How It Works

1. `SKILL.md` tells the coding agent when and how to handle Switch homebrew tasks.
2. `references/api-index.md` directs it to the relevant bundled libnx header.
3. The header under `references/libnx/` is treated as the API source of truth.
4. `references/examples-map.md` directs it to an official bundled example when a usage pattern is needed.
5. Button prompts use the bundled TTF and its mapping guide instead of redrawn artwork.

## What's Included

| Component | Bundled version | Purpose |
|---|---:|---|
| [libnx](https://github.com/switchbrew/libnx) | v4.12.0 signed tag | Authoritative headers, source, and code style |
| [switch-examples](https://github.com/switchbrew/switch-examples) | `669786898205b7beb25ff1731e72982e6d0397d3` | Official usage patterns |
| `NintendoSwitchButtonIcons.ttf` | bundled asset | Switch-style system button prompts |
| API and example indexes | repository version | Fast navigation to the correct bundled files |

The bundled references are intentionally pinned. They do not update automatically, which keeps generated code consistent with the documented version.

## Supported Areas

- NRO application structure and devkitPro Makefiles
- Joy-Con and controller input through the Pad and HID APIs
- Console output, software framebuffer, SDL2, OpenGL, and deko3d
- Audio output and audio renderer APIs
- SD card, RomFS, and save-data access
- BSD sockets, libcurl, and local wireless
- System applets, software keyboard, browser, and user selection
- NFC/Amiibo, system information, battery status, threading, and synchronization
- Architecture references to well-known open-source sysmodules, mitm services, Ultrahand overlays, and full applications (linked, not bundled)
- Build environment detection, installation, and verification (bundled hello-world build, optional Atmosphère stress test)

## Button Icon Font

For Switch system button prompts, the skill uses:

```text
assets/fonts/NintendoSwitchButtonIcons.ttf
references/button-icon-font.md
```

The font contains private-use Unicode glyphs. A project must load the TTF through a compatible renderer and use a verified codepoint mapping. Display glyphs and `HidNpadButton_*` input masks are separate concepts; the skill is instructed not to invent mappings.

## Repository Layout

```text
switch-homebrew/
├── SKILL.md
├── README.md
├── README.zh-CN.md
├── assets/
│   └── fonts/
│       ├── NintendoSwitchButtonIcons.ttf
│       ├── LICENSE.txt
│       └── README.md
├── scripts/
│   ├── package-skill.sh
│   └── sync-upstream.sh
└── references/
    ├── libnx/
    ├── switch-examples/
    ├── api-index.md
    ├── examples-map.md
    ├── button-icon-font.md
    ├── environment-setup.md
    └── projects-map.md
```

## Updating

Pull the latest version in each install location, for example:

```bash
git -C ~/.agents/skills/switch-homebrew pull
git -C ~/.claude/skills/switch-homebrew pull
```

For Claude app chat, download the new `switch-homebrew.zip` and upload it again.

Bundled upstream material should only be replaced deliberately. When updating libnx or switch-examples, pin the exact release or commit, retain its license information, and update every version reference in the repository. Maintainers can run `bash scripts/sync-upstream.sh` (or `--check` to only report) to do this automatically: it replaces the bundled tree with the latest libnx release tag or switch-examples commit, updates the version references and CHANGELOG, and checks that the index paths still exist.

## Contributing

Contributions that improve correctness, navigation, or subsystem coverage are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request. Version history is recorded in [CHANGELOG.md](CHANGELOG.md), and security-sensitive reports should follow [SECURITY.md](SECURITY.md).

## License and Third-Party Material

Original skill instructions and repository documentation are available under the [MIT License](LICENSE). Bundled third-party works retain their respective terms; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and the license files stored with each component.

Nintendo, Nintendo Switch, Joy-Con, and related names and marks belong to their respective owners. Users are responsible for ensuring that their use and redistribution of bundled assets comply with applicable terms and law.

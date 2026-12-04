# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and releases use [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Installation instructions for Codex, Gemini CLI, Deep Code (DeepSeek), Claude Code, and Claude app chat, using the shared `~/.agents/skills/` location where supported.
- `scripts/package-skill.sh` builds `dist/switch-homebrew.zip` with the `switch-homebrew/` top-level folder that Claude app chat requires, and validates the `SKILL.md` frontmatter.

### Changed

- Codex installs now go to `~/.agents/skills/`, the user skill location in current Codex documentation, instead of `~/.codex/skills/`.
- The build environment guide tells the agent not to set up or verify anything when it runs outside the user's computer, such as in a chat app's cloud sandbox, and to guide the user instead.

## [1.1.0] - 2026-12-04

### Added

- Build environment guide (`references/environment-setup.md`): detection, installation on Windows/Linux/macOS, and tiered verification with the bundled hello-world example and an optional Atmosphère build.
- `scripts/sync-upstream.sh` to sync bundled libnx and switch-examples with upstream.
- Projects map (`references/projects-map.md`): pinned links to open-source sysmodules, mitm services, Ultrahand/libultrahand overlays, full applications, and UI frameworks, with license notes and the files worth reading.

### Changed

- Repository links now point to `liliwiki/switch-homebrew` instead of the former account name.
- README and CONTRIBUTING describe the upstream sync script and the rules for projects-map entries.

## [1.0.0] - 2026-07-20

### Added

- Bundled libnx v4.12.0 official signed-tag sources and headers.
- Bundled official switch-examples at commit `669786898205b7beb25ff1731e72982e6d0397d3`.
- API and example navigation indexes for bundled references.
- Nintendo Switch button icon TTF with rendering and mapping guidance.
- Separate English and Simplified Chinese project documentation.
- Contribution guidelines, security policy, Issue templates, and Pull Request template.

[Unreleased]: https://github.com/liliwiki/switch-homebrew/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/liliwiki/switch-homebrew/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/liliwiki/switch-homebrew/releases/tag/v1.0.0

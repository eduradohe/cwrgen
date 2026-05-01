# Changelog

## Unreleased

- Implemented shell installer automatic environment setup for required packages, Git identity, and SSH keys.
- Added prompted and fully supplied setup modes behind `--setup-environment`.
- Added Windows installer support for explicit Git for Windows installer paths, URLs, and optional SHA-256 verification.
- Implemented Windows installer automatic setup for Git for Windows, Git identity, SSH keys, and check-only validation.

## 0.9.0 - 2026-04-30

- Renamed the public command to `cwrgen`.
- Reworked the Bash scripts with stricter argument parsing, safer defaults, and clearer CLI output.
- Moved repository host and repository list settings into properties files.
- Added ignored `config/overrides/` support for private local configuration.
- Added clean public example configuration files.
- Added Linux, macOS, WSL2, Git Bash, and Windows installation paths.
- Added a Windows `install.bat` and `cwrgen.cmd` wrapper that run the Bash implementation through Git Bash.
- Added environment preflight checks for required tools, Git identity, and SSH key presence.
- Reserved automatic environment setup options for a future implementation.
- Updated distribution archive generation and documentation.

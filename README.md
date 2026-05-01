# Creative Work Generator

CWGen generates Git-based evidence files for Creative Work Report workflows. It
scans a configured set of repositories, exports matching commits as `.diff`
files, and packages the currently available changed files as `.tar.gz` archives.

The tool is implemented as Bash scripts and is intended to run on:

- Linux
- macOS
- Windows through WSL2
- Windows through Git Bash

## Requirements

Install these tools in the environment where you run CWGen:

- `bash`
- `git`
- `tar`
- `awk`
- `find`

For Windows users, WSL2 is recommended for day-to-day usage. Git Bash is also
supported. The Windows installer uses Git Bash as the runtime under the hood.

## Installation

### Linux, macOS, WSL2, and Git Bash

Clone or extract this repository, then run:

```bash
./install
```

To install from the `0.9.0` GitHub source archive:

```bash
curl -L https://github.com/eduradohe/cwrgen/archive/refs/tags/0.9.0.tar.gz -o cwrgen-0.9.0.tar.gz
tar -xzf cwrgen-0.9.0.tar.gz
cd cwrgen-0.9.0
./install
```

The default installer runs environment preflight checks before copying files. It
verifies that required commands are available and reports Git identity / SSH key
status. It does not install packages or create keys unless
`--setup-environment` is used.

By default this installs CWGen into `~/.cwgen`:

```text
~/.cwgen/bin/cwrgen
~/.cwgen/bin/cw.sh
~/.cwgen/bin/cwFinish.sh
~/.cwgen/config/cwgen.properties
~/.cwgen/config/repos.properties
```

The installer updates the relevant shell profile by default so `cwrgen` is on
`PATH` for new terminals. It writes to shell startup files such as `~/.bashrc`,
`~/.bash_profile`, or `~/.zshrc`, depending on the current OS and shell.

Restart your shell after installation, then run:

```bash
cwrgen --help
```

The shell installer does not modify the Windows `PATH`. On Windows, use
`install.bat` when you want the `cwrgen` command available from Command Prompt
or PowerShell.

Alternative install options:

```bash
./install --prefix ~/.local/cwgen
./install --clean
./install --force-config
./install --skip-checks
./install --no-update-profile
```

Existing configuration files are preserved unless `--force-config` is used.

### Shell Automatic Environment Setup

The shell installer has three setup modes:

- Default: `./install`
  Checks the environment and installs CWGen, but does not install packages or
  change Git/SSH settings.
- Prompted setup: `./install --setup-environment`
  Installs missing required software through the detected package manager, then
  prompts for Git identity and SSH key setup when needed.
- Fully supplied setup:

```bash
./install \
  --setup-environment \
  --non-interactive \
  --setup-package-manager dnf \
  --setup-git-user-name "Name Surname" \
  --setup-git-user-email name@example.com \
  --setup-ssh-private-key ~/.ssh/id_ed25519 \
  --setup-ssh-public-key ~/.ssh/id_ed25519.pub
```

Supported package managers are `apt`, `dnf`, `yum`, `brew`, `pacman`, and
`zypper`. Use `--setup-package-manager none` when all required commands are
already installed and only Git/SSH setup should run.

If no existing SSH key is provided and no private key exists under `~/.ssh`, the
setup workflow can generate a new Ed25519 key:

```bash
./install \
  --setup-environment \
  --setup-git-user-name "Name Surname" \
  --setup-git-user-email name@example.com \
  --setup-ssh-no-passphrase
```

Use `--setup-ssh-passphrase <value>` instead of `--setup-ssh-no-passphrase` when
generating a passphrase-protected key. The passphrase options are used only for
new key generation; existing keys are copied as-is.

### Windows

From Command Prompt or PowerShell, run:

```bat
install.bat
```

The Windows installer expects Git Bash from Git for Windows. If Git Bash is not
found, it explains the requirement and aborts. To let the installer install Git
for Windows with `winget`, run:

```bat
install.bat --install-git-bash
```

If `winget` is not available, provide a Git for Windows installer source
explicitly:

```bat
install.bat --install-git-bash --git-bash-installer C:\Downloads\Git-64-bit.exe
install.bat --install-git-bash --git-bash-installer-url https://example.com/Git-64-bit.exe
```

When downloading or using a cached installer, you can also require a SHA-256
checksum:

```bat
install.bat --install-git-bash --git-bash-installer C:\Downloads\Git-64-bit.exe --git-bash-installer-sha256 <hash>
```

By default the Windows installer:

- installs CWGen into `%USERPROFILE%\.cwgen`
- creates `%USERPROFILE%\.cwgen\bin\cwrgen.cmd`
- adds `%USERPROFILE%\.cwgen\bin` to the user `PATH`
- keeps the real Bash scripts under the same `bin` folder

After installation, open a new Command Prompt, PowerShell, or Git Bash terminal:

```bat
cwrgen --help
```

The `cwrgen` command on Windows is a `.cmd` wrapper that invokes the Bash
implementation through Git Bash.

Windows install options:

```bat
install.bat --prefix C:\Tools\cwgen
install.bat --clean
install.bat --force-config
install.bat --skip-checks
install.bat --no-update-path
install.bat --install-git-bash --git-bash-installer C:\Downloads\Git-64-bit.exe
install.bat --install-git-bash --git-bash-installer-url https://example.com/Git-64-bit.exe
```

### Windows Automatic Environment Setup

The Windows batch installer follows the same setup option names as the shell
installer. It stays entirely on Windows and uses Git for Windows / Git Bash as
the runtime. It does not install or configure anything inside WSL2.

Default install:

```bat
install.bat
```

Check-only mode:

```bat
install.bat --check-only
```

Prompted setup:

```bat
install.bat --setup-environment
```

Fully supplied setup:

```bat
install.bat ^
  --setup-environment \
  --non-interactive ^
  --setup-package-manager installer ^
  --git-bash-installer C:\Downloads\Git-64-bit.exe ^
  --setup-git-user-name "Name Surname" \
  --setup-git-user-email name@example.com \
  --setup-ssh-private-key C:\Users\me\.ssh\id_ed25519 \
  --setup-ssh-public-key C:\Users\me\.ssh\id_ed25519.pub
```

Supported Windows setup sources for `--setup-package-manager` are `auto`,
`winget`, `installer`, and `none`. Use `installer` with
`--git-bash-installer` or `--git-bash-installer-url` for clean Windows
Sandbox-style environments where `winget` is not present. Use
`--setup-package-manager none` when Git for Windows is already installed and
only Git/SSH configuration should run.

If no existing SSH key is provided, prompted setup can generate a new Ed25519
key. In non-interactive mode, use `--setup-ssh-no-passphrase` or
`--setup-ssh-passphrase <value>` when generating a new key.

## Configuration

CWGen keeps repository configuration outside the scripts.

Tracked example files:

```text
config/cwgen.properties
config/repos.properties
```

Local private override files:

```text
config/overrides/cwgen.properties
config/overrides/repos.properties
```

The `config/overrides/*.properties` files are ignored by Git. Use them for
company, team, or machine-specific repository hosts, repository paths, workspace
paths, and final output locations.

At execution time, `cwrgen` loads the tracked files first and then applies any
matching file from `config/overrides/`. For example:

```text
config/cwgen.properties
config/overrides/cwgen.properties

config/repos.properties
config/overrides/repos.properties
```

Values in override files win over values in the tracked files. Repository
entries also use this rule: if the same repo key exists in both files, the
override entry wins.

The tracked `cwgen.properties` is intentionally generic:

```properties
repo_base_url=ssh://git@example.com:7999/example-group
repos_file=repos.properties
workspace_dir=~/cwr-workspace
evidence_dir=
output_root=~/CWR
replace_output=false
```

The tracked `repos.properties` contains commented examples only. Add real
repositories in `config/overrides/repos.properties`, or edit the installed
`repos.properties` after installation.

Each repository entry maps the local workspace folder and evidence prefix to a
repository path. Relative paths are appended to `repo_base_url`; full clone URLs
are used as-is.

```properties
example-api=team/example-api.git
example-ui=team/example-ui.git
```

## Usage

Generate the current month report:

```bash
cwrgen --target 202604
```

Use a specific author and start date:

```bash
cwrgen \
  --author name.surname@example.com \
  --start-date 2026-04-01 \
  --target 202604
```

Use a custom configuration file:

```bash
cwrgen --config ./config/cwgen.properties --target 202604
```

Preview the configured plan without cloning, fetching, or writing evidence:

```bash
cwrgen --dry-run
```

Replace an existing final target folder:

```bash
cwrgen --target 202604 --replace
```

Skip `git fetch` and use whatever is already present in the workspace:

```bash
cwrgen --target 202604 --skip-fetch
```

## Script Roles

- `bin/cwrgen` orchestrates the full workflow.
- `bin/cw.sh` generates evidence for a single repository.
- `bin/cwFinish.sh` copies generated evidence into the final output folder.
- `install` installs scripts and configuration.
- `build.sh` creates distribution archives under `target/`.

## Changelog

Release notes are kept in `CHANGELOG.md`.

## Build

Create distribution archives:

```bash
./build.sh
```

This creates:

```text
target/cwgen.tar.gz
target/cwgen.zip
```

The `.zip` archive is created only when the `zip` command is available.
Local `config/overrides/*.properties` files are excluded from build archives.

## GitHub Actions

Pushes and pull requests run the public `eduradohe/cwrgen-integration` harness
on Ubuntu and Windows.

## Notes For Future UI Work

The CLI is intentionally driven by simple properties files. A future JavaFX UI
can edit `cwgen.properties` and `repos.properties` without changing the script
execution model.

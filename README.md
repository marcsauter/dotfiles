# dotfiles

Personal dotfiles managed with [chezmoi](https://www.chezmoi.io).
They provide shell configuration, editor and terminal settings, environment helpers,
development tools, and OS/work-profile-specific package setup for macOS and Linux.

## Requirements

- `sh`, `curl` or `wget`
- A valid email address for Git configuration
- `CHEZMOI_WORKSTATION` set to `true` or `false`
- `CHEZMOI_WORK` set to `true` or `false`
- [chezmoi](https://www.chezmoi.io) (installed automatically by `install.sh` if missing)
- [Homebrew](https://brew.sh/) for workstation package installation

## Install

Clone this repository and run the installer:

```sh
git clone https://github.com/marcsauter/dotfiles.git
cd dotfiles
./install.sh
```

From the cloned repository, you can also apply it directly:

```sh
CHEZMOI_EMAIL=you@example.com \
CHEZMOI_WORKSTATION=true \
CHEZMOI_WORK=false \
chezmoi apply --source="$PWD"
```

`install.sh` loads an optional `.env.chezmoi` file from the current directory or from
`$HOME/.env.chezmoi`, installs chezmoi under `$HOME/.local/bin` when needed, and runs
`chezmoi init --apply --source` using this repository as the source directory.

## Configuration

Before applying the dotfiles, set these environment variables:

| Variable | Required | Values | Purpose |
| --- | --- | --- | --- |
| `CHEZMOI_EMAIL` | Yes | Valid email address | Sets the Git author email |
| `CHEZMOI_WORKSTATION` | Yes | `true` or `false` | Enables workstation setup; dev containers force this to `false` |
| `CHEZMOI_WORK` | Yes | `true` or `false` | Enables work-only configuration and packages |
| `CHEZMOI_ADDITIONAL_DOTFILES` | No | Git URL | Clones and runs an additional dotfiles installer |
| `CHEZMOI_ADDITIONAL_DOTFILES_DIR` | No | Filesystem path | Sets the clone destination; defaults to `$HOME/.additional_dotfiles` |
| `CHEZMOI_SOURCE` | No | Filesystem path | Overrides the chezmoi source directory |
| `REMOTE_CONTAINERS` | No | `true` | Prevents workstation setup inside dev containers |

For example:

```dotenv
CHEZMOI_EMAIL=you@example.com
CHEZMOI_WORKSTATION=true
CHEZMOI_WORK=false
CHEZMOI_ADDITIONAL_DOTFILES=
```

The template at [`.chezmoi.toml.tmpl`](.chezmoi.toml.tmpl) validates these values
and generates `.config/chezmoi/chezmoi.toml`. On workstation machines, Brew and Go
setup are enabled. In dev containers or non-workstation environments, both are
disabled. Git commits are configured with `autoCommit` and `autoPush` enabled.

To use a private additional dotfiles repository:

```dotenv
CHEZMOI_ADDITIONAL_DOTFILES=git@github.com:your-account/additional-dotfiles.git
```

HTTPS and SSH Git URLs are accepted. The repository is cloned to
`$HOME/.additional_dotfiles` by default (or to `CHEZMOI_ADDITIONAL_DOTFILES_DIR`
when set), and its `install.sh` is executed.

## What gets installed

Applying this repository may:

- Configure the global Git user, default branch, pull behavior, delta, and aliases.
- Install and update Homebrew packages from `Brewfile.tmpl` on macOS and Linux.
- Install work-only or personal-only package selections.
- Install Go command-line tools with `go install`.
- Configure Bash or Zsh profiles and GNU tool paths on macOS.
- Prepare `.ssh/opkssh/config` and `.ssh/private`.
- Clone and run an additional dotfiles repository.

Package setup runs only when Homebrew is already available. The Brewfile is a
template, so it should be rendered through chezmoi before passing it to Homebrew:

```sh
chezmoi execute-template < Brewfile.tmpl | brew bundle --file=- --no-upgrade
```

## Update

Update the applied configuration:

```sh
chezmoi update
```

To edit this source repository, preview changes, and apply them:

```sh
chezmoi diff
chezmoi apply
```

To re-run the repository installer:

```sh
./install.sh
```

## Repository layout

| Path | Purpose |
| --- | --- |
| `Brewfile.tmpl`, `Brewfile.darwin`, `Brewfile.linux` | Common and OS-specific Homebrew packages |
| `.chezmoi.toml.tmpl` | Environment variables and generated chezmoi configuration |
| `.chezmoiignore` | Files intentionally excluded from target creation |
| `dot_*` | Dotfiles installed with a leading dot in the target home directory |
| `symlink_*` | Target symlinks, such as `.bashrc` and `.zshrc` |
| `private_*` | Files or directories installed with private permissions |
| `run_before_*`, `run_*`, `run_after_*` | Chezmoi lifecycle scripts |
| `env/` | Shared and OS-specific shell environment definitions |
| `Taskfile.yml` | Go linting and release task definitions |

Chezmoi naming conventions apply throughout the source directory:

- `dot_profile.tmpl` is installed as `~/.profile`.
- `symlink_dot_bashrc` creates a symlink for `~/.bashrc`.
- `private_dot_copilot/` creates a private `~/.copilot` directory.

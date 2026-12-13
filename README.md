# dotfiles

Managed with [chezmoi](https://www.chezmoi.io)

## Config

### `.config/chezmoi/chezmoi.toml`

```toml
[data]
    email = "..."
    skipBrew = false
    skipGolang = false

[git]
    autoCommit = true
    autoPush = true
```

### `.netrc`

> for a private repo

```shell
machine github.com
login marcsauter
password

machine gist.github.com
login marcsauter
password

machine gitlab.com
login marcsauter
password
```

## Install

### brew

Install [Homebrew](https://brew.sh/) - *only if required*.

```shell
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### chezmoi

Install [chezmoi](https://www.chezmoi.io/) and update all dotfiles in one step.

```shell
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply marcsauter
```



delta
glab

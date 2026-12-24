## How to install
1. Install [oh-my-zsh](https://ohmyz.sh/#install)
2. Clone this repo into `~/dotfiles` with its submodules
```console
git clone --recurse-submodules git@github.com:MattClarke131/dotfiles.git ~/dotfiles
```
3. Install [homebrew](https://brew.sh/)
4. Install homebrew packages
```console
cd ~/dotfiles
brew bundle install
```
5. Install node packages
```console
npm install
```
6. Run the install script
```console
npm run setup
```
7. Optional: fetch repos in the background with cron
```console
crontab -e
```
```crontab
# Git fetch every repo every 5 minutes
*/5 * * * * "$HOME"/dotfiles/scripts/git-fetch.sh &> /dev/null
```

## What the install script does
`npm run setup` runs `scripts/install.ts`. It:
- copies `.local` files from `zsh/`, `zsh/aliases/`, `nvim/` and `scripts/` into `backup-dotfiles/<date>/`
- creates `~/.config`, `~/.vim/{sessions,swapfiles,undofiles}`, `~/.tmux/plugins` and `~/.oh-my-zsh/custom/plugins`
- copies `submodules/tpm` to `~/.tmux/plugins/tpm` if it is not there yet
- symlinks:

| Repo | Home |
| --- | --- |
| `zsh/zshrc` | `~/.zshrc` |
| `zsh/zshenv` | `~/.zshenv` |
| `git/gitconfig` | `~/.gitconfig` |
| `git/gitconfig.<hostname>` (if it exists) | `~/.gitconfig.local` |
| `tmux.conf` | `~/.tmux.conf` |
| `nvim/` | `~/.config/nvim` |
| `bat/` | `~/.config/bat` |
| `config/atuin/` | `~/.config/atuin` (replaces any existing directory) |
| `starship.toml` | `~/.config/starship.toml` |
| `rsync-excludes` | `~/.rsync-excludes` |
| `aider.conf.yml` | `~/.aider.conf.yml` |
| `submodules/zsh-autosuggestions` | `~/.oh-my-zsh/custom/plugins/zsh-autosuggestions` |
| `submodules/zsh-syntax-highlighting` | `~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting` |

Run `npm run setup -- --backupLocalOnly` to only back up `.local` files.

Everything else is read in place from `~/dotfiles` (aliases, functions, fzf config, `git/hooks`, `git/gitignore`, `git/allowed_signers`), so the repo must live at `~/dotfiles`.

After installing, press `prefix + I` in tmux to install tmux plugins. Neovim installs its plugins with lazy.nvim on first start.

## Local files and secrets
git ignores files ending in `.local`. These are for per-machine settings that don't belong in a public repo:
- `zsh/zshrc.local` and `zsh/zshenv.local` are sourced by `zshrc` and `zshenv`
- `~/.gitconfig.local` is included at the bottom of `gitconfig`, so it overrides anything above it

`zshrc` also sources `~/.env` (create it, even empty, or zsh prints an error at startup) and `~/.secrets` (if it exists). Keep tokens there, outside the repo.

For machine-specific git settings, add `git/gitconfig.<hostname>`, where `<hostname>` is the output of `hostname` without `.local`. The install script links it to `~/.gitconfig.local`. If there is no such file, create `~/.gitconfig.local` by hand if you need one.

## Git hooks
`gitconfig` sets `core.hooksPath` to `~/dotfiles/git/hooks`, so these hooks run in every repo. Each hook in that directory is a symlink to `git/hooks/dispatch`, which:
1. runs each `git/hooks/checks/<hook>/<check>` whose git config `hooks.<hook>.<check>` is `true`
2. then runs the repo's own `.git/hooks/<hook>`, if it has one

A check with no setting is off.

| Check | Default | Turn on or off in a repo | Skip once |
| --- | --- | --- | --- |
| `pre-commit/gitleaks` | on (set in `gitconfig`) | `git config hooks.pre-commit.gitleaks false` | `SKIP_GITLEAKS=1 git commit` |
| `pre-commit/shellcheck` | off | `git config hooks.pre-commit.shellcheck true` | `SKIP_SHELLCHECK=1 git commit` |

gitleaks scans staged changes for secrets. If a line is a false positive, add a `gitleaks:allow` comment to the end of it.

To add a check, put an executable script in `git/hooks/checks/<hook>/`. Names may only use letters, digits and hyphens.

## Shellcheck
[shellcheck](https://github.com/koalaman/shellcheck) lints shell scripts. It is in the Brewfile. Turn on the pre-commit check for a repo with:
```console
git config hooks.pre-commit.shellcheck true
```

## Scripts
- `scripts/git-fetch.sh`: fetches a fixed list of repos, for cron
- `scripts/sync-ssh-pubs.sh`: writes the public keys from the Bitwarden SSH agent to `~/.ssh/keys/<name>.pub`. Run it after unlocking Bitwarden on a new machine; the git signing key in `gitconfig` is read from there
- `scripts/tmux-session-selector.sh`: pick a tmux session with fzf (alias `t`)

## inspirations
https://github.com/ajmalsiddiqui/dotfiles
https://github.com/mathiasbynens/dotfiles
https://github.com/paulmillr/dotfiles
https://github.com/holman/dotfiles

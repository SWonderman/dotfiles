# dotfiles

My macOS development setup, linked into `~` with [GNU Stow](https://www.gnu.org/software/stow/).

## What's inside

| Path | For |
| --- | --- |
| `.zshrc` | Zsh: git aliases, prompt, editor and Python setup |
| `.config/nvim` | Neovim: lazy.nvim, Telescope, Harpoon, LSP through Mason |
| `.config/ideavim` | IdeaVim for PyCharm and WebStorm, mirroring the Neovim keymaps |
| `.config/ghostty` | Ghostty terminal |
| `.config/tmux` | tmux: TPM plugins and fzf popups |
| `.config/herdr-app` | Herdr: settings, keys and tmux-style mods |
| `.config/git` | Git, with delta for diffs |
| `.claude/skills` | My own Claude Code skills, see below |

## Setup

```bash
# 1. Tools
brew install stow neovim tmux fzf ripgrep fd bat git-delta gh pyenv
brew install --cask ghostty font-lilex

# 2. Dotfiles
git clone git@github.com:SWonderman/dotfiles.git ~/dotfiles
mkdir -p ~/.config ~/.claude/skills
stow -d ~/dotfiles -t ~ --ignore='settings\.local\.json' -v .

# 3. tmux plugins, then press prefix + I inside tmux
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm

# 4. The plugin my Claude Code skills build on
claude plugin install mattpocock-skills@claude-plugins-official
```

Neovim installs its plugins on first start. [Herdr](https://herdr.dev) is installed separately.

## Everyday commands

```bash
# Link new files (safe to rerun)
stow -d ~/dotfiles -t ~ --ignore='settings\.local\.json' -v .

# Preview without changing anything
stow -d ~/dotfiles -t ~ --ignore='settings\.local\.json' -nv .

# Remove all links
stow -d ~/dotfiles -t ~ --ignore='settings\.local\.json' -Dv .
```

Keep `-d` and `-t`. Without them, Stow links into the parent of whatever folder it runs from.

If Stow reports a conflict, a real file already exists at that path. Move it away and rerun.

## Claude Code skills

Only skills I changed or wrote live here. The rest come from [mattpocock/skills](https://github.com/mattpocock/skills).

| Skill | Use it for |
| --- | --- |
| `/implement` | Mechanical or well-understood work. Leaves the changes uncommitted for review. |
| `/implement-steps` | New design decisions or large changes. Stops for review after each step. |

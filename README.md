# felixlaumon/dotfiles

Personal dotfiles managed with [chezmoi](https://www.chezmoi.io/). The source files in this repository are mapped to their normal locations in your home directory; for example, `dot_zshrc.tmpl` becomes `~/.zshrc`.

## Set up a new machine

Install chezmoi with your package manager. See the [official installation guide](https://www.chezmoi.io/install/) for other options.

| Platform | Install command |
| --- | --- |
| Arch Linux | `sudo pacman -S chezmoi` |
| macOS with Homebrew | `brew install chezmoi` |
| Fedora | `sudo dnf install chezmoi` |
| Debian | Install the upstream Linux binary below |
| Ubuntu | Install the upstream Linux binary below |

Debian and Ubuntu do not include chezmoi in their default package repositories. Download the upstream binary (set `chezmoi_arch` to `amd64` or `arm64` for your machine):

```sh
chezmoi_version=2.73.1
chezmoi_arch=amd64
curl -fsSL "https://github.com/twpayne/chezmoi/releases/download/v${chezmoi_version}/chezmoi_${chezmoi_version}_linux_${chezmoi_arch}.tar.gz" \
  | tar -xz -C /tmp chezmoi
sudo install -m 0755 /tmp/chezmoi /usr/local/bin/chezmoi
rm /tmp/chezmoi
```

Then clone this repository and apply the dotfiles:

```sh
chezmoi init --apply felixlaumon
```

To review the changes before applying them, initialize without `--apply` and inspect the diff:

```sh
chezmoi init felixlaumon
chezmoi diff
chezmoi apply
```

On the first apply, chezmoi installs any missing command-line tools used by these configs: zsh, tmux, Neovim, git, git-lfs, fzf, ripgrep, zoxide, tig, bat, eza, lazygit, aria2, mosh, rsync, netcat, and pre-commit. It also installs `n` and `uv` only when missing, then uses them to install Node.js LTS and a managed Python interpreter only when those runtimes are missing. On Debian and Ubuntu, Neovim is upgraded to the upstream stable release when the repository version is older than 0.11.2, which this config requires. On Linux, the install script uses `sudo` when needed; on macOS, it uses Homebrew. Where a distribution package is unavailable (such as lazygit on Ubuntu) or names differ (such as `batcat` on Debian and Ubuntu), the install script installs the upstream binary or links the command into `~/.local/bin`. The tmux Plugin Manager and zgenom are downloaded by chezmoi as well. GUI terminal apps such as Ghostty, Kitty, and WezTerm remain separate installs.

## Update and edit

On a machine that is already set up, pull the latest repository changes and apply them with:

```sh
chezmoi update
```

To make a change, edit the corresponding source file in chezmoi's source directory (`chezmoi source-path`). Names prefixed with `dot_` become hidden files or directories in your home directory, and `.tmpl` files are rendered as templates. Review and apply your edits with:

```sh
chezmoi diff
chezmoi apply
```

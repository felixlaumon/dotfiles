# CLAUDE.md

This repository is Felix's personal dotfiles managed by chezmoi.

## Core Rules

- Edit files in this repository, not the generated files in `$HOME`.
- Use `chezmoi apply` to update live dotfiles after source changes.
- If applying all files is blocked by unrelated local changes, apply the narrow target path, for example `chezmoi apply ~/.config/nvim`.
- Never overwrite or revert unrelated dotfile changes unless Felix explicitly asks.
- Keep changes small and specific. Dotfiles accumulate history and personal workflow details.
- Prefer simple, readable config over clever abstractions.

## Chezmoi Conventions

- `dot_foo` maps to `~/.foo`.
- `dot_config/foo` maps to `~/.config/foo`.
- Files ending in `.tmpl` are chezmoi templates; preserve template syntax and test carefully.
- Before changing generated behavior, inspect both the source file here and the applied target when useful.

## Neovim

- Source config lives under `dot_config/nvim`.
- After Neovim changes, run `chezmoi apply ~/.config/nvim`.
- Verify with `nvim --headless '+qa'`.
- For broader validation, run `nvim --headless '+checkhealth' '+qa'` and read all output.
- LazyVim changes should follow current LazyVim conventions. Do not manually initialize LSP servers if LazyVim already owns that lifecycle.

## Shell And Terminal Config

- Treat shell startup files as high-risk because mistakes can break new terminals.
- Keep aliases and environment changes explicit and easy to remove.
- For template changes, consider whether variables may be missing on a fresh machine.

## Version Control

- The worktree may contain Felix's unrelated local edits. Do not clean, reset, or revert them.
- Before committing, inspect `git status`, `git diff`, and recent commits.
- Stage only intentional files.

## Communication

- Be direct and factual.
- Push back on risky dotfile changes, broad rewrites, or compatibility layers that are not clearly needed.
- If a live `chezmoi apply` prompt is caused by unrelated local changes, stop or narrow the apply target instead of forcing it.

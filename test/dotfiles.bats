#!/usr/bin/env bats

load '/usr/lib/bats/bats-support/load'
load '/usr/lib/bats/bats-assert/load'

SOURCE="${CHEZMOI_SOURCE:-/chezmoi-src}"
export PATH="$HOME/.local/bin:$HOME/.n/bin:$PATH"

setup() {
    chezmoi apply --source "$SOURCE" --force --refresh-externals 2>/dev/null
}

@test "chezmoi apply succeeds" {
    run chezmoi apply --source "$SOURCE" --force --refresh-externals
    assert_success
}

@test "key dotfiles exist" {
    for f in \
        "$HOME/.zshrc" \
        "$HOME/.zshenv" \
        "$HOME/.aliases" \
        "$HOME/.tmux.conf" \
        "$HOME/.config/nvim/init.lua" \
        "$HOME/.config/nvim/lua/config/lazy.lua" \
        "$HOME/.tmux/plugins/tpm/tpm" \
        "$HOME/tools/zgenom/zgenom.zsh"; do
        [ -f "$f" ]
    done
}

@test "required CLI tools are available" {
    for tool in aria2c bat eza fzf git git-lfs lazygit mosh nc n pre-commit rg rsync tig tmux uv zoxide zsh; do
        run command -v "$tool"
        assert_success "missing tool: $tool"
    done

    run command -v n
    assert_output "$HOME/.local/bin/n"

    run command -v node
    assert_output "$HOME/.n/bin/node"

    run node --version
    assert_success "node failed to run"

    for tool in bat eza lazygit uv; do
        run "$tool" --version
        assert_success "$tool failed to run"
    done

    run uv python list --managed-python --only-installed
    assert_output --partial "cpython-"
}

@test "zsh configs pass syntax check" {
    for f in "$HOME/.zshrc" "$HOME/.zshenv" "$HOME/.aliases"; do
        run zsh -n "$f"
        assert_success "syntax error in $f"
    done
}

@test "tmux config loads with correct settings" {
    run tmux -f "$HOME/.tmux.conf" new -d
    assert_success

    run tmux show-options -g prefix
    assert_output --partial "C-a"

    run tmux show-options -g base-index
    assert_output --partial "1"

    tmux kill-server
}

@test "neovim init.lua parses" {
    run nvim -l <(echo "local ok, err = loadfile('$HOME/.config/nvim/init.lua'); if not ok then io.stderr:write(err); os.exit(1) end")
    assert_success
}

@test "neovim lazy.lua parses" {
    run nvim -l <(echo "local ok, err = loadfile('$HOME/.config/nvim/lua/config/lazy.lua'); if not ok then io.stderr:write(err); os.exit(1) end")
    assert_success
}

@test "neovim lazy.nvim bootstraps and exits cleanly" {
    # first open bootstraps lazy.nvim + downloads plugins
    run nvim --headless "+lua require('lazy').sync({wait=true, show=false})" +qa
    assert_success

    # second open verifies plugins load without exit error
    run nvim --headless "+lua require('lazy').sync({wait=true, show=false})" +qa
    assert_success
}

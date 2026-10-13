#!/usr/bin/env bats

load '/usr/lib/bats/bats-support/load'
load '/usr/lib/bats/bats-assert/load'

SOURCE="${CHEZMOI_SOURCE:-/chezmoi-src}"
export PATH="$HOME/.local/bin:$PATH"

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

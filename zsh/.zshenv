# use nvim as the visual editor
export VISUAL=nvim
export EDITOR=$VISUAL

# Keep PATH free of duplicates. Every shell reads this file, so nested shells
# would otherwise repeat the entries added below.
typeset -U path PATH

# Non-interactive SSH commands (e.g. mosh starting mosh-server) and non-login
# shells only read .zshenv, so put the brew prefix and ~/.local/bin (mise on
# Linux) on PATH here too. Login shells re-add them in .zprofile after
# path_helper reorders PATH.
[[ -d /opt/homebrew/bin ]] && export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
[[ -d ~/.local/bin ]] && export PATH="$HOME/.local/bin:$PATH"

######################
# Programming Env
######################
# Dev Dirs
export DEV_DIR=$HOME/dev
export WORKON_HOME=$DEV_DIR
export DOTFILE_DIR=$DEV_DIR/dotfiles
# export GOTPATH=$DEV_DIR/go

# Elixir IEX History
export ERL_AFLAGS="-kernel shell_history enabled shell_history_file_bytes 20240000"

######################
# CLI Env
######################
#
# Ripgrep
export RIPGREP_CONFIG_PATH=~/.ripgreprc

# FZF Settings
# set default file search to be ripgrep. Hidden files are listed; .git/ is
# excluded by ~/.ripgreprc and node_modules/ here (rg itself can still search it).
export FZF_DEFAULT_COMMAND="rg --files --hidden --glob '!node_modules/'"
# To apply the command to CTRL-T as well
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# Kitty Terminal
export KITTY_CONFIG_DIRECTORY="${HOME}/.config/kitty"

# Bundle - install gems in parallel, one job per CPU (works on macOS and Linux)
export BUNDLE_JOBS=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)

######################
# Telemetry opt-outs
######################
# Cross-tool convention (https://consoledonottrack.com)
export DO_NOT_TRACK=1
# Github CLI
export GH_TELEMETRY=false
# Claude Code (usage telemetry only; error reporting stays on)
export DISABLE_TELEMETRY=1
# Yarn 2+ (Berry); Yarn 1 sends none
export YARN_ENABLE_TELEMETRY=0

# Local config
[[ -f ~/.zshenv.local ]] && source ~/.zshenv.local

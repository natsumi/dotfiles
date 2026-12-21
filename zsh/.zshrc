# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block, everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Brew completion functions. Must be on fpath before prezto runs compinit.
fpath=(/opt/homebrew/share/zsh/site-functions $fpath)

# Mise: ~/.local/bin on Linux, /opt/homebrew/bin on macOS (PATH set in .zshenv).
# Activate before prezto and ~/.aliases so their `command -v` checks (zoxide,
# eza, ...) see mise-managed tools in non-login shells too.
command -v mise > /dev/null && eval "$(mise activate zsh)"

# Source Prezto
if [[ -s "${ZDOTDIR:-$HOME}/.zprezto/init.zsh" ]]; then
  # Prezto's environment module runs `stty -ixon` on the terminal. Tern starts
  # its agents in a background process group, so in their non-interactive
  # shells (such as Claude Code's shell snapshot) that stty stops the whole
  # agent with SIGTTOU. Skip terminal setup while Prezto loads there.
  [[ -o interactive ]] || function stty { : }
  source "${ZDOTDIR:-$HOME}/.zprezto/init.zsh"
  [[ -o interactive ]] || unfunction stty
fi

################
# THEME SETTINGS
################
# Theme loaded in .zprezto

# enable truecolor support
export COLORTERM=truecolor

# enable colored output from ls, etc
export CLICOLOR=1
export GREP_COLORS="mt=00;38;5;61"

# History is configured by prezto's history module (~/.zhistory, shared between
# shells, duplicates ignored). The size is set in ~/.zpreztorc.

# Beep on errors and notify on background task completion
setopt beep nomatch notify

###################
# TERMINAL SETTINGS
###################

# awesome cd movements from zshkit
# setopt autocd autopushd pushdminus pushdsilent pushdtohome cdablevars
# DIRSTACKSIZE=5

# handy keybindings
bindkey "^A" beginning-of-line
bindkey "^E" end-of-line
bindkey "^K" kill-line
bindkey "^U" backward-kill-line
bindkey "^P" history-search-backward
bindkey "^Y" accept-and-hold
bindkey "^N" insert-last-word
# ^R and ^T are bound by fzf below.

# Remove aliases
unalias gls 2>/dev/null # git log conflicts with dircolors gls
# prezto's noglob breaks local globs (scp *.tgz host:); quote remote globs instead
unalias scp rsync sftp 2>/dev/null

# Load other program settings
# aliases
[[ -f ~/.aliases ]] && source ~/.aliases

# Load fzf commands
[[ -f ~/.fzf_commands.zsh ]] && source ~/.fzf_commands.zsh

# FZF key bindings and completion. fzf is a mise tool (on PATH via mise
# activate above), so use its built-in shell integration.
command -v fzf > /dev/null && eval "$(fzf --zsh)"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# SCMPuff
command -v scmpuff > /dev/null && eval "$(scmpuff init -s)"

# Local config. Keep this last so it can override anything above.
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

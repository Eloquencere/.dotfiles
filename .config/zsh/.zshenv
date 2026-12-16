# environment for all zsh invocations, runs for every zsh process (keep lean) (login, interactive, non-interactive)

# Base XDG directories
export skip_global_compinit=1
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export ZDOTDIR="${ZDOTDIR:-$XDG_CONFIG_HOME/zsh}"
export ZINIT_HOME="$XDG_DATA_HOME/zinit/zinit.git"
export TOOLS_HOME="$HOME/Tools"

export EDITOR="nvim"
export FZF_DEFAULT_OPTS="--ansi"
export HERMES_HOME="$HOME/.hermes"
export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/starship.toml"
export LEDGER_FILE="$HOME/Documents/Obsidian/Finances/finances.journal"

export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"
export PERL_CPANM_HOME="$XDG_CACHE_HOME/cpanm"
export WGETRC="$XDG_CONFIG_HOME/wget/wgetrc"

# PATH (zsh array; typeset -U prevents duplicates on repeated sourcing)
typeset -U path
path=("$HOME/.local/bin" $path)

# Personal confidential environment variables
if [[ -r "$ZDOTDIR/personal/zshenv.zsh" ]]; then
    source "$ZDOTDIR/personal/zshenv.zsh"
fi

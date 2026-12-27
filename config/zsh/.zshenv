# environment for all zsh invocations, runs for every zsh process (keep lean) (login, interactive, non-interactive)

export skip_global_compinit=1
export ZINIT_HOME="$XDG_DATA_HOME/zinit/zinit.git"
export TOOLS_HOME="$HOME/Tools"
export HERMES_HOME="$HOME/.hermes"

export LEDGER_FILE="$HOME/Documents/Obsidian/Finances/finances.journal"
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"
export PERL_CPANM_HOME="$XDG_CACHE_HOME/cpanm"
export WGETRC="$XDG_CONFIG_HOME/wget/wgetrc"

# PATH (zsh array; typeset -U prevents duplicates on repeated sourcing)
typeset -U path
path=("$HOME/.local/bin" $path)

if [[ -r "$ZDOTDIR/personal/zshenv.zsh" ]]; then
    source "$ZDOTDIR/personal/zshenv.zsh"
fi

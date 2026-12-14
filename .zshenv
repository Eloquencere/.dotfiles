# ~/.zshenv — environment for all zsh invocations (login, interactive, non-interactive)
# runs for every zsh process (keep lean)

# Base XDG directories
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

export skip_global_compinit=1
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"
export ZINIT_HOME="$XDG_DATA_HOME/zinit/zinit.git"
export DOTFILES_HOME="$HOME/.dotfiles"
export TOOLS_HOME="$HOME/Tools"

export EDITOR="nvim"
export HERMES_HOME="$HOME/.hermes"
export CUA_DRIVER_HOME="$XDG_DATA_HOME/cua-driver"
export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/starship.toml"
export LEDGER_FILE="$HOME/Documents/Obsidian/Finances/finances.journal"
export FZF_DEFAULT_OPTS="--ansi"

export CUDA_CACHE_PATH="$XDG_CACHE_HOME/nvidia/ComputeCache"
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"
export PERL_CPANM_HOME="$XDG_CACHE_HOME/cpanm"
export IPYTHONDIR="$XDG_CONFIG_HOME/ipython"
export JUPYTER_CONFIG_DIR="$XDG_CONFIG_HOME/jupyter"
export JUPYTER_RUNTIME_DIR="${XDG_RUNTIME_DIR:-$XDG_STATE_HOME}/jupyter"
export WGETRC="$XDG_CONFIG_HOME/wget/wgetrc"

# PATH (zsh array; typeset -U prevents duplicates on repeated sourcing)
typeset -U path
path=("$HOME/.local/bin" $path)

# Personal confidential environment variables
if [[ -r "$ZDOTDIR/personal/zprofile.zsh" ]]; then
    source "$ZDOTDIR/personal/zprofile.zsh"
fi

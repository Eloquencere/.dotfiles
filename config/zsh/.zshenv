# environment for all zsh invocations, runs for every zsh process (keep lean) (login, interactive, non-interactive)

export skip_global_compinit=1

export HERMES_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/hermes" # WARN: this was a bad idea
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"
export PERL_CPANM_HOME="$XDG_CACHE_HOME/cpanm"
export TOOLS_HOME="$HOME/Tools"

# PATH (zsh array; typeset -U prevents duplicates on repeated sourcing)
typeset -U path
path=("$HOME/.local/bin" $path)

# Home Manager session variables (LOCALE_ARCHIVE, etc.)
if [[ -r "${XDG_STATE_HOME:-$HOME/.local/state}/nix/profile/etc/profile.d/hm-session-vars.sh" ]]; then
    source "${XDG_STATE_HOME:-$HOME/.local/state}/nix/profile/etc/profile.d/hm-session-vars.sh"
fi

if [[ -r "$ZDOTDIR/personal/zshenv.zsh" ]]; then
    source "$ZDOTDIR/personal/zshenv.zsh"
fi
